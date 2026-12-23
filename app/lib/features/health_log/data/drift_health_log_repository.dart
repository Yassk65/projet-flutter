import 'package:drift/drift.dart';
import 'package:sante_faso/core/database/app_database.dart';
import 'package:sante_faso/features/health_log/domain/health_log_entities.dart';
import 'package:sante_faso/features/health_log/domain/health_log_repository.dart';
import 'package:sante_faso/features/health_log/domain/health_log_validator.dart';
import 'package:sante_faso/features/profile/domain/patient_profile.dart';
import 'package:uuid/uuid.dart';

class DriftHealthLogRepository implements HealthLogRepository {
  DriftHealthLogRepository(this._db, {Uuid? uuid})
    : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  @override
  Stream<List<HealthMeasurementEntity>> watchMeasurements({
    required String profileId,
    HealthMeasurementType? typeFilter,
    DateTime? since,
    int limit = 500,
  }) {
    final query = _db.select(_db.healthMeasurements);
    query.where((t) {
      Expression<bool> pred =
          t.profileId.equals(profileId) & t.deletedAt.isNull();
      if (typeFilter != null) {
        pred = pred & t.type.equals(typeFilter.code);
      }
      if (since != null) {
        pred = pred & t.measuredAt.isBiggerOrEqualValue(since);
      }
      return pred;
    });
    query
      ..orderBy([(t) => OrderingTerm.desc(t.measuredAt)])
      ..limit(limit);

    return query.watch().map((rows) => rows.map(_mapRow).toList());
  }

  @override
  Future<List<HealthMeasurementEntity>> listAllMeasurements(
    String profileId,
  ) async {
    final rows = await (_db.select(_db.healthMeasurements)
          ..where((t) => t.profileId.equals(profileId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.measuredAt)]))
        .get();
    return rows.map(_mapRow).toList();
  }

  @override
  Future<HealthMeasurementEntity> addBloodPressure({
    required String profileId,
    required int systolicMmhg,
    required int diastolicMmhg,
    int? pulseBpm,
    required DateTime measuredAt,
    String? note,
  }) async {
    HealthLogValidator.validateBloodPressure(
      systolic: systolicMmhg,
      diastolic: diastolicMmhg,
      pulse: pulseBpm,
    );
    final now = DateTime.now();
    final id = _uuid.v4();
    final cleanedNote = _cleanOpt(note);

    await _db.into(_db.healthMeasurements).insert(
      HealthMeasurementsCompanion.insert(
        id: id,
        profileId: profileId,
        type: HealthMeasurementType.bloodPressure.code,
        measuredAt: measuredAt,
        systolicMmhg: Value(systolicMmhg),
        diastolicMmhg: Value(diastolicMmhg),
        pulseBpm: Value(pulseBpm),
        note: Value(cleanedNote),
        createdAt: now,
        updatedAt: now,
      ),
    );

    return HealthMeasurementEntity(
      id: id,
      profileId: profileId,
      type: HealthMeasurementType.bloodPressure,
      measuredAt: measuredAt,
      systolicMmhg: systolicMmhg,
      diastolicMmhg: diastolicMmhg,
      pulseBpm: pulseBpm,
      note: cleanedNote,
      createdAt: now,
    );
  }

  @override
  Future<HealthMeasurementEntity> addBloodGlucose({
    required String profileId,
    required double inputValue,
    required GlucoseDisplayUnit inputUnit,
    required GlucoseContext context,
    required DateTime measuredAt,
    String? note,
  }) async {
    final mgDl = HealthLogValidator.validateAndNormalizeGlucose(
      inputValue: inputValue,
      inputUnit: inputUnit,
    );
    final now = DateTime.now();
    final id = _uuid.v4();
    final cleanedNote = _cleanOpt(note);

    await _db.into(_db.healthMeasurements).insert(
      HealthMeasurementsCompanion.insert(
        id: id,
        profileId: profileId,
        type: HealthMeasurementType.bloodGlucose.code,
        measuredAt: measuredAt,
        glucoseMgDl: Value(mgDl),
        glucoseInputUnit: Value(inputUnit.code),
        glucoseContext: Value(context.code),
        note: Value(cleanedNote),
        createdAt: now,
        updatedAt: now,
      ),
    );

    return HealthMeasurementEntity(
      id: id,
      profileId: profileId,
      type: HealthMeasurementType.bloodGlucose,
      measuredAt: measuredAt,
      glucoseMgDl: mgDl,
      glucoseInputUnit: inputUnit,
      glucoseContext: context,
      note: cleanedNote,
      createdAt: now,
    );
  }

  @override
  Future<HealthMeasurementEntity> addSymptom({
    required String profileId,
    required String label,
    required int severity,
    required DateTime measuredAt,
    String? note,
  }) async {
    HealthLogValidator.validateSymptom(label: label, severity: severity);
    final now = DateTime.now();
    final id = _uuid.v4();
    final cleanedLabel = label.trim();
    final cleanedNote = _cleanOpt(note);

    await _db.into(_db.healthMeasurements).insert(
      HealthMeasurementsCompanion.insert(
        id: id,
        profileId: profileId,
        type: HealthMeasurementType.symptom.code,
        measuredAt: measuredAt,
        symptomLabel: Value(cleanedLabel),
        symptomSeverity: Value(severity),
        note: Value(cleanedNote),
        createdAt: now,
        updatedAt: now,
      ),
    );

    return HealthMeasurementEntity(
      id: id,
      profileId: profileId,
      type: HealthMeasurementType.symptom,
      measuredAt: measuredAt,
      symptomLabel: cleanedLabel,
      symptomSeverity: severity,
      note: cleanedNote,
      createdAt: now,
    );
  }

  @override
  Future<void> deleteMeasurement(String id) async {
    await (_db.delete(
      _db.healthMeasurements,
    )..where((t) => t.id.equals(id))).go();
  }

  static String? _cleanOpt(String? raw) {
    final t = raw?.trim();
    return (t == null || t.isEmpty) ? null : t;
  }

  static HealthMeasurementEntity _mapRow(HealthMeasurement r) {
    return HealthMeasurementEntity(
      id: r.id,
      profileId: r.profileId,
      type: HealthMeasurementType.fromCode(r.type),
      measuredAt: r.measuredAt,
      systolicMmhg: r.systolicMmhg,
      diastolicMmhg: r.diastolicMmhg,
      pulseBpm: r.pulseBpm,
      glucoseMgDl: r.glucoseMgDl,
      glucoseInputUnit: r.glucoseInputUnit == null
          ? null
          : GlucoseDisplayUnit.fromCode(r.glucoseInputUnit!),
      glucoseContext: r.glucoseContext == null
          ? null
          : GlucoseContext.fromCode(r.glucoseContext),
      symptomCode: r.symptomCode,
      symptomLabel: r.symptomLabel,
      symptomSeverity: r.symptomSeverity,
      note: r.note,
      createdAt: r.createdAt,
    );
  }
}
