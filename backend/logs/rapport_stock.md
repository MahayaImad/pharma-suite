# Vérification du module stock — 2026-11-10

## 1. Données

- Vue `mv_stock_produits` calculée : **oui**
- Vue rafraîchie par `--rafraichir`

**Volumes**

| table | lignes |
|---|---|
| nomenclature_classification | 172 |
| inventaires | 0 |
| previsions_demande | 0 |
| parametres_stock | 0 |
| historique_stock_jour | 0 |
| nomenclature | 9184 |
| instance_produits | 7991 |
| inventaires_produits | 27872 |
| entrees_produits (lots) | 55238 |
| sorties_produits | 563105 |

**Périodes couvertes**

| colonne | debut | fin | sans_date |
|---|---|---|---|
| sorties_produits.date | 2022-01-16 | 2026-11-10 | 0 |
| entrees_produits.date_entree | 2023-01-01 | 2026-11-10 | 0 |

**Stock (vue mv_stock_produits)**

| produits | en_stock | a_zero | negatifs | unites | valeur_achat |
|---|---|---|---|---|---|
| 9184 | 2354 | 6830 | 0 | 34977 | 15901794.47 |

**Produits actifs (en stock, ou vendus dans les 12 mois)**

| actifs | actifs_en_stock | actifs_en_rupture | inactifs | en_stock_sans_vente_12m | jamais_vendus |
|---|---|---|---|---|---|
| 3619 | 2354 | 1265 | 5565 | 286 | 3611 |

**Prix de vente (pris sur les lots)**

| avec_prix | sans_prix | actifs_sans_prix | en_stock_sans_prix | valeur_stock_achat | valeur_stock_vente |
|---|---|---|---|---|---|
| 5890 | 3294 | 1 | 1 | 15901794.43 | 19831127.42 |

**Stock de la fiche produit (nomenclature.stock) contre somme des lots**

| identiques | differents | ecart_total_unites |
|---|---|---|
| 6830 | 2354 | 34977 |

**Lots (entrees_produits)**

| lots | avec_stock | stock_negatif | en_stock_bloques | en_stock_sans_date_peremption | en_stock_perimes | en_stock_perimant_3_mois |
|---|---|---|---|---|---|---|
| 55238 | 4310 | 2 | 0 | 504 | 0 | 77 |

**Format de `entrees_produits.peremption`**

| forme | lignes |
|---|---|
| MM/YY | 51437 |
| vide | 3798 |
| YYYY-MM… | 2 |
| autre (longueur 1) | 1 |

**Format de `sorties_produits.peremption`**

| forme | lignes |
|---|---|
| MM/YY | 509751 |
| vide | 53327 |
| YYYY-MM… | 27 |

**Format de `instance_produits.peremption`**

| forme | lignes |
|---|---|
| MM/YY | 7941 |
| vide | 50 |

**`entrees_produits` : peremption (texte) contre peremption_date**

| date_remplie | texte_seul | aucune |
|---|---|---|
| 51438 | 2 | 3798 |

**Lignes orphelines (produit absent de la nomenclature)**

| table | sans_id_nom | id_nom_inconnu |
|---|---|---|
| entrees_produits | 0 | 0 |
| sorties_produits | 0 | 2619 |

**Types de sortie (sorties_produits.type_sortie)**

| type_sortie | lignes |
|---|---|
| V | 563105 |

**Fiches produit : champs de pilotage**

| produits | archives | sans_segment_abc | sans_segment_xyz | sans_disponibilite | sans_categorie | sans_etagere | avec_seuil_alerte | psychotropes | sans_de_equiv |
|---|---|---|---|---|---|---|---|---|---|
| 9184 | 0 | 9184 | 9184 | 0 | 9184 | 9184 | 1979 | 70 | 6425 |

**Répartition `nomenclature.segment_abc`**

| valeur | produits |
|---|---|
| ∅ | 9184 |

**Répartition `nomenclature.segment_xyz`**

| valeur | produits |
|---|---|
| ∅ | 9184 |

**Répartition `nomenclature.disponibilite`**

| valeur | produits |
|---|---|
| oui | 9184 |

**Répartition `nomenclature.categorie`**

| valeur | produits |
|---|---|
| ∅ | 9184 |

**Format des heures de vente (attendu HH:MM:SS)**

| conformes | vides | autres |
|---|---|---|
| 298890 | 0 | 0 |

**Inventaires**

| inventaires | inventaires_valides | lignes | inventaires_references | avec_id_nom | avec_id_produit | avec_stock_reel | avec_quantite_physique |
|---|---|---|---|---|---|---|---|
| 0 | 0 | 27872 | 1 | 0 | 27872 | 0 | 27872 |

**Laboratoires**

| laboratoires | marques_generiques |
|---|---|
| 130 | 0 |

## 2. Routes GET de /api/v1/stock

| Route | Code | Durée | Réponse |
|---|---|---|---|
| `/products` | ✅ 200 | 0.03s | {total=9184; limit=50; offset=0; items: liste de 50 × {id [2…10343], nom, dci, dosage, forme_abr, famille, labo, prix_vente [0…6383.92], prix_achat_moyen [0…4376.9], stock [0…45], qte_alerte [0…1], psychotrope [0…2], conditionnement, code_barre_original, archive, segment_abc (50 nuls), segment_xyz (50 nuls), disponibilite, categorie (50 nuls), actif, derniere_vente (21 nuls)}} |
| `/products?in_stock_only=true&limit=200` | ✅ 200 | 0.03s | {total=2354; limit=200; offset=0; items: liste de 200 × {id [13…10487], nom, dci, dosage, forme_abr, famille, labo, prix_vente [15…8500], prix_achat_moyen [0…4689.66], stock [1…606], qte_alerte [0…30], psychotrope [0…2], conditionnement, code_barre_original, archive, segment_abc (200 nuls), segment_xyz (200 nuls), disponibilite, categorie (200 nuls), actif, derniere_vente (13 nuls)}} |
| `/products?segment_abc=A` | ✅ 200 | 0.01s | {total=0; limit=50; offset=0; items: liste vide} |
| `/products?disponibilite=rupture` | ✅ 200 | 0.01s | {total=0; limit=50; offset=0; items: liste vide} |
| `/products?actif=true` | ✅ 200 | 0.02s | {total=3619; limit=50; offset=0; items: liste de 50 × {id [5…10423], nom, dci, dosage, forme_abr, famille, labo, prix_vente [70…5252.26], prix_achat_moyen [0…4622.5], stock [0…45], qte_alerte [0…1], psychotrope [0…2], conditionnement, code_barre_original, archive, segment_abc (50 nuls), segment_xyz (50 nuls), disponibilite, categorie (50 nuls), actif, derniere_vente}} |
| `/products?actif=false` | ✅ 200 | 0.02s | {total=5565; limit=50; offset=0; items: liste de 50 × {id [2…9756], nom, dci, dosage, forme_abr, famille, labo, prix_vente [0…6383.92], prix_achat_moyen [0…0], stock [0…0], qte_alerte [0…1], psychotrope [0…2], conditionnement, code_barre_original, archive, segment_abc (50 nuls), segment_xyz (50 nuls), disponibilite, categorie (50 nuls), actif, derniere_vente (25 nuls)}} |
| `/products?psychotrope=1` | ✅ 200 | 0.02s | {total=70; limit=50; offset=0; items: liste de 50 × {id [141…10504], nom, dci, dosage, forme_abr, famille, labo, prix_vente [0…5637.5], prix_achat_moyen [0…3582.92], stock [0…55], qte_alerte [0…6], psychotrope [1…1], conditionnement, code_barre_original, archive, segment_abc (50 nuls), segment_xyz (50 nuls), disponibilite, categorie (50 nuls), actif, derniere_vente (22 nuls)}} |
| `/instances` | ✅ 200 | 0.06s | {total=7991; limit=50; offset=0; items: liste de 50 × {id [27…132442], id_nom [33…10033], nom, famille, lot, peremption, echeance, qte_sortie [1…8], prix_vente [96.19…1612.96], prix_achat_ttc [64.13…1342.05], psychotrope [0…0], utilisateur}} |
| `/alerts?alert_type=all` | ✅ 200 | 0.02s | {total=1320; limit=100; offset=0; items: liste de 100 × {id [12…8842], nom, dci, forme_abr, famille, stock [0…0], qte_alerte [0…27], alert_level}} |
| `/alerts?alert_type=rupture` | ✅ 200 | 0.02s | {total=1256; limit=100; offset=0; items: liste de 100 × {id [12…8842], nom, dci, forme_abr, famille, stock [0…0], qte_alerte [0…27], alert_level}} |
| `/alerts?alert_type=alerte` | ✅ 200 | 0.02s | {total=64; limit=100; offset=0; items: liste de 64 × {id [50…7314], nom, dci, forme_abr, famille, stock [1…48], qte_alerte [2…54], alert_level}} |
| `/familles` | ✅ 200 | 0.01s | liste de 9 × {id [1…15], famille} |
| `/formes` | ✅ 200 | 0.01s | liste de 492 × {id [1…492], forme, forme_abr} |
| `/classifications` | ✅ 200 | 0.33s | liste de 172 × {id [1…172], prefix, niveau [1…2], designation, etagere (172 nuls), categorie (172 nuls), employe_id (172 nuls), employe_nom (172 nuls), employe_prenom (172 nuls), employe_effectif_id (172 nuls), employe_effectif_nom (172 nuls), employe_effectif_prenom (172 nuls), employe_herite, nb_produits [0…391], valeur_stock [0…2.66336e+06]} |
| `/classifications/etageres` | ✅ 200 | 0.01s | liste vide |
| `/laboratoires` | ✅ 200 | 0.01s | liste de 130 × {id [2…322], labo, is_generique} |
| `/kpis/rotation` | ✅ 200 | 0.10s | {annee=2026; mois=11; global: {qte_vendue=4676; stock_total=34977; valeur_stock=1.59018e+07; rotation=0.134}; par_employe: liste vide} |
| `/kpis/rotation?annee=2026&mois=11` | ✅ 200 | 0.10s | {annee=2026; mois=11; global: {qte_vendue=4676; stock_total=34977; valeur_stock=1.59018e+07; rotation=0.134}; par_employe: liste vide} |
| `/kpis/segments` | ✅ 200 | 0.25s | {abc: liste de 1 × {segment, nb_produits [9184…9184], valeur_stock [1.59018e+07…1.59018e+07], ca_12m [1.12978e+08…1.12978e+08], pct_produits [100…100], pct_ca [100…100]}; xyz: liste de 1 × {segment, nb_produits [9184…9184], pct_produits [100…100]}; matrice: liste de 1 × {abc, xyz, nb_produits [9184…9184]}} |
| `/kpis/categories` | ✅ 200 | 0.01s | liste vide |
| `/kpis/performance-categories` | ✅ 200 | 0.01s | liste vide |
| `/psychotropes/historique` | ✅ 200 | 0.08s | liste de 23 × {id_nom [141…10504], nom, dci, stock_actuel [0…55], historique} |
| `/psychotropes/snapshot?date=2026-11-10` | ✅ 200 | 0.01s | liste de 70 × {id_nom [141…10504], nom, dci, stock_a_date [0…55]} |
| `/dashboard/lots?type=rupture` | ✅ 200 | 0.04s | liste de 200 × {id [5…10472], nom, famille, dci, forme_abr, segment_abc (200 nuls), segment_xyz (200 nuls), disponibilite, qte_alerte [0…25], prix_vente [20…81825.5], stock [0…0]} |
| `/dashboard/lots?type=alerte` | ✅ 200 | 0.02s | liste de 65 × {id [50…7314], nom, famille, dci, forme_abr, segment_abc (65 nuls), segment_xyz (65 nuls), disponibilite, qte_alerte [2…54], prix_vente [100…4533.71], stock [1…48]} |
| `/dashboard/lots?type=peremption_3m` | ✅ 200 | 0.05s | liste de 77 × {id [18310…55409], id_nom [33…10130], lot, nom, famille, dci, forme_abr, segment_abc (77 nuls), segment_xyz (77 nuls), peremption, peremption_date, stock_lot [1…70], prix_achat [0…7483.33], fournisseur} |
| `/dashboard/lots?type=peremption_6m` | ✅ 200 | 0.05s | liste de 151 × {id [7454…55948], id_nom [33…10495], lot, nom, famille, dci, forme_abr, segment_abc (151 nuls), segment_xyz (151 nuls), peremption, peremption_date, stock_lot [1…243], prix_achat [0…68187.9], fournisseur} |
| `/dashboard/lots?type=peremption_9m` | ✅ 200 | 0.05s | liste de 163 × {id [14753…55924], id_nom [30…10515], lot, nom, famille, dci, forme_abr, segment_abc (163 nuls), segment_xyz (163 nuls), peremption, peremption_date, stock_lot [1…110], prix_achat [0…7249.99], fournisseur} |
| `/dashboard/lots?type=surstock` | ✅ 200 | 0.15s | liste de 200 × {id [38…10512], nom, famille, dci, forme_abr, segment_abc (200 nuls), segment_xyz (200 nuls), qte_alerte [0…5], prix_vente [30…81825.5], stock [2…243], mois_stock [20…1272]} |
| `/products/2069` | ✅ 200 | 0.00s | {id=2069; nom: texte; dci: texte; dosage: texte; forme: texte; forme_abr: texte; famille: texte; labo: texte; prix_vente=111.27; prix_achat_moyen=77.748; stock=228; qte_alerte=34; psychotrope=0; conditionnement: texte; code_barre_original: texte; desactiv_alrt_rup=0; ord_trois_souche=0; de_equiv: texte; remb_cvm=1; cls_trp: texte; actif=True; derniere_vente: texte; qte_vendue_12m=973} |
| `/products/2069/lots` | ✅ 200 | 0.01s | liste de 26 × {id [52228…55797], lot, peremption, peremption_date, stock [1…90], qte_entree [5…90], prix_achat [73.91…86.75], prix_vente [110.87…130.12], fournisseur, date_entree, num_bl, bloque [0…0]} |
| `/products/2069/lots?in_stock_only=false` | ✅ 200 | 0.01s | liste de 148 × {id [666…55797], lot, peremption, peremption_date, stock [0…90], qte_entree [1…480], prix_achat [67.49…132.14], prix_vente [101.24…132.14], fournisseur, date_entree, num_bl, bloque [0…0]} |
| `/psychotropes/historique?id_nom=141` | ✅ 200 | 0.01s | liste de 1 × {id_nom [141…141], nom, dci, stock_actuel [1…1], historique} |
| `/classifications/01/products` | ✅ 200 | 0.01s | liste de 62 × {id [12…10114], nom, dci, dosage, forme_abr, famille, prix_vente [0…998.5], stock [0…79], prix_achat_moyen [0…832.08], qte_alerte [0…13]} |

Routes non appelées, parce qu'elles écrivent : `POST /refresh-cache`, `POST /segmentation/run`, `POST /classifications/reimport`, `POST /classifications/auto-categorize`, et les trois `PATCH`.

## Bilan

**34 route(s) sur 34 répondent 200.**
