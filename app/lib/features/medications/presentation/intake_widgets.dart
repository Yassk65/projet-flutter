import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/theme/app_theme.dart';
import 'package:sante_faso/core/widgets/scene.dart';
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

/// Dessin du médicament dans un carré de couleur propre à sa forme.
class MedicationTile extends StatelessWidget {
  const MedicationTile(this.form, {super.key, required this.size});

  final MedicationForm form;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    final hue = switch (form) {
      MedicationForm.tablet => Hue.sky,
      MedicationForm.capsule => Hue.sun,
      MedicationForm.syrup => Hue.coral,
      MedicationForm.injection => Hue.mint,
      MedicationForm.drops => Hue.lilac,
      MedicationForm.other => Hue.mint,
    };
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.08),
      decoration: BoxDecoration(
        color: tones.hues[hue]!.$1,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: MedicationArt(form, size: size * 0.84),
    );
  }
}

/// L'information la plus importante de l'app, posée sur le ciel : quand
/// prendre le prochain médicament.
class NextIntakeSky extends StatelessWidget {
  const NextIntakeSky({super.key, required this.intakes});

  final List<IntakeLogEntity> intakes;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ink = SkyTones.of(context).ink;
    final now = DateTime.now();
    final due = dueAt(intakes.first);
    final late = due.isBefore(now.subtract(const Duration(minutes: 1)));
    final delay = relativeDelay(due, now);
    final showScene = canShowScene(context);
    final width = MediaQuery.sizeOf(context).width;

    return Padding(
      padding: const EdgeInsets.only(left: 20, top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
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
                const SizedBox(height: 26),
              ],
            ),
          ),
          if (showScene)
            Padding(
              padding: const EdgeInsets.only(left: 6, right: 30),
              child: Entrance(
                offset: 28,
                child: Scene(
                  Scenes.mamie,
                  width: (width * 0.45).clamp(130, 190).toDouble(),
                ),
              ),
            )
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
            if (!hasLargeText(context)) ...[
              MedicationTile(formOf(intake), size: 72),
              const SizedBox(width: 14),
            ],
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

/// Avancement du jour, avec un mot d'encouragement : jamais de reproche.
class DayProgressCard extends StatelessWidget {
  const DayProgressCard({super.key, required this.intakes});

  final List<IntakeLogEntity> intakes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tones = AppTones.of(context);
    final text = Theme.of(context).textTheme;
    final taken = intakes.where((i) => i.status == IntakeStatus.taken).length;
    final missed = intakes.any((i) => i.status == IntakeStatus.missed);
    final done = taken == intakes.length;
    final message = done
        ? 'Bravo, votre journée est complète !'
        : missed
        ? 'Un oubli, cela arrive à tout le monde.'
        : taken == 0
        ? 'Une journée à votre rythme.'
        : 'Un pas après l\'autre, continuez !';

    return Panel(
      child: Row(
        children: [
          if (!hasLargeText(context)) ...[
            ExcludeSemantics(
              child: SizedBox.square(
                dimension: 72,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: taken / intakes.length),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 700),
                  curve: Curves.easeOutCubic,
                  builder: (_, value, child) => Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: value,
                        strokeWidth: 8,
                        strokeCap: StrokeCap.round,
                        color: tones.success,
                        backgroundColor: tones.isSun
                            ? Colors.transparent
                            : scheme.surfaceContainerHighest,
                      ),
                      child!,
                    ],
                  ),
                  child: Icon(
                    done ? Icons.favorite : Icons.favorite_outline,
                    size: 30,
                    color: done ? tones.success : scheme.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 18),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message, style: text.titleSmall),
                const SizedBox(height: 2),
                DayBand(intakes: intakes),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Prises du jour le long d'un fil : une pastille d'état, puis la prise.
class IntakeTimeline extends StatelessWidget {
  const IntakeTimeline({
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
    final scheme = Theme.of(context).colorScheme;
    final sorted = [...intakes]
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    Widget tile(IntakeLogEntity intake) => IntakeTile(
      intake: intake,
      form: formOf(intake),
      onTap: () => onTap(intake),
    );
    // Texte très agrandi : toute la largeur va aux mots.
    if (hasLargeText(context)) {
      return Column(
        children: [
          for (final (i, intake) in sorted.indexed) ...[
            if (i > 0) const SizedBox(height: 12),
            tile(intake),
          ],
        ],
      );
    }
    return Column(
      children: [
        for (final (i, intake) in sorted.indexed)
          IntrinsicHeight(
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (sorted.length > 1)
                        Column(
                          children: [
                            for (final visible in [
                              i > 0,
                              i < sorted.length - 1,
                            ])
                              Expanded(
                                child: Container(
                                  width: 3,
                                  color: visible
                                      ? scheme.outlineVariant
                                      : Colors.transparent,
                                ),
                              ),
                          ],
                        ),
                      _StatusDot(intake.status),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: tile(intake),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot(this.status);

  final IntakeStatus status;

  @override
  Widget build(BuildContext context) {
    final (tone, icon) = intakeLook(status);
    final (background, foreground) = toneColors(context, tone);
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: background,
        border: Border.all(
          color: AppTones.of(context).isSun
              ? foreground
              : Theme.of(context).scaffoldBackgroundColor,
          width: AppTones.of(context).isSun ? 2 : 4,
        ),
      ),
      child: ExcludeSemantics(child: Icon(icon, size: 20, color: foreground)),
    );
  }
}

/// Une prise : heure, médicament, état. Toute la tuile est touchable.
class IntakeTile extends StatelessWidget {
  const IntakeTile({
    super.key,
    required this.intake,
    required this.form,
    required this.onTap,
  });

  final IntakeLogEntity intake;
  final MedicationForm form;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final (tone, icon) = intakeLook(intake.status);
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
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            formatTime(intake.scheduledAt),
                            style: text.titleLarge,
                          ),
                          StatusBadge(
                            tone: tone,
                            icon: icon,
                            label: intake.status.labelFr,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(intake.medicationName, style: text.titleSmall),
                      Text(
                        '${intake.dosageText}, quantité : ${intake.doseQuantityText}',
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!hasLargeText(context)) ...[
                  const SizedBox(width: 10),
                  MedicationTile(form, size: 64),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
