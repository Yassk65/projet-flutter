from __future__ import annotations

import asyncio
import time
import uuid

from fastapi import APIRouter, Depends, File, Form, HTTPException, UploadFile, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings
from app.core.rate_limit import SlidingWindowRateLimiter
from app.dependencies import (
    get_ai_provider,
    get_app_settings,
    get_current_user,
    get_db_session,
    get_rate_limiter,
)
from app.models.db_models import AiAnalysisAudit, User, UserConsent
from app.schemas.api_schemas import PrescriptionAnalysisResponse
from app.services.ai.interface import AiProviderError, PrescriptionAiProvider

router = APIRouter(prefix="/prescriptions", tags=["prescriptions"])

_ALLOWED_MIME_TYPES = {"image/jpeg", "image/png", "image/webp"}
_SERVER_DISCLAIMER = (
    "Explication pédagogique non vérifiée générée par IA : ne remplace pas un avis médical. "
    "Comparez chaque champ à votre ordonnance originale et demandez conseil à votre médecin, "
    "pharmacien ou CSPS."
)


def _matches_allowed_magic_bytes(data: bytes, mime_type: str) -> bool:
    if mime_type == "image/jpeg":
        return data.startswith(b"\xff\xd8\xff")
    if mime_type == "image/png":
        return data.startswith(b"\x89PNG\r\n\x1a\n")
    if mime_type == "image/webp":
        return len(data) >= 12 and data[:4] == b"RIFF" and data[8:12] == b"WEBP"
    return False


@router.post("/analyze", response_model=PrescriptionAnalysisResponse)
async def analyze_prescription(
    image: UploadFile = File(...),
    locale: str = Form(default="fr"),
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_db_session),
    settings: Settings = Depends(get_app_settings),
    limiter: SlidingWindowRateLimiter = Depends(get_rate_limiter),
    ai_provider: PrescriptionAiProvider = Depends(get_ai_provider),
) -> PrescriptionAnalysisResponse:
    """Analyse une photo d'ordonnance exclusivement en mémoire.
    - Refusée (403) sans consentement actif pour le fournisseur IA courant.
    - Aucune image ni texte d'ordonnance n'est stocké ni journalisé.
    - Fermeture immédiate du flux temporaire dans `finally`.
    """
    limiter.check(f"analyze:{user.id}", settings.rate_limit_analyze_per_minute)
    started = time.perf_counter()
    image_bytes: bytes | None = None

    try:
        # 1. Vérification stricte du consentement actif pour le fournisseur IA courant
        consent_res = await session.execute(
            select(UserConsent)
            .where(
                UserConsent.user_id == user.id,
                UserConsent.consent_type == "prescription_ai_upload",
                UserConsent.ai_provider_name == ai_provider.provider_name,
                UserConsent.revoked_at.is_(None),
            )
            .order_by(UserConsent.granted_at.desc())
            .limit(1)
        )
        active_consent = consent_res.scalar_one_or_none()
        if active_consent is None:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail=(
                    "Consentement explicite requis pour l'envoi d'une ordonnance "
                    f"au fournisseur actif ({ai_provider.provider_label})."
                ),
            )

        # 2. Contrôle du type MIME et de la taille maximale (lecture bornée en mémoire)
        mime_type = (image.content_type or "").lower().strip()
        if mime_type not in _ALLOWED_MIME_TYPES:
            raise HTTPException(
                status_code=status.HTTP_415_UNSUPPORTED_MEDIA_TYPE,
                detail="Format d'image non pris en charge. Utilisez JPEG, PNG ou WebP.",
            )

        max_bytes = settings.max_upload_image_bytes
        image_bytes = await image.read(max_bytes + 1)
        if not image_bytes:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Image vide.",
            )
        if len(image_bytes) > max_bytes:
            raise HTTPException(
                status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
                detail="Image trop volumineuse.",
            )
        if not _matches_allowed_magic_bytes(image_bytes, mime_type):
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Le contenu du fichier ne correspond pas à une image valide.",
            )

        # 3. Appel du fournisseur IA avec timeout strict
        try:
            raw_result = await asyncio.wait_for(
                ai_provider.analyze_prescription(
                    image_bytes=image_bytes,
                    mime_type=mime_type,
                    locale=locale[:10] if locale else "fr",
                ),
                timeout=settings.ai_timeout_seconds,
            )
        except TimeoutError as exc:
            await _record_audit(
                session=session,
                user_id=user.id,
                consent_id=active_consent.id,
                provider_name=ai_provider.provider_name,
                status_label="timeout",
                started=started,
            )
            raise HTTPException(
                status_code=status.HTTP_504_GATEWAY_TIMEOUT,
                detail="Le service d'analyse a mis trop de temps à répondre. Réessayez.",
            ) from exc
        except AiProviderError as exc:
            await _record_audit(
                session=session,
                user_id=user.id,
                consent_id=active_consent.id,
                provider_name=ai_provider.provider_name,
                status_label="provider_error",
                started=started,
            )
            raise HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail="Réponse invalide du service d'analyse. Aucun résultat n'a été deviné.",
            ) from exc

        safe_items = [item.enforce_safety_rules() for item in raw_result.items]
        await _record_audit(
            session=session,
            user_id=user.id,
            consent_id=active_consent.id,
            provider_name=ai_provider.provider_name,
            status_label="success",
            started=started,
        )

        return PrescriptionAnalysisResponse(
            provider_name=ai_provider.provider_name,
            provider_label=ai_provider.provider_label,
            disclaimer=_SERVER_DISCLAIMER,
            summary=raw_result.summary,
            items=safe_items,
        )
    finally:
        # Libère immédiatement les octets et supprime tout fichier temporaire spooled par Starlette
        image_bytes = None
        await image.close()


async def _record_audit(
    *,
    session: AsyncSession,
    user_id: str,
    consent_id: str | None,
    provider_name: str,
    status_label: str,
    started: float,
) -> None:
    latency_ms = int((time.perf_counter() - started) * 1000)
    session.add(
        AiAnalysisAudit(
            id=str(uuid.uuid4()),
            user_id=user_id,
            consent_id=consent_id,
            provider_name=provider_name,
            status=status_label,
            latency_ms=latency_ms,
        )
    )
    await session.commit()
