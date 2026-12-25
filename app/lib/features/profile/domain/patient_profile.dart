/// Pathologies chroniques suivies en priorité au Burkina Faso.
enum ChronicConditionCode {
  diabetes('diabetes', 'Diabète'),
  hypertension('hypertension', 'Hypertension artérielle'),
  sickleCell('sickle_cell', 'Drépanocytose'),
  recurrentMalaria('recurrent_malaria', 'Paludisme récurrent'),
  other('other', 'Autre');

  const ChronicConditionCode(this.code, this.labelFr);

  final String code;
  final String labelFr;

  static ChronicConditionCode fromCode(String raw) {
    return ChronicConditionCode.values.firstWhere(
      (e) => e.code == raw,
      orElse: () => ChronicConditionCode.other,
    );
  }
}

/// Unité d'affichage de la glycémie (`g/L` par défaut, stockage normalisé `mg/dL`).
enum GlucoseDisplayUnit {
  gPerL('g_l', 'g/L'),
  mgPerDl('mg_dl', 'mg/dL'),
  mmolPerL('mmol_l', 'mmol/L');

  const GlucoseDisplayUnit(this.code, this.symbol);

  final String code;
  final String symbol;

  static GlucoseDisplayUnit fromCode(String raw) {
    return GlucoseDisplayUnit.values.firstWhere(
      (e) => e.code == raw,
      orElse: () => GlucoseDisplayUnit.gPerL,
    );
  }

  /// Convertit une valeur saisie dans cette unité vers `mg/dL` (base canonique).
  double toMgDl(double value) {
    return switch (this) {
      GlucoseDisplayUnit.gPerL => value * 100.0,
      GlucoseDisplayUnit.mgPerDl => value,
      GlucoseDisplayUnit.mmolPerL => value * 18.0182,
    };
  }

  /// Convertit une valeur canonique en `mg/dL` vers cette unité d'affichage.
  double fromMgDl(double mgDl) {
    return switch (this) {
      GlucoseDisplayUnit.gPerL => mgDl / 100.0,
      GlucoseDisplayUnit.mgPerDl => mgDl,
      GlucoseDisplayUnit.mmolPerL => mgDl / 18.0182,
    };
  }

  /// Valeur affichée au patient, avec la virgule française : « 1,08 g/L ».
  String formatFromMgDl(double mgDl) {
    final v = fromMgDl(mgDl);
    return switch (this) {
      GlucoseDisplayUnit.gPerL =>
        '${v.toStringAsFixed(2).replaceAll('.', ',')} g/L',
      GlucoseDisplayUnit.mgPerDl => '${v.round()} mg/dL',
      GlucoseDisplayUnit.mmolPerL =>
        '${v.toStringAsFixed(1).replaceAll('.', ',')} mmol/L',
    };
  }
}

class PatientConditionItem {
  const PatientConditionItem({
    required this.id,
    required this.code,
    this.customLabel,
  });

  final String id;
  final ChronicConditionCode code;
  final String? customLabel;

  String get displayLabel =>
      code == ChronicConditionCode.other &&
          customLabel != null &&
          customLabel!.trim().isNotEmpty
      ? customLabel!.trim()
      : code.labelFr;
}

class PatientProfileEntity {
  const PatientProfileEntity({
    required this.id,
    required this.displayName,
    this.birthYear,
    this.sex,
    this.languageCode = 'fr',
    this.preferredGlucoseUnit = GlucoseDisplayUnit.gPerL,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.isPrimary = true,
    this.missedDelayMinutes = 120,
    this.autoLockSeconds = 60,
    this.themeMode = 'system',
    this.conditions = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String displayName;
  final int? birthYear;
  final String? sex;
  final String languageCode;
  final GlucoseDisplayUnit preferredGlucoseUnit;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final bool isPrimary;
  final int missedDelayMinutes;
  final int autoLockSeconds;
  final String themeMode;
  final List<PatientConditionItem> conditions;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class MedicalReferenceEntity {
  const MedicalReferenceEntity({
    required this.id,
    required this.category,
    required this.topicCode,
    required this.locale,
    required this.title,
    required this.summary,
    required this.sourceName,
    required this.sourceUrl,
    required this.sourceDate,
  });

  final String id;
  final String category;
  final String topicCode;
  final String locale;
  final String title;
  final String summary;
  final String sourceName;
  final String sourceUrl;
  final String sourceDate;
}
