import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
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
      final accepted = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Consentement explicite — Scan IA'),
          content: SingleChildScrollView(child: Text(consentText)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Refuser'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('J\'accepte'),
            ),
          ],
        ),
      );
      if (accepted != true) return;

      final repo = await ref.read(prescriptionRepositoryProvider.future);
      await repo.grantPrescriptionConsent(
        profileId: profile.id,
        aiProviderName: health.aiProvider,
        aiProviderLabel: health.aiProviderLabel,
        sendsImageAbroad: health.sendsImageAbroad,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Consentement enregistré.')),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Serveur injoignable : impossible de vérifier le fournisseur IA actif pour enregistrer le consentement.',
          ),
        ),
      );
    }
  }

  Future<void> _revoke(BuildContext context, WidgetRef ref) async {
    final profile = ref.read(primaryProfileProvider).value;
    if (profile == null) return;
    final repo = await ref.read(prescriptionRepositoryProvider.future);
    await repo.revokePrescriptionConsent(profileId: profile.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Consentement révoqué.')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consentsAsync = ref.watch(consentsListProvider);
    final fmt = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Consentements')),
      body: consentsAsync.when(
        loading: () => const AppLoadingView(),
        error: (_, _) => AppErrorView(
          message: 'Impossible de charger vos consentements.',
          onRetry: () => ref.invalidate(consentsListProvider),
        ),
        data: (items) {
          final hasActive = items.any((c) => c.isActive);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Text(
                    'Aucune photo d\'ordonnance n\'est jamais envoyée au serveur '
                    'sans votre consentement explicite actif pour le fournisseur IA en cours.',
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (hasActive)
                OutlinedButton.icon(
                  onPressed: () => _revoke(context, ref),
                  icon: Icon(Icons.cancel_outlined, color: scheme.error),
                  label: Text(
                    'Révoquer le consentement actif',
                    style: TextStyle(color: scheme.error),
                  ),
                )
              else
                FilledButton.icon(
                  onPressed: () => _grantWithServerInfo(context, ref),
                  icon: const Icon(Icons.verified_user_outlined),
                  label: const Text('Examiner et accorder le consentement'),
                ),
              const SizedBox(height: 18),
              if (items.isEmpty)
                const AppEmptyView(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Aucun consentement enregistré',
                  subtitle:
                      'Vous serez invité à donner votre accord avant tout envoi d\'ordonnance.',
                )
              else
                for (final c in items) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Fournisseur : ${c.aiProviderName}',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                              Chip(
                                label: Text(c.isActive ? 'Actif' : 'Révoqué'),
                                backgroundColor: c.isActive
                                    ? scheme.primaryContainer
                                    : scheme.surfaceContainerHighest,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text('Version ${c.consentVersion} • Accordé le ${fmt.format(c.grantedAt)}'),
                          if (c.revokedAt != null)
                            Text('Révoqué le ${fmt.format(c.revokedAt!)}'),
                          const SizedBox(height: 8),
                          Text(
                            c.consentTextSnapshot,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: scheme.onSurfaceVariant),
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
    );
  }
}
