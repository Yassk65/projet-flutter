import 'package:material_ui/material_ui.dart';

/// Teintes d'accompagnement : elles rendent les rubriques reconnaissables, sans
/// jamais porter une information à elles seules.
enum Hue { coral, sun, mint, lilac, sky }

/// Couleurs absentes de [ColorScheme].
///
/// Le vert feuille est réservé à « Pris / réussi » ; la couleur de l'app est un
/// vert de soin profond, toujours associé à un verbe d'action.
class AppTones extends ThemeExtension<AppTones> {
  const AppTones({
    required this.success,
    required this.successContainer,
    required this.navBubble,
    required this.skyButton,
    required this.borderWidth,
    required this.hues,
  });

  final Color success;
  final Color successContainer;

  /// Bulle d'une destination inactive de la barre du bas.
  final Color navBubble;

  /// Boutons ronds et puces posés sur le ciel.
  final Color skyButton;

  /// Épaisseur des contours : plus forte en mode plein soleil.
  final double borderWidth;

  /// (fond, contenu) de chaque teinte.
  final Map<Hue, (Color, Color)> hues;

  Color get onSuccessContainer => success;

  /// Mode plein soleil : contours épais, aucune ombre.
  bool get isSun => borderWidth >= 2;

  static AppTones of(BuildContext context) =>
      Theme.of(context).extension<AppTones>()!;

  @override
  AppTones copyWith() => this;

  @override
  AppTones lerp(AppTones? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

/// Contour complet dont le libellé reste à l'intérieur du champ, au-dessus du
/// texte saisi : il ne coupe pas le trait et garde un fond uni.
class _FieldBorder extends OutlineInputBorder {
  const _FieldBorder({super.borderSide, super.borderRadius});

  @override
  bool get isOutline => false;

  @override
  _FieldBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
  }) => _FieldBorder(
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius ?? this.borderRadius,
  );

  @override
  _FieldBorder scale(double t) => _FieldBorder(
    borderSide: borderSide.scale(t),
    borderRadius: borderRadius * t,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is _FieldBorder
      ? _FieldBorder(
          borderSide: BorderSide.lerp(a.borderSide, borderSide, t),
          borderRadius: borderRadius,
        )
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => b is _FieldBorder
      ? _FieldBorder(
          borderSide: BorderSide.lerp(borderSide, b.borderSide, t),
          borderRadius: borderRadius,
        )
      : super.lerpTo(b, t);

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) => super.paint(canvas, rect, textDirection: textDirection);
}

/// Thèmes « Comme à la maison » : crème, vert de soin et touches de soleil et de
/// corail. Vérifiés par `test/theme_contraste_test.dart` :
/// - clair et sombre : textes ≥ 4,5:1 et contours de champs ≥ 3:1 (WCAG AA) ;
/// - plein soleil : textes ≥ 7:1 (WCAG AAA), contours épais.
class AppTheme {
  const AppTheme._();

  static const fontFamily = 'Outfit';

  static ThemeData light() => _build(
    page: const Color(0xFFFDF7EF),
    const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF0A6656),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFDDF1EC),
      onPrimaryContainer: Color(0xFF084C41),
      secondary: Color(0xFF7A4300),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFFFEBC8),
      onSecondaryContainer: Color(0xFF6E3D00),
      error: Color(0xFFB3261E),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFFFE4DF),
      onErrorContainer: Color(0xFFA32018),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF17292B),
      surfaceContainerHighest: Color(0xFFF3ECE2),
      onSurfaceVariant: Color(0xFF52605F),
      outline: Color(0xFF75827F),
      outlineVariant: Color(0xFFEAE2D6),
      inverseSurface: Color(0xFF17383A),
      onInverseSurface: Color(0xFFFFFFFF),
    ),
    const AppTones(
      success: Color(0xFF1B6B36),
      successContainer: Color(0xFFE0F3DC),
      navBubble: Color(0xFFFFFFFF),
      skyButton: Color(0xFFFFFFFF),
      borderWidth: 1.5,
      hues: {
        Hue.coral: (Color(0xFFFFE1D6), Color(0xFF98391A)),
        Hue.sun: (Color(0xFFFFEDC2), Color(0xFF714600)),
        Hue.mint: (Color(0xFFD3F0E8), Color(0xFF0A5A4C)),
        Hue.lilac: (Color(0xFFE9E3FC), Color(0xFF4C3A97)),
        Hue.sky: (Color(0xFFDAECFA), Color(0xFF1D4F85)),
      },
    ),
  );

  static ThemeData dark() => _build(
    page: const Color(0xFF0E1819),
    const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF8BDCC8),
      onPrimary: Color(0xFF06302A),
      primaryContainer: Color(0xFF213A3B),
      onPrimaryContainer: Color(0xFFD2F2EC),
      secondary: Color(0xFFFFD08A),
      onSecondary: Color(0xFF402D10),
      secondaryContainer: Color(0xFF402D10),
      onSecondaryContainer: Color(0xFFFFD08A),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF3B0B08),
      errorContainer: Color(0xFF4E1F1B),
      onErrorContainer: Color(0xFFFFB4AB),
      surface: Color(0xFF182627),
      onSurface: Color(0xFFF4F1EA),
      surfaceContainerHighest: Color(0xFF263839),
      onSurfaceVariant: Color(0xFFB9C6C4),
      outline: Color(0xFF879694),
      outlineVariant: Color(0xFF2C3E3F),
      inverseSurface: Color(0xFFF4F1EA),
      onInverseSurface: Color(0xFF17292B),
    ),
    const AppTones(
      success: Color(0xFF9BDD9F),
      successContainer: Color(0xFF1B3D24),
      navBubble: Color(0xFF223334),
      skyButton: Color(0xFF223536),
      borderWidth: 1.5,
      hues: {
        Hue.coral: (Color(0xFF4A2A20), Color(0xFFFFB99F)),
        Hue.sun: (Color(0xFF423312), Color(0xFFFFD98C)),
        Hue.mint: (Color(0xFF163E3A), Color(0xFF93E2D3)),
        Hue.lilac: (Color(0xFF312A54), Color(0xFFD2C7FF)),
        Hue.sky: (Color(0xFF1C354E), Color(0xFFACD3FA)),
      },
    ),
  );

  static const _black = Color(0xFF000000);
  static const _white = Color(0xFFFFFFFF);
  static const _ink = Color(0xFF17292B);

  /// Mode plein soleil : le même design, avec des encres foncées, un texte noir
  /// et des contours épais.
  static ThemeData sun() => _build(
    page: _white,
    const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF064A3E),
      onPrimary: _white,
      primaryContainer: Color(0xFFDDF1EC),
      onPrimaryContainer: Color(0xFF05392F),
      secondary: Color(0xFF4A2600),
      onSecondary: _white,
      secondaryContainer: Color(0xFFFFEBC8),
      onSecondaryContainer: Color(0xFF4A2600),
      error: Color(0xFF7A0008),
      onError: _white,
      errorContainer: Color(0xFFFFE4DF),
      onErrorContainer: Color(0xFF7A0008),
      surface: _white,
      onSurface: _black,
      surfaceContainerHighest: Color(0xFFF3ECE2),
      onSurfaceVariant: _black,
      outline: _ink,
      outlineVariant: _ink,
      inverseSurface: _black,
      onInverseSurface: _white,
    ),
    const AppTones(
      success: Color(0xFF003D1C),
      successContainer: Color(0xFFE0F3DC),
      navBubble: _white,
      skyButton: _white,
      borderWidth: 2,
      hues: {
        Hue.coral: (Color(0xFFFFE1D6), Color(0xFF6B2209)),
        Hue.sun: (Color(0xFFFFEDC2), Color(0xFF4A2D00)),
        Hue.mint: (Color(0xFFD3F0E8), Color(0xFF05392F)),
        Hue.lilac: (Color(0xFFE9E3FC), Color(0xFF33237A)),
        Hue.sky: (Color(0xFFDAECFA), Color(0xFF0E3560)),
      },
    ),
  );

  static ThemeData _build(
    ColorScheme scheme,
    AppTones tones, {
    required Color page,
  }) {
    TextStyle style(
      double size,
      FontWeight weight,
      double height, [
      double spacing = 0,
    ]) => TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: spacing,
    );
    const regular = FontWeight.w400;
    const bold = FontWeight.w700;

    // Aucune taille sous 15 (13 dans la barre du bas) : lisible à bout de bras.
    final textTheme = ThemeData(brightness: scheme.brightness).textTheme
        .copyWith(
          displayLarge: style(82, bold, 0.95, -3.7),
          displaySmall: style(44, bold, 1.05, -1),
          headlineMedium: style(28, bold, 1.15, -0.4),
          headlineSmall: style(28, bold, 1.15, -0.4),
          titleLarge: style(22, bold, 1.2, -0.2),
          titleMedium: style(17, bold, 1.4),
          titleSmall: style(17, bold, 1.4),
          bodyLarge: style(17, regular, 1.4),
          bodyMedium: style(17, regular, 1.4),
          bodySmall: style(15, regular, 1.35),
          labelLarge: style(17, bold, 1.2),
          labelMedium: style(15, bold, 1.35),
          labelSmall: style(15, bold, 1.35),
        )
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    // En plein soleil les fonds teintés se voient mal : un contour les entoure.
    final sunSide = tones.isSun
        ? BorderSide(color: scheme.outline, width: 2)
        : BorderSide.none;
    const buttonPadding = EdgeInsets.symmetric(horizontal: 20, vertical: 12);
    _FieldBorder fieldBorder(Color color, double width) => _FieldBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(color: color, width: width),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: page,
      textTheme: textTheme,
      extensions: [tones],
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: page,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: sunSide,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: tones.isSun ? 2 : 1,
        space: tones.isSun ? 2 : 1,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurface,
        selectedColor: scheme.onSurface,
        titleTextStyle: textTheme.titleSmall,
        subtitleTextStyle: textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        minTileHeight: 64,
        minVerticalPadding: 10,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              minimumSize: const Size(56, 58),
              padding: buttonPadding,
              shape: const StadiumBorder(),
              textStyle: textTheme.labelLarge,
              iconSize: 24,
              disabledBackgroundColor: scheme.primaryContainer,
              disabledForegroundColor: scheme.onSurfaceVariant,
            ).copyWith(
              side: WidgetStateProperty.resolveWith(
                (states) =>
                    states.contains(WidgetState.disabled) ? sunSide : null,
              ),
            ),
      ),
      // Bouton secondaire : fond doux, sans contour (sauf plein soleil).
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onPrimaryContainer,
          backgroundColor: scheme.primaryContainer,
          disabledForegroundColor: scheme.onSurfaceVariant,
          minimumSize: const Size(56, 58),
          padding: buttonPadding,
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
          iconSize: 24,
        ).copyWith(side: WidgetStatePropertyAll(sunSide)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.onSurface,
          iconSize: 24,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        labelStyle: textTheme.bodyLarge?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        floatingLabelStyle: textTheme.bodyLarge?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        hintStyle: textTheme.bodyLarge?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        helperStyle: textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        helperMaxLines: 4,
        errorStyle: textTheme.bodySmall?.copyWith(
          color: scheme.error,
          fontWeight: bold,
        ),
        errorMaxLines: 4,
        prefixIconColor: scheme.onSurface,
        suffixIconColor: scheme.onSurface,
        border: fieldBorder(scheme.outline, tones.borderWidth),
        enabledBorder: fieldBorder(scheme.outline, tones.borderWidth),
        focusedBorder: fieldBorder(scheme.primary, 3),
        errorBorder: fieldBorder(scheme.error, 2),
        focusedErrorBorder: fieldBorder(scheme.error, 3),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primary,
        selectedIconTheme: IconThemeData(size: 25, color: scheme.onPrimary),
        unselectedIconTheme: IconThemeData(
          size: 25,
          color: scheme.onSurfaceVariant,
        ),
        selectedLabelTextStyle: textTheme.labelMedium,
        unselectedLabelTextStyle: textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        insetPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: scheme.onInverseSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      ),
      chipTheme: ChipThemeData(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 11),
        backgroundColor: scheme.surface,
        selectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
        iconTheme: IconThemeData(size: 20, color: scheme.onSurface),
        deleteIconColor: scheme.onSurface,
        side: BorderSide(color: scheme.outline, width: tones.borderWidth),
        shape: const StadiumBorder(),
        labelStyle: textTheme.bodyMedium,
      ),
      switchTheme: SwitchThemeData(
        trackColor: _selectable((s) => s ? scheme.primary : scheme.surface),
        thumbColor: _selectable((s) => s ? scheme.onPrimary : scheme.outline),
        trackOutlineColor: _selectable(
          (s) => s ? scheme.primary : scheme.outline,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        side: BorderSide(color: scheme.onSurface, width: 2),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.outlineVariant,
        linearMinHeight: 10,
        borderRadius: BorderRadius.circular(5),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: tones.isSun
            ? const Color(0x9E000000)
            : const Color(0x8F000000),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        clipBehavior: Clip.antiAlias,
        dragHandleColor: scheme.outline,
        showDragHandle: true,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        barrierColor: const Color(0x8F000000),
        insetPadding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(32),
          side: sunSide,
        ),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyLarge,
      ),
    );
  }

  static WidgetStateProperty<T> _selectable<T>(T Function(bool) resolve) =>
      WidgetStateProperty.resolveWith(
        (states) => resolve(states.contains(WidgetState.selected)),
      );
}
