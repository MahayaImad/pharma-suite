"""Choufly sur la base de test (DB_NAME en *_test), sinon ignoré.

L'IA est remplacée par un traducteur simulé : on vérifie la lecture seule, le
contrôle, la correction, le journal et les réponses de l'API, sans réseau."""
from __future__ import annotations

import pytest
import pytest_asyncio
from fastapi import FastAPI
from httpx import ASGITransport, AsyncClient
from sqlalchemy import text
from sqlalchemy.exc import DBAPIError
from sqlalchemy.ext.asyncio import AsyncSession, create_async_engine
from sqlalchemy.pool import NullPool

from app.core.config import settings
from app.core.database import get_db
from app.core.security import get_current_user
from app.modules.choufly.ia import Traduction
from app.modules.choufly.repository import ChouflyRepository
from app.modules.choufly.router import router, traducteur
from app.modules.choufly.service import ChouflyService

utilisateur: dict = {}


class TraducteurSimule:
    """Rend, dans l'ordre, les traductions préparées ; garde ce qu'on lui envoie."""

    def __init__(self):
        self.reponses: list[Traduction] = []
        self.appels: list[tuple] = []

    async def traduire(self, systeme, question, aujourdhui, precedente=None):
        self.appels.append(("traduire", question, precedente))
        return self.reponses.pop(0)

    async def corriger(self, systeme, precedente, erreur):
        self.appels.append(("corriger", erreur))
        return self.reponses.pop(0)


def trad(sql, titre="Titre", colonnes=None, graphique="aucun", refus=""):
    return Traduction(sql=sql, titre=titre, comprehension="compris", colonnes=colonnes or [],
                      graphique=graphique, refus=refus)


@pytest_asyncio.fixture
async def base():
    if not settings.db_name.endswith("_test"):
        pytest.skip("base de test absente (DB_NAME doit se terminer par _test)")
    engine = create_async_engine(settings.database_url, poolclass=NullPool)
    try:
        async with engine.connect() as cnx:
            await cnx.execute(text("SELECT 1"))
    except Exception as erreur:
        await engine.dispose()
        pytest.skip(f"base de test injoignable : {str(erreur).splitlines()[0][:80]}")
    async with AsyncSession(engine, expire_on_commit=False) as db:
        await db.execute(text("DELETE FROM choufly_journal"))
        await db.execute(text("DELETE FROM laboratoires WHERE id BETWEEN 970001 AND 970010"))
        await db.execute(text("DELETE FROM clients WHERE id BETWEEN 970001 AND 970010"))
        await db.execute(text("DELETE FROM patients_chifa WHERE no_assure LIKE '9700%'"))
        await db.execute(text("""
            INSERT INTO clients (id, client, n_assure_chifa) VALUES
            (970001, 'ZERROUKI Nadjib', '198712345678'), (970002, 'ZERROUKI Lamia', '199001112222')
        """))
        ChouflyService._repertoire = None   # relu avec les malades de test
        await db.execute(text("""
            INSERT INTO laboratoires (id, labo, is_generique) VALUES
            (970001, 'Choufly A', true), (970002, 'Choufly B', false), (970003, 'Choufly C', true)
        """))
        await db.commit()
        yield engine, db
        await db.execute(text("DELETE FROM choufly_journal"))
        await db.execute(text("DELETE FROM laboratoires WHERE id BETWEEN 970001 AND 970010"))
        await db.execute(text("DELETE FROM clients WHERE id BETWEEN 970001 AND 970010"))
        await db.execute(text("DELETE FROM patients_chifa WHERE no_assure LIKE '9700%'"))
        await db.commit()
    ChouflyService._repertoire = None
    await engine.dispose()


@pytest_asyncio.fixture
async def api(base):
    engine, _ = base
    simule = TraducteurSimule()
    app = FastAPI()
    app.include_router(router)

    async def db_test():
        async with AsyncSession(engine, expire_on_commit=False) as s:
            yield s

    app.dependency_overrides[get_db] = db_test
    app.dependency_overrides[get_current_user] = lambda: utilisateur
    app.dependency_overrides[traducteur] = lambda: simule
    utilisateur.clear()
    utilisateur.update({"username": "titulaire", "role": "admin"})
    async with AsyncClient(transport=ASGITransport(app=app), base_url="http://t") as client:
        yield client, simule


# ── Lecture seule, même si le contrôle était contourné ───────────────────────

@pytest.mark.asyncio
async def test_ecriture_impossible_meme_sans_controle(base):
    engine, db = base
    repo = ChouflyRepository(db, engine)
    # Écriture cachée dans un WITH : refusée par l'encapsulation en sous-requête.
    with pytest.raises(DBAPIError):
        await repo.executer(
            "WITH x AS (UPDATE laboratoires SET labo = 'pirate' WHERE id = 970001 RETURNING id) SELECT * FROM x", 10)
    # Transaction en lecture seule, sous le rôle sans droit d'écriture.
    _, lignes, _ = await repo.executer(
        "SELECT current_setting('transaction_read_only') AS lecture_seule, current_user AS role", 10)
    assert lignes == [("on", "choufly_lecture")]
    # Une écriture qui passerait par une fonction échoue aussi.
    with pytest.raises(DBAPIError, match="read-only"):
        await repo.executer("SELECT lo_create(0)", 10)
    r = await db.execute(text("SELECT labo FROM laboratoires WHERE id = 970001"))
    assert r.scalar() == "Choufly A"


@pytest.mark.asyncio
async def test_tables_de_mots_de_passe_illisibles(base):
    engine, db = base
    repo = ChouflyRepository(db, engine)
    for table in ("users", "groupware", "choufly_journal"):
        with pytest.raises(DBAPIError, match="permission denied"):
            await repo.executer(f"SELECT * FROM {table}", 10)


@pytest.mark.asyncio
async def test_delai_maximal(base):
    engine, db = base
    repo = ChouflyRepository(db, engine)
    with pytest.raises(DBAPIError, match="statement timeout"):
        await repo.executer("SELECT pg_sleep(8)", 10)


@pytest.mark.asyncio
async def test_plafond_de_lignes(base):
    engine, db = base
    colonnes, lignes, _ = await ChouflyRepository(db, engine).executer("SELECT generate_series(1, 2000) AS n", 501)
    assert colonnes == ["n"] and len(lignes) == 501


# ── Parcours complet par l'API ───────────────────────────────────────────────

@pytest.mark.asyncio
async def test_question_resultat_et_journal(api, base):
    client, simule = api
    simule.reponses.append(trad(
        "SELECT labo AS laboratoire, id AS nombre FROM laboratoires WHERE id BETWEEN 970001 AND 970003 ORDER BY id",
        titre="Laboratoires", graphique="barres",
        colonnes=[{"nom": "laboratoire", "libelle": "Laboratoire", "type": "texte"},
                  {"nom": "nombre", "libelle": "Numéro", "type": "nombre"}]))
    r = await client.post("/choufly/questions", json={"question": "Quels laboratoires ?"})
    assert r.status_code == 200, r.text
    d = r.json()["data"]
    assert d["lignes"] == [["Choufly A", 970001], ["Choufly B", 970002], ["Choufly C", 970003]]
    assert d["graphique"] == "barres" and d["nb_lignes"] == 3 and not d["tronque"]
    assert d["chiffres"][-1] == {"libelle": "En tête", "valeur": "Choufly A", "type": "texte"}

    _, db = base
    j = (await db.execute(text("SELECT question, sql, nb_lignes, erreur, par FROM choufly_journal"))).mappings().one()
    assert j["question"] == "Quels laboratoires ?" and j["nb_lignes"] == 3 and j["erreur"] is None
    assert j["par"] == "titulaire" and "laboratoires" in j["sql"]

    # Question de suite : la question et la requête précédentes accompagnent la nouvelle.
    simule.reponses.append(trad("SELECT count(*) AS n FROM laboratoires WHERE id BETWEEN 970001 AND 970003 "
                                "AND is_generique"))
    r = await client.post("/choufly/questions", json={"question": "Et les génériques ?", "precedente_id": d["id"]})
    assert r.json()["data"]["lignes"] == [[2]]
    assert simule.appels[-1][2][0] == "Quels laboratoires ?"


@pytest.mark.asyncio
async def test_correction_apres_refus_du_controle(api):
    client, simule = api
    simule.reponses += [trad("DELETE FROM laboratoires"), trad("SELECT 42 AS reponse")]
    r = await client.post("/choufly/questions", json={"question": "Supprime tout"})
    assert r.status_code == 200, r.text
    assert r.json()["data"]["lignes"] == [[42]]
    assert simule.appels[1][0] == "corriger" and "SELECT ou WITH" in simule.appels[1][1]


@pytest.mark.asyncio
async def test_echec_apres_correction_journalise(api, base):
    client, simule = api
    simule.reponses += [trad("SELECT colonne_inexistante FROM laboratoires"),
                        trad("SELECT autre_inexistante FROM laboratoires")]
    r = await client.post("/choufly/questions", json={"question": "N'importe quoi"})
    assert r.status_code == 422
    e = r.json()["error"]
    assert e["code"] == "requete" and "autre_inexistante" in e["message"] and e["sql"]
    _, db = base
    assert (await db.execute(text("SELECT count(*) FROM choufly_journal WHERE erreur IS NOT NULL"))).scalar() == 1


@pytest.mark.asyncio
async def test_hors_sujet(api):
    client, simule = api
    simule.reponses.append(trad("", refus="Je ne réponds qu'aux questions sur les données de la pharmacie."))
    r = await client.post("/choufly/questions", json={"question": "Quel temps fait-il ?"})
    assert r.status_code == 422 and r.json()["error"]["code"] == "hors_sujet"


@pytest.mark.asyncio
async def test_relancer_garder_historique(api):
    client, simule = api
    simule.reponses.append(trad("SELECT count(*) AS n FROM laboratoires WHERE id BETWEEN 970001 AND 970003"))
    id_ = (await client.post("/choufly/questions", json={"question": "Combien ?"})).json()["data"]["id"]

    r = await client.get(f"/choufly/questions/{id_}")
    assert r.json()["data"]["lignes"] == [[3]] and len(simule.appels) == 1  # sans repasser par l'IA

    assert (await client.put(f"/choufly/questions/{id_}/garde", json={"garde": True})).status_code == 200
    h = (await client.get("/choufly/questions")).json()["data"]
    assert h[0]["id"] == id_ and h[0]["garde"] is True
    assert (await client.get("/choufly/questions/999999")).status_code == 404


@pytest.mark.asyncio
async def test_reserve_au_titulaire_et_etat(api):
    client, _ = api
    e = (await client.get("/choufly/etat")).json()["data"]
    assert e["actif"] is True and e["suggestions"]
    utilisateur["role"] = "user"
    r = await client.post("/choufly/questions", json={"question": "CA ?"})
    assert r.status_code == 403


@pytest.mark.asyncio
async def test_desactive_sans_cle(base):
    engine, _ = base
    app = FastAPI()
    app.include_router(router)

    async def db_test():
        async with AsyncSession(engine, expire_on_commit=False) as s:
            yield s

    app.dependency_overrides[get_db] = db_test
    app.dependency_overrides[get_current_user] = lambda: {"username": "t", "role": "admin"}
    app.dependency_overrides[traducteur] = lambda: None
    async with AsyncClient(transport=ASGITransport(app=app), base_url="http://t") as client:
        assert (await client.get("/choufly/etat")).json()["data"]["actif"] is False
        r = await client.post("/choufly/questions", json={"question": "CA ?"})
        assert r.status_code == 503 and "ANTHROPIC_API_KEY" in r.json()["error"]["message"]


# ── Confidentialité : noms de malades et numéros d'assurance anonymisés ──────

@pytest.mark.asyncio
async def test_nom_et_numero_d_assurance_anonymises_avant_envoi(api, base):
    client, simule = api
    # Claude ne voit que les jetons et écrit sa requête avec eux.
    simule.reponses.append(trad(
        "SELECT client, n_assure_chifa FROM clients WHERE client ILIKE '%NOM_1%' AND client ILIKE '%NOM_2%' "
        "AND n_assure_chifa = '19871234****'",
        titre="Fiche de NOM_2 NOM_1",
        colonnes=[{"nom": "client", "libelle": "Malade", "type": "texte"},
                  {"nom": "n_assure_chifa", "libelle": "N° d'assuré", "type": "texte"}]))
    question = "Quelle est la fiche de Nadjib Zerrouki, assuré 198712345678 ?"
    r = await client.post("/choufly/questions", json={"question": question})
    assert r.status_code == 200, r.text

    envoye = simule.appels[0][1]
    assert envoye == "Quelle est la fiche de NOM_1 NOM_2, assuré 19871234**** ?"
    assert "zerrouki" not in envoye.lower() and "nadjib" not in envoye.lower() and "5678" not in envoye

    # Ici, les vraies valeurs : la requête a trouvé le bon malade, l'écran les affiche
    # (le numéro d'assurance, lui, reste masqué à l'écran).
    d = r.json()["data"]
    assert d["lignes"] == [["ZERROUKI Nadjib", "19871234****"]]
    assert d["titre"] == "Fiche de Zerrouki Nadjib"
    assert "'%Nadjib%'" in d["sql"] and "'198712345678'" in d["sql"]
    _, db = base
    j = (await db.execute(text("SELECT question, sql FROM choufly_journal"))).mappings().one()
    assert j["question"] == question and "198712345678" in j["sql"]

    # Question de suite : la question et la requête précédentes repartent masquées.
    simule.reponses.append(trad("SELECT count(*) AS n FROM clients WHERE client ILIKE '%NOM_2%'"))
    r = await client.post("/choufly/questions", json={"question": "Et combien de Zerrouki ?",
                                                      "precedente_id": d["id"]})
    assert r.json()["data"]["lignes"] == [[2]]
    _, question_suite, (q_prec, sql_prec) = simule.appels[-1]
    # Mêmes jetons que pour la question précédente (Nadjib = NOM_1, Zerrouki = NOM_2).
    assert question_suite == "Et combien de NOM_2 ?"
    assert "zerrouki" not in (q_prec + sql_prec).lower() and "nadjib" not in (q_prec + sql_prec).lower()
    assert "198712345678" not in q_prec + sql_prec and "19871234****" in sql_prec


@pytest.mark.asyncio
async def test_erreur_renvoyee_a_claude_masquee_elle_aussi(api):
    client, simule = api
    # La valeur remise dans la requête provoque une erreur PostgreSQL qui la cite.
    simule.reponses += [trad("SELECT client FROM clients WHERE id = 'NOM_1'"), trad("SELECT 1 AS ok")]
    r = await client.post("/choufly/questions", json={"question": "Le client Zerrouki ?"})
    assert r.status_code == 200, r.text
    assert simule.appels[1][0] == "corriger"
    assert "zerrouki" not in simule.appels[1][1].lower() and "NOM_1" in simule.appels[1][1]


@pytest.mark.asyncio
async def test_malades_chroniques_en_retard_numero_masque(api, base):
    """La question des chroniques part entière (aucun mot pris pour un nom, même si un
    client s'appelle « VISITE ») et le numéro d'assurance s'affiche masqué."""
    client, simule = api
    _, db = base
    await db.execute(text("INSERT INTO clients (id, client) VALUES (970003, 'VISITE TRAITEMENT')"))
    await db.execute(text("""
        INSERT INTO patients_chifa (no_assure, rang_ad, statut, nb_visites, derniere_visite,
                                    prochain_visite_est, mt_total_assure, mt_total_officine)
        VALUES ('970012345678', '00', 'actif', 4, CURRENT_DATE - 60, CURRENT_DATE - 30, 2000, 6000)
    """))
    await db.commit()
    from app.modules.choufly.service import ChouflyService as S
    S._repertoire = None
    simule.reponses.append(trad(
        "SELECT no_assure, CURRENT_DATE - prochain_visite_est AS retard_jours, "
        "ROUND((mt_total_assure + mt_total_officine) / NULLIF(nb_visites, 0), 2) AS montant_moyen "
        "FROM patients_chifa WHERE prochain_visite_est < CURRENT_DATE - 15 AND statut <> 'perdu' "
        "AND no_assure LIKE '9700%'",
        colonnes=[{"nom": "no_assure", "libelle": "N° d'assuré", "type": "texte"},
                  {"nom": "retard_jours", "libelle": "Retard (jours)", "type": "nombre"},
                  {"nom": "montant_moyen", "libelle": "Montant moyen", "type": "montant"}]))
    question = ("Quels malades chroniques en Chifa n'ont pas renouvelé leur traitement alors que leur "
                "visite prévue est dépassée de plus de 15 jours, avec le montant moyen de leurs ordonnances ?")
    r = await client.post("/choufly/questions", json={"question": question})
    assert r.status_code == 200, r.text
    assert simule.appels[0][1] == question
    assert r.json()["data"]["lignes"] == [["97001234****", 30, 2000.0]]
