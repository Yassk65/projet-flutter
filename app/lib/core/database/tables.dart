import 'package:drift/drift.dart';

class PatientProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get displayName => text()();
  IntColumn get birthYear => integer().nullable()();
  TextColumn get sex => text().nullable()();
  TextColumn get languageCode => text().withDefault(const Constant('fr'))();
  TextColumn get preferredGlucoseUnit =>
      text().withDefault(const Constant('g_l'))();
  TextColumn get emergencyContactName => text().nullable()();
  TextColumn get emergencyContactPhone => text().nullable()();
  BoolColumn get isPrimary => boolean().withDefault(const Constant(true))();
  IntColumn get missedDelayMinutes =>
      integer().withDefault(const Constant(120))();
  IntColumn get autoLockSeconds => integer().withDefault(const Constant(60))();
  TextColumn get themeMode => text().withDefault(const Constant('system'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class PatientConditions extends Table {
  TextColumn get id => text()();
  TextColumn get profileId =>
      text().references(PatientProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get conditionCode => text()();
  TextColumn get customLabel => text().nullable()();
  IntColumn get diagnosedYear => integer().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class ConsentRecords extends Table {
  TextColumn get id => text()();
  TextColumn get profileId =>
      text().references(PatientProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get consentType => text()();
  TextColumn get consentVersion => text()();
  TextColumn get aiProviderName => text()();
  TextColumn get consentTextSnapshot => text()();
  BoolColumn get granted => boolean()();
  DateTimeColumn get grantedAt => dateTime()();
  DateTimeColumn get revokedAt => dateTime().nullable()();
  BoolColumn get syncedToServer =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class Prescriptions extends Table {
  TextColumn get id => text()();
  TextColumn get profileId =>
      text().references(PatientProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get encryptedImagePath => text().nullable()();
  TextColumn get imageSha256 => text().nullable()();
  TextColumn get status => text()();
  TextColumn get aiSummary => text().nullable()();
  TextColumn get aiDisclaimerText => text().nullable()();
  TextColumn get aiProviderLabel => text().nullable()();
  TextColumn get errorMessage => text().nullable()();
  TextColumn get consentRecordId => text()
      .nullable()
      .references(ConsentRecords, #id, onDelete: KeyAction.setNull)();
  DateTimeColumn get validatedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Medications extends Table {
  TextColumn get id => text()();
  TextColumn get profileId =>
      text().references(PatientProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get sourcePrescriptionId => text()
      .nullable()
      .references(Prescriptions, #id, onDelete: KeyAction.setNull)();
  TextColumn get name => text()();
  TextColumn get dciOrGeneric => text().nullable()();
  TextColumn get dosageText => text()();
  TextColumn get form => text().withDefault(const Constant('tablet'))();
  TextColumn get instructions => text().nullable()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  BoolColumn get privateNotification =>
      boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class MedicationSchedules extends Table {
  TextColumn get id => text()();
  TextColumn get medicationId =>
      text().references(Medications, #id, onDelete: KeyAction.cascade)();
  IntColumn get timeOfDayMinutes => integer()();
  TextColumn get recurrenceType =>
      text().withDefault(const Constant('daily'))();
  IntColumn get weekdaysMask => integer().nullable()();
  IntColumn get intervalDays => integer().nullable()();
  TextColumn get doseQuantityText =>
      text().withDefault(const Constant('1'))();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class IntakeLogs extends Table {
  TextColumn get id => text()();
  TextColumn get scheduleId =>
      text().references(MedicationSchedules, #id, onDelete: KeyAction.cascade)();
  TextColumn get medicationId =>
      text().references(Medications, #id, onDelete: KeyAction.cascade)();
  TextColumn get profileId =>
      text().references(PatientProfiles, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get scheduledAt => dateTime()();
  TextColumn get timezoneId =>
      text().withDefault(const Constant('Africa/Ouagadougou'))();
  TextColumn get status => text()();
  DateTimeColumn get actionAt => dateTime().nullable()();
  DateTimeColumn get snoozedUntil => dateTime().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {scheduleId, scheduledAt},
  ];
}

class PrescriptionItems extends Table {
  TextColumn get id => text()();
  TextColumn get prescriptionId =>
      text().references(Prescriptions, #id, onDelete: KeyAction.cascade)();
  TextColumn get extractedName => text().nullable()();
  TextColumn get extractedDosage => text().nullable()();
  TextColumn get extractedFrequency => text().nullable()();
  TextColumn get extractedDuration => text().nullable()();
  TextColumn get extractedInstructions => text().nullable()();
  TextColumn get suggestedTimesJson => text().nullable()();
  TextColumn get needsVerificationJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get pedagogicalExplanation => text().nullable()();
  TextColumn get validatedName => text().nullable()();
  TextColumn get validatedDosage => text().nullable()();
  TextColumn get validatedFrequency => text().nullable()();
  BoolColumn get isUserValidated =>
      boolean().withDefault(const Constant(false))();
  TextColumn get convertedMedicationId => text()
      .nullable()
      .references(Medications, #id, onDelete: KeyAction.setNull)();

  @override
  Set<Column> get primaryKey => {id};
}

class HealthMeasurements extends Table {
  TextColumn get id => text()();
  TextColumn get profileId =>
      text().references(PatientProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => text()();
  DateTimeColumn get measuredAt => dateTime()();
  IntColumn get systolicMmhg => integer().nullable()();
  IntColumn get diastolicMmhg => integer().nullable()();
  IntColumn get pulseBpm => integer().nullable()();
  RealColumn get glucoseMgDl => real().nullable()();
  TextColumn get glucoseInputUnit => text().nullable()();
  TextColumn get glucoseContext => text().nullable()();
  TextColumn get symptomCode => text().nullable()();
  TextColumn get symptomLabel => text().nullable()();
  IntColumn get symptomSeverity => integer().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class MedicalReferences extends Table {
  TextColumn get id => text()();
  TextColumn get category => text()();
  TextColumn get topicCode => text()();
  TextColumn get locale => text().withDefault(const Constant('fr'))();
  TextColumn get title => text()();
  TextColumn get summary => text()();
  TextColumn get sourceName => text()();
  TextColumn get sourceUrl => text()();
  TextColumn get sourceDate => text()();
  TextColumn get contentVersion => text()();

  @override
  Set<Column> get primaryKey => {id};
}

class PoiCache extends Table {
  TextColumn get id => text()();
  TextColumn get category => text()();
  TextColumn get subType => text().nullable()();
  TextColumn get name => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  TextColumn get address => text().nullable()();
  TextColumn get city => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get openingHoursRaw => text().nullable()();
  TextColumn get bboxKey => text()();
  DateTimeColumn get cachedAt => dateTime()();
  DateTimeColumn get expiresAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
