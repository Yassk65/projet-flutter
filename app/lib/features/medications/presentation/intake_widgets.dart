import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/theme/app_theme.dart';
import 'package:sante_faso/core/widgets/sky.dart';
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

DateTime dueAt(IntakeLogEntity intake) =>
    intake.snoozedUntil ?? intake.scheduledAt;

/// Prises en attente les plus proches (plusieurs si elles tombent en même temps).
List<IntakeLogEntity> nextIntakes(List<IntakeLogEntity> intakes) {
  final open = intakes.where(isOpenIntake).toList()
    ..sort((a, b) => dueAt(a).compareTo(dueAt(b)));
  if (open.isEmpty) return const [];
  final first = dueAt(open.first);
  return open.where((i) => dueAt(i).isAtSameMomentAs(first)).toList();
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
  IntakeStatus.taken => (Tone.success, Icons.check),
  IntakeStatus.snoozed => (Tone.attention, Icons.snooze),
  IntakeStatus.missed => (Tone.danger, Icons.priority_high),
  IntakeStatus.skipped => (Tone.neutral, Icons.close),
  IntakeStatus.pending => (Tone.info, Icons.schedule),
};

/// Dessin d'un médicament : montre sa forme, jamais l'aspect réel du produit.
class MedicationArt extends StatelessWidget {
  const MedicationArt(this.form, {super.key, required this.size});

  final MedicationForm form;
  final double size;

  @override
  Widget build(BuildContext context) => Art(form.code, size: size);
}

/// L'information la plus importante de l'app, posée sur le ciel : quand
/// prendre le prochain médicament.
class NextIntakeSky extends StatelessWidget {
  const NextIntakeSky({super.key, required this.intakes, required this.formOf});

  final List<IntakeLogEntity> intakes;
  final MedicationForm Function(IntakeLogEntity) formOf;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ink = SkyTones.of(context).ink;
    final now = DateTime.now();
    final due = dueAt(intakes.first);
    final late = due.isBefore(now.subtract(const Duration(minutes: 1)));
    final delay = relativeDelay(due, now);
    final showArt =
        intakes.length == 1 &&
        !hasLargeText(context) &&
        MediaQuery.sizeOf(context).width >= 360;

    return Padding(
      padding: const EdgeInsets.only(left: 20, top: 14),
      child: Row(
        children: [
          Expanded(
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
                const SizedBox(height: 6),
                HeroNumber(formatTime(due)),
                const SizedBox(height: 6),
                Text(
                  delay[0].toUpperCase() + delay.substring(1),
                  style: text.titleLarge?.copyWith(color: ink),
                ),
              ],
            ),
          ),
          if (showArt)
            MedicationArt(formOf(intakes.first), size: 158)
          else
            const SizedBox(width: 20),
        ],
      ),
    );
  }
}

/// Un panneau par médicament à prendre, avec les trois réponses possibles.
class NextIntakePanel extends StatelessWidget {
  const NextIntakePanel({
    super.key,
    required this.intakes,
    required this.formOf,
    required this.onTaken,
    required this.onSnooze,
    required this.onSkipped,
  });

  final List<IntakeLogEntity> intakes;
  final MedicationForm Function(IntakeLogEntity) formOf;
  final ValueChanged<IntakeLogEntity> onTaken;
  final ValueChanged<IntakeLogEntity> onSnooze;
  final ValueChanged<IntakeLogEntity> onSkipped;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (i, intake) in intakes.indexed) ...[
        if (i > 0) const SizedBox(height: 12),
        Panel(raised: true, child: _content(context, intake)),
      ],
    ],
  );

  Widget _content(BuildContext context, IntakeLogEntity intake) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(intake.medicationName, style: text.headlineMedium),
                  Text(
                    '${intake.dosageText}, quantité : ${intake.doseQuantityText}',
                    style: text.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (intake.status == IntakeStatus.snoozed)
                    Text(
                      'Reporté, prévu à ${formatTime(intake.scheduledAt)}',
                      style: text.titleSmall,
                    ),
                ],
              ),
            ),
            if (intakes.length > 1 && !hasLargeText(context))
              MedicationArt(formOf(intake), size: 68),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size(56, 66),
              iconSize: 28,
              textStyle: text.titleLarge?.copyWith(fontSize: 23),
            ),
            onPressed: () => onTaken(intake),
            icon: const Icon(Icons.check),
            label: const Text('Pris'),
          ),
        ),
        const SizedBox(height: 10),
        ButtonPair(
          first: OutlinedButton(
            onPressed: () => onSkipped(intake),
            child: const Text('Non pris'),
          ),
          second: OutlinedButton(
            onPressed: () => onSnooze(intake),
            child: const Text('Reporter'),
          ),
        ),
      ],
    );
  }
}

/// Avancement du jour : un segment par prise. Plein : pris ; hachuré : oublié ;
/// vide : le reste. Le motif change avec l'état, pas seulement la couleur.
class DayBand extends StatelessWidget {
  const DayBand({super.key, required this.intakes});

  final List<IntakeLogEntity> intakes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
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
          Text(
            summary,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < total; i++) ...[
                if (i > 0) SizedBox(width: total > 12 ? 2 : 5),
                Expanded(
                  child: CustomPaint(
                    size: const Size.fromHeight(10),
                    painter: _SegmentPainter(
                      color: switch (intakes[i].status) {
                        IntakeStatus.taken => tones.success,
                        IntakeStatus.missed => scheme.error,
                        _ => scheme.outline,
                      },
                      background: scheme.surface,
                      filled: intakes[i].status == IntakeStatus.taken,
                      hatched: intakes[i].status == IntakeStatus.missed,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _SegmentPainter extends CustomPainter {
  const _SegmentPainter({
    required this.color,
    required this.background,
    required this.filled,
    required this.hatched,
  });

  final Color color;
  final Color background;
  final bool filled;
  final bool hatched;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(5),
    );
    canvas.drawRRect(shape, Paint()..color = filled ? color : background);
    if (filled) return;
    if (hatched) {
      canvas
        ..save()
        ..clipRRect(shape);
      final stripe = Paint()
        ..color = color
        ..strokeWidth = 3.5;
      for (var x = -size.height; x < size.width; x += 8) {
        canvas.drawLine(
          Offset(x, size.height),
          Offset(x + size.height * 0.6, 0),
          stripe,
        );
      }
      canvas.restore();
    }
    canvas.drawRRect(
      shape.deflate(1),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_SegmentPainter old) =>
      old.color != color ||
      old.background != background ||
      old.filled != filled ||
      old.hatched != hatched;
}

/// Prises du jour en tuiles, sur deux colonnes si la place le permet.
class IntakeGrid extends StatelessWidget {
  const IntakeGrid({
    super.key,
    required this.intakes,
    required this.formOf,
    required this.onTap,
  });

  final List<IntakeLogEntity> intakes;
  final MedicationForm Function(IntakeLogEntity) formOf;
  final ValueChanged<IntakeLogEntity> onTap;

  @override
  Widget build(BuildContext context) {
    final columns = needsStackedLayout(context) ? 1 : 2;
    Widget tile(IntakeLogEntity intake, {required bool wide}) => IntakeTile(
      intake: intake,
      form: formOf(intake),
      wide: wide,
      onTap: () => onTap(intake),
    );
    return Column(
      children: [
        for (var i = 0; i < intakes.length; i += columns) ...[
          if (i > 0) const SizedBox(height: 12),
          if (columns == 1 || i + 1 == intakes.length)
            tile(intakes[i], wide: true)
          else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: tile(intakes[i], wide: false)),
                  const SizedBox(width: 12),
                  Expanded(child: tile(intakes[i + 1], wide: false)),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

/// Une prise : dessin, heure, médicament, état. Toute la tuile est touchable.
class IntakeTile extends StatelessWidget {
  const IntakeTile({
    super.key,
    required this.intake,
    required this.form,
    required this.onTap,
    this.wide = false,
  });

  final IntakeLogEntity intake;
  final MedicationForm form;
  final VoidCallback onTap;

  /// Seule sur sa ligne : le dessin passe à gauche du texte.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final (tone, icon) = intakeLook(intake.status);
    final muted = text.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    final art = MedicationArt(form, size: 72);
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(formatTime(intake.scheduledAt), style: text.titleLarge),
        Text(intake.medicationName, style: text.titleSmall),
        Text(intake.dosageText, style: muted),
        Text('quantité : ${intake.doseQuantityText}', style: muted),
        const SizedBox(height: 10),
        StatusBadge(tone: tone, icon: icon, label: intake.status.labelFr),
      ],
    );
    return Semantics(
      container: true,
      button: true,
      label:
          '${formatTime(intake.scheduledAt)}, ${intake.medicationName}, '
          '${intake.dosageText}, quantité ${intake.doseQuantityText}, '
          '${intake.status.labelFr.toLowerCase()}',
      excludeSemantics: true,
      onTap: onTap,
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: wide
                ? Row(
                    children: [
                      if (!hasLargeText(context)) ...[
                        art,
                        const SizedBox(width: 16),
                      ],
                      Expanded(child: details),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [art, const SizedBox(height: 8), details],
                  ),
          ),
        ),
      ),
    );
  }
}
