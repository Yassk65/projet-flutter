import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/providers/core_providers.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';
import 'package:sante_faso/features/medications/presentation/medication_providers.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  Future<void> _reconcile() async {
    final profile = ref.read(primaryProfileProvider).value;
    if (profile == null) return;
    final repo = await ref.read(medicationRepositoryProvider.future);
    await repo.reconcileAndSyncReminders(
      profileId: profile.id,
      missedDelayMinutes: profile.missedDelayMinutes,
    );
    ref.invalidate(notificationPermissionStatusProvider);
  }

  Future<void> _markTaken(IntakeLogEntity intake) async {
    final repo = await ref.read(medicationRepositoryProvider.future);
    await repo.markIntakeTaken(intake.id);
    await _reconcile();
  }

  Future<void> _markSkipped(IntakeLogEntity intake) async {
    final repo = await ref.read(medicationRepositoryProvider.future);
    await repo.markIntakeSkipped(intake.id);
    await _reconcile();
  }

  Future<void> _snooze(IntakeLogEntity intake, int minutes) async {
    final repo = await ref.read(medicationRepositoryProvider.future);
    await repo.snoozeIntake(intake.id, minutes: minutes);
    await _reconcile();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Rappel reporté de $minutes minutes.')),
    );
  }

  Future<void> _showSnoozeSheet(IntakeLogEntity intake) async {
    final minutes = await showModalBottomSheet<int>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Reporter la prise',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Choisissez dans combien de temps vous souhaitez être rappelé.',
                style: Theme.of(ctx).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              for (final m in const [10, 30, 60]) ...[
                FilledButton.tonalIcon(
                  onPressed: () => Navigator.of(ctx).pop(m),
                  icon: const Icon(Icons.snooze),
                  label: Text('Reporter de $m minutes'),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );
    if (minutes != null) {
      await _snooze(intake, minutes);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(primaryProfileProvider).value;
    final intakesAsync = ref.watch(todayIntakesProvider);
    final notifPermsAsync = ref.watch(notificationPermissionStatusProvider);
    final dateLabel = DateFormat('EEEE d MMMM', 'fr_FR').format(DateTime.now());
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Aujourd'hui"),
            Text(
              dateLabel,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Actualiser les rappels',
            onPressed: _reconcile,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _reconcile,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (profile != null) ...[
              Text(
                'Bonjour ${profile.displayName}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
            ],

            // Alerte si les rappels ou alarmes exactes sont bloqués
            notifPermsAsync.when(
              data: (perm) {
                if (perm.isFullyOperational) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Card(
                    color: scheme.errorContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.notifications_off_outlined,
                                color: scheme.onErrorContainer,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  !perm.notificationsEnabled
                                      ? 'Rappels bloqués sur ce téléphone'
                                      : 'Alarmes exactes non autorisées',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        color: scheme.onErrorContainer,
                                      ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Activez les notifications et vérifiez l\'économie de batterie pour recevoir vos rappels à l\'heure.',
                            style: TextStyle(color: scheme.onErrorContainer),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              FilledButton.icon(
                                onPressed: () async {
                                  await ref
                                      .read(notificationServiceProvider)
                                      .requestPermissions();
                                  await _reconcile();
                                },
                                icon: const Icon(Icons.notifications_active),
                                label: const Text('Autoriser'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => context.push('/battery-guide'),
                                icon: const Icon(Icons.battery_saver),
                                label: const Text('Aide batterie'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
            ),

            // Bouton principal : Scanner une ordonnance
            FilledButton.icon(
              onPressed: () => context.push('/scan'),
              icon: const Icon(Icons.document_scanner_outlined),
              label: const Text('Scanner une ordonnance'),
            ),
            const SizedBox(height: 18),

            // Prises du jour
            intakesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: AppLoadingView(message: 'Calcul des prises du jour…'),
              ),
              error: (_, _) => AppErrorView(
                message: 'Impossible de charger les prises du jour.',
                onRetry: () => ref.invalidate(todayIntakesProvider),
              ),
              data: (intakes) {
                if (intakes.isEmpty) {
                  return AppEmptyView(
                    icon: Icons.medication_outlined,
                    title: 'Aucune prise prévue aujourd\'hui',
                    subtitle:
                        'Ajoutez un médicament dans l\'onglet Médicaments ou scannez une ordonnance.',
                    actionLabel: 'Ajouter un médicament',
                    actionIcon: Icons.add,
                    onAction: () => context.push('/medications/new'),
                  );
                }

                final takenCount = intakes
                    .where((i) => i.status == IntakeStatus.taken)
                    .length;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Prises du jour ($takenCount/${intakes.length})',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          TextButton.icon(
                            onPressed: () => context.push('/medications/history'),
                            icon: const Icon(Icons.history),
                            label: const Text('Historique'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final intake in intakes) ...[
                      _IntakeCard(
                        intake: intake,
                        onTaken: () => _markTaken(intake),
                        onSnooze: () => _showSnoozeSheet(intake),
                        onSkipped: () => _markSkipped(intake),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _IntakeCard extends StatelessWidget {
  const _IntakeCard({
    required this.intake,
    required this.onTaken,
    required this.onSnooze,
    required this.onSkipped,
  });

  final IntakeLogEntity intake;
  final VoidCallback onTaken;
  final VoidCallback onSnooze;
  final VoidCallback onSkipped;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final timeStr = DateFormat('HH:mm').format(intake.scheduledAt);
    final snoozeStr = intake.snoozedUntil == null
        ? null
        : DateFormat('HH:mm').format(intake.snoozedUntil!);

    final (badgeBg, badgeFg, icon) = switch (intake.status) {
      IntakeStatus.taken => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        Icons.check_circle,
      ),
      IntakeStatus.snoozed => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
        Icons.snooze,
      ),
      IntakeStatus.missed => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        Icons.warning_amber,
      ),
      IntakeStatus.skipped => (
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
        Icons.block,
      ),
      IntakeStatus.pending => (
        scheme.surfaceContainerHighest,
        scheme.onSurface,
        Icons.schedule,
      ),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  timeStr,
                  style: text.titleLarge?.copyWith(color: scheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(intake.medicationName, style: text.titleMedium),
                      Text(
                        '${intake.dosageText} • Quantité : ${intake.doseQuantityText}',
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 16, color: badgeFg),
                      const SizedBox(width: 4),
                      Text(
                        intake.status.labelFr,
                        style: TextStyle(
                          color: badgeFg,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (intake.status == IntakeStatus.snoozed && snoozeStr != null) ...[
              const SizedBox(height: 8),
              Text(
                'Nouveau rappel prévu à $snoozeStr.',
                style: text.bodyMedium?.copyWith(color: scheme.secondary),
              ),
            ],
            if (intake.status == IntakeStatus.missed) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Prise marquée oubliée. Ne doublez jamais la dose suivante sans l\'avis d\'un médecin ou d\'un pharmacien.',
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            if (intake.status == IntakeStatus.pending ||
                intake.status == IntakeStatus.snoozed) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: onTaken,
                    icon: const Icon(Icons.check),
                    label: const Text('Pris'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onSnooze,
                    icon: const Icon(Icons.snooze),
                    label: const Text('Reporter'),
                  ),
                  TextButton.icon(
                    onPressed: onSkipped,
                    icon: const Icon(Icons.close),
                    label: const Text('Non pris'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
