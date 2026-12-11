"""Contrôle des requêtes de Choufly (sans base)."""
import pytest

from app.modules.choufly.securite import RequeteRefusee, encapsuler, valider_sql
from app.modules.choufly.service import chiffres_cles, colonnes_presentees, graphique_possible


@pytest.mark.parametrize("sql", [
    "SELECT 1",
    "select nom, stock from nomenclature where stock <= 0;",
    "WITH v AS (SELECT 1 AS x) SELECT x FROM v",
    "SELECT nom FROM nomenclature ORDER BY nom FETCH FIRST 5 ROWS ONLY",
    "SELECT updated_at, offset_x FROM t",  # mots qui contiennent update/set
])
def test_lectures_acceptees(sql):
    assert valider_sql(sql).lower().startswith(("select", "with"))


@pytest.mark.parametrize("sql,motif", [
    ("", "vide"),
    ("DELETE FROM sorties", "SELECT ou WITH"),
    ("SELECT 1; DELETE FROM sorties", "Une seule"),
    ("SELECT 1; SELECT 2", "Une seule"),
    ("WITH x AS (DELETE FROM sorties RETURNING *) SELECT * FROM x", "DELETE"),
    ("SELECT * INTO copie FROM sorties", "INTO"),
    ("SELECT set_config('role', 'postgres', true)", "set_config"),
    ("SELECT pg_sleep(10)", "pg_sleep"),
    ("SELECT pg_read_file('/etc/passwd')", "pg_read_file"),
    ("SELECT * FROM pg_catalog.pg_authid", "pg_catalog"),
    ("SELECT query_to_xml('select 1', true, true, '')", "query_to_xml"),
    ("SELECT nextval('sorties_id_seq')", "nextval"),
    ("SELECT lo_import('/etc/passwd')", "lo_import"),
    ("SELECT * FROM dblink('x', 'y')", "dblink"),
    ('SELECT U&"\\0070g_sleep"(1)', "U&"),
    ("SELECT $$x$$", "U& ou \\$"),
    ("SELECT * FROM information_schema.tables", "information_schema"),
    ("select 1 for update", "UPDATE"),
])
def test_requetes_refusees(sql, motif):
    with pytest.raises(RequeteRefusee, match=motif):
        valider_sql(sql)


def test_encapsuler_protege_du_commentaire_final():
    sql = encapsuler("SELECT 1 -- fin", 501)
    assert sql.splitlines()[-1] == ") AS choufly LIMIT 501"


def test_colonnes_types_deduits():
    cols = colonnes_presentees(["labo", "ca"], [{"nom": "labo", "libelle": "Laboratoire", "type": "texte"}],
                               [("Saidal", 10), ("Biopharm", 5)])
    assert cols == [{"nom": "labo", "libelle": "Laboratoire", "type": "texte"},
                    {"nom": "ca", "libelle": "Ca", "type": "nombre"}]


def test_chiffres_cles_et_graphique():
    cols = [{"nom": "labo", "libelle": "Laboratoire", "type": "texte"},
            {"nom": "ca", "libelle": "CA", "type": "montant"}]
    lignes = [("Saidal", 812400), ("Biopharm", 604150), ("Sanofi", 488900)]
    assert chiffres_cles(cols, lignes) == [
        {"libelle": "Total · CA", "valeur": 1905450.0, "type": "montant"},
        {"libelle": "Moyenne · CA", "valeur": 635150.0, "type": "montant"},
        {"libelle": "En tête", "valeur": "Saidal", "type": "texte"},
    ]
    assert chiffres_cles(cols, lignes[:1]) == []
    assert graphique_possible("barres", cols, 3) == "barres"
    assert graphique_possible("barres", cols, 1) == "aucun"
    assert graphique_possible("courbe", list(reversed(cols)), 3) == "aucun"


# ── Chaînes, commentaires : le contenu d'une chaîne est inerte ───────────────

def test_mot_cle_dans_une_chaine_accepte():
    sql = "SELECT * FROM clients WHERE client ILIKE '%Lock Set%' OR client = 'Delete ''Do'''"
    assert valider_sql(sql) == sql


def test_quote_dans_un_commentaire_ne_cache_rien():
    with pytest.raises(RequeteRefusee, match="pg_read_file"):
        valider_sql("SELECT 1 -- it's\n, pg_read_file('/etc/passwd')")


@pytest.mark.parametrize("sql", [
    "SELECT E'abc'",
    "SELECT 1 /* commentaire */",
    "SELECT 'non fermée",
    'SELECT "non ferme FROM t',
])
def test_ecritures_ambigues_refusees(sql):
    with pytest.raises(RequeteRefusee):
        valider_sql(sql)


def test_point_virgule_dans_une_chaine_accepte_mais_pas_dehors():
    assert valider_sql("SELECT 'a;b'") == "SELECT 'a;b'"
    with pytest.raises(RequeteRefusee):
        valider_sql("SELECT 'a'; SELECT 2")
