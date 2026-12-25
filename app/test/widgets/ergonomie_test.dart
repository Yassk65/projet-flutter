import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/router/app_router.dart';
import 'package:sante_faso/core/theme/app_theme.dart';
import 'package:sante_faso/core/widgets/scene.dart';
import 'package:sante_faso/features/health_log/presentation/health_log_screen.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';
import 'package:sante_faso/features/medications/presentation/intake_widgets.dart';

import '../support/donnees_demo.dart';
import '../support/mock_channels.dart';
import '../support/test_app.dart';

void main() {
  setUp(mockPlatformChannels);

  testWidgets('une touche active le mode plein soleil, une autre le quitte', (
    tester,
  ) async {
    usePhoneSize(tester);
    await pumpTestApp(tester, themeMode: 'dark');
    await unlock(tester);
    ThemeData theme() => Theme.of(tester.element(find.text('Bonjour Awa')));

    await tester.tap(find.byTooltip('Mode plein soleil'));
    await pumpUntilFound(
      tester,
      find.byTooltip('Quitter le mode plein soleil'),
    );
    expect(theme().extension<AppTones>()!.borderWidth, 2);
    expect(theme().brightness, Brightness.light);
    expect(find.byType(Scene), findsWidgets, reason: 'plein soleil illustré');

    await tester.tap(find.byTooltip('Quitter le mode plein soleil'));
    await pumpUntilFound(tester, find.byTooltip('Mode plein soleil'));
    expect(theme().brightness, Brightness.dark);
    expect(find.byType(Scene), findsWidgets, reason: 'thème sombre illustré');
  });

  testWidgets('une prise validée par erreur peut être annulée', (tester) async {
    usePhoneSize(tester);
    final app = await pumpTestApp(tester, backend: DemoBackend());
    await unlock(tester);
    await remplirDonnees(tester, app);
    await pumpUntilFound(tester, find.text('1 prise sur 4 validée'));

    await tapVisible(tester, find.text('Pris').first);
    await pumpUntilFound(tester, find.text('2 prises sur 4 validées'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Annuler'));
    await pumpUntilFound(tester, find.text('1 prise sur 4 validée'));
  });

  testWidgets(
    'ordonnance : la forme est obligatoire avant de créer un rappel',
    (tester) async {
      usePhoneSize(tester);
      final app = await pumpTestApp(tester, backend: DemoBackend());
      await unlock(tester);
      final scanId = await remplirDonnees(tester, app);
      app.container.read(appRouterProvider).go('/scan/review/$scanId');
      await pumpUntilFound(tester, find.text('Médicament 1 sur 2'));

      final confirm = find.text("J'ai vérifié, créer le rappel").first;
      await tapVisible(tester, confirm);
      await tester.pump();
      expect(find.text('Choisissez la forme du médicament.'), findsOneWidget);

      await tapVisible(tester, find.text('Sirop').first);
      await tapVisible(tester, confirm);
      await pumpUntilFound(tester, find.text('Validé, rappels créés'));
    },
  );

  test('l\'axe du graphique porte des valeurs rondes', () {
    final bp = roundAxis([82, 145]);
    expect((bp.min, bp.max, bp.step), (80, 160, 20));
    final same = roundAxis([120, 120]);
    expect(same.max, greaterThan(same.min));
  });

  test('le délai avant une prise est écrit en clair', () {
    final now = DateTime(2026, 12, 24, 12);
    String at(int minutes) =>
        relativeDelay(now.add(Duration(minutes: minutes)), now);
    expect(at(0), 'maintenant');
    expect(at(25), 'dans 25 min');
    expect(at(125), 'dans 2 h 05');
    expect(at(-60), 'il y a 1 h');
  });

  test('des prises à la même heure sont présentées ensemble', () {
    IntakeLogEntity intake(String id, int hour, IntakeStatus status) =>
        IntakeLogEntity(
          id: id,
          scheduleId: id,
          medicationId: id,
          profileId: 'p',
          medicationName: id,
          dosageText: '1',
          doseQuantityText: '1',
          scheduledAt: DateTime(2026, 12, 24, hour),
          timezoneId: 'Africa/Ouagadougou',
          status: status,
        );
    final next = nextIntakes([
      intake('a', 7, IntakeStatus.taken),
      intake('b', 20, IntakeStatus.pending),
      intake('c', 12, IntakeStatus.pending),
      intake('d', 12, IntakeStatus.pending),
    ]);
    expect(next.map((i) => i.id), ['c', 'd']);
  });
}
