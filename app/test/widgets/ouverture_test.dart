import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/features/lock/presentation/intro_carousel.dart';
import 'package:sante_faso/features/lock/presentation/splash_screen.dart';

import '../support/mock_channels.dart';
import '../support/test_app.dart';

void main() {
  setUp(mockPlatformChannels);

  testWidgets('l\'ouverture se joue en entier puis laisse place au PIN', (
    tester,
  ) async {
    usePhoneSize(tester);
    await pumpTestApp(tester);
    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('SANTÉ+ FASO'), findsOneWidget);
    await pumpUntilFound(tester, find.text('Déverrouiller'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SplashScreen), findsNothing);
  });

  testWidgets('une touche passe l\'ouverture', (tester) async {
    usePhoneSize(tester);
    await pumpTestApp(tester);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byType(SplashScreen));
    // Bien avant les 2,8 s de l'animation (l'horloge du test est simulée).
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Déverrouiller'), findsOneWidget);
  });

  testWidgets('animations réduites : image fixe, puis l\'app', (tester) async {
    usePhoneSize(tester);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );
    await pumpTestApp(tester);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Votre santé, en famille.'), findsOneWidget);
    await pumpUntilFound(tester, find.text('Déverrouiller'));
  });

  for (final (size, scale) in const [
    (Size(320, 568), 1.0),
    (Size(320, 568), 2.0),
    (Size(390, 844), 1.0),
    (Size(740, 360), 1.0),
    (Size(740, 360), 2.0),
    (Size(1024, 768), 1.0),
  ]) {
    testWidgets(
      'pages de bienvenue sur ${size.width.round()}x${size.height.round()}, texte x$scale',
      (tester) async {
        useScreenSize(tester, size);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpTestApp(tester, withProfile: false);
        await pumpUntilFound(tester, find.byType(IntroCarousel));
        for (var i = 0; i < 3; i++) {
          await tester.tap(find.text('Suivant'));
          for (var f = 0; f < 8; f++) {
            await tester.pump(const Duration(milliseconds: 80));
          }
          expect(tester.takeException(), isNull);
        }
        await tester.tap(find.text('Commencer'));
        await pumpUntilFound(tester, find.text('Étape 1 sur 5'));
        expect(tester.takeException(), isNull);
      },
    );
  }
}
