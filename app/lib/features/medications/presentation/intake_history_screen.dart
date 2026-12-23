import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';
import 'package:sante_faso/features/medications/presentation/medication_providers.dart';

class IntakeHistoryScreen extends ConsumerWidget {
  const IntakeHistoryScreen({super.key, this.medicationId});

  final String? medicationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(intakeHistoryProvider(medicationId));
    final fmt = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Historique des prises')),
      body: historyAsync.when(
        loading: () => const AppLoadingView(),
        error: (_, _) => AppErrorView(
          message: 'Impossible de charger l\'historique des prises.',
          onRetry: () => ref.invalidate(intakeHistoryProvider(medicationId)),
        ),
        data: (logs) {
          if (logs.isEmpty) {
            return const AppEmptyView(
              icon: Icons.history,
              title: 'Aucun historique pour l\'instant',
              subtitle:
                  'Vos prises validées, reportées ou oubliées apparaîtront ici.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: logs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final log = logs[index];
              final statusColor = switch (log.status) {
                IntakeStatus.taken => scheme.primary,
                IntakeStatus.missed => scheme.error,
                IntakeStatus.snoozed => scheme.secondary,
                _ => scheme.onSurfaceVariant,
              };

              return Card(
                child: ListTile(
                  leading: Icon(
                    switch (log.status) {
                      IntakeStatus.taken => Icons.check_circle,
                      IntakeStatus.missed => Icons.warning_amber,
                      IntakeStatus.snoozed => Icons.snooze,
                      IntakeStatus.skipped => Icons.block,
                      IntakeStatus.pending => Icons.schedule,
                    },
                    color: statusColor,
                  ),
                  title: Text('${log.medicationName} (${log.dosageText})'),
                  subtitle: Text(
                    'Prévu : ${fmt.format(log.scheduledAt)}'
                    '${log.actionAt != null ? '\nRéponse : ${fmt.format(log.actionAt!)}' : ''}',
                  ),
                  trailing: Text(
                    log.status.labelFr,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
