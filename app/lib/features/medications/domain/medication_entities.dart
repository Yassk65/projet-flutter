enum MedicationForm {
  tablet('tablet', 'Comprimé'),
  capsule('capsule', 'Gélule'),
  syrup('syrup', 'Sirop'),
  injection('injection', 'Injection'),
  drops('drops', 'Gouttes'),
  other('other', 'Autre');

  const MedicationForm(this.code, this.labelFr);

  final String code;
  final String labelFr;

  static MedicationForm fromCode(String raw) {
    return MedicationForm.values.firstWhere(
      (e) => e.code == raw,
      orElse: () => MedicationForm.other,
    );
  }
}

enum ScheduleRecurrenceType {
  daily('daily', 'Tous les jours'),
  specificWeekdays('specific_weekdays', 'Certains jours'),
  intervalDays('interval_days', 'Tous les 2, 3… jours');

  const ScheduleRecurrenceType(this.code, this.labelFr);

  final String code;
  final String labelFr;

  static ScheduleRecurrenceType fromCode(String raw) {
    return ScheduleRecurrenceType.values.firstWhere(
      (e) => e.code == raw,
      orElse: () => ScheduleRecurrenceType.daily,
    );
  }
}

enum IntakeStatus {
  pending('pending', 'À prendre'),
  taken('taken', 'Pris'),
  snoozed('snoozed', 'Reporté'),
  missed('missed', 'Oublié'),
  skipped('skipped', 'Non pris');

  const IntakeStatus(this.code, this.labelFr);

  final String code;
  final String labelFr;

  static IntakeStatus fromCode(String raw) {
    return IntakeStatus.values.firstWhere(
      (e) => e.code == raw,
      orElse: () => IntakeStatus.pending,
    );
  }
}

class MedicationScheduleEntity {
  const MedicationScheduleEntity({
    required this.id,
    required this.medicationId,
    required this.timeOfDayMinutes,
    this.recurrenceType = ScheduleRecurrenceType.daily,
    this.weekdaysMask,
    this.intervalDays,
    this.doseQuantityText = '1',
    this.isEnabled = true,
  });

  final String id;
  final String medicationId;

  /// Minutes depuis minuit (0..1439), en heure locale du patient.
  final int timeOfDayMinutes;
  final ScheduleRecurrenceType recurrenceType;

  /// Bitmask des jours de la semaine : bit 0 = Lundi .. bit 6 = Dimanche.
  final int? weekdaysMask;

  /// Intervalle en jours (>= 1) pour `intervalDays`.
  final int? intervalDays;
  final String doseQuantityText;
  final bool isEnabled;

  int get hour => timeOfDayMinutes ~/ 60;
  int get minute => timeOfDayMinutes % 60;

  String get formattedTime =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  bool includesWeekday(int isoWeekday) {
    final mask = weekdaysMask ?? 0;
    return (mask & (1 << (isoWeekday - 1))) != 0;
  }

  static int buildWeekdaysMask(Iterable<int> isoWeekdays) {
    var mask = 0;
    for (final d in isoWeekdays) {
      if (d >= 1 && d <= 7) {
        mask |= 1 << (d - 1);
      }
    }
    return mask;
  }

  String get recurrenceSummaryFr {
    switch (recurrenceType) {
      case ScheduleRecurrenceType.daily:
        return 'Tous les jours';
      case ScheduleRecurrenceType.specificWeekdays:
        const labels = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
        final active = <String>[];
        for (var i = 1; i <= 7; i++) {
          if (includesWeekday(i)) active.add(labels[i - 1]);
        }
        return active.isEmpty ? 'Jours non définis' : active.join(', ');
      case ScheduleRecurrenceType.intervalDays:
        final n = intervalDays ?? 1;
        return n <= 1 ? 'Tous les jours' : 'Tous les $n jours';
    }
  }
}

class MedicationEntity {
  const MedicationEntity({
    required this.id,
    required this.profileId,
    this.sourcePrescriptionId,
    required this.name,
    this.dciOrGeneric,
    required this.dosageText,
    this.form = MedicationForm.tablet,
    this.instructions,
    required this.startDate,
    this.endDate,
    this.isActive = true,
    this.privateNotification = true,
    this.schedules = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String profileId;
  final String? sourcePrescriptionId;
  final String name;
  final String? dciOrGeneric;
  final String dosageText;
  final MedicationForm form;
  final String? instructions;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;
  final bool privateNotification;
  final List<MedicationScheduleEntity> schedules;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class ScheduledOccurrence {
  const ScheduledOccurrence({
    required this.medication,
    required this.schedule,
    required this.scheduledAt,
  });

  final MedicationEntity medication;
  final MedicationScheduleEntity schedule;
  final DateTime scheduledAt;
}

class IntakeLogEntity {
  const IntakeLogEntity({
    required this.id,
    required this.scheduleId,
    required this.medicationId,
    required this.profileId,
    required this.medicationName,
    required this.dosageText,
    required this.doseQuantityText,
    required this.scheduledAt,
    required this.timezoneId,
    required this.status,
    this.actionAt,
    this.snoozedUntil,
    this.note,
  });

  final String id;
  final String scheduleId;
  final String medicationId;
  final String profileId;
  final String medicationName;
  final String dosageText;
  final String doseQuantityText;
  final DateTime scheduledAt;
  final String timezoneId;
  final IntakeStatus status;
  final DateTime? actionAt;
  final DateTime? snoozedUntil;
  final String? note;
}

/// Données saisies pour créer ou modifier un horaire de prise.
class ScheduleDraft {
  const ScheduleDraft({
    this.id,
    required this.timeOfDayMinutes,
    this.recurrenceType = ScheduleRecurrenceType.daily,
    this.weekdaysMask,
    this.intervalDays,
    this.doseQuantityText = '1',
    this.isEnabled = true,
  });

  final String? id;
  final int timeOfDayMinutes;
  final ScheduleRecurrenceType recurrenceType;
  final int? weekdaysMask;
  final int? intervalDays;
  final String doseQuantityText;
  final bool isEnabled;
}
