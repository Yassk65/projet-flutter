import 'package:sante_faso/features/health_log/domain/health_log_entities.dart';
import 'package:sante_faso/features/profile/domain/patient_profile.dart';

abstract interface class HealthLogRepository {
  Stream<List<HealthMeasurementEntity>> watchMeasurements({
    required String profileId,
    HealthMeasurementType? typeFilter,
    DateTime? since,
    int limit = 500,
  });

  Future<List<HealthMeasurementEntity>> listAllMeasurements(String profileId);

  Future<HealthMeasurementEntity> addBloodPressure({
    required String profileId,
    required int systolicMmhg,
    required int diastolicMmhg,
    int? pulseBpm,
    required DateTime measuredAt,
    String? note,
  });

  Future<HealthMeasurementEntity> addBloodGlucose({
    required String profileId,
    required double inputValue,
    required GlucoseDisplayUnit inputUnit,
    required GlucoseContext context,
    required DateTime measuredAt,
    String? note,
  });

  Future<HealthMeasurementEntity> addSymptom({
    required String profileId,
    required String label,
    required int severity,
    required DateTime measuredAt,
    String? note,
  });

  Future<void> deleteMeasurement(String id);
}
