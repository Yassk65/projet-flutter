import 'package:drift/drift.dart';
import 'package:sante_faso/core/database/app_database.dart';
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/features/profile/domain/patient_profile.dart';
import 'package:sante_faso/features/profile/domain/profile_repository.dart';
import 'package:uuid/uuid.dart';

class DriftProfileRepository implements ProfileRepository {
  DriftProfileRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  @override
  Stream<PatientProfileEntity?> watchPrimaryProfile() {
    final profileQuery = (_db.select(_db.patientProfiles)
          ..where((t) => t.isPrimary.equals(true) & t.deletedAt.isNull())
          ..limit(1))
        .watchSingleOrNull();

    return profileQuery.asyncMap((row) async {
      if (row == null) return null;
      final condRows = await (_db.select(
        _db.patientConditions,
      )..where((c) => c.profileId.equals(row.id))).get();
      return _mapProfile(row, condRows);
    });
  }

  @override
  Future<PatientProfileEntity?> getPrimaryProfile() async {
    final row =
        await (_db.select(_db.patientProfiles)
              ..where((t) => t.isPrimary.equals(true) & t.deletedAt.isNull())
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return null;
    final condRows = await (_db.select(
      _db.patientConditions,
    )..where((c) => c.profileId.equals(row.id))).get();
    return _mapProfile(row, condRows);
  }

  @override
  Future<PatientProfileEntity> upsertPrimaryProfile({
    required String displayName,
    int? birthYear,
    String? sex,
    String? emergencyContactName,
    String? emergencyContactPhone,
    required List<ChronicConditionCode> conditions,
    String? otherConditionLabel,
  }) async {
    final cleanedName = displayName.trim();
    if (cleanedName.isEmpty) {
      throw const ValidationFailure('Le nom du patient est obligatoire.');
    }
    final currentYear = DateTime.now().year;
    if (birthYear != null && (birthYear < 1900 || birthYear > currentYear)) {
      throw ValidationFailure(
        'Année de naissance invalide (entre 1900 et $currentYear).',
      );
    }

    final now = DateTime.now();
    final existing = await getPrimaryProfile();
    final profileId = existing?.id ?? _uuid.v4();

    await _db.transaction(() async {
      if (existing == null) {
        await _db
            .into(_db.patientProfiles)
            .insert(
              PatientProfilesCompanion.insert(
                id: profileId,
                displayName: cleanedName,
                birthYear: Value(birthYear),
                sex: Value(sex),
                emergencyContactName: Value(_cleanOptional(emergencyContactName)),
                emergencyContactPhone: Value(
                  _cleanOptional(emergencyContactPhone),
                ),
                createdAt: now,
                updatedAt: now,
              ),
            );
      } else {
        await (_db.update(
          _db.patientProfiles,
        )..where((t) => t.id.equals(profileId))).write(
          PatientProfilesCompanion(
            displayName: Value(cleanedName),
            birthYear: Value(birthYear),
            sex: Value(sex),
            emergencyContactName: Value(_cleanOptional(emergencyContactName)),
            emergencyContactPhone: Value(_cleanOptional(emergencyContactPhone)),
            updatedAt: Value(now),
          ),
        );
      }

      await (_db.delete(
        _db.patientConditions,
      )..where((c) => c.profileId.equals(profileId))).go();

      final uniqueCodes = conditions.toSet();
      for (final code in uniqueCodes) {
        await _db
            .into(_db.patientConditions)
            .insert(
              PatientConditionsCompanion.insert(
                id: _uuid.v4(),
                profileId: profileId,
                conditionCode: code.code,
                customLabel: Value(
                  code == ChronicConditionCode.other
                      ? _cleanOptional(otherConditionLabel)
                      : null,
                ),
                createdAt: now,
                updatedAt: now,
              ),
            );
      }
    });

    final saved = await getPrimaryProfile();
    if (saved == null) {
      throw const DatabaseFailure('profile_save_failed');
    }
    return saved;
  }

  @override
  Future<void> updatePreferences({
    required String profileId,
    GlucoseDisplayUnit? preferredGlucoseUnit,
    String? themeMode,
    int? autoLockSeconds,
    int? missedDelayMinutes,
  }) async {
    if (missedDelayMinutes != null &&
        (missedDelayMinutes < 15 || missedDelayMinutes > 720)) {
      throw const ValidationFailure(
        'Le délai avant « Oublié » doit être compris entre 15 minutes et 12 heures.',
      );
    }

    await (_db.update(
      _db.patientProfiles,
    )..where((t) => t.id.equals(profileId))).write(
      PatientProfilesCompanion(
        preferredGlucoseUnit: preferredGlucoseUnit != null
            ? Value(preferredGlucoseUnit.code)
            : const Value.absent(),
        themeMode: themeMode != null ? Value(themeMode) : const Value.absent(),
        autoLockSeconds: autoLockSeconds != null
            ? Value(autoLockSeconds)
            : const Value.absent(),
        missedDelayMinutes: missedDelayMinutes != null
            ? Value(missedDelayMinutes)
            : const Value.absent(),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<List<MedicalReferenceEntity>> listMedicalReferences({
    String locale = 'fr',
  }) async {
    final rows =
        await (_db.select(_db.medicalReferences)
              ..where((t) => t.locale.equals(locale))
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    return rows
        .map(
          (r) => MedicalReferenceEntity(
            id: r.id,
            category: r.category,
            topicCode: r.topicCode,
            locale: r.locale,
            title: r.title,
            summary: r.summary,
            sourceName: r.sourceName,
            sourceUrl: r.sourceUrl,
            sourceDate: r.sourceDate,
          ),
        )
        .toList();
  }

  static String? _cleanOptional(String? input) {
    final t = input?.trim();
    return (t == null || t.isEmpty) ? null : t;
  }

  static PatientProfileEntity _mapProfile(
    PatientProfile row,
    List<PatientCondition> conds,
  ) {
    return PatientProfileEntity(
      id: row.id,
      displayName: row.displayName,
      birthYear: row.birthYear,
      sex: row.sex,
      languageCode: row.languageCode,
      preferredGlucoseUnit: GlucoseDisplayUnit.fromCode(
        row.preferredGlucoseUnit,
      ),
      emergencyContactName: row.emergencyContactName,
      emergencyContactPhone: row.emergencyContactPhone,
      isPrimary: row.isPrimary,
      missedDelayMinutes: row.missedDelayMinutes,
      autoLockSeconds: row.autoLockSeconds,
      themeMode: row.themeMode,
      conditions: conds
          .map(
            (c) => PatientConditionItem(
              id: c.id,
              code: ChronicConditionCode.fromCode(c.conditionCode),
              customLabel: c.customLabel,
            ),
          )
          .toList(),
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
