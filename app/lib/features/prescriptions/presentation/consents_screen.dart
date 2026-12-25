import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/widgets/scene.dart';
import 'package:sante_faso/core/widgets/sky.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
import 'package:sante_faso/features/prescriptions/domain/prescription_entities.dart';
import 'package:sante_faso/features/prescriptions/presentation/prescription_providers.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';

class ConsentsScreen extends ConsumerWidget {
  const ConsentsScreen({super.key});

  Future<void> _grantWithServerInfo(BuildContext context, WidgetRef ref) async {
    final profile = ref.read(primaryProfileProvider).value;
    if (profile == null) return;

    try {
      final health = await ref.read(backendApiClientProvider).fetchHealth();
      if (!context.mounted) return;
      final consentText = buildPrescriptionConsentText(
        providerLabel: health.aiProviderLabel,
        sendsImageAbroad: health.sendsImageAbroad,
      );
      final accepted = await askConfirmation(
        context,
        title: 'Consentement explicite — Scan IA',
        message: consentText,
        cancelLabel: 'Refuser',
        confirmLabel: 'J\'accepte',
      );
      if (!accepted) return;

      final repo = await ref.read(prescriptionRepositoryProvider.future);
      await repo.grantPrescriptionConsent(
        profileId: profile.id,
        aiProviderName: health.aiProvider,
        aiProviderLabel: health.aiProviderLabel,
        sendsImageAbroad: health.sendsImageAbroad,
      );
      if (!context.mounted) return;
      showMessage(context, 'Consentement enregistré.');
    } catch (_) {
      if (!context.mounted) return;
      showMessage(
        context,
        'Serveur injoignable : impossible de vérifier le fournisseur IA actif pour enregistrer le consentement.',
      );
    }
  }

  Future<void> _revoke(BuildContext context, WidgetRef ref) async {
    final profile = ref.read(primaryProfileProvider).value;
    if (profile == null) return;
    final repo = await ref.read(prescriptionRepositoryProvider.future);
    await repo.revokePrescriptionConsent(profileId: profile.id);
    if (!context.mounted) return;
    showMessage(context, 'Accord retiré : aucune photo ne sera envoyée.');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consentsAsync = ref.watch(consentsListProvider);
    final fmt = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');
    final scheme = Theme.of(context).colorScheme;

    return SkyPage(
      header: const SkyHeader(
        back: true,
        title: 'Consentements',
        scene: Scenes.soignante,
      ),
      children: consentsAsync.when(
        loading: () => const [AppLoadingView()],
        error: (_, _) => [
          AppErrorView(
            message: 'Impossible de charger vos consentements.',
            onRetry: () => ref.invalidate(consentsListProvider),
          ),
        ],
        data: (items) {
          final hasActive = items.any((c) => c.isActive);
          return [
            const Notice(
              tone: Tone.info,
              message:
                  'Aucune photo d\'ordonnance n\'est jamais envoyée au serveur '
                  'sans votre consentement explicite actif pour le fournisseur IA en cours.',
            ),
            const SizedBox(height: 14),
            if (hasActive)
              SecondaryButton(
                onPage: true,
                color: scheme.error,
                onPressed: () => _revoke(context, ref),
                icon: Icons.cancel_outlined,
                label: 'Retirer mon accord',
              )
            else
              PrimaryButton(
                compact: true,
                onPressed: () => _grantWithServerInfo(context, ref),
                icon: Icons.verified_user_outlined,
                label: 'Lire et donner mon accord',
              ),
            const SizedBox(height: 18),
            if (items.isEmpty)
              const AppEmptyView(
                icon: Icons.privacy_tip_outlined,
                title: 'Aucun consentement enregistré',
                subtitle: 'Vous serez invité à donner votre accord avant tout envoi d\'ordonnance.',
              )
            else
              for (final c in items) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StatusBadge(
                          tone: c.isActive ? Tone.success : Tone.neutral,
                          icon: c.isActive
                              ? Icons.check_circle_outline
                              : Icons.block,
                          label: c.isActive ? 'Accordé' : 'Retiré',
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Service d\'analyse : ${_providerLabel(c.aiProviderName)}',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Version ${c.consentVersion} • Accordé le ${fmt.format(c.grantedAt)}',
                        ),
                        if (c.revokedAt != null)
                          Text('Retiré le ${fmt.format(c.revokedAt!)}'),
                        const SizedBox(height: 8),
                        BulletText(
                          c.consentTextSnapshot,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
          ];
        },
      ),
    );
  }
}

/// Nom lisible du fournisseur renvoyé par le serveur (`AI_PROVIDER`).
String _providerLabel(String code) => switch (code) {
  'fake' => 'exemple intégré, sans lecture de la photo',
  'gemini' => 'Google Gemini',
  _ => code,
};
