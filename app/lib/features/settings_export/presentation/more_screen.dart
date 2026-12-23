import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/features/lock/presentation/lock_controller.dart';
import 'package:sante_faso/features/profile/domain/patient_profile.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';

/// Onglet « Plus » : profil, préférences (unité, thème, auto-verrouillage, délai oublié),
/// biométrie, ressources OMS, mentions légales, compte/consentements (étape 4), export/suppression (étape 6).
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  Future<void> _updatePref(
    BuildContext context,
    WidgetRef ref,
    String profileId, {
    GlucoseDisplayUnit? unit,
    String? themeMode,
    int? autoLockSeconds,
    int? missedDelayMinutes,
  }) async {
    final repo = await ref.read(profileRepositoryProvider.future);
    await repo.updatePreferences(
      profileId: profileId,
      preferredGlucoseUnit: unit,
      themeMode: themeMode,
      autoLockSeconds: autoLockSeconds,
      missedDelayMinutes: missedDelayMinutes,
    );
  }

  Future<void> _confirmLocalWipe(BuildContext context, WidgetRef ref) async {
    final first = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer toutes mes données locales ?'),
        content: const Text(
          'Cette action efface définitivement votre profil, vos médicaments, '
          'vos rappels, votre carnet, vos ordonnances chiffrées et votre code PIN sur ce téléphone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Continuer'),
          ),
        ],
      ),
    );
    if (first != true || !context.mounted) return;

    final second = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Dernière confirmation'),
        content: const Text(
          'Suppression irréversible. Pensez à exporter vos données avant si nécessaire.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Tout supprimer'),
          ),
        ],
      ),
    );
    if (second == true) {
      await ref.read(lockControllerProvider.notifier).resetAllLocalData();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(primaryProfileProvider);
    final lockState = ref.watch(lockControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Plus'),
        actions: [
          IconButton(
            tooltip: 'Verrouiller maintenant',
            onPressed: () =>
                ref.read(lockControllerProvider.notifier).lockNow(),
            icon: const Icon(Icons.lock_outline),
          ),
        ],
      ),
      body: profileAsync.when(
        loading: () => const AppLoadingView(),
        error: (_, _) => AppErrorView(
          message: 'Impossible de charger vos préférences.',
          onRetry: () => ref.invalidate(primaryProfileProvider),
        ),
        data: (profile) {
          if (profile == null) {
            return const AppEmptyView(
              icon: Icons.person_off_outlined,
              title: 'Profil introuvable',
              subtitle: 'Créez un profil patient pour gérer vos paramètres.',
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.person_outline, size: 32),
                  title: Text(profile.displayName),
                  subtitle: Text(
                    profile.conditions.isEmpty
                        ? 'Aucune maladie renseignée'
                        : profile.conditions
                              .map((c) => c.displayLabel)
                              .join(', '),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/profile/edit'),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Préférences',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.water_drop_outlined),
                      title: const Text('Unité de glycémie'),
                      subtitle: Text(profile.preferredGlucoseUnit.symbol),
                      trailing: DropdownButton<GlucoseDisplayUnit>(
                        value: profile.preferredGlucoseUnit,
                        underline: const SizedBox.shrink(),
                        items: GlucoseDisplayUnit.values
                            .map(
                              (u) => DropdownMenuItem(
                                value: u,
                                child: Text(u.symbol),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            _updatePref(context, ref, profile.id, unit: v);
                          }
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.brightness_6_outlined),
                      title: const Text('Thème'),
                      trailing: DropdownButton<String>(
                        value: profile.themeMode,
                        underline: const SizedBox.shrink(),
                        items: const [
                          DropdownMenuItem(
                            value: 'system',
                            child: Text('Système'),
                          ),
                          DropdownMenuItem(
                            value: 'light',
                            child: Text('Clair'),
                          ),
                          DropdownMenuItem(
                            value: 'dark',
                            child: Text('Sombre'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            _updatePref(context, ref, profile.id, themeMode: v);
                          }
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.timer_outlined),
                      title: const Text('Verrouillage automatique'),
                      trailing: DropdownButton<int>(
                        value: profile.autoLockSeconds,
                        underline: const SizedBox.shrink(),
                        items: const [
                          DropdownMenuItem(value: 0, child: Text('Immédiat')),
                          DropdownMenuItem(value: 60, child: Text('1 min')),
                          DropdownMenuItem(value: 300, child: Text('5 min')),
                          DropdownMenuItem(value: -1, child: Text('Manuel')),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            _updatePref(
                              context,
                              ref,
                              profile.id,
                              autoLockSeconds: v,
                            );
                          }
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.schedule_outlined),
                      title: const Text('Délai avant « Oublié »'),
                      trailing: DropdownButton<int>(
                        value: profile.missedDelayMinutes,
                        underline: const SizedBox.shrink(),
                        items: const [
                          DropdownMenuItem(value: 60, child: Text('1 h')),
                          DropdownMenuItem(value: 120, child: Text('2 h')),
                          DropdownMenuItem(value: 180, child: Text('3 h')),
                          DropdownMenuItem(value: 240, child: Text('4 h')),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            _updatePref(
                              context,
                              ref,
                              profile.id,
                              missedDelayMinutes: v,
                            );
                          }
                        },
                      ),
                    ),
                    if (lockState.biometricAvailable) ...[
                      const Divider(height: 1),
                      SwitchListTile(
                        secondary: const Icon(Icons.fingerprint),
                        title: const Text('Déverrouillage biométrique'),
                        subtitle: const Text('Le code PIN reste en secours'),
                        value: lockState.biometricEnabled,
                        onChanged: (v) => ref
                            .read(lockControllerProvider.notifier)
                            .setBiometricEnabled(v),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Informations et sécurité',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.account_circle_outlined),
                      title: const Text('Compte (scan IA)'),
                      subtitle: const Text('Optionnel — connexion / suppression serveur'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/account'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: const Text('Consentements'),
                      subtitle: const Text('Gérer ou révoquer l\'envoi d\'ordonnances'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/consents'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.menu_book_outlined),
                      title: const Text('Ressources médicales OMS'),
                      subtitle: const Text(
                        'Liens officiels et orientation CSPS / médecin',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/medical-references'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.gavel_outlined),
                      title: const Text('Mentions légales et confidentialité'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/legal'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: Icon(
                    Icons.delete_forever_outlined,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: Text(
                    'Supprimer toutes mes données locales',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: const Text(
                    'Efface la base chiffrée, les photos, les rappels et le PIN',
                  ),
                  onTap: () => _confirmLocalWipe(context, ref),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
