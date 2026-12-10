"""Appel à Claude : une question devient une requête SQL et sa présentation.

N'envoie que la question, les métadonnées de la base (prompt système, mis en
cache) et, pour une question de suite, la question et la requête précédentes.
Jamais de résultat de requête.
"""
from __future__ import annotations

import json
from dataclasses import dataclass, field
from typing import Any, Optional

import anthropic
from loguru import logger

from app.modules.choufly import contexte

MODELE = "claude-opus-5-5"
# Refus d'un filtre de sécurité : l'API repasse la requête sur un modèle de repli.
BETAS = ["server-side-fallback-2026-07-01"]


class IaIndisponible(Exception):
    """Claude n'a pas pu répondre ; le message s'affiche tel quel."""


@dataclass
class Traduction:
    sql: str
    titre: str
    comprehension: str
    colonnes: list[dict[str, str]]
    graphique: str
    refus: str = ""
    # Tour de conversation à renvoyer tel quel pour une correction.
    echange: list[dict[str, Any]] = field(default_factory=list)


def _lire(reponse: Any) -> Traduction:
    if reponse.stop_reason == "refusal":
        raise IaIndisponible("Choufly a refusé de traiter cette question.")
    if reponse.stop_reason == "max_tokens":
        raise IaIndisponible("Réponse trop longue : reformulez la question plus simplement.")
    texte = next((b.text for b in reponse.content if b.type == "text"), "")
    try:
        d = json.loads(texte)
    except ValueError as e:
        raise IaIndisponible("Réponse illisible, réessayez.") from e
    return Traduction(
        sql=d.get("sql", ""), titre=d.get("titre", ""), comprehension=d.get("comprehension", ""),
        colonnes=list(d.get("colonnes") or []), graphique=d.get("graphique", "aucun"), refus=d.get("refus", ""),
    )


class Traducteur:
    """Question → Traduction, par l'API Anthropic."""

    def __init__(self, cle: str):
        self.client = anthropic.AsyncAnthropic(api_key=cle, timeout=120.0)

    async def _appeler(self, systeme: str, messages: list[dict[str, Any]]) -> Any:
        try:
            return await self.client.beta.messages.create(
                model=MODELE,
                max_tokens=16000,
                betas=BETAS,
                fallbacks="default",
                system=[{"type": "text", "text": systeme, "cache_control": {"type": "ephemeral"}}],
                output_config={"effort": "medium",
                               "format": {"type": "json_schema", "schema": contexte.FORMAT_REPONSE}},
                messages=messages,
            )
        except anthropic.AuthenticationError as e:
            raise IaIndisponible("Clé ANTHROPIC_API_KEY refusée.") from e
        except anthropic.RateLimitError as e:
            raise IaIndisponible("Trop de questions en peu de temps : réessayez dans une minute.") from e
        except anthropic.APIConnectionError as e:
            raise IaIndisponible("Impossible de joindre le service d'IA (connexion Internet ?).") from e
        except anthropic.APIStatusError as e:
            logger.warning(f"Choufly : erreur API {e.status_code} ({getattr(e, 'request_id', '')})")
            raise IaIndisponible("Le service d'IA a renvoyé une erreur, réessayez.") from e

    async def traduire(self, systeme: str, question: str, aujourdhui: str,
                       precedente: Optional[tuple[str, str]] = None) -> Traduction:
        texte = f"Date du jour : {aujourdhui}.\n"
        if precedente:
            texte += (f"Question précédente : {precedente[0]}\n"
                      f"Requête précédente :\n{precedente[1]}\n"
                      "La nouvelle question peut y faire suite.\n")
        texte += f"Question : {question}"
        messages = [{"role": "user", "content": texte}]
        reponse = await self._appeler(systeme, messages)
        t = _lire(reponse)
        t.echange = messages + [{"role": "assistant", "content": reponse.content}]
        return t

    async def corriger(self, systeme: str, precedente: Traduction, erreur: str) -> Traduction:
        """Deuxième essai après un refus du contrôle ou une erreur PostgreSQL."""
        messages = precedente.echange + [{"role": "user", "content": (
            f"Cette requête a échoué : {erreur}\nCorrige-la (mêmes consignes).")}]
        reponse = await self._appeler(systeme, messages)
        t = _lire(reponse)
        t.echange = messages + [{"role": "assistant", "content": reponse.content}]
        return t
