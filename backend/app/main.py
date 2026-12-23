from __future__ import annotations

import logging
from contextlib import asynccontextmanager

from fastapi import APIRouter, FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.core.config import Settings, get_settings
from app.core.database import Base, build_session_factory, build_sqlite_engine
from app.core.rate_limit import SlidingWindowRateLimiter
from app.models import db_models  # noqa: F401
from app.routers import account, auth, consents, prescriptions
from app.schemas.api_schemas import HealthResponse
from app.services.ai.factory import build_ai_provider
from app.services.ai.interface import PrescriptionAiProvider

# Logging strictement technique : aucun corps de requête ou donnée médicale n'est journalisé.
logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s %(message)s")


def create_app(
    *,
    settings: Settings | None = None,
    ai_provider_override: PrescriptionAiProvider | None = None,
) -> FastAPI:
    resolved_settings = settings or get_settings()
    engine = build_sqlite_engine(resolved_settings.database_url)
    session_factory = build_session_factory(engine)
    ai_provider = ai_provider_override or build_ai_provider(resolved_settings)
    rate_limiter = SlidingWindowRateLimiter()

    @asynccontextmanager
    async def lifespan(application: FastAPI):
        async with engine.begin() as conn:
            await conn.run_sync(Base.metadata.create_all)
        yield
        await engine.dispose()

    application = FastAPI(
        title="SANTÉ+ FASO API",
        version="1.0.0",
        description=(
            "API FastAPI (SQLite) pour SANTÉ+ FASO : authentification JWT, gestion du "
            "consentement et proxy sécurisé d'analyse pédagogique d'ordonnances. "
            "Aucune image ni donnée médicale d'ordonnance n'est stockée côté serveur."
        ),
        lifespan=lifespan,
    )

    application.state.settings = resolved_settings
    application.state.engine = engine
    application.state.session_factory = session_factory
    application.state.ai_provider = ai_provider
    application.state.rate_limiter = rate_limiter

    application.add_middleware(
        CORSMiddleware,
        allow_origins=resolved_settings.cors_origins_list,
        allow_credentials=True,
        allow_methods=["GET", "POST", "DELETE", "OPTIONS"],
        allow_headers=["Authorization", "Content-Type"],
    )

    v1 = APIRouter(prefix="/api/v1")

    @v1.get("/health", response_model=HealthResponse, tags=["health"])
    async def health() -> HealthResponse:
        return HealthResponse(
            ai_provider=ai_provider.provider_name,
            ai_provider_label=ai_provider.provider_label,
            sends_image_abroad=resolved_settings.sends_image_abroad,
        )

    v1.include_router(auth.router)
    v1.include_router(consents.router)
    v1.include_router(prescriptions.router)
    v1.include_router(account.router)
    application.include_router(v1)

    return application


app = create_app()
