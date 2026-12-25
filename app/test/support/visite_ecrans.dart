import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/router/app_router.dart';

import 'donnees_demo.dart';
import 'test_app.dart';

/// Écrans remplis de données, avec un texte prouvant qu'ils sont chargés.
Map<String, String> _screens(String scanId) => {
  '/today': 'Prises du jour',
  '/medications': 'Amlodipine',
  '/health-log': 'Dernière mesure',
  '/map': 'Pharmacies',
  '/more': 'Préférences',
  '/medications/new': 'Nom du médicament',
  '/medications/history': 'Metformine',
  '/health-log/new': 'Nouvelle mesure',
  '/health-log/new?type=blood_glucose': 'Moment de la mesure',
  '/health-log/new?type=symptom': 'Gravité ressentie',
  '/scan': 'Relire et valider',
  '/scan/review/$scanId': 'Médicament 1 sur 2',
  '/account': 'Connecté en tant que',
  '/consents': 'Accordé',
  '/legal': 'Protection de vos données',
  '/profile/edit': 'Maladies suivies',
  '/battery-guide': 'Pourquoi certains',
  '/medical-references': 'Ressources',
};

Finder get _verticalLists => find.byWidgetPredicate(
  (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
);

/// Parcourt chaque liste et appelle [check] à chaque position.
Future<void> _scrollThrough(
  WidgetTester tester,
  Future<void> Function() check, {
  double step = 400,
}) async {
  await check();
  final lists = _verticalLists
      .evaluate()
      .map((e) => (e as StatefulElement).state as ScrollableState)
      .toList();
  for (final list in lists) {
    if (!list.mounted) continue;
    final position = list.position;
    for (var i = 0; i < 40; i++) {
      if (!list.mounted || position.pixels >= position.maxScrollExtent) break;
      position.jumpTo(
        (position.pixels + step).clamp(0, position.maxScrollExtent).toDouble(),
      );
      await tester.pump();
      await check();
    }
  }
}

Future<void> visiterTousLesEcrans(
  WidgetTester tester, {
  required String theme,
  required Future<void> Function(String route) check,
  double step = 400,
}) async {
  final app = await pumpTestApp(
    tester,
    themeMode: theme,
    overpass: FakeOverpass(pois: demoPois),
    backend: DemoBackend(),
  );
  await pumpUntilFound(tester, find.text('Déverrouiller'));
  await _settle(tester);
  await _scrollThrough(tester, () => check('/lock'), step: step);
  await unlock(tester);
  final scanId = await remplirDonnees(tester, app);
  final GoRouter router = app.container.read(appRouterProvider);
  for (final MapEntry(key: route, value: text) in _screens(scanId).entries) {
    // Repasser par l'accueil recrée les formulaires dont seul le type change.
    if (route.contains('?')) {
      router.go('/today');
      await _settle(tester);
    }
    router.go(route);
    await _settle(tester);
    var found = false;
    await _scrollThrough(tester, () async {
      found = found || find.textContaining(text).evaluate().isNotEmpty;
      await check(route);
    }, step: step);
    expect(found, isTrue, reason: '$route : « $text » jamais affiché');
  }
}

/// Laisse la base, le déchiffrement et la transition d'écran se terminer.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}
