import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sante_faso/features/health_log/presentation/health_log_providers.dart';
import 'package:sante_faso/features/medications/presentation/medication_providers.dart';
import 'package:sante_faso/features/prescriptions/presentation/prescription_providers.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';
import 'package:sante_faso/features/settings_export/data/patient_data_exporter.dart';

final patientDataExporterProvider = FutureProvider<PatientDataExporter>((
  ref,
) async {
  final profileRepo = await ref.watch(profileRepositoryProvider.future);
  final medRepo = await ref.watch(medicationRepositoryProvider.future);
  final healthRepo = await ref.watch(healthLogRepositoryProvider.future);
  final presRepo = await ref.watch(prescriptionRepositoryProvider.future);

  return PatientDataExporter(
    profileRepository: profileRepo,
    medicationRepository: medRepo,
    healthLogRepository: healthRepo,
    prescriptionRepository: presRepo,
  );
});
