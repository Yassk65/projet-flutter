import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/router/app_router.dart';

import '../test/flutter_test_config.dart' as config;
import '../test/support/donnees_demo.dart';
import '../test/support/mock_channels.dart';
import '../test/support/test_app.dart';

/// Génère les images de `docs/captures/` à partir des vrais écrans, avec des
/// données fictives :
///   flutter test tool/captures_test.dart --update-goldens
void main() => config.testExecutable(() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  final icons = File(
    '$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
  );
  final loader = FontLoader('MaterialIcons')
    ..addFont(icons.readAsBytes().then(ByteData.sublistView));
  await loader.load();

  setUp(mockPlatformChannels);

  Future<void> capture(
    WidgetTester tester,
    String theme,
    Size size,
    Map<String, (String, String)> shots,
  ) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = size * 2;
    addTearDown(tester.view.reset);
    final app = await pumpTestApp(
      tester,
      themeMode: theme,
      overpass: FakeOverpass(pois: demoPois),
      backend: DemoBackend(),
    );
    await unlock(tester);
    final scanId = await remplirDonnees(tester, app);
    final GoRouter router = app.container.read(appRouterProvider);
    for (final MapEntry(key: name, value: (route, text)) in shots.entries) {
      router.go(route.replaceAll('{scan}', scanId));
      await pumpUntilFound(tester, find.textContaining(text));
      if (route.contains('review')) {
        await tester.runAsync(
          () => precacheImage(
            tester.widget<Image>(find.byType(Image).first).image,
            tester.element(find.byType(Image).first),
          ),
        );
      }
      await tester.pump(const Duration(seconds: 1));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../../docs/captures/$name.png'),
      );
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
});
