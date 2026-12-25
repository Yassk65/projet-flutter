import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sante_faso/core/network/backend_api_client.dart';
import 'package:sante_faso/core/providers/core_providers.dart';
import 'package:sante_faso/features/medications/presentation/medication_providers.dart';
import 'package:sante_faso/features/prescriptions/data/drift_prescription_repository.dart';
import 'package:sante_faso/features/prescriptions/domain/prescription_entities.dart';
import 'package:sante_faso/features/prescriptions/domain/prescription_repository.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';

final backendApiClientProvider = Provider<BackendApiClient>((ref) {
  return DioBackendApiClient(ref.watch(secureKvStoreProvider));
});

final prescriptionRepositoryProvider = FutureProvider<PrescriptionRepository>((
  ref,
) async {
  final db = await ref.watch(appDatabaseProvider.future);
  final medRepo = await ref.watch(medicationRepositoryProvider.future);
  return DriftPrescriptionRepository(
    db,
    ref.watch(photoCipherProvider),
    ref.watch(backendApiClientProvider),
    medRepo,
  );
});

final prescriptionsListProvider = StreamProvider<List<PrescriptionEntity>>((
  ref,
) async* {
  final profile = ref.watch(primaryProfileProvider).value;
  if (profile == null) {
    yield const [];
    return;
  }
  final repo = await ref.watch(prescriptionRepositoryProvider.future);
  yield* repo.watchPrescriptions(profile.id);
});

final consentsListProvider = StreamProvider<List<ConsentRecordEntity>>((
  ref,
) async* {
  final profile = ref.watch(primaryProfileProvider).value;
  if (profile == null) {
    yield const [];
    return;
  }
  final repo = await ref.watch(prescriptionRepositoryProvider.future);
  yield* repo.watchConsents(profile.id);
});

final signedInIdentifierProvider = FutureProvider<String?>((ref) async {
  return ref.watch(backendApiClientProvider).getSignedInIdentifier();
});

/// Pas de nouvel essai automatique : hors ligne, l'utilisateur relance lui-même.
final backendHealthProvider = FutureProvider<BackendHealthInfo>(
  (ref) => ref.watch(backendApiClientProvider).fetchHealth(),
  retry: (_, _) => null,
);
