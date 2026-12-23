import 'package:local_auth/local_auth.dart';
import 'package:sante_faso/core/logging/safe_logger.dart';

/// Abstraction de la biométrie locale (testable sans matériel).
abstract interface class BiometricService {
  Future<bool> isAvailable();
  Future<bool> authenticate({required String localizedReason});
}

class LocalAuthBiometricService implements BiometricService {
  LocalAuthBiometricService({LocalAuthentication? auth})
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isAvailable() async {
    try {
      final supported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      if (!supported || !canCheck) return false;
      final available = await _auth.getAvailableBiometrics();
      return available.isNotEmpty;
    } catch (e) {
      SafeLogger.warn('biometric', 'availability_check_failed');
      return false;
    }
  }

  @override
  Future<bool> authenticate({required String localizedReason}) async {
    try {
      return await _auth.authenticate(
        localizedReason: localizedReason,
        biometricOnly: true,
        sensitiveTransaction: true,
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException catch (e) {
      SafeLogger.warn('biometric', 'auth_exception_${e.code.name}');
      return false;
    } catch (e) {
      SafeLogger.error('biometric', 'auth_unexpected_error', e);
      return false;
    }
  }
}
