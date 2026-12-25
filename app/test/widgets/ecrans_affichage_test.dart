import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/router/app_router.dart';
import 'package:sante_faso/core/widgets/bubble_nav_bar.dart';

import '../support/mock_channels.dart';
import '../support/test_app.dart';

/// Texte attendu sur chaque écran une fois ses données chargées.
const _screens = {
  '/today': "Aucune prise prévue aujourd'hui",
  '/medications': 'Vérifier mes rappels',
  '/health-log': 'Aucune mesure sur cette période',
  '/map': 'Pharmacies',
  '/more': 'Préférences',
  '/medications/new': 'Nom du médicament',
  '/medications/history': 'Historique',
  '/health-log/new': 'Nouvelle mesure',
  '/scan': 'Aucune ordonnance scannée',
  '/account': 'Compte facultatif',
  '/consents': 'Consentements',
  '/legal': 'Mentions légales',
  '/profile/edit': 'Nom ou prénom',
  '/battery-guide': 'batterie',
  '/medical-references': 'Ressources',
};

Future<void> _scrollThrough(WidgetTester tester) async {
  final verticals = find.byWidgetPredicate(
    (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
  );
  for (final element in verticals.evaluate().toList()) {
    if (!element.mounted) continue;
    final position = tester
        .state<ScrollableState>(find.byWidget(element.widget))
        .position;
    for (var step = 0; step < 20; step++) {
      if (position.pixels >= position.maxScrollExtent) break;
      position.jumpTo(
        (position.pixels + 200).clamp(0, position.maxScrollExtent).toDouble(),
      );
      await tester.pump();
    }
  }
}

void main() {
  setUp(mockPlatformChannels);

  const sizes = {
    'téléphone 360x640': Size(360, 640),
    'petit téléphone 320x568': Size(320, 568),
    'paysage 740x360': Size(740, 360),
    'tablette 1024x768': Size(1024, 768),
  };

  // Un débordement (« RenderFlex overflowed ») fait échouer le test.
  for (final entry in sizes.entries) {
    testWidgets('tous les écrans tiennent sur ${entry.key}', (tester) async {
      useScreenSize(tester, entry.value);
      final app = await pumpTestApp(tester);
      await unlock(tester);

      final GoRouter router = app.container.read(appRouterProvider);
      for (final screen in _screens.entries) {
        router.go(screen.key);
        await pumpUntilFound(
          tester,
          find.textContaining(screen.value, skipOffstage: false),
        );
        // Un débordement n'est signalé que s'il est dessiné : on parcourt tout l'écran.
        await _scrollThrough(tester);
        expect(tester.takeException(), isNull, reason: screen.key);
      }
    });
  }

  testWidgets('la navigation passe en rail latéral sur grand écran', (
    tester,
  ) async {
    useScreenSize(tester, const Size(1024, 768));
    await pumpTestApp(tester);
    await unlock(tester);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(BubbleNavBar), findsNothing);

    await tapVisible(tester, find.text('Carnet'));
    await pumpUntilFound(tester, find.text('Aucune mesure sur cette période'));
  });

  testWidgets('la navigation reste en bas sur téléphone', (tester) async {
    usePhoneSize(tester);
    await pumpTestApp(tester);
    await unlock(tester);
    expect(find.byType(BubbleNavBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
  });

  testWidgets('chaque destination a sa bulle : seule la choisie est déroulée', (
    tester,
  ) async {
    usePhoneSize(tester);
    await pumpTestApp(tester);
    await unlock(tester);
    double width(String label) => tester.getSize(find.byTooltip(label)).width;
    expect(width("Aujourd'hui"), greaterThan(width('Carnet') * 1.8));

    await openTab(tester, 'Carnet');
    await tester.pump(const Duration(milliseconds: 100));
    // On change d'avis pendant le mouvement : rien ne déborde.
    await openTab(tester, 'Médicaments');
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 60));
      expect(tester.takeException(), isNull);
    }
    expect(width('Médicaments'), greaterThan(width('Carnet') * 1.8));
    expect(width("Aujourd'hui"), closeTo(width('Carnet'), 0.1));
  });

  for (final mode in ['light', 'dark']) {
    testWidgets('le thème « $mode » du profil est appliqué', (tester) async {
      usePhoneSize(tester);
      await pumpTestApp(tester, themeMode: mode);
      await unlock(tester);
      final context = tester.element(find.text('Bonjour Awa'));
      expect(Theme.of(context).brightness.name, mode);
    });
  }
}
