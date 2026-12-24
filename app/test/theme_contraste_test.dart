import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/theme/app_theme.dart';

/// Rapport de contraste WCAG entre deux couleurs (de 1 à 21).
double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  test('la formule donne 21 pour noir sur blanc', () {
    expect(contrast(Colors.black, Colors.white), closeTo(21, 0.01));
  });

  // Plein soleil : niveau AAA (7:1). Autres thèmes : niveau AA (4,5:1).
  final themes = {
    'clair': (AppTheme.light(), 4.5),
    'sombre': (AppTheme.dark(), 4.5),
    'plein soleil': (AppTheme.sun(), 7.0),
  };
  for (final MapEntry(key: name, value: (theme, minimum)) in themes.entries) {
    test('contrastes du thème $name', () {
      final s = theme.colorScheme;
      final t = theme.extension<AppTones>()!;
      final card = theme.cardTheme.color!;
      final texts = {
        'texte / fond': (s.onSurface, s.surface),
        'texte / carte': (s.onSurface, card),
        'texte secondaire / fond': (s.onSurfaceVariant, s.surface),
        'texte secondaire / carte': (s.onSurfaceVariant, card),
        'texte / gris': (s.onSurface, s.surfaceContainerHighest),
        'bouton principal': (s.onPrimary, s.primary),
        'lien / fond': (s.primary, s.surface),
        'information': (s.onPrimaryContainer, s.primaryContainer),
        'attention': (s.onSecondaryContainer, s.secondaryContainer),
        'danger': (s.onErrorContainer, s.errorContainer),
        'erreur / fond': (s.error, s.surface),
        'bouton supprimer': (s.onError, s.error),
        'réussite': (t.onSuccessContainer, t.successContainer),
      };
      for (final e in texts.entries) {
        final ratio = contrast(e.value.$1, e.value.$2);
        expect(
          ratio,
          greaterThanOrEqualTo(minimum),
          reason: '${e.key} : $ratio',
        );
      }
      // Contours de champs, icônes et bande du jour : 3:1.
      final graphics = {
        'contour de champ': (s.outline, card),
        'prise validée': (t.success, s.surface),
        'courbe diastolique': (s.secondary, card),
      };
      for (final e in graphics.entries) {
        final ratio = contrast(e.value.$1, e.value.$2);
        expect(ratio, greaterThanOrEqualTo(3), reason: '${e.key} : $ratio');
      }
    });
  }
}
