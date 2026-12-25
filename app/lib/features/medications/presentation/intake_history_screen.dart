import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/core/widgets/scene.dart';
import 'package:sante_faso/core/widgets/sky.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';
import 'package:sante_faso/features/medications/presentation/intake_widgets.dart';
import 'package:sante_faso/features/medications/presentation/medication_providers.dart';

class IntakeHistoryScreen extends ConsumerWidget {
  const IntakeHistoryScreen({super.key, this.medicationId});

  final String? medicationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(intakeHistoryProvider(medicationId));
    final day = DateFormat('EEEE d MMMM', 'fr_FR');

    return SkyPage(
      header: const SkyHeader(
        back: true,
        title: 'Historique des prises',
        scene: Scenes.medicaments,
      ),
      children: historyAsync.when(
        loading: () => const [AppLoadingView()],
        error: (_, _) => [
          AppErrorView(
            message: 'Impossible de charger l\'historique des prises.',
            onRetry: () => ref.invalidate(intakeHistoryProvider(medicationId)),
          ),
        ],
        data: (logs) {
          if (logs.isEmpty) {
            return const [
              AppEmptyView(
                icon: Icons.history,
                title: 'Aucun historique pour l\'instant',
                subtitle: 'Vos prises validées, reportées ou oubliées apparaîtront ici.',
              ),
            ];
          }
          final days = <DateTime, List<IntakeLogEntity>>{};
          for (final log in logs) {
            days
                .putIfAbsent(DateUtils.dateOnly(log.scheduledAt), () => [])
                .add(log);
          }
          return [
            for (final MapEntry(key: date, value: dayLogs) in days.entries) ...[
              SectionTitle(day.format(date)),
              TileGroup(
                indent: 16,
                children: [for (final log in dayLogs) _HistoryRow(log: log)],
              ),
            ],
          ];
        },
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.log});

  final IntakeLogEntity log;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (tone, icon) = intakeLook(log.status);
    final time = Text(formatTime(log.scheduledAt), style: text.titleLarge);
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(log.medicationName, style: text.titleSmall),
        Text(
          log.actionAt == null
              ? log.dosageText
              : '${log.dosageText}, réponse à ${formatTime(log.actionAt!)}',
          style: text.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        StatusBadge(tone: tone, icon: icon, label: log.status.labelFr),
      ],
    );
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: hasLargeText(context)
            ? SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [time, details],
                ),
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 80, child: time),
                  Expanded(child: details),
                ],
              ),
      ),
    );
  }
}
