import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/providers/core_providers.dart';
import 'package:sante_faso/core/theme/app_theme.dart';
import 'package:sante_faso/core/widgets/scene.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/core/widgets/sky.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';
import 'package:sante_faso/features/medications/presentation/intake_widgets.dart';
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
      leading: MedicationArt(med.form, size: 56),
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
    final active = medsAsync.value?.where((m) => m.isActive).length ?? 0;
    final hasMeds = medsAsync.value?.isNotEmpty ?? false;

    return SkyPage(
      header: SkyHeader(
        title: 'Médicaments',
        subtitle: active == 0
            ? 'Vos traitements, au même endroit.'
            : '$active traitement${active > 1 ? 's' : ''} en cours',
        scene: Scenes.medicaments,
        actions: [
          SkyIconButton(
            tooltip: 'Historique des prises',
            icon: Icons.history,
            onPressed: () => context.push('/medications/history'),
          ),
        ],
        // Liste vide : le bouton est déjà dans le message.
        panel: hasMeds
            ? PrimaryButton(
                label: 'Ajouter un médicament',
                icon: Icons.add,
                onPressed: () => context.push('/medications/new'),
              )
            : null,
      ),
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
                      onEdit: () => context.push('/medications/edit/${med.id}'),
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
              leading: const IconBadge(
                Icons.notifications_active_outlined,
                Hue.sun,
              ),
              title: const Text('Envoyer un rappel de test'),
              onTap: () => _sendTestNotification(context, ref),
            ),
            ListTile(
              leading: const IconBadge(Icons.battery_saver_outlined, Hue.mint),
              title: const Text('Mes rappels n\'arrivent pas'),
              subtitle: const Text('Régler l\'économie de batterie'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/battery-guide'),
            ),
          ],
        ),
      ],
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

  static final _tight = OutlinedButton.styleFrom(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    iconSize: 24,
  );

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
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (!hasLargeText(context)) ...[
                  MedicationTile(med.form, size: 76),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(med.name, style: text.titleLarge),
                      Text(
                        '${med.dosageText} · ${med.form.labelFr}',
                        style: muted,
                      ),
                    ],
                  ),
                ),
              ],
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
                padding: const EdgeInsets.only(bottom: 8),
                child: Wrap(
                  spacing: 14,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        s.formattedTime,
                        style: text.titleLarge?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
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
            Text(
              period,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            ButtonPair(
              first: OutlinedButton.icon(
                style: _tight,
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Modifier'),
              ),
              second: OutlinedButton.icon(
                style: _tight,
                onPressed: onMore,
                icon: const Icon(Icons.more_horiz),
                label: const Text('Autres actions'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
