import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sante_faso/core/providers/core_providers.dart';
import 'package:sante_faso/features/health_log/data/drift_health_log_repository.dart';
import 'package:sante_faso/features/health_log/domain/health_log_entities.dart';
import 'package:sante_faso/features/health_log/domain/health_log_repository.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';

final healthLogRepositoryProvider = FutureProvider<HealthLogRepository>((
  ref,
) async {
  final db = await ref.watch(appDatabaseProvider.future);
  return DriftHealthLogRepository(db);
});

class HealthLogFilter {
  const HealthLogFilter({this.type, this.rangeDays = 30});

  final HealthMeasurementType? type;
  final int rangeDays; // 7, 30 ou 90

  @override
  bool operator ==(Object other) =>
      other is HealthLogFilter &&
      other.type == type &&
      other.rangeDays == rangeDays;

  @override
  int get hashCode => Object.hash(type, rangeDays);
}

final healthMeasurementsProvider =
    StreamProvider.family<List<HealthMeasurementEntity>, HealthLogFilter>((
      ref,
      filter,
    ) async* {
      final profile = ref.watch(primaryProfileProvider).value;
      if (profile == null) {
        yield const [];
        return;
      }
      final repo = await ref.watch(healthLogRepositoryProvider.future);
      final since = DateTime.now().subtract(Duration(days: filter.rangeDays));
      yield* repo.watchMeasurements(
        profileId: profile.id,
        typeFilter: filter.type,
        since: since,
      );
    });
