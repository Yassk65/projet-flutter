enum PrescriptionStatus {
  pendingOffline('pending_offline', 'En attente hors ligne'),
  analyzing('analyzing', 'Analyse en cours'),
  extractedPendingReview('extracted_pending_review', 'À relire et valider'),
  validated('validated', 'Validée'),
  failed('failed', 'Échec d\'analyse');

  const PrescriptionStatus(this.code, this.labelFr);

  final String code;
  final String labelFr;

  static PrescriptionStatus fromCode(String raw) {
    return PrescriptionStatus.values.firstWhere(
      (e) => e.code == raw,
      orElse: () => PrescriptionStatus.pendingOffline,
    );
  }
}

class ConsentRecordEntity {
  const ConsentRecordEntity({
    required this.id,
    required this.profileId,
    required this.consentType,
    required this.consentVersion,
    required this.aiProviderName,
    required this.consentTextSnapshot,
    required this.granted,
    required this.grantedAt,
    this.revokedAt,
    required this.syncedToServer,
  });

  final String id;
  final String profileId;
  final String consentType;
  final String consentVersion;
  final String aiProviderName;
  final String consentTextSnapshot;
  final bool granted;
  final DateTime grantedAt;
  final DateTime? revokedAt;
  final bool syncedToServer;

  bool get isActive => granted && revokedAt == null;
}

class PrescriptionItemEntity {
  const PrescriptionItemEntity({
    required this.id,
    required this.prescriptionId,
    this.extractedName,
    this.extractedDosage,
    this.extractedFrequency,
    this.extractedDuration,
    this.extractedInstructions,
    this.suggestedTimesMinutes = const [],
    this.needsVerificationFields = const [],
    this.pedagogicalExplanation,
    this.validatedName,
    this.validatedDosage,
    this.validatedFrequency,
    this.isUserValidated = false,
    this.convertedMedicationId,
  });

  final String id;
  final String prescriptionId;
  final String? extractedName;
  final String? extractedDosage;
  final String? extractedFrequency;
  final String? extractedDuration;
  final String? extractedInstructions;
  final List<int> suggestedTimesMinutes;
  final List<String> needsVerificationFields;
  final String? pedagogicalExplanation;
  final String? validatedName;
  final String? validatedDosage;
  final String? validatedFrequency;
  final bool isUserValidated;
  final String? convertedMedicationId;

  bool needsCheck(String field) => needsVerificationFields.contains(field);
}

class PrescriptionEntity {
  const PrescriptionEntity({
    required this.id,
    required this.profileId,
    this.encryptedImagePath,
    this.imageSha256,
    required this.status,
    this.aiSummary,
    this.aiDisclaimerText,
    this.aiProviderLabel,
    this.errorMessage,
    this.consentRecordId,
    this.validatedAt,
    required this.createdAt,
    this.items = const [],
  });

  final String id;
  final String profileId;
  final String? encryptedImagePath;
  final String? imageSha256;
  final PrescriptionStatus status;
  final String? aiSummary;
  final String? aiDisclaimerText;
  final String? aiProviderLabel;
  final String? errorMessage;
  final String? consentRecordId;
  final DateTime? validatedAt;
  final DateTime createdAt;
  final List<PrescriptionItemEntity> items;
}

/// Construit le texte transparent de consentement :
/// - nomme explicitement le fournisseur IA actif,
/// - précise l'envoi à l'étranger le cas échéant,
/// - NE promet jamais que le fournisseur externe ne conserve rien.
String buildPrescriptionConsentText({
  required String providerLabel,
  required bool sendsImageAbroad,
}) {
  final abroadSentence = sendsImageAbroad
      ? 'Votre image d\'ordonnance est transmise au serveur SANTÉ+ FASO puis envoyée '
          'au fournisseur externe actif ($providerLabel), ce qui implique un transfert '
          'hors du Burkina Faso (à l\'étranger). SANTÉ+ FASO ne peut pas garantir la '
          'politique de conservation interne de ce fournisseur externe.'
      : 'Votre image d\'ordonnance est transmise au serveur SANTÉ+ FASO configuré '
          'avec le fournisseur actif : $providerLabel.';

  return '$abroadSentence\n\n'
      '• Le serveur SANTÉ+ FASO traite l\'image en mémoire uniquement et ne stocke '
      'ni la photo ni le texte de votre ordonnance.\n'
      '• L\'explication générée par IA est toujours affichée comme « non vérifiée » '
      'et ne remplace jamais un médecin ou un pharmacien.\n'
      '• Vous pouvez révoquer ce consentement à tout moment dans Mon espace → Consentements.';
}
