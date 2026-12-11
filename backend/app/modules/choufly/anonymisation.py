"""Anonymisation de ce qui part vers Claude (confidentialité patient).

Avant l'envoi, dans la question, la question et la requête précédentes et les
messages d'erreur :
- chaque mot d'un nom de malade connu de la base devient un jeton : « Mohamed
  Benali » part comme « NOM_1 NOM_2 » (le même mot garde le même jeton, dans
  n'importe quel ordre) : Claude peut chercher chaque mot séparément, comme la
  base range souvent le nom avant le prénom ;
- les numéros d'assurance (8 chiffres ou plus) perdent leurs quatre derniers
  chiffres : « 123456789012 » devient « 12345678**** ».

Claude écrit sa requête avec ces jetons ; on remet les vraies valeurs ici, dans
les chaînes de la requête seulement (apostrophes doublées), juste avant de
l'exécuter. La requête trouve donc le bon malade sans que son nom sorte.

Les noms viennent des tables de malades (`Repertoire`, relu toutes les heures).
On écarte les mots qui sont aussi des produits, des laboratoires, des employés,
des colonnes de la base ou du vocabulaire courant : « ventes de Sara » ou
« Doliprane » ne doivent pas devenir NOM_1. Revers assumé : un malade qui
porte le nom d'un employé n'est pas masqué.
"""
from __future__ import annotations

import re
import unicodedata
from typing import Iterable

from app.modules.choufly.securite import decouper

JETON = "NOM_{}"
_RE_JETON = re.compile(r"NOM_(\d+)\b", re.IGNORECASE)

# Un mot : des lettres, avec apostrophe ou trait d'union internes (Ben-Ali, O'Neil).
_RE_MOT = re.compile(r"[^\W\d_]+(?:['’-][^\W\d_]+)*")
# Un numéro d'assurance : 8 à 20 chiffres d'un bloc, pas un montant (« … DA »).
_RE_NUMERO = re.compile(r"(?<![\d.,*])(\d{8,20})(?![\d.,*])(?!\s*(?:da|dzd|dinars?)\b)", re.IGNORECASE)

LONGUEUR_MIN = 3

# Vocabulaire des questions : jamais pris pour un nom.
MOTS_COMMUNS = frozenset("""
le la les de des du un une et ou en au aux pour par sur dans avec sans sous entre chez vers
que qui quoi quel quelle quels quelles combien comment pourquoi quand est sont etait ont avait
mois semaine semaines jour jours annee annees ans hier aujourd demain dernier derniere derniers
dernieres prochain prochaine precedent precedente ce cet cette ces mon ma mes son sa ses leur
leurs notre nos votre vos plus moins tous tout toute toutes chaque autre autres meme depuis
avant apres pendant fois par entre donne donner affiche afficher liste lister montre montrer
vente ventes vendu vendus vendue vendues stock stocks produit produits client clients malade
malades patient patients achat achats achete commande commandes chiffre affaires total totaux
moyenne moyen moyens marge marges employe employes caisse chifa cnas cvm casnos assure assures
assurance numero numeros top meilleur meilleurs meilleure pire fournisseur fournisseurs
laboratoire laboratoires labo labos generique generiques princeps rupture ruptures lot lots
peremption perime perimes janvier fevrier mars avril mai juin juillet aout septembre octobre
novembre decembre lundi mardi mercredi jeudi vendredi samedi dimanche ordonnance ordonnances
credit credits dette dettes avance avances montant montants quantite quantites boite boites
prix tarif remise remboursement rembourse facture factures bordereau bordereaux rejet rejets
divers passager passagers comptoir anonyme inconnu client
chronique chroniques maladie maladies traitement traitements visite visites prevue prevu prevues
prevus renouvele renouvelee renouveles renouvelees renouveler renouvellement depasse depassee
depasses depassees depasser retard retards attente attendu attendue relance relancer rappeler
alors pas moi toi lui elle eux nous vous ils elles ont avoir etre fait faire font sont non oui
ne ni mais car donc puis aussi encore deja jamais toujours souvent seulement surtout tres trop
peu beaucoup assez bien mal bon bonne bons bonnes grand grande grands grandes petit petite
nouveau nouveaux nouvelle nouvelles ancien anciens ancienne anciennes premier premiere premiers
quelque quelques plusieurs aucun aucune ceux celles celui celle ici voici voila comme ainsi
chiffre chiffres chiffree masque masquee etoile etoiles cache cachee nombre nombres valeur
valeurs taux part parts pourcentage pourcent evolution compare comparer comparaison difference
semestre trimestre trimestres periode periodes date dates heure heures matin soir nuit garde
gardes ferie feries ramadan aid famille familles categorie categories classe classes dci dosage
forme marque marques medicament medicaments ordonnancier assurance centre centres beneficiaire
beneficiaires conjoint enfant enfants rang perdu perdus dormant dormants actif actifs inactif
occasionnel occasionnels fidele fideles frequence passage passages dernierement recemment
benefice benefices recette recettes depense depenses encaisse encaisses paye payes impaye
impayes reste restant restants manque manquant manquants livraison livraisons livre livree
inventaire comptage comptages ecart ecarts paie salaire salaires prime primes poste postes
servi servis servie servies sert servir dispense dispenses delivre delivres hypertendu hypertendus
hypertendue hypertendues hypertension diabetique diabetiques diabete asthmatique asthmatiques
asthme cardiaque cardiaques epileptique epileptiques epilepsie cancereux cancer insuffisant
insuffisants renal renaux thyroide thyroidien cholesterol tension glycemie insuline
""".split()) | frozenset("""
select from where and not group order having limit offset join left right inner outer full cross
using case when then else end sum count avg min max round coalesce distinct between like ilike
null true false date interval extract year month day cast numeric integer bigint text varchar
current_date now desc asc union all exists any filter over partition lower upper trim to_char
date_trunc nullif greatest least abs floor ceil string_agg array_agg rank row_number lag lead
""".split())


def normaliser(texte: str) -> str:
    """Minuscules, sans accents (« Bénali » et « BENALI » se rejoignent)."""
    decompose = unicodedata.normalize("NFKD", texte or "")
    return "".join(c for c in decompose if not unicodedata.combining(c)).lower()


def _mots(texte: str) -> list[str]:
    mots = []
    for m in _RE_MOT.findall(normaliser(texte)):
        mots.append(m)
        mots.extend(p for p in re.split(r"['’-]", m) if p != m)  # « ben-ali » : aussi « ben », « ali »
    return mots


class Repertoire:
    """Mots des noms de malades, moins les mots à ne jamais masquer."""

    def __init__(self, noms_patients: Iterable[str], exclus: Iterable[str] = ()):
        a_exclure = set(MOTS_COMMUNS)
        for e in exclus:
            a_exclure.update(_mots(e.replace("_", " ") if e else ""))
        self.mots: frozenset[str] = frozenset(
            m for nom in noms_patients if nom for m in _mots(nom)
            if len(m) >= LONGUEUR_MIN and m not in a_exclure
        )

    def est_nom(self, mot: str) -> bool:
        return normaliser(mot) in self.mots


class Masque:
    """Une question : masque à l'aller, remet les vraies valeurs au retour."""

    def __init__(self, repertoire: Repertoire):
        self.repertoire = repertoire
        self._originaux: dict[str, str] = {}   # jeton → valeur d'origine
        self._jetons: dict[str, str] = {}      # valeur normalisée → jeton

    def _jeton_nom(self, original: str) -> str:
        cle = "nom:" + normaliser(original)
        if cle not in self._jetons:
            jeton = JETON.format(sum(1 for c in self._jetons if c.startswith("nom:")) + 1)
            self._jetons[cle] = jeton
            self._originaux[jeton] = original
        return self._jetons[cle]

    def _jeton_numero(self, numero: str) -> str:
        cle = "num:" + numero
        if cle not in self._jetons:
            jeton = numero[:-4] + "****"
            n = 2
            while jeton in self._originaux:          # même début, autre numéro
                jeton = f"{numero[:-4]}****{n}"
                n += 1
            self._jetons[cle] = jeton
            self._originaux[jeton] = numero
        return self._jetons[cle]

    def masquer(self, texte: str | None) -> str:
        """Le texte tel qu'il peut partir vers Claude."""
        if not texte:
            return texte or ""
        texte = _RE_NUMERO.sub(lambda m: self._jeton_numero(m.group(1)), texte)
        return _RE_MOT.sub(lambda m: self._jeton_nom(m.group(0)) if self._reconnu(m.group(0)) else m.group(0),
                           texte)

    def _reconnu(self, mot: str) -> bool:
        if _RE_JETON.fullmatch(mot):
            return False
        return self.repertoire.est_nom(mot) or any(
            self.repertoire.est_nom(p) for p in re.split(r"['’-]", mot) if len(p) >= LONGUEUR_MIN)

    def _valeur(self, jeton: str) -> str | None:
        if _RE_JETON.fullmatch(jeton):
            return self._originaux.get(JETON.format(int(_RE_JETON.fullmatch(jeton).group(1))))
        return self._originaux.get(jeton)

    def _remplacer(self, texte: str, echapper: bool) -> str:
        if not self._originaux:
            return texte
        numeros = sorted((j for j in self._originaux if not _RE_JETON.fullmatch(j)), key=len, reverse=True)
        motif = "|".join([r"\bNOM_\d+\b"] + [re.escape(j) for j in numeros])

        def un(m: re.Match) -> str:
            valeur = self._valeur(m.group(0))
            if valeur is None:
                return m.group(0)
            return valeur.replace("'", "''") if echapper else valeur

        return re.sub(motif, un, texte, flags=re.IGNORECASE)

    def restaurer_sql(self, sql: str) -> str:
        """Remet les vraies valeurs dans les chaînes '…' de la requête, et
        seulement là : un jeton hors chaîne reste tel quel (la requête échoue
        plutôt que d'exécuter du texte venu de la question)."""
        if not sql or not self._originaux:
            return sql
        return "".join(self._remplacer(texte, echapper=True) if genre == "chaine" else texte
                       for genre, texte in decouper(sql))

    def restaurer(self, texte: str | None) -> str:
        """Titre, explication, libellés : le texte affiché avec les vraies valeurs."""
        return self._remplacer(texte or "", echapper=False)


# ── Affichage du résultat ────────────────────────────────────────────────────
#
# Règle : un résultat ne montre jamais le nom d'un malade ni son numéro
# d'assurance. Claude a pour consigne de ne pas les sélectionner ; s'il le fait
# quand même, ils sont remplacés ici par « Malade 1 », « Malade 2 »… (la même
# valeur garde le même numéro), avant l'écran et le CSV.

_RE_COLONNE_MALADE = re.compile(r"client|malade|patient|assur|porteur|beneficiaire|cvm", re.IGNORECASE)
_RE_COLONNE_CHIFFREE = re.compile(r"^(nb|nombre|total|montant|ca|type|categorie|part|taux)(_|$)", re.IGNORECASE)
_RE_NUMERO_SEUL = re.compile(r"\s*\d{8,20}\s*")


def _colonne_malade(nom: str) -> bool:
    return bool(_RE_COLONNE_MALADE.search(nom or "")) and not _RE_COLONNE_CHIFFREE.search(nom or "")


def _cellule_identifiante(valeur: object, colonne_malade: bool, repertoire: Repertoire | None) -> bool:
    if isinstance(valeur, bool) or valeur is None:
        return False
    if isinstance(valeur, int):
        return colonne_malade and len(str(abs(valeur))) >= 8          # n° d'assurance en nombre
    if not isinstance(valeur, str) or not valeur.strip():
        return False
    if _RE_NUMERO_SEUL.fullmatch(valeur):
        return True                                                 # n° d'assurance, partout
    if colonne_malade:
        return True
    if repertoire is None:
        return False
    mots = [m for m in _mots(valeur) if len(m) >= LONGUEUR_MIN]
    return bool(mots) and all(m in repertoire.mots for m in mots)  # cellule faite d'un nom de malade


def pseudonymiser_resultat(noms: list[str], lignes: list[tuple],
                           repertoire: Repertoire | None = None) -> list[tuple]:
    """Noms de malades et numéros d'assurance du résultat remplacés par « Malade n »."""
    colonnes = [_colonne_malade(n) for n in noms]
    alias: dict[str, str] = {}

    def un(v: object, i: int) -> object:
        if not _cellule_identifiante(v, colonnes[i], repertoire):
            return v
        cle = normaliser(str(v)).strip()
        if cle not in alias:
            alias[cle] = f"Malade {len(alias) + 1}"
        return alias[cle]

    return [tuple(un(v, i) for i, v in enumerate(l)) for l in lignes]
