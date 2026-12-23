import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sante_faso/core/providers/core_providers.dart';
import 'package:sante_faso/features/profile/data/drift_profile_repository.dart';
import 'package:sante_faso/features/profile/domain/patient_profile.dart';
import 'package:sante_faso/features/profile/domain/profile_repository.dart';

final profileRepositoryProvider = FutureProvider<ProfileRepository>((
  ref,
) async {
  final db = await ref.watch(appDatabaseProvider.future);
  return DriftProfileRepository(db);
});

final primaryProfileProvider = StreamProvider<PatientProfileEntity?>((
  ref,
) async* {
  final repo = await ref.watch(profileRepositoryProvider.future);
  yield* repo.watchPrimaryProfile();
});

final themeModeProvider = Provider<ThemeMode>((ref) {
  final profile = ref.watch(primaryProfileProvider).value;
  return parseThemeMode(profile?.themeMode ?? 'system');
});

final medicalReferencesProvider = FutureProvider<List<MedicalReferenceEntity>>((
  ref,
) async {
  final repo = await ref.watch(profileRepositoryProvider.future);
  return repo.listMedicalReferences(locale: 'fr');
});
