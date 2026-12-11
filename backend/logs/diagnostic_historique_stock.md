# Diagnostic de l'historique du stock

## 1. Entrées par type

| type | lignes | quantité totale | lignes à quantité < 0 |
|---|---:|---:|---:|
| A | 55155 | 875253 | 0 |
| AV | 123 | 1319 | 0 |

Achats et échanges reçus (`type_achat`) :

- `Facture` : 31857 lignes, dont 778 à prix d'achat nul
- `BL` : 22345 lignes, dont 485 à prix d'achat nul
- `E` : 950 lignes, dont 0 à prix d'achat nul
- `R` : 123 lignes, dont 1 à prix d'achat nul
- `I` : 3 lignes, dont 2 à prix d'achat nul

## 2. Ventes des 12 derniers mois et numéro de lot

- lignes de vente : 120851
- sans numéro de lot : 29127 (24,1 %)
- lot retrouvé parmi les entrées : 120284 (99,5 %)

## 3. Échanges et inventaires

- échanges type ES : 193 lignes, quantité 875 (12 mois)
- lignes d'inventaire : 27876 (du 1999-11-30 au 2026-11-11)
- ajustements sur 12 mois : 4163 lignes, +4545 / -14434 unités, 1316 sans numéro de lot

### Clé produit des lignes d'inventaire (12 mois)

Hypothèses pour rattacher une ligne d'inventaire à son lot : `id_produit` = ligne de lot (`entrees_produits.id`), l'identifiant de ligne de stock partagé (`entrees_produits.id_produit`), ou le produit (`nomenclature.id`). La bonne retrouve le même nom et le même numéro de lot.

- lignes : 6937 ; id_nom vide 100,0 % ; id_produit vide 0,0 %
- code-barres des lots : 55021 distincts pour 55262 lignes (99,6 % uniques)
- code-barres (entrees_produits.code_barre) : trouvée 99,9 %, même numéro de lot 99,7 %, même nom 99,7 %
- ligne de lot (entrees_produits.id) : trouvée 99,9 %, même numéro de lot 99,8 %, même nom 99,9 %
- ligne de stock (entrees_produits.id_produit) : trouvée 0,2 %, même numéro de lot 0,2 %, même nom 0,2 %
- produit (nomenclature.id) : trouvé 1,6 %, même nom 0,0 %

### Ventes rattachées à leur lot par `id_produit` = `entrees_produits.id` (12 mois)

- ligne de lot du même produit retrouvée : 99,5 %
- quand la vente a un numéro de lot, c'est le même : 100,0 %
- ventes sans numéro de lot rattachées par id_produit : 98,1 %

### Ventes et identifiant de ligne de stock partagé (12 mois)

- ventes dont id_produit retrouve une ligne de stock du même produit : 0,1 %
- parmi les 29127 ventes sans numéro de lot : 0,0 %

### Motifs des ajustements (12 mois)

| motif | lignes | unités en plus | unités en moins |
|---|---:|---:|---:|
| Autre | 3984 | 4497 | -13124 |
| Péremption | 164 | 37 | -1273 |
| Casse | 14 | 11 | -36 |
| Vol | 1 | 0 | -1 |

Produits jamais vendus mais ajustés à la baisse (consommables donnés probables) : 44 produits, 1764 unités

## 4. Les méthodes sur les 150 produits les plus vendus (12 mois)

| méthode | jours à stock négatif | produits touchés | médiane des jours en rupture |
|---|---:|---:|---:|
| par produit, avoirs ignorés | 9,9 % | 95 / 150 | 16 j |
| par produit, avoirs en sortie | 8,7 % | 95 / 150 | 15 j |
| par lot, ventes seules | 0,3 % | 2 / 150 | 0 j |
| par lot, tous les mouvements | 0,3 % | 2 / 150 | 0 j |

Accord « par lot, ventes seules » / « par lot, tous les mouvements » sur les jours de rupture : 99,7 %