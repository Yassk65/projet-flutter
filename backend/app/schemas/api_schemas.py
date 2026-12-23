from __future__ import annotations

from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, field_validator


class HealthResponse(BaseModel):
    status: Literal["ok"] = "ok"
    ai_provider: str
    ai_provider_label: str
    sends_image_abroad: bool


class AuthRegisterRequest(BaseModel):
    identifier: str = Field(min_length=4, max_length=255)
    password: str = Field(min_length=8, max_length=128)

    @field_validator("identifier")
    @classmethod
    def normalize_identifier(cls, v: str) -> str:
        cleaned = v.strip().lower()
        if len(cleaned) < 4:
            raise ValueError("Identifiant trop court.")
        return cleaned


class AuthLoginRequest(BaseModel):
    identifier: str = Field(min_length=4, max_length=255)
    password: str = Field(min_length=1, max_length=128)

    @field_validator("identifier")
    @classmethod
    def normalize_identifier(cls, v: str) -> str:
        return v.strip().lower()


class TokenResponse(BaseModel):
    access_token: str
    refresh_token: str
    token_type: Literal["bearer"] = "bearer"
    expires_in: int


class RefreshRequest(BaseModel):
    refresh_token: str = Field(min_length=16, max_length=256)


class ConsentCreateRequest(BaseModel):
    consent_type: Literal["prescription_ai_upload"] = "prescription_ai_upload"
    consent_version: str = Field(min_length=1, max_length=32)


class ConsentResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    consent_type: str
    consent_version: str
    ai_provider_name: str
    granted_at: datetime
    revoked_at: datetime | None = None
    is_active: bool


class ExtractedPrescriptionItem(BaseModel):
    model_config = ConfigDict(extra="forbid")

    name: str | None = Field(default=None, max_length=200)
    dosage: str | None = Field(default=None, max_length=120)
    frequency: str | None = Field(default=None, max_length=200)
    duration: str | None = Field(default=None, max_length=120)
    instructions: str | None = Field(default=None, max_length=400)
    frequency_ambiguous: bool = True
    suggested_times_minutes: list[int] = Field(default_factory=list, max_length=6)
    needs_verification_fields: list[
        Literal["name", "dosage", "frequency", "duration", "instructions"]
    ] = Field(default_factory=list)
    pedagogical_explanation: str | None = Field(default=None, max_length=800)

    @field_validator("suggested_times_minutes")
    @classmethod
    def validate_times(cls, v: list[int]) -> list[int]:
        for m in v:
            if m < 0 or m > 1439:
                raise ValueError("Horaire en minutes hors plage 0..1439.")
        return sorted(set(v))

    def enforce_safety_rules(self) -> ExtractedPrescriptionItem:
        """Garantit côté serveur les règles médicales :
        - Tout champ manquant/vide est listé dans needs_verification_fields.
        - Si la fréquence est ambiguë ou manquante, aucun horaire n'est prérempli.
        """
        needs = set(self.needs_verification_fields)
        name = self.name.strip() if self.name and self.name.strip() else None
        dosage = self.dosage.strip() if self.dosage and self.dosage.strip() else None
        frequency = self.frequency.strip() if self.frequency and self.frequency.strip() else None
        duration = self.duration.strip() if self.duration and self.duration.strip() else None
        instructions = (
            self.instructions.strip()
            if self.instructions and self.instructions.strip()
            else None
        )

        if name is None:
            needs.add("name")
        if dosage is None:
            needs.add("dosage")
        if frequency is None:
            needs.add("frequency")

        ambiguous = self.frequency_ambiguous or frequency is None or "frequency" in needs
        times = [] if ambiguous else self.suggested_times_minutes

        return ExtractedPrescriptionItem(
            name=name,
            dosage=dosage,
            frequency=frequency,
            duration=duration,
            instructions=instructions,
            frequency_ambiguous=ambiguous,
            suggested_times_minutes=times,
            needs_verification_fields=sorted(needs),
            pedagogical_explanation=self.pedagogical_explanation.strip()
            if self.pedagogical_explanation and self.pedagogical_explanation.strip()
            else None,
        )


class RawAiExtractionPayload(BaseModel):
    model_config = ConfigDict(extra="forbid")

    summary: str | None = Field(default=None, max_length=1000)
    items: list[ExtractedPrescriptionItem] = Field(default_factory=list, max_length=25)


class PrescriptionAnalysisResponse(BaseModel):
    provider_name: str
    provider_label: str
    explanation_verified: Literal[False] = False
    explanation_status: Literal["non vérifiée"] = "non vérifiée"
    disclaimer: str
    summary: str | None = None
    items: list[ExtractedPrescriptionItem]
