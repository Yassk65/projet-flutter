import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sante_faso/features/lock/presentation/lock_controller.dart';
import 'package:sante_faso/l10n/app_localizations.dart';

class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  final _pinController = TextEditingController();
  Timer? _countdownTimer;
  bool _autoPromptedBio = false;

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final s = ref.read(lockControllerProvider);
      if (s.isLockedOut) {
        ref.read(lockControllerProvider.notifier).refreshLockoutTimer();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_autoPromptedBio) {
        final s = ref.read(lockControllerProvider);
        if (s.biometricEnabled && s.biometricAvailable && !s.isLockedOut) {
          _autoPromptedBio = true;
          ref.read(lockControllerProvider.notifier).unlockWithBiometrics();
        }
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _submitPin() async {
    final pin = _pinController.text.trim();
    if (pin.length < 4) return;
    await ref.read(lockControllerProvider.notifier).unlockWithPin(pin);
    if (mounted) {
      _pinController.clear();
    }
  }

  /// Double confirmation obligatoire avant réinitialisation complète (aucune porte dérobée).
  Future<void> _confirmResetFlow(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final step1 = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.lockResetTitle),
        content: Text(l10n.lockResetBody1),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.commonContinue),
          ),
        ],
      ),
    );
    if (step1 != true || !context.mounted) return;

    final step2 = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmation finale'),
        content: Text(l10n.lockResetBody2),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.lockResetConfirmAction),
          ),
        ],
      ),
    );
    if (step2 == true && mounted) {
      await ref.read(lockControllerProvider.notifier).resetAllLocalData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(lockControllerProvider);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.lock_outline, size: 64, color: scheme.primary),
                  const SizedBox(height: 16),
                  Text(
                    l10n.lockTitle,
                    textAlign: TextAlign.center,
                    style: text.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.lockSubtitle,
                    textAlign: TextAlign.center,
                    style: text.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _pinController,
                    enabled: !state.isBusy && !state.isLockedOut,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    maxLength: 6,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 26, letterSpacing: 10),
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onSubmitted: (_) => _submitPin(),
                    decoration: const InputDecoration(
                      labelText: 'Code PIN',
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (state.isLockedOut) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: scheme.errorContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        l10n.lockCooldownMessage(
                          state.lockoutRemaining.inSeconds.clamp(1, 3600),
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: scheme.onErrorContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ] else if (state.errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: scheme.errorContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        state.errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: scheme.onErrorContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  FilledButton.icon(
                    onPressed: (state.isBusy || state.isLockedOut)
                        ? null
                        : _submitPin,
                    icon: const Icon(Icons.lock_open),
                    label: const Text('Déverrouiller'),
                  ),
                  if (state.biometricEnabled && state.biometricAvailable) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: state.isBusy
                          ? null
                          : () => ref
                                .read(lockControllerProvider.notifier)
                                .unlockWithBiometrics(),
                      icon: const Icon(Icons.fingerprint),
                      label: Text(l10n.lockUseBiometrics),
                    ),
                  ],
                  const SizedBox(height: 20),
                  TextButton.icon(
                    onPressed: state.isBusy
                        ? null
                        : () => _confirmResetFlow(context),
                    icon: Icon(Icons.delete_forever, color: scheme.error),
                    label: Text(
                      l10n.lockForgotPin,
                      style: TextStyle(color: scheme.error),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
