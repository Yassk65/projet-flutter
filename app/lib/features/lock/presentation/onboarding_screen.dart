import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sante_faso/core/providers/core_providers.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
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
      _stepError = ok
          ? null
          : 'Biométrie non confirmée. Vous pourrez toujours utiliser votre PIN.';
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
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        automaticallyImplyLeading: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(
            value: (_step + 1) / _totalSteps,
            minHeight: 6,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Étape ${_step + 1} sur $_totalSteps',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              _buildStepContent(context, l10n, lockState.biometricAvailable),
              if (_stepError != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: scheme.onErrorContainer),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _stepError!,
                          style: TextStyle(
                            color: scheme.onErrorContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  if (_step > 0) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _saving
                            ? null
                            : () => setState(() {
                                _stepError = null;
                                _step--;
                              }),
                        icon: const Icon(Icons.arrow_back),
                        label: Text(l10n.commonBack),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _saving ? null : _handleNext,
                      icon: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              _step == _totalSteps - 1
                                  ? Icons.check_circle_outline
                                  : Icons.arrow_forward,
                            ),
                      label: Text(
                        _step == _totalSteps - 1
                            ? 'Terminer et ouvrir'
                            : l10n.commonContinue,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent(
    BuildContext context,
    AppLocalizations l10n,
    bool bioAvailable,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    switch (_step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.favorite_outline, size: 56, color: scheme.primary),
            const SizedBox(height: 16),
            Text(l10n.onboardingWelcomeTitle, style: text.headlineSmall),
            const SizedBox(height: 12),
            Text(l10n.onboardingWelcomeBody, style: text.bodyLarge),
            const SizedBox(height: 18),
            _InfoBullet(
              icon: Icons.wifi_off,
              text: l10n.onboardingOfflineHighlight,
            ),
            const SizedBox(height: 10),
            _InfoBullet(
              icon: Icons.enhanced_encryption_outlined,
              text: l10n.onboardingPrivacyHighlight,
            ),
            const SizedBox(height: 10),
            const _InfoBullet(
              icon: Icons.notifications_active_outlined,
              text:
                  'Notifications discrètes : aucun nom de médicament sur votre écran verrouillé.',
            ),
          ],
        );

      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.onboardingLegalTitle, style: text.headlineSmall),
            const SizedBox(height: 14),
            MedicalDisclaimerBanner(message: l10n.medicalDisclaimerFull),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Vos données vous appartiennent', style: text.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                      '• Base locale chiffrée sur ce téléphone.\n'
                      '• Aucun compte obligatoire pour les rappels et le carnet.\n'
                      '• Export (PDF / JSON) et suppression complète disponibles à tout moment.',
                      style: text.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              value: _legalAccepted,
              onChanged: (v) => setState(() => _legalAccepted = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                l10n.onboardingLegalAcceptLabel,
                style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: scheme.outlineVariant),
              ),
            ),
          ],
        );

      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.onboardingPinTitle, style: text.headlineSmall),
            const SizedBox(height: 8),
            Text(l10n.onboardingPinSubtitle, style: text.bodyLarge),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.errorContainer,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: scheme.error),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber, color: scheme.onErrorContainer),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.onboardingPinWarning,
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onErrorContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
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
                    _obscurePin ? Icons.visibility : Icons.visibility_off,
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
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.fingerprint, size: 56, color: scheme.primary),
            const SizedBox(height: 12),
            Text(l10n.onboardingBiometricTitle, style: text.headlineSmall),
            const SizedBox(height: 10),
            Text(
              bioAvailable
                  ? l10n.onboardingBiometricSubtitle
                  : l10n.onboardingBiometricUnavailable,
              style: text.bodyLarge,
            ),
            const SizedBox(height: 20),
            if (bioAvailable)
              FilledButton.tonalIcon(
                onPressed: _enableBiometrics,
                icon: Icon(
                  _biometricEnabled ? Icons.verified_user : Icons.fingerprint,
                ),
                label: Text(
                  _biometricEnabled
                      ? 'Biométrie activée'
                      : l10n.onboardingBiometricEnable,
                ),
              ),
          ],
        );

      case 4:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.onboardingProfileTitle, style: text.headlineSmall),
            const SizedBox(height: 8),
            Text(l10n.onboardingProfileSubtitle, style: text.bodyLarge),
            const SizedBox(height: 16),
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
            const SizedBox(height: 8),
            Text(l10n.profileConditionsLabel, style: text.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ChronicConditionCode.values.map((c) {
                final selected = _selectedConditions.contains(c);
                return FilterChip(
                  selected: selected,
                  label: Text(c.labelFr),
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
            Icon(
              Icons.notifications_active_outlined,
              size: 56,
              color: scheme.primary,
            ),
            const SizedBox(height: 12),
            Text(l10n.onboardingNotificationsTitle, style: text.headlineSmall),
            const SizedBox(height: 10),
            Text(l10n.onboardingNotificationsBody, style: text.bodyLarge),
            const SizedBox(height: 18),
            FilledButton.tonalIcon(
              onPressed: _requestNotifications,
              icon: Icon(
                _notifGranted
                    ? Icons.notifications_on
                    : Icons.notifications_none,
              ),
              label: Text(l10n.onboardingNotificationsGrant),
            ),
            if (_notifAsked) ...[
              const SizedBox(height: 14),
              Text(
                _notifGranted
                    ? l10n.onboardingNotificationsGranted
                    : l10n.onboardingNotificationsDenied,
                style: text.bodyLarge?.copyWith(
                  color: _notifGranted ? scheme.primary : scheme.secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        );
    }
  }
}

class _InfoBullet extends StatelessWidget {
  const _InfoBullet({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: scheme.primary, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ],
    );
  }
}
