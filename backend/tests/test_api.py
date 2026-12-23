from __future__ import annotations

import asyncio
from pathlib import Path

import pytest
from httpx import ASGITransport, AsyncClient
from sqlalchemy import text

from app.core.config import Settings
from app.main import create_app
from app.schemas.api_schemas import (
    ExtractedPrescriptionItem,
    RawAiExtractionPayload,
)
from app.services.ai.interface import AiProviderError

VALID_JPEG_BYTES = b"\xff\xd8\xff\xe0\x00\x10JFIF\x00\x01\x01\x00\x00\x01\x00\x01\x00\x00\xff\xd9"


def _make_test_settings(tmp_path: Path, **overrides) -> Settings:
    db_file = tmp_path / "test_sante_faso.db"
    defaults = {
        "app_env": "test",
        "database_url": f"sqlite+aiosqlite:///{db_file.as_posix()}",
        "jwt_secret_key": "test-only-secret-key-at-least-32-characters-long!",
        "ai_provider": "fake",
        "rate_limit_auth_per_minute": 30,
        "rate_limit_analyze_per_minute": 20,
        "ai_timeout_seconds": 5,
    }
    defaults.update(overrides)
    return Settings(**defaults)


class _BrokenAiProvider:
    @property
    def provider_name(self) -> str:
        return "fake"

    @property
    def provider_label(self) -> str:
        return "Broken Test Provider"

    async def analyze_prescription(self, *, image_bytes: bytes, mime_type: str, locale: str = "fr"):
        raise AiProviderError("invalid json")


class _SlowAiProvider:
    @property
    def provider_name(self) -> str:
        return "fake"

    @property
    def provider_label(self) -> str:
        return "Slow Test Provider"

    async def analyze_prescription(self, *, image_bytes: bytes, mime_type: str, locale: str = "fr"):
        await asyncio.sleep(2.0)
        return RawAiExtractionPayload(items=[])


class _AmbiguousFreqProvider:
    @property
    def provider_name(self) -> str:
        return "fake"

    @property
    def provider_label(self) -> str:
        return "Ambiguous Test Provider"

    async def analyze_prescription(self, *, image_bytes: bytes, mime_type: str, locale: str = "fr"):
        return RawAiExtractionPayload(
            items=[
                ExtractedPrescriptionItem(
                    name="Paracétamol",
                    dosage="500 mg",
                    frequency="Si douleur ou fièvre",
                    frequency_ambiguous=True,
                    suggested_times_minutes=[480, 1200],  # Doit être vidé par enforce_safety_rules
                )
            ]
        )


@pytest.mark.asyncio
async def test_sqlite_wal_and_foreign_keys_enabled(tmp_path: Path):
    app = create_app(settings=_make_test_settings(tmp_path))
    async with app.router.lifespan_context(app):
        async with app.state.session_factory() as session:
            fk = (await session.execute(text("PRAGMA foreign_keys;"))).scalar_one()
            journal = (await session.execute(text("PRAGMA journal_mode;"))).scalar_one()
            assert fk == 1
            assert str(journal).lower() == "wal"


@pytest.mark.asyncio
async def test_auth_lifecycle_refresh_rotation_and_reuse_detection(tmp_path: Path):
    app = create_app(settings=_make_test_settings(tmp_path))
    async with app.router.lifespan_context(app):
        transport = ASGITransport(app=app)
        async with AsyncClient(transport=transport, base_url="http://test") as client:
            health = await client.get("/api/v1/health")
            assert health.status_code == 200
            assert health.json()["ai_provider"] == "fake"

            reg = await client.post(
                "/api/v1/auth/register",
                json={"identifier": "amina@example.bf", "password": "StrongPassword123!"},
            )
            assert reg.status_code == 201
            tokens1 = reg.json()

            # Rotation normale
            ref1 = await client.post(
                "/api/v1/auth/refresh",
                json={"refresh_token": tokens1["refresh_token"]},
            )
            assert ref1.status_code == 200
            tokens2 = ref1.json()
            assert tokens2["refresh_token"] != tokens1["refresh_token"]

            # Réutilisation de l'ancien refresh token => 401 + révocation de la famille
            reuse = await client.post(
                "/api/v1/auth/refresh",
                json={"refresh_token": tokens1["refresh_token"]},
            )
            assert reuse.status_code == 401

            # Le nouveau token de la même famille est lui aussi révoqué
            after_reuse = await client.post(
                "/api/v1/auth/refresh",
                json={"refresh_token": tokens2["refresh_token"]},
            )
            assert after_reuse.status_code == 401


@pytest.mark.asyncio
async def test_consent_required_for_analyze_and_revocation_blocks_again(tmp_path: Path):
    app = create_app(settings=_make_test_settings(tmp_path))
    async with app.router.lifespan_context(app):
        transport = ASGITransport(app=app)
        async with AsyncClient(transport=transport, base_url="http://test") as client:
            reg = await client.post(
                "/api/v1/auth/register",
                json={"identifier": "moussa@example.bf", "password": "StrongPassword123!"},
            )
            headers = {"Authorization": f"Bearer {reg.json()['access_token']}"}

            # 1. Sans consentement => 403
            denied = await client.post(
                "/api/v1/prescriptions/analyze",
                headers=headers,
                files={"image": ("ord.jpg", VALID_JPEG_BYTES, "image/jpeg")},
            )
            assert denied.status_code == 403

            # 2. Octroi du consentement
            grant = await client.post(
                "/api/v1/consents",
                headers=headers,
                json={"consent_type": "prescription_ai_upload", "consent_version": "1.0.0"},
            )
            assert grant.status_code == 201
            assert grant.json()["is_active"] is True

            # 3. Analyse autorisée avec FakeProvider
            ok = await client.post(
                "/api/v1/prescriptions/analyze",
                headers=headers,
                files={"image": ("ord.jpg", VALID_JPEG_BYTES, "image/jpeg")},
            )
            assert ok.status_code == 200
            body = ok.json()
            assert body["explanation_verified"] is False
            assert body["explanation_status"] == "non vérifiée"
            assert len(body["items"]) == 2
            # 2e médicament : dosage null, marqué à vérifier, aucun horaire prérempli
            second = body["items"][1]
            assert second["dosage"] is None
            assert "dosage" in second["needs_verification_fields"]
            assert second["suggested_times_minutes"] == []

            # 4. Vérifie qu'aucune donnée d'ordonnance (ex. Metformine) n'est dans la base SQLite
            db_bytes = (tmp_path / "test_sante_faso.db").read_bytes()
            assert b"Metformine" not in db_bytes
            assert b"JFIF" not in db_bytes

            # 5. Révocation du consentement => retour à 403
            rev = await client.delete("/api/v1/consents/prescription_ai_upload", headers=headers)
            assert rev.status_code == 204
            denied_again = await client.post(
                "/api/v1/prescriptions/analyze",
                headers=headers,
                files={"image": ("ord.jpg", VALID_JPEG_BYTES, "image/jpeg")},
            )
            assert denied_again.status_code == 403

            # 6. Suppression complète du compte
            deleted = await client.delete("/api/v1/account", headers=headers)
            assert deleted.status_code == 204
            after_del = await client.get("/api/v1/consents", headers=headers)
            assert after_del.status_code == 401


@pytest.mark.asyncio
async def test_image_validation_ai_errors_timeout_and_ambiguous_frequency(tmp_path: Path):
    # Cas 1 : fréquence ambiguë => horaires toujours vidés côté serveur
    app_amb = create_app(
        settings=_make_test_settings(tmp_path / "amb"),
        ai_provider_override=_AmbiguousFreqProvider(),
    )
    (tmp_path / "amb").mkdir()
    async with app_amb.router.lifespan_context(app_amb):
        async with AsyncClient(transport=ASGITransport(app=app_amb), base_url="http://test") as c:
            reg = await c.post(
                "/api/v1/auth/register",
                json={"identifier": "sadia@example.bf", "password": "StrongPassword123!"},
            )
            headers = {"Authorization": f"Bearer {reg.json()['access_token']}"}
            await c.post(
                "/api/v1/consents",
                headers=headers,
                json={"consent_type": "prescription_ai_upload", "consent_version": "1.0.0"},
            )

            # Faux JPEG rejeté (magic bytes invalides)
            bad_magic = await c.post(
                "/api/v1/prescriptions/analyze",
                headers=headers,
                files={"image": ("fake.jpg", b"not-a-jpeg", "image/jpeg")},
            )
            assert bad_magic.status_code == 400

            # Type interdit
            bad_mime = await c.post(
                "/api/v1/prescriptions/analyze",
                headers=headers,
                files={"image": ("doc.pdf", b"%PDF-1.4", "application/pdf")},
            )
            assert bad_mime.status_code == 415

            # Fréquence ambiguë => suggested_times_minutes vidé
            res = await c.post(
                "/api/v1/prescriptions/analyze",
                headers=headers,
                files={"image": ("ok.jpg", VALID_JPEG_BYTES, "image/jpeg")},
            )
            assert res.status_code == 200
            assert res.json()["items"][0]["suggested_times_minutes"] == []

    # Cas 2 : sortie IA invalide => 502 (jamais de résultat deviné)
    (tmp_path / "err").mkdir()
    app_err = create_app(
        settings=_make_test_settings(tmp_path / "err"),
        ai_provider_override=_BrokenAiProvider(),
    )
    async with app_err.router.lifespan_context(app_err):
        async with AsyncClient(transport=ASGITransport(app=app_err), base_url="http://test") as c:
            reg = await c.post(
                "/api/v1/auth/register",
                json={"identifier": "jordy@example.bf", "password": "StrongPassword123!"},
            )
            headers = {"Authorization": f"Bearer {reg.json()['access_token']}"}
            await c.post(
                "/api/v1/consents",
                headers=headers,
                json={"consent_type": "prescription_ai_upload", "consent_version": "1.0.0"},
            )
            fail = await c.post(
                "/api/v1/prescriptions/analyze",
                headers=headers,
                files={"image": ("ok.jpg", VALID_JPEG_BYTES, "image/jpeg")},
            )
            assert fail.status_code == 502

    # Cas 3 : timeout IA => 504
    (tmp_path / "slow").mkdir()
    app_slow = create_app(
        settings=_make_test_settings(tmp_path / "slow", ai_timeout_seconds=1),
        ai_provider_override=_SlowAiProvider(),
    )
    async with app_slow.router.lifespan_context(app_slow):
        async with AsyncClient(transport=ASGITransport(app=app_slow), base_url="http://test") as c:
            reg = await c.post(
                "/api/v1/auth/register",
                json={"identifier": "yassine@example.bf", "password": "StrongPassword123!"},
            )
            headers = {"Authorization": f"Bearer {reg.json()['access_token']}"}
            await c.post(
                "/api/v1/consents",
                headers=headers,
                json={"consent_type": "prescription_ai_upload", "consent_version": "1.0.0"},
            )
            timeout_res = await c.post(
                "/api/v1/prescriptions/analyze",
                headers=headers,
                files={"image": ("ok.jpg", VALID_JPEG_BYTES, "image/jpeg")},
            )
            assert timeout_res.status_code == 504
