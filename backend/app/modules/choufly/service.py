"""Choufly : une question en français, une requête SQL en lecture seule, un résultat.

Titulaire seulement. La question part vers Claude avec la structure de la base ;
la requête revient, passe le contrôle (`securite.valider_sql`), puis tourne en
lecture seule sous le rôle `choufly_lecture`. Le résultat reste ici : il est
mis en forme localement (chiffres clés, tableau, graphique) et n'est jamais
envoyé à l'API. Le journal garde la question et la requête, pas le résultat.

Ce qui part vers Claude est anonymisé (`anonymisation.py`) : noms de malades
remplacés mot par mot par NOM_n, numéros d'assurance sans leurs quatre derniers
chiffres ; les vraies valeurs sont remises ici, dans la requête, avant de
l'exécuter.
"""
from __future__ import annotations

from datetime import date, datetime, time
from decimal import Decimal
from time import monotonic
from typing import Any, Optional
from zoneinfo import ZoneInfo

from loguru import logger
from sqlalchemy.exc import DBAPIError

from app.modules.choufly import contexte
from app.modules.choufly.anonymisation import Masque, Repertoire, pseudonymiser_resultat
from app.modules.choufly.ia import IaIndisponible, Traduction
from app.modules.choufly.repository import ChouflyRepository
from app.modules.choufly.securite import RequeteRefusee, valider_sql

PLAFOND_LIGNES = 500
DUREE_REPERTOIRE = 3600  # secondes : les noms de malades sont relus toutes les heures
LONGUEUR_QUESTION = 500
TYPES = ("montant", "nombre", "pourcentage", "date", "texte")
GRAPHIQUES = ("aucun", "barres", "courbe")

SUGGESTIONS = [
    "Produits en rupture cette semaine",
    "Ventes par employé ce mois",
    "Marge moyenne des génériques",
    "Top 10 des produits vendus le mois dernier",
    "Lots qui périment dans les 3 mois",
    "CA par jour de la semaine ce mois",
]

_ALGER = ZoneInfo("Africa/Algiers")


class ErreurChoufly(Exception):
    def __init__(self, code: str, message: str, statut: int = 400, sql: Optional[str] = None):
        self.code, self.message, self.statut, self.sql = code, message, statut, sql


# ── Mise en forme locale ─────────────────────────────────────────────────────

def valeur_json(v: Any) -> Any:
    """Valeur d'une cellule pour la réponse JSON (les Decimal passent en float au bord)."""
    if v is None or isinstance(v, (bool, int, float, str)):
        return v
    if isinstance(v, Decimal):
        return float(v)
    if isinstance(v, datetime):
        return v.astimezone(_ALGER).isoformat() if v.tzinfo else v.isoformat()
    if isinstance(v, (date, time)):
        return v.isoformat()
    return str(v)


def colonnes_presentees(noms: list[str], proposees: list[dict[str, str]], lignes: list[tuple]) -> list[dict]:
    """Colonnes réelles du résultat, avec le libellé et le type proposés par Claude.

    Une colonne que Claude n'a pas décrite (ou mal) prend un type déduit des valeurs."""
    par_nom = {c.get("nom"): c for c in proposees}
    sortie = []
    for i, nom in enumerate(noms):
        p = par_nom.get(nom) or (proposees[i] if i < len(proposees) else {})
        type_ = p.get("type") if p.get("type") in TYPES else None
        if type_ is None:
            exemple = next((l[i] for l in lignes if l[i] is not None), None)
            if isinstance(exemple, (date, datetime)):
                type_ = "date"
            elif isinstance(exemple, (int, float, Decimal)) and not isinstance(exemple, bool):
                type_ = "nombre"
            else:
                type_ = "texte"
        libelle = p.get("libelle") or nom.replace("_", " ").capitalize()
        sortie.append({"nom": nom, "libelle": libelle, "type": type_})
    return sortie


def chiffres_cles(colonnes: list[dict], lignes: list[tuple]) -> list[dict]:
    """Jusqu'à trois chiffres en tête du résultat : total, moyenne, en tête.

    Rien pour un résultat d'une seule valeur (elle s'affiche en grand) ni pour
    une seule ligne."""
    if len(lignes) < 2:
        return []
    i_val = next((i for i, c in enumerate(colonnes) if c["type"] in ("montant", "nombre")), None)
    i_txt = next((i for i, c in enumerate(colonnes) if c["type"] == "texte"), None)
    chiffres: list[dict] = []
    if i_val is not None:
        valeurs = [Decimal(str(l[i_val])) for l in lignes if l[i_val] is not None]
        if valeurs:
            c = colonnes[i_val]
            total = sum(valeurs, Decimal(0))
            chiffres.append({"libelle": f"Total · {c['libelle']}", "valeur": float(total), "type": c["type"]})
            chiffres.append({"libelle": f"Moyenne · {c['libelle']}",
                             "valeur": float(round(total / len(valeurs), 2)), "type": c["type"]})
    if i_txt is not None and lignes[0][i_txt] is not None:
        chiffres.append({"libelle": "En tête", "valeur": str(lignes[0][i_txt]), "type": "texte"})
    return chiffres


def graphique_possible(graphique: str, colonnes: list[dict], nb_lignes: int) -> str:
    """Le graphique proposé, s'il a un sens pour ce résultat (2 lignes au moins,
    une colonne d'étiquette suivie d'une colonne chiffrée)."""
    if graphique not in GRAPHIQUES or graphique == "aucun" or nb_lignes < 2 or len(colonnes) < 2:
        return "aucun"
    if colonnes[1]["type"] not in ("montant", "nombre", "pourcentage"):
        return "aucun"
    return graphique


def colonnes_texte(colonnes: list[tuple[str, str, str]]) -> str:
    """« table(colonne type, …) », une table par ligne, pour le prompt."""
    tables: dict[str, list[str]] = {}
    for t, c, ty in colonnes:
        tables.setdefault(t, []).append(f"{c} {ty}")
    return "\n".join(f"{t}({', '.join(cs)})" for t, cs in tables.items())


# ── Service ──────────────────────────────────────────────────────────────────

class ChouflyService:
    _systeme: Optional[str] = None  # partagé : la structure change rarement
    _repertoire: Optional[Repertoire] = None
    _repertoire_le: float = 0.0

    def __init__(self, repo: ChouflyRepository, utilisateur: dict, traducteur: Any = None):
        self.repo = repo
        self.utilisateur = utilisateur
        self.qui = utilisateur.get("username") or "inconnu"
        self.traducteur = traducteur

    def _titulaire(self) -> None:
        if self.utilisateur.get("role") != "admin":
            raise ErreurChoufly("interdit", "Choufly est réservé au titulaire.", 403)

    async def _pret(self) -> None:
        if self.traducteur is None:
            raise ErreurChoufly("inactif", "Choufly est désactivé : renseigner ANTHROPIC_API_KEY.", 503)
        if not await self.repo.role_pret():
            raise ErreurChoufly("inactif", "Rôle choufly_lecture absent : lancer « alembic upgrade head ».", 503)

    async def _prompt(self) -> str:
        if ChouflyService._systeme is None:
            ChouflyService._systeme = contexte.systeme(colonnes_texte(await self.repo.colonnes_lisibles()))
        return ChouflyService._systeme

    async def _masque(self) -> Masque:
        """Un masque neuf par question, sur le répertoire des noms (relu toutes les heures)."""
        if ChouflyService._repertoire is None or monotonic() - ChouflyService._repertoire_le > DUREE_REPERTOIRE:
            noms, exclus = await self.repo.vocabulaire_anonymisation()
            colonnes = await self.repo.colonnes_lisibles()
            exclus |= {t for t, _, _ in colonnes} | {c for _, c, _ in colonnes}
            ChouflyService._repertoire = Repertoire(noms, exclus)
            ChouflyService._repertoire_le = monotonic()
        return Masque(ChouflyService._repertoire)

    async def etat(self) -> dict:
        self._titulaire()
        role = await self.repo.role_pret()
        actif = self.traducteur is not None and role
        raison = None
        if self.traducteur is None:
            raison = "Choufly est désactivé : renseigner ANTHROPIC_API_KEY."
        elif not role:
            raison = "Rôle choufly_lecture absent : lancer « alembic upgrade head »."
        return {"actif": actif, "raison": raison, "suggestions": SUGGESTIONS, "plafond_lignes": PLAFOND_LIGNES}

    async def _executer(self, sql: str, masque: Optional[Masque] = None) -> tuple[str, list[str], list[tuple], int]:
        """Contrôle la requête telle que Claude l'a écrite (avec ses jetons), puis
        remet les vraies valeurs dans ses chaînes et l'exécute."""
        requete = valider_sql(sql)
        if masque is not None:
            requete = masque.restaurer_sql(requete)
        colonnes, lignes, duree = await self.repo.executer(requete, PLAFOND_LIGNES + 1)
        return requete, colonnes, lignes, duree

    @staticmethod
    def _erreur_pg(e: DBAPIError) -> str:
        brut = str(getattr(e, "orig", e)) or str(e)
        ligne = brut.splitlines()[0] if brut else "erreur PostgreSQL"
        if "statement timeout" in ligne or "canceling statement" in ligne:
            return "La requête a dépassé 5 secondes."
        return ligne.split(": ", 1)[-1][:300]

    def _reponse(self, entree: dict, t: dict, noms: list[str], lignes: list[tuple], duree: int) -> dict:
        tronque = len(lignes) > PLAFOND_LIGNES
        lignes = pseudonymiser_resultat(noms, lignes[:PLAFOND_LIGNES], ChouflyService._repertoire)
        colonnes = colonnes_presentees(noms, t.get("colonnes") or [], lignes)
        return {
            "id": entree["id"], "le": entree["le"], "question": entree["question"],
            "titre": t.get("titre") or entree["question"], "comprehension": t.get("comprehension") or "",
            "sql": t["sql"], "colonnes": colonnes,
            "graphique": graphique_possible(t.get("graphique", "aucun"), colonnes, len(lignes)),
            "lignes": [[valeur_json(v) for v in l] for l in lignes],
            "nb_lignes": len(lignes), "tronque": tronque, "duree_ms": duree,
            "chiffres": chiffres_cles(colonnes, lignes), "garde": entree.get("garde", False),
        }

    async def demander(self, question: str, precedente_id: Optional[int]) -> dict:
        self._titulaire()
        question = (question or "").strip()
        if not question:
            raise ErreurChoufly("question", "Écrivez une question.", 422)
        if len(question) > LONGUEUR_QUESTION:
            raise ErreurChoufly("question", f"Question trop longue ({LONGUEUR_QUESTION} caractères au plus).", 422)
        await self._pret()
        masque = await self._masque()
        precedente = None
        if precedente_id is not None:
            p = await self.repo.entree(precedente_id)
            if p and p.get("sql"):
                precedente = (masque.masquer(p["question"]), masque.masquer(p["sql"]))
            else:
                precedente_id = None
        systeme = await self._prompt()
        aujourdhui = datetime.now(_ALGER).date().isoformat()

        try:
            t = await self.traducteur.traduire(systeme, masque.masquer(question), aujourdhui, precedente)
        except IaIndisponible as e:
            raise ErreurChoufly("ia", str(e), 502) from e

        if t.refus or not t.sql.strip():
            message = masque.restaurer(t.refus) or "Choufly n'a pas trouvé comment répondre à cette question."
            await self.repo.journaliser(par=self.qui, question=question, precedente_id=precedente_id,
                                        comprehension=masque.restaurer(t.comprehension), erreur=message)
            raise ErreurChoufly("hors_sujet", message, 422)

        # Un seul essai de correction : contrôle refusé ou erreur PostgreSQL.
        erreur = None
        for essai in range(2):
            try:
                sql, noms, lignes, duree = await self._executer(t.sql, masque)
                erreur = None
                break
            except RequeteRefusee as e:
                erreur = str(e)
            except DBAPIError as e:
                erreur = self._erreur_pg(e)
            if essai == 0:
                logger.info(f"Choufly : correction demandée ({erreur})")
                try:
                    # L'erreur peut citer une valeur remise dans la requête : masquée elle aussi.
                    t = await self.traducteur.corriger(systeme, t, masque.masquer(erreur))
                except IaIndisponible as e:
                    raise ErreurChoufly("ia", str(e), 502) from e
                if t.refus or not t.sql.strip():
                    erreur = masque.restaurer(t.refus) or erreur
                    break

        # Ce qui s'affiche et se journalise ici : avec les vraies valeurs.
        titre, comprehension = masque.restaurer(t.titre), masque.restaurer(t.comprehension)
        colonnes = [{**c, "libelle": masque.restaurer(c.get("libelle"))} for c in (t.colonnes or [])]
        presentation = {"colonnes": colonnes, "graphique": t.graphique}
        if erreur:
            sql_reel = masque.restaurer_sql(t.sql)
            await self.repo.journaliser(par=self.qui, question=question, precedente_id=precedente_id,
                                        titre=titre, comprehension=comprehension, sql=sql_reel,
                                        presentation=presentation, erreur=erreur)
            raise ErreurChoufly("requete", f"La requête n'a pas pu être exécutée : {erreur}", 422, sql=sql_reel)

        entree = await self.repo.journaliser(
            par=self.qui, question=question, precedente_id=precedente_id, titre=titre,
            comprehension=comprehension, sql=sql, presentation=presentation,
            nb_lignes=min(len(lignes), PLAFOND_LIGNES), duree_ms=duree)
        entree["question"] = question
        return self._reponse(entree, {"sql": sql, "titre": titre, "comprehension": comprehension,
                                      "colonnes": colonnes, "graphique": t.graphique}, noms, lignes, duree)

    async def relancer(self, id_: int) -> dict:
        """Ré-exécute la requête gardée dans le journal, sans repasser par l'IA."""
        self._titulaire()
        entree = await self.repo.entree(id_)
        if not entree:
            raise ErreurChoufly("introuvable", "Question introuvable.", 404)
        if not entree.get("sql"):
            raise ErreurChoufly("requete", entree.get("erreur") or "Pas de requête pour cette question.", 422)
        if not await self.repo.role_pret():
            raise ErreurChoufly("inactif", "Rôle choufly_lecture absent : lancer « alembic upgrade head ».", 503)
        await self._masque()   # répertoire des noms chargé : le résultat est pseudonymisé
        try:
            sql, noms, lignes, duree = await self._executer(entree["sql"])
        except RequeteRefusee as e:
            raise ErreurChoufly("requete", str(e), 422, sql=entree["sql"]) from e
        except DBAPIError as e:
            raise ErreurChoufly("requete", f"La requête n'a pas pu être exécutée : {self._erreur_pg(e)}",
                                422, sql=entree["sql"]) from e
        await self.repo.mettre_a_jour_resultat(id_, min(len(lignes), PLAFOND_LIGNES), duree)
        p = entree.get("presentation") or {}
        return self._reponse(entree, {"sql": sql, "titre": entree.get("titre"),
                                      "comprehension": entree.get("comprehension"),
                                      "colonnes": p.get("colonnes") or [], "graphique": p.get("graphique", "aucun")},
                             noms, lignes, duree)

    async def historique(self, limite: int) -> list[dict]:
        self._titulaire()
        return await self.repo.historique(limite)

    async def garder(self, id_: int, garde: bool) -> dict:
        self._titulaire()
        if not await self.repo.garder(id_, garde):
            raise ErreurChoufly("introuvable", "Question introuvable.", 404)
        return {"id": id_, "garde": garde}
