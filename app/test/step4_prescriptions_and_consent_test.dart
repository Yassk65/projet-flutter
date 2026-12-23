import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sante_faso/core/database/app_database.dart';
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/core/network/backend_api_client.dart';
import 'package:sante_faso/core/security/key_manager.dart';
import 'package:sante_faso/core/security/photo_cipher.dart';
import 'package:sante_faso/core/security/secure_kv_store.dart';
import 'package:sante_faso/core/services/notification_service.dart';
import 'package:sante_faso/features/medications/data/drift_medication_repository.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';
import 'package:sante_faso/features/prescriptions/data/drift_prescription_repository.dart';
import 'package:sante_faso/features/prescriptions/domain/prescription_entities.dart';
import 'package:sante_faso/features/profile/data/drift_profile_repository.dart';

class _FakeBackendClient implements BackendApiClient {
  bool signedIn = true;
  bool consentGrantedOnServer = false;
  BackendHealthInfo health = const BackendHealthInfo(
    aiProvider: 'gemini',
    aiProviderLabel: 'Google Gemini (gemini-3-flash-preview)',
    sendsImageAbroad: true,
  );

  @override
  Future<String?> getSignedInIdentifier() async =>
      signedIn ? 'patient@bf.test' : null;

  @override
  Future<bool> isSignedIn() async => signedIn;

  @override
  Future<BackendHealthInfo> fetchHealth() async => health;

  @override
  Future<void> register({required String identifier, required String password}) async {}

  @override
  Future<void> login({required String identifier, required String password}) async {}

  @override
  Future<void> logout() async => signedIn = false;

  @override
  Future<void> deleteServerAccount() async => signedIn = false;

  @override
  Future<RemoteConsentInfo> grantConsent({
    required String consentType,
    required String consentVersion,
  }) async {
    consentGrantedOnServer = true;
    return RemoteConsentInfo(
      id: 'c1',
      consentType: consentType,
      consentVersion: consentVersion,
      aiProviderName: health.aiProvider,
      grantedAt: DateTime.now(),
      isActive: true,
    );
  }

  @override
  Future<List<RemoteConsentInfo>> listConsents() async => const [];

  @override
  Future<void> revokeConsent(String consentType) async {
    consentGrantedOnServer = false;
  }

  @override
  Future<RemotePrescriptionAnalysis> analyzePrescription({
    required Uint8List imageBytes,
    required String mimeType,
    String locale = 'fr',
  }) async {
    return RemotePrescriptionAnalysis(
      providerName: health.aiProvider,
      providerLabel: health.aiProviderLabel,
      disclaimer: 'Explication non vérifiée.',
      summary: 'Résumé test',
      items: const [
        RemoteExtractedItem(
          name: 'Metformine',
          dosage: '500 mg',
          frequency: 'Matin et soir',
          frequencyAmbiguous: false,
          suggestedTimesMinutes: [480, 1200],
          needsVerificationFields: [],
          pedagogicalExplanation: 'Explication non vérifiée.',
        ),
        RemoteExtractedItem(
          name: null,
          dosage: null,
          frequency: 'Si besoin',
          frequencyAmbiguous: true,
          suggestedTimesMinutes: [480], // Doit être ignoré car ambigu
          needsVerificationFields: ['name', 'dosage', 'frequency'],
        ),
      ],
    );
  }
}

void main() {
  test('le texte de consentement nomme le fournisseur actif et mentionne l\'étranger sans promettre zéro rétention externe', () {
    final text = buildPrescriptionConsentText(
      providerLabel: 'Google Gemini (gemini-3-flash-preview)',
      sendsImageAbroad: true,
    );
    expect(text, contains('Google Gemini (gemini-3-flash-preview)'));
    expect(text.toLowerCase(), contains('étranger'));
    expect(text.toLowerCase(), contains('ne peut pas garantir'));
  });

  test('flux complet : scan chiffré hors ligne -> blocage sans consentement -> analyse -> aucun rappel avant validation humaine', () async {
    final tempDir = await Directory.systemTemp.createTemp('sante_scan_test_');
    addTearDown(() async {
      if (await tempDir.exists()) await tempDir.delete(recursive: true);
    });

    final db = AppDatabase.forTesting();
    addTearDown(db.close);
    final store = InMemorySecureKvStore();
    final cipher = PhotoCipher(KeyManager(store));
    final fakeNotifs = FakeNotificationService();
    final medRepo = DriftMedicationRepository(db, fakeNotifs);
    final api = _FakeBackendClient();
    final presRepo = DriftPrescriptionRepository(
      db,
      cipher,
      api,
      medRepo,
      supportDirProvider: () async => tempDir,
    );

    final profile = await DriftProfileRepository(db).upsertPrimaryProfile(
      displayName: 'Issa Zongo',
      conditions: const [],
    );

    // 1. Capture hors ligne : fichier chiffré sur disque
    final fakeJpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3, 4]);
    final saved = await presRepo.saveEncryptedOfflineScan(
      profileId: profile.id,
      plainImageBytes: fakeJpeg,
    );
    expect(saved.status, equals(PrescriptionStatus.pendingOffline));
    expect(saved.encryptedImagePath, isNotNull);

    // 2. Analyse refusée sans consentement explicite
    await expectLater(
      presRepo.analyzeSavedPrescription(
        profileId: profile.id,
        prescriptionId: saved.id,
      ),
      throwsA(isA<ConsentRequiredFailure>()),
    );

    // 3. Consentement accordé pour le fournisseur actif
    await presRepo.grantPrescriptionConsent(
      profileId: profile.id,
      aiProviderName: 'gemini',
      aiProviderLabel: 'Google Gemini (gemini-3-flash-preview)',
      sendsImageAbroad: true,
    );

    // 4. Analyse réussie => 2 items extraits, AUCUN médicament ni rappel créé automatiquement
    final analyzed = await presRepo.analyzeSavedPrescription(
      profileId: profile.id,
      prescriptionId: saved.id,
    );
    expect(analyzed.status, equals(PrescriptionStatus.extractedPendingReview));
    expect(analyzed.items.length, equals(2));
    expect(analyzed.items[1].suggestedTimesMinutes, isEmpty); // fréquence ambiguë => vide
    expect(await medRepo.listMedications(profile.id), isEmpty);

    // 5. Validation explicite du 1er médicament par le patient => crée le médicament et synchronise les rappels
    await presRepo.validateItemAndCreateMedication(
      profileId: profile.id,
      prescriptionId: saved.id,
      itemId: analyzed.items[0].id,
      name: 'Metformine',
      dosageText: '500 mg',
      form: MedicationForm.tablet,
      startDate: DateTime(2026, 12, 23),
      schedules: const [
        ScheduleDraft(timeOfDayMinutes: 8 * 60),
        ScheduleDraft(timeOfDayMinutes: 20 * 60),
      ],
      missedDelayMinutes: 120,
    );

    final meds = await medRepo.listMedications(profile.id);
    expect(meds.length, equals(1));
    expect(meds.first.name, equals('Metformine'));
    expect(fakeNotifs.lastSynced, isNotEmpty);
  });
}
