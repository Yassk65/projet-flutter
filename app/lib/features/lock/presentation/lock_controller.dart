import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sante_faso/core/logging/safe_logger.dart';
import 'package:sante_faso/core/providers/core_providers.dart';
import 'package:sante_faso/core/security/pin_service.dart';
import 'package:sante_faso/features/lock/domain/lock_state.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';

class LockController extends Notifier<AppLockState> {
  DateTime? _backgroundedAt;

  @override
  AppLockState build() {
    Future.microtask(bootstrap);
    return const AppLockState(status: AppGateStatus.loading);
  }

  Future<void> bootstrap() async {
    state = state.copyWith(status: AppGateStatus.loading, clearError: true);
    final pinService = ref.read(pinServiceProvider);
    final biometricService = ref.read(biometricServiceProvider);

    final hasPin = await pinService.hasPinConfigured();
    final bioAvailable = await biometricService.isAvailable();
    final bioEnabled = await pinService.isBiometricEnabled();

    if (!hasPin) {
      state = AppLockState(
        status: AppGateStatus.needsOnboarding,
        biometricAvailable: bioAvailable,
        biometricEnabled: false,
      );
      return;
    }

    // Vérifie si un profil existe déjà dans la base chiffrée
    try {
      final profileRepo = await ref.read(profileRepositoryProvider.future);
      final profile = await profileRepo.getPrimaryProfile();
      if (profile == null) {
        state = AppLockState(
          status: AppGateStatus.needsOnboarding,
          biometricAvailable: bioAvailable,
          biometricEnabled: bioEnabled,
        );
        return;
      }
    } catch (e) {
      SafeLogger.error('lock', 'bootstrap_profile_check_failed', e);
      state = AppLockState(
        status: AppGateStatus.locked,
        biometricAvailable: bioAvailable,
        biometricEnabled: bioEnabled,
        errorMessage:
            'Impossible d\'ouvrir la base chiffrée. Entrez votre code PIN ou réinitialisez les données.',
      );
      return;
    }

    final remaining = await pinService.getRemainingLockout() ?? Duration.zero;
    final attempts = await pinService.getFailedAttempts();
    state = AppLockState(
      status: AppGateStatus.locked,
      biometricAvailable: bioAvailable,
      biometricEnabled: bioEnabled && bioAvailable,
      failedAttempts: attempts,
      lockoutRemaining: remaining,
    );
  }

  Future<void> unlockWithPin(String pin) async {
    if (state.isBusy) return;
    state = state.copyWith(isBusy: true, clearError: true);
    final pinService = ref.read(pinServiceProvider);

    try {
      final result = await pinService.verifyPin(pin);
      switch (result) {
        case PinVerifySuccess():
          await ref.read(appDatabaseProvider.future);
          state = state.copyWith(
            status: AppGateStatus.unlocked,
            failedAttempts: 0,
            lockoutRemaining: Duration.zero,
            isBusy: false,
            clearError: true,
          );
          SafeLogger.info('lock', 'unlocked_pin');
        case PinVerifyFailed(:final failedAttempts):
          final left = PinService.maxAttemptsBeforeLockout - failedAttempts;
          state = state.copyWith(
            failedAttempts: failedAttempts,
            isBusy: false,
            errorMessage: left > 0
                ? 'Code PIN incorrect ($left essai(s) avant délai d\'attente).'
                : 'Code PIN incorrect.',
          );
        case PinVerifyLockedOut(:final remaining):
          state = state.copyWith(
            lockoutRemaining: remaining,
            isBusy: false,
            errorMessage:
                'Trop d\'essais incorrects. Patientez ${remaining.inSeconds} s.',
          );
      }
    } catch (e) {
      SafeLogger.error('lock', 'verify_pin_error', e);
      state = state.copyWith(
        isBusy: false,
        errorMessage: 'Erreur lors de la vérification du code PIN.',
      );
    }
  }

  Future<void> unlockWithBiometrics() async {
    if (state.isBusy || !state.biometricEnabled || !state.biometricAvailable) {
      return;
    }
    state = state.copyWith(isBusy: true, clearError: true);
    final ok = await ref
        .read(biometricServiceProvider)
        .authenticate(
          localizedReason:
              'Déverrouillez SANTÉ+ FASO pour accéder à votre dossier santé.',
        );
    if (ok) {
      await ref.read(appDatabaseProvider.future);
      state = state.copyWith(
        status: AppGateStatus.unlocked,
        isBusy: false,
        clearError: true,
      );
      SafeLogger.info('lock', 'unlocked_biometric');
    } else {
      state = state.copyWith(
        isBusy: false,
        errorMessage:
            'Authentification biométrique annulée ou échouée. Utilisez votre code PIN.',
      );
    }
  }

  Future<void> refreshLockoutTimer() async {
    final remaining =
        await ref.read(pinServiceProvider).getRemainingLockout() ?? Duration.zero;
    if (remaining != state.lockoutRemaining) {
      state = state.copyWith(
        lockoutRemaining: remaining,
        clearError: remaining == Duration.zero,
      );
    }
  }

  void completeOnboarding({required bool biometricEnabled}) {
    state = state.copyWith(
      status: AppGateStatus.unlocked,
      biometricEnabled: biometricEnabled && state.biometricAvailable,
      clearError: true,
    );
  }

  void lockNow() {
    if (state.status == AppGateStatus.unlocked) {
      state = state.copyWith(status: AppGateStatus.locked, clearError: true);
    }
  }

  void onAppPaused() {
    if (state.status == AppGateStatus.unlocked) {
      _backgroundedAt = DateTime.now();
    }
  }

  void onAppResumed(int autoLockSeconds) {
    final bg = _backgroundedAt;
    _backgroundedAt = null;
    if (bg == null || state.status != AppGateStatus.unlocked) return;
    if (autoLockSeconds < 0) return; // verrouillage manuel uniquement
    final elapsed = DateTime.now().difference(bg).inSeconds;
    if (elapsed >= autoLockSeconds) {
      lockNow();
    }
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await ref.read(pinServiceProvider).setBiometricEnabled(enabled);
    state = state.copyWith(
      biometricEnabled: enabled && state.biometricAvailable,
    );
  }

  /// Réinitialisation complète sans porte dérobée (PIN oublié ou suppression totale).
  Future<void> resetAllLocalData() async {
    state = state.copyWith(isBusy: true, clearError: true);
    await ref.read(localWipeServiceProvider).wipeAllLocalData();
    ref.invalidate(profileRepositoryProvider);
    ref.invalidate(primaryProfileProvider);
    final bioAvailable = await ref.read(biometricServiceProvider).isAvailable();
    state = AppLockState(
      status: AppGateStatus.needsOnboarding,
      biometricAvailable: bioAvailable,
      biometricEnabled: false,
      isBusy: false,
    );
  }
}

final lockControllerProvider = NotifierProvider<LockController, AppLockState>(
  LockController.new,
);
