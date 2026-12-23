import 'package:flutter/foundation.dart';

/// Configuration non secrète de l'application.
/// Aucune clé d'API IA ne doit jamais exister dans le client Flutter.
class AppConfig {
  const AppConfig._();

  /// URL du backend configurable au build :
  /// `flutter run --dart-define=API_URL=http://10.0.2.2:8000`
  /// En release, HTTPS est strictement exigé.
  static const String rawApiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  /// User-Agent unique requis par la Tile Usage Policy d'OpenStreetMap.
  static const String osmUserAgentPackageName = 'bf.santefaso.app';

  /// Version du texte de consentement IA.
  static const String currentConsentVersion = '1.0.0';

  /// Retourne l'URL de base normalisée du backend, ou `null` si invalide
  /// (par exemple HTTP non chiffré en mode release).
  static String? get validatedApiBaseUrl {
    final trimmed = rawApiUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return null;
    }
    if (kReleaseMode && uri.scheme != 'https') {
      return null;
    }
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      return null;
    }
    return trimmed;
  }

  /// Indique si l'URL actuelle viole la règle HTTPS en mode release.
  static bool get isInsecureReleaseApiUrl {
    final trimmed = rawApiUrl.trim();
    final uri = Uri.tryParse(trimmed);
    return kReleaseMode && (uri == null || uri.scheme != 'https');
  }
}
