import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/features/profile/domain/patient_profile.dart';

/// Contrôle uniquement les valeurs physiquement impossibles (erreurs de saisie).
/// NE POSE AUCUN DIAGNOSTIC et n'interprète jamais une valeur comme normale ou anormale.
class HealthLogValidator {
  const HealthLogValidator._();

  static void validateBloodPressure({
    required int systolic,
    required int diastolic,
    int? pulse,
  }) {
    if (systolic < 40 || systolic > 300) {
      throw const ValidationFailure(
        'Tension systolique hors plage possible (40 à 300 mmHg). Vérifiez votre saisie.',
      );
    }
    if (diastolic < 20 || diastolic > 200) {
      throw const ValidationFailure(
        'Tension diastolique hors plage possible (20 à 200 mmHg). Vérifiez votre saisie.',
      );
    }
    if (systolic <= diastolic) {
      throw const ValidationFailure(
        'La valeur systolique doit être supérieure à la valeur diastolique.',
      );
    }
    if (pulse != null && (pulse < 25 || pulse > 260)) {
      throw const ValidationFailure(
        'Pouls hors plage possible (25 à 260 bpm). Vérifiez votre saisie.',
      );
    }
  }

  /// Valide la glycémie et retourne la valeur normalisée en `mg/dL`.
  static double validateAndNormalizeGlucose({
    required double inputValue,
    required GlucoseDisplayUnit inputUnit,
  }) {
    if (inputValue.isNaN || inputValue.isInfinite || inputValue <= 0) {
      throw const ValidationFailure(
        'La glycémie doit être supérieure à zéro.',
      );
    }
    final mgDl = inputUnit.toMgDl(inputValue);
    if (mgDl < 10.0 || mgDl > 1200.0) {
      final minDisplay = inputUnit.formatFromMgDl(10.0);
      final maxDisplay = inputUnit.formatFromMgDl(1200.0);
      throw ValidationFailure(
        'Valeur hors plage possible ($minDisplay à $maxDisplay). Vérifiez l\'unité sélectionnée.',
      );
    }
    return mgDl;
  }

  static void validateSymptom({
    required String label,
    required int severity,
  }) {
    if (label.trim().isEmpty) {
      throw const ValidationFailure('Décrivez le symptôme observé.');
    }
    if (severity < 1 || severity > 5) {
      throw const ValidationFailure(
        'La gravité doit être comprise entre 1 et 5.',
      );
    }
  }
}
