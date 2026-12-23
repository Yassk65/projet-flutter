import 'package:sante_faso/features/profile/domain/patient_profile.dart';

abstract interface class ProfileRepository {
  Stream<PatientProfileEntity?> watchPrimaryProfile();
  Future<PatientProfileEntity?> getPrimaryProfile();

  Future<PatientProfileEntity> upsertPrimaryProfile({
    required String displayName,
    int? birthYear,
    String? sex,
    String? emergencyContactName,
    String? emergencyContactPhone,
    required List<ChronicConditionCode> conditions,
    String? otherConditionLabel,
  });

  Future<void> updatePreferences({
    required String profileId,
    GlucoseDisplayUnit? preferredGlucoseUnit,
    String? themeMode,
    int? autoLockSeconds,
    int? missedDelayMinutes,
  });

  Future<List<MedicalReferenceEntity>> listMedicalReferences({
    String locale = 'fr',
  });
}
