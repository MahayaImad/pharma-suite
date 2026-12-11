"""Accès base de Choufly : journal des questions et exécution en lecture seule."""
from __future__ import annotations

import json
import time
from typing import Any, Optional

from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncEngine, AsyncSession

from app.modules.choufly.securite import encapsuler

ROLE = "choufly_lecture"
DELAI_MAX = "5s"


class ChouflyRepository:
    def __init__(self, db: AsyncSession, moteur: Optional[AsyncEngine] = None):
        self.db = db
        self.moteur = moteur or db.bind

    # ── Rôle et structure ────────────────────────────────────────────────────

    async def role_pret(self) -> bool:
        """Le rôle existe et l'utilisateur de l'API peut le prendre."""
        r = await self.db.execute(text("""
            SELECT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = :role)
               AND pg_has_role(current_user, :role, 'MEMBER')
        """), {"role": ROLE})
        return bool(r.scalar())

    async def colonnes_lisibles(self) -> list[tuple[str, str, str]]:
        """(table, colonne, type) des tables que le rôle peut lire."""
        r = await self.db.execute(text("""
            SELECT c.relname, a.attname, format_type(a.atttypid, a.atttypmod)
            FROM pg_class c
            JOIN pg_attribute a ON a.attrelid = c.oid AND a.attnum > 0 AND NOT a.attisdropped
            WHERE c.relnamespace = 'public'::regnamespace AND c.relkind IN ('r', 'v', 'm', 'p')
              AND has_table_privilege(:role, c.oid, 'SELECT')
            ORDER BY c.relname, a.attnum
        """), {"role": ROLE})
        return [(t, c, ty) for t, c, ty in r.all()]

    # ── Exécution ────────────────────────────────────────────────────────────

    # ── Vocabulaire de l'anonymisation ───────────────────────────────────────

    _SOURCES_NOMS = (
        "SELECT client FROM clients", "SELECT nom_cvm FROM clients", "SELECT prenom_cvm FROM clients",
        "SELECT client FROM instance_produits", "SELECT client FROM ordonnancier",
        "SELECT porteur FROM ordonnancier",
        "SELECT client FROM sorties WHERE date >= current_date - 730",
    )
    _SOURCES_EXCLUS = (
        "SELECT nom FROM nomenclature", "SELECT labo FROM nomenclature", "SELECT famille FROM nomenclature",
        "SELECT labo FROM laboratoires", "SELECT nom FROM employes", "SELECT prenom FROM employes",
        "SELECT username FROM employes", "SELECT nom FROM groupware", "SELECT prenom FROM groupware",
        "SELECT utilisateur FROM groupware",
    )

    async def _valeurs(self, requetes: tuple[str, ...]) -> set[str]:
        valeurs: set[str] = set()
        for requete in requetes:
            try:
                async with self.db.begin_nested():   # table absente : on passe, sans casser la session
                    r = await self.db.execute(text(f"SELECT DISTINCT v FROM ({requete}) AS t(v) WHERE v <> ''"))
                    valeurs.update(v for (v,) in r.all() if v)
            except Exception:
                continue
        return valeurs

    async def vocabulaire_anonymisation(self) -> tuple[set[str], set[str]]:
        """(noms de malades, mots à ne jamais masquer : produits, laboratoires, employés)."""
        return await self._valeurs(self._SOURCES_NOMS), await self._valeurs(self._SOURCES_EXCLUS)

    async def executer(self, requete: str, plafond: int) -> tuple[list[str], list[tuple], int]:
        """Exécute une requête déjà contrôlée : (colonnes, lignes, durée en ms).

        Connexion à part, transaction en lecture seule, rôle `choufly_lecture`,
        délai maximal, et toujours annulée : rien ne peut être écrit, même par
        une requête qui aurait trompé le contrôle."""
        debut = time.monotonic()
        async with self.moteur.connect() as cnx:
            tx = await cnx.begin()
            try:
                await cnx.exec_driver_sql("SET TRANSACTION READ ONLY")
                await cnx.exec_driver_sql(f"SET LOCAL statement_timeout = '{DELAI_MAX}'")
                await cnx.exec_driver_sql(f"SET LOCAL ROLE {ROLE}")
                resultat = await cnx.exec_driver_sql(encapsuler(requete, plafond))
                colonnes = list(resultat.keys())
                lignes = [tuple(l) for l in resultat.fetchall()]
            finally:
                await tx.rollback()
        return colonnes, lignes, int((time.monotonic() - debut) * 1000)

    # ── Journal ──────────────────────────────────────────────────────────────

    async def journaliser(self, *, par: str, question: str, precedente_id: Optional[int],
                          titre: Optional[str] = None, comprehension: Optional[str] = None,
                          sql: Optional[str] = None, presentation: Optional[dict] = None,
                          nb_lignes: Optional[int] = None, duree_ms: Optional[int] = None,
                          erreur: Optional[str] = None) -> dict:
        r = await self.db.execute(text("""
            INSERT INTO choufly_journal (par, question, precedente_id, titre, comprehension, sql,
                                         presentation, nb_lignes, duree_ms, erreur)
            VALUES (:par, :question, :precedente_id, :titre, :comprehension, :sql,
                    CAST(:presentation AS json), :nb_lignes, :duree_ms, :erreur)
            RETURNING id, le
        """), {"par": par, "question": question, "precedente_id": precedente_id, "titre": titre,
               "comprehension": comprehension, "sql": sql,
               "presentation": json.dumps(presentation) if presentation is not None else None,
               "nb_lignes": nb_lignes, "duree_ms": duree_ms, "erreur": erreur})
        ligne = r.mappings().one()
        await self.db.commit()
        return dict(ligne)

    async def entree(self, id_: int) -> Optional[dict[str, Any]]:
        r = await self.db.execute(text("""
            SELECT id, le, par, question, titre, comprehension, sql, presentation, nb_lignes,
                   duree_ms, erreur, garde
            FROM choufly_journal WHERE id = :id
        """), {"id": id_})
        ligne = r.mappings().first()
        return dict(ligne) if ligne else None

    async def historique(self, limite: int) -> list[dict[str, Any]]:
        """Questions gardées d'abord, puis les plus récentes."""
        r = await self.db.execute(text("""
            (SELECT id, le, question, titre, nb_lignes, erreur, garde
             FROM choufly_journal WHERE garde ORDER BY le DESC)
            UNION ALL
            (SELECT id, le, question, titre, nb_lignes, erreur, garde
             FROM choufly_journal WHERE NOT garde ORDER BY le DESC LIMIT :limite)
        """), {"limite": limite})
        return [dict(l) for l in r.mappings().all()]

    async def garder(self, id_: int, garde: bool) -> bool:
        r = await self.db.execute(text("UPDATE choufly_journal SET garde = :g WHERE id = :id"),
                                  {"g": garde, "id": id_})
        await self.db.commit()
        return r.rowcount > 0

    async def mettre_a_jour_resultat(self, id_: int, nb_lignes: int, duree_ms: int) -> None:
        await self.db.execute(text("""
            UPDATE choufly_journal SET nb_lignes = :n, duree_ms = :d, erreur = NULL WHERE id = :id
        """), {"n": nb_lignes, "d": duree_ms, "id": id_})
        await self.db.commit()
