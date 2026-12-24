import 'package:material_ui/material_ui.dart';

/// Couleurs d'état absentes de [ColorScheme].
///
/// Le vert est réservé à « Pris / réussi » : il n'est jamais utilisé comme
/// couleur de marque, pour qu'un bouton ne ressemble pas à un état validé.
class AppTones extends ThemeExtension<AppTones> {
  const AppTones({
    required this.success,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.borderWidth,
  });

  final Color success;
  final Color successContainer;
  final Color onSuccessContainer;

  /// Épaisseur des contours : plus forte en mode plein soleil.
  final double borderWidth;

  static AppTones of(BuildContext context) =>
      Theme.of(context).extension<AppTones>()!;

  @override
  AppTones copyWith({
    Color? success,
    Color? successContainer,
    Color? onSuccessContainer,
    double? borderWidth,
  }) => AppTones(
    success: success ?? this.success,
    successContainer: successContainer ?? this.successContainer,
    onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
    borderWidth: borderWidth ?? this.borderWidth,
  );

  @override
  AppTones lerp(AppTones? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

/// Trois thèmes, tous vérifiés par `test/theme_contraste_test.dart` :
/// - clair et sombre : textes ≥ 4,5:1 et contours de champs ≥ 3:1 (WCAG AA) ;
/// - plein soleil : textes ≥ 7:1 (WCAG AAA), contours noirs épais.
class AppTheme {
  const AppTheme._();

  static ThemeData light() => _build(
    const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF1F2A6B),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFE3E6F7),
      onPrimaryContainer: Color(0xFF1F2A6B),
      secondary: Color(0xFF8A4B00),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFFFE9C7),
      onSecondaryContainer: Color(0xFF4A2600),
      error: Color(0xFFA8181F),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFFDE4E3),
      onErrorContainer: Color(0xFF5E0A0E),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF12142B),
      surfaceContainerHighest: Color(0xFFECEDF4),
      onSurfaceVariant: Color(0xFF3D4160),
      outline: Color(0xFF6A6E8C),
      outlineVariant: Color(0xFFC9CCDD),
    ),
    const AppTones(
      success: Color(0xFF0B6B3A),
      successContainer: Color(0xFFDCF2E3),
      onSuccessContainer: Color(0xFF06401F),
      borderWidth: 1.2,
    ),
  );

  static ThemeData dark() => _build(
    const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFB4BEFF),
      onPrimary: Color(0xFF141B4D),
      primaryContainer: Color(0xFF2F3A85),
      onPrimaryContainer: Color(0xFFE3E6FF),
      secondary: Color(0xFFFFC56E),
      onSecondary: Color(0xFF3B1E00),
      secondaryContainer: Color(0xFF573600),
      onSecondaryContainer: Color(0xFFFFE6C2),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF560A0A),
      errorContainer: Color(0xFF7D1414),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: Color(0xFF0F1120),
      onSurface: Color(0xFFF1F2FA),
      surfaceContainerHighest: Color(0xFF262A44),
      onSurfaceVariant: Color(0xFFC3C7DE),
      outline: Color(0xFF8D92B2),
      outlineVariant: Color(0xFF3A3F5E),
    ),
    const AppTones(
      success: Color(0xFF7FDCA4),
      successContainer: Color(0xFF0E4A2A),
      onSuccessContainer: Color(0xFFD6F7E2),
      borderWidth: 1.2,
    ),
  );

  /// Mode plein soleil : noir sur blanc, aucun gris, contours épais.
  static ThemeData sun() => _build(
    const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF0A1145),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFFFFFFF),
      onPrimaryContainer: Color(0xFF0A1145),
      secondary: Color(0xFF5A2E00),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFFFF1D6),
      onSecondaryContainer: Color(0xFF2B1500),
      error: Color(0xFF7A0008),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFFFFFFF),
      onErrorContainer: Color(0xFF7A0008),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF000000),
      surfaceContainerHighest: Color(0xFFFFFFFF),
      onSurfaceVariant: Color(0xFF000000),
      outline: Color(0xFF000000),
      outlineVariant: Color(0xFF000000),
    ),
    const AppTones(
      success: Color(0xFF003D1C),
      successContainer: Color(0xFFFFFFFF),
      onSuccessContainer: Color(0xFF003D1C),
      borderWidth: 2,
    ),
    boldText: true,
  );

  static ThemeData _build(
    ColorScheme scheme,
    AppTones tones, {
    bool boldText = false,
  }) {
    final regular = boldText ? FontWeight.w500 : FontWeight.w400;
    final base = ThemeData(brightness: scheme.brightness).textTheme;
    // Police du système, rien à télécharger : la même partout, y compris dans
    // les composants qui n'héritent pas du thème de texte (boutons, puces).
    final fontFamily = base.bodyMedium?.fontFamily;
    TextStyle style(double size, FontWeight weight, double height) => TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: 0,
    );

    // Aucune taille sous 14 : lisible à bout de bras et par des yeux fatigués.
    final textTheme = base
        .copyWith(
          displaySmall: style(44, FontWeight.w700, 1.05),
          headlineSmall: style(26, FontWeight.w700, 1.2),
          titleLarge: style(22, FontWeight.w700, 1.25),
          titleMedium: style(18, FontWeight.w700, 1.3),
          titleSmall: style(16, FontWeight.w700, 1.3),
          bodyLarge: style(17, regular, 1.45),
          bodyMedium: style(16, regular, 1.4),
          bodySmall: style(14, FontWeight.w500, 1.35),
          labelLarge: style(17, FontWeight.w700, 1.2),
          labelMedium: style(14, FontWeight.w600, 1.2),
          labelSmall: style(14, FontWeight.w600, 1.2),
        )
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    final cardColor = scheme.brightness == Brightness.dark
        ? const Color(0xFF191C30)
        : scheme.surface;
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    const buttonPadding = EdgeInsets.symmetric(horizontal: 20, vertical: 14);
    OutlineInputBorder fieldBorder(Color color, double width) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      extensions: [tones],
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: scheme.outlineVariant,
            width: tones.borderWidth,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: tones.borderWidth,
        space: tones.borderWidth,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.primary,
        titleTextStyle: textTheme.titleSmall,
        subtitleTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        minVerticalPadding: 10,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(56, 56),
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size(56, 56),
          padding: buttonPadding,
          side: BorderSide(
            color: scheme.primary,
            width: tones.borderWidth + 0.3,
          ),
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        // Un liseré plutôt qu'une ombre, invisible en plein soleil.
        elevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.surface, width: 3),
        ),
        extendedTextStyle: textTheme.labelLarge,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        labelStyle: textTheme.bodyLarge?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        floatingLabelStyle: textTheme.bodyLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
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
          fontWeight: FontWeight.w700,
        ),
        errorMaxLines: 4,
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        border: fieldBorder(scheme.outline, tones.borderWidth),
        enabledBorder: fieldBorder(scheme.outline, tones.borderWidth),
        focusedBorder: fieldBorder(scheme.primary, 3),
        errorBorder: fieldBorder(scheme.error, 2),
        focusedErrorBorder: fieldBorder(scheme.error, 3),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 76,
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        indicatorColor: scheme.primary,
        iconTheme: _selectable(
          (selected) => IconThemeData(
            size: 26,
            color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
          ),
        ),
        // 13 et non 14 : « Médicaments » doit tenir sur un cinquième de 320 dp.
        labelTextStyle: _selectable(
          (selected) => TextStyle(
            fontFamily: fontFamily,
            fontSize: 13,
            letterSpacing: -0.2,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: cardColor,
        indicatorColor: scheme.primary,
        selectedIconTheme: IconThemeData(size: 26, color: scheme.onPrimary),
        unselectedIconTheme: IconThemeData(
          size: 26,
          color: scheme.onSurfaceVariant,
        ),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w800,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: scheme.onInverseSurface,
        shape: buttonShape,
      ),
      chipTheme: ChipThemeData(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        backgroundColor: cardColor,
        selectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
        side: BorderSide(color: scheme.outline, width: tones.borderWidth),
        shape: buttonShape,
        labelStyle: textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: _ChipTextColor(scheme.onSurface, scheme.onPrimary),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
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

/// Texte des puces : clair sur fond sélectionné, foncé sinon.
class _ChipTextColor extends WidgetStateColor {
  _ChipTextColor(this.normal, this.selected) : super(normal.toARGB32());

  final Color normal;
  final Color selected;

  @override
  Color resolve(Set<WidgetState> states) =>
      states.contains(WidgetState.selected) ? selected : normal;
}
