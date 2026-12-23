from __future__ import annotations

from app.core.config import Settings
from app.services.ai.fake_provider import FakePrescriptionAiProvider
from app.services.ai.gemini_provider import GeminiPrescriptionAiProvider
from app.services.ai.interface import PrescriptionAiProvider


def build_ai_provider(settings: Settings) -> PrescriptionAiProvider:
    if settings.ai_provider == "gemini":
        return GeminiPrescriptionAiProvider(
            api_key=settings.ai_api_key,
            model=settings.ai_model,
        )
    return FakePrescriptionAiProvider()
