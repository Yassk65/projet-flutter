import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/features/health_log/domain/health_log_entities.dart';
import 'package:sante_faso/features/health_log/presentation/health_log_providers.dart';
import 'package:sante_faso/features/profile/domain/patient_profile.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';

class HealthLogScreen extends ConsumerStatefulWidget {
  const HealthLogScreen({super.key});

  @override
  ConsumerState<HealthLogScreen> createState() => _HealthLogScreenState();
}

class _HealthLogScreenState extends ConsumerState<HealthLogScreen> {
  HealthMeasurementType? _selectedType;
  int _rangeDays = 30;

  Future<void> _confirmDelete(HealthMeasurementEntity m) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer cette entrée ?'),
        content: const Text('Cette mesure sera retirée de votre carnet local.'),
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
    if (ok != true) return;
    final repo = await ref.read(healthLogRepositoryProvider.future);
    await repo.deleteMeasurement(m.id);
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(primaryProfileProvider).value;
    final displayUnit =
        profile?.preferredGlucoseUnit ?? GlucoseDisplayUnit.gPerL;
    final filter = HealthLogFilter(type: _selectedType, rangeDays: _rangeDays);
    final itemsAsync = ref.watch(healthMeasurementsProvider(filter));
    final fmt = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');

    return Scaffold(
      appBar: AppBar(title: const Text('Carnet de suivi')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_health_log',
        onPressed: () => context.push(
          _selectedType == null
              ? '/health-log/new'
              : '/health-log/new?type=${_selectedType!.code}',
        ),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        selected: _selectedType == null,
                        label: const Text('Tout'),
                        onSelected: (_) => setState(() => _selectedType = null),
                      ),
                      const SizedBox(width: 8),
                      for (final t in HealthMeasurementType.values) ...[
                        ChoiceChip(
                          selected: _selectedType == t,
                          label: Text(t.labelFr),
                          onSelected: (_) => setState(() => _selectedType = t),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 7, label: Text('7 jours')),
                    ButtonSegment(value: 30, label: Text('30 jours')),
                    ButtonSegment(value: 90, label: Text('90 jours')),
                  ],
                  selected: {_rangeDays},
                  onSelectionChanged: (s) =>
                      setState(() => _rangeDays = s.first),
                ),
              ],
            ),
          ),
          Expanded(
            child: itemsAsync.when(
              loading: () => const AppLoadingView(),
              error: (_, _) => AppErrorView(
                message: 'Impossible de charger votre carnet de suivi.',
                onRetry: () => ref.invalidate(healthMeasurementsProvider(filter)),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return AppEmptyView(
                    icon: Icons.monitor_heart_outlined,
                    title: 'Aucune mesure sur cette période',
                    subtitle:
                        'Notez votre tension, votre glycémie ou vos symptômes hors ligne pour les montrer à votre médecin ou au CSPS.',
                    actionLabel: 'Ajouter une mesure',
                    actionIcon: Icons.add,
                    onAction: () => context.push('/health-log/new'),
                  );
                }

                final chartItems = _buildChartItems(items);

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: [
                    const MedicalDisclaimerBanner(
                      compact: true,
                      message:
                          'Ce carnet enregistre vos chiffres sans les interpréter. '
                          'Montrez votre historique à votre médecin, pharmacien ou CSPS.',
                    ),
                    const SizedBox(height: 14),
                    if (chartItems.isNotEmpty) ...[
                      _HealthTrendCard(
                        type: _selectedType ??
                            (chartItems.first.type),
                        items: chartItems,
                        glucoseUnit: displayUnit,
                        rangeDays: _rangeDays,
                      ),
                      const SizedBox(height: 16),
                    ],
                    Text(
                      'Historique (${items.length})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    for (final m in items) ...[
                      Card(
                        child: ListTile(
                          leading: Icon(
                            switch (m.type) {
                              HealthMeasurementType.bloodPressure =>
                                Icons.favorite_outline,
                              HealthMeasurementType.bloodGlucose =>
                                Icons.water_drop_outlined,
                              HealthMeasurementType.symptom =>
                                Icons.healing_outlined,
                            },
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: Text(
                            m.primaryDisplayValue(displayUnit),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          subtitle: Text(
                            '${m.type.labelFr} • ${fmt.format(m.measuredAt)}'
                            '${m.note != null ? '\n${m.note}' : ''}',
                          ),
                          trailing: IconButton(
                            tooltip: 'Supprimer',
                            onPressed: () => _confirmDelete(m),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<HealthMeasurementEntity> _buildChartItems(
    List<HealthMeasurementEntity> items,
  ) {
    final targetType =
        _selectedType ??
        (items.any((i) => i.type == HealthMeasurementType.bloodPressure)
            ? HealthMeasurementType.bloodPressure
            : items.first.type);
    final filtered = items.where((i) => i.type == targetType).toList()
      ..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));
    return filtered;
  }
}

class _HealthTrendCard extends StatelessWidget {
  const _HealthTrendCard({
    required this.type,
    required this.items,
    required this.glucoseUnit,
    required this.rangeDays,
  });

  final HealthMeasurementType type;
  final List<HealthMeasurementEntity> items;
  final GlucoseDisplayUnit glucoseUnit;
  final int rangeDays;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final lines = <LineChartBarData>[];

    if (type == HealthMeasurementType.bloodPressure) {
      final sysSpots = <FlSpot>[];
      final diaSpots = <FlSpot>[];
      for (var i = 0; i < items.length; i++) {
        final m = items[i];
        if (m.systolicMmhg != null) {
          sysSpots.add(FlSpot(i.toDouble(), m.systolicMmhg!.toDouble()));
        }
        if (m.diastolicMmhg != null) {
          diaSpots.add(FlSpot(i.toDouble(), m.diastolicMmhg!.toDouble()));
        }
      }
      if (sysSpots.isNotEmpty) {
        lines.add(
          LineChartBarData(
            spots: sysSpots,
            isCurved: false,
            color: scheme.primary,
            barWidth: 3,
            dotData: const FlDotData(show: true),
          ),
        );
      }
      if (diaSpots.isNotEmpty) {
        lines.add(
          LineChartBarData(
            spots: diaSpots,
            isCurved: false,
            color: scheme.secondary,
            barWidth: 3,
            dotData: const FlDotData(show: true),
          ),
        );
      }
    } else if (type == HealthMeasurementType.bloodGlucose) {
      final spots = <FlSpot>[];
      for (var i = 0; i < items.length; i++) {
        final mgDl = items[i].glucoseMgDl;
        if (mgDl != null) {
          spots.add(FlSpot(i.toDouble(), glucoseUnit.fromMgDl(mgDl)));
        }
      }
      if (spots.isNotEmpty) {
        lines.add(
          LineChartBarData(
            spots: spots,
            isCurved: false,
            color: scheme.primary,
            barWidth: 3,
            dotData: const FlDotData(show: true),
          ),
        );
      }
    } else {
      final spots = <FlSpot>[];
      for (var i = 0; i < items.length; i++) {
        final sev = items[i].symptomSeverity;
        if (sev != null) {
          spots.add(FlSpot(i.toDouble(), sev.toDouble()));
        }
      }
      if (spots.isNotEmpty) {
        lines.add(
          LineChartBarData(
            spots: spots,
            isCurved: false,
            color: scheme.secondary,
            barWidth: 3,
            dotData: const FlDotData(show: true),
          ),
        );
      }
    }

    if (lines.isEmpty) return const SizedBox.shrink();

    final title = switch (type) {
      HealthMeasurementType.bloodPressure =>
        'Tension artérielle (mmHg) — $rangeDays j',
      HealthMeasurementType.bloodGlucose =>
        'Glycémie (${glucoseUnit.symbol}) — $rangeDays j',
      HealthMeasurementType.symptom => 'Gravité des symptômes (1–5) — $rangeDays j',
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            if (type == HealthMeasurementType.bloodPressure) ...[
              const SizedBox(height: 6),
              Text(
                'Vert : systolique • Orange : diastolique',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              height: 190,
              child: LineChart(
                LineChartData(
                  lineBarsData: lines,
                  minY: type == HealthMeasurementType.symptom ? 0 : null,
                  maxY: type == HealthMeasurementType.symptom ? 5.5 : null,
                  gridData: const FlGridData(show: true),
                  borderData: FlBorderData(
                    show: true,
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: (items.length / 4).clamp(1, 100),
                        getTitlesWidget: (value, meta) {
                          final idx = value.round();
                          if (idx < 0 || idx >= items.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              DateFormat('dd/MM').format(items[idx].measuredAt),
                              style: const TextStyle(fontSize: 11),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 44,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
