import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/core/providers/core_providers.dart';
import 'package:sante_faso/core/widgets/scene.dart';
import 'package:sante_faso/core/widgets/sky.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
import 'package:sante_faso/features/prescriptions/domain/prescription_entities.dart';
import 'package:sante_faso/features/prescriptions/presentation/prescription_providers.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';

class ScanHubScreen extends ConsumerStatefulWidget {
  const ScanHubScreen({super.key});

  @override
  ConsumerState<ScanHubScreen> createState() => _ScanHubScreenState();
}

class _ScanHubScreenState extends ConsumerState<ScanHubScreen> {
  final _picker = ImagePicker();
  bool _busy = false;
  bool _permissionDenied = false;
  bool _offlineDetected = false;
  String? _statusMessage;

  /// Étape en cours, affichée pendant l'attente.
  String _busyLabel = '';

  Future<Uint8List> _compressImage(String path) async {
    try {
      final compressed = await FlutterImageCompress.compressWithFile(
        path,
        minWidth: 1600,
        minHeight: 1600,
        quality: 78,
        format: CompressFormat.jpeg,
      );
      if (compressed != null && compressed.isNotEmpty) {
        return Uint8List.fromList(compressed);
      }
    } catch (_) {
      // Repli vers les octets d'origine si la compression native est indisponible
    }
    return File(path).readAsBytes();
  }

  Future<void> _captureAndSave(ImageSource source) async {
    final profile = ref.read(primaryProfileProvider).value;
    if (profile == null) return;

    setState(() {
      _busy = true;
      _busyLabel = 'Enregistrement chiffré de la photo…';
      _permissionDenied = false;
      _statusMessage = null;
    });

    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 80,
      );
      if (picked == null) {
        if (mounted) setState(() => _busy = false);
        return;
      }

      final bytes = await _compressImage(picked.path);
      // Supprime le fichier temporaire brut généré par la caméra si dans cache
      try {
        final rawFile = File(picked.path);
        if (source == ImageSource.camera && await rawFile.exists()) {
          await rawFile.delete();
        }
      } catch (_) {}

      final repo = await ref.read(prescriptionRepositoryProvider.future);
      final saved = await repo.saveEncryptedOfflineScan(
        profileId: profile.id,
        plainImageBytes: bytes,
      );

      if (!mounted) return;
      setState(() => _busy = false);
      await _triggerAnalysis(saved.id);
    } on PlatformException catch (e) {
      if (!mounted) return;
      final isDenied =
          e.code.toLowerCase().contains('denied') ||
          e.code.toLowerCase().contains('access');
      setState(() {
        _busy = false;
        _permissionDenied = isDenied;
        _statusMessage = isDenied
            ? 'Accès à l\'appareil photo ou à la galerie refusé.'
            : 'Impossible de capturer l\'image.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _statusMessage = 'Impossible de sauvegarder la photo chiffrée.';
      });
    }
  }

  Future<void> _triggerAnalysis(String prescriptionId) async {
    final profile = ref.read(primaryProfileProvider).value;
    if (profile == null) return;

    setState(() {
      _busy = true;
      _busyLabel = 'Connexion au serveur…';
      _offlineDetected = false;
      _statusMessage = null;
    });

    try {
      final api = ref.read(backendApiClientProvider);
      if (!await api.isSignedIn()) {
        if (!mounted) return;
        setState(() {
          _busy = false;
          _statusMessage = 'Photo sauvegardée chiffrée sur votre téléphone. Connectez-vous pour lancer l\'analyse IA.';
        });
        return;
      }

      // Vérifie la joignabilité du serveur et le fournisseur IA actif
      final health = await api.fetchHealth();
      final repo = await ref.read(prescriptionRepositoryProvider.future);
      var consent = await repo.getActiveConsent(
        profileId: profile.id,
        aiProviderName: health.aiProvider,
      );

      if (consent == null) {
        if (!mounted) return;
        final accepted = await _askExplicitConsent(
          providerLabel: health.aiProviderLabel,
          sendsAbroad: health.sendsImageAbroad,
        );
        if (!accepted) {
          if (mounted) {
            setState(() {
              _busy = false;
              _statusMessage = 'Envoi annulé. Votre photo reste chiffrée en attente sur ce téléphone.';
            });
          }
          return;
        }
        consent = await repo.grantPrescriptionConsent(
          profileId: profile.id,
          aiProviderName: health.aiProvider,
          aiProviderLabel: health.aiProviderLabel,
          sendsImageAbroad: health.sendsImageAbroad,
        );
      }

      if (!mounted) return;
      setState(
        () => _busyLabel =
            'Lecture de l\'ordonnance… Cela peut prendre jusqu\'à 30 secondes.',
      );
      await repo.analyzeSavedPrescription(
        profileId: profile.id,
        prescriptionId: prescriptionId,
      );

      if (!mounted) return;
      setState(() => _busy = false);
      context.push('/scan/review/$prescriptionId');
    } on NetworkFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _offlineDetected = true;
        _statusMessage =
            '${e.userMessage} Votre photo est conservée chiffrée localement : vous pourrez l\'envoyer plus tard.';
      });
    } on AppFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _statusMessage = e.userMessage;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _statusMessage = 'Analyse impossible pour l\'instant. Votre photo reste chiffrée en attente.';
      });
    }
  }

  Future<bool> _askExplicitConsent({
    required String providerLabel,
    required bool sendsAbroad,
  }) async {
    final text = buildPrescriptionConsentText(
      providerLabel: providerLabel,
      sendsImageAbroad: sendsAbroad,
    );
    return askConfirmation(
      context,
      dismissible: false,
      title: 'Autoriser l\'envoi de la photo ?',
      message: text,
      cancelLabel: 'Ne pas envoyer',
      confirmLabel: 'Accepter et analyser',
    );
  }

  Future<void> _deleteScan(PrescriptionEntity p) async {
    final confirmed = await confirmDestructive(
      context,
      title: 'Supprimer cette ordonnance ?',
      message:
          'La photo sera effacée de ce téléphone. '
          'Les médicaments déjà validés sont conservés.',
      confirmLabel: 'Supprimer',
    );
    if (!confirmed) return;
    final repo = await ref.read(prescriptionRepositoryProvider.future);
    await repo.deletePrescription(p.id);
  }

  @override
  Widget build(BuildContext context) {
    final scansAsync = ref.watch(prescriptionsListProvider);
    final accountId = ref.watch(signedInIdentifierProvider).value;
    final text = Theme.of(context).textTheme;

    final ink = SkyTones.of(context).ink;

    return SkyPage(
      header: SkyHeader(
        back: true,
        title: 'Scanner une ordonnance',
        subtitle: 'Posez l\'ordonnance à plat, à la lumière, et cadrez toute la page.',
        art: 'ordonnance',
        actions: [
          SkyIconButton(
            tooltip: 'Compte scan IA',
            icon: Icons.account_circle_outlined,
            onPressed: () => context.push('/account'),
          ),
        ],
        child: _permissionDenied
            ? null
            : _busy
            ? Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.schedule, color: ink),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _busyLabel,
                            style: text.titleSmall?.copyWith(color: ink),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      color: ink,
                      backgroundColor: ink.withValues(alpha: 0.2),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  PrimaryButton(
                    label: 'Prendre une photo',
                    icon: Icons.camera_alt_outlined,
                    onPressed: () => _captureAndSave(ImageSource.camera),
                  ),
                  const SizedBox(height: 10),
                  SecondaryButton(
                    onSky: true,
                    onPressed: () => _captureAndSave(ImageSource.gallery),
                    icon: Icons.photo_library_outlined,
                    label: 'Choisir dans la galerie',
                  ),
                ],
              ),
      ),
      children: _permissionDenied
          ? [
              AppPermissionDeniedView(
                icon: Icons.camera_alt_outlined,
                title: 'Accès appareil photo / galerie refusé',
                explanation: 'Autorisez l\'accès à la caméra ou à la galerie pour photographier votre ordonnance.',
                onOpenSettings: () =>
                    ref.read(deviceChannelProvider).openAppSettings(),
                onRequestAgain: () => setState(() => _permissionDenied = false),
                requestLabel: 'Retour',
              ),
            ]
          : [
              if (_statusMessage != null) ...[
                Notice(
                  tone: Tone.attention,
                  icon: _offlineDetected ? Icons.cloud_off : Icons.info_outline,
                  message: _statusMessage!,
                  announce: true,
                ),
              ],
              if (_statusMessage != null && accountId == null)
                const SizedBox(height: 12),
              if (accountId == null)
                Notice(
                  tone: Tone.info,
                  message: 'La photo marche sans internet. Un compte est nécessaire seulement pour la faire lire par le serveur.',
                  actions: [
                    OutlinedButton(
                      onPressed: () => context.push('/account'),
                      child: const Text('Se connecter'),
                    ),
                  ],
                ),
              const SectionTitle('Mes ordonnances'),
              ...scansAsync.when(
                loading: () => const [AppLoadingView()],
                error: (_, _) => [
                  AppErrorView(
                    message: 'Impossible de charger les ordonnances.',
                    onRetry: () => ref.invalidate(prescriptionsListProvider),
                  ),
                ],
                data: (scans) => scans.isEmpty
                    ? const [
                        AppEmptyView(
                          icon: Icons.document_scanner_outlined,
                          scene: Scenes.soignante,
                          title: 'Aucune ordonnance scannée',
                          subtitle: 'Vos photos resteront chiffrées sur ce téléphone.',
                        ),
                      ]
                    : [
                        for (final p in scans) ...[
                          _ScanCard(
                            scan: p,
                            onAnalyze: _busy
                                ? null
                                : () => _triggerAnalysis(p.id),
                            onReview: () =>
                                context.push('/scan/review/${p.id}'),
                            onDelete: _busy ? null : () => _deleteScan(p),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ],
              ),
            ],
    );
  }
}

class _ScanCard extends StatelessWidget {
  const _ScanCard({
    required this.scan,
    required this.onAnalyze,
    required this.onReview,
    required this.onDelete,
  });

  final PrescriptionEntity scan;
  final VoidCallback? onAnalyze;
  final VoidCallback onReview;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (tone, icon) = switch (scan.status) {
      PrescriptionStatus.pendingOffline => (Tone.neutral, Icons.cloud_off),
      PrescriptionStatus.analyzing => (Tone.info, Icons.sync),
      PrescriptionStatus.extractedPendingReview => (
        Tone.attention,
        Icons.fact_check_outlined,
      ),
      PrescriptionStatus.validated => (
        Tone.success,
        Icons.check_circle_outline,
      ),
      PrescriptionStatus.failed => (Tone.danger, Icons.error_outline),
    };
    final canAnalyze =
        scan.status == PrescriptionStatus.pendingOffline ||
        scan.status == PrescriptionStatus.failed;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('d MMMM yyyy à HH:mm', 'fr_FR').format(scan.createdAt),
              style: text.titleLarge,
            ),
            const SizedBox(height: 8),
            StatusBadge(tone: tone, icon: icon, label: scan.status.labelFr),
            if (scan.errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(scan.errorMessage!, style: text.bodySmall),
            ],
            if (scan.aiProviderLabel != null) ...[
              const SizedBox(height: 8),
              Text(
                'Lu par : ${scan.aiProviderLabel} (à vérifier)',
                style: text.bodySmall,
              ),
            ],
            const SizedBox(height: 12),
            if (scan.items.isNotEmpty)
              SizedBox(
                width: double.infinity,
                child: scan.status == PrescriptionStatus.validated
                    ? OutlinedButton(
                        onPressed: onReview,
                        child: const Text('Consulter'),
                      )
                    : FilledButton(
                        onPressed: onReview,
                        child: Text('Relire et valider (${scan.items.length})'),
                      ),
              )
            else if (canAnalyze)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onAnalyze,
                  icon: const Icon(Icons.send_outlined),
                  label: const Text('Faire lire la photo'),
                ),
              ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Supprimer'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
