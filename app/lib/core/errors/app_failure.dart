/// Erreurs métier typées, sans jamais exposer de données de santé ni de secrets.
sealed class AppFailure implements Exception {
  const AppFailure(this.code, this.userMessage);

  final String code;
  final String userMessage;

  @override
  String toString() => 'AppFailure($code)';
}

final class DatabaseFailure extends AppFailure {
  const DatabaseFailure([
    super.code = 'db_error',
    super.userMessage =
        'Impossible d\'accéder à la base locale chiffrée. Réessayez.',
  ]);
}

final class SecurityFailure extends AppFailure {
  const SecurityFailure([
    super.code = 'security_error',
    super.userMessage = 'Erreur de sécurité locale.',
  ]);
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure(String userMessage, {String code = 'validation'})
    : super(code, userMessage);
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure([
    super.code = 'network_error',
    super.userMessage =
        'Impossible de joindre le serveur. Vérifiez votre connexion internet.',
  ]);
}

final class AuthFailure extends AppFailure {
  const AuthFailure([
    super.code = 'auth_error',
    super.userMessage = 'Session expirée ou identifiants invalides.',
  ]);
}

final class ConsentRequiredFailure extends AppFailure {
  const ConsentRequiredFailure()
    : super(
        'consent_required',
        'Votre consentement explicite est requis avant d\'envoyer une ordonnance.',
      );
}

final class PermissionFailure extends AppFailure {
  const PermissionFailure(String userMessage, {String code = 'permission'})
    : super(code, userMessage);
}
