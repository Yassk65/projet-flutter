import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:sante_faso/core/database/app_database.dart';
import 'package:sante_faso/core/network/backend_api_client.dart';
import 'package:sante_faso/features/care_map/domain/care_poi.dart';
import 'package:sante_faso/features/health_log/domain/health_log_entities.dart';
import 'package:sante_faso/features/health_log/presentation/health_log_providers.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';
import 'package:sante_faso/features/medications/presentation/medication_providers.dart';
import 'package:sante_faso/features/prescriptions/presentation/prescription_providers.dart';
import 'package:sante_faso/features/profile/domain/patient_profile.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';

import 'test_app.dart';

/// Serveur simulé : mêmes champs que `POST /prescriptions/analyze`, avec un
/// médicament bien lu et un autre illisible.
class DemoBackend implements BackendApiClient {
  static const _health = BackendHealthInfo(
    aiProvider: 'fake',
    aiProviderLabel: 'Exemple intégré, sans lecture de la photo',
    sendsImageAbroad: false,
  );

  @override
  Future<String?> getSignedInIdentifier() async => 'awa@exemple.bf';

  @override
  Future<bool> isSignedIn() async => true;

  @override
  Future<BackendHealthInfo> fetchHealth() async => _health;

  @override
  Future<RemoteConsentInfo> grantConsent({
    required String consentType,
    required String consentVersion,
  }) async => RemoteConsentInfo(
    id: 'c1',
    consentType: consentType,
    consentVersion: consentVersion,
    aiProviderName: _health.aiProvider,
    grantedAt: DateTime.now(),
    isActive: true,
  );

  @override
  Future<RemotePrescriptionAnalysis> analyzePrescription({
    required Uint8List imageBytes,
    required String mimeType,
    String locale = 'fr',
  }) async => const RemotePrescriptionAnalysis(
    providerName: 'fake',
    providerLabel: 'Exemple intégré, sans lecture de la photo',
    disclaimer: 'Explication non vérifiée générée par IA. Demandez conseil à un professionnel de santé.',
    items: [
      RemoteExtractedItem(
        name: 'Metformine',
        dosage: '500 mg',
        frequency: 'Matin et soir',
        duration: '30 jours',
        frequencyAmbiguous: false,
        suggestedTimesMinutes: [480, 1200],
        needsVerificationFields: [],
        pedagogicalExplanation: 'Texte de démonstration.',
      ),
      RemoteExtractedItem(
        frequency: 'Si besoin',
        frequencyAmbiguous: true,
        suggestedTimesMinutes: [],
        needsVerificationFields: ['name', 'dosage', 'frequency'],
      ),
    ],
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final demoPois = [
  testPharmacy,
  CarePoiEntity(
    id: 'node:2',
    category: CarePoiCategory.healthCenter,
    name: 'CSPS de démonstration au nom volontairement très long',
    latitude: 12.3790,
    longitude: -1.5100,
    address: 'Avenue de la démonstration',
    phone: '+226 00 00 00 00',
    cachedAt: DateTime(2026, 12, 24),
  ),
];

Future<Uint8List> _fakePrescriptionPhoto() async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..drawColor(const ui.Color(0xFFFDFBF4), ui.BlendMode.src);
  final ink = ui.Paint()
    ..color = const ui.Color(0xFF26335C)
    ..strokeWidth = 5;
  for (var i = 0; i < 9; i++) {
    canvas.drawLine(
      ui.Offset(50, 60.0 + i * 42),
      ui.Offset(250.0 + (i * 67) % 240, 60.0 + i * 42),
      ink,
    );
  }
  final image = await recorder.endRecording().toImage(560, 440);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  return bytes!.buffer.asUint8List();
}

/// Remplit l'app comme après quelques semaines d'usage. Renvoie l'identifiant
/// de l'ordonnance à relire.
Future<String> remplirDonnees(WidgetTester tester, TestApp app) async {
  final photo = (await tester.runAsync(_fakePrescriptionPhoto))!;
  // La base vit dans l'horloge simulée et le chiffrement dans la vraie : on
  // fait avancer les deux tour à tour.
  String? scanId;
  Object? failure;
  unawaited(
    _fill(
      app,
      photo,
    ).then<void>((id) => scanId = id, onError: (Object e) => failure = e),
  );
  for (var i = 0; i < 500 && scanId == null && failure == null; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 20));
  }
  if (failure != null) throw failure!;
  return scanId ?? (throw TestFailure('Données de démonstration incomplètes'));
}

Future<String> _fill(TestApp app, Uint8List photo) async {
  final c = app.container;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final profile = (await (await c.read(profileRepositoryProvider.future))
      .getPrimaryProfile())!;

  // Quatre prises : une déjà passée, une en cours, deux à venir.
  final meds = await c.read(medicationRepositoryProvider.future);
  final minutes = now.hour * 60 + now.minute;
  int at(int delta) => (minutes + delta).clamp(0, 1439);
  Future<void> add(
    String name,
    String dosage,
    List<int> times, {
    String? instructions,
    bool active = true,
  }) => meds.saveMedication(
    profileId: profile.id,
    name: name,
    dosageText: dosage,
    form: MedicationForm.tablet,
    instructions: instructions,
    startDate: today.subtract(const Duration(days: 1)),
    isActive: active,
    schedules: [for (final t in times) ScheduleDraft(timeOfDayMinutes: t)],
  );
  await add('Metformine', '500 mg', [
    at(-90),
    at(12),
  ], instructions: 'Au milieu du repas');
  await add('Amlodipine', '5 mg', [at(180)]);
  await add('Acide folique', '5 mg', [at(-300)]);
  await add('Paracétamol', '1 g', [600], active: false);
  // Traitement commencé avant-hier : les prises passées sont de vrais oublis.
  await app.database
      .update(app.database.medicationSchedules)
      .write(
        MedicationSchedulesCompanion(
          updatedAt: Value(today.subtract(const Duration(days: 2))),
        ),
      );
  await meds.reconcileAndSyncReminders(
    profileId: profile.id,
    missedDelayMinutes: 120,
  );
  final intakes = await meds
      .watchIntakesForDay(profileId: profile.id, day: today)
      .first;
  await meds.markIntakeTaken(
    intakes.firstWhere((i) => i.medicationName == 'Metformine').id,
  );

  final log = await c.read(healthLogRepositoryProvider.future);
  for (final (i, (sys, dia)) in const [
    (142, 91),
    (138, 88),
    (145, 90),
    (134, 85),
    (130, 82),
  ].indexed) {
    await log.addBloodPressure(
      profileId: profile.id,
      systolicMmhg: sys,
      diastolicMmhg: dia,
      pulseBpm: 74 + i,
      measuredAt: now.subtract(Duration(days: 12 - i * 3)),
    );
  }
  await log.addBloodGlucose(
    profileId: profile.id,
    inputValue: 1.05,
    inputUnit: GlucoseDisplayUnit.gPerL,
    context: GlucoseContext.fasting,
    measuredAt: now.subtract(const Duration(days: 2)),
    note: 'Avant le petit déjeuner',
  );
  await log.addSymptom(
    profileId: profile.id,
    label: 'Maux de tête',
    severity: 2,
    measuredAt: now.subtract(const Duration(days: 1)),
  );

  final scans = await c.read(prescriptionRepositoryProvider.future);
  await scans.grantPrescriptionConsent(
    profileId: profile.id,
    aiProviderName: 'fake',
    aiProviderLabel: 'Exemple intégré, sans lecture de la photo',
    sendsImageAbroad: false,
  );
  await scans.saveEncryptedOfflineScan(
    profileId: profile.id,
    plainImageBytes: photo,
  );
  final scan = await scans.saveEncryptedOfflineScan(
    profileId: profile.id,
    plainImageBytes: photo,
  );
  await scans.analyzeSavedPrescription(
    profileId: profile.id,
    prescriptionId: scan.id,
  );
  return scan.id;
}
