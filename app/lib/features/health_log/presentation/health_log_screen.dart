import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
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
    final confirmed = await confirmDestructive(
      context,
      title: 'Supprimer cette mesure ?',
      message:
          '« ${m.type.labelFr} » du ${DateFormat('d MMMM à HH:mm', 'fr_FR').format(m.measuredAt)} '
          'sera retirée de votre carnet.',
      confirmLabel: 'Supprimer',
    );
    if (!confirmed) return;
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
    final hasItems = itemsAsync.value?.isNotEmpty ?? false;

    void addMeasurement() => context.push(
      _selectedType == null
          ? '/health-log/new'
          : '/health-log/new?type=${_selectedType!.code}',
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Carnet de suivi')),
      floatingActionButton: hasItems
          ? FloatingActionButton.extended(
              heroTag: 'fab_health_log',
              onPressed: addMeasurement,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter une mesure'),
            )
          : null,
      body: PageList(
        bottomPadding: hasItems ? 104 : 24,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              ChoiceChip(
                selected: _selectedType == null,
                label: const Text('Tout'),
                onSelected: (_) => setState(() => _selectedType = null),
              ),
              for (final t in HealthMeasurementType.values)
                ChoiceChip(
                  selected: _selectedType == t,
                  label: Text(t.labelFr),
                  onSelected: (_) => setState(() => _selectedType = t),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Période', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final days in const [7, 30, 90])
                ChoiceChip(
                  selected: _rangeDays == days,
                  label: Text('$days jours'),
                  onSelected: (_) => setState(() => _rangeDays = days),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ...itemsAsync.when(
            loading: () => const [AppLoadingView()],
            error: (_, _) => [
              AppErrorView(
                message: 'Impossible de charger votre carnet de suivi.',
                onRetry: () =>
                    ref.invalidate(healthMeasurementsProvider(filter)),
              ),
            ],
            data: (items) => items.isEmpty
                ? [
                    AppEmptyView(
                      icon: Icons.monitor_heart_outlined,
                      title: 'Aucune mesure sur cette période',
                      subtitle: 'Notez votre tension, votre glycémie ou un symptôme, puis montrez le carnet à votre médecin ou au CSPS.',
                      actionLabel: 'Ajouter une mesure',
                      onAction: addMeasurement,
                    ),
                  ]
                : _buildEntries(items, displayUnit),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildEntries(
    List<HealthMeasurementEntity> items,
    GlucoseDisplayUnit displayUnit,
  ) {
    final chartItems = _buildChartItems(items);
    final text = Theme.of(context).textTheme;
    final fmt = DateFormat('EEE d MMM à HH:mm', 'fr_FR');
    return [
      if (chartItems.isNotEmpty)
        _HealthTrendCard(
          type: _selectedType ?? chartItems.first.type,
          items: chartItems,
          glucoseUnit: displayUnit,
          rangeDays: _rangeDays,
        ),
      const SizedBox(height: 12),
      const MedicalDisclaimerBanner(
        message:
            'Le carnet enregistre vos chiffres sans les interpréter. '
            'Montrez-le à votre médecin, votre pharmacien ou au CSPS.',
      ),
      SectionTitle('Historique (${items.length})'),
      TileGroup(
        children: [
          for (final m in items)
            ListTile(
              leading: Icon(switch (m.type) {
                HealthMeasurementType.bloodPressure => Icons.favorite_outline,
                HealthMeasurementType.bloodGlucose => Icons.water_drop_outlined,
                HealthMeasurementType.symptom => Icons.healing_outlined,
              }),
              title: Text(
                m.primaryDisplayValue(displayUnit),
                style: text.titleMedium,
              ),
              subtitle: Text(
                '${m.type.labelFr}, ${fmt.format(m.measuredAt)}'
                '${m.note != null ? '\n${m.note}' : ''}',
              ),
              trailing: IconButton(
                tooltip: 'Supprimer cette mesure',
                onPressed: () => _confirmDelete(m),
                icon: const Icon(Icons.delete_outline),
              ),
            ),
        ],
      ),
    ];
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
    final text = Theme.of(context).textTheme;

    // La seconde série se distingue par un trait pointillé et des points
    // carrés, pas seulement par sa couleur.
    LineChartBarData? series(
      double? Function(HealthMeasurementEntity) valueOf, {
      bool secondary = false,
    }) {
      final color = secondary ? scheme.secondary : scheme.primary;
      final spots = [
        for (var i = 0; i < items.length; i++)
          if (valueOf(items[i]) case final value?) FlSpot(i.toDouble(), value),
      ];
      if (spots.isEmpty) return null;
      return LineChartBarData(
        spots: spots,
        color: color,
        barWidth: 3,
        dashArray: secondary ? const [8, 5] : null,
        dotData: FlDotData(
          getDotPainter: (_, _, _, _) => secondary
              ? FlDotSquarePainter(size: 9, color: color, strokeWidth: 0)
              : FlDotCirclePainter(radius: 5, color: color, strokeWidth: 0),
        ),
      );
    }

    final lines = switch (type) {
      HealthMeasurementType.bloodPressure => [
        ?series((m) => m.systolicMmhg?.toDouble()),
        ?series((m) => m.diastolicMmhg?.toDouble(), secondary: true),
      ],
      HealthMeasurementType.bloodGlucose => [
        ?series(
          (m) => m.glucoseMgDl == null
              ? null
              : glucoseUnit.fromMgDl(m.glucoseMgDl!),
        ),
      ],
      HealthMeasurementType.symptom => [
        ?series((m) => m.symptomSeverity?.toDouble()),
      ],
    };

    if (lines.isEmpty) return const SizedBox.shrink();
    final values = [for (final line in lines) ...line.spots.map((s) => s.y)];
    final (:min, :max, :step) = type == HealthMeasurementType.symptom
        ? (min: 0.0, max: 5.0, step: 1.0)
        : roundAxis(values);
    // Trois dates au plus : début, milieu et fin de période.
    final labelled = {0, (items.length - 1) ~/ 2, items.length - 1};

    final title = switch (type) {
      HealthMeasurementType.bloodPressure => 'Tension (mmHg)',
      HealthMeasurementType.bloodGlucose => 'Glycémie (${glucoseUnit.symbol})',
      HealthMeasurementType.symptom => 'Gravité des symptômes (1 à 5)',
    };
    final last = items.last;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dernière mesure', style: text.bodyMedium),
            Text(switch (type) {
              HealthMeasurementType.bloodPressure =>
                '${last.systolicMmhg}/${last.diastolicMmhg}',
              HealthMeasurementType.bloodGlucose =>
                last.glucoseMgDl == null
                    ? '-'
                    : glucoseUnit.formatFromMgDl(last.glucoseMgDl!),
              HealthMeasurementType.symptom => '${last.symptomSeverity}/5',
            }, style: text.displaySmall),
            const SizedBox(height: 12),
            Text('$title, $rangeDays derniers jours', style: text.titleSmall),
            if (type == HealthMeasurementType.bloodPressure) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 16,
                children: [
                  _LegendEntry(
                    icon: Icons.circle,
                    color: scheme.primary,
                    label: 'Systolique',
                  ),
                  _LegendEntry(
                    icon: Icons.square,
                    color: scheme.secondary,
                    label: 'Diastolique (pointillé)',
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            // Les valeurs sont lues dans l'historique, pas dans le dessin.
            ExcludeSemantics(
              child: SizedBox(
                height: 200,
                child: LineChart(
                  LineChartData(
                    lineBarsData: lines,
                    minY: min,
                    maxY: max,
                    gridData: FlGridData(
                      drawVerticalLine: false,
                      horizontalInterval: step,
                      getDrawingHorizontalLine: (_) =>
                          FlLine(color: scheme.outlineVariant, strokeWidth: 1),
                    ),
                    borderData: FlBorderData(show: false),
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
                          interval: 1,
                          reservedSize: 28,
                          getTitlesWidget: (value, meta) {
                            final idx = value.round();
                            if (idx != value || !labelled.contains(idx)) {
                              return const SizedBox.shrink();
                            }
                            return SideTitleWidget(
                              meta: meta,
                              fitInside: SideTitleFitInsideData.fromTitleMeta(
                                meta,
                                distanceFromEdge: 0,
                              ),
                              child: Text(
                                DateFormat('dd/MM')
                                    .format(items[idx].measuredAt),
                                style: text.bodySmall?.copyWith(fontSize: 13),
                                textScaler: TextScaler.noScaling,
                              ),
                            );
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 44,
                          interval: step,
                          getTitlesWidget: (value, meta) => SideTitleWidget(
                            meta: meta,
                            child: Text(
                              meta.formattedValue.replaceAll('.', ','),
                              style: text.bodySmall?.copyWith(fontSize: 13),
                              textScaler: TextScaler.noScaling,
                            ),
                          ),
                        ),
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

/// Bornes et pas « ronds » pour l'axe vertical : 80, 100, 120 plutôt que 82, 145.
({double min, double max, double step}) roundAxis(List<double> values) {
  final low = values.reduce(math.min);
  final high = values.reduce(math.max);
  final span = high - low;
  const steps = [0.1, 0.2, 0.5, 1.0, 2.0, 5.0, 10.0, 20.0, 50.0, 100.0];
  final step = steps.firstWhere((s) => span / s <= 4, orElse: () => 200);
  final min = ((low / step).floor() * step).toDouble();
  var max = ((high / step).ceil() * step).toDouble();
  if (max <= min) max = min + step;
  return (min: min, max: max, step: step);
}

class _LegendEntry extends StatelessWidget {
  const _LegendEntry({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Icon(icon, size: 14, color: color),
        ),
        TextSpan(text: ' $label'),
      ],
    ),
    style: Theme.of(context).textTheme.bodyMedium,
  );
}
