import 'package:flutter_test/flutter_test.dart';
import 'package:sante_faso/core/database/app_database.dart';
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/features/health_log/data/drift_health_log_repository.dart';
import 'package:sante_faso/features/health_log/domain/health_log_entities.dart';
import 'package:sante_faso/features/health_log/domain/health_log_validator.dart';
import 'package:sante_faso/features/profile/data/drift_profile_repository.dart';
import 'package:sante_faso/features/profile/domain/patient_profile.dart';

void main() {
  group('HealthLogValidator (plausibilité sans diagnostic)', () {
    test('rejette les valeurs de tension impossibles', () {
      expect(
        () => HealthLogValidator.validateBloodPressure(
          systolic: 120,
          diastolic: 80,
          pulse: 72,
        ),
        returnsNormally,
      );
      expect(
        () => HealthLogValidator.validateBloodPressure(
          systolic: 80,
          diastolic: 120,
        ),
        throwsA(isA<ValidationFailure>()),
      );
      expect(
        () => HealthLogValidator.validateBloodPressure(
          systolic: 500,
          diastolic: 80,
        ),
        throwsA(isA<ValidationFailure>()),
      );
      expect(
        () => HealthLogValidator.validateBloodPressure(
          systolic: 120,
          diastolic: 80,
          pulse: 10,
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('normalise la glycémie en mg/dL et rejette les valeurs impossibles', () {
      final fromGL = HealthLogValidator.validateAndNormalizeGlucose(
        inputValue: 1.25,
        inputUnit: GlucoseDisplayUnit.gPerL,
      );
      expect(fromGL, closeTo(125.0, 0.01));

      expect(
        () => HealthLogValidator.validateAndNormalizeGlucose(
          inputValue: -1.0,
          inputUnit: GlucoseDisplayUnit.gPerL,
        ),
        throwsA(isA<ValidationFailure>()),
      );
      expect(
        () => HealthLogValidator.validateAndNormalizeGlucose(
          inputValue: 50.0, // 50 g/L = 5000 mg/dL impossible
          inputUnit: GlucoseDisplayUnit.gPerL,
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('valide la gravité des symptômes de 1 à 5', () {
      expect(
        () => HealthLogValidator.validateSymptom(label: 'Fièvre', severity: 3),
        returnsNormally,
      );
      expect(
        () => HealthLogValidator.validateSymptom(label: '', severity: 3),
        throwsA(isA<ValidationFailure>()),
      );
      expect(
        () => HealthLogValidator.validateSymptom(label: 'Fièvre', severity: 6),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('DriftHealthLogRepository', () {
    test('enregistre tension, glycémie (normalisée mg/dL) et symptômes puis filtre et supprime', () async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);

      final profile = await DriftProfileRepository(db).upsertPrimaryProfile(
        displayName: 'Mariam Sawadogo',
        conditions: [ChronicConditionCode.diabetes],
      );
      final repo = DriftHealthLogRepository(db);
      final now = DateTime(2026, 12, 23, 8, 30);

      await repo.addBloodPressure(
        profileId: profile.id,
        systolicMmhg: 135,
        diastolicMmhg: 85,
        pulseBpm: 76,
        measuredAt: now,
      );
      final glu = await repo.addBloodGlucose(
        profileId: profile.id,
        inputValue: 1.15,
        inputUnit: GlucoseDisplayUnit.gPerL,
        context: GlucoseContext.fasting,
        measuredAt: now.add(const Duration(minutes: 10)),
      );
      await repo.addSymptom(
        profileId: profile.id,
        label: 'Maux de tête',
        severity: 2,
        measuredAt: now.add(const Duration(minutes: 20)),
      );

      expect(glu.glucoseMgDl, closeTo(115.0, 0.01));

      final all = await repo.listAllMeasurements(profile.id);
      expect(all.length, equals(3));

      final onlyGlucose = await repo
          .watchMeasurements(
            profileId: profile.id,
            typeFilter: HealthMeasurementType.bloodGlucose,
          )
          .first;
      expect(onlyGlucose.length, equals(1));
      expect(
        onlyGlucose.first.primaryDisplayValue(GlucoseDisplayUnit.gPerL),
        contains('1.15 g/L'),
      );

      await repo.deleteMeasurement(glu.id);
      final afterDelete = await repo.listAllMeasurements(profile.id);
      expect(afterDelete.length, equals(2));
    });
  });
}
