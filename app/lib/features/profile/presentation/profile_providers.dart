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

/// Mode plein soleil : thème à contraste maximal et luminosité au maximum.
final sunModeProvider = Provider<bool>(
  (ref) => ref.watch(primaryProfileProvider).value?.themeMode == sunThemeMode,
);

/// Thème à retrouver en quittant le mode plein soleil.
String _themeBeforeSun = 'system';

Future<void> toggleSunMode(WidgetRef ref) async {
  final profile = ref.read(primaryProfileProvider).value;
  if (profile == null) return;
  final active = profile.themeMode == sunThemeMode;
  if (!active) _themeBeforeSun = profile.themeMode;
  final repo = await ref.read(profileRepositoryProvider.future);
  await repo.updatePreferences(
    profileId: profile.id,
    themeMode: active ? _themeBeforeSun : sunThemeMode,
  );
}

final medicalReferencesProvider = FutureProvider<List<MedicalReferenceEntity>>((
  ref,
) async {
  final repo = await ref.watch(profileRepositoryProvider.future);
  return repo.listMedicalReferences(locale: 'fr');
});
