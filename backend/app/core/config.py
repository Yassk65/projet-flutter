from __future__ import annotations

from functools import lru_cache
from typing import Literal

from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    app_env: Literal["development", "production", "test"] = "development"
    database_url: str = "sqlite+aiosqlite:///./sante_faso.db"

    jwt_secret_key: str = Field(
        default="dev-only-insecure-secret-change-in-production-32bytes!",
        min_length=32,
    )
    jwt_algorithm: str = "HS256"
    jwt_access_token_expire_minutes: int = 15
    jwt_refresh_token_expire_days: int = 30

    ai_provider: Literal["fake", "gemini"] = "fake"
    ai_api_key: str = ""
    ai_model: str = "gemini-3-flash-preview"
    ai_timeout_seconds: int = 30

    max_upload_image_bytes: int = 5 * 1024 * 1024  # 5 Mo
    rate_limit_auth_per_minute: int = 10
    rate_limit_analyze_per_minute: int = 5
    cors_allowed_origins: str = "http://localhost:3000,http://127.0.0.1:8000"

    @property
    def cors_origins_list(self) -> list[str]:
        return [o.strip() for o in self.cors_allowed_origins.split(",") if o.strip()]

    @property
    def public_ai_provider_label(self) -> str:
        if self.ai_provider == "gemini":
            return f"Google Gemini ({self.ai_model})"
        return "Service de démonstration local (Fake — aucun envoi externe)"

    @property
    def sends_image_abroad(self) -> bool:
        return self.ai_provider == "gemini"


@lru_cache
def get_settings() -> Settings:
    return Settings()
