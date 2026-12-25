import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/mock_channels.dart';
import '../support/visite_ecrans.dart';

void main() {
  setUp(mockPlatformChannels);

  group('Texte agrandi à 200 % : aucun contenu coupé', () {
    for (final (name, size) in const [
      ('petit téléphone 320x568', Size(320, 568)),
      ('téléphone 360x800', Size(360, 800)),
      ('paysage 740x360', Size(740, 360)),
    ]) {
      testWidgets(name, (tester) async {
        useScreenSize(tester, size);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await visiterTousLesEcrans(
          tester,
          theme: 'light',
          step: 250,
          check: (route) async =>
              expect(tester.takeException(), isNull, reason: route),
        );
      });
    }
  });
}
