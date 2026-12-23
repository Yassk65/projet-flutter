import 'package:sante_faso/features/profile/domain/patient_profile.dart';

enum HealthMeasurementType {
  bloodPressure('blood_pressure', 'Tension'),
  bloodGlucose('blood_glucose', 'Glycémie'),
  symptom('symptom', 'Symptôme');

  const HealthMeasurementType(this.code, this.labelFr);

  final String code;
  final String labelFr;

  static HealthMeasurementType fromCode(String raw) {
    return HealthMeasurementType.values.firstWhere(
      (e) => e.code == raw,
      orElse: () => HealthMeasurementType.symptom,
    );
  }
}

enum GlucoseContext {
  fasting('fasting', 'À jeun'),
  postMeal('post_meal', 'Après repas'),
  other('other', 'Autre');

  const GlucoseContext(this.code, this.labelFr);

  final String code;
  final String labelFr;

  static GlucoseContext fromCode(String? raw) {
    return GlucoseContext.values.firstWhere(
      (e) => e.code == raw,
      orElse: () => GlucoseContext.other,
    );
  }
}

class HealthMeasurementEntity {
  const HealthMeasurementEntity({
    required this.id,
    required this.profileId,
    required this.type,
    required this.measuredAt,
    this.systolicMmhg,
    this.diastolicMmhg,
    this.pulseBpm,
    this.glucoseMgDl,
    this.glucoseInputUnit,
    this.glucoseContext,
    this.symptomCode,
    this.symptomLabel,
    this.symptomSeverity,
    this.note,
    required this.createdAt,
  });

  final String id;
  final String profileId;
  final HealthMeasurementType type;
  final DateTime measuredAt;

  // Tension
  final int? systolicMmhg;
  final int? diastolicMmhg;
  final int? pulseBpm;

  // Glycémie (toujours stockée normalisée en mg/dL)
  final double? glucoseMgDl;
  final GlucoseDisplayUnit? glucoseInputUnit;
  final GlucoseContext? glucoseContext;

  // Symptôme
  final String? symptomCode;
  final String? symptomLabel;
  final int? symptomSeverity;

  final String? note;
  final DateTime createdAt;

  String primaryDisplayValue(GlucoseDisplayUnit displayUnit) {
    switch (type) {
      case HealthMeasurementType.bloodPressure:
        final pulse = pulseBpm != null ? ' • Pouls $pulseBpm bpm' : '';
        return '$systolicMmhg/$diastolicMmhg mmHg$pulse';
      case HealthMeasurementType.bloodGlucose:
        if (glucoseMgDl == null) return '-';
        final ctx = glucoseContext != null ? ' (${glucoseContext!.labelFr})' : '';
        return '${displayUnit.formatFromMgDl(glucoseMgDl!)}$ctx';
      case HealthMeasurementType.symptom:
        return '${symptomLabel ?? 'Symptôme'} — Gravité ${symptomSeverity ?? 1}/5';
    }
  }
}

/// Pré-sélections non diagnostiques pour accélérer la saisie sur mobile.
const List<String> commonSymptomSuggestions = [
  'Douleur / crise',
  'Fièvre / frissons',
  'Maux de tête',
  'Vertiges',
  'Fatigue inhabituelle',
  'Essoufflement',
  'Palpitations',
  'Soif intense',
  'Nausées',
];
