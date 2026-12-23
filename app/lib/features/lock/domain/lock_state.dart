enum AppGateStatus {
  loading,
  needsOnboarding,
  locked,
  unlocked,
}

class AppLockState {
  const AppLockState({
    required this.status,
    this.biometricAvailable = false,
    this.biometricEnabled = false,
    this.errorMessage,
    this.failedAttempts = 0,
    this.lockoutRemaining = Duration.zero,
    this.isBusy = false,
  });

  final AppGateStatus status;
  final bool biometricAvailable;
  final bool biometricEnabled;
  final String? errorMessage;
  final int failedAttempts;
  final Duration lockoutRemaining;
  final bool isBusy;

  bool get isLockedOut => lockoutRemaining > Duration.zero;

  AppLockState copyWith({
    AppGateStatus? status,
    bool? biometricAvailable,
    bool? biometricEnabled,
    String? errorMessage,
    bool clearError = false,
    int? failedAttempts,
    Duration? lockoutRemaining,
    bool? isBusy,
  }) {
    return AppLockState(
      status: status ?? this.status,
      biometricAvailable: biometricAvailable ?? this.biometricAvailable,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      failedAttempts: failedAttempts ?? this.failedAttempts,
      lockoutRemaining: lockoutRemaining ?? this.lockoutRemaining,
      isBusy: isBusy ?? this.isBusy,
    );
  }
}
