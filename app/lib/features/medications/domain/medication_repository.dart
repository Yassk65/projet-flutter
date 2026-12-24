import 'package:sante_faso/features/medications/domain/medication_entities.dart';

abstract interface class MedicationRepository {
  Stream<List<MedicationEntity>> watchMedications(String profileId);
  Future<List<MedicationEntity>> listMedications(String profileId);
  Future<MedicationEntity?> getMedicationById(String medicationId);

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
  });

  Future<void> setMedicationActive({
    required String medicationId,
    required bool isActive,
  });

  Future<void> deleteMedication(String medicationId);

  /// Recalcule les prises du jour, passe les prises dépassées à `missed`
  /// selon `missedDelayMinutes`, et synchronise les rappels OS sur 14 jours.
  Future<void> reconcileAndSyncReminders({
    required String profileId,
    required int missedDelayMinutes,
    DateTime? now,
  });

  Stream<List<IntakeLogEntity>> watchIntakesForDay({
    required String profileId,
    required DateTime day,
  });

  Stream<List<IntakeLogEntity>> watchIntakeHistory({
    required String profileId,
    String? medicationId,
    int limit = 200,
  });

  Future<void> markIntakeTaken(String intakeId, {DateTime? now});
  Future<void> snoozeIntake(
    String intakeId, {
    required int minutes,
    DateTime? now,
  });
  Future<void> markIntakeSkipped(String intakeId, {DateTime? now});

  /// Annule une réponse donnée par erreur : la prise redevient « À prendre ».
  Future<void> resetIntake(String intakeId, {DateTime? now});
}
