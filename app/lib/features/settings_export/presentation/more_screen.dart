import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/providers/core_providers.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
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
          text: 'Carnet personnel généré depuis SANTÉ+ FASO (ne constitue pas un diagnostic médical).',
        ),
      );
    } catch (_) {
      if (!mounted) return;
      showMessage(context, 'Impossible de générer l\'export PDF.');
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
      showMessage(context, 'Impossible de générer l\'export JSON.');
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
    const chevron = Icon(Icons.chevron_right);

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

          return PageList(
            children: [
              TileGroup(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: Text(profile.displayName),
                    subtitle: Text(
                      profile.conditions.isEmpty
                          ? 'Compléter mon profil'
                          : profile.conditions
                                .map((c) => c.displayLabel)
                                .join(', '),
                    ),
                    trailing: chevron,
                    onTap: () => context.push('/profile/edit'),
                  ),
                ],
              ),
              const SectionTitle('Montrer mon carnet au médecin'),
              PrimaryButton(
                label: 'Exporter en PDF',
                busyLabel: 'Préparation du document…',
                icon: Icons.picture_as_pdf_outlined,
                busy: _exporting,
                onPressed: _exportPdf,
              ),
              const SectionTitle('Préférences'),
              TileGroup(
                children: [
                  ChoiceTile<String>(
                    icon: Icons.brightness_6_outlined,
                    title: 'Affichage',
                    help: '« Plein soleil » met le contraste et la luminosité au maximum.',
                    value: profile.themeMode,
                    options: const {
                      'system': 'Automatique',
                      'light': 'Clair',
                      'dark': 'Sombre',
                      sunThemeMode: 'Plein soleil',
                    },
                    onChanged: (v) => _updatePref(profile.id, themeMode: v),
                  ),
                  ChoiceTile<GlucoseDisplayUnit>(
                    icon: Icons.water_drop_outlined,
                    title: 'Unité de glycémie',
                    help: 'Choisissez celle affichée par votre lecteur.',
                    value: profile.preferredGlucoseUnit,
                    options: {
                      for (final u in GlucoseDisplayUnit.values) u: u.symbol,
                    },
                    onChanged: (v) => _updatePref(profile.id, unit: v),
                  ),
                  ChoiceTile<int>(
                    icon: Icons.schedule_outlined,
                    title: 'Noter une prise « Oubliée »',
                    help: 'Après combien de temps sans réponse ?',
                    value: profile.missedDelayMinutes,
                    options: const {
                      60: 'Après 1 heure',
                      120: 'Après 2 heures',
                      180: 'Après 3 heures',
                      240: 'Après 4 heures',
                    },
                    onChanged: (v) =>
                        _updatePref(profile.id, missedDelayMinutes: v),
                  ),
                  ChoiceTile<int>(
                    icon: Icons.timer_outlined,
                    title: 'Verrouillage automatique',
                    help: 'Quand vous quittez l\'application.',
                    value: profile.autoLockSeconds,
                    options: const {
                      0: 'Immédiat',
                      60: 'Après 1 minute',
                      300: 'Après 5 minutes',
                      -1: 'Manuel uniquement',
                    },
                    onChanged: (v) =>
                        _updatePref(profile.id, autoLockSeconds: v),
                  ),
                  if (lockState.biometricAvailable)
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
              ),
              const SectionTitle('Scan d\'ordonnance'),
              TileGroup(
                children: [
                  ListTile(
                    leading: const Icon(Icons.document_scanner_outlined),
                    title: const Text('Mes ordonnances'),
                    trailing: chevron,
                    onTap: () => context.push('/scan'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.account_circle_outlined),
                    title: const Text('Compte (facultatif)'),
                    subtitle: const Text('Sert seulement à analyser une photo'),
                    trailing: chevron,
                    onTap: () => context.push('/account'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: const Text('Consentements'),
                    subtitle: const Text(
                      'Autoriser ou refuser l\'envoi des photos',
                    ),
                    trailing: chevron,
                    onTap: () => context.push('/consents'),
                  ),
                ],
              ),
              const SectionTitle('Aide et informations'),
              TileGroup(
                children: [
                  ListTile(
                    leading: const Icon(Icons.battery_saver_outlined),
                    title: const Text('Mes rappels n\'arrivent pas'),
                    trailing: chevron,
                    onTap: () => context.push('/battery-guide'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.menu_book_outlined),
                    title: const Text('Ressources médicales OMS'),
                    trailing: chevron,
                    onTap: () => context.push('/medical-references'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.gavel_outlined),
                    title: const Text('Mentions légales et confidentialité'),
                    trailing: chevron,
                    onTap: () => context.push('/legal'),
                  ),
                ],
              ),
              const SectionTitle('Mes données'),
              TileGroup(
                children: [
                  ListTile(
                    leading: const Icon(Icons.data_object),
                    title: const Text('Copie complète (JSON)'),
                    subtitle: const Text('Sans vos clés ni votre code PIN'),
                    trailing: const Icon(Icons.share_outlined),
                    onTap: _exporting ? null : _exportJson,
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.delete_forever_outlined,
                      color: scheme.error,
                    ),
                    title: Text(
                      'Supprimer toutes mes données',
                      style: TextStyle(color: scheme.error),
                    ),
                    subtitle: const Text('Sur ce téléphone et sur le serveur'),
                    onTap: _confirmTotalDeletion,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
