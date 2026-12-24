import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/providers/core_providers.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';
import 'package:sante_faso/features/medications/presentation/medication_providers.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';

class MedicationsScreen extends ConsumerWidget {
  const MedicationsScreen({super.key});

  Future<void> _syncReminders(WidgetRef ref) async {
    final profile = ref.read(primaryProfileProvider).value;
    if (profile == null) return;
    final repo = await ref.read(medicationRepositoryProvider.future);
    await repo.reconcileAndSyncReminders(
      profileId: profile.id,
      missedDelayMinutes: profile.missedDelayMinutes,
    );
  }

  Future<void> _sendTestNotification(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final ok = await ref
        .read(notificationServiceProvider)
        .sendTestNotification();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Notification test envoyée (sans nom de médicament sur l\'écran verrouillé).'
              : 'Impossible d\'envoyer la notification : vérifiez les autorisations.',
        ),
      ),
    );
  }

  Future<void> _toggleActive(
    BuildContext context,
    WidgetRef ref,
    MedicationEntity med,
  ) async {
    final repo = await ref.read(medicationRepositoryProvider.future);
    await repo.setMedicationActive(medicationId: med.id, isActive: !med.isActive);
    await _syncReminders(ref);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          med.isActive
              ? 'Traitement mis en pause (rappels suspendus).'
              : 'Traitement réactivé (rappels reprogrammés).',
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    MedicationEntity med,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ce médicament ?'),
        content: Text(
          '« ${med.name} » et son historique de prises seront définitivement supprimés de cet appareil.',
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
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    final repo = await ref.read(medicationRepositoryProvider.future);
    await repo.deleteMedication(med.id);
    await _syncReminders(ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medsAsync = ref.watch(medicationsListProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Médicaments'),
        actions: [
          IconButton(
            tooltip: 'Historique des prises',
            onPressed: () => context.push('/medications/history'),
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_medications',
        onPressed: () => context.push('/medications/new'),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => context.push('/battery-guide'),
                  icon: const Icon(Icons.battery_saver_outlined),
                  label: const Text('Aide batterie'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _sendTestNotification(context, ref),
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: const Text('Notification test'),
                ),
              ],
            ),
          ),
          Expanded(
            child: medsAsync.when(
              loading: () => const AppLoadingView(),
              error: (_, _) => AppErrorView(
                message: 'Impossible de charger vos médicaments.',
                onRetry: () => ref.invalidate(medicationsListProvider),
              ),
              data: (meds) {
                if (meds.isEmpty) {
                  return AppEmptyView(
                    icon: Icons.medication_outlined,
                    title: 'Aucun médicament enregistré',
                    subtitle:
                        'Ajoutez vos traitements pour recevoir des rappels hors ligne, modifiables à tout moment.',
                    actionLabel: 'Ajouter un médicament',
                    actionIcon: Icons.add,
                    onAction: () => context.push('/medications/new'),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: meds.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final med = meds[index];
                    final startStr = DateFormat('dd/MM/yyyy').format(med.startDate);
                    final endStr = med.endDate == null
                        ? null
                        : DateFormat('dd/MM/yyyy').format(med.endDate!);

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        med.name,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleMedium,
                                      ),
                                      Text(
                                        '${med.dosageText} • ${med.form.labelFr}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Chip(
                                  label: Text(
                                    med.isActive ? 'Actif' : 'Arrêté',
                                  ),
                                  backgroundColor: med.isActive
                                      ? scheme.primaryContainer
                                      : scheme.surfaceContainerHighest,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: med.schedules
                                  .map(
                                    (s) => Chip(
                                      avatar: const Icon(
                                        Icons.access_time,
                                        size: 16,
                                      ),
                                      label: Text(
                                        '${s.formattedTime} (${s.recurrenceSummaryFr})',
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              endStr == null
                                  ? 'Depuis le $startStr'
                                  : 'Du $startStr au $endStr',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                            if (med.instructions != null) ...[
                              const SizedBox(height: 6),
                              Text(med.instructions!),
                            ],
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      context.push('/medications/edit/${med.id}'),
                                  icon: const Icon(Icons.edit_outlined),
                                  label: const Text('Modifier'),
                                ),
                                TextButton.icon(
                                  onPressed: () =>
                                      _toggleActive(context, ref, med),
                                  icon: Icon(
                                    med.isActive
                                        ? Icons.pause_circle_outline
                                        : Icons.play_circle_outline,
                                  ),
                                  label: Text(
                                    med.isActive ? 'Arrêter' : 'Reprendre',
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () => context.push(
                                    '/medications/history?medicationId=${med.id}',
                                  ),
                                  icon: const Icon(Icons.history),
                                  label: const Text('Historique'),
                                ),
                                TextButton.icon(
                                  onPressed: () =>
                                      _confirmDelete(context, ref, med),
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
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
