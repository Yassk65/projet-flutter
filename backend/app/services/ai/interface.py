from __future__ import annotations

from typing import Protocol

from app.schemas.api_schemas import RawAiExtractionPayload


class AiProviderError(Exception):
    """Erreur levée lorsque le fournisseur IA renvoie une sortie invalide ou échoue."""


class PrescriptionAiProvider(Protocol):
    @property
    def provider_name(self) -> str: ...

    @property
    def provider_label(self) -> str: ...

    async def analyze_prescription(
        self,
        *,
        image_bytes: bytes,
        mime_type: str,
        locale: str = "fr",
    ) -> RawAiExtractionPayload: ...
