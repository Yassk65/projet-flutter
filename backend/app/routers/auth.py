from __future__ import annotations

import uuid
from datetime import UTC, datetime, timedelta

from fastapi import APIRouter, Depends, HTTPException, Request, status
from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings
from app.core.rate_limit import SlidingWindowRateLimiter
from app.core.security import (
    create_access_token,
    generate_refresh_token,
    hash_password,
    hash_refresh_token,
    verify_password,
)
from app.dependencies import get_app_settings, get_db_session, get_rate_limiter
from app.models.db_models import RefreshToken, User
from app.schemas.api_schemas import (
    AuthLoginRequest,
    AuthRegisterRequest,
    RefreshRequest,
    TokenResponse,
)

router = APIRouter(prefix="/auth", tags=["auth"])


def _client_key(request: Request, suffix: str) -> str:
    host = request.client.host if request.client else "unknown"
    return f"auth:{suffix}:{host}"


async def _issue_token_pair(
    *,
    session: AsyncSession,
    user: User,
    settings: Settings,
    family_id: str | None = None,
) -> TokenResponse:
    access_token, expires_in = create_access_token(user_id=user.id, settings=settings)
    raw_refresh = generate_refresh_token()
    now = datetime.now(UTC)
    refresh_row = RefreshToken(
        id=str(uuid.uuid4()),
        user_id=user.id,
        token_hash=hash_refresh_token(raw_refresh),
        family_id=family_id or str(uuid.uuid4()),
        expires_at=now + timedelta(days=settings.jwt_refresh_token_expire_days),
        created_at=now,
    )
    session.add(refresh_row)
    await session.commit()
    return TokenResponse(
        access_token=access_token,
        refresh_token=raw_refresh,
        expires_in=expires_in,
    )


@router.post("/register", response_model=TokenResponse, status_code=status.HTTP_201_CREATED)
async def register(
    payload: AuthRegisterRequest,
    request: Request,
    session: AsyncSession = Depends(get_db_session),
    settings: Settings = Depends(get_app_settings),
    limiter: SlidingWindowRateLimiter = Depends(get_rate_limiter),
) -> TokenResponse:
    limiter.check(_client_key(request, "register"), settings.rate_limit_auth_per_minute)

    existing = await session.execute(select(User).where(User.identifier == payload.identifier))
    if existing.scalar_one_or_none() is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Un compte existe déjà avec cet identifiant.",
        )

    user = User(
        id=str(uuid.uuid4()),
        identifier=payload.identifier,
        password_hash=hash_password(payload.password),
        is_active=True,
    )
    session.add(user)
    await session.flush()
    return await _issue_token_pair(session=session, user=user, settings=settings)


@router.post("/login", response_model=TokenResponse)
async def login(
    payload: AuthLoginRequest,
    request: Request,
    session: AsyncSession = Depends(get_db_session),
    settings: Settings = Depends(get_app_settings),
    limiter: SlidingWindowRateLimiter = Depends(get_rate_limiter),
) -> TokenResponse:
    limiter.check(_client_key(request, "login"), settings.rate_limit_auth_per_minute)

    result = await session.execute(
        select(User).where(User.identifier == payload.identifier, User.is_active.is_(True))
    )
    user = result.scalar_one_or_none()
    if user is None or not verify_password(payload.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Identifiant ou mot de passe incorrect.",
        )

    return await _issue_token_pair(session=session, user=user, settings=settings)


@router.post("/refresh", response_model=TokenResponse)
async def refresh_tokens(
    payload: RefreshRequest,
    request: Request,
    session: AsyncSession = Depends(get_db_session),
    settings: Settings = Depends(get_app_settings),
    limiter: SlidingWindowRateLimiter = Depends(get_rate_limiter),
) -> TokenResponse:
    limiter.check(_client_key(request, "refresh"), settings.rate_limit_auth_per_minute)

    token_hash = hash_refresh_token(payload.refresh_token)
    result = await session.execute(
        select(RefreshToken).where(RefreshToken.token_hash == token_hash)
    )
    stored = result.scalar_one_or_none()
    now = datetime.now(UTC)

    if stored is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Jeton de rafraîchissement invalide.",
        )

    # Détection de réutilisation d'un refresh token déjà tourné => révoque toute la famille
    if stored.revoked_at is not None:
        await session.execute(
            update(RefreshToken)
            .where(RefreshToken.family_id == stored.family_id, RefreshToken.revoked_at.is_(None))
            .values(revoked_at=now)
        )
        await session.commit()
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Session révoquée pour sécurité. Veuillez vous reconnecter.",
        )

    expires_at = stored.expires_at
    if expires_at.tzinfo is None:
        expires_at = expires_at.replace(tzinfo=UTC)
    if expires_at <= now:
        stored.revoked_at = now
        await session.commit()
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Jeton de rafraîchissement expiré.",
        )

    user_res = await session.execute(
        select(User).where(User.id == stored.user_id, User.is_active.is_(True))
    )
    user = user_res.scalar_one_or_none()
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Compte introuvable.",
        )

    stored.revoked_at = now
    await session.flush()
    return await _issue_token_pair(
        session=session,
        user=user,
        settings=settings,
        family_id=stored.family_id,
    )


@router.post("/logout", status_code=status.HTTP_204_NO_CONTENT)
async def logout(
    payload: RefreshRequest,
    session: AsyncSession = Depends(get_db_session),
) -> None:
    token_hash = hash_refresh_token(payload.refresh_token)
    now = datetime.now(UTC)
    await session.execute(
        update(RefreshToken)
        .where(RefreshToken.token_hash == token_hash, RefreshToken.revoked_at.is_(None))
        .values(revoked_at=now)
    )
    await session.commit()
