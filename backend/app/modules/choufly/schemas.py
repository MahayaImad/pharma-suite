"""Saisies de Choufly."""
from typing import Optional

from pydantic import BaseModel, Field


class Question(BaseModel):
    question: str = Field(..., max_length=2000)
    # Question précédente, pour une question de suite (« et les 5 laboratoires ? »).
    precedente_id: Optional[int] = None


class Garde(BaseModel):
    garde: bool
