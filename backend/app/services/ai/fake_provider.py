from __future__ import annotations

from app.schemas.api_schemas import (
    ExtractedPrescriptionItem,
    RawAiExtractionPayload,
)


class FakePrescriptionAiProvider:
    """Fournisseur factice déterministe par défaut (AI_PROVIDER=fake).
    Permet les tests, le développement local et la démonstration sans clé API externe.
    Illustre volontairement :
    - une ligne lisible avec horaires proposés à confirmer par le patient,
    - une ligne partiellement illisible laissée vide et marquée « À vérifier » sans horaire prérempli.
    """

    @property
    def provider_name(self) -> str:
        return "fake"

    @property
    def provider_label(self) -> str:
        return "Service de démonstration local (Fake — aucun envoi externe)"

    async def analyze_prescription(
        self,
        *,
        image_bytes: bytes,
        mime_type: str,
        locale: str = "fr",
    ) -> RawAiExtractionPayload:
        _ = (image_bytes, mime_type, locale)
        return RawAiExtractionPayload(
            summary=(
                "Extrait de démonstration (non vérifié) : relisez chaque ligne face "
                "à la photo de votre ordonnance avant toute validation."
            ),
            items=[
                ExtractedPrescriptionItem(
                    name="Metformine",
                    dosage="500 mg",
                    frequency="2 fois par jour (matin et soir)",
                    duration="30 jours",
                    instructions="À prendre au milieu des repas selon l'ordonnance.",
                    frequency_ambiguous=False,
                    suggested_times_minutes=[8 * 60, 20 * 60],
                    needs_verification_fields=[],
                    pedagogical_explanation=(
                        "Explication pédagogique non vérifiée : traitement couramment prescrit "
                        "dans le suivi du diabète de type 2. Vérifiez toujours le nom et la dose "
                        "avec votre médecin ou pharmacien."
                    ),
                ),
                ExtractedPrescriptionItem(
                    name="Amlodipine",
                    dosage=None,
                    frequency="Selon mention manuscrite peu lisible",
                    duration=None,
                    instructions=None,
                    frequency_ambiguous=True,
                    suggested_times_minutes=[],
                    needs_verification_fields=["dosage", "frequency", "duration"],
                    pedagogical_explanation=(
                        "Explication pédagogique non vérifiée : certaines mentions sur la photo "
                        "sont peu lisibles et doivent impérativement être vérifiées face à l'ordonnance "
                        "ou auprès du pharmacien."
                    ),
                ),
            ],
        )
