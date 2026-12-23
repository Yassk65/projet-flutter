import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/features/lock/presentation/lock_controller.dart';
import 'package:sante_faso/features/prescriptions/presentation/prescription_providers.dart';
import 'package:sante_faso/features/profile/domain/patient_profile.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';
import 'package:sante_faso/features/settings_export/data/patient_data_exporter.dart';
import 'package:sante_faso/features/settings_export/presentation/export_providers.dart';
import 'package:share_plus/share_plus.dart';

/// Onglet « Plus » : profil, compte, consentements, préférences (unité, thème,
/// verrouillage automatique, délai oublié), export PDF/JSON, suppression totale
/// (appareil + serveur), ressources OMS et mentions légales.
class MoreScreen extends ConsumerStatefulWidget {
  const MoreScreen({super.key});

  @override
  ConsumerState<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends ConsumerState<MoreScreen> {
  bool _exporting = false;

  Future<void> _updatePref(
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

  Future<void> _exportPdf() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      await PatientDataExporter.cleanupTemporaryExports();
      final exporter = await ref.read(patientDataExporterProvider.future);
      final bundle = await exporter.collectBundle();
      final pdfBytes = await exporter.buildPdfBytes(bundle);
      final stamp = DateFormat('yyyyMMdd_HHmm').format(bundle.exportedAt);
      final file = await exporter.writeExportFile(
        filename: 'sante_faso_carnet_$stamp.pdf',
        bytes: pdfBytes,
      );
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/pdf')],
          subject: 'SANTÉ+ FASO — Carnet patient (PDF)',
          text:
              'Carnet personnel généré depuis SANTÉ+ FASO (ne constitue pas un diagnostic médical).',
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de générer l\'export PDF.')),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _exportJson() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      await PatientDataExporter.cleanupTemporaryExports();
      final exporter = await ref.read(patientDataExporterProvider.future);
      final bundle = await exporter.collectBundle();
      final jsonStr = exporter.buildJsonString(bundle);
      final stamp = DateFormat('yyyyMMdd_HHmm').format(bundle.exportedAt);
      final file = await exporter.writeExportFile(
        filename: 'sante_faso_donnees_$stamp.json',
        bytes: Uint8List.fromList(utf8.encode(jsonStr)),
      );
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/json')],
          subject: 'SANTÉ+ FASO — Export JSON',
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de générer l\'export JSON.')),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _confirmTotalDeletion() async {
    final api = ref.read(backendApiClientProvider);
    final isSignedIn = await api.isSignedIn();
    if (!mounted) return;

    final first = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer toutes mes données ?'),
        content: Text(
          isSignedIn
              ? 'Cette action supprimera définitivement votre compte et vos consentements '
                  'sur le serveur, ainsi que votre profil, vos médicaments, vos rappels, '
                  'votre carnet, vos photos chiffrées et votre code PIN sur ce téléphone.'
              : 'Cette action supprimera définitivement votre profil, vos médicaments, '
                  'vos rappels, votre carnet, vos photos chiffrées et votre code PIN sur ce téléphone.',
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
    if (first != true || !mounted) return;

    final second = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmation finale irréversible'),
        content: const Text(
          'Toutes vos données seront définitivement effacées. '
          'Pensez à faire un export PDF ou JSON avant si besoin.',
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
    if (second != true || !mounted) return;

    if (isSignedIn) {
      try {
        await api.deleteServerAccount();
      } catch (_) {
        if (!mounted) return;
        final localOnly = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Serveur injoignable'),
            content: const Text(
              'Impossible de joindre le serveur pour supprimer votre compte en ligne. '
              'Souhaitez-vous quand même supprimer toutes les données sur ce téléphone maintenant ?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Annuler'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Effacer localement'),
              ),
            ],
          ),
        );
        if (localOnly != true) return;
      }
    }

    await ref.read(lockControllerProvider.notifier).resetAllLocalData();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(primaryProfileProvider);
    final lockState = ref.watch(lockControllerProvider);
    final scheme = Theme.of(context).colorScheme;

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
                          if (v != null) _updatePref(profile.id, unit: v);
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
                          if (v != null) _updatePref(profile.id, themeMode: v);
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
                            _updatePref(profile.id, autoLockSeconds: v);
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
                            _updatePref(profile.id, missedDelayMinutes: v);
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
                'Mes données (export et portabilité)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.picture_as_pdf_outlined),
                      title: const Text('Exporter en PDF'),
                      subtitle: const Text(
                        'Résumé lisible à montrer au médecin ou au CSPS',
                      ),
                      trailing: _exporting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.share_outlined),
                      onTap: _exporting ? null : _exportPdf,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.data_object),
                      title: const Text('Exporter en JSON'),
                      subtitle: const Text(
                        'Archive structurée (sans clés ni code PIN)',
                      ),
                      trailing: const Icon(Icons.share_outlined),
                      onTap: _exporting ? null : _exportJson,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Compte, consentements et informations',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.account_circle_outlined),
                      title: const Text('Compte (scan IA)'),
                      subtitle: const Text(
                        'Optionnel — connexion / suppression serveur',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/account'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: const Text('Consentements'),
                      subtitle: const Text(
                        'Gérer ou révoquer l\'envoi d\'ordonnances',
                      ),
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
                    color: scheme.error,
                  ),
                  title: Text(
                    'Supprimer toutes mes données (appareil + serveur)',
                    style: TextStyle(
                      color: scheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: const Text(
                    'Efface la base chiffrée, les photos, les rappels, le PIN et le compte serveur',
                  ),
                  onTap: _confirmTotalDeletion,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
