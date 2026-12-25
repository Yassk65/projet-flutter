import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/app.dart';
import 'package:sante_faso/core/database/app_database.dart';
import 'package:sante_faso/core/network/backend_api_client.dart';
import 'package:sante_faso/core/providers/core_providers.dart';
import 'package:sante_faso/core/security/biometric_service.dart';
import 'package:sante_faso/core/security/pin_service.dart';
import 'package:sante_faso/core/security/secure_kv_store.dart';
import 'package:sante_faso/core/services/notification_service.dart';
import 'package:sante_faso/features/care_map/data/drift_care_map_repository.dart';
import 'package:sante_faso/features/care_map/domain/care_poi.dart';
import 'package:sante_faso/features/care_map/presentation/care_map_providers.dart';
import 'package:sante_faso/features/prescriptions/presentation/prescription_providers.dart';
import 'package:sante_faso/features/profile/data/drift_profile_repository.dart';

const testPin = '1234';

class MemoryKvStore implements SecureKvStore {
  final Map<String, String> _values = {};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);

  @override
  Future<void> deleteAll() async => _values.clear();
}

class NoBiometrics implements BiometricService {
  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<bool> authenticate({required String localizedReason}) async => false;
}

class FakeNotifications implements NotificationService {
  List<ScheduledReminderPayload> scheduled = const [];
  static const _granted = NotificationPermissionStatus(
    notificationsEnabled: true,
    exactAlarmsAllowed: true,
  );

  @override
  Future<void> initialize() async {}

  @override
  Future<String> getLocalTimezoneId() async => 'Africa/Ouagadougou';

  @override
  Future<NotificationPermissionStatus> checkPermissions() async => _granted;

  @override
  Future<NotificationPermissionStatus> requestPermissions() async => _granted;

  @override
  Future<bool> sendTestNotification() async => true;

  @override
  Future<void> syncScheduledReminders(
    List<ScheduledReminderPayload> reminders,
  ) async => scheduled = reminders;

  @override
  Future<void> cancelAll() async => scheduled = const [];
}

/// Client Overpass simulé : `error` non nul = réseau coupé ou serveur occupé.
class FakeOverpass implements OverpassClient {
  FakeOverpass({this.pois = const [], this.error, this.gate});

  final List<CarePoiEntity> pois;
  final Object? error;

  /// Permet de garder le premier chargement « en cours » pendant un test.
  final Future<void>? gate;

  @override
  Future<List<CarePoiEntity>> queryNearby({
    required double latitude,
    required double longitude,
    required double radiusMeters,
  }) async {
    await gate;
    if (error != null) throw error!;
    return pois;
  }
}

final testPharmacy = CarePoiEntity(
  id: 'node:1',
  category: CarePoiCategory.pharmacy,
  name: 'Pharmacie de test',
  latitude: 12.3714,
  longitude: -1.5197,
  cachedAt: DateTime(2026, 12, 24),
);

class TestApp {
  TestApp._(this.container, this.database, this.notifications);

  final ProviderContainer container;
  final AppDatabase database;
  final FakeNotifications notifications;
}

/// Lance la vraie application (`SanteFasoApp`) avec une base en mémoire et des
/// services simulés.
///
/// Avec [withProfile], un profil et le PIN [testPin] existent déjà : l'app
/// s'ouvre sur l'écran de verrouillage. Sinon, elle s'ouvre au premier lancement.
Future<TestApp> pumpTestApp(
  WidgetTester tester, {
  bool withProfile = true,
  String themeMode = 'light',
  OverpassClient? overpass,
  BackendApiClient? backend,
}) async {
  final db = AppDatabase.forTesting();
  final store = MemoryKvStore();
  final notifications = FakeNotifications();
  final pinService = PinService(store, pbkdf2Iterations: 10);

  if (withProfile) {
    await tester.runAsync(() async {
      await pinService.setPin(testPin);
      final repo = DriftProfileRepository(db);
      final profile = await repo.upsertPrimaryProfile(
        displayName: 'Awa',
        conditions: const [],
      );
      await repo.updatePreferences(profileId: profile.id, themeMode: themeMode);
    });
  }

  final container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWith((ref) async => db),
      secureKvStoreProvider.overrideWithValue(store),
      pinServiceProvider.overrideWithValue(pinService),
      biometricServiceProvider.overrideWithValue(NoBiometrics()),
      notificationServiceProvider.overrideWithValue(notifications),
      overpassClientProvider.overrideWithValue(overpass ?? FakeOverpass()),
      if (backend != null) backendApiClientProvider.overrideWithValue(backend),
    ],
  );

  addTearDown(() async {
    // Démonte l'app avant de fermer la base pour arrêter les flux Drift.
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const SanteFasoApp(),
    ),
  );
  return TestApp._(container, db, notifications);
}

/// Attend l'apparition de [finder] (base, chiffrement et flux sont asynchrones).
Future<void> pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final watch = Stopwatch()..start();
  while (watch.elapsed < timeout) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) {
      // Laisse finir la transition d'écran.
      await tester.pump(const Duration(milliseconds: 400));
      return;
    }
  }
  fail('Introuvable après ${timeout.inSeconds} s : $finder');
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(finder);
  await tester.pump();
}

/// Change d'onglet : les bulles fermées n'affichent que leur icône.
Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(find.byTooltip(label));
  await tester.pump();
}

/// Fait défiler la liste verticale au premier plan jusqu'à [finder].
Future<void> scrollTo(WidgetTester tester, Finder finder) =>
    tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .byWidgetPredicate(
            // Un champ de plusieurs lignes contient aussi un défilement, exclu ici.
            (w) =>
                w is Scrollable &&
                w.axisDirection == AxisDirection.down &&
                !w.excludeFromSemantics,
          )
          .last,
    );

/// Déverrouille l'app avec [testPin] et attend l'écran « Aujourd'hui ».
Future<void> unlock(WidgetTester tester) async {
  await pumpUntilFound(tester, find.text('Déverrouiller'));
  await tester.enterText(find.byType(EditableText), testPin);
  // Le champ actif se recadre lui-même : attendre qu'il ait fini.
  await tester.pump(const Duration(milliseconds: 500));
  await tapVisible(tester, find.text('Déverrouiller'));
  await pumpUntilFound(tester, find.text('Bonjour Awa'));
}
