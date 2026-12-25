import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/theme/app_theme.dart';
import 'package:sante_faso/core/widgets/scene.dart';
import 'package:sante_faso/core/widgets/sky.dart';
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
    final items = itemsAsync.value ?? const <HealthMeasurementEntity>[];
    final chartItems = items.isEmpty
        ? const <HealthMeasurementEntity>[]
        : _buildChartItems(items);

    void addMeasurement() => context.push(
      _selectedType == null
          ? '/health-log/new'
          : '/health-log/new?type=${_selectedType!.code}',
    );

    final filters = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoicePill(
          selected: _selectedType == null,
          label: 'Tout',
          onSelected: (_) => setState(() => _selectedType = null),
        ),
        for (final t in HealthMeasurementType.values)
          ChoicePill(
            selected: _selectedType == t,
            label: t.labelFr,
            onSelected: (_) => setState(() => _selectedType = t),
          ),
      ],
    );
    final period = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Période', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final days in const [7, 30, 90])
              ChoicePill(
                selected: _rangeDays == days,
                label: '$days jours',
                onSelected: (_) => setState(() => _rangeDays = days),
              ),
          ],
        ),
      ],
    );

    return SkyPage(
      header: SkyHeader(
        title: 'Carnet de suivi',
        subtitle: 'Prêt pour votre prochaine consultation.',
        scene: Scenes.soignante,
        panel: Panel(
          raised: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              filters,
              if (chartItems.isNotEmpty) ...[
                const SizedBox(height: 18),
                _LastMeasurement(
                  measurement: chartItems.last,
                  glucoseUnit: displayUnit,
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'Ajouter une mesure',
                  icon: Icons.add,
                  onPressed: addMeasurement,
                ),
              ],
            ],
          ),
        ),
      ),
      children: [
        if (chartItems.isNotEmpty) ...[
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HealthTrend(
                  type: chartItems.first.type,
                  items: chartItems,
                  glucoseUnit: displayUnit,
                  rangeDays: _rangeDays,
                ),
                const SizedBox(height: 14),
                period,
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        ...itemsAsync.when(
          loading: () => const [AppLoadingView()],
          error: (_, _) => [
            AppErrorView(
              message: 'Impossible de charger votre carnet de suivi.',
              onRetry: () => ref.invalidate(healthMeasurementsProvider(filter)),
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
                  const SizedBox(height: 16),
                  PageText(child: period),
                ]
              : _buildEntries(items, displayUnit),
        ),
      ],
    );
  }

  List<Widget> _buildEntries(
    List<HealthMeasurementEntity> items,
    GlucoseDisplayUnit displayUnit,
  ) {
    final fmt = DateFormat('EEE d MMM à HH:mm', 'fr_FR');
    return [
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
              contentPadding: const EdgeInsets.only(left: 16, right: 6),
              leading: switch (m.type) {
                HealthMeasurementType.bloodPressure => const IconBadge(
                  Icons.favorite_outline,
                  Hue.coral,
                ),
                HealthMeasurementType.bloodGlucose => const IconBadge(
                  Icons.water_drop_outlined,
                  Hue.sky,
                ),
                HealthMeasurementType.symptom => const IconBadge(
                  Icons.healing_outlined,
                  Hue.lilac,
                ),
              },
              title: Text(m.primaryDisplayValue(displayUnit)),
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

/// La mesure la plus récente, en grand.
class _LastMeasurement extends StatelessWidget {
  const _LastMeasurement({
    required this.measurement,
    required this.glucoseUnit,
  });

  final HealthMeasurementEntity measurement;
  final GlucoseDisplayUnit glucoseUnit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final m = measurement;
    final parts = switch (m.type) {
      HealthMeasurementType.bloodPressure => [
        '${m.systolicMmhg}/${m.diastolicMmhg}',
        'mmHg',
      ],
      HealthMeasurementType.bloodGlucose =>
        m.glucoseMgDl == null
            ? ['-']
            : glucoseUnit.formatFromMgDl(m.glucoseMgDl!).split(' '),
      HealthMeasurementType.symptom => ['${m.symptomSeverity}/5'],
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Dernière mesure', style: text.titleSmall),
        const SizedBox(height: 6),
        HeroNumber(
          parts.first,
          unit: parts.length > 1 ? parts.last : null,
          color: scheme.primary,
        ),
        const SizedBox(height: 6),
        Text(
          DateFormat('EEEE d MMMM à HH:mm', 'fr_FR').format(m.measuredAt),
          style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _HealthTrend extends StatelessWidget {
  const _HealthTrend({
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

    final second = AppTones.of(context).hues[Hue.coral]!.$2;

    // La seconde série se distingue par un trait pointillé et des points
    // carrés, pas seulement par sa couleur.
    LineChartBarData? series(
      double? Function(HealthMeasurementEntity) valueOf, {
      bool secondary = false,
    }) {
      final color = secondary ? second : scheme.primary;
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
                color: second,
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
                            DateFormat('dd/MM').format(items[idx].measuredAt),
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
