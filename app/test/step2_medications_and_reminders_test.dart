import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:sante_faso/core/database/app_database.dart';
import 'package:sante_faso/core/services/notification_service.dart';
import 'package:sante_faso/features/medications/data/drift_medication_repository.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';
import 'package:sante_faso/features/medications/domain/reminder_calculator.dart';
import 'package:sante_faso/features/profile/data/drift_profile_repository.dart';

MedicationEntity _med({
  required String id,
  required DateTime startDate,
  DateTime? endDate,
  bool isActive = true,
  required List<MedicationScheduleEntity> schedules,
}) {
  return MedicationEntity(
    id: id,
    profileId: 'p1',
    name: 'Metformine',
    dosageText: '500 mg',
    startDate: startDate,
    endDate: endDate,
    isActive: isActive,
    schedules: schedules,
    createdAt: startDate,
    updatedAt: startDate,
  );
}

void main() {
  group('ReminderCalculator — génération des occurrences', () {
    test('génère les prises quotidiennes entre startDate et endDate', () {
      final med = _med(
        id: 'm1',
        startDate: DateTime(2026, 12, 20),
        endDate: DateTime(2026, 12, 22),
        schedules: const [
          MedicationScheduleEntity(
            id: 's1',
            medicationId: 'm1',
            timeOfDayMinutes: 8 * 60,
          ),
          MedicationScheduleEntity(
            id: 's2',
            medicationId: 'm1',
            timeOfDayMinutes: 20 * 60,
          ),
        ],
      );

      final occs = ReminderCalculator.generateOccurrencesForRange(
        medications: [med],
        rangeStart: DateTime(2026, 12, 19, 0, 0),
        rangeEnd: DateTime(2026, 12, 25, 23, 59),
      );

      expect(occs.length, equals(6)); // 3 jours x 2 prises
      expect(occs.first.scheduledAt, equals(DateTime(2026, 12, 20, 8, 0)));
      expect(occs.last.scheduledAt, equals(DateTime(2026, 12, 22, 20, 0)));
    });

    test('gère certains jours de la semaine (Lundi, Mercredi, Vendredi)', () {
      final mask = MedicationScheduleEntity.buildWeekdaysMask([1, 3, 5]);
      final med = _med(
        id: 'm2',
        startDate: DateTime(2026, 12, 21), // Lundi 21 déc 2026
        schedules: [
          MedicationScheduleEntity(
            id: 's1',
            medicationId: 'm2',
            timeOfDayMinutes: 9 * 60,
            recurrenceType: ScheduleRecurrenceType.specificWeekdays,
            weekdaysMask: mask,
          ),
        ],
      );

      final occs = ReminderCalculator.generateOccurrencesForRange(
        medications: [med],
        rangeStart: DateTime(2026, 12, 21, 0, 0),
        rangeEnd: DateTime(2026, 12, 27, 23, 59),
      );

      expect(occs.map((o) => o.scheduledAt.day).toList(), equals([21, 23, 25]));
    });

    test('gère tous les N jours (tous les 3 jours depuis startDate)', () {
      final med = _med(
        id: 'm3',
        startDate: DateTime(2026, 12, 1),
        schedules: const [
          MedicationScheduleEntity(
            id: 's1',
            medicationId: 'm3',
            timeOfDayMinutes: 7 * 60 + 30,
            recurrenceType: ScheduleRecurrenceType.intervalDays,
            intervalDays: 3,
          ),
        ],
      );

      final occs = ReminderCalculator.generateOccurrencesForRange(
        medications: [med],
        rangeStart: DateTime(2026, 12, 1, 0, 0),
        rangeEnd: DateTime(2026, 12, 10, 23, 59),
      );

      expect(
        occs.map((o) => o.scheduledAt.day).toList(),
        equals([1, 4, 7, 10]),
      );
    });

    test('ignore les médicaments arrêtés', () {
      final med = _med(
        id: 'm4',
        startDate: DateTime(2026, 12, 1),
        isActive: false,
        schedules: const [
          MedicationScheduleEntity(
            id: 's1',
            medicationId: 'm4',
            timeOfDayMinutes: 8 * 60,
          ),
        ],
      );
      final occs = ReminderCalculator.generateOccurrencesForRange(
        medications: [med],
        rangeStart: DateTime(2026, 12, 1),
        rangeEnd: DateTime(2026, 12, 5),
      );
      expect(occs, isEmpty);
    });
  });

  group('ReminderCalculator — statuts des prises', () {
    test('passe une prise pending à missed après le délai configuré (2h)', () {
      final sched = DateTime(2026, 12, 23, 8, 0);

      // 1h59 après => toujours pending
      expect(
        ReminderCalculator.resolveEffectiveStatus(
          currentStatus: IntakeStatus.pending,
          scheduledAt: sched,
          now: DateTime(2026, 12, 23, 9, 59),
          missedDelayMinutes: 120,
        ),
        equals(IntakeStatus.pending),
      );

      // 2h00 après => missed
      expect(
        ReminderCalculator.resolveEffectiveStatus(
          currentStatus: IntakeStatus.pending,
          scheduledAt: sched,
          now: DateTime(2026, 12, 23, 10, 0),
          missedDelayMinutes: 120,
        ),
        equals(IntakeStatus.missed),
      );
    });

    test('tient compte de snoozedUntil avant de passer à missed', () {
      final sched = DateTime(2026, 12, 23, 8, 0);
      final snoozedUntil = DateTime(2026, 12, 23, 9, 0);

      // À 10h30 (2h30 après sched, mais seulement 1h30 après snoozedUntil) => toujours snoozed
      expect(
        ReminderCalculator.resolveEffectiveStatus(
          currentStatus: IntakeStatus.snoozed,
          scheduledAt: sched,
          snoozedUntil: snoozedUntil,
          now: DateTime(2026, 12, 23, 10, 30),
          missedDelayMinutes: 120,
        ),
        equals(IntakeStatus.snoozed),
      );

      // À 11h00 (2h après snoozedUntil) => missed
      expect(
        ReminderCalculator.resolveEffectiveStatus(
          currentStatus: IntakeStatus.snoozed,
          scheduledAt: sched,
          snoozedUntil: snoozedUntil,
          now: DateTime(2026, 12, 23, 11, 0),
          missedDelayMinutes: 120,
        ),
        equals(IntakeStatus.missed),
      );
    });

    test('ne modifie jamais un statut final taken ou skipped', () {
      final sched = DateTime(2026, 12, 23, 8, 0);
      final later = DateTime(2026, 12, 23, 20, 0);

      expect(
        ReminderCalculator.resolveEffectiveStatus(
          currentStatus: IntakeStatus.taken,
          scheduledAt: sched,
          now: later,
        ),
        equals(IntakeStatus.taken),
      );
      expect(
        ReminderCalculator.resolveEffectiveStatus(
          currentStatus: IntakeStatus.skipped,
          scheduledAt: sched,
          now: later,
        ),
        equals(IntakeStatus.skipped),
      );
    });
  });

  group('DriftMedicationRepository', () {
    test('enregistre médicament, réconcilie les prises, gère pris/reporté/oublié et synchronise les rappels', () async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final fakeNotifs = FakeNotificationService();

      final profileRepo = DriftProfileRepository(db);
      final profile = await profileRepo.upsertPrimaryProfile(
        displayName: 'Salif Traoré',
        conditions: const [],
      );

      final medRepo = DriftMedicationRepository(db, fakeNotifs);
      final day = DateTime(2026, 12, 23);

      await medRepo.saveMedication(
        profileId: profile.id,
        name: 'Amlodipine',
        dosageText: '5 mg',
        form: MedicationForm.tablet,
        startDate: day,
        schedules: const [
          ScheduleDraft(timeOfDayMinutes: 8 * 60),
          ScheduleDraft(timeOfDayMinutes: 20 * 60),
        ],
      );

      // Horaires saisis la veille : les rappels existaient déjà ce jour-là.
      await db
          .update(db.medicationSchedules)
          .write(
            MedicationSchedulesCompanion(updatedAt: Value(DateTime(2026, 12, 22))),
          );

      // Réconciliation à 10h30 : la prise de 08h00 (délai 2h) devient missed, celle de 20h00 reste pending
      await medRepo.reconcileAndSyncReminders(
        profileId: profile.id,
        missedDelayMinutes: 120,
        now: DateTime(2026, 12, 23, 10, 30),
      );

      final todayLogs = await medRepo
          .watchIntakesForDay(profileId: profile.id, day: day)
          .first;
      expect(todayLogs.length, equals(2));
      expect(todayLogs[0].status, equals(IntakeStatus.missed));
      expect(todayLogs[1].status, equals(IntakeStatus.pending));
      expect(fakeNotifs.lastSynced, isNotEmpty);

      // Report de 30 min sur la prise de 20h00
      await medRepo.snoozeIntake(
        todayLogs[1].id,
        minutes: 30,
        now: DateTime(2026, 12, 23, 20, 0),
      );
      await medRepo.reconcileAndSyncReminders(
        profileId: profile.id,
        missedDelayMinutes: 120,
        now: DateTime(2026, 12, 23, 20, 5),
      );

      final afterSnooze = await medRepo
          .watchIntakesForDay(profileId: profile.id, day: day)
          .first;
      expect(afterSnooze[1].status, equals(IntakeStatus.snoozed));
      expect(afterSnooze[1].snoozedUntil, equals(DateTime(2026, 12, 23, 20, 30)));
      // Le rappel reporté à 20h30 est bien dans les notifications synchronisées
      expect(
        fakeNotifs.lastSynced.any(
          (p) => p.scheduledAt == DateTime(2026, 12, 23, 20, 30),
        ),
        isTrue,
      );

      // Validation « Pris »
      await medRepo.markIntakeTaken(
        afterSnooze[1].id,
        now: DateTime(2026, 12, 23, 20, 28),
      );
      final afterTaken = await medRepo
          .watchIntakesForDay(profileId: profile.id, day: day)
          .first;
      expect(afterTaken[1].status, equals(IntakeStatus.taken));
    });

    test('un horaire déjà passé à la saisie n\'est pas compté comme oublié', () async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final profile = await DriftProfileRepository(db).upsertPrimaryProfile(
        displayName: 'Salif Traoré',
        conditions: const [],
      );
      final repo = DriftMedicationRepository(db, FakeNotificationService());
      final now = DateTime.now();
      final day = DateTime(now.year, now.month, now.day);
      await repo.saveMedication(
        profileId: profile.id,
        name: 'Amlodipine',
        dosageText: '5 mg',
        form: MedicationForm.tablet,
        startDate: day,
        schedules: const [
          ScheduleDraft(timeOfDayMinutes: 0),
          ScheduleDraft(timeOfDayMinutes: 23 * 60 + 59),
        ],
      );
      // En fin de journée, seule la prise prévue après la saisie compte.
      await repo.reconcileAndSyncReminders(
        profileId: profile.id,
        missedDelayMinutes: 0,
        now: DateTime(now.year, now.month, now.day, 23, 59, 30),
      );
      final intakes = await repo
          .watchIntakesForDay(profileId: profile.id, day: day)
          .first;
      expect(intakes.map((i) => i.scheduledAt.hour), [23]);
    });
  });
}
