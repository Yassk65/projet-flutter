import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sante_faso/core/database/app_database.dart';
import 'package:sante_faso/core/network/backend_api_client.dart';
import 'package:sante_faso/core/security/key_manager.dart';
import 'package:sante_faso/core/security/photo_cipher.dart';
import 'package:sante_faso/core/security/secure_kv_store.dart';
import 'package:sante_faso/core/services/notification_service.dart';
import 'package:sante_faso/features/health_log/data/drift_health_log_repository.dart';
import 'package:sante_faso/features/health_log/domain/health_log_entities.dart';
import 'package:sante_faso/features/medications/data/drift_medication_repository.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';
import 'package:sante_faso/features/prescriptions/data/drift_prescription_repository.dart';
import 'package:sante_faso/features/profile/data/drift_profile_repository.dart';
import 'package:sante_faso/features/profile/domain/patient_profile.dart';
import 'package:sante_faso/features/settings_export/data/patient_data_exporter.dart';

void main() {
  test('génère un export JSON complet (sans secrets) et un PDF valide avec caractères français', () async {
    final db = AppDatabase.forTesting();
    addTearDown(db.close);
    final tempDir = await Directory.systemTemp.createTemp('sante_export_test_');
    addTearDown(() async {
      if (await tempDir.exists()) await tempDir.delete(recursive: true);
    });

    final store = InMemorySecureKvStore();
    final profileRepo = DriftProfileRepository(db);
    final medRepo = DriftMedicationRepository(db, FakeNotificationService());
    final healthRepo = DriftHealthLogRepository(db);
    final presRepo = DriftPrescriptionRepository(
      db,
      PhotoCipher(KeyManager(store)),
      DioBackendApiClient(store),
      medRepo,
      supportDirProvider: () async => tempDir,
    );

    final profile = await profileRepo.upsertPrimaryProfile(
      displayName: 'Ousmane Ouédraogo',
      birthYear: 1982,
      emergencyContactName: 'Aïcha Ouédraogo',
      emergencyContactPhone: '+22670112233',
      conditions: [
        ChronicConditionCode.diabetes,
        ChronicConditionCode.hypertension,
      ],
    );

    await medRepo.saveMedication(
      profileId: profile.id,
      name: 'Metformine',
      dosageText: '500 mg',
      form: MedicationForm.tablet,
      startDate: DateTime(2026, 12, 23),
      schedules: const [ScheduleDraft(timeOfDayMinutes: 8 * 60)],
    );

    await healthRepo.addBloodPressure(
      profileId: profile.id,
      systolicMmhg: 132,
      diastolicMmhg: 84,
      pulseBpm: 72,
      measuredAt: DateTime(2026, 12, 23, 9, 0),
    );
    await healthRepo.addBloodGlucose(
      profileId: profile.id,
      inputValue: 1.08,
      inputUnit: GlucoseDisplayUnit.gPerL,
      context: GlucoseContext.fasting,
      measuredAt: DateTime(2026, 12, 23, 9, 5),
    );
    await healthRepo.addSymptom(
      profileId: profile.id,
      label: 'Cœur qui bat vite — essoufflement',
      severity: 2,
      measuredAt: DateTime(2026, 12, 23, 9, 10),
    );

    final exporter = PatientDataExporter(
      profileRepository: profileRepo,
      medicationRepository: medRepo,
      healthLogRepository: healthRepo,
      prescriptionRepository: presRepo,
    );

    final bundle = await exporter.collectBundle();
    final jsonStr = exporter.buildJsonString(bundle);
    final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;

    expect(decoded['profile']['display_name'], equals('Ousmane Ouédraogo'));
    expect((decoded['medications'] as List).length, equals(1));
    expect((decoded['health_measurements'] as List).length, equals(3));
    expect(jsonStr, isNot(contains('pin_hash')));
    expect(jsonStr, isNot(contains('db_encryption_key')));

    final pdfBytes = await exporter.buildPdfBytes(bundle);
    expect(pdfBytes.length, greaterThan(500));
    expect(String.fromCharCodes(pdfBytes.take(5)), equals('%PDF-'));
  });
}
