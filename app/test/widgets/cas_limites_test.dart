import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/core/network/backend_api_client.dart';
import 'package:sante_faso/core/router/app_router.dart';

import '../support/mock_channels.dart';
import '../support/test_app.dart';

class _BackendInjoignable implements BackendApiClient {
  @override
  Future<String?> getSignedInIdentifier() async => null;

  @override
  Future<bool> isSignedIn() async => false;

  @override
  Future<void> login({required String identifier, required String password}) =>
      throw const NetworkFailure();

  @override
  dynamic noSuchMethod(Invocation invocation) => throw const NetworkFailure();
}

void main() {
  setUp(mockPlatformChannels);

  Future<TestApp> openMap(WidgetTester tester, FakeOverpass overpass) async {
    usePhoneSize(tester);
    final app = await pumpTestApp(tester, overpass: overpass);
    await unlock(tester);
    await tapVisible(tester, find.text('Carte'));
    await pumpUntilFound(tester, find.byTooltip('Ma position GPS'));
    return app;
  }

  group('Verrouillage', () {
    testWidgets('un mauvais PIN est refusé avec le nombre d\'essais restants', (
      tester,
    ) async {
      usePhoneSize(tester);
      await pumpTestApp(tester);
      await pumpUntilFound(tester, find.text('Déverrouiller'));
      await tester.enterText(find.byType(EditableText), '9999');
      await tapVisible(tester, find.text('Déverrouiller'));
      await pumpUntilFound(tester, find.textContaining('4 essai(s)'));
      expect(find.text('Bonjour Awa'), findsNothing);
    });
  });

  group('Formulaires', () {
    testWidgets('une tension impossible est refusée', (tester) async {
      usePhoneSize(tester);
      final app = await pumpTestApp(tester);
      await unlock(tester);
      unawaited(
        app.container.read(appRouterProvider).push<void>('/health-log/new'),
      );
      await pumpUntilFound(tester, find.text('Nouvelle mesure'));
      await tester.enterText(
        find.widgetWithText(TextField, 'Systolique (mmHg) *'),
        '70',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Diastolique (mmHg) *'),
        '120',
      );
      await scrollTo(tester, find.text('Enregistrer'));
      await tapVisible(tester, find.text('Enregistrer'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Nouvelle mesure'), findsOneWidget);
      final rows = await tester.runAsync(
        () => app.database.select(app.database.healthMeasurements).get(),
      );
      expect(rows, isEmpty);
    });
  });

  group('Carte des soins', () {
    testWidgets('affiche les lieux renvoyés par l\'API', (tester) async {
      await openMap(tester, FakeOverpass(pois: [testPharmacy]));
      await tapVisible(tester, find.text('Liste'));
      await pumpUntilFound(tester, find.text('Pharmacie de test'));
    });

    testWidgets('hors ligne sans cache : message clair, pas de plantage', (
      tester,
    ) async {
      await openMap(tester, FakeOverpass(error: Exception('hors ligne')));
      await pumpUntilFound(tester, find.textContaining('Hors ligne'));
      await tapVisible(tester, find.text('Liste'));
      await pumpUntilFound(
        tester,
        find.text('Lieux non chargés'),
      );
      expect(find.text('Réessayer'), findsOneWidget);
    });

    testWidgets('aucun résultat : état vide', (tester) async {
      await openMap(tester, FakeOverpass());
      await tapVisible(tester, find.text('Liste'));
      await pumpUntilFound(
        tester,
        find.text('Aucun lieu trouvé dans cette zone'),
      );
    });

    testWidgets('permission de localisation refusée : choix d\'une ville', (
      tester,
    ) async {
      mockPlatformChannels(locationPermission: permissionDeniedForever);
      await openMap(tester, FakeOverpass());
      await tapVisible(tester, find.byTooltip('Ma position GPS'));
      await pumpUntilFound(tester, find.text('Localisation refusée'));
      expect(find.text('Choisir une ville'), findsOneWidget);
      expect(find.text('Ouvrir les paramètres'), findsOneWidget);
    });

    testWidgets('GPS désactivé : l\'utilisateur est prévenu', (tester) async {
      mockPlatformChannels(gpsEnabled: false);
      await openMap(tester, FakeOverpass());
      await tapVisible(tester, find.byTooltip('Ma position GPS'));
      await pumpUntilFound(tester, find.textContaining('GPS est désactivé'));
    });

    testWidgets('GPS utilisé pendant le premier chargement (non-régression)', (
      tester,
    ) async {
      final gate = Completer<void>();
      await openMap(tester, FakeOverpass(gate: gate.future));
      await tapVisible(tester, find.byTooltip('Ma position GPS'));
      await pumpUntilFound(tester, find.text('Carte — Ma position'));
      gate.complete();
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('Position GPS indisponible'), findsNothing);
    });
  });

  group('Compte (API de l\'équipe)', () {
    testWidgets('serveur injoignable : message d\'erreur à la connexion', (
      tester,
    ) async {
      usePhoneSize(tester);
      final app = await pumpTestApp(tester, backend: _BackendInjoignable());
      await unlock(tester);
      app.container.read(appRouterProvider).go('/account');
      await pumpUntilFound(tester, find.text('Se connecter'));

      await tapVisible(tester, find.text('Se connecter'));
      await pumpUntilFound(tester, find.textContaining('8 caractères) requis'));

      final fields = find.byType(TextField);
      await tester.enterText(fields.first, 'patient@test.bf');
      await tester.enterText(fields.last, 'motdepasse');
      await tapVisible(tester, find.text('Se connecter'));
      await pumpUntilFound(
        tester,
        find.textContaining('Impossible de joindre le serveur'),
      );
    });
  });
}
