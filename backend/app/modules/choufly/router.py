"""Choufly : questions sur les données, en lecture seule. Réponses { data, error }."""
from __future__ import annotations

from typing import Any, Awaitable

from fastapi import APIRouter, Depends, Query
from fastapi.encoders import jsonable_encoder
from fastapi.responses import JSONResponse
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import settings
from app.core.database import get_db
from app.core.security import get_current_user
from app.modules.choufly import schemas as s
from app.modules.choufly.ia import Traducteur
from app.modules.choufly.repository import ChouflyRepository
from app.modules.choufly.service import ChouflyService, ErreurChoufly

router = APIRouter(prefix="/choufly", tags=["choufly"])

_traducteur: Traducteur | None = None


def traducteur() -> Traducteur | None:
    """Client Anthropic partagé ; None si ANTHROPIC_API_KEY est vide (Choufly désactivé)."""
    global _traducteur
    if not settings.anthropic_api_key:
        return None
    if _traducteur is None:
        _traducteur = Traducteur(settings.anthropic_api_key)
    return _traducteur


def _service(db: AsyncSession = Depends(get_db), utilisateur: dict = Depends(get_current_user),
             trad: Any = Depends(traducteur)) -> ChouflyService:
    return ChouflyService(ChouflyRepository(db), utilisateur, trad)


async def _repondre(appel: Awaitable[Any]) -> JSONResponse:
    try:
        donnees = await appel
    except ErreurChoufly as e:
        erreur = {"code": e.code, "message": e.message}
        if e.sql:
            erreur["sql"] = e.sql
        return JSONResponse({"data": None, "error": erreur}, status_code=e.statut)
    return JSONResponse({"data": jsonable_encoder(donnees), "error": None})


@router.get("/etat")
async def etat(svc: ChouflyService = Depends(_service)):
    """Choufly est-il prêt (clé API, rôle en lecture seule) ; questions suggérées."""
    return await _repondre(svc.etat())


@router.post("/questions")
async def demander(saisie: s.Question, svc: ChouflyService = Depends(_service)):
    """Pose une question : requête SQL générée, contrôlée, exécutée en lecture seule."""
    return await _repondre(svc.demander(saisie.question, saisie.precedente_id))


@router.get("/questions")
async def historique(limite: int = Query(30, ge=1, le=200), svc: ChouflyService = Depends(_service)):
    """Questions gardées, puis les plus récentes (sans résultat)."""
    return await _repondre(svc.historique(limite))


@router.get("/questions/{id_}")
async def relancer(id_: int, svc: ChouflyService = Depends(_service)):
    """Ré-exécute la requête d'une question passée, sans repasser par l'IA."""
    return await _repondre(svc.relancer(id_))


@router.put("/questions/{id_}/garde")
async def garder(id_: int, saisie: s.Garde, svc: ChouflyService = Depends(_service)):
    """Garde (ou non) une question pour la relancer plus tard."""
    return await _repondre(svc.garder(id_, saisie.garde))
