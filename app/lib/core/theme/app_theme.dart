import 'package:material_ui/material_ui.dart';

/// Thèmes clair et sombre conçus pour l'accessibilité :
/// - Contrastes élevés (WCAG AA / AAA sur textes et actions principales)
/// - Polices lisibles respectant le zoom système
/// - Cibles tactiles larges (>= 48–52 dp)
class AppTheme {
  const AppTheme._();

  // Palette haut contraste inspirée de la santé publique
  static const Color _lightPrimary = Color(0xFF0A6B4A);
  static const Color _lightOnPrimary = Color(0xFFFFFFFF);
  static const Color _lightPrimaryContainer = Color(0xFFD2F3E4);
  static const Color _lightOnPrimaryContainer = Color(0xFF052E20);

  static const Color _lightSecondary = Color(0xFF9A4D00);
  static const Color _lightOnSecondary = Color(0xFFFFFFFF);
  static const Color _lightSecondaryContainer = Color(0xFFFFE5CC);
  static const Color _lightOnSecondaryContainer = Color(0xFF3A1A00);

  static const Color _lightError = Color(0xFFB31B1B);
  static const Color _lightOnError = Color(0xFFFFFFFF);
  static const Color _lightErrorContainer = Color(0xFFFDE2E2);
  static const Color _lightOnErrorContainer = Color(0xFF470808);

  static const Color _lightSurface = Color(0xFFF5F8F6);
  static const Color _lightSurfaceCard = Color(0xFFFFFFFF);
  static const Color _lightOnSurface = Color(0xFF102019);
  static const Color _lightOnSurfaceVariant = Color(0xFF3A4D44);
  static const Color _lightOutline = Color(0xFF6B7F75);

  // Palette sombre haut contraste
  static const Color _darkPrimary = Color(0xFF6CE0B6);
  static const Color _darkOnPrimary = Color(0xFF003322);
  static const Color _darkPrimaryContainer = Color(0xFF0C523A);
  static const Color _darkOnPrimaryContainer = Color(0xFFD6F7E9);

  static const Color _darkSecondary = Color(0xFFFFC168);
  static const Color _darkOnSecondary = Color(0xFF3B1E00);
  static const Color _darkSecondaryContainer = Color(0xFF5C3400);
  static const Color _darkOnSecondaryContainer = Color(0xFFFFE6C2);

  static const Color _darkError = Color(0xFFFFB4AB);
  static const Color _darkOnError = Color(0xFF560A0A);
  static const Color _darkErrorContainer = Color(0xFF7D1414);
  static const Color _darkOnErrorContainer = Color(0xFFFFDAD6);

  static const Color _darkSurface = Color(0xFF0E1613);
  static const Color _darkSurfaceCard = Color(0xFF17241F);
  static const Color _darkOnSurface = Color(0xFFF0F7F4);
  static const Color _darkOnSurfaceVariant = Color(0xFFB9CCC2);
  static const Color _darkOutline = Color(0xFF83998E);

  static ThemeData light() => _buildTheme(
    const ColorScheme(
      brightness: Brightness.light,
      primary: _lightPrimary,
      onPrimary: _lightOnPrimary,
      primaryContainer: _lightPrimaryContainer,
      onPrimaryContainer: _lightOnPrimaryContainer,
      secondary: _lightSecondary,
      onSecondary: _lightOnSecondary,
      secondaryContainer: _lightSecondaryContainer,
      onSecondaryContainer: _lightOnSecondaryContainer,
      error: _lightError,
      onError: _lightOnError,
      errorContainer: _lightErrorContainer,
      onErrorContainer: _lightOnErrorContainer,
      surface: _lightSurface,
      onSurface: _lightOnSurface,
      surfaceContainerHighest: Color(0xFFE3ECE7),
      onSurfaceVariant: _lightOnSurfaceVariant,
      outline: _lightOutline,
      outlineVariant: Color(0xFFC3D2CA),
    ),
    _lightSurfaceCard,
  );

  static ThemeData dark() => _buildTheme(
    const ColorScheme(
      brightness: Brightness.dark,
      primary: _darkPrimary,
      onPrimary: _darkOnPrimary,
      primaryContainer: _darkPrimaryContainer,
      onPrimaryContainer: _darkOnPrimaryContainer,
      secondary: _darkSecondary,
      onSecondary: _darkOnSecondary,
      secondaryContainer: _darkSecondaryContainer,
      onSecondaryContainer: _darkOnSecondaryContainer,
      error: _darkError,
      onError: _darkOnError,
      errorContainer: _darkErrorContainer,
      onErrorContainer: _darkOnErrorContainer,
      surface: _darkSurface,
      onSurface: _darkOnSurface,
      surfaceContainerHighest: Color(0xFF23352E),
      onSurfaceVariant: _darkOnSurfaceVariant,
      outline: _darkOutline,
      outlineVariant: Color(0xFF334940),
    ),
    _darkSurfaceCard,
  );

  static ThemeData _buildTheme(ColorScheme scheme, Color cardColor) {
    final baseText = ThemeData(
      brightness: scheme.brightness,
      useMaterial3: true,
    ).textTheme;

    final textTheme = baseText.copyWith(
      headlineSmall: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
      titleLarge: const TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.w700,
        height: 1.3,
      ),
      titleMedium: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
      bodyLarge: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w400,
        height: 1.45,
      ),
      bodyMedium: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.4,
      ),
      labelLarge: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.25,
      ),
    ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 2,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant, width: 1.2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 54),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 54),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: BorderSide(color: scheme.primary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outline, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outline, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 2.2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error, width: 1.8),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 76,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      chipTheme: ChipThemeData(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        labelStyle: textTheme.bodyMedium,
      ),
    );
  }
}
