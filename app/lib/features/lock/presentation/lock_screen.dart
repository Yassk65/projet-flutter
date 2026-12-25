import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sante_faso/core/widgets/sky.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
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
  bool _tooShort = false;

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
    setState(() => _tooShort = pin.length < 4);
    if (_tooShort) return;
    await ref.read(lockControllerProvider.notifier).unlockWithPin(pin);
    if (mounted) {
      _pinController.clear();
    }
  }

  /// Double confirmation obligatoire avant réinitialisation complète (aucune porte dérobée).
  Future<void> _confirmResetFlow(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final step1 = await askConfirmation(
      context,
      title: l10n.lockResetTitle,
      message: l10n.lockResetBody1,
      cancelLabel: l10n.commonCancel,
      confirmLabel: l10n.commonContinue,
    );
    if (!step1 || !context.mounted) return;

    final step2 = await confirmDestructive(
      context,
      title: 'Confirmation finale',
      message: l10n.lockResetBody2,
      confirmLabel: l10n.lockResetConfirmAction,
    );
    if (step2 && mounted) {
      await ref.read(lockControllerProvider.notifier).resetAllLocalData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(lockControllerProvider);
    final text = Theme.of(context).textTheme;
    final ink = SkyTones.of(context).ink;

    return _SkyScreen(
      children: [
        PageText(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HeadlineText(l10n.lockTitle, color: ink),
              const SizedBox(height: 6),
              Text(
                l10n.lockSubtitle,
                style: text.bodyLarge?.copyWith(color: ink),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Panel(
          raised: true,
          child: Column(
            children: [
              TextField(
                controller: _pinController,
                enabled: !state.isBusy && !state.isLockedOut,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 6,
                style: text.headlineMedium?.copyWith(letterSpacing: 10),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onSubmitted: (_) => _submitPin(),
                decoration: InputDecoration(
                  labelText: 'Code PIN',
                  counterText: '',
                  errorText: _tooShort
                      ? 'Le code contient 4 à 6 chiffres.'
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              if (state.isLockedOut) ...[
                Notice.error(
                  l10n.lockCooldownMessage(
                    state.lockoutRemaining.inSeconds.clamp(1, 3600),
                  ),
                ),
                const SizedBox(height: 12),
              ] else if (state.errorMessage != null) ...[
                Notice.error(state.errorMessage!),
                const SizedBox(height: 12),
              ],
              PrimaryButton(
                label: 'Déverrouiller',
                busyLabel: 'Vérification…',
                busy: state.isBusy,
                onPressed: state.isLockedOut ? null : _submitPin,
              ),
              if (state.biometricEnabled && state.biometricAvailable) ...[
                const SizedBox(height: 10),
                SecondaryButton(
                  onPressed: state.isBusy
                      ? null
                      : () => ref
                            .read(lockControllerProvider.notifier)
                            .unlockWithBiometrics(),
                  icon: Icons.fingerprint,
                  label: l10n.lockUseBiometrics,
                ),
              ],
            ],
          ),
        ),
        // Éloigné du bouton principal, et neutre : il mène à une
        // explication, l'effacement demande deux confirmations.
        const SizedBox(height: 32),
        Center(
          child: TextButton(
            style: TextButton.styleFrom(foregroundColor: ink),
            onPressed: state.isBusy ? null : () => _confirmResetFlow(context),
            child: Text(l10n.lockForgotPin),
          ),
        ),
      ],
    );
  }
}

/// Affiché pendant l'ouverture de la base chiffrée.
class OpeningScreen extends StatelessWidget {
  const OpeningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ink = SkyTones.of(context).ink;
    return _SkyScreen(
      children: [
        StateMessage(
          icon: Icons.schedule,
          title: 'Ouverture sécurisée…',
          color: ink,
          announce: true,
          actions: [
            LinearProgressIndicator(
              color: ink,
              backgroundColor: ink.withValues(alpha: 0.2),
            ),
          ],
        ),
      ],
    );
  }
}

/// Ciel sur tout l'écran, contenu centré en hauteur.
class _SkyScreen extends StatelessWidget {
  const _SkyScreen({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SkyBackground(
      radius: 0,
      child: SizedBox.expand(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
