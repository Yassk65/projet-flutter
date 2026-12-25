import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sante_faso/core/providers/core_providers.dart';
import 'package:sante_faso/core/widgets/sky.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
import 'package:sante_faso/features/lock/presentation/lock_controller.dart';
import 'package:sante_faso/features/profile/domain/patient_profile.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';
import 'package:sante_faso/l10n/app_localizations.dart';

/// Parcours guidé de premier lancement :
/// 0. Présentation courte
/// 1. Mention légale & sécurité médicale
/// 2. Création du code PIN (avec avertissement sans porte dérobée)
/// 3. Biométrie facultative
/// 4. Profil patient (nom, année, pathologies, contact d'urgence)
/// 5. Autorisation des notifications expliquée
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  bool _legalAccepted = false;

  final _pinController = TextEditingController();
  final _pinConfirmController = TextEditingController();
  bool _obscurePin = true;
  bool _biometricEnabled = false;

  final _nameController = TextEditingController();
  final _birthYearController = TextEditingController();
  final _otherConditionController = TextEditingController();
  final _emergencyNameController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final Set<ChronicConditionCode> _selectedConditions = {};

  bool _notifAsked = false;
  bool _notifGranted = false;
  bool _saving = false;
  String? _stepError;

  static const int _totalSteps = 6;

  @override
  void dispose() {
    _pinController.dispose();
    _pinConfirmController.dispose();
    _nameController.dispose();
    _birthYearController.dispose();
    _otherConditionController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    super.dispose();
  }

  Future<void> _handleNext() async {
    setState(() => _stepError = null);

    switch (_step) {
      case 0:
        setState(() => _step = 1);
      case 1:
        if (!_legalAccepted) {
          setState(
            () => _stepError =
                'Veuillez confirmer avoir lu la mention de sécurité médicale.',
          );
          return;
        }
        setState(() => _step = 2);
      case 2:
        final pin = _pinController.text.trim();
        final confirm = _pinConfirmController.text.trim();
        final pinService = ref.read(pinServiceProvider);
        if (!pinService.isValidPinFormat(pin)) {
          setState(
            () => _stepError = 'Entrez uniquement entre 4 et 6 chiffres.',
          );
          return;
        }
        if (pin != confirm) {
          setState(
            () => _stepError = 'Les deux codes PIN ne correspondent pas.',
          );
          return;
        }
        setState(() => _step = 3);
      case 3:
        setState(() => _step = 4);
      case 4:
        final name = _nameController.text.trim();
        if (name.isEmpty) {
          setState(() => _stepError = 'Veuillez indiquer votre nom ou prénom.');
          return;
        }
        final yearRaw = _birthYearController.text.trim();
        if (yearRaw.isNotEmpty) {
          final y = int.tryParse(yearRaw);
          final maxYear = DateTime.now().year;
          if (y == null || y < 1900 || y > maxYear) {
            setState(
              () => _stepError =
                  'Indiquez une année de naissance entre 1900 et $maxYear.',
            );
            return;
          }
        }
        setState(() => _step = 5);
      case 5:
        await _finishOnboarding();
    }
  }

  Future<void> _enableBiometrics() async {
    final bio = ref.read(biometricServiceProvider);
    final ok = await bio.authenticate(
      localizedReason: 'Confirmez votre biométrie pour SANTÉ+ FASO.',
    );
    if (!mounted) return;
    setState(() {
      _biometricEnabled = ok;
      _stepError = ok ? null : 'Biométrie non confirmée. Vous pourrez toujours utiliser votre PIN.';
    });
  }

  Future<void> _requestNotifications() async {
    final status = await ref
        .read(notificationServiceProvider)
        .requestPermissions();
    if (!mounted) return;
    setState(() {
      _notifAsked = true;
      _notifGranted = status.notificationsEnabled;
    });
  }

  Future<void> _finishOnboarding() async {
    setState(() {
      _saving = true;
      _stepError = null;
    });
    try {
      final pinService = ref.read(pinServiceProvider);
      await pinService.setPin(_pinController.text.trim());
      await pinService.setBiometricEnabled(_biometricEnabled);

      final profileRepo = await ref.read(profileRepositoryProvider.future);
      final birthYear = int.tryParse(_birthYearController.text.trim());
      await profileRepo.upsertPrimaryProfile(
        displayName: _nameController.text.trim(),
        birthYear: birthYear,
        emergencyContactName: _emergencyNameController.text,
        emergencyContactPhone: _emergencyPhoneController.text,
        conditions: _selectedConditions.toList(),
        otherConditionLabel: _otherConditionController.text,
      );

      ref
          .read(lockControllerProvider.notifier)
          .completeOnboarding(biometricEnabled: _biometricEnabled);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _stepError =
            'Erreur lors de l\'enregistrement sécurisé. Veuillez réessayer.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lockState = ref.watch(lockControllerProvider);
    final text = Theme.of(context).textTheme;
    final ink = SkyTones.of(context).ink;
    final (title, body) = _stepHeading(l10n, lockState.biometricAvailable);
    final art = switch (_step) {
      1 => 'bouclier',
      5 => 'cloche',
      _ => null,
    };

    final isLast = _step == _totalSteps - 1;
    final next = PrimaryButton(
      label: isLast ? 'Terminer et ouvrir' : l10n.commonContinue,
      busyLabel: 'Enregistrement…',
      icon: isLast ? Icons.check : Icons.arrow_forward,
      compact: _step > 0,
      busy: _saving,
      onPressed: _handleNext,
    );

    final progress = Semantics(
      container: true,
      label: 'Étape ${_step + 1} sur $_totalSteps',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Étape ${_step + 1} sur $_totalSteps',
            style: text.titleSmall?.copyWith(color: ink),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < _totalSteps; i++) ...[
                if (i > 0) const SizedBox(width: 5),
                Expanded(
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: i <= _step ? ink : null,
                      border: Border.all(color: ink, width: 2),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );

    return SkyPage(
      // Une clé par étape : chaque étape commence en haut de page.
      key: ValueKey(_step),
      bottomBar: BottomActionBar(
        child: _step == 0
            ? next
            : ButtonPair(
                secondFlex: 2,
                first: OutlinedButton(
                  style: pageButtonStyle(context),
                  onPressed: _saving
                      ? null
                      : () => setState(() {
                          _stepError = null;
                          _step--;
                        }),
                  child: Text(l10n.commonBack),
                ),
                second: next,
              ),
      ),
      header: SkyHeader(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.appTitle, style: text.titleSmall?.copyWith(color: ink)),
            const SizedBox(height: 14),
            progress,
            const SizedBox(height: 16),
            if (_step == 0) ...[
              LayoutBuilder(
                builder: (context, constraints) {
                  final size = hasLargeText(context)
                      ? 64.0
                      : (constraints.maxWidth / 3).clamp(64.0, 128.0);
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final name in const ['capsule', 'syrup', 'tablet'])
                        Art(name, size: size),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
            Row(
              children: [
                Expanded(child: HeadlineText(title, color: ink)),
                if (art != null && !hasLargeText(context)) Art(art, size: 112),
              ],
            ),
            if (body != null) ...[
              const SizedBox(height: 6),
              Text(body, style: text.bodyLarge?.copyWith(color: ink)),
            ],
          ],
        ),
      ),
      children: [
        if (_stepError != null) ...[
          Notice.error(_stepError!),
          const SizedBox(height: 12),
        ],
        _buildStepContent(context, l10n, lockState.biometricAvailable),
      ],
    );
  }

  /// Titre et phrase de l'étape, posés sur le ciel.
  (String, String?) _stepHeading(AppLocalizations l10n, bool bioAvailable) =>
      switch (_step) {
        0 => (l10n.onboardingWelcomeTitle, l10n.onboardingWelcomeBody),
        1 => (l10n.onboardingLegalTitle, null),
        2 => (l10n.onboardingPinTitle, l10n.onboardingPinSubtitle),
        3 => (
          l10n.onboardingBiometricTitle,
          bioAvailable
              ? l10n.onboardingBiometricSubtitle
              : l10n.onboardingBiometricUnavailable,
        ),
        4 => (l10n.onboardingProfileTitle, l10n.onboardingProfileSubtitle),
        _ => (
          l10n.onboardingNotificationsTitle,
          l10n.onboardingNotificationsBody,
        ),
      };

  Widget _buildStepContent(
    BuildContext context,
    AppLocalizations l10n,
    bool bioAvailable,
  ) {
    final text = Theme.of(context).textTheme;

    switch (_step) {
      case 0:
        return TileGroup(
          children: [
            _InfoRow(
              icon: Icons.wifi_off,
              text: l10n.onboardingOfflineHighlight,
            ),
            _InfoRow(
              icon: Icons.verified_user_outlined,
              text: l10n.onboardingPrivacyHighlight,
            ),
            const _InfoRow(
              icon: Icons.notifications_active_outlined,
              text: 'Notifications discrètes : aucun nom de médicament sur votre écran verrouillé.',
            ),
          ],
        );

      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MedicalDisclaimerBanner(message: l10n.medicalDisclaimerFull),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Vos données vous appartiennent',
                      style: text.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    BulletText(
                      '• Base locale chiffrée sur ce téléphone.\n'
                      '• Aucun compte obligatoire pour les rappels et le carnet.\n'
                      '• Export (PDF / JSON) et suppression complète disponibles à tout moment.',
                      style: text.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: CheckboxListTile(
                value: _legalAccepted,
                onChanged: (v) => setState(() => _legalAccepted = v ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(l10n.onboardingLegalAcceptLabel),
              ),
            ),
          ],
        );

      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Notice(
              tone: Tone.attention,
              icon: Icons.warning_amber,
              message: l10n.onboardingPinWarning,
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _pinController,
              keyboardType: TextInputType.number,
              obscureText: _obscurePin,
              maxLength: 6,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: l10n.onboardingPinLabel,
                prefixIcon: const Icon(Icons.pin_outlined),
                suffixIcon: IconButton(
                  tooltip: _obscurePin ? 'Afficher' : 'Masquer',
                  onPressed: () => setState(() => _obscurePin = !_obscurePin),
                  icon: Icon(
                    _obscurePin
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pinConfirmController,
              keyboardType: TextInputType.number,
              obscureText: _obscurePin,
              maxLength: 6,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: l10n.onboardingPinConfirmLabel,
                prefixIcon: const Icon(Icons.check_circle_outline),
              ),
            ),
          ],
        );

      case 3:
        if (!bioAvailable) return const SizedBox.shrink();
        return SecondaryButton(
          onPage: true,
          onPressed: _enableBiometrics,
          icon: _biometricEnabled
              ? Icons.verified_user_outlined
              : Icons.fingerprint,
          label: _biometricEnabled
              ? 'Biométrie activée'
              : l10n.onboardingBiometricEnable,
        );

      case 4:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l10n.profileNameLabel,
                prefixIcon: const Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _birthYearController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: l10n.profileBirthYearLabel,
                prefixIcon: const Icon(Icons.cake_outlined),
              ),
            ),
            SectionTitle(l10n.profileConditionsLabel),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ChronicConditionCode.values.map((c) {
                final selected = _selectedConditions.contains(c);
                return ChoicePill(
                  selected: selected,
                  label: c.labelFr,
                  onSelected: (v) {
                    setState(() {
                      if (v) {
                        _selectedConditions.add(c);
                      } else {
                        _selectedConditions.remove(c);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            if (_selectedConditions.contains(ChronicConditionCode.other)) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _otherConditionController,
                decoration: const InputDecoration(
                  labelText: 'Précisez (facultatif)',
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _emergencyNameController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l10n.profileEmergencyNameLabel,
                prefixIcon: const Icon(Icons.contact_emergency_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emergencyPhoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.profileEmergencyPhoneLabel,
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
            ),
          ],
        );

      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SecondaryButton(
              onPage: true,
              onPressed: _requestNotifications,
              icon: _notifGranted
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_none,
              label: l10n.onboardingNotificationsGrant,
            ),
            if (_notifAsked) ...[
              const SizedBox(height: 14),
              Notice(
                tone: _notifGranted ? Tone.success : Tone.attention,
                announce: true,
                message: _notifGranted
                    ? l10n.onboardingNotificationsGranted
                    : l10n.onboardingNotificationsDenied,
              ),
            ],
          ],
        );
    }
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(text, style: Theme.of(context).textTheme.bodyLarge),
  );
}
