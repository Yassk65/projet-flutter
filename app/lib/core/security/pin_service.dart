import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/core/security/secure_kv_store.dart';

/// Résultat d'une tentative de vérification du code PIN.
sealed class PinVerifyResult {
  const PinVerifyResult();
}

final class PinVerifySuccess extends PinVerifyResult {
  const PinVerifySuccess();
}

final class PinVerifyFailed extends PinVerifyResult {
  const PinVerifyFailed({required this.failedAttempts});
  final int failedAttempts;
}

final class PinVerifyLockedOut extends PinVerifyResult {
  const PinVerifyLockedOut({required this.remaining});
  final Duration remaining;
}

/// Service de gestion du code PIN (4 à 6 chiffres) :
/// - Dérivation PBKDF2-HMAC-SHA256 (100 000 itérations, sel 128 bits aléatoire)
/// - Comparaison en temps constant
/// - Délai progressif après 5 échecs consécutifs (30s, 60s, 120s, 300s, 600s)
/// - Aucune porte dérobée : l'oubli implique une réinitialisation complète.
class PinService {
  PinService(
    this._store, {
    DateTime Function()? nowProvider,
    int pbkdf2Iterations = defaultIterations,
  }) : _now = nowProvider ?? DateTime.now,
       _iterations = pbkdf2Iterations;

  static const int defaultIterations = 100000;
  static const int maxAttemptsBeforeLockout = 5;

  static const String _keyHash = 'pin_hash_b64_v1';
  static const String _keySalt = 'pin_salt_b64_v1';
  static const String _keyIterations = 'pin_iterations_v1';
  static const String _keyFailedAttempts = 'pin_failed_attempts_v1';
  static const String _keyLockedUntilMs = 'pin_locked_until_ms_v1';
  static const String _keyBiometricEnabled = 'biometric_enabled_v1';

  static final RegExp _validPinRegex = RegExp(r'^\d{4,6}$');

  final SecureKvStore _store;
  final DateTime Function() _now;
  final int _iterations;

  bool isValidPinFormat(String pin) => _validPinRegex.hasMatch(pin);

  Future<bool> hasPinConfigured() async {
    final hash = await _store.read(_keyHash);
    final salt = await _store.read(_keySalt);
    return hash != null && hash.isNotEmpty && salt != null && salt.isNotEmpty;
  }

  Future<void> setPin(String pin) async {
    if (!isValidPinFormat(pin)) {
      throw const ValidationFailure(
        'Le code PIN doit contenir entre 4 et 6 chiffres.',
        code: 'invalid_pin_format',
      );
    }
    final rng = Random.secure();
    final salt = List<int>.generate(16, (_) => rng.nextInt(256));
    final derived = await _derive(pin, salt, _iterations);

    await _store.write(_keySalt, base64Encode(salt));
    await _store.write(_keyHash, base64Encode(derived));
    await _store.write(_keyIterations, _iterations.toString());
    await _resetFailureCounters();
  }

  Future<Duration?> getRemainingLockout() async {
    final lockedUntilRaw = await _store.read(_keyLockedUntilMs);
    if (lockedUntilRaw == null) return null;
    final lockedUntilMs = int.tryParse(lockedUntilRaw);
    if (lockedUntilMs == null) return null;
    final nowMs = _now().millisecondsSinceEpoch;
    if (lockedUntilMs <= nowMs) return null;
    return Duration(milliseconds: lockedUntilMs - nowMs);
  }

  Future<int> getFailedAttempts() async {
    final raw = await _store.read(_keyFailedAttempts);
    return int.tryParse(raw ?? '') ?? 0;
  }

  Future<PinVerifyResult> verifyPin(String pin) async {
    final remaining = await getRemainingLockout();
    if (remaining != null && remaining > Duration.zero) {
      return PinVerifyLockedOut(remaining: remaining);
    }

    final storedHashB64 = await _store.read(_keyHash);
    final storedSaltB64 = await _store.read(_keySalt);
    if (storedHashB64 == null || storedSaltB64 == null) {
      throw const SecurityFailure('pin_not_configured', 'Aucun PIN configuré.');
    }

    final storedHash = base64Decode(storedHashB64);
    final salt = base64Decode(storedSaltB64);
    final iterations =
        int.tryParse((await _store.read(_keyIterations)) ?? '') ??
        defaultIterations;

    final candidate = await _derive(pin, salt, iterations);
    if (_constantTimeEquals(storedHash, candidate)) {
      await _resetFailureCounters();
      return const PinVerifySuccess();
    }

    final attempts = (await getFailedAttempts()) + 1;
    await _store.write(_keyFailedAttempts, attempts.toString());

    if (attempts >= maxAttemptsBeforeLockout) {
      final lockout = _lockoutDurationForAttempts(attempts);
      final untilMs = _now().add(lockout).millisecondsSinceEpoch;
      await _store.write(_keyLockedUntilMs, untilMs.toString());
      return PinVerifyLockedOut(remaining: lockout);
    }

    return PinVerifyFailed(failedAttempts: attempts);
  }

  Future<bool> isBiometricEnabled() async {
    return (await _store.read(_keyBiometricEnabled)) == 'true';
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await _store.write(_keyBiometricEnabled, enabled ? 'true' : 'false');
  }

  Future<void> clearAll() async {
    await _store.delete(_keyHash);
    await _store.delete(_keySalt);
    await _store.delete(_keyIterations);
    await _store.delete(_keyFailedAttempts);
    await _store.delete(_keyLockedUntilMs);
    await _store.delete(_keyBiometricEnabled);
  }

  Future<void> _resetFailureCounters() async {
    await _store.delete(_keyFailedAttempts);
    await _store.delete(_keyLockedUntilMs);
  }

  static Duration _lockoutDurationForAttempts(int attempts) {
    final step = attempts - maxAttemptsBeforeLockout;
    const scheduleSeconds = <int>[30, 60, 120, 300, 600];
    final idx = step.clamp(0, scheduleSeconds.length - 1);
    return Duration(seconds: scheduleSeconds[idx]);
  }

  static Future<List<int>> _derive(
    String pin,
    List<int> salt,
    int iterations,
  ) async {
    final algorithm = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    final secretKey = await algorithm.deriveKey(
      secretKey: SecretKey(utf8.encode(pin)),
      nonce: salt,
    );
    return secretKey.extractBytes();
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
