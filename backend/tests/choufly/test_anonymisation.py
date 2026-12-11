"""Anonymisation de ce qui part vers Claude : noms de malades et numéros d'assurance."""
from app.modules.choufly.anonymisation import Masque, Repertoire, normaliser, pseudonymiser_resultat
from app.modules.choufly.securite import valider_sql

REPERTOIRE = Repertoire(
    noms_patients=["BENALI MOHAMED", "Ben-Youcef Amina", "SAIDI Karim", "O'NEIL Sara", "CLIENT DIVERS", "ATLAS"],
    exclus=["SARA", "sorties", "id_client", "n_assure_chifa", "Atlas Santé"],
)


def test_noms_de_malades_masques_mot_par_mot_et_rendus():
    m = Masque(REPERTOIRE)
    envoye = m.masquer("Combien a acheté Mohamed Benali en novembre, et Karim Saïdi ?")
    assert envoye == "Combien a acheté NOM_1 NOM_2 en novembre, et NOM_3 NOM_4 ?"
    for mot in ("mohamed", "benali", "karim", "saidi"):
        assert mot not in normaliser(envoye)
    # Le même mot garde le même jeton, quels que soient l'ordre et l'écriture.
    assert m.masquer("et BENALI MOHAMED ?") == "et NOM_2 NOM_1 ?"
    # Claude répond avec les jetons ; la requête retrouve les vraies valeurs, dans les chaînes.
    sql = "SELECT SUM(montant) FROM sorties WHERE client ILIKE '%NOM_1%' AND client ILIKE '%nom_2%'"
    assert m.restaurer_sql(sql) == (
        "SELECT SUM(montant) FROM sorties WHERE client ILIKE '%Mohamed%' AND client ILIKE '%Benali%'")
    assert m.restaurer("Achats de NOM_1 NOM_2") == "Achats de Mohamed Benali"


def test_numero_d_assurance_quatre_derniers_chiffres_en_etoiles():
    m = Masque(REPERTOIRE)
    assert m.masquer("Remboursements de l'assuré 123456789012 ce mois") == (
        "Remboursements de l'assuré 12345678**** ce mois")
    assert m.restaurer_sql("SELECT * FROM factures_chifa WHERE no_assure = '12345678****'") == (
        "SELECT * FROM factures_chifa WHERE no_assure = '123456789012'")
    # Un montant n'est pas un numéro d'assurance ; les petits nombres non plus.
    assert m.masquer("plus de 25000000 DA sur 30 jours") == "plus de 25000000 DA sur 30 jours"


def test_deux_numeros_qui_commencent_pareil_ne_se_confondent_pas():
    m = Masque(REPERTOIRE)
    deux = m.masquer("123456780000 et 123456789999")
    assert deux == "12345678**** et 12345678****2"
    assert m.restaurer(deux) == "123456780000 et 123456789999"


def test_mots_courants_produits_employes_et_colonnes_jamais_masques():
    m = Masque(REPERTOIRE)
    # « Sara » est une employée ; « client », « divers » : du vocabulaire ;
    # « Atlas » : un laboratoire ; les colonnes de la base non plus.
    texte = "Ventes de Sara au client divers, labo Atlas, colonne id_client et n_assure_chifa"
    assert m.masquer(texte) == texte


def test_noms_composes_et_apostrophes():
    m = Masque(REPERTOIRE)
    assert m.masquer("ordonnances de Amina Ben-Youcef") == "ordonnances de NOM_1 NOM_2"
    assert m.masquer("et O'Neil ?") == "et NOM_3 ?"
    # L'apostrophe d'un nom est doublée dans la chaîne SQL : pas d'injection.
    assert m.restaurer_sql("SELECT 1 WHERE client ILIKE '%NOM_3%'") == "SELECT 1 WHERE client ILIKE '%O''Neil%'"


def test_jeton_hors_chaine_jamais_remplace():
    m = Masque(REPERTOIRE)
    m.masquer("Mohamed Benali")
    # Hors chaîne, le jeton reste : la requête échouera plutôt que d'exécuter du texte.
    assert m.restaurer_sql("SELECT NOM_1 FROM t WHERE x = 'NOM_1' -- NOM_2") == (
        "SELECT NOM_1 FROM t WHERE x = 'Mohamed' -- NOM_2")
    # Jeton inconnu : laissé tel quel ; une colonne « nom_cvm » n'est pas un jeton.
    assert m.restaurer_sql("SELECT nom_cvm FROM clients WHERE client = 'NOM_9'") == (
        "SELECT nom_cvm FROM clients WHERE client = 'NOM_9'")


def test_requete_precedente_masquee_sans_toucher_au_sql():
    m = Masque(REPERTOIRE)
    sql = "SELECT s.client, SUM(sp.qte_sortie) FROM sorties s WHERE s.client ILIKE '%BENALI%' GROUP BY s.client"
    assert m.masquer(sql) == (
        "SELECT s.client, SUM(sp.qte_sortie) FROM sorties s WHERE s.client ILIKE '%NOM_1%' GROUP BY s.client")


def test_nom_qui_ressemble_a_un_mot_cle_accepte_une_fois_remis():
    m = Masque(Repertoire(["LOCK Samir"]))
    assert m.masquer("ventes de Samir Lock") == "ventes de NOM_1 NOM_2"
    reel = m.restaurer_sql(valider_sql("SELECT * FROM sorties WHERE client ILIKE '%NOM_2%'"))
    assert reel == "SELECT * FROM sorties WHERE client ILIKE '%Lock%'"
    assert valider_sql(reel) == reel     # relance depuis le journal : acceptée aussi


def test_sans_nom_connu_rien_ne_change():
    m = Masque(Repertoire([]))
    assert m.masquer("CA du mois dernier") == "CA du mois dernier"
    assert m.restaurer_sql("SELECT 'x'") == "SELECT 'x'"


def test_ni_nom_de_malade_ni_numero_d_assurance_dans_le_resultat():
    noms = ["client", "no_assure", "medicaments", "beneficiaire_libre", "nb_clients", "type_client", "montant"]
    lignes = [
        ("BENALI MOHAMED", "198712345678", "DOLIPRANE", "Saidi Karim", 3, "Chifa", 1200),
        ("benali mohamed", 198712345678, "Atlas Santé", None, 12, "Libre", 5),
        ("SAIDI KARIM", "199001112222", "Sara", "x", 1, "Chifa", 7),
    ]
    assert pseudonymiser_resultat(noms, lignes, REPERTOIRE) == [
        ("Malade 1", "Malade 2", "DOLIPRANE", "Malade 3", 3, "Chifa", 1200),
        ("Malade 1", "Malade 2", "Atlas Santé", None, 12, "Libre", 5),
        ("Malade 3", "Malade 4", "Sara", "Malade 5", 1, "Chifa", 7),
    ]
    # Hors colonne de malade : un nom de malade ou un numéro seul est remplacé quand même ;
    # un produit, un employé, un montant restent.
    assert pseudonymiser_resultat(["concat", "produit", "vendeur", "ca"],
                                  [("Mohamed Benali", "DOLIPRANE", "Sara", 198712345678)], REPERTOIRE) == [
        ("Malade 1", "DOLIPRANE", "Sara", 198712345678)]
    assert pseudonymiser_resultat(["code"], [("198712345678",)]) == [("Malade 1",)]
