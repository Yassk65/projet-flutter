import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sante_faso/core/providers/core_providers.dart';
import 'package:sante_faso/features/care_map/data/drift_care_map_repository.dart';
import 'package:sante_faso/features/care_map/domain/care_map_repository.dart';

final overpassClientProvider = Provider<OverpassClient>((ref) {
  return HttpOverpassClient();
});

final careMapRepositoryProvider = FutureProvider<CareMapRepository>((
  ref,
) async {
  final db = await ref.watch(appDatabaseProvider.future);
  return DriftCareMapRepository(db, ref.watch(overpassClientProvider));
});
