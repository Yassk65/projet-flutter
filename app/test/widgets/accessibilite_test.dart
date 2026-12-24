import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/mock_channels.dart';
import '../support/visite_ecrans.dart';

void main() {
  setUp(mockPlatformChannels);

  for (final theme in ['light', 'dark', 'sun']) {
    testWidgets(
      'accessibilité, thème « $theme » : cibles, étiquettes, contraste',
      (tester) async {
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
              if (!result.passed) problems.add('$route : ${result.reason}');
            }
          },
        );
        expect(problems, isEmpty, reason: problems.join('\n'));
        semantics.dispose();
      },
    );
  }
}
