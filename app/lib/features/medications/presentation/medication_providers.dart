import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sante_faso/core/providers/core_providers.dart';
import 'package:sante_faso/core/services/device_channel.dart';
import 'package:sante_faso/core/services/notification_service.dart';
import 'package:sante_faso/features/medications/data/drift_medication_repository.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';
import 'package:sante_faso/features/medications/domain/medication_repository.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';

final medicationRepositoryProvider = FutureProvider<MedicationRepository>((
  ref,
) async {
  final db = await ref.watch(appDatabaseProvider.future);
  final notifs = ref.watch(notificationServiceProvider);
  return DriftMedicationRepository(db, notifs);
});

final medicationsListProvider = StreamProvider<List<MedicationEntity>>((
  ref,
) async* {
  final profile = ref.watch(primaryProfileProvider).value;
  if (profile == null) {
    yield const [];
    return;
  }
  final repo = await ref.watch(medicationRepositoryProvider.future);
  yield* repo.watchMedications(profile.id);
});

final todayIntakesProvider = StreamProvider<List<IntakeLogEntity>>((
  ref,
) async* {
  final profile = ref.watch(primaryProfileProvider).value;
  if (profile == null) {
    yield const [];
    return;
  }
  final repo = await ref.watch(medicationRepositoryProvider.future);
  await repo.reconcileAndSyncReminders(
    profileId: profile.id,
    missedDelayMinutes: profile.missedDelayMinutes,
  );
  yield* repo.watchIntakesForDay(profileId: profile.id, day: DateTime.now());
});

final intakeHistoryProvider =
    StreamProvider.family<List<IntakeLogEntity>, String?>((
      ref,
      medicationId,
    ) async* {
      final profile = ref.watch(primaryProfileProvider).value;
      if (profile == null) {
        yield const [];
        return;
      }
      final repo = await ref.watch(medicationRepositoryProvider.future);
      yield* repo.watchIntakeHistory(
        profileId: profile.id,
        medicationId: medicationId,
      );
    });

final notificationPermissionStatusProvider =
    FutureProvider<NotificationPermissionStatus>((ref) async {
      return ref.watch(notificationServiceProvider).checkPermissions();
    });

final deviceInfoProvider = FutureProvider<DeviceInfoSnapshot>((ref) async {
  return ref.watch(deviceChannelProvider).getDeviceInfo();
});
