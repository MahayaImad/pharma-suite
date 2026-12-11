"""Contrôle d'une requête de Choufly avant de l'exécuter.

C'est la première barrière, pas la seule : la requête tourne ensuite dans une
transaction en lecture seule, sous le rôle `choufly_lecture` (SELECT seulement,
pas de table de mots de passe), avec un délai maximal, et la transaction est
toujours annulée. Ce filtre écarte en amont ce qui n'a rien à faire dans une
question : plusieurs instructions, mots-clés d'écriture, fonctions système.
"""
from __future__ import annotations

import re


class RequeteRefusee(Exception):
    """La requête ne passe pas le contrôle ; le message s'affiche tel quel."""


# Mots-clés d'écriture ou de session. « into » écarte SELECT … INTO, qui crée
# une table ; « set » / « reset » les changements de rôle ou de réglage.
_MOTS_INTERDITS = (
    "insert", "update", "delete", "merge", "upsert", "drop", "create", "alter", "truncate",
    "grant", "revoke", "copy", "execute", "call", "do", "set", "reset", "lock", "vacuum",
    "analyze", "analyse", "cluster", "reindex", "listen", "notify", "unlisten", "prepare",
    "deallocate", "declare", "discard", "refresh", "comment", "security", "into", "import",
    "load", "checkpoint", "explain", "begin", "commit", "rollback", "savepoint", "release",
)
_RE_MOTS = re.compile(r"\b(" + "|".join(_MOTS_INTERDITS) + r")\b", re.IGNORECASE)

# Fonctions et objets système : lecture de fichiers, réglages (set_config peut
# changer de rôle), connexions externes, objets binaires, exécution d'une
# requête passée en texte (query_to_xml…), séquences, catalogue.
_RE_FONCTIONS = re.compile(
    r"(\bpg_\w*|\bset_config\b|\bcurrent_setting\b|\bdblink\w*|\blo_\w+|\bquery_to_xml\w*"
    r"|\b(?:table|cursor|schema|database)_to_xml\w*|\bnextval\b|\bsetval\b|\bcurrval\b"
    r"|\binformation_schema\b|\btxid_\w+|\bdatabase_to_json\w*|\bversion\s*\()",
    re.IGNORECASE,
)

LONGUEUR_MAX = 8000


def decouper(requete: str) -> list[tuple[str, str]]:
    """Découpe la requête en morceaux (« chaine », « code ») : les chaînes '…'
    (apostrophe doublée '' comprise) d'un côté, le reste de l'autre. Les
    identifiants "…" et les commentaires -- restent du code ; un commentaire
    /* … */ (imbricable en PostgreSQL) est refusé. Lève `RequeteRefusee` sur une
    chaîne ou un identifiant non fermé."""
    morceaux: list[tuple[str, str]] = []
    code, i, n = [], 0, len(requete)
    while i < n:
        c = requete[i]
        if c in "'\"":
            j = i + 1
            while True:
                k = requete.find(c, j)
                if k < 0:
                    raise RequeteRefusee("Chaîne de caractères non fermée." if c == "'" else "Identifiant non fermé.")
                if k + 1 < n and requete[k + 1] == c:
                    j = k + 2
                    continue
                break
            if c == "'":
                morceaux.append(("code", "".join(code)))
                morceaux.append(("chaine", requete[i:k + 1]))
                code = []
            else:
                code.append(requete[i:k + 1])
            i = k + 1
        elif requete.startswith("--", i):
            k = requete.find("\n", i)
            k = n if k < 0 else k
            code.append(requete[i:k])
            i = k
        elif requete.startswith("/*", i):
            raise RequeteRefusee("Commentaires /* … */ non acceptés.")
        else:
            code.append(c)
            i += 1
    morceaux.append(("code", "".join(code)))
    return [m for m in morceaux if m[1]]


def valider_sql(sql: str) -> str:
    """Renvoie la requête nettoyée (point-virgule final retiré) ou lève `RequeteRefusee`."""
    requete = (sql or "").strip()
    while requete.endswith(";"):
        requete = requete[:-1].rstrip()
    if not requete:
        raise RequeteRefusee("Requête vide.")
    if len(requete) > LONGUEUR_MAX:
        raise RequeteRefusee("Requête trop longue.")
    if not re.match(r"(select|with)\b", requete, re.IGNORECASE):
        raise RequeteRefusee("Seules les requêtes de lecture (SELECT ou WITH) sont acceptées.")
    # Le contenu des chaînes '…' est inerte : on le retire avant les contrôles,
    # pour qu'un nom de malade remis dans la requête (« Lock », « Set »…) ne soit
    # pas pris pour un mot-clé. Les chaînes E'…' (échappements par \) pourraient
    # tromper ce découpage : refusées.
    code = "".join("''" if genre == "chaine" else re.sub(r"--[^\n]*", " ", texte)
                   for genre, texte in decouper(requete))
    if re.search(r"(?<![\w'\"])e''", code, re.IGNORECASE):
        raise RequeteRefusee("Écriture de la requête non acceptée (chaîne E'…').")
    if ";" in code:
        raise RequeteRefusee("Une seule requête à la fois.")
    # Identifiants en échappement Unicode (U&"…") et chaînes $$…$$ : de quoi
    # cacher un nom de fonction au filtre.
    if re.search(r"\bu&['\"]", code, re.IGNORECASE) or "$" in code:
        raise RequeteRefusee("Écriture de la requête non acceptée (U& ou $).")
    mot = _RE_MOTS.search(code)
    if mot:
        raise RequeteRefusee(f"Mot-clé non autorisé en lecture seule : {mot.group(1).upper()}.")
    fonction = _RE_FONCTIONS.search(code)
    if fonction:
        raise RequeteRefusee(f"Fonction ou objet système non autorisé : {fonction.group(1)}.")
    return requete


def encapsuler(requete: str, plafond: int) -> str:
    """La requête devient une sous-requête : une seule instruction, nombre de lignes plafonné.

    Les retours à la ligne protègent la parenthèse fermante d'un commentaire
    `--` laissé en fin de requête."""
    return f"SELECT * FROM (\n{requete}\n) AS choufly LIMIT {int(plafond)}"
