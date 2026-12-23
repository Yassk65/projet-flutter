from __future__ import annotations

import uuid
from datetime import UTC, datetime

from fastapi import APIRouter, Depends, status
from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings
from app.dependencies import get_app_settings, get_current_user, get_db_session
from app.models.db_models import User, UserConsent
from app.schemas.api_schemas import ConsentCreateRequest, ConsentResponse

router = APIRouter(prefix="/consents", tags=["consents"])


def _to_response(row: UserConsent) -> ConsentResponse:
    return ConsentResponse(
        id=row.id,
        consent_type=row.consent_type,
        consent_version=row.consent_version,
        ai_provider_name=row.ai_provider_name,
        granted_at=row.granted_at,
        revoked_at=row.revoked_at,
        is_active=row.revoked_at is None,
    )


@router.post("", response_model=ConsentResponse, status_code=status.HTTP_201_CREATED)
async def grant_consent(
    payload: ConsentCreateRequest,
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_db_session),
    settings: Settings = Depends(get_app_settings),
) -> ConsentResponse:
    now = datetime.now(UTC)
    # Remplace tout consentement actif précédent du même type pour garder un historique clair
    await session.execute(
        update(UserConsent)
        .where(
            UserConsent.user_id == user.id,
            UserConsent.consent_type == payload.consent_type,
            UserConsent.revoked_at.is_(None),
        )
        .values(revoked_at=now)
    )

    row = UserConsent(
        id=str(uuid.uuid4()),
        user_id=user.id,
        consent_type=payload.consent_type,
        consent_version=payload.consent_version,
        ai_provider_name=settings.ai_provider,
        granted_at=now,
    )
    session.add(row)
    await session.commit()
    await session.refresh(row)
    return _to_response(row)


@router.get("", response_model=list[ConsentResponse])
async def list_consents(
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_db_session),
) -> list[ConsentResponse]:
    res = await session.execute(
        select(UserConsent)
        .where(UserConsent.user_id == user.id)
        .order_by(UserConsent.granted_at.desc())
    )
    return [_to_response(r) for r in res.scalars().all()]


@router.delete("/{consent_type}", status_code=status.HTTP_204_NO_CONTENT)
async def revoke_consent(
    consent_type: str,
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_db_session),
) -> None:
    now = datetime.now(UTC)
    await session.execute(
        update(UserConsent)
        .where(
            UserConsent.user_id == user.id,
            UserConsent.consent_type == consent_type,
            UserConsent.revoked_at.is_(None),
        )
        .values(revoked_at=now)
    )
    await session.commit()
