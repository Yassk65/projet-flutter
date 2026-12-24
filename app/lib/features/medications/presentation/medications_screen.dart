import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/providers/core_providers.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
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
    showMessage(
      context,
      ok
          ? 'Rappel de test envoyé. Le nom du médicament reste masqué sur l\'écran verrouillé.'
          : 'Envoi impossible : autorisez les notifications dans les paramètres.',
    );
  }

  Future<void> _setActive(
    WidgetRef ref,
    MedicationEntity med, {
    required bool isActive,
  }) async {
    final repo = await ref.read(medicationRepositoryProvider.future);
    await repo.setMedicationActive(medicationId: med.id, isActive: isActive);
    await _syncReminders(ref);
  }

  Future<void> _toggleActive(
    BuildContext context,
    WidgetRef ref,
    MedicationEntity med,
  ) async {
    await _setActive(ref, med, isActive: !med.isActive);
    if (!context.mounted) return;
    showMessage(
      context,
      med.isActive
          ? '${med.name} : rappels en pause.'
          : '${med.name} : rappels repris.',
      onUndo: () => _setActive(ref, med, isActive: med.isActive),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    MedicationEntity med,
  ) async {
    final confirmed = await confirmDestructive(
      context,
      title: 'Supprimer ce médicament ?',
      message:
          '« ${med.name} » et son historique de prises seront effacés définitivement. '
          'Pour arrêter seulement les rappels, choisissez « Mettre en pause ».',
      confirmLabel: 'Supprimer',
    );
    if (!confirmed) return;
    final repo = await ref.read(medicationRepositoryProvider.future);
    await repo.deleteMedication(med.id);
    await _syncReminders(ref);
  }

  Future<void> _showMore(
    BuildContext context,
    WidgetRef ref,
    MedicationEntity med,
  ) async {
    final error = Theme.of(context).colorScheme.error;
    final action = await showAppSheet<VoidCallback>(
      context,
      title: med.name,
      children: (ctx) => [
        ListTile(
          leading: const Icon(Icons.history),
          title: const Text('Voir l\'historique'),
          onTap: () => Navigator.of(ctx).pop(
            () => context.push('/medications/history?medicationId=${med.id}'),
          ),
        ),
        ListTile(
          leading: Icon(
            med.isActive
                ? Icons.pause_circle_outline
                : Icons.play_circle_outline,
          ),
          title: Text(
            med.isActive ? 'Mettre en pause' : 'Reprendre les rappels',
          ),
          onTap: () =>
              Navigator.of(ctx).pop(() => _toggleActive(context, ref, med)),
        ),
        const Divider(),
        ListTile(
          leading: Icon(Icons.delete_outline, color: error),
          title: Text('Supprimer', style: TextStyle(color: error)),
          onTap: () =>
              Navigator.of(ctx).pop(() => _confirmDelete(context, ref, med)),
        ),
      ],
    );
    if (context.mounted) action?.call();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medsAsync = ref.watch(medicationsListProvider);
    final hasMeds = medsAsync.value?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Médicaments'),
        actions: [
          IconButton(
            tooltip: 'Historique des prises',
            onPressed: () => context.push('/medications/history'),
            icon: const Icon(Icons.history),
          ),
          const SizedBox(width: 4),
        ],
      ),
      // Liste vide : le bouton est déjà au centre de l'écran.
      floatingActionButton: hasMeds
          ? FloatingActionButton.extended(
              heroTag: 'fab_medications',
              onPressed: () => context.push('/medications/new'),
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un médicament'),
            )
          : null,
      body: PageList(
        bottomPadding: hasMeds ? 104 : 24,
        children: [
          ...medsAsync.when(
            loading: () => const [AppLoadingView()],
            error: (_, _) => [
              AppErrorView(
                message: 'Impossible de charger vos médicaments.',
                onRetry: () => ref.invalidate(medicationsListProvider),
              ),
            ],
            data: (meds) => meds.isEmpty
                ? [
                    AppEmptyView(
                      icon: Icons.medication_outlined,
                      title: 'Aucun médicament enregistré',
                      subtitle: 'Ajoutez vos traitements pour recevoir vos rappels, même sans internet.',
                      actionLabel: 'Ajouter un médicament',
                      onAction: () => context.push('/medications/new'),
                    ),
                  ]
                : [
                    for (final med in meds) ...[
                      _MedicationCard(
                        med: med,
                        onEdit: () =>
                            context.push('/medications/edit/${med.id}'),
                        onMore: () => _showMore(context, ref, med),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
          ),
          const SectionTitle('Vérifier mes rappels'),
          TileGroup(
            children: [
              ListTile(
                leading: const Icon(Icons.notifications_active_outlined),
                title: const Text('Envoyer un rappel de test'),
                onTap: () => _sendTestNotification(context, ref),
              ),
              ListTile(
                leading: const Icon(Icons.battery_saver_outlined),
                title: const Text('Mes rappels n\'arrivent pas'),
                subtitle: const Text('Régler l\'économie de batterie'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/battery-guide'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MedicationCard extends StatelessWidget {
  const _MedicationCard({
    required this.med,
    required this.onEdit,
    required this.onMore,
  });

  final MedicationEntity med;
  final VoidCallback onEdit;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final fmt = DateFormat('d MMM yyyy', 'fr_FR');
    final muted = text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant);
    final period = med.endDate == null
        ? 'Depuis le ${fmt.format(med.startDate)}'
        : 'Du ${fmt.format(med.startDate)} au ${fmt.format(med.endDate!)}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(med.name, style: text.titleLarge),
            Text(
              '${med.dosageText} · ${med.form.labelFr}',
              style: text.bodyLarge,
            ),
            if (!med.isActive) ...[
              const SizedBox(height: 8),
              const StatusBadge(
                tone: Tone.attention,
                icon: Icons.pause_circle_outline,
                label: 'Rappels en pause',
              ),
            ],
            const SizedBox(height: 10),
            for (final s in med.schedules)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Wrap(
                  spacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      s.formattedTime,
                      style: text.titleMedium?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(s.recurrenceSummaryFr, style: text.bodyMedium),
                  ],
                ),
              ),
            if (med.instructions != null) ...[
              const SizedBox(height: 4),
              Text(med.instructions!, style: text.bodyMedium),
            ],
            const SizedBox(height: 4),
            Text(period, style: muted),
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              children: [
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Modifier'),
                ),
                TextButton.icon(
                  onPressed: onMore,
                  icon: const Icon(Icons.more_horiz),
                  label: const Text('Autres actions'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
