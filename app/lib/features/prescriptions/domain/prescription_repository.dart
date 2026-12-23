import 'dart:typed_data';

import 'package:sante_faso/features/medications/domain/medication_entities.dart';
import 'package:sante_faso/features/prescriptions/domain/prescription_entities.dart';

abstract interface class PrescriptionRepository {
  Stream<List<PrescriptionEntity>> watchPrescriptions(String profileId);
  Future<PrescriptionEntity?> getPrescriptionById(String prescriptionId);
  Future<List<PrescriptionEntity>> listPrescriptions(String profileId);

  Stream<List<ConsentRecordEntity>> watchConsents(String profileId);
  Future<ConsentRecordEntity?> getActiveConsent({
    required String profileId,
    required String aiProviderName,
  });

  Future<ConsentRecordEntity> grantPrescriptionConsent({
    required String profileId,
    required String aiProviderName,
    required String aiProviderLabel,
    required bool sendsImageAbroad,
  });

  Future<void> revokePrescriptionConsent({required String profileId});

  /// Sauvegarde une photo compressée et chiffrée (AES-256-GCM) localement
  /// en statut `pendingOffline` (aucun réseau requis).
  Future<PrescriptionEntity> saveEncryptedOfflineScan({
    required String profileId,
    required Uint8List plainImageBytes,
  });

  /// Déchiffre la photo en mémoire (pour affichage zoomable sur l'écran de comparaison).
  Future<Uint8List> loadDecryptedPhotoBytes(String encryptedImagePath);

  /// Envoie la photo au backend après vérification du consentement actif et
  /// stocke les éléments extraits en attente de validation humaine.
  Future<PrescriptionEntity> analyzeSavedPrescription({
    required String profileId,
    required String prescriptionId,
  });

  /// Valide un médicament individuellement après relecture face à la photo
  /// et crée le traitement + rappels correspondants.
  Future<MedicationEntity> validateItemAndCreateMedication({
    required String profileId,
    required String prescriptionId,
    required String itemId,
    required String name,
    required String dosageText,
    required MedicationForm form,
    String? instructions,
    required DateTime startDate,
    DateTime? endDate,
    required List<ScheduleDraft> schedules,
    required int missedDelayMinutes,
  });

  Future<void> deletePrescription(String prescriptionId);
}
