import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/widgets/sky.dart';

import '../support/mock_channels.dart';
import '../support/visite_ecrans.dart';

/// Le contrôle lit des pixels : sur le texte fin et clair de la barre du bas,
/// il prend le lissage des lettres pour leur couleur. Les vraies couleurs sont
/// vérifiées dans `theme_contraste_test.dart`.
bool _isNavBarContrast(String block) =>
    block.contains('Expected contrast ratio') &&
    RegExp('label: "(Aujourd\'hui|Médicaments|Carnet|Carte|Mon espace)"')
        .hasMatch(block);

void main() {
  setUp(mockPlatformChannels);

  // Le ciel change de couleur avec l'heure : on contrôle aussi ses extrêmes.
  for (final (theme, hour) in [
    ('light', 8),
    ('light', 12),
    ('light', 18),
    ('light', 22),
    ('dark', 12),
    ('sun', 12),
  ]) {
    testWidgets(
      'accessibilité, thème « $theme » à $hour h : cibles, étiquettes, contraste',
      (tester) async {
        SkyTones.clock = () => DateTime(2026, 12, 25, hour);
        addTearDown(() => SkyTones.clock = DateTime.now);
        final semantics = tester.ensureSemantics();
        useScreenSize(tester, const Size(360, 800));
        final problems = <String>{};
        await visiterTousLesEcrans(
          tester,
          theme: theme,
          check: (route) async {
            expect(tester.takeException(), isNull, reason: route);
            for (final guideline in [
              androidTapTargetGuideline, // au moins 48 x 48 dp
              labeledTapTargetGuideline, // lisible par TalkBack
              if (route != '/map') textContrastGuideline,
            ]) {
              final result = await guideline.evaluate(tester);
              if (result.passed) continue;
              // Un bloc par élément signalé.
              for (final block in result.reason!.split('See also:')) {
                if (block.contains('SemanticsNode') &&
                    !_isNavBarContrast(block)) {
                  problems.add('$route : $block');
                }
              }
            }
          },
        );
        expect(problems, isEmpty, reason: problems.join('\n'));
        semantics.dispose();
      },
    );
  }
}
