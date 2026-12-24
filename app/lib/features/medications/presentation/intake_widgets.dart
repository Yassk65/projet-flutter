import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/theme/app_theme.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';
import 'package:sante_faso/features/medications/domain/reminder_calculator.dart';

/// « Prochaine prise : Metformine, vendredi 25 décembre à 08:00. », ou `null`
/// si aucune prise n'est prévue dans les 31 jours après aujourd'hui.
String? nextDoseSentence(List<MedicationEntity> medications, DateTime now) {
  final occurrences = ReminderCalculator.generateOccurrencesForRange(
    medications: medications,
    rangeStart: DateTime(now.year, now.month, now.day + 1),
    rangeEnd: DateTime(now.year, now.month, now.day + 31, 23, 59),
  )..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
  if (occurrences.isEmpty) return null;
  final next = occurrences.first;
  final day = DateFormat('EEEE d MMMM', 'fr_FR').format(next.scheduledAt);
  return 'Prochaine prise : ${next.medication.name}, $day à ${formatTime(next.scheduledAt)}.';
}

String formatTime(DateTime date) => DateFormat('HH:mm').format(date);

/// Vrai si la prise attend encore une réponse.
bool isOpenIntake(IntakeLogEntity intake) =>
    intake.status == IntakeStatus.pending ||
    intake.status == IntakeStatus.snoozed;

DateTime _dueAt(IntakeLogEntity intake) =>
    intake.snoozedUntil ?? intake.scheduledAt;

/// Prises en attente les plus proches (plusieurs si elles tombent en même temps).
List<IntakeLogEntity> nextIntakes(List<IntakeLogEntity> intakes) {
  final open = intakes.where(isOpenIntake).toList()
    ..sort((a, b) => _dueAt(a).compareTo(_dueAt(b)));
  if (open.isEmpty) return const [];
  final first = _dueAt(open.first);
  return open.where((i) => _dueAt(i).isAtSameMomentAs(first)).toList();
}

/// « dans 2 h 05 », « maintenant », « il y a 20 min ».
String relativeDelay(DateTime due, DateTime now) {
  final minutes = (due.difference(now).inSeconds / 60).round();
  if (minutes == 0) return 'maintenant';
  final abs = minutes.abs();
  final label = abs < 60
      ? '$abs min'
      : '${abs ~/ 60} h${abs % 60 == 0 ? '' : ' ${(abs % 60).toString().padLeft(2, '0')}'}';
  return minutes > 0 ? 'dans $label' : 'il y a $label';
}

(Tone, IconData) intakeLook(IntakeStatus status) => switch (status) {
  IntakeStatus.taken => (Tone.success, Icons.check_circle),
  IntakeStatus.snoozed => (Tone.attention, Icons.snooze),
  IntakeStatus.missed => (Tone.danger, Icons.warning_amber),
  IntakeStatus.skipped => (Tone.neutral, Icons.block),
  IntakeStatus.pending => (Tone.info, Icons.schedule),
};

/// L'information la plus importante de l'app : quoi prendre, et quand.
class NextIntakePanel extends StatelessWidget {
  const NextIntakePanel({
    super.key,
    required this.intakes,
    required this.onTaken,
    required this.onSnooze,
    required this.onSkipped,
  });

  final List<IntakeLogEntity> intakes;
  final ValueChanged<IntakeLogEntity> onTaken;
  final ValueChanged<IntakeLogEntity> onSnooze;
  final ValueChanged<IntakeLogEntity> onSkipped;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final due = _dueAt(intakes.first);
    final late = due.isBefore(now.subtract(const Duration(minutes: 1)));

    final Color ink = scheme.onPrimary;
    final outlined = OutlinedButton.styleFrom(
      foregroundColor: ink,
      side: BorderSide(color: ink, width: 1.5),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              late ? 'À prendre' : 'Prochaine prise',
              style: text.titleSmall?.copyWith(color: ink),
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 14,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              Text(
                formatTime(due),
                style: text.displaySmall?.copyWith(
                  color: ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  relativeDelay(due, now),
                  style: text.titleMedium?.copyWith(color: ink),
                ),
              ),
            ],
          ),
          for (final intake in intakes) ...[
            const SizedBox(height: 14),
            Text(
              intake.medicationName,
              style: text.titleLarge?.copyWith(color: ink),
            ),
            Text(
              '${intake.dosageText} · Quantité : ${intake.doseQuantityText}',
              style: text.bodyLarge?.copyWith(color: ink),
            ),
            if (intake.status == IntakeStatus.snoozed)
              Text(
                'Reporté, prévu à ${formatTime(intake.scheduledAt)}',
                style: text.bodyMedium?.copyWith(color: ink),
              ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: ink,
                  foregroundColor: scheme.primary,
                  minimumSize: const Size(56, 64),
                  textStyle: text.titleLarge,
                ),
                onPressed: () => onTaken(intake),
                icon: const Icon(Icons.check, size: 28),
                label: const Text('Pris'),
              ),
            ),
            const SizedBox(height: 10),
            ButtonPair(
              first: OutlinedButton(
                style: outlined,
                onPressed: () => onSkipped(intake),
                child: const Text('Non pris'),
              ),
              second: OutlinedButton(
                style: outlined,
                onPressed: () => onSnooze(intake),
                child: const Text('Reporter'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Bande du jour : une rayure par prise, comme les bandes tissées du faso
/// danfani. La forme change avec l'état, pas seulement la couleur.
class DayBand extends StatelessWidget {
  const DayBand({super.key, required this.intakes});

  final List<IntakeLogEntity> intakes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final taken = intakes.where((i) => i.status == IntakeStatus.taken).length;
    final total = intakes.length;
    final summary =
        '$taken prise${taken > 1 ? 's' : ''} sur $total '
        'validée${taken > 1 ? 's' : ''}';

    return Semantics(
      container: true,
      label: summary,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(summary, style: text.bodyLarge),
          const SizedBox(height: 8),
          SizedBox(
            height: 28,
            child: Row(
              children: [
                for (var i = 0; i < total; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: intakes[i].status == IntakeStatus.taken
                            ? tones.success
                            : null,
                        border: Border.all(
                          color: switch (intakes[i].status) {
                            IntakeStatus.taken => tones.success,
                            IntakeStatus.missed => scheme.error,
                            _ => scheme.outline,
                          },
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      // Au-delà de 8 prises, les icônes ne tiennent plus.
                      child: total > 8
                          ? null
                          : Center(
                              child: Icon(
                                switch (intakes[i].status) {
                                  IntakeStatus.taken => Icons.check,
                                  IntakeStatus.missed => Icons.priority_high,
                                  IntakeStatus.skipped => Icons.close,
                                  IntakeStatus.snoozed => Icons.snooze,
                                  IntakeStatus.pending => null,
                                },
                                size: 18,
                                color: switch (intakes[i].status) {
                                  IntakeStatus.taken => scheme.surface,
                                  IntakeStatus.missed => scheme.error,
                                  _ => scheme.onSurfaceVariant,
                                },
                              ),
                            ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Ligne d'une prise : heure, médicament, état. Toute la ligne est touchable.
class IntakeTile extends StatelessWidget {
  const IntakeTile({super.key, required this.intake, required this.onTap});

  final IntakeLogEntity intake;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final (tone, icon) = intakeLook(intake.status);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        formatTime(intake.scheduledAt),
                        style: text.titleLarge?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      StatusBadge(
                        tone: tone,
                        icon: icon,
                        label: intake.status.labelFr,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(intake.medicationName, style: text.titleSmall),
                  Text(
                    '${intake.dosageText} · Quantité : ${intake.doseQuantityText}',
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
