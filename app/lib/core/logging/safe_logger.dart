import 'package:flutter/foundation.dart';

/// Journalisation technique sûre :
/// Interdiction absolue d'y écrire des données de santé, noms de médicaments,
/// mesures, ordonnances, codes PIN ou jetons.
class SafeLogger {
  const SafeLogger._();

  static void info(String module, String eventCode) {
    if (kDebugMode) {
      debugPrint('[SANTE+][$module] $eventCode');
    }
  }

  static void warn(String module, String eventCode) {
    if (kDebugMode) {
      debugPrint('[SANTE+][WARN][$module] $eventCode');
    }
  }

  static void error(String module, String eventCode, [Object? errorType]) {
    if (kDebugMode) {
      final typeLabel = errorType == null ? '' : ' (${errorType.runtimeType})';
      debugPrint('[SANTE+][ERR][$module] $eventCode$typeLabel');
    }
  }
}
