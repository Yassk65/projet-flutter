import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
import 'package:sante_faso/features/medications/presentation/intake_widgets.dart';
import 'package:sante_faso/features/medications/presentation/medication_providers.dart';

class IntakeHistoryScreen extends ConsumerWidget {
  const IntakeHistoryScreen({super.key, this.medicationId});

  final String? medicationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(intakeHistoryProvider(medicationId));
    final day = DateFormat('EEEE d MMMM', 'fr_FR');
    final text = Theme.of(context).textTheme;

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
              subtitle: 'Vos prises validées, reportées ou oubliées apparaîtront ici.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            itemCount: logs.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (context, index) {
              final log = logs[index];
              final (tone, icon) = intakeLook(log.status);
              final newDay =
                  index == 0 ||
                  !DateUtils.isSameDay(
                    logs[index - 1].scheduledAt,
                    log.scheduledAt,
                  );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (newDay) SectionTitle(day.format(log.scheduledAt)),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: MergeSemantics(
                      child: SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 12,
                          runSpacing: 6,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${formatTime(log.scheduledAt)}  ${log.medicationName}',
                                  style: text.titleSmall,
                                ),
                                Text(
                                  log.actionAt == null
                                      ? log.dosageText
                                      : '${log.dosageText}, réponse à ${formatTime(log.actionAt!)}',
                                  style: text.bodyMedium,
                                ),
                              ],
                            ),
                            StatusBadge(
                              tone: tone,
                              icon: icon,
                              label: log.status.labelFr,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
