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
import 'package:sante_faso/core/widgets/state_views.dart';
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
      _offlineDetected = false;
      _statusMessage = null;
    });

    try {
      final api = ref.read(backendApiClientProvider);
      if (!await api.isSignedIn()) {
        if (!mounted) return;
        setState(() {
          _busy = false;
          _statusMessage =
              'Photo sauvegardée chiffrée sur votre téléphone. Connectez-vous pour lancer l\'analyse IA.';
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
              _statusMessage =
                  'Envoi annulé. Votre photo reste chiffrée en attente sur ce téléphone.';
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
        _statusMessage =
            'Analyse impossible pour l\'instant. Votre photo reste chiffrée en attente.';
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
    final res = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Consentement avant envoi'),
        content: SingleChildScrollView(child: Text(text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Ne pas envoyer'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Accepter et analyser'),
          ),
        ],
      ),
    );
    return res == true;
  }

  Future<void> _deleteScan(PrescriptionEntity p) async {
    final repo = await ref.read(prescriptionRepositoryProvider.future);
    await repo.deletePrescription(p.id);
  }

  @override
  Widget build(BuildContext context) {
    final scansAsync = ref.watch(prescriptionsListProvider);
    final accountId = ref.watch(signedInIdentifierProvider).value;
    final fmt = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanner une ordonnance'),
        actions: [
          IconButton(
            tooltip: 'Compte scan IA',
            onPressed: () => context.push('/account'),
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: _permissionDenied
          ? AppPermissionDeniedView(
              title: 'Accès appareil photo / galerie refusé',
              explanation:
                  'Autorisez l\'accès à la caméra ou à la galerie pour photographier votre ordonnance.',
              onOpenSettings: () =>
                  ref.read(deviceChannelProvider).openAppSettings(),
              onRequestAgain: () => setState(() => _permissionDenied = false),
              requestLabel: 'Retour',
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_offlineDetected) ...[
                  const AppOfflineBanner(
                    message:
                        'Serveur injoignable : vos photos sont chiffrées localement et pourront être envoyées plus tard.',
                  ),
                  const SizedBox(height: 12),
                ],
                const MedicalDisclaimerBanner(
                  compact: true,
                  message:
                      'Les explications IA sont affichées comme « non vérifiées ». '
                      'Vous relirez toujours la photo avant de valider vos rappels.',
                ),
                const SizedBox(height: 14),
                if (accountId == null)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.login),
                      title: const Text('Compte requis uniquement pour l\'analyse IA'),
                      subtitle: const Text(
                        'Vous pouvez déjà photographier hors ligne ; connectez-vous pour analyser.',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/account'),
                    ),
                  ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _busy
                            ? null
                            : () => _captureAndSave(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Photo'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _busy
                            ? null
                            : () => _captureAndSave(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Galerie'),
                      ),
                    ),
                  ],
                ),
                if (_busy) ...[
                  const SizedBox(height: 16),
                  const LinearProgressIndicator(),
                  const SizedBox(height: 8),
                  const Text(
                    'Chiffrement ou analyse en cours…',
                    textAlign: TextAlign.center,
                  ),
                ],
                if (_statusMessage != null) ...[
                  const SizedBox(height: 12),
                  Card(
                    color: scheme.secondaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        _statusMessage!,
                        style: TextStyle(
                          color: scheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Text(
                  'Mes ordonnances enregistrées',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                scansAsync.when(
                  loading: () => const AppLoadingView(),
                  error: (_, _) => AppErrorView(
                    message: 'Impossible de charger les ordonnances locales.',
                    onRetry: () => ref.invalidate(prescriptionsListProvider),
                  ),
                  data: (scans) {
                    if (scans.isEmpty) {
                      return const AppEmptyView(
                        icon: Icons.document_scanner_outlined,
                        title: 'Aucune ordonnance scannée',
                        subtitle:
                            'Prenez une photo nette de votre ordonnance. Hors ligne, elle est conservée chiffrée sur le téléphone.',
                      );
                    }
                    return Column(
                      children: [
                        for (final p in scans) ...[
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: double.infinity,
                                    child: Wrap(
                                      alignment: WrapAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          fmt.format(p.createdAt),
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleMedium,
                                        ),
                                        Chip(label: Text(p.status.labelFr)),
                                      ],
                                    ),
                                  ),
                                  if (p.aiProviderLabel != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Source IA (non vérifiée) : ${p.aiProviderLabel}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                  if (p.errorMessage != null) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      p.errorMessage!,
                                      style: TextStyle(color: scheme.error),
                                    ),
                                  ],
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      if (p.status ==
                                              PrescriptionStatus.pendingOffline ||
                                          p.status == PrescriptionStatus.failed)
                                        FilledButton.tonalIcon(
                                          onPressed: _busy
                                              ? null
                                              : () => _triggerAnalysis(p.id),
                                          icon: const Icon(Icons.send_outlined),
                                          label: const Text('Analyser'),
                                        ),
                                      if (p.items.isNotEmpty)
                                        FilledButton.icon(
                                          onPressed: () => context.push(
                                            '/scan/review/${p.id}',
                                          ),
                                          icon: const Icon(Icons.fact_check),
                                          label: Text(
                                            p.status ==
                                                    PrescriptionStatus.validated
                                                ? 'Consulter'
                                                : 'Relire et valider (${p.items.length})',
                                          ),
                                        ),
                                      TextButton.icon(
                                        onPressed: () => _deleteScan(p),
                                        icon: Icon(
                                          Icons.delete_outline,
                                          color: scheme.error,
                                        ),
                                        label: Text(
                                          'Supprimer',
                                          style: TextStyle(color: scheme.error),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
    );
  }
}
