import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/router/app_router.dart';
import 'package:sante_faso/core/widgets/sky.dart';

import '../test/flutter_test_config.dart' as config;
import '../test/support/donnees_demo.dart';
import '../test/support/mock_channels.dart';
import '../test/support/test_app.dart';

/// Génère les images de `docs/captures/` à partir des vrais écrans, avec des
/// données fictives :
///   flutter test tool/captures_test.dart --update-goldens
void repaintAll(RenderObject object) {
  object.markNeedsPaint();
  object.visitChildren(repaintAll);
}

void main() => config.testExecutable(() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  final icons = File(
    '$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
  );
  final loader = FontLoader('MaterialIcons')
    ..addFont(icons.readAsBytes().then(ByteData.sublistView));
  await loader.load();

  setUp(() {
    mockPlatformChannels();
    // Ciel de midi, comme sur les maquettes.
    SkyTones.clock = () => DateTime(2026, 12, 25, 12, 18);
  });

  Future<void> snap(WidgetTester tester, String name) async {
    // Les tests remplacent les ombres par des aplats : ici, on veut les vraies.
    debugDisableShadows = false;
    await tester.pump(const Duration(milliseconds: 20));
    for (final e in find.byType(MaterialApp).evaluate()) {
      e.renderObject?.visitChildren(repaintAll);
    }
    await tester.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../docs/captures/$name.png'),
    );
    debugDisableShadows = true;
  }

  Future<void> capture(
    WidgetTester tester,
    String theme,
    Size size,
    Map<String, (String, String)> shots, {
    double textScale = 1,
  }) async {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = size * 2;
    tester.view.padding = const FakeViewPadding(top: 56);
    tester.view.viewPadding = const FakeViewPadding(top: 56);
    addTearDown(tester.view.reset);
    final app = await pumpTestApp(
      tester,
      themeMode: theme,
      overpass: FakeOverpass(pois: demoPois),
      backend: DemoBackend(),
    );
    if (shots.keys.first == 'verrouillage') {
      await pumpUntilFound(tester, find.text('Code PIN'));
      await tester.pump(const Duration(seconds: 1));
      return snap(tester, 'verrouillage');
    }
    await unlock(tester);
    final scanId = await remplirDonnees(tester, app);
    final GoRouter router = app.container.read(appRouterProvider);
    for (final MapEntry(key: name, value: (route, text)) in shots.entries) {
      router.go(route.replaceAll('{scan}', scanId));
      await pumpUntilFound(tester, find.textContaining(text));
      await tester.pump();
      await tester.runAsync(() async {
        for (final e in find.byType(Image).evaluate().toList()) {
          await precacheImage((e.widget as Image).image, e);
        }
      });
      await tester.pump(const Duration(seconds: 1));
      await snap(tester, name);
    }
  }

  const phone = Size(390, 844);
  testWidgets(
    'clair',
    (t) => capture(t, 'light', phone, {
      'aujourdhui': ('/today', 'Prises du jour'),
      'medicaments': ('/medications', 'Amlodipine'),
      'carnet': ('/health-log', 'Dernière mesure'),
      'nouvelle_mesure': ('/health-log/new', 'Nouvelle mesure'),
      'nouveau_medicament': ('/medications/new', 'Horaires de prise'),
      'plus': ('/more', 'Préférences'),
      'historique': ('/medications/history', 'Metformine'),
      'compte': ('/account', 'Connecté'),
      'consentements': ('/consents', 'Accordé'),
      'carte': ('/map', 'Pharmacies'),
      'scan': ('/scan', 'Relire et valider'),
      'relecture': ('/scan/review/{scan}', 'Comparez chaque'),
      'batterie': ('/battery-guide', 'Pourquoi certains'),
      'profil': ('/profile/edit', 'Maladies suivies'),
      'ressources': ('/medical-references', 'Source'),
      'mentions': ('/legal', 'À propos de SANTÉ+ FASO'),
    }),
  );
  testWidgets(
    'sombre',
    (t) => capture(t, 'dark', phone, {
      'aujourdhui_sombre': ('/today', 'Prises du jour'),
      'carnet_sombre': ('/health-log', 'Dernière mesure'),
    }),
  );
  testWidgets(
    'soleil',
    (t) => capture(t, 'sun', phone, {
      'aujourdhui_soleil': ('/today', 'Prises du jour'),
      'carnet_soleil': ('/health-log', 'Dernière mesure'),
    }),
  );
  testWidgets(
    'tablette',
    (t) => capture(t, 'light', const Size(1024, 700), {
      'aujourdhui_tablette': ('/today', 'Prises du jour'),
    }),
  );
  testWidgets('nuit', (t) {
    SkyTones.clock = () => DateTime(2026, 12, 25, 21);
    return capture(t, 'light', phone, {
      'aujourdhui_nuit': ('/today', 'Prises du jour'),
      'scan_nuit': ('/scan', 'Relire et valider'),
    });
  });
  testWidgets(
    'texte à 200 %',
    (t) => capture(t, 'light', phone, {
      'aujourdhui_texte_200': ('/today', 'Prochaine prise'),
      'carnet_texte_200': ('/health-log', 'Dernière mesure'),
    }, textScale: 2),
  );
  testWidgets(
    'verrouillage',
    (t) => capture(t, 'light', phone, {'verrouillage': ('', '')}),
  );
  testWidgets('premier lancement', (tester) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = phone * 2;
    tester.view.padding = const FakeViewPadding(top: 56);
    tester.view.viewPadding = const FakeViewPadding(top: 56);
    addTearDown(tester.view.reset);
    await pumpTestApp(tester, withProfile: false);
    await pumpUntilFound(tester, find.text('Continuer'));
    await tester.runAsync(() async {
      for (final e in find.byType(Image).evaluate().toList()) {
        await precacheImage((e.widget as Image).image, e);
      }
    });
    await tester.pump(const Duration(seconds: 1));
    await snap(tester, 'premier_lancement');
  });
});
