import 'package:sante_faso/core/services/notification_service.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';

/// Moteur pur et déterministe de calcul des rappels et statuts de prises.
/// Aucune dépendance UI, DB ou OS : entièrement couvert par des tests unitaires.
class ReminderCalculator {
  const ReminderCalculator._();

  /// Normalise une date en jour calendaire (00:00:00) pour calculer les
  /// intervalles en jours sans erreur liée aux changements d'heure (DST).
  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  /// Nombre exact de jours calendaires entre `from` et `to`.
  static int calendarDaysBetween(DateTime from, DateTime to) {
    final fromUtc = DateTime.utc(from.year, from.month, from.day);
    final toUtc = DateTime.utc(to.year, to.month, to.day);
    return toUtc.difference(fromUtc).inDays;
  }

  /// Indique si un horaire doit se déclencher à la date calendaire `day`.
  static bool occursOnDay({
    required MedicationEntity medication,
    required MedicationScheduleEntity schedule,
    required DateTime day,
  }) {
    if (!medication.isActive || !schedule.isEnabled) return false;
    final startDay = dateOnly(medication.startDate);
    final targetDay = dateOnly(day);
    if (targetDay.isBefore(startDay)) return false;

    if (medication.endDate != null) {
      final endDay = dateOnly(medication.endDate!);
      if (targetDay.isAfter(endDay)) return false;
    }

    switch (schedule.recurrenceType) {
      case ScheduleRecurrenceType.daily:
        return true;
      case ScheduleRecurrenceType.specificWeekdays:
        return schedule.includesWeekday(targetDay.weekday);
      case ScheduleRecurrenceType.intervalDays:
        final n = schedule.intervalDays ?? 1;
        if (n <= 0) return false;
        final diffDays = calendarDaysBetween(startDay, targetDay);
        return diffDays >= 0 && diffDays % n == 0;
    }
  }

  /// Génère toutes les occurrences entre `rangeStart` (inclus) et `rangeEnd` (inclus),
  /// triées chronologiquement.
  static List<ScheduledOccurrence> generateOccurrencesForRange({
    required List<MedicationEntity> medications,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) {
    if (rangeEnd.isBefore(rangeStart)) return const [];

    final startDay = dateOnly(rangeStart);
    final endDay = dateOnly(rangeEnd);
    final totalDays = calendarDaysBetween(startDay, endDay);
    final occurrences = <ScheduledOccurrence>[];

    for (var offset = 0; offset <= totalDays; offset++) {
      final day = DateTime(
        startDay.year,
        startDay.month,
        startDay.day + offset,
      );

      for (final med in medications) {
        if (!med.isActive) continue;
        for (final sched in med.schedules) {
          if (!occursOnDay(medication: med, schedule: sched, day: day)) {
            continue;
          }
          final dt = DateTime(
            day.year,
            day.month,
            day.day,
            sched.hour,
            sched.minute,
          );
          if (dt.isBefore(rangeStart) || dt.isAfter(rangeEnd)) continue;
          occurrences.add(
            ScheduledOccurrence(
              medication: med,
              schedule: sched,
              scheduledAt: dt,
            ),
          );
        }
      }
    }

    occurrences.sort((a, b) {
      final cmp = a.scheduledAt.compareTo(b.scheduledAt);
      if (cmp != 0) return cmp;
      return a.medication.name.compareTo(b.medication.name);
    });
    return occurrences;
  }

  /// Calcule le statut effectif d'une prise à l'instant `now`.
  /// Une prise `pending` ou `snoozed` sans réponse passe à `missed` après
  /// `missedDelayMinutes` (2 h par défaut).
  static IntakeStatus resolveEffectiveStatus({
    required IntakeStatus currentStatus,
    required DateTime scheduledAt,
    DateTime? snoozedUntil,
    required DateTime now,
    int missedDelayMinutes = 120,
  }) {
    if (currentStatus == IntakeStatus.taken ||
        currentStatus == IntakeStatus.skipped ||
        currentStatus == IntakeStatus.missed) {
      return currentStatus;
    }

    final referenceTime =
        (currentStatus == IntakeStatus.snoozed && snoozedUntil != null)
        ? snoozedUntil
        : scheduledAt;

    final missedThreshold = referenceTime.add(
      Duration(minutes: missedDelayMinutes),
    );
    if (!now.isBefore(missedThreshold)) {
      return IntakeStatus.missed;
    }
    return currentStatus;
  }

  /// Génère un identifiant entier positif stable sur 31 bits pour Android/iOS.
  static int stableNotificationId(String scheduleId, DateTime scheduledAt) {
    final key = '$scheduleId|${scheduledAt.millisecondsSinceEpoch}';
    var hash = 0x811c9dc5;
    for (final unit in key.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    // Évite l'ID réservé 999001 pour la notification test
    if (hash == 0 || hash == 999001) return hash + 7;
    return hash;
  }

  /// Construit les notifications à planifier sur la fenêtre glissante (ex. 14 jours),
  /// en tenant compte des prises déjà validées/ignorées et des reports (`snoozedUntil`).
  static List<ScheduledReminderPayload> buildUpcomingReminders({
    required List<MedicationEntity> medications,
    required List<IntakeLogEntity> existingLogs,
    required DateTime now,
    int horizonDays = 14,
  }) {
    final rangeEnd = now.add(Duration(days: horizonDays));
    final occurrences = generateOccurrencesForRange(
      medications: medications,
      rangeStart: DateTime(now.year, now.month, now.day),
      rangeEnd: rangeEnd,
    );

    final logByKey = <String, IntakeLogEntity>{
      for (final log in existingLogs)
        '${log.scheduleId}|${log.scheduledAt.millisecondsSinceEpoch}': log,
    };

    final reminders = <ScheduledReminderPayload>[];
    for (final occ in occurrences) {
      final key =
          '${occ.schedule.id}|${occ.scheduledAt.millisecondsSinceEpoch}';
      final existing = logByKey[key];
      if (existing != null) {
        if (existing.status == IntakeStatus.taken ||
            existing.status == IntakeStatus.skipped ||
            existing.status == IntakeStatus.missed) {
          continue;
        }
        if (existing.status == IntakeStatus.snoozed &&
            existing.snoozedUntil != null &&
            existing.snoozedUntil!.isAfter(now)) {
          reminders.add(
            ScheduledReminderPayload(
              notificationId: stableNotificationId(
                occ.schedule.id,
                occ.scheduledAt,
              ),
              scheduledAt: existing.snoozedUntil!,
              payload: 'intake:${existing.id}',
            ),
          );
          continue;
        }
      }

      if (occ.scheduledAt.isAfter(now)) {
        reminders.add(
          ScheduledReminderPayload(
            notificationId: stableNotificationId(
              occ.schedule.id,
              occ.scheduledAt,
            ),
            scheduledAt: occ.scheduledAt,
            payload: 'schedule:${occ.schedule.id}',
          ),
        );
      }
    }

    reminders.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return reminders;
  }
}
