import 'package:drift/drift.dart';
import 'package:sante_faso/core/database/app_database.dart';
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/core/services/notification_service.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';
import 'package:sante_faso/features/medications/domain/medication_repository.dart';
import 'package:sante_faso/features/medications/domain/reminder_calculator.dart';
import 'package:uuid/uuid.dart';

class DriftMedicationRepository implements MedicationRepository {
  DriftMedicationRepository(this._db, this._notifications, {Uuid? uuid})
    : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final NotificationService _notifications;
  final Uuid _uuid;

  @override
  Stream<List<MedicationEntity>> watchMedications(String profileId) {
    final medsStream =
        (_db.select(_db.medications)
              ..where(
                (t) => t.profileId.equals(profileId) & t.deletedAt.isNull(),
              )
              ..orderBy([
                (t) => OrderingTerm.desc(t.isActive),
                (t) => OrderingTerm.asc(t.name),
              ]))
            .watch();

    return medsStream.asyncMap((rows) async {
      if (rows.isEmpty) return const <MedicationEntity>[];
      final medIds = rows.map((r) => r.id).toList();
      final schedRows =
          await (_db.select(_db.medicationSchedules)
                ..where((s) => s.medicationId.isIn(medIds))
                ..orderBy([(s) => OrderingTerm.asc(s.timeOfDayMinutes)]))
              .get();

      final byMed = <String, List<MedicationScheduleEntity>>{};
      for (final s in schedRows) {
        byMed.putIfAbsent(s.medicationId, () => []).add(_mapSchedule(s));
      }
      return rows
          .map((r) => _mapMedication(r, byMed[r.id] ?? const []))
          .toList();
    });
  }

  @override
  Future<List<MedicationEntity>> listMedications(String profileId) async {
    final rows =
        await (_db.select(_db.medications)
              ..where(
                (t) => t.profileId.equals(profileId) & t.deletedAt.isNull(),
              )
              ..orderBy([
                (t) => OrderingTerm.desc(t.isActive),
                (t) => OrderingTerm.asc(t.name),
              ]))
            .get();
    if (rows.isEmpty) return const [];
    final medIds = rows.map((r) => r.id).toList();
    final schedRows =
        await (_db.select(_db.medicationSchedules)
              ..where((s) => s.medicationId.isIn(medIds))
              ..orderBy([(s) => OrderingTerm.asc(s.timeOfDayMinutes)]))
            .get();

    final byMed = <String, List<MedicationScheduleEntity>>{};
    for (final s in schedRows) {
      byMed.putIfAbsent(s.medicationId, () => []).add(_mapSchedule(s));
    }
    return rows.map((r) => _mapMedication(r, byMed[r.id] ?? const [])).toList();
  }

  @override
  Future<MedicationEntity?> getMedicationById(String medicationId) async {
    final row =
        await (_db.select(_db.medications)
              ..where((t) => t.id.equals(medicationId) & t.deletedAt.isNull()))
            .getSingleOrNull();
    if (row == null) return null;
    final schedRows =
        await (_db.select(_db.medicationSchedules)
              ..where((s) => s.medicationId.equals(row.id))
              ..orderBy([(s) => OrderingTerm.asc(s.timeOfDayMinutes)]))
            .get();
    return _mapMedication(row, schedRows.map(_mapSchedule).toList());
  }

  @override
  Future<MedicationEntity> saveMedication({
    String? id,
    required String profileId,
    String? sourcePrescriptionId,
    required String name,
    String? dciOrGeneric,
    required String dosageText,
    required MedicationForm form,
    String? instructions,
    required DateTime startDate,
    DateTime? endDate,
    bool isActive = true,
    required List<ScheduleDraft> schedules,
  }) async {
    final cleanedName = name.trim();
    final cleanedDosage = dosageText.trim();
    if (cleanedName.isEmpty) {
      throw const ValidationFailure('Le nom du médicament est obligatoire.');
    }
    if (cleanedDosage.isEmpty) {
      throw const ValidationFailure('Le dosage est obligatoire.');
    }
    if (schedules.isEmpty) {
      throw const ValidationFailure('Ajoutez au moins un horaire de prise.');
    }
    final normalizedStart = ReminderCalculator.dateOnly(startDate);
    final normalizedEnd = endDate == null
        ? null
        : ReminderCalculator.dateOnly(endDate);
    if (normalizedEnd != null && normalizedEnd.isBefore(normalizedStart)) {
      throw const ValidationFailure(
        'La date de fin ne peut pas précéder la date de début.',
      );
    }

    for (final s in schedules) {
      if (s.timeOfDayMinutes < 0 || s.timeOfDayMinutes > 1439) {
        throw const ValidationFailure('Horaire invalide.');
      }
      if (s.recurrenceType == ScheduleRecurrenceType.specificWeekdays &&
          (s.weekdaysMask == null || s.weekdaysMask == 0)) {
        throw const ValidationFailure(
          'Sélectionnez au moins un jour de la semaine.',
        );
      }
      if (s.recurrenceType == ScheduleRecurrenceType.intervalDays &&
          (s.intervalDays == null || s.intervalDays! < 1)) {
        throw const ValidationFailure(
          'L\'intervalle en jours doit être supérieur ou égal à 1.',
        );
      }
    }

    final now = DateTime.now();
    final medId = id ?? _uuid.v4();

    await _db.transaction(() async {
      final existing = await (_db.select(
        _db.medications,
      )..where((t) => t.id.equals(medId))).getSingleOrNull();

      if (existing == null) {
        await _db
            .into(_db.medications)
            .insert(
              MedicationsCompanion.insert(
                id: medId,
                profileId: profileId,
                sourcePrescriptionId: Value(sourcePrescriptionId),
                name: cleanedName,
                dciOrGeneric: Value(_cleanOpt(dciOrGeneric)),
                dosageText: cleanedDosage,
                form: Value(form.code),
                instructions: Value(_cleanOpt(instructions)),
                startDate: normalizedStart,
                endDate: Value(normalizedEnd),
                isActive: Value(isActive),
                privateNotification: const Value(true),
                createdAt: now,
                updatedAt: now,
              ),
            );
      } else {
        await (_db.update(
          _db.medications,
        )..where((t) => t.id.equals(medId))).write(
          MedicationsCompanion(
            name: Value(cleanedName),
            dciOrGeneric: Value(_cleanOpt(dciOrGeneric)),
            dosageText: Value(cleanedDosage),
            form: Value(form.code),
            instructions: Value(_cleanOpt(instructions)),
            startDate: Value(normalizedStart),
            endDate: Value(normalizedEnd),
            isActive: Value(isActive),
            updatedAt: Value(now),
          ),
        );

        // Conserve les schedules inchangés s'ils portent un ID existant, supprime les anciens retirés
        final keepIds = schedules.map((s) => s.id).whereType<String>().toSet();
        final existingScheds = await (_db.select(
          _db.medicationSchedules,
        )..where((s) => s.medicationId.equals(medId))).get();
        for (final old in existingScheds) {
          if (!keepIds.contains(old.id)) {
            await (_db.delete(
              _db.medicationSchedules,
            )..where((s) => s.id.equals(old.id))).go();
          }
        }
      }

      for (final s in schedules) {
        final schedId = s.id ?? _uuid.v4();
        final existingSched = await (_db.select(
          _db.medicationSchedules,
        )..where((t) => t.id.equals(schedId))).getSingleOrNull();

        if (existingSched == null) {
          await _db
              .into(_db.medicationSchedules)
              .insert(
                MedicationSchedulesCompanion.insert(
                  id: schedId,
                  medicationId: medId,
                  timeOfDayMinutes: s.timeOfDayMinutes,
                  recurrenceType: Value(s.recurrenceType.code),
                  weekdaysMask: Value(s.weekdaysMask),
                  intervalDays: Value(s.intervalDays),
                  doseQuantityText: Value(
                    s.doseQuantityText.trim().isEmpty
                        ? '1'
                        : s.doseQuantityText.trim(),
                  ),
                  isEnabled: Value(s.isEnabled),
                  createdAt: now,
                  updatedAt: now,
                ),
              );
        } else {
          await (_db.update(
            _db.medicationSchedules,
          )..where((t) => t.id.equals(schedId))).write(
            MedicationSchedulesCompanion(
              timeOfDayMinutes: Value(s.timeOfDayMinutes),
              recurrenceType: Value(s.recurrenceType.code),
              weekdaysMask: Value(s.weekdaysMask),
              intervalDays: Value(s.intervalDays),
              doseQuantityText: Value(
                s.doseQuantityText.trim().isEmpty
                    ? '1'
                    : s.doseQuantityText.trim(),
              ),
              isEnabled: Value(s.isEnabled),
              updatedAt: Value(now),
            ),
          );
        }
      }
    });

    final saved = await getMedicationById(medId);
    if (saved == null) {
      throw const DatabaseFailure('medication_save_failed');
    }
    return saved;
  }

  @override
  Future<void> setMedicationActive({
    required String medicationId,
    required bool isActive,
  }) async {
    await (_db.update(
      _db.medications,
    )..where((t) => t.id.equals(medicationId))).write(
      MedicationsCompanion(
        isActive: Value(isActive),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<void> deleteMedication(String medicationId) async {
    await (_db.delete(
      _db.medications,
    )..where((t) => t.id.equals(medicationId))).go();
  }

  @override
  Future<void> reconcileAndSyncReminders({
    required String profileId,
    required int missedDelayMinutes,
    DateTime? now,
  }) async {
    final current = now ?? DateTime.now();
    final tzId = await _notifications.getLocalTimezoneId();
    final meds = await listMedications(profileId);

    // 1. Crée les entrées manquantes pour hier et aujourd'hui afin que
    //    l'écran Aujourd'hui et le calcul des prises oubliées soient exacts.
    final startWindow = DateTime(current.year, current.month, current.day - 1);
    final endOfToday = DateTime(
      current.year,
      current.month,
      current.day,
      23,
      59,
      59,
    );
    final recentOccurrences = ReminderCalculator.generateOccurrencesForRange(
      medications: meds,
      rangeStart: startWindow,
      rangeEnd: endOfToday,
    );

    final savedAt = {
      for (final s in await _db.select(_db.medicationSchedules).get())
        s.id: s.updatedAt,
    };

    await _db.transaction(() async {
      for (final occ in recentOccurrences) {
        final existing =
            await (_db.select(_db.intakeLogs)..where(
                  (t) =>
                      t.scheduleId.equals(occ.schedule.id) &
                      t.scheduledAt.equals(occ.scheduledAt),
                ))
                .getSingleOrNull();

        if (existing == null) {
          final initialStatus = ReminderCalculator.resolveEffectiveStatus(
            currentStatus: IntakeStatus.pending,
            scheduledAt: occ.scheduledAt,
            now: current,
            missedDelayMinutes: missedDelayMinutes,
          );
          // Un horaire saisi à 11 h pour 8 h n'est pas un oubli : l'app ne
          // pouvait pas encore le rappeler.
          final reminderExisted = !occ.scheduledAt.isBefore(
            savedAt[occ.schedule.id] ?? current,
          );
          if (initialStatus == IntakeStatus.missed && !reminderExisted) {
            continue;
          }
          await _db
              .into(_db.intakeLogs)
              .insert(
                IntakeLogsCompanion.insert(
                  id: _uuid.v4(),
                  scheduleId: occ.schedule.id,
                  medicationId: occ.medication.id,
                  profileId: profileId,
                  scheduledAt: occ.scheduledAt,
                  timezoneId: Value(tzId),
                  status: initialStatus.code,
                  createdAt: current,
                  updatedAt: current,
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }
      }

      // 2. Passe à `missed` toute prise pending/snoozed dont le délai est dépassé
      final openLogs =
          await (_db.select(_db.intakeLogs)..where(
                (t) =>
                    t.profileId.equals(profileId) &
                    t.status.isIn([
                      IntakeStatus.pending.code,
                      IntakeStatus.snoozed.code,
                    ]),
              ))
              .get();

      for (final log in openLogs) {
        final resolved = ReminderCalculator.resolveEffectiveStatus(
          currentStatus: IntakeStatus.fromCode(log.status),
          scheduledAt: log.scheduledAt,
          snoozedUntil: log.snoozedUntil,
          now: current,
          missedDelayMinutes: missedDelayMinutes,
        );
        if (resolved == IntakeStatus.missed) {
          await (_db.update(
            _db.intakeLogs,
          )..where((t) => t.id.equals(log.id))).write(
            IntakeLogsCompanion(
              status: Value(IntakeStatus.missed.code),
              updatedAt: Value(current),
            ),
          );
        }
      }
    });

    // 3. Planifie les notifications locales sur une fenêtre glissante de 14 jours
    final todayStart = DateTime(current.year, current.month, current.day);
    final recentLogs = await _loadIntakeEntities(
      profileId: profileId,
      from: todayStart,
    );

    final payloads = ReminderCalculator.buildUpcomingReminders(
      medications: meds,
      existingLogs: recentLogs,
      now: current,
      horizonDays: 14,
    );
    await _notifications.syncScheduledReminders(payloads);
  }

  @override
  Stream<List<IntakeLogEntity>> watchIntakesForDay({
    required String profileId,
    required DateTime day,
  }) {
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day, 23, 59, 59, 999);

    final query =
        _db.select(_db.intakeLogs).join([
            innerJoin(
              _db.medications,
              _db.medications.id.equalsExp(_db.intakeLogs.medicationId),
            ),
            innerJoin(
              _db.medicationSchedules,
              _db.medicationSchedules.id.equalsExp(_db.intakeLogs.scheduleId),
            ),
          ])
          ..where(
            _db.intakeLogs.profileId.equals(profileId) &
                _db.intakeLogs.scheduledAt.isBiggerOrEqualValue(start) &
                _db.intakeLogs.scheduledAt.isSmallerOrEqualValue(end),
          )
          ..orderBy([OrderingTerm.asc(_db.intakeLogs.scheduledAt)]);

    return query.watch().map((rows) => rows.map(_mapJoinedIntake).toList());
  }

  @override
  Stream<List<IntakeLogEntity>> watchIntakeHistory({
    required String profileId,
    String? medicationId,
    int limit = 200,
  }) {
    final query = _db.select(_db.intakeLogs).join([
      innerJoin(
        _db.medications,
        _db.medications.id.equalsExp(_db.intakeLogs.medicationId),
      ),
      innerJoin(
        _db.medicationSchedules,
        _db.medicationSchedules.id.equalsExp(_db.intakeLogs.scheduleId),
      ),
    ]);

    Expression<bool> predicate = _db.intakeLogs.profileId.equals(profileId);
    if (medicationId != null) {
      predicate = predicate & _db.intakeLogs.medicationId.equals(medicationId);
    }

    query
      ..where(predicate)
      ..orderBy([OrderingTerm.desc(_db.intakeLogs.scheduledAt)])
      ..limit(limit);

    return query.watch().map((rows) => rows.map(_mapJoinedIntake).toList());
  }

  @override
  Future<void> markIntakeTaken(String intakeId, {DateTime? now}) async {
    final ts = now ?? DateTime.now();
    await (_db.update(
      _db.intakeLogs,
    )..where((t) => t.id.equals(intakeId))).write(
      IntakeLogsCompanion(
        status: Value(IntakeStatus.taken.code),
        actionAt: Value(ts),
        snoozedUntil: const Value(null),
        updatedAt: Value(ts),
      ),
    );
  }

  @override
  Future<void> snoozeIntake(
    String intakeId, {
    required int minutes,
    DateTime? now,
  }) async {
    if (minutes <= 0 || minutes > 240) {
      throw const ValidationFailure('Durée de report invalide.');
    }
    final ts = now ?? DateTime.now();
    final snoozeTarget = ts.add(Duration(minutes: minutes));
    await (_db.update(
      _db.intakeLogs,
    )..where((t) => t.id.equals(intakeId))).write(
      IntakeLogsCompanion(
        status: Value(IntakeStatus.snoozed.code),
        actionAt: Value(ts),
        snoozedUntil: Value(snoozeTarget),
        updatedAt: Value(ts),
      ),
    );
  }

  @override
  Future<void> markIntakeSkipped(String intakeId, {DateTime? now}) async {
    final ts = now ?? DateTime.now();
    await (_db.update(
      _db.intakeLogs,
    )..where((t) => t.id.equals(intakeId))).write(
      IntakeLogsCompanion(
        status: Value(IntakeStatus.skipped.code),
        actionAt: Value(ts),
        snoozedUntil: const Value(null),
        updatedAt: Value(ts),
      ),
    );
  }

  @override
  Future<void> resetIntake(String intakeId, {DateTime? now}) async {
    await (_db.update(
      _db.intakeLogs,
    )..where((t) => t.id.equals(intakeId))).write(
      IntakeLogsCompanion(
        status: Value(IntakeStatus.pending.code),
        actionAt: const Value(null),
        snoozedUntil: const Value(null),
        updatedAt: Value(now ?? DateTime.now()),
      ),
    );
  }

  Future<List<IntakeLogEntity>> _loadIntakeEntities({
    required String profileId,
    required DateTime from,
  }) async {
    final query =
        _db.select(_db.intakeLogs).join([
          innerJoin(
            _db.medications,
            _db.medications.id.equalsExp(_db.intakeLogs.medicationId),
          ),
          innerJoin(
            _db.medicationSchedules,
            _db.medicationSchedules.id.equalsExp(_db.intakeLogs.scheduleId),
          ),
        ])..where(
          _db.intakeLogs.profileId.equals(profileId) &
              _db.intakeLogs.scheduledAt.isBiggerOrEqualValue(from),
        );
    final rows = await query.get();
    return rows.map(_mapJoinedIntake).toList();
  }

  IntakeLogEntity _mapJoinedIntake(TypedResult row) {
    final log = row.readTable(_db.intakeLogs);
    final med = row.readTable(_db.medications);
    final sched = row.readTable(_db.medicationSchedules);
    return IntakeLogEntity(
      id: log.id,
      scheduleId: log.scheduleId,
      medicationId: log.medicationId,
      profileId: log.profileId,
      medicationName: med.name,
      dosageText: med.dosageText,
      doseQuantityText: sched.doseQuantityText,
      scheduledAt: log.scheduledAt,
      timezoneId: log.timezoneId,
      status: IntakeStatus.fromCode(log.status),
      actionAt: log.actionAt,
      snoozedUntil: log.snoozedUntil,
      note: log.note,
    );
  }

  static String? _cleanOpt(String? raw) {
    final t = raw?.trim();
    return (t == null || t.isEmpty) ? null : t;
  }

  static MedicationScheduleEntity _mapSchedule(MedicationSchedule row) {
    return MedicationScheduleEntity(
      id: row.id,
      medicationId: row.medicationId,
      timeOfDayMinutes: row.timeOfDayMinutes,
      recurrenceType: ScheduleRecurrenceType.fromCode(row.recurrenceType),
      weekdaysMask: row.weekdaysMask,
      intervalDays: row.intervalDays,
      doseQuantityText: row.doseQuantityText,
      isEnabled: row.isEnabled,
    );
  }

  static MedicationEntity _mapMedication(
    Medication row,
    List<MedicationScheduleEntity> schedules,
  ) {
    return MedicationEntity(
      id: row.id,
      profileId: row.profileId,
      sourcePrescriptionId: row.sourcePrescriptionId,
      name: row.name,
      dciOrGeneric: row.dciOrGeneric,
      dosageText: row.dosageText,
      form: MedicationForm.fromCode(row.form),
      instructions: row.instructions,
      startDate: row.startDate,
      endDate: row.endDate,
      isActive: row.isActive,
      privateNotification: row.privateNotification,
      schedules: schedules,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
