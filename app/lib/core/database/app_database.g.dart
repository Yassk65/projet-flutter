// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PatientProfilesTable extends PatientProfiles
    with TableInfo<$PatientProfilesTable, PatientProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PatientProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _birthYearMeta = const VerificationMeta(
    'birthYear',
  );
  @override
  late final GeneratedColumn<int> birthYear = GeneratedColumn<int>(
    'birth_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sexMeta = const VerificationMeta('sex');
  @override
  late final GeneratedColumn<String> sex = GeneratedColumn<String>(
    'sex',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _languageCodeMeta = const VerificationMeta(
    'languageCode',
  );
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
    'language_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('fr'),
  );
  static const VerificationMeta _preferredGlucoseUnitMeta =
      const VerificationMeta('preferredGlucoseUnit');
  @override
  late final GeneratedColumn<String> preferredGlucoseUnit =
      GeneratedColumn<String>(
        'preferred_glucose_unit',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('g_l'),
      );
  static const VerificationMeta _emergencyContactNameMeta =
      const VerificationMeta('emergencyContactName');
  @override
  late final GeneratedColumn<String> emergencyContactName =
      GeneratedColumn<String>(
        'emergency_contact_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _emergencyContactPhoneMeta =
      const VerificationMeta('emergencyContactPhone');
  @override
  late final GeneratedColumn<String> emergencyContactPhone =
      GeneratedColumn<String>(
        'emergency_contact_phone',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isPrimaryMeta = const VerificationMeta(
    'isPrimary',
  );
  @override
  late final GeneratedColumn<bool> isPrimary = GeneratedColumn<bool>(
    'is_primary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_primary" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _missedDelayMinutesMeta =
      const VerificationMeta('missedDelayMinutes');
  @override
  late final GeneratedColumn<int> missedDelayMinutes = GeneratedColumn<int>(
    'missed_delay_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(120),
  );
  static const VerificationMeta _autoLockSecondsMeta = const VerificationMeta(
    'autoLockSeconds',
  );
  @override
  late final GeneratedColumn<int> autoLockSeconds = GeneratedColumn<int>(
    'auto_lock_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(60),
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    birthYear,
    sex,
    languageCode,
    preferredGlucoseUnit,
    emergencyContactName,
    emergencyContactPhone,
    isPrimary,
    missedDelayMinutes,
    autoLockSeconds,
    themeMode,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'patient_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<PatientProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('birth_year')) {
      context.handle(
        _birthYearMeta,
        birthYear.isAcceptableOrUnknown(data['birth_year']!, _birthYearMeta),
      );
    }
    if (data.containsKey('sex')) {
      context.handle(
        _sexMeta,
        sex.isAcceptableOrUnknown(data['sex']!, _sexMeta),
      );
    }
    if (data.containsKey('language_code')) {
      context.handle(
        _languageCodeMeta,
        languageCode.isAcceptableOrUnknown(
          data['language_code']!,
          _languageCodeMeta,
        ),
      );
    }
    if (data.containsKey('preferred_glucose_unit')) {
      context.handle(
        _preferredGlucoseUnitMeta,
        preferredGlucoseUnit.isAcceptableOrUnknown(
          data['preferred_glucose_unit']!,
          _preferredGlucoseUnitMeta,
        ),
      );
    }
    if (data.containsKey('emergency_contact_name')) {
      context.handle(
        _emergencyContactNameMeta,
        emergencyContactName.isAcceptableOrUnknown(
          data['emergency_contact_name']!,
          _emergencyContactNameMeta,
        ),
      );
    }
    if (data.containsKey('emergency_contact_phone')) {
      context.handle(
        _emergencyContactPhoneMeta,
        emergencyContactPhone.isAcceptableOrUnknown(
          data['emergency_contact_phone']!,
          _emergencyContactPhoneMeta,
        ),
      );
    }
    if (data.containsKey('is_primary')) {
      context.handle(
        _isPrimaryMeta,
        isPrimary.isAcceptableOrUnknown(data['is_primary']!, _isPrimaryMeta),
      );
    }
    if (data.containsKey('missed_delay_minutes')) {
      context.handle(
        _missedDelayMinutesMeta,
        missedDelayMinutes.isAcceptableOrUnknown(
          data['missed_delay_minutes']!,
          _missedDelayMinutesMeta,
        ),
      );
    }
    if (data.containsKey('auto_lock_seconds')) {
      context.handle(
        _autoLockSecondsMeta,
        autoLockSeconds.isAcceptableOrUnknown(
          data['auto_lock_seconds']!,
          _autoLockSecondsMeta,
        ),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PatientProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PatientProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      birthYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}birth_year'],
      ),
      sex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sex'],
      ),
      languageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_code'],
      )!,
      preferredGlucoseUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_glucose_unit'],
      )!,
      emergencyContactName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emergency_contact_name'],
      ),
      emergencyContactPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emergency_contact_phone'],
      ),
      isPrimary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_primary'],
      )!,
      missedDelayMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}missed_delay_minutes'],
      )!,
      autoLockSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}auto_lock_seconds'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $PatientProfilesTable createAlias(String alias) {
    return $PatientProfilesTable(attachedDatabase, alias);
  }
}

class PatientProfile extends DataClass implements Insertable<PatientProfile> {
  final String id;
  final String displayName;
  final int? birthYear;
  final String? sex;
  final String languageCode;
  final String preferredGlucoseUnit;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final bool isPrimary;
  final int missedDelayMinutes;
  final int autoLockSeconds;
  final String themeMode;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const PatientProfile({
    required this.id,
    required this.displayName,
    this.birthYear,
    this.sex,
    required this.languageCode,
    required this.preferredGlucoseUnit,
    this.emergencyContactName,
    this.emergencyContactPhone,
    required this.isPrimary,
    required this.missedDelayMinutes,
    required this.autoLockSeconds,
    required this.themeMode,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || birthYear != null) {
      map['birth_year'] = Variable<int>(birthYear);
    }
    if (!nullToAbsent || sex != null) {
      map['sex'] = Variable<String>(sex);
    }
    map['language_code'] = Variable<String>(languageCode);
    map['preferred_glucose_unit'] = Variable<String>(preferredGlucoseUnit);
    if (!nullToAbsent || emergencyContactName != null) {
      map['emergency_contact_name'] = Variable<String>(emergencyContactName);
    }
    if (!nullToAbsent || emergencyContactPhone != null) {
      map['emergency_contact_phone'] = Variable<String>(emergencyContactPhone);
    }
    map['is_primary'] = Variable<bool>(isPrimary);
    map['missed_delay_minutes'] = Variable<int>(missedDelayMinutes);
    map['auto_lock_seconds'] = Variable<int>(autoLockSeconds);
    map['theme_mode'] = Variable<String>(themeMode);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  PatientProfilesCompanion toCompanion(bool nullToAbsent) {
    return PatientProfilesCompanion(
      id: Value(id),
      displayName: Value(displayName),
      birthYear: birthYear == null && nullToAbsent
          ? const Value.absent()
          : Value(birthYear),
      sex: sex == null && nullToAbsent ? const Value.absent() : Value(sex),
      languageCode: Value(languageCode),
      preferredGlucoseUnit: Value(preferredGlucoseUnit),
      emergencyContactName: emergencyContactName == null && nullToAbsent
          ? const Value.absent()
          : Value(emergencyContactName),
      emergencyContactPhone: emergencyContactPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(emergencyContactPhone),
      isPrimary: Value(isPrimary),
      missedDelayMinutes: Value(missedDelayMinutes),
      autoLockSeconds: Value(autoLockSeconds),
      themeMode: Value(themeMode),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory PatientProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PatientProfile(
      id: serializer.fromJson<String>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      birthYear: serializer.fromJson<int?>(json['birthYear']),
      sex: serializer.fromJson<String?>(json['sex']),
      languageCode: serializer.fromJson<String>(json['languageCode']),
      preferredGlucoseUnit: serializer.fromJson<String>(
        json['preferredGlucoseUnit'],
      ),
      emergencyContactName: serializer.fromJson<String?>(
        json['emergencyContactName'],
      ),
      emergencyContactPhone: serializer.fromJson<String?>(
        json['emergencyContactPhone'],
      ),
      isPrimary: serializer.fromJson<bool>(json['isPrimary']),
      missedDelayMinutes: serializer.fromJson<int>(json['missedDelayMinutes']),
      autoLockSeconds: serializer.fromJson<int>(json['autoLockSeconds']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'displayName': serializer.toJson<String>(displayName),
      'birthYear': serializer.toJson<int?>(birthYear),
      'sex': serializer.toJson<String?>(sex),
      'languageCode': serializer.toJson<String>(languageCode),
      'preferredGlucoseUnit': serializer.toJson<String>(preferredGlucoseUnit),
      'emergencyContactName': serializer.toJson<String?>(emergencyContactName),
      'emergencyContactPhone': serializer.toJson<String?>(
        emergencyContactPhone,
      ),
      'isPrimary': serializer.toJson<bool>(isPrimary),
      'missedDelayMinutes': serializer.toJson<int>(missedDelayMinutes),
      'autoLockSeconds': serializer.toJson<int>(autoLockSeconds),
      'themeMode': serializer.toJson<String>(themeMode),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  PatientProfile copyWith({
    String? id,
    String? displayName,
    Value<int?> birthYear = const Value.absent(),
    Value<String?> sex = const Value.absent(),
    String? languageCode,
    String? preferredGlucoseUnit,
    Value<String?> emergencyContactName = const Value.absent(),
    Value<String?> emergencyContactPhone = const Value.absent(),
    bool? isPrimary,
    int? missedDelayMinutes,
    int? autoLockSeconds,
    String? themeMode,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => PatientProfile(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    birthYear: birthYear.present ? birthYear.value : this.birthYear,
    sex: sex.present ? sex.value : this.sex,
    languageCode: languageCode ?? this.languageCode,
    preferredGlucoseUnit: preferredGlucoseUnit ?? this.preferredGlucoseUnit,
    emergencyContactName: emergencyContactName.present
        ? emergencyContactName.value
        : this.emergencyContactName,
    emergencyContactPhone: emergencyContactPhone.present
        ? emergencyContactPhone.value
        : this.emergencyContactPhone,
    isPrimary: isPrimary ?? this.isPrimary,
    missedDelayMinutes: missedDelayMinutes ?? this.missedDelayMinutes,
    autoLockSeconds: autoLockSeconds ?? this.autoLockSeconds,
    themeMode: themeMode ?? this.themeMode,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  PatientProfile copyWithCompanion(PatientProfilesCompanion data) {
    return PatientProfile(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      birthYear: data.birthYear.present ? data.birthYear.value : this.birthYear,
      sex: data.sex.present ? data.sex.value : this.sex,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      preferredGlucoseUnit: data.preferredGlucoseUnit.present
          ? data.preferredGlucoseUnit.value
          : this.preferredGlucoseUnit,
      emergencyContactName: data.emergencyContactName.present
          ? data.emergencyContactName.value
          : this.emergencyContactName,
      emergencyContactPhone: data.emergencyContactPhone.present
          ? data.emergencyContactPhone.value
          : this.emergencyContactPhone,
      isPrimary: data.isPrimary.present ? data.isPrimary.value : this.isPrimary,
      missedDelayMinutes: data.missedDelayMinutes.present
          ? data.missedDelayMinutes.value
          : this.missedDelayMinutes,
      autoLockSeconds: data.autoLockSeconds.present
          ? data.autoLockSeconds.value
          : this.autoLockSeconds,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PatientProfile(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('birthYear: $birthYear, ')
          ..write('sex: $sex, ')
          ..write('languageCode: $languageCode, ')
          ..write('preferredGlucoseUnit: $preferredGlucoseUnit, ')
          ..write('emergencyContactName: $emergencyContactName, ')
          ..write('emergencyContactPhone: $emergencyContactPhone, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('missedDelayMinutes: $missedDelayMinutes, ')
          ..write('autoLockSeconds: $autoLockSeconds, ')
          ..write('themeMode: $themeMode, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    birthYear,
    sex,
    languageCode,
    preferredGlucoseUnit,
    emergencyContactName,
    emergencyContactPhone,
    isPrimary,
    missedDelayMinutes,
    autoLockSeconds,
    themeMode,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PatientProfile &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.birthYear == this.birthYear &&
          other.sex == this.sex &&
          other.languageCode == this.languageCode &&
          other.preferredGlucoseUnit == this.preferredGlucoseUnit &&
          other.emergencyContactName == this.emergencyContactName &&
          other.emergencyContactPhone == this.emergencyContactPhone &&
          other.isPrimary == this.isPrimary &&
          other.missedDelayMinutes == this.missedDelayMinutes &&
          other.autoLockSeconds == this.autoLockSeconds &&
          other.themeMode == this.themeMode &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class PatientProfilesCompanion extends UpdateCompanion<PatientProfile> {
  final Value<String> id;
  final Value<String> displayName;
  final Value<int?> birthYear;
  final Value<String?> sex;
  final Value<String> languageCode;
  final Value<String> preferredGlucoseUnit;
  final Value<String?> emergencyContactName;
  final Value<String?> emergencyContactPhone;
  final Value<bool> isPrimary;
  final Value<int> missedDelayMinutes;
  final Value<int> autoLockSeconds;
  final Value<String> themeMode;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const PatientProfilesCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.birthYear = const Value.absent(),
    this.sex = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.preferredGlucoseUnit = const Value.absent(),
    this.emergencyContactName = const Value.absent(),
    this.emergencyContactPhone = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.missedDelayMinutes = const Value.absent(),
    this.autoLockSeconds = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PatientProfilesCompanion.insert({
    required String id,
    required String displayName,
    this.birthYear = const Value.absent(),
    this.sex = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.preferredGlucoseUnit = const Value.absent(),
    this.emergencyContactName = const Value.absent(),
    this.emergencyContactPhone = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.missedDelayMinutes = const Value.absent(),
    this.autoLockSeconds = const Value.absent(),
    this.themeMode = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       displayName = Value(displayName),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PatientProfile> custom({
    Expression<String>? id,
    Expression<String>? displayName,
    Expression<int>? birthYear,
    Expression<String>? sex,
    Expression<String>? languageCode,
    Expression<String>? preferredGlucoseUnit,
    Expression<String>? emergencyContactName,
    Expression<String>? emergencyContactPhone,
    Expression<bool>? isPrimary,
    Expression<int>? missedDelayMinutes,
    Expression<int>? autoLockSeconds,
    Expression<String>? themeMode,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (birthYear != null) 'birth_year': birthYear,
      if (sex != null) 'sex': sex,
      if (languageCode != null) 'language_code': languageCode,
      if (preferredGlucoseUnit != null)
        'preferred_glucose_unit': preferredGlucoseUnit,
      if (emergencyContactName != null)
        'emergency_contact_name': emergencyContactName,
      if (emergencyContactPhone != null)
        'emergency_contact_phone': emergencyContactPhone,
      if (isPrimary != null) 'is_primary': isPrimary,
      if (missedDelayMinutes != null)
        'missed_delay_minutes': missedDelayMinutes,
      if (autoLockSeconds != null) 'auto_lock_seconds': autoLockSeconds,
      if (themeMode != null) 'theme_mode': themeMode,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PatientProfilesCompanion copyWith({
    Value<String>? id,
    Value<String>? displayName,
    Value<int?>? birthYear,
    Value<String?>? sex,
    Value<String>? languageCode,
    Value<String>? preferredGlucoseUnit,
    Value<String?>? emergencyContactName,
    Value<String?>? emergencyContactPhone,
    Value<bool>? isPrimary,
    Value<int>? missedDelayMinutes,
    Value<int>? autoLockSeconds,
    Value<String>? themeMode,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return PatientProfilesCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      birthYear: birthYear ?? this.birthYear,
      sex: sex ?? this.sex,
      languageCode: languageCode ?? this.languageCode,
      preferredGlucoseUnit: preferredGlucoseUnit ?? this.preferredGlucoseUnit,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone:
          emergencyContactPhone ?? this.emergencyContactPhone,
      isPrimary: isPrimary ?? this.isPrimary,
      missedDelayMinutes: missedDelayMinutes ?? this.missedDelayMinutes,
      autoLockSeconds: autoLockSeconds ?? this.autoLockSeconds,
      themeMode: themeMode ?? this.themeMode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (birthYear.present) {
      map['birth_year'] = Variable<int>(birthYear.value);
    }
    if (sex.present) {
      map['sex'] = Variable<String>(sex.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (preferredGlucoseUnit.present) {
      map['preferred_glucose_unit'] = Variable<String>(
        preferredGlucoseUnit.value,
      );
    }
    if (emergencyContactName.present) {
      map['emergency_contact_name'] = Variable<String>(
        emergencyContactName.value,
      );
    }
    if (emergencyContactPhone.present) {
      map['emergency_contact_phone'] = Variable<String>(
        emergencyContactPhone.value,
      );
    }
    if (isPrimary.present) {
      map['is_primary'] = Variable<bool>(isPrimary.value);
    }
    if (missedDelayMinutes.present) {
      map['missed_delay_minutes'] = Variable<int>(missedDelayMinutes.value);
    }
    if (autoLockSeconds.present) {
      map['auto_lock_seconds'] = Variable<int>(autoLockSeconds.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PatientProfilesCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('birthYear: $birthYear, ')
          ..write('sex: $sex, ')
          ..write('languageCode: $languageCode, ')
          ..write('preferredGlucoseUnit: $preferredGlucoseUnit, ')
          ..write('emergencyContactName: $emergencyContactName, ')
          ..write('emergencyContactPhone: $emergencyContactPhone, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('missedDelayMinutes: $missedDelayMinutes, ')
          ..write('autoLockSeconds: $autoLockSeconds, ')
          ..write('themeMode: $themeMode, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PatientConditionsTable extends PatientConditions
    with TableInfo<$PatientConditionsTable, PatientCondition> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PatientConditionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES patient_profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _conditionCodeMeta = const VerificationMeta(
    'conditionCode',
  );
  @override
  late final GeneratedColumn<String> conditionCode = GeneratedColumn<String>(
    'condition_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customLabelMeta = const VerificationMeta(
    'customLabel',
  );
  @override
  late final GeneratedColumn<String> customLabel = GeneratedColumn<String>(
    'custom_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diagnosedYearMeta = const VerificationMeta(
    'diagnosedYear',
  );
  @override
  late final GeneratedColumn<int> diagnosedYear = GeneratedColumn<int>(
    'diagnosed_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    conditionCode,
    customLabel,
    diagnosedYear,
    notes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'patient_conditions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PatientCondition> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('condition_code')) {
      context.handle(
        _conditionCodeMeta,
        conditionCode.isAcceptableOrUnknown(
          data['condition_code']!,
          _conditionCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conditionCodeMeta);
    }
    if (data.containsKey('custom_label')) {
      context.handle(
        _customLabelMeta,
        customLabel.isAcceptableOrUnknown(
          data['custom_label']!,
          _customLabelMeta,
        ),
      );
    }
    if (data.containsKey('diagnosed_year')) {
      context.handle(
        _diagnosedYearMeta,
        diagnosedYear.isAcceptableOrUnknown(
          data['diagnosed_year']!,
          _diagnosedYearMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PatientCondition map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PatientCondition(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      conditionCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}condition_code'],
      )!,
      customLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_label'],
      ),
      diagnosedYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diagnosed_year'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PatientConditionsTable createAlias(String alias) {
    return $PatientConditionsTable(attachedDatabase, alias);
  }
}

class PatientCondition extends DataClass
    implements Insertable<PatientCondition> {
  final String id;
  final String profileId;
  final String conditionCode;
  final String? customLabel;
  final int? diagnosedYear;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const PatientCondition({
    required this.id,
    required this.profileId,
    required this.conditionCode,
    this.customLabel,
    this.diagnosedYear,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['condition_code'] = Variable<String>(conditionCode);
    if (!nullToAbsent || customLabel != null) {
      map['custom_label'] = Variable<String>(customLabel);
    }
    if (!nullToAbsent || diagnosedYear != null) {
      map['diagnosed_year'] = Variable<int>(diagnosedYear);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PatientConditionsCompanion toCompanion(bool nullToAbsent) {
    return PatientConditionsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      conditionCode: Value(conditionCode),
      customLabel: customLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(customLabel),
      diagnosedYear: diagnosedYear == null && nullToAbsent
          ? const Value.absent()
          : Value(diagnosedYear),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PatientCondition.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PatientCondition(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      conditionCode: serializer.fromJson<String>(json['conditionCode']),
      customLabel: serializer.fromJson<String?>(json['customLabel']),
      diagnosedYear: serializer.fromJson<int?>(json['diagnosedYear']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'conditionCode': serializer.toJson<String>(conditionCode),
      'customLabel': serializer.toJson<String?>(customLabel),
      'diagnosedYear': serializer.toJson<int?>(diagnosedYear),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PatientCondition copyWith({
    String? id,
    String? profileId,
    String? conditionCode,
    Value<String?> customLabel = const Value.absent(),
    Value<int?> diagnosedYear = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PatientCondition(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    conditionCode: conditionCode ?? this.conditionCode,
    customLabel: customLabel.present ? customLabel.value : this.customLabel,
    diagnosedYear: diagnosedYear.present
        ? diagnosedYear.value
        : this.diagnosedYear,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PatientCondition copyWithCompanion(PatientConditionsCompanion data) {
    return PatientCondition(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      conditionCode: data.conditionCode.present
          ? data.conditionCode.value
          : this.conditionCode,
      customLabel: data.customLabel.present
          ? data.customLabel.value
          : this.customLabel,
      diagnosedYear: data.diagnosedYear.present
          ? data.diagnosedYear.value
          : this.diagnosedYear,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PatientCondition(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('conditionCode: $conditionCode, ')
          ..write('customLabel: $customLabel, ')
          ..write('diagnosedYear: $diagnosedYear, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    conditionCode,
    customLabel,
    diagnosedYear,
    notes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PatientCondition &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.conditionCode == this.conditionCode &&
          other.customLabel == this.customLabel &&
          other.diagnosedYear == this.diagnosedYear &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PatientConditionsCompanion extends UpdateCompanion<PatientCondition> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String> conditionCode;
  final Value<String?> customLabel;
  final Value<int?> diagnosedYear;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PatientConditionsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.conditionCode = const Value.absent(),
    this.customLabel = const Value.absent(),
    this.diagnosedYear = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PatientConditionsCompanion.insert({
    required String id,
    required String profileId,
    required String conditionCode,
    this.customLabel = const Value.absent(),
    this.diagnosedYear = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       conditionCode = Value(conditionCode),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PatientCondition> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? conditionCode,
    Expression<String>? customLabel,
    Expression<int>? diagnosedYear,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (conditionCode != null) 'condition_code': conditionCode,
      if (customLabel != null) 'custom_label': customLabel,
      if (diagnosedYear != null) 'diagnosed_year': diagnosedYear,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PatientConditionsCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String>? conditionCode,
    Value<String?>? customLabel,
    Value<int?>? diagnosedYear,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PatientConditionsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      conditionCode: conditionCode ?? this.conditionCode,
      customLabel: customLabel ?? this.customLabel,
      diagnosedYear: diagnosedYear ?? this.diagnosedYear,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (conditionCode.present) {
      map['condition_code'] = Variable<String>(conditionCode.value);
    }
    if (customLabel.present) {
      map['custom_label'] = Variable<String>(customLabel.value);
    }
    if (diagnosedYear.present) {
      map['diagnosed_year'] = Variable<int>(diagnosedYear.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PatientConditionsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('conditionCode: $conditionCode, ')
          ..write('customLabel: $customLabel, ')
          ..write('diagnosedYear: $diagnosedYear, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConsentRecordsTable extends ConsentRecords
    with TableInfo<$ConsentRecordsTable, ConsentRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConsentRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES patient_profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _consentTypeMeta = const VerificationMeta(
    'consentType',
  );
  @override
  late final GeneratedColumn<String> consentType = GeneratedColumn<String>(
    'consent_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _consentVersionMeta = const VerificationMeta(
    'consentVersion',
  );
  @override
  late final GeneratedColumn<String> consentVersion = GeneratedColumn<String>(
    'consent_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aiProviderNameMeta = const VerificationMeta(
    'aiProviderName',
  );
  @override
  late final GeneratedColumn<String> aiProviderName = GeneratedColumn<String>(
    'ai_provider_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _consentTextSnapshotMeta =
      const VerificationMeta('consentTextSnapshot');
  @override
  late final GeneratedColumn<String> consentTextSnapshot =
      GeneratedColumn<String>(
        'consent_text_snapshot',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _grantedMeta = const VerificationMeta(
    'granted',
  );
  @override
  late final GeneratedColumn<bool> granted = GeneratedColumn<bool>(
    'granted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("granted" IN (0, 1))',
    ),
  );
  static const VerificationMeta _grantedAtMeta = const VerificationMeta(
    'grantedAt',
  );
  @override
  late final GeneratedColumn<DateTime> grantedAt = GeneratedColumn<DateTime>(
    'granted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revokedAtMeta = const VerificationMeta(
    'revokedAt',
  );
  @override
  late final GeneratedColumn<DateTime> revokedAt = GeneratedColumn<DateTime>(
    'revoked_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncedToServerMeta = const VerificationMeta(
    'syncedToServer',
  );
  @override
  late final GeneratedColumn<bool> syncedToServer = GeneratedColumn<bool>(
    'synced_to_server',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced_to_server" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    consentType,
    consentVersion,
    aiProviderName,
    consentTextSnapshot,
    granted,
    grantedAt,
    revokedAt,
    syncedToServer,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'consent_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConsentRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('consent_type')) {
      context.handle(
        _consentTypeMeta,
        consentType.isAcceptableOrUnknown(
          data['consent_type']!,
          _consentTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_consentTypeMeta);
    }
    if (data.containsKey('consent_version')) {
      context.handle(
        _consentVersionMeta,
        consentVersion.isAcceptableOrUnknown(
          data['consent_version']!,
          _consentVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_consentVersionMeta);
    }
    if (data.containsKey('ai_provider_name')) {
      context.handle(
        _aiProviderNameMeta,
        aiProviderName.isAcceptableOrUnknown(
          data['ai_provider_name']!,
          _aiProviderNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_aiProviderNameMeta);
    }
    if (data.containsKey('consent_text_snapshot')) {
      context.handle(
        _consentTextSnapshotMeta,
        consentTextSnapshot.isAcceptableOrUnknown(
          data['consent_text_snapshot']!,
          _consentTextSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_consentTextSnapshotMeta);
    }
    if (data.containsKey('granted')) {
      context.handle(
        _grantedMeta,
        granted.isAcceptableOrUnknown(data['granted']!, _grantedMeta),
      );
    } else if (isInserting) {
      context.missing(_grantedMeta);
    }
    if (data.containsKey('granted_at')) {
      context.handle(
        _grantedAtMeta,
        grantedAt.isAcceptableOrUnknown(data['granted_at']!, _grantedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_grantedAtMeta);
    }
    if (data.containsKey('revoked_at')) {
      context.handle(
        _revokedAtMeta,
        revokedAt.isAcceptableOrUnknown(data['revoked_at']!, _revokedAtMeta),
      );
    }
    if (data.containsKey('synced_to_server')) {
      context.handle(
        _syncedToServerMeta,
        syncedToServer.isAcceptableOrUnknown(
          data['synced_to_server']!,
          _syncedToServerMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConsentRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConsentRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      consentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}consent_type'],
      )!,
      consentVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}consent_version'],
      )!,
      aiProviderName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_provider_name'],
      )!,
      consentTextSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}consent_text_snapshot'],
      )!,
      granted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}granted'],
      )!,
      grantedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}granted_at'],
      )!,
      revokedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}revoked_at'],
      ),
      syncedToServer: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced_to_server'],
      )!,
    );
  }

  @override
  $ConsentRecordsTable createAlias(String alias) {
    return $ConsentRecordsTable(attachedDatabase, alias);
  }
}

class ConsentRecord extends DataClass implements Insertable<ConsentRecord> {
  final String id;
  final String profileId;
  final String consentType;
  final String consentVersion;
  final String aiProviderName;
  final String consentTextSnapshot;
  final bool granted;
  final DateTime grantedAt;
  final DateTime? revokedAt;
  final bool syncedToServer;
  const ConsentRecord({
    required this.id,
    required this.profileId,
    required this.consentType,
    required this.consentVersion,
    required this.aiProviderName,
    required this.consentTextSnapshot,
    required this.granted,
    required this.grantedAt,
    this.revokedAt,
    required this.syncedToServer,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['consent_type'] = Variable<String>(consentType);
    map['consent_version'] = Variable<String>(consentVersion);
    map['ai_provider_name'] = Variable<String>(aiProviderName);
    map['consent_text_snapshot'] = Variable<String>(consentTextSnapshot);
    map['granted'] = Variable<bool>(granted);
    map['granted_at'] = Variable<DateTime>(grantedAt);
    if (!nullToAbsent || revokedAt != null) {
      map['revoked_at'] = Variable<DateTime>(revokedAt);
    }
    map['synced_to_server'] = Variable<bool>(syncedToServer);
    return map;
  }

  ConsentRecordsCompanion toCompanion(bool nullToAbsent) {
    return ConsentRecordsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      consentType: Value(consentType),
      consentVersion: Value(consentVersion),
      aiProviderName: Value(aiProviderName),
      consentTextSnapshot: Value(consentTextSnapshot),
      granted: Value(granted),
      grantedAt: Value(grantedAt),
      revokedAt: revokedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(revokedAt),
      syncedToServer: Value(syncedToServer),
    );
  }

  factory ConsentRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConsentRecord(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      consentType: serializer.fromJson<String>(json['consentType']),
      consentVersion: serializer.fromJson<String>(json['consentVersion']),
      aiProviderName: serializer.fromJson<String>(json['aiProviderName']),
      consentTextSnapshot: serializer.fromJson<String>(
        json['consentTextSnapshot'],
      ),
      granted: serializer.fromJson<bool>(json['granted']),
      grantedAt: serializer.fromJson<DateTime>(json['grantedAt']),
      revokedAt: serializer.fromJson<DateTime?>(json['revokedAt']),
      syncedToServer: serializer.fromJson<bool>(json['syncedToServer']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'consentType': serializer.toJson<String>(consentType),
      'consentVersion': serializer.toJson<String>(consentVersion),
      'aiProviderName': serializer.toJson<String>(aiProviderName),
      'consentTextSnapshot': serializer.toJson<String>(consentTextSnapshot),
      'granted': serializer.toJson<bool>(granted),
      'grantedAt': serializer.toJson<DateTime>(grantedAt),
      'revokedAt': serializer.toJson<DateTime?>(revokedAt),
      'syncedToServer': serializer.toJson<bool>(syncedToServer),
    };
  }

  ConsentRecord copyWith({
    String? id,
    String? profileId,
    String? consentType,
    String? consentVersion,
    String? aiProviderName,
    String? consentTextSnapshot,
    bool? granted,
    DateTime? grantedAt,
    Value<DateTime?> revokedAt = const Value.absent(),
    bool? syncedToServer,
  }) => ConsentRecord(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    consentType: consentType ?? this.consentType,
    consentVersion: consentVersion ?? this.consentVersion,
    aiProviderName: aiProviderName ?? this.aiProviderName,
    consentTextSnapshot: consentTextSnapshot ?? this.consentTextSnapshot,
    granted: granted ?? this.granted,
    grantedAt: grantedAt ?? this.grantedAt,
    revokedAt: revokedAt.present ? revokedAt.value : this.revokedAt,
    syncedToServer: syncedToServer ?? this.syncedToServer,
  );
  ConsentRecord copyWithCompanion(ConsentRecordsCompanion data) {
    return ConsentRecord(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      consentType: data.consentType.present
          ? data.consentType.value
          : this.consentType,
      consentVersion: data.consentVersion.present
          ? data.consentVersion.value
          : this.consentVersion,
      aiProviderName: data.aiProviderName.present
          ? data.aiProviderName.value
          : this.aiProviderName,
      consentTextSnapshot: data.consentTextSnapshot.present
          ? data.consentTextSnapshot.value
          : this.consentTextSnapshot,
      granted: data.granted.present ? data.granted.value : this.granted,
      grantedAt: data.grantedAt.present ? data.grantedAt.value : this.grantedAt,
      revokedAt: data.revokedAt.present ? data.revokedAt.value : this.revokedAt,
      syncedToServer: data.syncedToServer.present
          ? data.syncedToServer.value
          : this.syncedToServer,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConsentRecord(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('consentType: $consentType, ')
          ..write('consentVersion: $consentVersion, ')
          ..write('aiProviderName: $aiProviderName, ')
          ..write('consentTextSnapshot: $consentTextSnapshot, ')
          ..write('granted: $granted, ')
          ..write('grantedAt: $grantedAt, ')
          ..write('revokedAt: $revokedAt, ')
          ..write('syncedToServer: $syncedToServer')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    consentType,
    consentVersion,
    aiProviderName,
    consentTextSnapshot,
    granted,
    grantedAt,
    revokedAt,
    syncedToServer,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConsentRecord &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.consentType == this.consentType &&
          other.consentVersion == this.consentVersion &&
          other.aiProviderName == this.aiProviderName &&
          other.consentTextSnapshot == this.consentTextSnapshot &&
          other.granted == this.granted &&
          other.grantedAt == this.grantedAt &&
          other.revokedAt == this.revokedAt &&
          other.syncedToServer == this.syncedToServer);
}

class ConsentRecordsCompanion extends UpdateCompanion<ConsentRecord> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String> consentType;
  final Value<String> consentVersion;
  final Value<String> aiProviderName;
  final Value<String> consentTextSnapshot;
  final Value<bool> granted;
  final Value<DateTime> grantedAt;
  final Value<DateTime?> revokedAt;
  final Value<bool> syncedToServer;
  final Value<int> rowid;
  const ConsentRecordsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.consentType = const Value.absent(),
    this.consentVersion = const Value.absent(),
    this.aiProviderName = const Value.absent(),
    this.consentTextSnapshot = const Value.absent(),
    this.granted = const Value.absent(),
    this.grantedAt = const Value.absent(),
    this.revokedAt = const Value.absent(),
    this.syncedToServer = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConsentRecordsCompanion.insert({
    required String id,
    required String profileId,
    required String consentType,
    required String consentVersion,
    required String aiProviderName,
    required String consentTextSnapshot,
    required bool granted,
    required DateTime grantedAt,
    this.revokedAt = const Value.absent(),
    this.syncedToServer = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       consentType = Value(consentType),
       consentVersion = Value(consentVersion),
       aiProviderName = Value(aiProviderName),
       consentTextSnapshot = Value(consentTextSnapshot),
       granted = Value(granted),
       grantedAt = Value(grantedAt);
  static Insertable<ConsentRecord> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? consentType,
    Expression<String>? consentVersion,
    Expression<String>? aiProviderName,
    Expression<String>? consentTextSnapshot,
    Expression<bool>? granted,
    Expression<DateTime>? grantedAt,
    Expression<DateTime>? revokedAt,
    Expression<bool>? syncedToServer,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (consentType != null) 'consent_type': consentType,
      if (consentVersion != null) 'consent_version': consentVersion,
      if (aiProviderName != null) 'ai_provider_name': aiProviderName,
      if (consentTextSnapshot != null)
        'consent_text_snapshot': consentTextSnapshot,
      if (granted != null) 'granted': granted,
      if (grantedAt != null) 'granted_at': grantedAt,
      if (revokedAt != null) 'revoked_at': revokedAt,
      if (syncedToServer != null) 'synced_to_server': syncedToServer,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConsentRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String>? consentType,
    Value<String>? consentVersion,
    Value<String>? aiProviderName,
    Value<String>? consentTextSnapshot,
    Value<bool>? granted,
    Value<DateTime>? grantedAt,
    Value<DateTime?>? revokedAt,
    Value<bool>? syncedToServer,
    Value<int>? rowid,
  }) {
    return ConsentRecordsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      consentType: consentType ?? this.consentType,
      consentVersion: consentVersion ?? this.consentVersion,
      aiProviderName: aiProviderName ?? this.aiProviderName,
      consentTextSnapshot: consentTextSnapshot ?? this.consentTextSnapshot,
      granted: granted ?? this.granted,
      grantedAt: grantedAt ?? this.grantedAt,
      revokedAt: revokedAt ?? this.revokedAt,
      syncedToServer: syncedToServer ?? this.syncedToServer,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (consentType.present) {
      map['consent_type'] = Variable<String>(consentType.value);
    }
    if (consentVersion.present) {
      map['consent_version'] = Variable<String>(consentVersion.value);
    }
    if (aiProviderName.present) {
      map['ai_provider_name'] = Variable<String>(aiProviderName.value);
    }
    if (consentTextSnapshot.present) {
      map['consent_text_snapshot'] = Variable<String>(
        consentTextSnapshot.value,
      );
    }
    if (granted.present) {
      map['granted'] = Variable<bool>(granted.value);
    }
    if (grantedAt.present) {
      map['granted_at'] = Variable<DateTime>(grantedAt.value);
    }
    if (revokedAt.present) {
      map['revoked_at'] = Variable<DateTime>(revokedAt.value);
    }
    if (syncedToServer.present) {
      map['synced_to_server'] = Variable<bool>(syncedToServer.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConsentRecordsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('consentType: $consentType, ')
          ..write('consentVersion: $consentVersion, ')
          ..write('aiProviderName: $aiProviderName, ')
          ..write('consentTextSnapshot: $consentTextSnapshot, ')
          ..write('granted: $granted, ')
          ..write('grantedAt: $grantedAt, ')
          ..write('revokedAt: $revokedAt, ')
          ..write('syncedToServer: $syncedToServer, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrescriptionsTable extends Prescriptions
    with TableInfo<$PrescriptionsTable, Prescription> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrescriptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES patient_profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _encryptedImagePathMeta =
      const VerificationMeta('encryptedImagePath');
  @override
  late final GeneratedColumn<String> encryptedImagePath =
      GeneratedColumn<String>(
        'encrypted_image_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _imageSha256Meta = const VerificationMeta(
    'imageSha256',
  );
  @override
  late final GeneratedColumn<String> imageSha256 = GeneratedColumn<String>(
    'image_sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aiSummaryMeta = const VerificationMeta(
    'aiSummary',
  );
  @override
  late final GeneratedColumn<String> aiSummary = GeneratedColumn<String>(
    'ai_summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiDisclaimerTextMeta = const VerificationMeta(
    'aiDisclaimerText',
  );
  @override
  late final GeneratedColumn<String> aiDisclaimerText = GeneratedColumn<String>(
    'ai_disclaimer_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiProviderLabelMeta = const VerificationMeta(
    'aiProviderLabel',
  );
  @override
  late final GeneratedColumn<String> aiProviderLabel = GeneratedColumn<String>(
    'ai_provider_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _consentRecordIdMeta = const VerificationMeta(
    'consentRecordId',
  );
  @override
  late final GeneratedColumn<String> consentRecordId = GeneratedColumn<String>(
    'consent_record_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES consent_records (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _validatedAtMeta = const VerificationMeta(
    'validatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> validatedAt = GeneratedColumn<DateTime>(
    'validated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    encryptedImagePath,
    imageSha256,
    status,
    aiSummary,
    aiDisclaimerText,
    aiProviderLabel,
    errorMessage,
    consentRecordId,
    validatedAt,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prescriptions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Prescription> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('encrypted_image_path')) {
      context.handle(
        _encryptedImagePathMeta,
        encryptedImagePath.isAcceptableOrUnknown(
          data['encrypted_image_path']!,
          _encryptedImagePathMeta,
        ),
      );
    }
    if (data.containsKey('image_sha256')) {
      context.handle(
        _imageSha256Meta,
        imageSha256.isAcceptableOrUnknown(
          data['image_sha256']!,
          _imageSha256Meta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('ai_summary')) {
      context.handle(
        _aiSummaryMeta,
        aiSummary.isAcceptableOrUnknown(data['ai_summary']!, _aiSummaryMeta),
      );
    }
    if (data.containsKey('ai_disclaimer_text')) {
      context.handle(
        _aiDisclaimerTextMeta,
        aiDisclaimerText.isAcceptableOrUnknown(
          data['ai_disclaimer_text']!,
          _aiDisclaimerTextMeta,
        ),
      );
    }
    if (data.containsKey('ai_provider_label')) {
      context.handle(
        _aiProviderLabelMeta,
        aiProviderLabel.isAcceptableOrUnknown(
          data['ai_provider_label']!,
          _aiProviderLabelMeta,
        ),
      );
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    if (data.containsKey('consent_record_id')) {
      context.handle(
        _consentRecordIdMeta,
        consentRecordId.isAcceptableOrUnknown(
          data['consent_record_id']!,
          _consentRecordIdMeta,
        ),
      );
    }
    if (data.containsKey('validated_at')) {
      context.handle(
        _validatedAtMeta,
        validatedAt.isAcceptableOrUnknown(
          data['validated_at']!,
          _validatedAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Prescription map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Prescription(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      encryptedImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}encrypted_image_path'],
      ),
      imageSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_sha256'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      aiSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_summary'],
      ),
      aiDisclaimerText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_disclaimer_text'],
      ),
      aiProviderLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_provider_label'],
      ),
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
      consentRecordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}consent_record_id'],
      ),
      validatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}validated_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $PrescriptionsTable createAlias(String alias) {
    return $PrescriptionsTable(attachedDatabase, alias);
  }
}

class Prescription extends DataClass implements Insertable<Prescription> {
  final String id;
  final String profileId;
  final String? encryptedImagePath;
  final String? imageSha256;
  final String status;
  final String? aiSummary;
  final String? aiDisclaimerText;
  final String? aiProviderLabel;
  final String? errorMessage;
  final String? consentRecordId;
  final DateTime? validatedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const Prescription({
    required this.id,
    required this.profileId,
    this.encryptedImagePath,
    this.imageSha256,
    required this.status,
    this.aiSummary,
    this.aiDisclaimerText,
    this.aiProviderLabel,
    this.errorMessage,
    this.consentRecordId,
    this.validatedAt,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    if (!nullToAbsent || encryptedImagePath != null) {
      map['encrypted_image_path'] = Variable<String>(encryptedImagePath);
    }
    if (!nullToAbsent || imageSha256 != null) {
      map['image_sha256'] = Variable<String>(imageSha256);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || aiSummary != null) {
      map['ai_summary'] = Variable<String>(aiSummary);
    }
    if (!nullToAbsent || aiDisclaimerText != null) {
      map['ai_disclaimer_text'] = Variable<String>(aiDisclaimerText);
    }
    if (!nullToAbsent || aiProviderLabel != null) {
      map['ai_provider_label'] = Variable<String>(aiProviderLabel);
    }
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    if (!nullToAbsent || consentRecordId != null) {
      map['consent_record_id'] = Variable<String>(consentRecordId);
    }
    if (!nullToAbsent || validatedAt != null) {
      map['validated_at'] = Variable<DateTime>(validatedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  PrescriptionsCompanion toCompanion(bool nullToAbsent) {
    return PrescriptionsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      encryptedImagePath: encryptedImagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(encryptedImagePath),
      imageSha256: imageSha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(imageSha256),
      status: Value(status),
      aiSummary: aiSummary == null && nullToAbsent
          ? const Value.absent()
          : Value(aiSummary),
      aiDisclaimerText: aiDisclaimerText == null && nullToAbsent
          ? const Value.absent()
          : Value(aiDisclaimerText),
      aiProviderLabel: aiProviderLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(aiProviderLabel),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      consentRecordId: consentRecordId == null && nullToAbsent
          ? const Value.absent()
          : Value(consentRecordId),
      validatedAt: validatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(validatedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Prescription.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Prescription(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      encryptedImagePath: serializer.fromJson<String?>(
        json['encryptedImagePath'],
      ),
      imageSha256: serializer.fromJson<String?>(json['imageSha256']),
      status: serializer.fromJson<String>(json['status']),
      aiSummary: serializer.fromJson<String?>(json['aiSummary']),
      aiDisclaimerText: serializer.fromJson<String?>(json['aiDisclaimerText']),
      aiProviderLabel: serializer.fromJson<String?>(json['aiProviderLabel']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      consentRecordId: serializer.fromJson<String?>(json['consentRecordId']),
      validatedAt: serializer.fromJson<DateTime?>(json['validatedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'encryptedImagePath': serializer.toJson<String?>(encryptedImagePath),
      'imageSha256': serializer.toJson<String?>(imageSha256),
      'status': serializer.toJson<String>(status),
      'aiSummary': serializer.toJson<String?>(aiSummary),
      'aiDisclaimerText': serializer.toJson<String?>(aiDisclaimerText),
      'aiProviderLabel': serializer.toJson<String?>(aiProviderLabel),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'consentRecordId': serializer.toJson<String?>(consentRecordId),
      'validatedAt': serializer.toJson<DateTime?>(validatedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Prescription copyWith({
    String? id,
    String? profileId,
    Value<String?> encryptedImagePath = const Value.absent(),
    Value<String?> imageSha256 = const Value.absent(),
    String? status,
    Value<String?> aiSummary = const Value.absent(),
    Value<String?> aiDisclaimerText = const Value.absent(),
    Value<String?> aiProviderLabel = const Value.absent(),
    Value<String?> errorMessage = const Value.absent(),
    Value<String?> consentRecordId = const Value.absent(),
    Value<DateTime?> validatedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Prescription(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    encryptedImagePath: encryptedImagePath.present
        ? encryptedImagePath.value
        : this.encryptedImagePath,
    imageSha256: imageSha256.present ? imageSha256.value : this.imageSha256,
    status: status ?? this.status,
    aiSummary: aiSummary.present ? aiSummary.value : this.aiSummary,
    aiDisclaimerText: aiDisclaimerText.present
        ? aiDisclaimerText.value
        : this.aiDisclaimerText,
    aiProviderLabel: aiProviderLabel.present
        ? aiProviderLabel.value
        : this.aiProviderLabel,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
    consentRecordId: consentRecordId.present
        ? consentRecordId.value
        : this.consentRecordId,
    validatedAt: validatedAt.present ? validatedAt.value : this.validatedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Prescription copyWithCompanion(PrescriptionsCompanion data) {
    return Prescription(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      encryptedImagePath: data.encryptedImagePath.present
          ? data.encryptedImagePath.value
          : this.encryptedImagePath,
      imageSha256: data.imageSha256.present
          ? data.imageSha256.value
          : this.imageSha256,
      status: data.status.present ? data.status.value : this.status,
      aiSummary: data.aiSummary.present ? data.aiSummary.value : this.aiSummary,
      aiDisclaimerText: data.aiDisclaimerText.present
          ? data.aiDisclaimerText.value
          : this.aiDisclaimerText,
      aiProviderLabel: data.aiProviderLabel.present
          ? data.aiProviderLabel.value
          : this.aiProviderLabel,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      consentRecordId: data.consentRecordId.present
          ? data.consentRecordId.value
          : this.consentRecordId,
      validatedAt: data.validatedAt.present
          ? data.validatedAt.value
          : this.validatedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Prescription(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('encryptedImagePath: $encryptedImagePath, ')
          ..write('imageSha256: $imageSha256, ')
          ..write('status: $status, ')
          ..write('aiSummary: $aiSummary, ')
          ..write('aiDisclaimerText: $aiDisclaimerText, ')
          ..write('aiProviderLabel: $aiProviderLabel, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('consentRecordId: $consentRecordId, ')
          ..write('validatedAt: $validatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    encryptedImagePath,
    imageSha256,
    status,
    aiSummary,
    aiDisclaimerText,
    aiProviderLabel,
    errorMessage,
    consentRecordId,
    validatedAt,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Prescription &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.encryptedImagePath == this.encryptedImagePath &&
          other.imageSha256 == this.imageSha256 &&
          other.status == this.status &&
          other.aiSummary == this.aiSummary &&
          other.aiDisclaimerText == this.aiDisclaimerText &&
          other.aiProviderLabel == this.aiProviderLabel &&
          other.errorMessage == this.errorMessage &&
          other.consentRecordId == this.consentRecordId &&
          other.validatedAt == this.validatedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class PrescriptionsCompanion extends UpdateCompanion<Prescription> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String?> encryptedImagePath;
  final Value<String?> imageSha256;
  final Value<String> status;
  final Value<String?> aiSummary;
  final Value<String?> aiDisclaimerText;
  final Value<String?> aiProviderLabel;
  final Value<String?> errorMessage;
  final Value<String?> consentRecordId;
  final Value<DateTime?> validatedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const PrescriptionsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.encryptedImagePath = const Value.absent(),
    this.imageSha256 = const Value.absent(),
    this.status = const Value.absent(),
    this.aiSummary = const Value.absent(),
    this.aiDisclaimerText = const Value.absent(),
    this.aiProviderLabel = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.consentRecordId = const Value.absent(),
    this.validatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PrescriptionsCompanion.insert({
    required String id,
    required String profileId,
    this.encryptedImagePath = const Value.absent(),
    this.imageSha256 = const Value.absent(),
    required String status,
    this.aiSummary = const Value.absent(),
    this.aiDisclaimerText = const Value.absent(),
    this.aiProviderLabel = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.consentRecordId = const Value.absent(),
    this.validatedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       status = Value(status),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Prescription> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? encryptedImagePath,
    Expression<String>? imageSha256,
    Expression<String>? status,
    Expression<String>? aiSummary,
    Expression<String>? aiDisclaimerText,
    Expression<String>? aiProviderLabel,
    Expression<String>? errorMessage,
    Expression<String>? consentRecordId,
    Expression<DateTime>? validatedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (encryptedImagePath != null)
        'encrypted_image_path': encryptedImagePath,
      if (imageSha256 != null) 'image_sha256': imageSha256,
      if (status != null) 'status': status,
      if (aiSummary != null) 'ai_summary': aiSummary,
      if (aiDisclaimerText != null) 'ai_disclaimer_text': aiDisclaimerText,
      if (aiProviderLabel != null) 'ai_provider_label': aiProviderLabel,
      if (errorMessage != null) 'error_message': errorMessage,
      if (consentRecordId != null) 'consent_record_id': consentRecordId,
      if (validatedAt != null) 'validated_at': validatedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PrescriptionsCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String?>? encryptedImagePath,
    Value<String?>? imageSha256,
    Value<String>? status,
    Value<String?>? aiSummary,
    Value<String?>? aiDisclaimerText,
    Value<String?>? aiProviderLabel,
    Value<String?>? errorMessage,
    Value<String?>? consentRecordId,
    Value<DateTime?>? validatedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return PrescriptionsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      encryptedImagePath: encryptedImagePath ?? this.encryptedImagePath,
      imageSha256: imageSha256 ?? this.imageSha256,
      status: status ?? this.status,
      aiSummary: aiSummary ?? this.aiSummary,
      aiDisclaimerText: aiDisclaimerText ?? this.aiDisclaimerText,
      aiProviderLabel: aiProviderLabel ?? this.aiProviderLabel,
      errorMessage: errorMessage ?? this.errorMessage,
      consentRecordId: consentRecordId ?? this.consentRecordId,
      validatedAt: validatedAt ?? this.validatedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (encryptedImagePath.present) {
      map['encrypted_image_path'] = Variable<String>(encryptedImagePath.value);
    }
    if (imageSha256.present) {
      map['image_sha256'] = Variable<String>(imageSha256.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (aiSummary.present) {
      map['ai_summary'] = Variable<String>(aiSummary.value);
    }
    if (aiDisclaimerText.present) {
      map['ai_disclaimer_text'] = Variable<String>(aiDisclaimerText.value);
    }
    if (aiProviderLabel.present) {
      map['ai_provider_label'] = Variable<String>(aiProviderLabel.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (consentRecordId.present) {
      map['consent_record_id'] = Variable<String>(consentRecordId.value);
    }
    if (validatedAt.present) {
      map['validated_at'] = Variable<DateTime>(validatedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrescriptionsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('encryptedImagePath: $encryptedImagePath, ')
          ..write('imageSha256: $imageSha256, ')
          ..write('status: $status, ')
          ..write('aiSummary: $aiSummary, ')
          ..write('aiDisclaimerText: $aiDisclaimerText, ')
          ..write('aiProviderLabel: $aiProviderLabel, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('consentRecordId: $consentRecordId, ')
          ..write('validatedAt: $validatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MedicationsTable extends Medications
    with TableInfo<$MedicationsTable, Medication> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES patient_profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sourcePrescriptionIdMeta =
      const VerificationMeta('sourcePrescriptionId');
  @override
  late final GeneratedColumn<String> sourcePrescriptionId =
      GeneratedColumn<String>(
        'source_prescription_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES prescriptions (id) ON DELETE SET NULL',
        ),
      );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dciOrGenericMeta = const VerificationMeta(
    'dciOrGeneric',
  );
  @override
  late final GeneratedColumn<String> dciOrGeneric = GeneratedColumn<String>(
    'dci_or_generic',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dosageTextMeta = const VerificationMeta(
    'dosageText',
  );
  @override
  late final GeneratedColumn<String> dosageText = GeneratedColumn<String>(
    'dosage_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formMeta = const VerificationMeta('form');
  @override
  late final GeneratedColumn<String> form = GeneratedColumn<String>(
    'form',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('tablet'),
  );
  static const VerificationMeta _instructionsMeta = const VerificationMeta(
    'instructions',
  );
  @override
  late final GeneratedColumn<String> instructions = GeneratedColumn<String>(
    'instructions',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _privateNotificationMeta =
      const VerificationMeta('privateNotification');
  @override
  late final GeneratedColumn<bool> privateNotification = GeneratedColumn<bool>(
    'private_notification',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("private_notification" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    sourcePrescriptionId,
    name,
    dciOrGeneric,
    dosageText,
    form,
    instructions,
    startDate,
    endDate,
    isActive,
    privateNotification,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medications';
  @override
  VerificationContext validateIntegrity(
    Insertable<Medication> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('source_prescription_id')) {
      context.handle(
        _sourcePrescriptionIdMeta,
        sourcePrescriptionId.isAcceptableOrUnknown(
          data['source_prescription_id']!,
          _sourcePrescriptionIdMeta,
        ),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('dci_or_generic')) {
      context.handle(
        _dciOrGenericMeta,
        dciOrGeneric.isAcceptableOrUnknown(
          data['dci_or_generic']!,
          _dciOrGenericMeta,
        ),
      );
    }
    if (data.containsKey('dosage_text')) {
      context.handle(
        _dosageTextMeta,
        dosageText.isAcceptableOrUnknown(data['dosage_text']!, _dosageTextMeta),
      );
    } else if (isInserting) {
      context.missing(_dosageTextMeta);
    }
    if (data.containsKey('form')) {
      context.handle(
        _formMeta,
        form.isAcceptableOrUnknown(data['form']!, _formMeta),
      );
    }
    if (data.containsKey('instructions')) {
      context.handle(
        _instructionsMeta,
        instructions.isAcceptableOrUnknown(
          data['instructions']!,
          _instructionsMeta,
        ),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('private_notification')) {
      context.handle(
        _privateNotificationMeta,
        privateNotification.isAcceptableOrUnknown(
          data['private_notification']!,
          _privateNotificationMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Medication map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Medication(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      sourcePrescriptionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_prescription_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      dciOrGeneric: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dci_or_generic'],
      ),
      dosageText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dosage_text'],
      )!,
      form: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form'],
      )!,
      instructions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instructions'],
      ),
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      privateNotification: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}private_notification'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $MedicationsTable createAlias(String alias) {
    return $MedicationsTable(attachedDatabase, alias);
  }
}

class Medication extends DataClass implements Insertable<Medication> {
  final String id;
  final String profileId;
  final String? sourcePrescriptionId;
  final String name;
  final String? dciOrGeneric;
  final String dosageText;
  final String form;
  final String? instructions;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;
  final bool privateNotification;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const Medication({
    required this.id,
    required this.profileId,
    this.sourcePrescriptionId,
    required this.name,
    this.dciOrGeneric,
    required this.dosageText,
    required this.form,
    this.instructions,
    required this.startDate,
    this.endDate,
    required this.isActive,
    required this.privateNotification,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    if (!nullToAbsent || sourcePrescriptionId != null) {
      map['source_prescription_id'] = Variable<String>(sourcePrescriptionId);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || dciOrGeneric != null) {
      map['dci_or_generic'] = Variable<String>(dciOrGeneric);
    }
    map['dosage_text'] = Variable<String>(dosageText);
    map['form'] = Variable<String>(form);
    if (!nullToAbsent || instructions != null) {
      map['instructions'] = Variable<String>(instructions);
    }
    map['start_date'] = Variable<DateTime>(startDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<DateTime>(endDate);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['private_notification'] = Variable<bool>(privateNotification);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  MedicationsCompanion toCompanion(bool nullToAbsent) {
    return MedicationsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      sourcePrescriptionId: sourcePrescriptionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourcePrescriptionId),
      name: Value(name),
      dciOrGeneric: dciOrGeneric == null && nullToAbsent
          ? const Value.absent()
          : Value(dciOrGeneric),
      dosageText: Value(dosageText),
      form: Value(form),
      instructions: instructions == null && nullToAbsent
          ? const Value.absent()
          : Value(instructions),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      isActive: Value(isActive),
      privateNotification: Value(privateNotification),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Medication.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Medication(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      sourcePrescriptionId: serializer.fromJson<String?>(
        json['sourcePrescriptionId'],
      ),
      name: serializer.fromJson<String>(json['name']),
      dciOrGeneric: serializer.fromJson<String?>(json['dciOrGeneric']),
      dosageText: serializer.fromJson<String>(json['dosageText']),
      form: serializer.fromJson<String>(json['form']),
      instructions: serializer.fromJson<String?>(json['instructions']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      privateNotification: serializer.fromJson<bool>(
        json['privateNotification'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'sourcePrescriptionId': serializer.toJson<String?>(sourcePrescriptionId),
      'name': serializer.toJson<String>(name),
      'dciOrGeneric': serializer.toJson<String?>(dciOrGeneric),
      'dosageText': serializer.toJson<String>(dosageText),
      'form': serializer.toJson<String>(form),
      'instructions': serializer.toJson<String?>(instructions),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime?>(endDate),
      'isActive': serializer.toJson<bool>(isActive),
      'privateNotification': serializer.toJson<bool>(privateNotification),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Medication copyWith({
    String? id,
    String? profileId,
    Value<String?> sourcePrescriptionId = const Value.absent(),
    String? name,
    Value<String?> dciOrGeneric = const Value.absent(),
    String? dosageText,
    String? form,
    Value<String?> instructions = const Value.absent(),
    DateTime? startDate,
    Value<DateTime?> endDate = const Value.absent(),
    bool? isActive,
    bool? privateNotification,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Medication(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    sourcePrescriptionId: sourcePrescriptionId.present
        ? sourcePrescriptionId.value
        : this.sourcePrescriptionId,
    name: name ?? this.name,
    dciOrGeneric: dciOrGeneric.present ? dciOrGeneric.value : this.dciOrGeneric,
    dosageText: dosageText ?? this.dosageText,
    form: form ?? this.form,
    instructions: instructions.present ? instructions.value : this.instructions,
    startDate: startDate ?? this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    isActive: isActive ?? this.isActive,
    privateNotification: privateNotification ?? this.privateNotification,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Medication copyWithCompanion(MedicationsCompanion data) {
    return Medication(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      sourcePrescriptionId: data.sourcePrescriptionId.present
          ? data.sourcePrescriptionId.value
          : this.sourcePrescriptionId,
      name: data.name.present ? data.name.value : this.name,
      dciOrGeneric: data.dciOrGeneric.present
          ? data.dciOrGeneric.value
          : this.dciOrGeneric,
      dosageText: data.dosageText.present
          ? data.dosageText.value
          : this.dosageText,
      form: data.form.present ? data.form.value : this.form,
      instructions: data.instructions.present
          ? data.instructions.value
          : this.instructions,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      privateNotification: data.privateNotification.present
          ? data.privateNotification.value
          : this.privateNotification,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Medication(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('sourcePrescriptionId: $sourcePrescriptionId, ')
          ..write('name: $name, ')
          ..write('dciOrGeneric: $dciOrGeneric, ')
          ..write('dosageText: $dosageText, ')
          ..write('form: $form, ')
          ..write('instructions: $instructions, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('isActive: $isActive, ')
          ..write('privateNotification: $privateNotification, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    sourcePrescriptionId,
    name,
    dciOrGeneric,
    dosageText,
    form,
    instructions,
    startDate,
    endDate,
    isActive,
    privateNotification,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Medication &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.sourcePrescriptionId == this.sourcePrescriptionId &&
          other.name == this.name &&
          other.dciOrGeneric == this.dciOrGeneric &&
          other.dosageText == this.dosageText &&
          other.form == this.form &&
          other.instructions == this.instructions &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.isActive == this.isActive &&
          other.privateNotification == this.privateNotification &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class MedicationsCompanion extends UpdateCompanion<Medication> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String?> sourcePrescriptionId;
  final Value<String> name;
  final Value<String?> dciOrGeneric;
  final Value<String> dosageText;
  final Value<String> form;
  final Value<String?> instructions;
  final Value<DateTime> startDate;
  final Value<DateTime?> endDate;
  final Value<bool> isActive;
  final Value<bool> privateNotification;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const MedicationsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.sourcePrescriptionId = const Value.absent(),
    this.name = const Value.absent(),
    this.dciOrGeneric = const Value.absent(),
    this.dosageText = const Value.absent(),
    this.form = const Value.absent(),
    this.instructions = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.isActive = const Value.absent(),
    this.privateNotification = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MedicationsCompanion.insert({
    required String id,
    required String profileId,
    this.sourcePrescriptionId = const Value.absent(),
    required String name,
    this.dciOrGeneric = const Value.absent(),
    required String dosageText,
    this.form = const Value.absent(),
    this.instructions = const Value.absent(),
    required DateTime startDate,
    this.endDate = const Value.absent(),
    this.isActive = const Value.absent(),
    this.privateNotification = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       name = Value(name),
       dosageText = Value(dosageText),
       startDate = Value(startDate),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Medication> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? sourcePrescriptionId,
    Expression<String>? name,
    Expression<String>? dciOrGeneric,
    Expression<String>? dosageText,
    Expression<String>? form,
    Expression<String>? instructions,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<bool>? isActive,
    Expression<bool>? privateNotification,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (sourcePrescriptionId != null)
        'source_prescription_id': sourcePrescriptionId,
      if (name != null) 'name': name,
      if (dciOrGeneric != null) 'dci_or_generic': dciOrGeneric,
      if (dosageText != null) 'dosage_text': dosageText,
      if (form != null) 'form': form,
      if (instructions != null) 'instructions': instructions,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (isActive != null) 'is_active': isActive,
      if (privateNotification != null)
        'private_notification': privateNotification,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MedicationsCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String?>? sourcePrescriptionId,
    Value<String>? name,
    Value<String?>? dciOrGeneric,
    Value<String>? dosageText,
    Value<String>? form,
    Value<String?>? instructions,
    Value<DateTime>? startDate,
    Value<DateTime?>? endDate,
    Value<bool>? isActive,
    Value<bool>? privateNotification,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return MedicationsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      sourcePrescriptionId: sourcePrescriptionId ?? this.sourcePrescriptionId,
      name: name ?? this.name,
      dciOrGeneric: dciOrGeneric ?? this.dciOrGeneric,
      dosageText: dosageText ?? this.dosageText,
      form: form ?? this.form,
      instructions: instructions ?? this.instructions,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      privateNotification: privateNotification ?? this.privateNotification,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (sourcePrescriptionId.present) {
      map['source_prescription_id'] = Variable<String>(
        sourcePrescriptionId.value,
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (dciOrGeneric.present) {
      map['dci_or_generic'] = Variable<String>(dciOrGeneric.value);
    }
    if (dosageText.present) {
      map['dosage_text'] = Variable<String>(dosageText.value);
    }
    if (form.present) {
      map['form'] = Variable<String>(form.value);
    }
    if (instructions.present) {
      map['instructions'] = Variable<String>(instructions.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (privateNotification.present) {
      map['private_notification'] = Variable<bool>(privateNotification.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicationsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('sourcePrescriptionId: $sourcePrescriptionId, ')
          ..write('name: $name, ')
          ..write('dciOrGeneric: $dciOrGeneric, ')
          ..write('dosageText: $dosageText, ')
          ..write('form: $form, ')
          ..write('instructions: $instructions, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('isActive: $isActive, ')
          ..write('privateNotification: $privateNotification, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MedicationSchedulesTable extends MedicationSchedules
    with TableInfo<$MedicationSchedulesTable, MedicationSchedule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicationSchedulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _medicationIdMeta = const VerificationMeta(
    'medicationId',
  );
  @override
  late final GeneratedColumn<String> medicationId = GeneratedColumn<String>(
    'medication_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES medications (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _timeOfDayMinutesMeta = const VerificationMeta(
    'timeOfDayMinutes',
  );
  @override
  late final GeneratedColumn<int> timeOfDayMinutes = GeneratedColumn<int>(
    'time_of_day_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recurrenceTypeMeta = const VerificationMeta(
    'recurrenceType',
  );
  @override
  late final GeneratedColumn<String> recurrenceType = GeneratedColumn<String>(
    'recurrence_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('daily'),
  );
  static const VerificationMeta _weekdaysMaskMeta = const VerificationMeta(
    'weekdaysMask',
  );
  @override
  late final GeneratedColumn<int> weekdaysMask = GeneratedColumn<int>(
    'weekdays_mask',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intervalDaysMeta = const VerificationMeta(
    'intervalDays',
  );
  @override
  late final GeneratedColumn<int> intervalDays = GeneratedColumn<int>(
    'interval_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doseQuantityTextMeta = const VerificationMeta(
    'doseQuantityText',
  );
  @override
  late final GeneratedColumn<String> doseQuantityText = GeneratedColumn<String>(
    'dose_quantity_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('1'),
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    medicationId,
    timeOfDayMinutes,
    recurrenceType,
    weekdaysMask,
    intervalDays,
    doseQuantityText,
    isEnabled,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medication_schedules';
  @override
  VerificationContext validateIntegrity(
    Insertable<MedicationSchedule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('medication_id')) {
      context.handle(
        _medicationIdMeta,
        medicationId.isAcceptableOrUnknown(
          data['medication_id']!,
          _medicationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_medicationIdMeta);
    }
    if (data.containsKey('time_of_day_minutes')) {
      context.handle(
        _timeOfDayMinutesMeta,
        timeOfDayMinutes.isAcceptableOrUnknown(
          data['time_of_day_minutes']!,
          _timeOfDayMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timeOfDayMinutesMeta);
    }
    if (data.containsKey('recurrence_type')) {
      context.handle(
        _recurrenceTypeMeta,
        recurrenceType.isAcceptableOrUnknown(
          data['recurrence_type']!,
          _recurrenceTypeMeta,
        ),
      );
    }
    if (data.containsKey('weekdays_mask')) {
      context.handle(
        _weekdaysMaskMeta,
        weekdaysMask.isAcceptableOrUnknown(
          data['weekdays_mask']!,
          _weekdaysMaskMeta,
        ),
      );
    }
    if (data.containsKey('interval_days')) {
      context.handle(
        _intervalDaysMeta,
        intervalDays.isAcceptableOrUnknown(
          data['interval_days']!,
          _intervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('dose_quantity_text')) {
      context.handle(
        _doseQuantityTextMeta,
        doseQuantityText.isAcceptableOrUnknown(
          data['dose_quantity_text']!,
          _doseQuantityTextMeta,
        ),
      );
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MedicationSchedule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedicationSchedule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      medicationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medication_id'],
      )!,
      timeOfDayMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}time_of_day_minutes'],
      )!,
      recurrenceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recurrence_type'],
      )!,
      weekdaysMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekdays_mask'],
      ),
      intervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_days'],
      ),
      doseQuantityText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dose_quantity_text'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MedicationSchedulesTable createAlias(String alias) {
    return $MedicationSchedulesTable(attachedDatabase, alias);
  }
}

class MedicationSchedule extends DataClass
    implements Insertable<MedicationSchedule> {
  final String id;
  final String medicationId;
  final int timeOfDayMinutes;
  final String recurrenceType;
  final int? weekdaysMask;
  final int? intervalDays;
  final String doseQuantityText;
  final bool isEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;
  const MedicationSchedule({
    required this.id,
    required this.medicationId,
    required this.timeOfDayMinutes,
    required this.recurrenceType,
    this.weekdaysMask,
    this.intervalDays,
    required this.doseQuantityText,
    required this.isEnabled,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['medication_id'] = Variable<String>(medicationId);
    map['time_of_day_minutes'] = Variable<int>(timeOfDayMinutes);
    map['recurrence_type'] = Variable<String>(recurrenceType);
    if (!nullToAbsent || weekdaysMask != null) {
      map['weekdays_mask'] = Variable<int>(weekdaysMask);
    }
    if (!nullToAbsent || intervalDays != null) {
      map['interval_days'] = Variable<int>(intervalDays);
    }
    map['dose_quantity_text'] = Variable<String>(doseQuantityText);
    map['is_enabled'] = Variable<bool>(isEnabled);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MedicationSchedulesCompanion toCompanion(bool nullToAbsent) {
    return MedicationSchedulesCompanion(
      id: Value(id),
      medicationId: Value(medicationId),
      timeOfDayMinutes: Value(timeOfDayMinutes),
      recurrenceType: Value(recurrenceType),
      weekdaysMask: weekdaysMask == null && nullToAbsent
          ? const Value.absent()
          : Value(weekdaysMask),
      intervalDays: intervalDays == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalDays),
      doseQuantityText: Value(doseQuantityText),
      isEnabled: Value(isEnabled),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory MedicationSchedule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedicationSchedule(
      id: serializer.fromJson<String>(json['id']),
      medicationId: serializer.fromJson<String>(json['medicationId']),
      timeOfDayMinutes: serializer.fromJson<int>(json['timeOfDayMinutes']),
      recurrenceType: serializer.fromJson<String>(json['recurrenceType']),
      weekdaysMask: serializer.fromJson<int?>(json['weekdaysMask']),
      intervalDays: serializer.fromJson<int?>(json['intervalDays']),
      doseQuantityText: serializer.fromJson<String>(json['doseQuantityText']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'medicationId': serializer.toJson<String>(medicationId),
      'timeOfDayMinutes': serializer.toJson<int>(timeOfDayMinutes),
      'recurrenceType': serializer.toJson<String>(recurrenceType),
      'weekdaysMask': serializer.toJson<int?>(weekdaysMask),
      'intervalDays': serializer.toJson<int?>(intervalDays),
      'doseQuantityText': serializer.toJson<String>(doseQuantityText),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MedicationSchedule copyWith({
    String? id,
    String? medicationId,
    int? timeOfDayMinutes,
    String? recurrenceType,
    Value<int?> weekdaysMask = const Value.absent(),
    Value<int?> intervalDays = const Value.absent(),
    String? doseQuantityText,
    bool? isEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => MedicationSchedule(
    id: id ?? this.id,
    medicationId: medicationId ?? this.medicationId,
    timeOfDayMinutes: timeOfDayMinutes ?? this.timeOfDayMinutes,
    recurrenceType: recurrenceType ?? this.recurrenceType,
    weekdaysMask: weekdaysMask.present ? weekdaysMask.value : this.weekdaysMask,
    intervalDays: intervalDays.present ? intervalDays.value : this.intervalDays,
    doseQuantityText: doseQuantityText ?? this.doseQuantityText,
    isEnabled: isEnabled ?? this.isEnabled,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MedicationSchedule copyWithCompanion(MedicationSchedulesCompanion data) {
    return MedicationSchedule(
      id: data.id.present ? data.id.value : this.id,
      medicationId: data.medicationId.present
          ? data.medicationId.value
          : this.medicationId,
      timeOfDayMinutes: data.timeOfDayMinutes.present
          ? data.timeOfDayMinutes.value
          : this.timeOfDayMinutes,
      recurrenceType: data.recurrenceType.present
          ? data.recurrenceType.value
          : this.recurrenceType,
      weekdaysMask: data.weekdaysMask.present
          ? data.weekdaysMask.value
          : this.weekdaysMask,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      doseQuantityText: data.doseQuantityText.present
          ? data.doseQuantityText.value
          : this.doseQuantityText,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedicationSchedule(')
          ..write('id: $id, ')
          ..write('medicationId: $medicationId, ')
          ..write('timeOfDayMinutes: $timeOfDayMinutes, ')
          ..write('recurrenceType: $recurrenceType, ')
          ..write('weekdaysMask: $weekdaysMask, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('doseQuantityText: $doseQuantityText, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    medicationId,
    timeOfDayMinutes,
    recurrenceType,
    weekdaysMask,
    intervalDays,
    doseQuantityText,
    isEnabled,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedicationSchedule &&
          other.id == this.id &&
          other.medicationId == this.medicationId &&
          other.timeOfDayMinutes == this.timeOfDayMinutes &&
          other.recurrenceType == this.recurrenceType &&
          other.weekdaysMask == this.weekdaysMask &&
          other.intervalDays == this.intervalDays &&
          other.doseQuantityText == this.doseQuantityText &&
          other.isEnabled == this.isEnabled &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MedicationSchedulesCompanion extends UpdateCompanion<MedicationSchedule> {
  final Value<String> id;
  final Value<String> medicationId;
  final Value<int> timeOfDayMinutes;
  final Value<String> recurrenceType;
  final Value<int?> weekdaysMask;
  final Value<int?> intervalDays;
  final Value<String> doseQuantityText;
  final Value<bool> isEnabled;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const MedicationSchedulesCompanion({
    this.id = const Value.absent(),
    this.medicationId = const Value.absent(),
    this.timeOfDayMinutes = const Value.absent(),
    this.recurrenceType = const Value.absent(),
    this.weekdaysMask = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.doseQuantityText = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MedicationSchedulesCompanion.insert({
    required String id,
    required String medicationId,
    required int timeOfDayMinutes,
    this.recurrenceType = const Value.absent(),
    this.weekdaysMask = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.doseQuantityText = const Value.absent(),
    this.isEnabled = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       medicationId = Value(medicationId),
       timeOfDayMinutes = Value(timeOfDayMinutes),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<MedicationSchedule> custom({
    Expression<String>? id,
    Expression<String>? medicationId,
    Expression<int>? timeOfDayMinutes,
    Expression<String>? recurrenceType,
    Expression<int>? weekdaysMask,
    Expression<int>? intervalDays,
    Expression<String>? doseQuantityText,
    Expression<bool>? isEnabled,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (medicationId != null) 'medication_id': medicationId,
      if (timeOfDayMinutes != null) 'time_of_day_minutes': timeOfDayMinutes,
      if (recurrenceType != null) 'recurrence_type': recurrenceType,
      if (weekdaysMask != null) 'weekdays_mask': weekdaysMask,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (doseQuantityText != null) 'dose_quantity_text': doseQuantityText,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MedicationSchedulesCompanion copyWith({
    Value<String>? id,
    Value<String>? medicationId,
    Value<int>? timeOfDayMinutes,
    Value<String>? recurrenceType,
    Value<int?>? weekdaysMask,
    Value<int?>? intervalDays,
    Value<String>? doseQuantityText,
    Value<bool>? isEnabled,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return MedicationSchedulesCompanion(
      id: id ?? this.id,
      medicationId: medicationId ?? this.medicationId,
      timeOfDayMinutes: timeOfDayMinutes ?? this.timeOfDayMinutes,
      recurrenceType: recurrenceType ?? this.recurrenceType,
      weekdaysMask: weekdaysMask ?? this.weekdaysMask,
      intervalDays: intervalDays ?? this.intervalDays,
      doseQuantityText: doseQuantityText ?? this.doseQuantityText,
      isEnabled: isEnabled ?? this.isEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (medicationId.present) {
      map['medication_id'] = Variable<String>(medicationId.value);
    }
    if (timeOfDayMinutes.present) {
      map['time_of_day_minutes'] = Variable<int>(timeOfDayMinutes.value);
    }
    if (recurrenceType.present) {
      map['recurrence_type'] = Variable<String>(recurrenceType.value);
    }
    if (weekdaysMask.present) {
      map['weekdays_mask'] = Variable<int>(weekdaysMask.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<int>(intervalDays.value);
    }
    if (doseQuantityText.present) {
      map['dose_quantity_text'] = Variable<String>(doseQuantityText.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicationSchedulesCompanion(')
          ..write('id: $id, ')
          ..write('medicationId: $medicationId, ')
          ..write('timeOfDayMinutes: $timeOfDayMinutes, ')
          ..write('recurrenceType: $recurrenceType, ')
          ..write('weekdaysMask: $weekdaysMask, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('doseQuantityText: $doseQuantityText, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IntakeLogsTable extends IntakeLogs
    with TableInfo<$IntakeLogsTable, IntakeLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IntakeLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduleIdMeta = const VerificationMeta(
    'scheduleId',
  );
  @override
  late final GeneratedColumn<String> scheduleId = GeneratedColumn<String>(
    'schedule_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES medication_schedules (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _medicationIdMeta = const VerificationMeta(
    'medicationId',
  );
  @override
  late final GeneratedColumn<String> medicationId = GeneratedColumn<String>(
    'medication_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES medications (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES patient_profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _scheduledAtMeta = const VerificationMeta(
    'scheduledAt',
  );
  @override
  late final GeneratedColumn<DateTime> scheduledAt = GeneratedColumn<DateTime>(
    'scheduled_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timezoneIdMeta = const VerificationMeta(
    'timezoneId',
  );
  @override
  late final GeneratedColumn<String> timezoneId = GeneratedColumn<String>(
    'timezone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Africa/Ouagadougou'),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionAtMeta = const VerificationMeta(
    'actionAt',
  );
  @override
  late final GeneratedColumn<DateTime> actionAt = GeneratedColumn<DateTime>(
    'action_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _snoozedUntilMeta = const VerificationMeta(
    'snoozedUntil',
  );
  @override
  late final GeneratedColumn<DateTime> snoozedUntil = GeneratedColumn<DateTime>(
    'snoozed_until',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    scheduleId,
    medicationId,
    profileId,
    scheduledAt,
    timezoneId,
    status,
    actionAt,
    snoozedUntil,
    note,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'intake_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<IntakeLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('schedule_id')) {
      context.handle(
        _scheduleIdMeta,
        scheduleId.isAcceptableOrUnknown(data['schedule_id']!, _scheduleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_scheduleIdMeta);
    }
    if (data.containsKey('medication_id')) {
      context.handle(
        _medicationIdMeta,
        medicationId.isAcceptableOrUnknown(
          data['medication_id']!,
          _medicationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_medicationIdMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('scheduled_at')) {
      context.handle(
        _scheduledAtMeta,
        scheduledAt.isAcceptableOrUnknown(
          data['scheduled_at']!,
          _scheduledAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledAtMeta);
    }
    if (data.containsKey('timezone_id')) {
      context.handle(
        _timezoneIdMeta,
        timezoneId.isAcceptableOrUnknown(data['timezone_id']!, _timezoneIdMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('action_at')) {
      context.handle(
        _actionAtMeta,
        actionAt.isAcceptableOrUnknown(data['action_at']!, _actionAtMeta),
      );
    }
    if (data.containsKey('snoozed_until')) {
      context.handle(
        _snoozedUntilMeta,
        snoozedUntil.isAcceptableOrUnknown(
          data['snoozed_until']!,
          _snoozedUntilMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {scheduleId, scheduledAt},
  ];
  @override
  IntakeLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IntakeLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      scheduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_id'],
      )!,
      medicationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medication_id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      scheduledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scheduled_at'],
      )!,
      timezoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      actionAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}action_at'],
      ),
      snoozedUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}snoozed_until'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $IntakeLogsTable createAlias(String alias) {
    return $IntakeLogsTable(attachedDatabase, alias);
  }
}

class IntakeLog extends DataClass implements Insertable<IntakeLog> {
  final String id;
  final String scheduleId;
  final String medicationId;
  final String profileId;
  final DateTime scheduledAt;
  final String timezoneId;
  final String status;
  final DateTime? actionAt;
  final DateTime? snoozedUntil;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
  const IntakeLog({
    required this.id,
    required this.scheduleId,
    required this.medicationId,
    required this.profileId,
    required this.scheduledAt,
    required this.timezoneId,
    required this.status,
    this.actionAt,
    this.snoozedUntil,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['schedule_id'] = Variable<String>(scheduleId);
    map['medication_id'] = Variable<String>(medicationId);
    map['profile_id'] = Variable<String>(profileId);
    map['scheduled_at'] = Variable<DateTime>(scheduledAt);
    map['timezone_id'] = Variable<String>(timezoneId);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || actionAt != null) {
      map['action_at'] = Variable<DateTime>(actionAt);
    }
    if (!nullToAbsent || snoozedUntil != null) {
      map['snoozed_until'] = Variable<DateTime>(snoozedUntil);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  IntakeLogsCompanion toCompanion(bool nullToAbsent) {
    return IntakeLogsCompanion(
      id: Value(id),
      scheduleId: Value(scheduleId),
      medicationId: Value(medicationId),
      profileId: Value(profileId),
      scheduledAt: Value(scheduledAt),
      timezoneId: Value(timezoneId),
      status: Value(status),
      actionAt: actionAt == null && nullToAbsent
          ? const Value.absent()
          : Value(actionAt),
      snoozedUntil: snoozedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(snoozedUntil),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory IntakeLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IntakeLog(
      id: serializer.fromJson<String>(json['id']),
      scheduleId: serializer.fromJson<String>(json['scheduleId']),
      medicationId: serializer.fromJson<String>(json['medicationId']),
      profileId: serializer.fromJson<String>(json['profileId']),
      scheduledAt: serializer.fromJson<DateTime>(json['scheduledAt']),
      timezoneId: serializer.fromJson<String>(json['timezoneId']),
      status: serializer.fromJson<String>(json['status']),
      actionAt: serializer.fromJson<DateTime?>(json['actionAt']),
      snoozedUntil: serializer.fromJson<DateTime?>(json['snoozedUntil']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'scheduleId': serializer.toJson<String>(scheduleId),
      'medicationId': serializer.toJson<String>(medicationId),
      'profileId': serializer.toJson<String>(profileId),
      'scheduledAt': serializer.toJson<DateTime>(scheduledAt),
      'timezoneId': serializer.toJson<String>(timezoneId),
      'status': serializer.toJson<String>(status),
      'actionAt': serializer.toJson<DateTime?>(actionAt),
      'snoozedUntil': serializer.toJson<DateTime?>(snoozedUntil),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  IntakeLog copyWith({
    String? id,
    String? scheduleId,
    String? medicationId,
    String? profileId,
    DateTime? scheduledAt,
    String? timezoneId,
    String? status,
    Value<DateTime?> actionAt = const Value.absent(),
    Value<DateTime?> snoozedUntil = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => IntakeLog(
    id: id ?? this.id,
    scheduleId: scheduleId ?? this.scheduleId,
    medicationId: medicationId ?? this.medicationId,
    profileId: profileId ?? this.profileId,
    scheduledAt: scheduledAt ?? this.scheduledAt,
    timezoneId: timezoneId ?? this.timezoneId,
    status: status ?? this.status,
    actionAt: actionAt.present ? actionAt.value : this.actionAt,
    snoozedUntil: snoozedUntil.present ? snoozedUntil.value : this.snoozedUntil,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  IntakeLog copyWithCompanion(IntakeLogsCompanion data) {
    return IntakeLog(
      id: data.id.present ? data.id.value : this.id,
      scheduleId: data.scheduleId.present
          ? data.scheduleId.value
          : this.scheduleId,
      medicationId: data.medicationId.present
          ? data.medicationId.value
          : this.medicationId,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      scheduledAt: data.scheduledAt.present
          ? data.scheduledAt.value
          : this.scheduledAt,
      timezoneId: data.timezoneId.present
          ? data.timezoneId.value
          : this.timezoneId,
      status: data.status.present ? data.status.value : this.status,
      actionAt: data.actionAt.present ? data.actionAt.value : this.actionAt,
      snoozedUntil: data.snoozedUntil.present
          ? data.snoozedUntil.value
          : this.snoozedUntil,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IntakeLog(')
          ..write('id: $id, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('medicationId: $medicationId, ')
          ..write('profileId: $profileId, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('timezoneId: $timezoneId, ')
          ..write('status: $status, ')
          ..write('actionAt: $actionAt, ')
          ..write('snoozedUntil: $snoozedUntil, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    scheduleId,
    medicationId,
    profileId,
    scheduledAt,
    timezoneId,
    status,
    actionAt,
    snoozedUntil,
    note,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IntakeLog &&
          other.id == this.id &&
          other.scheduleId == this.scheduleId &&
          other.medicationId == this.medicationId &&
          other.profileId == this.profileId &&
          other.scheduledAt == this.scheduledAt &&
          other.timezoneId == this.timezoneId &&
          other.status == this.status &&
          other.actionAt == this.actionAt &&
          other.snoozedUntil == this.snoozedUntil &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class IntakeLogsCompanion extends UpdateCompanion<IntakeLog> {
  final Value<String> id;
  final Value<String> scheduleId;
  final Value<String> medicationId;
  final Value<String> profileId;
  final Value<DateTime> scheduledAt;
  final Value<String> timezoneId;
  final Value<String> status;
  final Value<DateTime?> actionAt;
  final Value<DateTime?> snoozedUntil;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const IntakeLogsCompanion({
    this.id = const Value.absent(),
    this.scheduleId = const Value.absent(),
    this.medicationId = const Value.absent(),
    this.profileId = const Value.absent(),
    this.scheduledAt = const Value.absent(),
    this.timezoneId = const Value.absent(),
    this.status = const Value.absent(),
    this.actionAt = const Value.absent(),
    this.snoozedUntil = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IntakeLogsCompanion.insert({
    required String id,
    required String scheduleId,
    required String medicationId,
    required String profileId,
    required DateTime scheduledAt,
    this.timezoneId = const Value.absent(),
    required String status,
    this.actionAt = const Value.absent(),
    this.snoozedUntil = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       scheduleId = Value(scheduleId),
       medicationId = Value(medicationId),
       profileId = Value(profileId),
       scheduledAt = Value(scheduledAt),
       status = Value(status),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<IntakeLog> custom({
    Expression<String>? id,
    Expression<String>? scheduleId,
    Expression<String>? medicationId,
    Expression<String>? profileId,
    Expression<DateTime>? scheduledAt,
    Expression<String>? timezoneId,
    Expression<String>? status,
    Expression<DateTime>? actionAt,
    Expression<DateTime>? snoozedUntil,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scheduleId != null) 'schedule_id': scheduleId,
      if (medicationId != null) 'medication_id': medicationId,
      if (profileId != null) 'profile_id': profileId,
      if (scheduledAt != null) 'scheduled_at': scheduledAt,
      if (timezoneId != null) 'timezone_id': timezoneId,
      if (status != null) 'status': status,
      if (actionAt != null) 'action_at': actionAt,
      if (snoozedUntil != null) 'snoozed_until': snoozedUntil,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IntakeLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? scheduleId,
    Value<String>? medicationId,
    Value<String>? profileId,
    Value<DateTime>? scheduledAt,
    Value<String>? timezoneId,
    Value<String>? status,
    Value<DateTime?>? actionAt,
    Value<DateTime?>? snoozedUntil,
    Value<String?>? note,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return IntakeLogsCompanion(
      id: id ?? this.id,
      scheduleId: scheduleId ?? this.scheduleId,
      medicationId: medicationId ?? this.medicationId,
      profileId: profileId ?? this.profileId,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      timezoneId: timezoneId ?? this.timezoneId,
      status: status ?? this.status,
      actionAt: actionAt ?? this.actionAt,
      snoozedUntil: snoozedUntil ?? this.snoozedUntil,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (scheduleId.present) {
      map['schedule_id'] = Variable<String>(scheduleId.value);
    }
    if (medicationId.present) {
      map['medication_id'] = Variable<String>(medicationId.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (scheduledAt.present) {
      map['scheduled_at'] = Variable<DateTime>(scheduledAt.value);
    }
    if (timezoneId.present) {
      map['timezone_id'] = Variable<String>(timezoneId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (actionAt.present) {
      map['action_at'] = Variable<DateTime>(actionAt.value);
    }
    if (snoozedUntil.present) {
      map['snoozed_until'] = Variable<DateTime>(snoozedUntil.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IntakeLogsCompanion(')
          ..write('id: $id, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('medicationId: $medicationId, ')
          ..write('profileId: $profileId, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('timezoneId: $timezoneId, ')
          ..write('status: $status, ')
          ..write('actionAt: $actionAt, ')
          ..write('snoozedUntil: $snoozedUntil, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrescriptionItemsTable extends PrescriptionItems
    with TableInfo<$PrescriptionItemsTable, PrescriptionItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrescriptionItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prescriptionIdMeta = const VerificationMeta(
    'prescriptionId',
  );
  @override
  late final GeneratedColumn<String> prescriptionId = GeneratedColumn<String>(
    'prescription_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES prescriptions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _extractedNameMeta = const VerificationMeta(
    'extractedName',
  );
  @override
  late final GeneratedColumn<String> extractedName = GeneratedColumn<String>(
    'extracted_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _extractedDosageMeta = const VerificationMeta(
    'extractedDosage',
  );
  @override
  late final GeneratedColumn<String> extractedDosage = GeneratedColumn<String>(
    'extracted_dosage',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _extractedFrequencyMeta =
      const VerificationMeta('extractedFrequency');
  @override
  late final GeneratedColumn<String> extractedFrequency =
      GeneratedColumn<String>(
        'extracted_frequency',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _extractedDurationMeta = const VerificationMeta(
    'extractedDuration',
  );
  @override
  late final GeneratedColumn<String> extractedDuration =
      GeneratedColumn<String>(
        'extracted_duration',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _extractedInstructionsMeta =
      const VerificationMeta('extractedInstructions');
  @override
  late final GeneratedColumn<String> extractedInstructions =
      GeneratedColumn<String>(
        'extracted_instructions',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _suggestedTimesJsonMeta =
      const VerificationMeta('suggestedTimesJson');
  @override
  late final GeneratedColumn<String> suggestedTimesJson =
      GeneratedColumn<String>(
        'suggested_times_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _needsVerificationJsonMeta =
      const VerificationMeta('needsVerificationJson');
  @override
  late final GeneratedColumn<String> needsVerificationJson =
      GeneratedColumn<String>(
        'needs_verification_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _pedagogicalExplanationMeta =
      const VerificationMeta('pedagogicalExplanation');
  @override
  late final GeneratedColumn<String> pedagogicalExplanation =
      GeneratedColumn<String>(
        'pedagogical_explanation',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _validatedNameMeta = const VerificationMeta(
    'validatedName',
  );
  @override
  late final GeneratedColumn<String> validatedName = GeneratedColumn<String>(
    'validated_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _validatedDosageMeta = const VerificationMeta(
    'validatedDosage',
  );
  @override
  late final GeneratedColumn<String> validatedDosage = GeneratedColumn<String>(
    'validated_dosage',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _validatedFrequencyMeta =
      const VerificationMeta('validatedFrequency');
  @override
  late final GeneratedColumn<String> validatedFrequency =
      GeneratedColumn<String>(
        'validated_frequency',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isUserValidatedMeta = const VerificationMeta(
    'isUserValidated',
  );
  @override
  late final GeneratedColumn<bool> isUserValidated = GeneratedColumn<bool>(
    'is_user_validated',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_user_validated" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _convertedMedicationIdMeta =
      const VerificationMeta('convertedMedicationId');
  @override
  late final GeneratedColumn<String> convertedMedicationId =
      GeneratedColumn<String>(
        'converted_medication_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES medications (id) ON DELETE SET NULL',
        ),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    prescriptionId,
    extractedName,
    extractedDosage,
    extractedFrequency,
    extractedDuration,
    extractedInstructions,
    suggestedTimesJson,
    needsVerificationJson,
    pedagogicalExplanation,
    validatedName,
    validatedDosage,
    validatedFrequency,
    isUserValidated,
    convertedMedicationId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prescription_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrescriptionItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('prescription_id')) {
      context.handle(
        _prescriptionIdMeta,
        prescriptionId.isAcceptableOrUnknown(
          data['prescription_id']!,
          _prescriptionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_prescriptionIdMeta);
    }
    if (data.containsKey('extracted_name')) {
      context.handle(
        _extractedNameMeta,
        extractedName.isAcceptableOrUnknown(
          data['extracted_name']!,
          _extractedNameMeta,
        ),
      );
    }
    if (data.containsKey('extracted_dosage')) {
      context.handle(
        _extractedDosageMeta,
        extractedDosage.isAcceptableOrUnknown(
          data['extracted_dosage']!,
          _extractedDosageMeta,
        ),
      );
    }
    if (data.containsKey('extracted_frequency')) {
      context.handle(
        _extractedFrequencyMeta,
        extractedFrequency.isAcceptableOrUnknown(
          data['extracted_frequency']!,
          _extractedFrequencyMeta,
        ),
      );
    }
    if (data.containsKey('extracted_duration')) {
      context.handle(
        _extractedDurationMeta,
        extractedDuration.isAcceptableOrUnknown(
          data['extracted_duration']!,
          _extractedDurationMeta,
        ),
      );
    }
    if (data.containsKey('extracted_instructions')) {
      context.handle(
        _extractedInstructionsMeta,
        extractedInstructions.isAcceptableOrUnknown(
          data['extracted_instructions']!,
          _extractedInstructionsMeta,
        ),
      );
    }
    if (data.containsKey('suggested_times_json')) {
      context.handle(
        _suggestedTimesJsonMeta,
        suggestedTimesJson.isAcceptableOrUnknown(
          data['suggested_times_json']!,
          _suggestedTimesJsonMeta,
        ),
      );
    }
    if (data.containsKey('needs_verification_json')) {
      context.handle(
        _needsVerificationJsonMeta,
        needsVerificationJson.isAcceptableOrUnknown(
          data['needs_verification_json']!,
          _needsVerificationJsonMeta,
        ),
      );
    }
    if (data.containsKey('pedagogical_explanation')) {
      context.handle(
        _pedagogicalExplanationMeta,
        pedagogicalExplanation.isAcceptableOrUnknown(
          data['pedagogical_explanation']!,
          _pedagogicalExplanationMeta,
        ),
      );
    }
    if (data.containsKey('validated_name')) {
      context.handle(
        _validatedNameMeta,
        validatedName.isAcceptableOrUnknown(
          data['validated_name']!,
          _validatedNameMeta,
        ),
      );
    }
    if (data.containsKey('validated_dosage')) {
      context.handle(
        _validatedDosageMeta,
        validatedDosage.isAcceptableOrUnknown(
          data['validated_dosage']!,
          _validatedDosageMeta,
        ),
      );
    }
    if (data.containsKey('validated_frequency')) {
      context.handle(
        _validatedFrequencyMeta,
        validatedFrequency.isAcceptableOrUnknown(
          data['validated_frequency']!,
          _validatedFrequencyMeta,
        ),
      );
    }
    if (data.containsKey('is_user_validated')) {
      context.handle(
        _isUserValidatedMeta,
        isUserValidated.isAcceptableOrUnknown(
          data['is_user_validated']!,
          _isUserValidatedMeta,
        ),
      );
    }
    if (data.containsKey('converted_medication_id')) {
      context.handle(
        _convertedMedicationIdMeta,
        convertedMedicationId.isAcceptableOrUnknown(
          data['converted_medication_id']!,
          _convertedMedicationIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PrescriptionItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrescriptionItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      prescriptionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prescription_id'],
      )!,
      extractedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extracted_name'],
      ),
      extractedDosage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extracted_dosage'],
      ),
      extractedFrequency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extracted_frequency'],
      ),
      extractedDuration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extracted_duration'],
      ),
      extractedInstructions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extracted_instructions'],
      ),
      suggestedTimesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}suggested_times_json'],
      ),
      needsVerificationJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}needs_verification_json'],
      )!,
      pedagogicalExplanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pedagogical_explanation'],
      ),
      validatedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}validated_name'],
      ),
      validatedDosage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}validated_dosage'],
      ),
      validatedFrequency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}validated_frequency'],
      ),
      isUserValidated: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_user_validated'],
      )!,
      convertedMedicationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}converted_medication_id'],
      ),
    );
  }

  @override
  $PrescriptionItemsTable createAlias(String alias) {
    return $PrescriptionItemsTable(attachedDatabase, alias);
  }
}

class PrescriptionItem extends DataClass
    implements Insertable<PrescriptionItem> {
  final String id;
  final String prescriptionId;
  final String? extractedName;
  final String? extractedDosage;
  final String? extractedFrequency;
  final String? extractedDuration;
  final String? extractedInstructions;
  final String? suggestedTimesJson;
  final String needsVerificationJson;
  final String? pedagogicalExplanation;
  final String? validatedName;
  final String? validatedDosage;
  final String? validatedFrequency;
  final bool isUserValidated;
  final String? convertedMedicationId;
  const PrescriptionItem({
    required this.id,
    required this.prescriptionId,
    this.extractedName,
    this.extractedDosage,
    this.extractedFrequency,
    this.extractedDuration,
    this.extractedInstructions,
    this.suggestedTimesJson,
    required this.needsVerificationJson,
    this.pedagogicalExplanation,
    this.validatedName,
    this.validatedDosage,
    this.validatedFrequency,
    required this.isUserValidated,
    this.convertedMedicationId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['prescription_id'] = Variable<String>(prescriptionId);
    if (!nullToAbsent || extractedName != null) {
      map['extracted_name'] = Variable<String>(extractedName);
    }
    if (!nullToAbsent || extractedDosage != null) {
      map['extracted_dosage'] = Variable<String>(extractedDosage);
    }
    if (!nullToAbsent || extractedFrequency != null) {
      map['extracted_frequency'] = Variable<String>(extractedFrequency);
    }
    if (!nullToAbsent || extractedDuration != null) {
      map['extracted_duration'] = Variable<String>(extractedDuration);
    }
    if (!nullToAbsent || extractedInstructions != null) {
      map['extracted_instructions'] = Variable<String>(extractedInstructions);
    }
    if (!nullToAbsent || suggestedTimesJson != null) {
      map['suggested_times_json'] = Variable<String>(suggestedTimesJson);
    }
    map['needs_verification_json'] = Variable<String>(needsVerificationJson);
    if (!nullToAbsent || pedagogicalExplanation != null) {
      map['pedagogical_explanation'] = Variable<String>(pedagogicalExplanation);
    }
    if (!nullToAbsent || validatedName != null) {
      map['validated_name'] = Variable<String>(validatedName);
    }
    if (!nullToAbsent || validatedDosage != null) {
      map['validated_dosage'] = Variable<String>(validatedDosage);
    }
    if (!nullToAbsent || validatedFrequency != null) {
      map['validated_frequency'] = Variable<String>(validatedFrequency);
    }
    map['is_user_validated'] = Variable<bool>(isUserValidated);
    if (!nullToAbsent || convertedMedicationId != null) {
      map['converted_medication_id'] = Variable<String>(convertedMedicationId);
    }
    return map;
  }

  PrescriptionItemsCompanion toCompanion(bool nullToAbsent) {
    return PrescriptionItemsCompanion(
      id: Value(id),
      prescriptionId: Value(prescriptionId),
      extractedName: extractedName == null && nullToAbsent
          ? const Value.absent()
          : Value(extractedName),
      extractedDosage: extractedDosage == null && nullToAbsent
          ? const Value.absent()
          : Value(extractedDosage),
      extractedFrequency: extractedFrequency == null && nullToAbsent
          ? const Value.absent()
          : Value(extractedFrequency),
      extractedDuration: extractedDuration == null && nullToAbsent
          ? const Value.absent()
          : Value(extractedDuration),
      extractedInstructions: extractedInstructions == null && nullToAbsent
          ? const Value.absent()
          : Value(extractedInstructions),
      suggestedTimesJson: suggestedTimesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(suggestedTimesJson),
      needsVerificationJson: Value(needsVerificationJson),
      pedagogicalExplanation: pedagogicalExplanation == null && nullToAbsent
          ? const Value.absent()
          : Value(pedagogicalExplanation),
      validatedName: validatedName == null && nullToAbsent
          ? const Value.absent()
          : Value(validatedName),
      validatedDosage: validatedDosage == null && nullToAbsent
          ? const Value.absent()
          : Value(validatedDosage),
      validatedFrequency: validatedFrequency == null && nullToAbsent
          ? const Value.absent()
          : Value(validatedFrequency),
      isUserValidated: Value(isUserValidated),
      convertedMedicationId: convertedMedicationId == null && nullToAbsent
          ? const Value.absent()
          : Value(convertedMedicationId),
    );
  }

  factory PrescriptionItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrescriptionItem(
      id: serializer.fromJson<String>(json['id']),
      prescriptionId: serializer.fromJson<String>(json['prescriptionId']),
      extractedName: serializer.fromJson<String?>(json['extractedName']),
      extractedDosage: serializer.fromJson<String?>(json['extractedDosage']),
      extractedFrequency: serializer.fromJson<String?>(
        json['extractedFrequency'],
      ),
      extractedDuration: serializer.fromJson<String?>(
        json['extractedDuration'],
      ),
      extractedInstructions: serializer.fromJson<String?>(
        json['extractedInstructions'],
      ),
      suggestedTimesJson: serializer.fromJson<String?>(
        json['suggestedTimesJson'],
      ),
      needsVerificationJson: serializer.fromJson<String>(
        json['needsVerificationJson'],
      ),
      pedagogicalExplanation: serializer.fromJson<String?>(
        json['pedagogicalExplanation'],
      ),
      validatedName: serializer.fromJson<String?>(json['validatedName']),
      validatedDosage: serializer.fromJson<String?>(json['validatedDosage']),
      validatedFrequency: serializer.fromJson<String?>(
        json['validatedFrequency'],
      ),
      isUserValidated: serializer.fromJson<bool>(json['isUserValidated']),
      convertedMedicationId: serializer.fromJson<String?>(
        json['convertedMedicationId'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'prescriptionId': serializer.toJson<String>(prescriptionId),
      'extractedName': serializer.toJson<String?>(extractedName),
      'extractedDosage': serializer.toJson<String?>(extractedDosage),
      'extractedFrequency': serializer.toJson<String?>(extractedFrequency),
      'extractedDuration': serializer.toJson<String?>(extractedDuration),
      'extractedInstructions': serializer.toJson<String?>(
        extractedInstructions,
      ),
      'suggestedTimesJson': serializer.toJson<String?>(suggestedTimesJson),
      'needsVerificationJson': serializer.toJson<String>(needsVerificationJson),
      'pedagogicalExplanation': serializer.toJson<String?>(
        pedagogicalExplanation,
      ),
      'validatedName': serializer.toJson<String?>(validatedName),
      'validatedDosage': serializer.toJson<String?>(validatedDosage),
      'validatedFrequency': serializer.toJson<String?>(validatedFrequency),
      'isUserValidated': serializer.toJson<bool>(isUserValidated),
      'convertedMedicationId': serializer.toJson<String?>(
        convertedMedicationId,
      ),
    };
  }

  PrescriptionItem copyWith({
    String? id,
    String? prescriptionId,
    Value<String?> extractedName = const Value.absent(),
    Value<String?> extractedDosage = const Value.absent(),
    Value<String?> extractedFrequency = const Value.absent(),
    Value<String?> extractedDuration = const Value.absent(),
    Value<String?> extractedInstructions = const Value.absent(),
    Value<String?> suggestedTimesJson = const Value.absent(),
    String? needsVerificationJson,
    Value<String?> pedagogicalExplanation = const Value.absent(),
    Value<String?> validatedName = const Value.absent(),
    Value<String?> validatedDosage = const Value.absent(),
    Value<String?> validatedFrequency = const Value.absent(),
    bool? isUserValidated,
    Value<String?> convertedMedicationId = const Value.absent(),
  }) => PrescriptionItem(
    id: id ?? this.id,
    prescriptionId: prescriptionId ?? this.prescriptionId,
    extractedName: extractedName.present
        ? extractedName.value
        : this.extractedName,
    extractedDosage: extractedDosage.present
        ? extractedDosage.value
        : this.extractedDosage,
    extractedFrequency: extractedFrequency.present
        ? extractedFrequency.value
        : this.extractedFrequency,
    extractedDuration: extractedDuration.present
        ? extractedDuration.value
        : this.extractedDuration,
    extractedInstructions: extractedInstructions.present
        ? extractedInstructions.value
        : this.extractedInstructions,
    suggestedTimesJson: suggestedTimesJson.present
        ? suggestedTimesJson.value
        : this.suggestedTimesJson,
    needsVerificationJson: needsVerificationJson ?? this.needsVerificationJson,
    pedagogicalExplanation: pedagogicalExplanation.present
        ? pedagogicalExplanation.value
        : this.pedagogicalExplanation,
    validatedName: validatedName.present
        ? validatedName.value
        : this.validatedName,
    validatedDosage: validatedDosage.present
        ? validatedDosage.value
        : this.validatedDosage,
    validatedFrequency: validatedFrequency.present
        ? validatedFrequency.value
        : this.validatedFrequency,
    isUserValidated: isUserValidated ?? this.isUserValidated,
    convertedMedicationId: convertedMedicationId.present
        ? convertedMedicationId.value
        : this.convertedMedicationId,
  );
  PrescriptionItem copyWithCompanion(PrescriptionItemsCompanion data) {
    return PrescriptionItem(
      id: data.id.present ? data.id.value : this.id,
      prescriptionId: data.prescriptionId.present
          ? data.prescriptionId.value
          : this.prescriptionId,
      extractedName: data.extractedName.present
          ? data.extractedName.value
          : this.extractedName,
      extractedDosage: data.extractedDosage.present
          ? data.extractedDosage.value
          : this.extractedDosage,
      extractedFrequency: data.extractedFrequency.present
          ? data.extractedFrequency.value
          : this.extractedFrequency,
      extractedDuration: data.extractedDuration.present
          ? data.extractedDuration.value
          : this.extractedDuration,
      extractedInstructions: data.extractedInstructions.present
          ? data.extractedInstructions.value
          : this.extractedInstructions,
      suggestedTimesJson: data.suggestedTimesJson.present
          ? data.suggestedTimesJson.value
          : this.suggestedTimesJson,
      needsVerificationJson: data.needsVerificationJson.present
          ? data.needsVerificationJson.value
          : this.needsVerificationJson,
      pedagogicalExplanation: data.pedagogicalExplanation.present
          ? data.pedagogicalExplanation.value
          : this.pedagogicalExplanation,
      validatedName: data.validatedName.present
          ? data.validatedName.value
          : this.validatedName,
      validatedDosage: data.validatedDosage.present
          ? data.validatedDosage.value
          : this.validatedDosage,
      validatedFrequency: data.validatedFrequency.present
          ? data.validatedFrequency.value
          : this.validatedFrequency,
      isUserValidated: data.isUserValidated.present
          ? data.isUserValidated.value
          : this.isUserValidated,
      convertedMedicationId: data.convertedMedicationId.present
          ? data.convertedMedicationId.value
          : this.convertedMedicationId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrescriptionItem(')
          ..write('id: $id, ')
          ..write('prescriptionId: $prescriptionId, ')
          ..write('extractedName: $extractedName, ')
          ..write('extractedDosage: $extractedDosage, ')
          ..write('extractedFrequency: $extractedFrequency, ')
          ..write('extractedDuration: $extractedDuration, ')
          ..write('extractedInstructions: $extractedInstructions, ')
          ..write('suggestedTimesJson: $suggestedTimesJson, ')
          ..write('needsVerificationJson: $needsVerificationJson, ')
          ..write('pedagogicalExplanation: $pedagogicalExplanation, ')
          ..write('validatedName: $validatedName, ')
          ..write('validatedDosage: $validatedDosage, ')
          ..write('validatedFrequency: $validatedFrequency, ')
          ..write('isUserValidated: $isUserValidated, ')
          ..write('convertedMedicationId: $convertedMedicationId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    prescriptionId,
    extractedName,
    extractedDosage,
    extractedFrequency,
    extractedDuration,
    extractedInstructions,
    suggestedTimesJson,
    needsVerificationJson,
    pedagogicalExplanation,
    validatedName,
    validatedDosage,
    validatedFrequency,
    isUserValidated,
    convertedMedicationId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrescriptionItem &&
          other.id == this.id &&
          other.prescriptionId == this.prescriptionId &&
          other.extractedName == this.extractedName &&
          other.extractedDosage == this.extractedDosage &&
          other.extractedFrequency == this.extractedFrequency &&
          other.extractedDuration == this.extractedDuration &&
          other.extractedInstructions == this.extractedInstructions &&
          other.suggestedTimesJson == this.suggestedTimesJson &&
          other.needsVerificationJson == this.needsVerificationJson &&
          other.pedagogicalExplanation == this.pedagogicalExplanation &&
          other.validatedName == this.validatedName &&
          other.validatedDosage == this.validatedDosage &&
          other.validatedFrequency == this.validatedFrequency &&
          other.isUserValidated == this.isUserValidated &&
          other.convertedMedicationId == this.convertedMedicationId);
}

class PrescriptionItemsCompanion extends UpdateCompanion<PrescriptionItem> {
  final Value<String> id;
  final Value<String> prescriptionId;
  final Value<String?> extractedName;
  final Value<String?> extractedDosage;
  final Value<String?> extractedFrequency;
  final Value<String?> extractedDuration;
  final Value<String?> extractedInstructions;
  final Value<String?> suggestedTimesJson;
  final Value<String> needsVerificationJson;
  final Value<String?> pedagogicalExplanation;
  final Value<String?> validatedName;
  final Value<String?> validatedDosage;
  final Value<String?> validatedFrequency;
  final Value<bool> isUserValidated;
  final Value<String?> convertedMedicationId;
  final Value<int> rowid;
  const PrescriptionItemsCompanion({
    this.id = const Value.absent(),
    this.prescriptionId = const Value.absent(),
    this.extractedName = const Value.absent(),
    this.extractedDosage = const Value.absent(),
    this.extractedFrequency = const Value.absent(),
    this.extractedDuration = const Value.absent(),
    this.extractedInstructions = const Value.absent(),
    this.suggestedTimesJson = const Value.absent(),
    this.needsVerificationJson = const Value.absent(),
    this.pedagogicalExplanation = const Value.absent(),
    this.validatedName = const Value.absent(),
    this.validatedDosage = const Value.absent(),
    this.validatedFrequency = const Value.absent(),
    this.isUserValidated = const Value.absent(),
    this.convertedMedicationId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PrescriptionItemsCompanion.insert({
    required String id,
    required String prescriptionId,
    this.extractedName = const Value.absent(),
    this.extractedDosage = const Value.absent(),
    this.extractedFrequency = const Value.absent(),
    this.extractedDuration = const Value.absent(),
    this.extractedInstructions = const Value.absent(),
    this.suggestedTimesJson = const Value.absent(),
    this.needsVerificationJson = const Value.absent(),
    this.pedagogicalExplanation = const Value.absent(),
    this.validatedName = const Value.absent(),
    this.validatedDosage = const Value.absent(),
    this.validatedFrequency = const Value.absent(),
    this.isUserValidated = const Value.absent(),
    this.convertedMedicationId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       prescriptionId = Value(prescriptionId);
  static Insertable<PrescriptionItem> custom({
    Expression<String>? id,
    Expression<String>? prescriptionId,
    Expression<String>? extractedName,
    Expression<String>? extractedDosage,
    Expression<String>? extractedFrequency,
    Expression<String>? extractedDuration,
    Expression<String>? extractedInstructions,
    Expression<String>? suggestedTimesJson,
    Expression<String>? needsVerificationJson,
    Expression<String>? pedagogicalExplanation,
    Expression<String>? validatedName,
    Expression<String>? validatedDosage,
    Expression<String>? validatedFrequency,
    Expression<bool>? isUserValidated,
    Expression<String>? convertedMedicationId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (prescriptionId != null) 'prescription_id': prescriptionId,
      if (extractedName != null) 'extracted_name': extractedName,
      if (extractedDosage != null) 'extracted_dosage': extractedDosage,
      if (extractedFrequency != null) 'extracted_frequency': extractedFrequency,
      if (extractedDuration != null) 'extracted_duration': extractedDuration,
      if (extractedInstructions != null)
        'extracted_instructions': extractedInstructions,
      if (suggestedTimesJson != null)
        'suggested_times_json': suggestedTimesJson,
      if (needsVerificationJson != null)
        'needs_verification_json': needsVerificationJson,
      if (pedagogicalExplanation != null)
        'pedagogical_explanation': pedagogicalExplanation,
      if (validatedName != null) 'validated_name': validatedName,
      if (validatedDosage != null) 'validated_dosage': validatedDosage,
      if (validatedFrequency != null) 'validated_frequency': validatedFrequency,
      if (isUserValidated != null) 'is_user_validated': isUserValidated,
      if (convertedMedicationId != null)
        'converted_medication_id': convertedMedicationId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PrescriptionItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? prescriptionId,
    Value<String?>? extractedName,
    Value<String?>? extractedDosage,
    Value<String?>? extractedFrequency,
    Value<String?>? extractedDuration,
    Value<String?>? extractedInstructions,
    Value<String?>? suggestedTimesJson,
    Value<String>? needsVerificationJson,
    Value<String?>? pedagogicalExplanation,
    Value<String?>? validatedName,
    Value<String?>? validatedDosage,
    Value<String?>? validatedFrequency,
    Value<bool>? isUserValidated,
    Value<String?>? convertedMedicationId,
    Value<int>? rowid,
  }) {
    return PrescriptionItemsCompanion(
      id: id ?? this.id,
      prescriptionId: prescriptionId ?? this.prescriptionId,
      extractedName: extractedName ?? this.extractedName,
      extractedDosage: extractedDosage ?? this.extractedDosage,
      extractedFrequency: extractedFrequency ?? this.extractedFrequency,
      extractedDuration: extractedDuration ?? this.extractedDuration,
      extractedInstructions:
          extractedInstructions ?? this.extractedInstructions,
      suggestedTimesJson: suggestedTimesJson ?? this.suggestedTimesJson,
      needsVerificationJson:
          needsVerificationJson ?? this.needsVerificationJson,
      pedagogicalExplanation:
          pedagogicalExplanation ?? this.pedagogicalExplanation,
      validatedName: validatedName ?? this.validatedName,
      validatedDosage: validatedDosage ?? this.validatedDosage,
      validatedFrequency: validatedFrequency ?? this.validatedFrequency,
      isUserValidated: isUserValidated ?? this.isUserValidated,
      convertedMedicationId:
          convertedMedicationId ?? this.convertedMedicationId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (prescriptionId.present) {
      map['prescription_id'] = Variable<String>(prescriptionId.value);
    }
    if (extractedName.present) {
      map['extracted_name'] = Variable<String>(extractedName.value);
    }
    if (extractedDosage.present) {
      map['extracted_dosage'] = Variable<String>(extractedDosage.value);
    }
    if (extractedFrequency.present) {
      map['extracted_frequency'] = Variable<String>(extractedFrequency.value);
    }
    if (extractedDuration.present) {
      map['extracted_duration'] = Variable<String>(extractedDuration.value);
    }
    if (extractedInstructions.present) {
      map['extracted_instructions'] = Variable<String>(
        extractedInstructions.value,
      );
    }
    if (suggestedTimesJson.present) {
      map['suggested_times_json'] = Variable<String>(suggestedTimesJson.value);
    }
    if (needsVerificationJson.present) {
      map['needs_verification_json'] = Variable<String>(
        needsVerificationJson.value,
      );
    }
    if (pedagogicalExplanation.present) {
      map['pedagogical_explanation'] = Variable<String>(
        pedagogicalExplanation.value,
      );
    }
    if (validatedName.present) {
      map['validated_name'] = Variable<String>(validatedName.value);
    }
    if (validatedDosage.present) {
      map['validated_dosage'] = Variable<String>(validatedDosage.value);
    }
    if (validatedFrequency.present) {
      map['validated_frequency'] = Variable<String>(validatedFrequency.value);
    }
    if (isUserValidated.present) {
      map['is_user_validated'] = Variable<bool>(isUserValidated.value);
    }
    if (convertedMedicationId.present) {
      map['converted_medication_id'] = Variable<String>(
        convertedMedicationId.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrescriptionItemsCompanion(')
          ..write('id: $id, ')
          ..write('prescriptionId: $prescriptionId, ')
          ..write('extractedName: $extractedName, ')
          ..write('extractedDosage: $extractedDosage, ')
          ..write('extractedFrequency: $extractedFrequency, ')
          ..write('extractedDuration: $extractedDuration, ')
          ..write('extractedInstructions: $extractedInstructions, ')
          ..write('suggestedTimesJson: $suggestedTimesJson, ')
          ..write('needsVerificationJson: $needsVerificationJson, ')
          ..write('pedagogicalExplanation: $pedagogicalExplanation, ')
          ..write('validatedName: $validatedName, ')
          ..write('validatedDosage: $validatedDosage, ')
          ..write('validatedFrequency: $validatedFrequency, ')
          ..write('isUserValidated: $isUserValidated, ')
          ..write('convertedMedicationId: $convertedMedicationId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HealthMeasurementsTable extends HealthMeasurements
    with TableInfo<$HealthMeasurementsTable, HealthMeasurement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthMeasurementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES patient_profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _measuredAtMeta = const VerificationMeta(
    'measuredAt',
  );
  @override
  late final GeneratedColumn<DateTime> measuredAt = GeneratedColumn<DateTime>(
    'measured_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _systolicMmhgMeta = const VerificationMeta(
    'systolicMmhg',
  );
  @override
  late final GeneratedColumn<int> systolicMmhg = GeneratedColumn<int>(
    'systolic_mmhg',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diastolicMmhgMeta = const VerificationMeta(
    'diastolicMmhg',
  );
  @override
  late final GeneratedColumn<int> diastolicMmhg = GeneratedColumn<int>(
    'diastolic_mmhg',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pulseBpmMeta = const VerificationMeta(
    'pulseBpm',
  );
  @override
  late final GeneratedColumn<int> pulseBpm = GeneratedColumn<int>(
    'pulse_bpm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _glucoseMgDlMeta = const VerificationMeta(
    'glucoseMgDl',
  );
  @override
  late final GeneratedColumn<double> glucoseMgDl = GeneratedColumn<double>(
    'glucose_mg_dl',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _glucoseInputUnitMeta = const VerificationMeta(
    'glucoseInputUnit',
  );
  @override
  late final GeneratedColumn<String> glucoseInputUnit = GeneratedColumn<String>(
    'glucose_input_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _glucoseContextMeta = const VerificationMeta(
    'glucoseContext',
  );
  @override
  late final GeneratedColumn<String> glucoseContext = GeneratedColumn<String>(
    'glucose_context',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _symptomCodeMeta = const VerificationMeta(
    'symptomCode',
  );
  @override
  late final GeneratedColumn<String> symptomCode = GeneratedColumn<String>(
    'symptom_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _symptomLabelMeta = const VerificationMeta(
    'symptomLabel',
  );
  @override
  late final GeneratedColumn<String> symptomLabel = GeneratedColumn<String>(
    'symptom_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _symptomSeverityMeta = const VerificationMeta(
    'symptomSeverity',
  );
  @override
  late final GeneratedColumn<int> symptomSeverity = GeneratedColumn<int>(
    'symptom_severity',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    type,
    measuredAt,
    systolicMmhg,
    diastolicMmhg,
    pulseBpm,
    glucoseMgDl,
    glucoseInputUnit,
    glucoseContext,
    symptomCode,
    symptomLabel,
    symptomSeverity,
    note,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_measurements';
  @override
  VerificationContext validateIntegrity(
    Insertable<HealthMeasurement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('measured_at')) {
      context.handle(
        _measuredAtMeta,
        measuredAt.isAcceptableOrUnknown(data['measured_at']!, _measuredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_measuredAtMeta);
    }
    if (data.containsKey('systolic_mmhg')) {
      context.handle(
        _systolicMmhgMeta,
        systolicMmhg.isAcceptableOrUnknown(
          data['systolic_mmhg']!,
          _systolicMmhgMeta,
        ),
      );
    }
    if (data.containsKey('diastolic_mmhg')) {
      context.handle(
        _diastolicMmhgMeta,
        diastolicMmhg.isAcceptableOrUnknown(
          data['diastolic_mmhg']!,
          _diastolicMmhgMeta,
        ),
      );
    }
    if (data.containsKey('pulse_bpm')) {
      context.handle(
        _pulseBpmMeta,
        pulseBpm.isAcceptableOrUnknown(data['pulse_bpm']!, _pulseBpmMeta),
      );
    }
    if (data.containsKey('glucose_mg_dl')) {
      context.handle(
        _glucoseMgDlMeta,
        glucoseMgDl.isAcceptableOrUnknown(
          data['glucose_mg_dl']!,
          _glucoseMgDlMeta,
        ),
      );
    }
    if (data.containsKey('glucose_input_unit')) {
      context.handle(
        _glucoseInputUnitMeta,
        glucoseInputUnit.isAcceptableOrUnknown(
          data['glucose_input_unit']!,
          _glucoseInputUnitMeta,
        ),
      );
    }
    if (data.containsKey('glucose_context')) {
      context.handle(
        _glucoseContextMeta,
        glucoseContext.isAcceptableOrUnknown(
          data['glucose_context']!,
          _glucoseContextMeta,
        ),
      );
    }
    if (data.containsKey('symptom_code')) {
      context.handle(
        _symptomCodeMeta,
        symptomCode.isAcceptableOrUnknown(
          data['symptom_code']!,
          _symptomCodeMeta,
        ),
      );
    }
    if (data.containsKey('symptom_label')) {
      context.handle(
        _symptomLabelMeta,
        symptomLabel.isAcceptableOrUnknown(
          data['symptom_label']!,
          _symptomLabelMeta,
        ),
      );
    }
    if (data.containsKey('symptom_severity')) {
      context.handle(
        _symptomSeverityMeta,
        symptomSeverity.isAcceptableOrUnknown(
          data['symptom_severity']!,
          _symptomSeverityMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HealthMeasurement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthMeasurement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      measuredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}measured_at'],
      )!,
      systolicMmhg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}systolic_mmhg'],
      ),
      diastolicMmhg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diastolic_mmhg'],
      ),
      pulseBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pulse_bpm'],
      ),
      glucoseMgDl: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}glucose_mg_dl'],
      ),
      glucoseInputUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}glucose_input_unit'],
      ),
      glucoseContext: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}glucose_context'],
      ),
      symptomCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symptom_code'],
      ),
      symptomLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symptom_label'],
      ),
      symptomSeverity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}symptom_severity'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $HealthMeasurementsTable createAlias(String alias) {
    return $HealthMeasurementsTable(attachedDatabase, alias);
  }
}

class HealthMeasurement extends DataClass
    implements Insertable<HealthMeasurement> {
  final String id;
  final String profileId;
  final String type;
  final DateTime measuredAt;
  final int? systolicMmhg;
  final int? diastolicMmhg;
  final int? pulseBpm;
  final double? glucoseMgDl;
  final String? glucoseInputUnit;
  final String? glucoseContext;
  final String? symptomCode;
  final String? symptomLabel;
  final int? symptomSeverity;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const HealthMeasurement({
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
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['type'] = Variable<String>(type);
    map['measured_at'] = Variable<DateTime>(measuredAt);
    if (!nullToAbsent || systolicMmhg != null) {
      map['systolic_mmhg'] = Variable<int>(systolicMmhg);
    }
    if (!nullToAbsent || diastolicMmhg != null) {
      map['diastolic_mmhg'] = Variable<int>(diastolicMmhg);
    }
    if (!nullToAbsent || pulseBpm != null) {
      map['pulse_bpm'] = Variable<int>(pulseBpm);
    }
    if (!nullToAbsent || glucoseMgDl != null) {
      map['glucose_mg_dl'] = Variable<double>(glucoseMgDl);
    }
    if (!nullToAbsent || glucoseInputUnit != null) {
      map['glucose_input_unit'] = Variable<String>(glucoseInputUnit);
    }
    if (!nullToAbsent || glucoseContext != null) {
      map['glucose_context'] = Variable<String>(glucoseContext);
    }
    if (!nullToAbsent || symptomCode != null) {
      map['symptom_code'] = Variable<String>(symptomCode);
    }
    if (!nullToAbsent || symptomLabel != null) {
      map['symptom_label'] = Variable<String>(symptomLabel);
    }
    if (!nullToAbsent || symptomSeverity != null) {
      map['symptom_severity'] = Variable<int>(symptomSeverity);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  HealthMeasurementsCompanion toCompanion(bool nullToAbsent) {
    return HealthMeasurementsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      type: Value(type),
      measuredAt: Value(measuredAt),
      systolicMmhg: systolicMmhg == null && nullToAbsent
          ? const Value.absent()
          : Value(systolicMmhg),
      diastolicMmhg: diastolicMmhg == null && nullToAbsent
          ? const Value.absent()
          : Value(diastolicMmhg),
      pulseBpm: pulseBpm == null && nullToAbsent
          ? const Value.absent()
          : Value(pulseBpm),
      glucoseMgDl: glucoseMgDl == null && nullToAbsent
          ? const Value.absent()
          : Value(glucoseMgDl),
      glucoseInputUnit: glucoseInputUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(glucoseInputUnit),
      glucoseContext: glucoseContext == null && nullToAbsent
          ? const Value.absent()
          : Value(glucoseContext),
      symptomCode: symptomCode == null && nullToAbsent
          ? const Value.absent()
          : Value(symptomCode),
      symptomLabel: symptomLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(symptomLabel),
      symptomSeverity: symptomSeverity == null && nullToAbsent
          ? const Value.absent()
          : Value(symptomSeverity),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory HealthMeasurement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthMeasurement(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      type: serializer.fromJson<String>(json['type']),
      measuredAt: serializer.fromJson<DateTime>(json['measuredAt']),
      systolicMmhg: serializer.fromJson<int?>(json['systolicMmhg']),
      diastolicMmhg: serializer.fromJson<int?>(json['diastolicMmhg']),
      pulseBpm: serializer.fromJson<int?>(json['pulseBpm']),
      glucoseMgDl: serializer.fromJson<double?>(json['glucoseMgDl']),
      glucoseInputUnit: serializer.fromJson<String?>(json['glucoseInputUnit']),
      glucoseContext: serializer.fromJson<String?>(json['glucoseContext']),
      symptomCode: serializer.fromJson<String?>(json['symptomCode']),
      symptomLabel: serializer.fromJson<String?>(json['symptomLabel']),
      symptomSeverity: serializer.fromJson<int?>(json['symptomSeverity']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'type': serializer.toJson<String>(type),
      'measuredAt': serializer.toJson<DateTime>(measuredAt),
      'systolicMmhg': serializer.toJson<int?>(systolicMmhg),
      'diastolicMmhg': serializer.toJson<int?>(diastolicMmhg),
      'pulseBpm': serializer.toJson<int?>(pulseBpm),
      'glucoseMgDl': serializer.toJson<double?>(glucoseMgDl),
      'glucoseInputUnit': serializer.toJson<String?>(glucoseInputUnit),
      'glucoseContext': serializer.toJson<String?>(glucoseContext),
      'symptomCode': serializer.toJson<String?>(symptomCode),
      'symptomLabel': serializer.toJson<String?>(symptomLabel),
      'symptomSeverity': serializer.toJson<int?>(symptomSeverity),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  HealthMeasurement copyWith({
    String? id,
    String? profileId,
    String? type,
    DateTime? measuredAt,
    Value<int?> systolicMmhg = const Value.absent(),
    Value<int?> diastolicMmhg = const Value.absent(),
    Value<int?> pulseBpm = const Value.absent(),
    Value<double?> glucoseMgDl = const Value.absent(),
    Value<String?> glucoseInputUnit = const Value.absent(),
    Value<String?> glucoseContext = const Value.absent(),
    Value<String?> symptomCode = const Value.absent(),
    Value<String?> symptomLabel = const Value.absent(),
    Value<int?> symptomSeverity = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => HealthMeasurement(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    type: type ?? this.type,
    measuredAt: measuredAt ?? this.measuredAt,
    systolicMmhg: systolicMmhg.present ? systolicMmhg.value : this.systolicMmhg,
    diastolicMmhg: diastolicMmhg.present
        ? diastolicMmhg.value
        : this.diastolicMmhg,
    pulseBpm: pulseBpm.present ? pulseBpm.value : this.pulseBpm,
    glucoseMgDl: glucoseMgDl.present ? glucoseMgDl.value : this.glucoseMgDl,
    glucoseInputUnit: glucoseInputUnit.present
        ? glucoseInputUnit.value
        : this.glucoseInputUnit,
    glucoseContext: glucoseContext.present
        ? glucoseContext.value
        : this.glucoseContext,
    symptomCode: symptomCode.present ? symptomCode.value : this.symptomCode,
    symptomLabel: symptomLabel.present ? symptomLabel.value : this.symptomLabel,
    symptomSeverity: symptomSeverity.present
        ? symptomSeverity.value
        : this.symptomSeverity,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  HealthMeasurement copyWithCompanion(HealthMeasurementsCompanion data) {
    return HealthMeasurement(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      type: data.type.present ? data.type.value : this.type,
      measuredAt: data.measuredAt.present
          ? data.measuredAt.value
          : this.measuredAt,
      systolicMmhg: data.systolicMmhg.present
          ? data.systolicMmhg.value
          : this.systolicMmhg,
      diastolicMmhg: data.diastolicMmhg.present
          ? data.diastolicMmhg.value
          : this.diastolicMmhg,
      pulseBpm: data.pulseBpm.present ? data.pulseBpm.value : this.pulseBpm,
      glucoseMgDl: data.glucoseMgDl.present
          ? data.glucoseMgDl.value
          : this.glucoseMgDl,
      glucoseInputUnit: data.glucoseInputUnit.present
          ? data.glucoseInputUnit.value
          : this.glucoseInputUnit,
      glucoseContext: data.glucoseContext.present
          ? data.glucoseContext.value
          : this.glucoseContext,
      symptomCode: data.symptomCode.present
          ? data.symptomCode.value
          : this.symptomCode,
      symptomLabel: data.symptomLabel.present
          ? data.symptomLabel.value
          : this.symptomLabel,
      symptomSeverity: data.symptomSeverity.present
          ? data.symptomSeverity.value
          : this.symptomSeverity,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthMeasurement(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('type: $type, ')
          ..write('measuredAt: $measuredAt, ')
          ..write('systolicMmhg: $systolicMmhg, ')
          ..write('diastolicMmhg: $diastolicMmhg, ')
          ..write('pulseBpm: $pulseBpm, ')
          ..write('glucoseMgDl: $glucoseMgDl, ')
          ..write('glucoseInputUnit: $glucoseInputUnit, ')
          ..write('glucoseContext: $glucoseContext, ')
          ..write('symptomCode: $symptomCode, ')
          ..write('symptomLabel: $symptomLabel, ')
          ..write('symptomSeverity: $symptomSeverity, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    type,
    measuredAt,
    systolicMmhg,
    diastolicMmhg,
    pulseBpm,
    glucoseMgDl,
    glucoseInputUnit,
    glucoseContext,
    symptomCode,
    symptomLabel,
    symptomSeverity,
    note,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthMeasurement &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.type == this.type &&
          other.measuredAt == this.measuredAt &&
          other.systolicMmhg == this.systolicMmhg &&
          other.diastolicMmhg == this.diastolicMmhg &&
          other.pulseBpm == this.pulseBpm &&
          other.glucoseMgDl == this.glucoseMgDl &&
          other.glucoseInputUnit == this.glucoseInputUnit &&
          other.glucoseContext == this.glucoseContext &&
          other.symptomCode == this.symptomCode &&
          other.symptomLabel == this.symptomLabel &&
          other.symptomSeverity == this.symptomSeverity &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class HealthMeasurementsCompanion extends UpdateCompanion<HealthMeasurement> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String> type;
  final Value<DateTime> measuredAt;
  final Value<int?> systolicMmhg;
  final Value<int?> diastolicMmhg;
  final Value<int?> pulseBpm;
  final Value<double?> glucoseMgDl;
  final Value<String?> glucoseInputUnit;
  final Value<String?> glucoseContext;
  final Value<String?> symptomCode;
  final Value<String?> symptomLabel;
  final Value<int?> symptomSeverity;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const HealthMeasurementsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.type = const Value.absent(),
    this.measuredAt = const Value.absent(),
    this.systolicMmhg = const Value.absent(),
    this.diastolicMmhg = const Value.absent(),
    this.pulseBpm = const Value.absent(),
    this.glucoseMgDl = const Value.absent(),
    this.glucoseInputUnit = const Value.absent(),
    this.glucoseContext = const Value.absent(),
    this.symptomCode = const Value.absent(),
    this.symptomLabel = const Value.absent(),
    this.symptomSeverity = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HealthMeasurementsCompanion.insert({
    required String id,
    required String profileId,
    required String type,
    required DateTime measuredAt,
    this.systolicMmhg = const Value.absent(),
    this.diastolicMmhg = const Value.absent(),
    this.pulseBpm = const Value.absent(),
    this.glucoseMgDl = const Value.absent(),
    this.glucoseInputUnit = const Value.absent(),
    this.glucoseContext = const Value.absent(),
    this.symptomCode = const Value.absent(),
    this.symptomLabel = const Value.absent(),
    this.symptomSeverity = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       type = Value(type),
       measuredAt = Value(measuredAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<HealthMeasurement> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? type,
    Expression<DateTime>? measuredAt,
    Expression<int>? systolicMmhg,
    Expression<int>? diastolicMmhg,
    Expression<int>? pulseBpm,
    Expression<double>? glucoseMgDl,
    Expression<String>? glucoseInputUnit,
    Expression<String>? glucoseContext,
    Expression<String>? symptomCode,
    Expression<String>? symptomLabel,
    Expression<int>? symptomSeverity,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (type != null) 'type': type,
      if (measuredAt != null) 'measured_at': measuredAt,
      if (systolicMmhg != null) 'systolic_mmhg': systolicMmhg,
      if (diastolicMmhg != null) 'diastolic_mmhg': diastolicMmhg,
      if (pulseBpm != null) 'pulse_bpm': pulseBpm,
      if (glucoseMgDl != null) 'glucose_mg_dl': glucoseMgDl,
      if (glucoseInputUnit != null) 'glucose_input_unit': glucoseInputUnit,
      if (glucoseContext != null) 'glucose_context': glucoseContext,
      if (symptomCode != null) 'symptom_code': symptomCode,
      if (symptomLabel != null) 'symptom_label': symptomLabel,
      if (symptomSeverity != null) 'symptom_severity': symptomSeverity,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HealthMeasurementsCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String>? type,
    Value<DateTime>? measuredAt,
    Value<int?>? systolicMmhg,
    Value<int?>? diastolicMmhg,
    Value<int?>? pulseBpm,
    Value<double?>? glucoseMgDl,
    Value<String?>? glucoseInputUnit,
    Value<String?>? glucoseContext,
    Value<String?>? symptomCode,
    Value<String?>? symptomLabel,
    Value<int?>? symptomSeverity,
    Value<String?>? note,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return HealthMeasurementsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      type: type ?? this.type,
      measuredAt: measuredAt ?? this.measuredAt,
      systolicMmhg: systolicMmhg ?? this.systolicMmhg,
      diastolicMmhg: diastolicMmhg ?? this.diastolicMmhg,
      pulseBpm: pulseBpm ?? this.pulseBpm,
      glucoseMgDl: glucoseMgDl ?? this.glucoseMgDl,
      glucoseInputUnit: glucoseInputUnit ?? this.glucoseInputUnit,
      glucoseContext: glucoseContext ?? this.glucoseContext,
      symptomCode: symptomCode ?? this.symptomCode,
      symptomLabel: symptomLabel ?? this.symptomLabel,
      symptomSeverity: symptomSeverity ?? this.symptomSeverity,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (measuredAt.present) {
      map['measured_at'] = Variable<DateTime>(measuredAt.value);
    }
    if (systolicMmhg.present) {
      map['systolic_mmhg'] = Variable<int>(systolicMmhg.value);
    }
    if (diastolicMmhg.present) {
      map['diastolic_mmhg'] = Variable<int>(diastolicMmhg.value);
    }
    if (pulseBpm.present) {
      map['pulse_bpm'] = Variable<int>(pulseBpm.value);
    }
    if (glucoseMgDl.present) {
      map['glucose_mg_dl'] = Variable<double>(glucoseMgDl.value);
    }
    if (glucoseInputUnit.present) {
      map['glucose_input_unit'] = Variable<String>(glucoseInputUnit.value);
    }
    if (glucoseContext.present) {
      map['glucose_context'] = Variable<String>(glucoseContext.value);
    }
    if (symptomCode.present) {
      map['symptom_code'] = Variable<String>(symptomCode.value);
    }
    if (symptomLabel.present) {
      map['symptom_label'] = Variable<String>(symptomLabel.value);
    }
    if (symptomSeverity.present) {
      map['symptom_severity'] = Variable<int>(symptomSeverity.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthMeasurementsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('type: $type, ')
          ..write('measuredAt: $measuredAt, ')
          ..write('systolicMmhg: $systolicMmhg, ')
          ..write('diastolicMmhg: $diastolicMmhg, ')
          ..write('pulseBpm: $pulseBpm, ')
          ..write('glucoseMgDl: $glucoseMgDl, ')
          ..write('glucoseInputUnit: $glucoseInputUnit, ')
          ..write('glucoseContext: $glucoseContext, ')
          ..write('symptomCode: $symptomCode, ')
          ..write('symptomLabel: $symptomLabel, ')
          ..write('symptomSeverity: $symptomSeverity, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MedicalReferencesTable extends MedicalReferences
    with TableInfo<$MedicalReferencesTable, MedicalReference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicalReferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _topicCodeMeta = const VerificationMeta(
    'topicCode',
  );
  @override
  late final GeneratedColumn<String> topicCode = GeneratedColumn<String>(
    'topic_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localeMeta = const VerificationMeta('locale');
  @override
  late final GeneratedColumn<String> locale = GeneratedColumn<String>(
    'locale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('fr'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceNameMeta = const VerificationMeta(
    'sourceName',
  );
  @override
  late final GeneratedColumn<String> sourceName = GeneratedColumn<String>(
    'source_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceDateMeta = const VerificationMeta(
    'sourceDate',
  );
  @override
  late final GeneratedColumn<String> sourceDate = GeneratedColumn<String>(
    'source_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentVersionMeta = const VerificationMeta(
    'contentVersion',
  );
  @override
  late final GeneratedColumn<String> contentVersion = GeneratedColumn<String>(
    'content_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    category,
    topicCode,
    locale,
    title,
    summary,
    sourceName,
    sourceUrl,
    sourceDate,
    contentVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medical_references';
  @override
  VerificationContext validateIntegrity(
    Insertable<MedicalReference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('topic_code')) {
      context.handle(
        _topicCodeMeta,
        topicCode.isAcceptableOrUnknown(data['topic_code']!, _topicCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_topicCodeMeta);
    }
    if (data.containsKey('locale')) {
      context.handle(
        _localeMeta,
        locale.isAcceptableOrUnknown(data['locale']!, _localeMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('source_name')) {
      context.handle(
        _sourceNameMeta,
        sourceName.isAcceptableOrUnknown(data['source_name']!, _sourceNameMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceNameMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceUrlMeta);
    }
    if (data.containsKey('source_date')) {
      context.handle(
        _sourceDateMeta,
        sourceDate.isAcceptableOrUnknown(data['source_date']!, _sourceDateMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceDateMeta);
    }
    if (data.containsKey('content_version')) {
      context.handle(
        _contentVersionMeta,
        contentVersion.isAcceptableOrUnknown(
          data['content_version']!,
          _contentVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentVersionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MedicalReference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedicalReference(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      topicCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_code'],
      )!,
      locale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      sourceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_name'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      )!,
      sourceDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_date'],
      )!,
      contentVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_version'],
      )!,
    );
  }

  @override
  $MedicalReferencesTable createAlias(String alias) {
    return $MedicalReferencesTable(attachedDatabase, alias);
  }
}

class MedicalReference extends DataClass
    implements Insertable<MedicalReference> {
  final String id;
  final String category;
  final String topicCode;
  final String locale;
  final String title;
  final String summary;
  final String sourceName;
  final String sourceUrl;
  final String sourceDate;
  final String contentVersion;
  const MedicalReference({
    required this.id,
    required this.category,
    required this.topicCode,
    required this.locale,
    required this.title,
    required this.summary,
    required this.sourceName,
    required this.sourceUrl,
    required this.sourceDate,
    required this.contentVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['category'] = Variable<String>(category);
    map['topic_code'] = Variable<String>(topicCode);
    map['locale'] = Variable<String>(locale);
    map['title'] = Variable<String>(title);
    map['summary'] = Variable<String>(summary);
    map['source_name'] = Variable<String>(sourceName);
    map['source_url'] = Variable<String>(sourceUrl);
    map['source_date'] = Variable<String>(sourceDate);
    map['content_version'] = Variable<String>(contentVersion);
    return map;
  }

  MedicalReferencesCompanion toCompanion(bool nullToAbsent) {
    return MedicalReferencesCompanion(
      id: Value(id),
      category: Value(category),
      topicCode: Value(topicCode),
      locale: Value(locale),
      title: Value(title),
      summary: Value(summary),
      sourceName: Value(sourceName),
      sourceUrl: Value(sourceUrl),
      sourceDate: Value(sourceDate),
      contentVersion: Value(contentVersion),
    );
  }

  factory MedicalReference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedicalReference(
      id: serializer.fromJson<String>(json['id']),
      category: serializer.fromJson<String>(json['category']),
      topicCode: serializer.fromJson<String>(json['topicCode']),
      locale: serializer.fromJson<String>(json['locale']),
      title: serializer.fromJson<String>(json['title']),
      summary: serializer.fromJson<String>(json['summary']),
      sourceName: serializer.fromJson<String>(json['sourceName']),
      sourceUrl: serializer.fromJson<String>(json['sourceUrl']),
      sourceDate: serializer.fromJson<String>(json['sourceDate']),
      contentVersion: serializer.fromJson<String>(json['contentVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'category': serializer.toJson<String>(category),
      'topicCode': serializer.toJson<String>(topicCode),
      'locale': serializer.toJson<String>(locale),
      'title': serializer.toJson<String>(title),
      'summary': serializer.toJson<String>(summary),
      'sourceName': serializer.toJson<String>(sourceName),
      'sourceUrl': serializer.toJson<String>(sourceUrl),
      'sourceDate': serializer.toJson<String>(sourceDate),
      'contentVersion': serializer.toJson<String>(contentVersion),
    };
  }

  MedicalReference copyWith({
    String? id,
    String? category,
    String? topicCode,
    String? locale,
    String? title,
    String? summary,
    String? sourceName,
    String? sourceUrl,
    String? sourceDate,
    String? contentVersion,
  }) => MedicalReference(
    id: id ?? this.id,
    category: category ?? this.category,
    topicCode: topicCode ?? this.topicCode,
    locale: locale ?? this.locale,
    title: title ?? this.title,
    summary: summary ?? this.summary,
    sourceName: sourceName ?? this.sourceName,
    sourceUrl: sourceUrl ?? this.sourceUrl,
    sourceDate: sourceDate ?? this.sourceDate,
    contentVersion: contentVersion ?? this.contentVersion,
  );
  MedicalReference copyWithCompanion(MedicalReferencesCompanion data) {
    return MedicalReference(
      id: data.id.present ? data.id.value : this.id,
      category: data.category.present ? data.category.value : this.category,
      topicCode: data.topicCode.present ? data.topicCode.value : this.topicCode,
      locale: data.locale.present ? data.locale.value : this.locale,
      title: data.title.present ? data.title.value : this.title,
      summary: data.summary.present ? data.summary.value : this.summary,
      sourceName: data.sourceName.present
          ? data.sourceName.value
          : this.sourceName,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      sourceDate: data.sourceDate.present
          ? data.sourceDate.value
          : this.sourceDate,
      contentVersion: data.contentVersion.present
          ? data.contentVersion.value
          : this.contentVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedicalReference(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('topicCode: $topicCode, ')
          ..write('locale: $locale, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('sourceName: $sourceName, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('sourceDate: $sourceDate, ')
          ..write('contentVersion: $contentVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    category,
    topicCode,
    locale,
    title,
    summary,
    sourceName,
    sourceUrl,
    sourceDate,
    contentVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedicalReference &&
          other.id == this.id &&
          other.category == this.category &&
          other.topicCode == this.topicCode &&
          other.locale == this.locale &&
          other.title == this.title &&
          other.summary == this.summary &&
          other.sourceName == this.sourceName &&
          other.sourceUrl == this.sourceUrl &&
          other.sourceDate == this.sourceDate &&
          other.contentVersion == this.contentVersion);
}

class MedicalReferencesCompanion extends UpdateCompanion<MedicalReference> {
  final Value<String> id;
  final Value<String> category;
  final Value<String> topicCode;
  final Value<String> locale;
  final Value<String> title;
  final Value<String> summary;
  final Value<String> sourceName;
  final Value<String> sourceUrl;
  final Value<String> sourceDate;
  final Value<String> contentVersion;
  final Value<int> rowid;
  const MedicalReferencesCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.topicCode = const Value.absent(),
    this.locale = const Value.absent(),
    this.title = const Value.absent(),
    this.summary = const Value.absent(),
    this.sourceName = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.sourceDate = const Value.absent(),
    this.contentVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MedicalReferencesCompanion.insert({
    required String id,
    required String category,
    required String topicCode,
    this.locale = const Value.absent(),
    required String title,
    required String summary,
    required String sourceName,
    required String sourceUrl,
    required String sourceDate,
    required String contentVersion,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       category = Value(category),
       topicCode = Value(topicCode),
       title = Value(title),
       summary = Value(summary),
       sourceName = Value(sourceName),
       sourceUrl = Value(sourceUrl),
       sourceDate = Value(sourceDate),
       contentVersion = Value(contentVersion);
  static Insertable<MedicalReference> custom({
    Expression<String>? id,
    Expression<String>? category,
    Expression<String>? topicCode,
    Expression<String>? locale,
    Expression<String>? title,
    Expression<String>? summary,
    Expression<String>? sourceName,
    Expression<String>? sourceUrl,
    Expression<String>? sourceDate,
    Expression<String>? contentVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (topicCode != null) 'topic_code': topicCode,
      if (locale != null) 'locale': locale,
      if (title != null) 'title': title,
      if (summary != null) 'summary': summary,
      if (sourceName != null) 'source_name': sourceName,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (sourceDate != null) 'source_date': sourceDate,
      if (contentVersion != null) 'content_version': contentVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MedicalReferencesCompanion copyWith({
    Value<String>? id,
    Value<String>? category,
    Value<String>? topicCode,
    Value<String>? locale,
    Value<String>? title,
    Value<String>? summary,
    Value<String>? sourceName,
    Value<String>? sourceUrl,
    Value<String>? sourceDate,
    Value<String>? contentVersion,
    Value<int>? rowid,
  }) {
    return MedicalReferencesCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      topicCode: topicCode ?? this.topicCode,
      locale: locale ?? this.locale,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      sourceName: sourceName ?? this.sourceName,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      sourceDate: sourceDate ?? this.sourceDate,
      contentVersion: contentVersion ?? this.contentVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (topicCode.present) {
      map['topic_code'] = Variable<String>(topicCode.value);
    }
    if (locale.present) {
      map['locale'] = Variable<String>(locale.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (sourceName.present) {
      map['source_name'] = Variable<String>(sourceName.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (sourceDate.present) {
      map['source_date'] = Variable<String>(sourceDate.value);
    }
    if (contentVersion.present) {
      map['content_version'] = Variable<String>(contentVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicalReferencesCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('topicCode: $topicCode, ')
          ..write('locale: $locale, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('sourceName: $sourceName, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('sourceDate: $sourceDate, ')
          ..write('contentVersion: $contentVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PoiCacheTable extends PoiCache
    with TableInfo<$PoiCacheTable, PoiCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PoiCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subTypeMeta = const VerificationMeta(
    'subType',
  );
  @override
  late final GeneratedColumn<String> subType = GeneratedColumn<String>(
    'sub_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
    'city',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _openingHoursRawMeta = const VerificationMeta(
    'openingHoursRaw',
  );
  @override
  late final GeneratedColumn<String> openingHoursRaw = GeneratedColumn<String>(
    'opening_hours_raw',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bboxKeyMeta = const VerificationMeta(
    'bboxKey',
  );
  @override
  late final GeneratedColumn<String> bboxKey = GeneratedColumn<String>(
    'bbox_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    category,
    subType,
    name,
    latitude,
    longitude,
    address,
    city,
    phone,
    openingHoursRaw,
    bboxKey,
    cachedAt,
    expiresAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'poi_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<PoiCacheData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('sub_type')) {
      context.handle(
        _subTypeMeta,
        subType.isAcceptableOrUnknown(data['sub_type']!, _subTypeMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('city')) {
      context.handle(
        _cityMeta,
        city.isAcceptableOrUnknown(data['city']!, _cityMeta),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('opening_hours_raw')) {
      context.handle(
        _openingHoursRawMeta,
        openingHoursRaw.isAcceptableOrUnknown(
          data['opening_hours_raw']!,
          _openingHoursRawMeta,
        ),
      );
    }
    if (data.containsKey('bbox_key')) {
      context.handle(
        _bboxKeyMeta,
        bboxKey.isAcceptableOrUnknown(data['bbox_key']!, _bboxKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_bboxKeyMeta);
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PoiCacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PoiCacheData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      subType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sub_type'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
      city: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      openingHoursRaw: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opening_hours_raw'],
      ),
      bboxKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bbox_key'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_at'],
      )!,
    );
  }

  @override
  $PoiCacheTable createAlias(String alias) {
    return $PoiCacheTable(attachedDatabase, alias);
  }
}

class PoiCacheData extends DataClass implements Insertable<PoiCacheData> {
  final String id;
  final String category;
  final String? subType;
  final String name;
  final double latitude;
  final double longitude;
  final String? address;
  final String? city;
  final String? phone;
  final String? openingHoursRaw;
  final String bboxKey;
  final DateTime cachedAt;
  final DateTime expiresAt;
  const PoiCacheData({
    required this.id,
    required this.category,
    this.subType,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.address,
    this.city,
    this.phone,
    this.openingHoursRaw,
    required this.bboxKey,
    required this.cachedAt,
    required this.expiresAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || subType != null) {
      map['sub_type'] = Variable<String>(subType);
    }
    map['name'] = Variable<String>(name);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || city != null) {
      map['city'] = Variable<String>(city);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || openingHoursRaw != null) {
      map['opening_hours_raw'] = Variable<String>(openingHoursRaw);
    }
    map['bbox_key'] = Variable<String>(bboxKey);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    map['expires_at'] = Variable<DateTime>(expiresAt);
    return map;
  }

  PoiCacheCompanion toCompanion(bool nullToAbsent) {
    return PoiCacheCompanion(
      id: Value(id),
      category: Value(category),
      subType: subType == null && nullToAbsent
          ? const Value.absent()
          : Value(subType),
      name: Value(name),
      latitude: Value(latitude),
      longitude: Value(longitude),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      city: city == null && nullToAbsent ? const Value.absent() : Value(city),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      openingHoursRaw: openingHoursRaw == null && nullToAbsent
          ? const Value.absent()
          : Value(openingHoursRaw),
      bboxKey: Value(bboxKey),
      cachedAt: Value(cachedAt),
      expiresAt: Value(expiresAt),
    );
  }

  factory PoiCacheData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PoiCacheData(
      id: serializer.fromJson<String>(json['id']),
      category: serializer.fromJson<String>(json['category']),
      subType: serializer.fromJson<String?>(json['subType']),
      name: serializer.fromJson<String>(json['name']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      address: serializer.fromJson<String?>(json['address']),
      city: serializer.fromJson<String?>(json['city']),
      phone: serializer.fromJson<String?>(json['phone']),
      openingHoursRaw: serializer.fromJson<String?>(json['openingHoursRaw']),
      bboxKey: serializer.fromJson<String>(json['bboxKey']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
      expiresAt: serializer.fromJson<DateTime>(json['expiresAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'category': serializer.toJson<String>(category),
      'subType': serializer.toJson<String?>(subType),
      'name': serializer.toJson<String>(name),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'address': serializer.toJson<String?>(address),
      'city': serializer.toJson<String?>(city),
      'phone': serializer.toJson<String?>(phone),
      'openingHoursRaw': serializer.toJson<String?>(openingHoursRaw),
      'bboxKey': serializer.toJson<String>(bboxKey),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
      'expiresAt': serializer.toJson<DateTime>(expiresAt),
    };
  }

  PoiCacheData copyWith({
    String? id,
    String? category,
    Value<String?> subType = const Value.absent(),
    String? name,
    double? latitude,
    double? longitude,
    Value<String?> address = const Value.absent(),
    Value<String?> city = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    Value<String?> openingHoursRaw = const Value.absent(),
    String? bboxKey,
    DateTime? cachedAt,
    DateTime? expiresAt,
  }) => PoiCacheData(
    id: id ?? this.id,
    category: category ?? this.category,
    subType: subType.present ? subType.value : this.subType,
    name: name ?? this.name,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    address: address.present ? address.value : this.address,
    city: city.present ? city.value : this.city,
    phone: phone.present ? phone.value : this.phone,
    openingHoursRaw: openingHoursRaw.present
        ? openingHoursRaw.value
        : this.openingHoursRaw,
    bboxKey: bboxKey ?? this.bboxKey,
    cachedAt: cachedAt ?? this.cachedAt,
    expiresAt: expiresAt ?? this.expiresAt,
  );
  PoiCacheData copyWithCompanion(PoiCacheCompanion data) {
    return PoiCacheData(
      id: data.id.present ? data.id.value : this.id,
      category: data.category.present ? data.category.value : this.category,
      subType: data.subType.present ? data.subType.value : this.subType,
      name: data.name.present ? data.name.value : this.name,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      address: data.address.present ? data.address.value : this.address,
      city: data.city.present ? data.city.value : this.city,
      phone: data.phone.present ? data.phone.value : this.phone,
      openingHoursRaw: data.openingHoursRaw.present
          ? data.openingHoursRaw.value
          : this.openingHoursRaw,
      bboxKey: data.bboxKey.present ? data.bboxKey.value : this.bboxKey,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PoiCacheData(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('subType: $subType, ')
          ..write('name: $name, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('address: $address, ')
          ..write('city: $city, ')
          ..write('phone: $phone, ')
          ..write('openingHoursRaw: $openingHoursRaw, ')
          ..write('bboxKey: $bboxKey, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('expiresAt: $expiresAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    category,
    subType,
    name,
    latitude,
    longitude,
    address,
    city,
    phone,
    openingHoursRaw,
    bboxKey,
    cachedAt,
    expiresAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PoiCacheData &&
          other.id == this.id &&
          other.category == this.category &&
          other.subType == this.subType &&
          other.name == this.name &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.address == this.address &&
          other.city == this.city &&
          other.phone == this.phone &&
          other.openingHoursRaw == this.openingHoursRaw &&
          other.bboxKey == this.bboxKey &&
          other.cachedAt == this.cachedAt &&
          other.expiresAt == this.expiresAt);
}

class PoiCacheCompanion extends UpdateCompanion<PoiCacheData> {
  final Value<String> id;
  final Value<String> category;
  final Value<String?> subType;
  final Value<String> name;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<String?> address;
  final Value<String?> city;
  final Value<String?> phone;
  final Value<String?> openingHoursRaw;
  final Value<String> bboxKey;
  final Value<DateTime> cachedAt;
  final Value<DateTime> expiresAt;
  final Value<int> rowid;
  const PoiCacheCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.subType = const Value.absent(),
    this.name = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.address = const Value.absent(),
    this.city = const Value.absent(),
    this.phone = const Value.absent(),
    this.openingHoursRaw = const Value.absent(),
    this.bboxKey = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PoiCacheCompanion.insert({
    required String id,
    required String category,
    this.subType = const Value.absent(),
    required String name,
    required double latitude,
    required double longitude,
    this.address = const Value.absent(),
    this.city = const Value.absent(),
    this.phone = const Value.absent(),
    this.openingHoursRaw = const Value.absent(),
    required String bboxKey,
    required DateTime cachedAt,
    required DateTime expiresAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       category = Value(category),
       name = Value(name),
       latitude = Value(latitude),
       longitude = Value(longitude),
       bboxKey = Value(bboxKey),
       cachedAt = Value(cachedAt),
       expiresAt = Value(expiresAt);
  static Insertable<PoiCacheData> custom({
    Expression<String>? id,
    Expression<String>? category,
    Expression<String>? subType,
    Expression<String>? name,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? address,
    Expression<String>? city,
    Expression<String>? phone,
    Expression<String>? openingHoursRaw,
    Expression<String>? bboxKey,
    Expression<DateTime>? cachedAt,
    Expression<DateTime>? expiresAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (subType != null) 'sub_type': subType,
      if (name != null) 'name': name,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (address != null) 'address': address,
      if (city != null) 'city': city,
      if (phone != null) 'phone': phone,
      if (openingHoursRaw != null) 'opening_hours_raw': openingHoursRaw,
      if (bboxKey != null) 'bbox_key': bboxKey,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PoiCacheCompanion copyWith({
    Value<String>? id,
    Value<String>? category,
    Value<String?>? subType,
    Value<String>? name,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<String?>? address,
    Value<String?>? city,
    Value<String?>? phone,
    Value<String?>? openingHoursRaw,
    Value<String>? bboxKey,
    Value<DateTime>? cachedAt,
    Value<DateTime>? expiresAt,
    Value<int>? rowid,
  }) {
    return PoiCacheCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      subType: subType ?? this.subType,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      city: city ?? this.city,
      phone: phone ?? this.phone,
      openingHoursRaw: openingHoursRaw ?? this.openingHoursRaw,
      bboxKey: bboxKey ?? this.bboxKey,
      cachedAt: cachedAt ?? this.cachedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (subType.present) {
      map['sub_type'] = Variable<String>(subType.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (openingHoursRaw.present) {
      map['opening_hours_raw'] = Variable<String>(openingHoursRaw.value);
    }
    if (bboxKey.present) {
      map['bbox_key'] = Variable<String>(bboxKey.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PoiCacheCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('subType: $subType, ')
          ..write('name: $name, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('address: $address, ')
          ..write('city: $city, ')
          ..write('phone: $phone, ')
          ..write('openingHoursRaw: $openingHoursRaw, ')
          ..write('bboxKey: $bboxKey, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PatientProfilesTable patientProfiles = $PatientProfilesTable(
    this,
  );
  late final $PatientConditionsTable patientConditions =
      $PatientConditionsTable(this);
  late final $ConsentRecordsTable consentRecords = $ConsentRecordsTable(this);
  late final $PrescriptionsTable prescriptions = $PrescriptionsTable(this);
  late final $MedicationsTable medications = $MedicationsTable(this);
  late final $MedicationSchedulesTable medicationSchedules =
      $MedicationSchedulesTable(this);
  late final $IntakeLogsTable intakeLogs = $IntakeLogsTable(this);
  late final $PrescriptionItemsTable prescriptionItems =
      $PrescriptionItemsTable(this);
  late final $HealthMeasurementsTable healthMeasurements =
      $HealthMeasurementsTable(this);
  late final $MedicalReferencesTable medicalReferences =
      $MedicalReferencesTable(this);
  late final $PoiCacheTable poiCache = $PoiCacheTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    patientProfiles,
    patientConditions,
    consentRecords,
    prescriptions,
    medications,
    medicationSchedules,
    intakeLogs,
    prescriptionItems,
    healthMeasurements,
    medicalReferences,
    poiCache,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'patient_profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('patient_conditions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'patient_profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('consent_records', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'patient_profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('prescriptions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'consent_records',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('prescriptions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'patient_profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('medications', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'prescriptions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('medications', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'medications',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('medication_schedules', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'medication_schedules',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('intake_logs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'medications',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('intake_logs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'patient_profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('intake_logs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'prescriptions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('prescription_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'medications',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('prescription_items', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'patient_profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('health_measurements', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$PatientProfilesTableCreateCompanionBuilder =
    PatientProfilesCompanion Function({
      required String id,
      required String displayName,
      Value<int?> birthYear,
      Value<String?> sex,
      Value<String> languageCode,
      Value<String> preferredGlucoseUnit,
      Value<String?> emergencyContactName,
      Value<String?> emergencyContactPhone,
      Value<bool> isPrimary,
      Value<int> missedDelayMinutes,
      Value<int> autoLockSeconds,
      Value<String> themeMode,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$PatientProfilesTableUpdateCompanionBuilder =
    PatientProfilesCompanion Function({
      Value<String> id,
      Value<String> displayName,
      Value<int?> birthYear,
      Value<String?> sex,
      Value<String> languageCode,
      Value<String> preferredGlucoseUnit,
      Value<String?> emergencyContactName,
      Value<String?> emergencyContactPhone,
      Value<bool> isPrimary,
      Value<int> missedDelayMinutes,
      Value<int> autoLockSeconds,
      Value<String> themeMode,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

final class $$PatientProfilesTableReferences
    extends
        BaseReferences<_$AppDatabase, $PatientProfilesTable, PatientProfile> {
  $$PatientProfilesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$PatientConditionsTable, List<PatientCondition>>
  _patientConditionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.patientConditions,
        aliasName: 'patient_profiles__id__patient_conditions__profile_id',
      );

  $$PatientConditionsTableProcessedTableManager get patientConditionsRefs {
    final manager = $$PatientConditionsTableTableManager(
      $_db,
      $_db.patientConditions,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _patientConditionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ConsentRecordsTable, List<ConsentRecord>>
  _consentRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.consentRecords,
    aliasName: 'patient_profiles__id__consent_records__profile_id',
  );

  $$ConsentRecordsTableProcessedTableManager get consentRecordsRefs {
    final manager = $$ConsentRecordsTableTableManager(
      $_db,
      $_db.consentRecords,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_consentRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PrescriptionsTable, List<Prescription>>
  _prescriptionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.prescriptions,
    aliasName: 'patient_profiles__id__prescriptions__profile_id',
  );

  $$PrescriptionsTableProcessedTableManager get prescriptionsRefs {
    final manager = $$PrescriptionsTableTableManager(
      $_db,
      $_db.prescriptions,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_prescriptionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MedicationsTable, List<Medication>>
  _medicationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.medications,
    aliasName: 'patient_profiles__id__medications__profile_id',
  );

  $$MedicationsTableProcessedTableManager get medicationsRefs {
    final manager = $$MedicationsTableTableManager(
      $_db,
      $_db.medications,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_medicationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$IntakeLogsTable, List<IntakeLog>>
  _intakeLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.intakeLogs,
    aliasName: 'patient_profiles__id__intake_logs__profile_id',
  );

  $$IntakeLogsTableProcessedTableManager get intakeLogsRefs {
    final manager = $$IntakeLogsTableTableManager(
      $_db,
      $_db.intakeLogs,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_intakeLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$HealthMeasurementsTable, List<HealthMeasurement>>
  _healthMeasurementsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.healthMeasurements,
        aliasName: 'patient_profiles__id__health_measurements__profile_id',
      );

  $$HealthMeasurementsTableProcessedTableManager get healthMeasurementsRefs {
    final manager = $$HealthMeasurementsTableTableManager(
      $_db,
      $_db.healthMeasurements,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _healthMeasurementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PatientProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $PatientProfilesTable> {
  $$PatientProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get birthYear => $composableBuilder(
    column: $table.birthYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredGlucoseUnit => $composableBuilder(
    column: $table.preferredGlucoseUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emergencyContactName => $composableBuilder(
    column: $table.emergencyContactName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emergencyContactPhone => $composableBuilder(
    column: $table.emergencyContactPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get missedDelayMinutes => $composableBuilder(
    column: $table.missedDelayMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get autoLockSeconds => $composableBuilder(
    column: $table.autoLockSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> patientConditionsRefs(
    Expression<bool> Function($$PatientConditionsTableFilterComposer f) f,
  ) {
    final $$PatientConditionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.patientConditions,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientConditionsTableFilterComposer(
            $db: $db,
            $table: $db.patientConditions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> consentRecordsRefs(
    Expression<bool> Function($$ConsentRecordsTableFilterComposer f) f,
  ) {
    final $$ConsentRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.consentRecords,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConsentRecordsTableFilterComposer(
            $db: $db,
            $table: $db.consentRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> prescriptionsRefs(
    Expression<bool> Function($$PrescriptionsTableFilterComposer f) f,
  ) {
    final $$PrescriptionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prescriptions,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrescriptionsTableFilterComposer(
            $db: $db,
            $table: $db.prescriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> medicationsRefs(
    Expression<bool> Function($$MedicationsTableFilterComposer f) f,
  ) {
    final $$MedicationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableFilterComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> intakeLogsRefs(
    Expression<bool> Function($$IntakeLogsTableFilterComposer f) f,
  ) {
    final $$IntakeLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.intakeLogs,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakeLogsTableFilterComposer(
            $db: $db,
            $table: $db.intakeLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> healthMeasurementsRefs(
    Expression<bool> Function($$HealthMeasurementsTableFilterComposer f) f,
  ) {
    final $$HealthMeasurementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.healthMeasurements,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HealthMeasurementsTableFilterComposer(
            $db: $db,
            $table: $db.healthMeasurements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PatientProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $PatientProfilesTable> {
  $$PatientProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get birthYear => $composableBuilder(
    column: $table.birthYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredGlucoseUnit => $composableBuilder(
    column: $table.preferredGlucoseUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emergencyContactName => $composableBuilder(
    column: $table.emergencyContactName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emergencyContactPhone => $composableBuilder(
    column: $table.emergencyContactPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get missedDelayMinutes => $composableBuilder(
    column: $table.missedDelayMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get autoLockSeconds => $composableBuilder(
    column: $table.autoLockSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PatientProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PatientProfilesTable> {
  $$PatientProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get birthYear =>
      $composableBuilder(column: $table.birthYear, builder: (column) => column);

  GeneratedColumn<String> get sex =>
      $composableBuilder(column: $table.sex, builder: (column) => column);

  GeneratedColumn<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get preferredGlucoseUnit => $composableBuilder(
    column: $table.preferredGlucoseUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get emergencyContactName => $composableBuilder(
    column: $table.emergencyContactName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get emergencyContactPhone => $composableBuilder(
    column: $table.emergencyContactPhone,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPrimary =>
      $composableBuilder(column: $table.isPrimary, builder: (column) => column);

  GeneratedColumn<int> get missedDelayMinutes => $composableBuilder(
    column: $table.missedDelayMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get autoLockSeconds => $composableBuilder(
    column: $table.autoLockSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> patientConditionsRefs<T extends Object>(
    Expression<T> Function($$PatientConditionsTableAnnotationComposer a) f,
  ) {
    final $$PatientConditionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.patientConditions,
          getReferencedColumn: (t) => t.profileId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PatientConditionsTableAnnotationComposer(
                $db: $db,
                $table: $db.patientConditions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> consentRecordsRefs<T extends Object>(
    Expression<T> Function($$ConsentRecordsTableAnnotationComposer a) f,
  ) {
    final $$ConsentRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.consentRecords,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConsentRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.consentRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> prescriptionsRefs<T extends Object>(
    Expression<T> Function($$PrescriptionsTableAnnotationComposer a) f,
  ) {
    final $$PrescriptionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prescriptions,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrescriptionsTableAnnotationComposer(
            $db: $db,
            $table: $db.prescriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> medicationsRefs<T extends Object>(
    Expression<T> Function($$MedicationsTableAnnotationComposer a) f,
  ) {
    final $$MedicationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableAnnotationComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> intakeLogsRefs<T extends Object>(
    Expression<T> Function($$IntakeLogsTableAnnotationComposer a) f,
  ) {
    final $$IntakeLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.intakeLogs,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakeLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.intakeLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> healthMeasurementsRefs<T extends Object>(
    Expression<T> Function($$HealthMeasurementsTableAnnotationComposer a) f,
  ) {
    final $$HealthMeasurementsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.healthMeasurements,
          getReferencedColumn: (t) => t.profileId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$HealthMeasurementsTableAnnotationComposer(
                $db: $db,
                $table: $db.healthMeasurements,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PatientProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PatientProfilesTable,
          PatientProfile,
          $$PatientProfilesTableFilterComposer,
          $$PatientProfilesTableOrderingComposer,
          $$PatientProfilesTableAnnotationComposer,
          $$PatientProfilesTableCreateCompanionBuilder,
          $$PatientProfilesTableUpdateCompanionBuilder,
          (PatientProfile, $$PatientProfilesTableReferences),
          PatientProfile,
          PrefetchHooks Function({
            bool patientConditionsRefs,
            bool consentRecordsRefs,
            bool prescriptionsRefs,
            bool medicationsRefs,
            bool intakeLogsRefs,
            bool healthMeasurementsRefs,
          })
        > {
  $$PatientProfilesTableTableManager(
    _$AppDatabase db,
    $PatientProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PatientProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PatientProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PatientProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<int?> birthYear = const Value.absent(),
                Value<String?> sex = const Value.absent(),
                Value<String> languageCode = const Value.absent(),
                Value<String> preferredGlucoseUnit = const Value.absent(),
                Value<String?> emergencyContactName = const Value.absent(),
                Value<String?> emergencyContactPhone = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<int> missedDelayMinutes = const Value.absent(),
                Value<int> autoLockSeconds = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PatientProfilesCompanion(
                id: id,
                displayName: displayName,
                birthYear: birthYear,
                sex: sex,
                languageCode: languageCode,
                preferredGlucoseUnit: preferredGlucoseUnit,
                emergencyContactName: emergencyContactName,
                emergencyContactPhone: emergencyContactPhone,
                isPrimary: isPrimary,
                missedDelayMinutes: missedDelayMinutes,
                autoLockSeconds: autoLockSeconds,
                themeMode: themeMode,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String displayName,
                Value<int?> birthYear = const Value.absent(),
                Value<String?> sex = const Value.absent(),
                Value<String> languageCode = const Value.absent(),
                Value<String> preferredGlucoseUnit = const Value.absent(),
                Value<String?> emergencyContactName = const Value.absent(),
                Value<String?> emergencyContactPhone = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<int> missedDelayMinutes = const Value.absent(),
                Value<int> autoLockSeconds = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PatientProfilesCompanion.insert(
                id: id,
                displayName: displayName,
                birthYear: birthYear,
                sex: sex,
                languageCode: languageCode,
                preferredGlucoseUnit: preferredGlucoseUnit,
                emergencyContactName: emergencyContactName,
                emergencyContactPhone: emergencyContactPhone,
                isPrimary: isPrimary,
                missedDelayMinutes: missedDelayMinutes,
                autoLockSeconds: autoLockSeconds,
                themeMode: themeMode,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PatientProfilesTable, PatientProfile>(table),
                  $$PatientProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                patientConditionsRefs = false,
                consentRecordsRefs = false,
                prescriptionsRefs = false,
                medicationsRefs = false,
                intakeLogsRefs = false,
                healthMeasurementsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (patientConditionsRefs) db.patientConditions,
                    if (consentRecordsRefs) db.consentRecords,
                    if (prescriptionsRefs) db.prescriptions,
                    if (medicationsRefs) db.medications,
                    if (intakeLogsRefs) db.intakeLogs,
                    if (healthMeasurementsRefs) db.healthMeasurements,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (patientConditionsRefs)
                        await $_getPrefetchedDataByColumns<
                          PatientProfile,
                          $PatientProfilesTable,
                          PatientCondition,
                          $PatientConditionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PatientProfilesTableReferences
                              ._patientConditionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PatientProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).patientConditionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (consentRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          PatientProfile,
                          $PatientProfilesTable,
                          ConsentRecord,
                          $ConsentRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PatientProfilesTableReferences
                              ._consentRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PatientProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).consentRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (prescriptionsRefs)
                        await $_getPrefetchedDataByColumns<
                          PatientProfile,
                          $PatientProfilesTable,
                          Prescription,
                          $PrescriptionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PatientProfilesTableReferences
                              ._prescriptionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PatientProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).prescriptionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (medicationsRefs)
                        await $_getPrefetchedDataByColumns<
                          PatientProfile,
                          $PatientProfilesTable,
                          Medication,
                          $MedicationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PatientProfilesTableReferences
                              ._medicationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PatientProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).medicationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (intakeLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          PatientProfile,
                          $PatientProfilesTable,
                          IntakeLog,
                          $IntakeLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PatientProfilesTableReferences
                              ._intakeLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PatientProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).intakeLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (healthMeasurementsRefs)
                        await $_getPrefetchedDataByColumns<
                          PatientProfile,
                          $PatientProfilesTable,
                          HealthMeasurement,
                          $HealthMeasurementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PatientProfilesTableReferences
                              ._healthMeasurementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PatientProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).healthMeasurementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PatientProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PatientProfilesTable,
      PatientProfile,
      $$PatientProfilesTableFilterComposer,
      $$PatientProfilesTableOrderingComposer,
      $$PatientProfilesTableAnnotationComposer,
      $$PatientProfilesTableCreateCompanionBuilder,
      $$PatientProfilesTableUpdateCompanionBuilder,
      (PatientProfile, $$PatientProfilesTableReferences),
      PatientProfile,
      PrefetchHooks Function({
        bool patientConditionsRefs,
        bool consentRecordsRefs,
        bool prescriptionsRefs,
        bool medicationsRefs,
        bool intakeLogsRefs,
        bool healthMeasurementsRefs,
      })
    >;
typedef $$PatientConditionsTableCreateCompanionBuilder =
    PatientConditionsCompanion Function({
      required String id,
      required String profileId,
      required String conditionCode,
      Value<String?> customLabel,
      Value<int?> diagnosedYear,
      Value<String?> notes,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$PatientConditionsTableUpdateCompanionBuilder =
    PatientConditionsCompanion Function({
      Value<String> id,
      Value<String> profileId,
      Value<String> conditionCode,
      Value<String?> customLabel,
      Value<int?> diagnosedYear,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$PatientConditionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PatientConditionsTable,
          PatientCondition
        > {
  $$PatientConditionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PatientProfilesTable _profileIdTable(_$AppDatabase db) => db
      .patientProfiles
      .createAlias('patient_conditions__profile_id__patient_profiles__id');

  $$PatientProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$PatientProfilesTableTableManager(
      $_db,
      $_db.patientProfiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PatientConditionsTableFilterComposer
    extends Composer<_$AppDatabase, $PatientConditionsTable> {
  $$PatientConditionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conditionCode => $composableBuilder(
    column: $table.conditionCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customLabel => $composableBuilder(
    column: $table.customLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diagnosedYear => $composableBuilder(
    column: $table.diagnosedYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PatientProfilesTableFilterComposer get profileId {
    final $$PatientProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.patientProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientProfilesTableFilterComposer(
            $db: $db,
            $table: $db.patientProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PatientConditionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PatientConditionsTable> {
  $$PatientConditionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conditionCode => $composableBuilder(
    column: $table.conditionCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customLabel => $composableBuilder(
    column: $table.customLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diagnosedYear => $composableBuilder(
    column: $table.diagnosedYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PatientProfilesTableOrderingComposer get profileId {
    final $$PatientProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.patientProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.patientProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PatientConditionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PatientConditionsTable> {
  $$PatientConditionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get conditionCode => $composableBuilder(
    column: $table.conditionCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customLabel => $composableBuilder(
    column: $table.customLabel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get diagnosedYear => $composableBuilder(
    column: $table.diagnosedYear,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PatientProfilesTableAnnotationComposer get profileId {
    final $$PatientProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.patientProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.patientProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PatientConditionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PatientConditionsTable,
          PatientCondition,
          $$PatientConditionsTableFilterComposer,
          $$PatientConditionsTableOrderingComposer,
          $$PatientConditionsTableAnnotationComposer,
          $$PatientConditionsTableCreateCompanionBuilder,
          $$PatientConditionsTableUpdateCompanionBuilder,
          (PatientCondition, $$PatientConditionsTableReferences),
          PatientCondition,
          PrefetchHooks Function({bool profileId})
        > {
  $$PatientConditionsTableTableManager(
    _$AppDatabase db,
    $PatientConditionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PatientConditionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PatientConditionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PatientConditionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> conditionCode = const Value.absent(),
                Value<String?> customLabel = const Value.absent(),
                Value<int?> diagnosedYear = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PatientConditionsCompanion(
                id: id,
                profileId: profileId,
                conditionCode: conditionCode,
                customLabel: customLabel,
                diagnosedYear: diagnosedYear,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                required String conditionCode,
                Value<String?> customLabel = const Value.absent(),
                Value<int?> diagnosedYear = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PatientConditionsCompanion.insert(
                id: id,
                profileId: profileId,
                conditionCode: conditionCode,
                customLabel: customLabel,
                diagnosedYear: diagnosedYear,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PatientConditionsTable, PatientCondition>(table),
                  $$PatientConditionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$PatientConditionsTableReferences
                            ._profileIdTable(db),
                        referencedColumn: $$PatientConditionsTableReferences
                            ._profileIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PatientConditionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PatientConditionsTable,
      PatientCondition,
      $$PatientConditionsTableFilterComposer,
      $$PatientConditionsTableOrderingComposer,
      $$PatientConditionsTableAnnotationComposer,
      $$PatientConditionsTableCreateCompanionBuilder,
      $$PatientConditionsTableUpdateCompanionBuilder,
      (PatientCondition, $$PatientConditionsTableReferences),
      PatientCondition,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$ConsentRecordsTableCreateCompanionBuilder =
    ConsentRecordsCompanion Function({
      required String id,
      required String profileId,
      required String consentType,
      required String consentVersion,
      required String aiProviderName,
      required String consentTextSnapshot,
      required bool granted,
      required DateTime grantedAt,
      Value<DateTime?> revokedAt,
      Value<bool> syncedToServer,
      Value<int> rowid,
    });
typedef $$ConsentRecordsTableUpdateCompanionBuilder =
    ConsentRecordsCompanion Function({
      Value<String> id,
      Value<String> profileId,
      Value<String> consentType,
      Value<String> consentVersion,
      Value<String> aiProviderName,
      Value<String> consentTextSnapshot,
      Value<bool> granted,
      Value<DateTime> grantedAt,
      Value<DateTime?> revokedAt,
      Value<bool> syncedToServer,
      Value<int> rowid,
    });

final class $$ConsentRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $ConsentRecordsTable, ConsentRecord> {
  $$ConsentRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PatientProfilesTable _profileIdTable(_$AppDatabase db) => db
      .patientProfiles
      .createAlias('consent_records__profile_id__patient_profiles__id');

  $$PatientProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$PatientProfilesTableTableManager(
      $_db,
      $_db.patientProfiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PrescriptionsTable, List<Prescription>>
  _prescriptionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.prescriptions,
    aliasName: 'consent_records__id__prescriptions__consent_record_id',
  );

  $$PrescriptionsTableProcessedTableManager get prescriptionsRefs {
    final manager = $$PrescriptionsTableTableManager($_db, $_db.prescriptions)
        .filter(
          (f) => f.consentRecordId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(_prescriptionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ConsentRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ConsentRecordsTable> {
  $$ConsentRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get consentType => $composableBuilder(
    column: $table.consentType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get consentVersion => $composableBuilder(
    column: $table.consentVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiProviderName => $composableBuilder(
    column: $table.aiProviderName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get consentTextSnapshot => $composableBuilder(
    column: $table.consentTextSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get granted => $composableBuilder(
    column: $table.granted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get grantedAt => $composableBuilder(
    column: $table.grantedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get revokedAt => $composableBuilder(
    column: $table.revokedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get syncedToServer => $composableBuilder(
    column: $table.syncedToServer,
    builder: (column) => ColumnFilters(column),
  );

  $$PatientProfilesTableFilterComposer get profileId {
    final $$PatientProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.patientProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientProfilesTableFilterComposer(
            $db: $db,
            $table: $db.patientProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> prescriptionsRefs(
    Expression<bool> Function($$PrescriptionsTableFilterComposer f) f,
  ) {
    final $$PrescriptionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prescriptions,
      getReferencedColumn: (t) => t.consentRecordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrescriptionsTableFilterComposer(
            $db: $db,
            $table: $db.prescriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ConsentRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConsentRecordsTable> {
  $$ConsentRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get consentType => $composableBuilder(
    column: $table.consentType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get consentVersion => $composableBuilder(
    column: $table.consentVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiProviderName => $composableBuilder(
    column: $table.aiProviderName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get consentTextSnapshot => $composableBuilder(
    column: $table.consentTextSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get granted => $composableBuilder(
    column: $table.granted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get grantedAt => $composableBuilder(
    column: $table.grantedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get revokedAt => $composableBuilder(
    column: $table.revokedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get syncedToServer => $composableBuilder(
    column: $table.syncedToServer,
    builder: (column) => ColumnOrderings(column),
  );

  $$PatientProfilesTableOrderingComposer get profileId {
    final $$PatientProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.patientProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.patientProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConsentRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConsentRecordsTable> {
  $$ConsentRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get consentType => $composableBuilder(
    column: $table.consentType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get consentVersion => $composableBuilder(
    column: $table.consentVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiProviderName => $composableBuilder(
    column: $table.aiProviderName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get consentTextSnapshot => $composableBuilder(
    column: $table.consentTextSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get granted =>
      $composableBuilder(column: $table.granted, builder: (column) => column);

  GeneratedColumn<DateTime> get grantedAt =>
      $composableBuilder(column: $table.grantedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get revokedAt =>
      $composableBuilder(column: $table.revokedAt, builder: (column) => column);

  GeneratedColumn<bool> get syncedToServer => $composableBuilder(
    column: $table.syncedToServer,
    builder: (column) => column,
  );

  $$PatientProfilesTableAnnotationComposer get profileId {
    final $$PatientProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.patientProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.patientProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> prescriptionsRefs<T extends Object>(
    Expression<T> Function($$PrescriptionsTableAnnotationComposer a) f,
  ) {
    final $$PrescriptionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prescriptions,
      getReferencedColumn: (t) => t.consentRecordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrescriptionsTableAnnotationComposer(
            $db: $db,
            $table: $db.prescriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ConsentRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConsentRecordsTable,
          ConsentRecord,
          $$ConsentRecordsTableFilterComposer,
          $$ConsentRecordsTableOrderingComposer,
          $$ConsentRecordsTableAnnotationComposer,
          $$ConsentRecordsTableCreateCompanionBuilder,
          $$ConsentRecordsTableUpdateCompanionBuilder,
          (ConsentRecord, $$ConsentRecordsTableReferences),
          ConsentRecord,
          PrefetchHooks Function({bool profileId, bool prescriptionsRefs})
        > {
  $$ConsentRecordsTableTableManager(
    _$AppDatabase db,
    $ConsentRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConsentRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConsentRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConsentRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> consentType = const Value.absent(),
                Value<String> consentVersion = const Value.absent(),
                Value<String> aiProviderName = const Value.absent(),
                Value<String> consentTextSnapshot = const Value.absent(),
                Value<bool> granted = const Value.absent(),
                Value<DateTime> grantedAt = const Value.absent(),
                Value<DateTime?> revokedAt = const Value.absent(),
                Value<bool> syncedToServer = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConsentRecordsCompanion(
                id: id,
                profileId: profileId,
                consentType: consentType,
                consentVersion: consentVersion,
                aiProviderName: aiProviderName,
                consentTextSnapshot: consentTextSnapshot,
                granted: granted,
                grantedAt: grantedAt,
                revokedAt: revokedAt,
                syncedToServer: syncedToServer,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                required String consentType,
                required String consentVersion,
                required String aiProviderName,
                required String consentTextSnapshot,
                required bool granted,
                required DateTime grantedAt,
                Value<DateTime?> revokedAt = const Value.absent(),
                Value<bool> syncedToServer = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConsentRecordsCompanion.insert(
                id: id,
                profileId: profileId,
                consentType: consentType,
                consentVersion: consentVersion,
                aiProviderName: aiProviderName,
                consentTextSnapshot: consentTextSnapshot,
                granted: granted,
                grantedAt: grantedAt,
                revokedAt: revokedAt,
                syncedToServer: syncedToServer,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConsentRecordsTable, ConsentRecord>(table),
                  $$ConsentRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({profileId = false, prescriptionsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (prescriptionsRefs) db.prescriptions,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (profileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable: $$ConsentRecordsTableReferences
                                ._profileIdTable(db),
                            referencedColumn: $$ConsentRecordsTableReferences
                                ._profileIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (prescriptionsRefs)
                        await $_getPrefetchedDataByColumns<
                          ConsentRecord,
                          $ConsentRecordsTable,
                          Prescription,
                          $PrescriptionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ConsentRecordsTableReferences
                              ._prescriptionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConsentRecordsTableReferences(
                                db,
                                table,
                                p0,
                              ).prescriptionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'consent_record_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ConsentRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConsentRecordsTable,
      ConsentRecord,
      $$ConsentRecordsTableFilterComposer,
      $$ConsentRecordsTableOrderingComposer,
      $$ConsentRecordsTableAnnotationComposer,
      $$ConsentRecordsTableCreateCompanionBuilder,
      $$ConsentRecordsTableUpdateCompanionBuilder,
      (ConsentRecord, $$ConsentRecordsTableReferences),
      ConsentRecord,
      PrefetchHooks Function({bool profileId, bool prescriptionsRefs})
    >;
typedef $$PrescriptionsTableCreateCompanionBuilder =
    PrescriptionsCompanion Function({
      required String id,
      required String profileId,
      Value<String?> encryptedImagePath,
      Value<String?> imageSha256,
      required String status,
      Value<String?> aiSummary,
      Value<String?> aiDisclaimerText,
      Value<String?> aiProviderLabel,
      Value<String?> errorMessage,
      Value<String?> consentRecordId,
      Value<DateTime?> validatedAt,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$PrescriptionsTableUpdateCompanionBuilder =
    PrescriptionsCompanion Function({
      Value<String> id,
      Value<String> profileId,
      Value<String?> encryptedImagePath,
      Value<String?> imageSha256,
      Value<String> status,
      Value<String?> aiSummary,
      Value<String?> aiDisclaimerText,
      Value<String?> aiProviderLabel,
      Value<String?> errorMessage,
      Value<String?> consentRecordId,
      Value<DateTime?> validatedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

final class $$PrescriptionsTableReferences
    extends BaseReferences<_$AppDatabase, $PrescriptionsTable, Prescription> {
  $$PrescriptionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PatientProfilesTable _profileIdTable(_$AppDatabase db) => db
      .patientProfiles
      .createAlias('prescriptions__profile_id__patient_profiles__id');

  $$PatientProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$PatientProfilesTableTableManager(
      $_db,
      $_db.patientProfiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ConsentRecordsTable _consentRecordIdTable(_$AppDatabase db) => db
      .consentRecords
      .createAlias('prescriptions__consent_record_id__consent_records__id');

  $$ConsentRecordsTableProcessedTableManager? get consentRecordId {
    final $_column = $_itemColumn<String>('consent_record_id');
    if ($_column == null) return null;
    final manager = $$ConsentRecordsTableTableManager(
      $_db,
      $_db.consentRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_consentRecordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MedicationsTable, List<Medication>>
  _medicationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.medications,
    aliasName: 'prescriptions__id__medications__source_prescription_id',
  );

  $$MedicationsTableProcessedTableManager get medicationsRefs {
    final manager = $$MedicationsTableTableManager($_db, $_db.medications)
        .filter(
          (f) =>
              f.sourcePrescriptionId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(_medicationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PrescriptionItemsTable, List<PrescriptionItem>>
  _prescriptionItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.prescriptionItems,
        aliasName: 'prescriptions__id__prescription_items__prescription_id',
      );

  $$PrescriptionItemsTableProcessedTableManager get prescriptionItemsRefs {
    final manager = $$PrescriptionItemsTableTableManager(
      $_db,
      $_db.prescriptionItems,
    ).filter((f) => f.prescriptionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _prescriptionItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PrescriptionsTableFilterComposer
    extends Composer<_$AppDatabase, $PrescriptionsTable> {
  $$PrescriptionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get encryptedImagePath => $composableBuilder(
    column: $table.encryptedImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageSha256 => $composableBuilder(
    column: $table.imageSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiSummary => $composableBuilder(
    column: $table.aiSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiDisclaimerText => $composableBuilder(
    column: $table.aiDisclaimerText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiProviderLabel => $composableBuilder(
    column: $table.aiProviderLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get validatedAt => $composableBuilder(
    column: $table.validatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PatientProfilesTableFilterComposer get profileId {
    final $$PatientProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.patientProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientProfilesTableFilterComposer(
            $db: $db,
            $table: $db.patientProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ConsentRecordsTableFilterComposer get consentRecordId {
    final $$ConsentRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.consentRecordId,
      referencedTable: $db.consentRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConsentRecordsTableFilterComposer(
            $db: $db,
            $table: $db.consentRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> medicationsRefs(
    Expression<bool> Function($$MedicationsTableFilterComposer f) f,
  ) {
    final $$MedicationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.sourcePrescriptionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableFilterComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> prescriptionItemsRefs(
    Expression<bool> Function($$PrescriptionItemsTableFilterComposer f) f,
  ) {
    final $$PrescriptionItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prescriptionItems,
      getReferencedColumn: (t) => t.prescriptionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrescriptionItemsTableFilterComposer(
            $db: $db,
            $table: $db.prescriptionItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PrescriptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PrescriptionsTable> {
  $$PrescriptionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get encryptedImagePath => $composableBuilder(
    column: $table.encryptedImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageSha256 => $composableBuilder(
    column: $table.imageSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiSummary => $composableBuilder(
    column: $table.aiSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiDisclaimerText => $composableBuilder(
    column: $table.aiDisclaimerText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiProviderLabel => $composableBuilder(
    column: $table.aiProviderLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get validatedAt => $composableBuilder(
    column: $table.validatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PatientProfilesTableOrderingComposer get profileId {
    final $$PatientProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.patientProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.patientProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ConsentRecordsTableOrderingComposer get consentRecordId {
    final $$ConsentRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.consentRecordId,
      referencedTable: $db.consentRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConsentRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.consentRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PrescriptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrescriptionsTable> {
  $$PrescriptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get encryptedImagePath => $composableBuilder(
    column: $table.encryptedImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageSha256 => $composableBuilder(
    column: $table.imageSha256,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get aiSummary =>
      $composableBuilder(column: $table.aiSummary, builder: (column) => column);

  GeneratedColumn<String> get aiDisclaimerText => $composableBuilder(
    column: $table.aiDisclaimerText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiProviderLabel => $composableBuilder(
    column: $table.aiProviderLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get validatedAt => $composableBuilder(
    column: $table.validatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$PatientProfilesTableAnnotationComposer get profileId {
    final $$PatientProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.patientProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.patientProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ConsentRecordsTableAnnotationComposer get consentRecordId {
    final $$ConsentRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.consentRecordId,
      referencedTable: $db.consentRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConsentRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.consentRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> medicationsRefs<T extends Object>(
    Expression<T> Function($$MedicationsTableAnnotationComposer a) f,
  ) {
    final $$MedicationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.sourcePrescriptionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableAnnotationComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> prescriptionItemsRefs<T extends Object>(
    Expression<T> Function($$PrescriptionItemsTableAnnotationComposer a) f,
  ) {
    final $$PrescriptionItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.prescriptionItems,
          getReferencedColumn: (t) => t.prescriptionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PrescriptionItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.prescriptionItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PrescriptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PrescriptionsTable,
          Prescription,
          $$PrescriptionsTableFilterComposer,
          $$PrescriptionsTableOrderingComposer,
          $$PrescriptionsTableAnnotationComposer,
          $$PrescriptionsTableCreateCompanionBuilder,
          $$PrescriptionsTableUpdateCompanionBuilder,
          (Prescription, $$PrescriptionsTableReferences),
          Prescription,
          PrefetchHooks Function({
            bool profileId,
            bool consentRecordId,
            bool medicationsRefs,
            bool prescriptionItemsRefs,
          })
        > {
  $$PrescriptionsTableTableManager(_$AppDatabase db, $PrescriptionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrescriptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrescriptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrescriptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String?> encryptedImagePath = const Value.absent(),
                Value<String?> imageSha256 = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> aiSummary = const Value.absent(),
                Value<String?> aiDisclaimerText = const Value.absent(),
                Value<String?> aiProviderLabel = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<String?> consentRecordId = const Value.absent(),
                Value<DateTime?> validatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrescriptionsCompanion(
                id: id,
                profileId: profileId,
                encryptedImagePath: encryptedImagePath,
                imageSha256: imageSha256,
                status: status,
                aiSummary: aiSummary,
                aiDisclaimerText: aiDisclaimerText,
                aiProviderLabel: aiProviderLabel,
                errorMessage: errorMessage,
                consentRecordId: consentRecordId,
                validatedAt: validatedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                Value<String?> encryptedImagePath = const Value.absent(),
                Value<String?> imageSha256 = const Value.absent(),
                required String status,
                Value<String?> aiSummary = const Value.absent(),
                Value<String?> aiDisclaimerText = const Value.absent(),
                Value<String?> aiProviderLabel = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<String?> consentRecordId = const Value.absent(),
                Value<DateTime?> validatedAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrescriptionsCompanion.insert(
                id: id,
                profileId: profileId,
                encryptedImagePath: encryptedImagePath,
                imageSha256: imageSha256,
                status: status,
                aiSummary: aiSummary,
                aiDisclaimerText: aiDisclaimerText,
                aiProviderLabel: aiProviderLabel,
                errorMessage: errorMessage,
                consentRecordId: consentRecordId,
                validatedAt: validatedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrescriptionsTable, Prescription>(table),
                  $$PrescriptionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                profileId = false,
                consentRecordId = false,
                medicationsRefs = false,
                prescriptionItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (medicationsRefs) db.medications,
                    if (prescriptionItemsRefs) db.prescriptionItems,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (profileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable: $$PrescriptionsTableReferences
                                ._profileIdTable(db),
                            referencedColumn: $$PrescriptionsTableReferences
                                ._profileIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (consentRecordId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.consentRecordId,
                            referencedTable: $$PrescriptionsTableReferences
                                ._consentRecordIdTable(db),
                            referencedColumn: $$PrescriptionsTableReferences
                                ._consentRecordIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (medicationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Prescription,
                          $PrescriptionsTable,
                          Medication,
                          $MedicationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PrescriptionsTableReferences
                              ._medicationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PrescriptionsTableReferences(
                                db,
                                table,
                                p0,
                              ).medicationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_prescription_id',
                          typedResults: items,
                        ),
                      if (prescriptionItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Prescription,
                          $PrescriptionsTable,
                          PrescriptionItem,
                          $PrescriptionItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PrescriptionsTableReferences
                              ._prescriptionItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PrescriptionsTableReferences(
                                db,
                                table,
                                p0,
                              ).prescriptionItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'prescription_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PrescriptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PrescriptionsTable,
      Prescription,
      $$PrescriptionsTableFilterComposer,
      $$PrescriptionsTableOrderingComposer,
      $$PrescriptionsTableAnnotationComposer,
      $$PrescriptionsTableCreateCompanionBuilder,
      $$PrescriptionsTableUpdateCompanionBuilder,
      (Prescription, $$PrescriptionsTableReferences),
      Prescription,
      PrefetchHooks Function({
        bool profileId,
        bool consentRecordId,
        bool medicationsRefs,
        bool prescriptionItemsRefs,
      })
    >;
typedef $$MedicationsTableCreateCompanionBuilder =
    MedicationsCompanion Function({
      required String id,
      required String profileId,
      Value<String?> sourcePrescriptionId,
      required String name,
      Value<String?> dciOrGeneric,
      required String dosageText,
      Value<String> form,
      Value<String?> instructions,
      required DateTime startDate,
      Value<DateTime?> endDate,
      Value<bool> isActive,
      Value<bool> privateNotification,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$MedicationsTableUpdateCompanionBuilder =
    MedicationsCompanion Function({
      Value<String> id,
      Value<String> profileId,
      Value<String?> sourcePrescriptionId,
      Value<String> name,
      Value<String?> dciOrGeneric,
      Value<String> dosageText,
      Value<String> form,
      Value<String?> instructions,
      Value<DateTime> startDate,
      Value<DateTime?> endDate,
      Value<bool> isActive,
      Value<bool> privateNotification,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

final class $$MedicationsTableReferences
    extends BaseReferences<_$AppDatabase, $MedicationsTable, Medication> {
  $$MedicationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PatientProfilesTable _profileIdTable(_$AppDatabase db) => db
      .patientProfiles
      .createAlias('medications__profile_id__patient_profiles__id');

  $$PatientProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$PatientProfilesTableTableManager(
      $_db,
      $_db.patientProfiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PrescriptionsTable _sourcePrescriptionIdTable(_$AppDatabase db) => db
      .prescriptions
      .createAlias('medications__source_prescription_id__prescriptions__id');

  $$PrescriptionsTableProcessedTableManager? get sourcePrescriptionId {
    final $_column = $_itemColumn<String>('source_prescription_id');
    if ($_column == null) return null;
    final manager = $$PrescriptionsTableTableManager(
      $_db,
      $_db.prescriptions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _sourcePrescriptionIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $MedicationSchedulesTable,
    List<MedicationSchedule>
  >
  _medicationSchedulesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.medicationSchedules,
        aliasName: 'medications__id__medication_schedules__medication_id',
      );

  $$MedicationSchedulesTableProcessedTableManager get medicationSchedulesRefs {
    final manager = $$MedicationSchedulesTableTableManager(
      $_db,
      $_db.medicationSchedules,
    ).filter((f) => f.medicationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _medicationSchedulesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$IntakeLogsTable, List<IntakeLog>>
  _intakeLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.intakeLogs,
    aliasName: 'medications__id__intake_logs__medication_id',
  );

  $$IntakeLogsTableProcessedTableManager get intakeLogsRefs {
    final manager = $$IntakeLogsTableTableManager(
      $_db,
      $_db.intakeLogs,
    ).filter((f) => f.medicationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_intakeLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PrescriptionItemsTable, List<PrescriptionItem>>
  _prescriptionItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.prescriptionItems,
        aliasName:
            'medications__id__prescription_items__converted_medication_id',
      );

  $$PrescriptionItemsTableProcessedTableManager get prescriptionItemsRefs {
    final manager =
        $$PrescriptionItemsTableTableManager(
          $_db,
          $_db.prescriptionItems,
        ).filter(
          (f) =>
              f.convertedMedicationId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _prescriptionItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MedicationsTableFilterComposer
    extends Composer<_$AppDatabase, $MedicationsTable> {
  $$MedicationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dciOrGeneric => $composableBuilder(
    column: $table.dciOrGeneric,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dosageText => $composableBuilder(
    column: $table.dosageText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get form => $composableBuilder(
    column: $table.form,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get privateNotification => $composableBuilder(
    column: $table.privateNotification,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PatientProfilesTableFilterComposer get profileId {
    final $$PatientProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.patientProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientProfilesTableFilterComposer(
            $db: $db,
            $table: $db.patientProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PrescriptionsTableFilterComposer get sourcePrescriptionId {
    final $$PrescriptionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourcePrescriptionId,
      referencedTable: $db.prescriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrescriptionsTableFilterComposer(
            $db: $db,
            $table: $db.prescriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> medicationSchedulesRefs(
    Expression<bool> Function($$MedicationSchedulesTableFilterComposer f) f,
  ) {
    final $$MedicationSchedulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicationSchedules,
      getReferencedColumn: (t) => t.medicationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationSchedulesTableFilterComposer(
            $db: $db,
            $table: $db.medicationSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> intakeLogsRefs(
    Expression<bool> Function($$IntakeLogsTableFilterComposer f) f,
  ) {
    final $$IntakeLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.intakeLogs,
      getReferencedColumn: (t) => t.medicationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakeLogsTableFilterComposer(
            $db: $db,
            $table: $db.intakeLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> prescriptionItemsRefs(
    Expression<bool> Function($$PrescriptionItemsTableFilterComposer f) f,
  ) {
    final $$PrescriptionItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prescriptionItems,
      getReferencedColumn: (t) => t.convertedMedicationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrescriptionItemsTableFilterComposer(
            $db: $db,
            $table: $db.prescriptionItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MedicationsTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicationsTable> {
  $$MedicationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dciOrGeneric => $composableBuilder(
    column: $table.dciOrGeneric,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dosageText => $composableBuilder(
    column: $table.dosageText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get form => $composableBuilder(
    column: $table.form,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get privateNotification => $composableBuilder(
    column: $table.privateNotification,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PatientProfilesTableOrderingComposer get profileId {
    final $$PatientProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.patientProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.patientProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PrescriptionsTableOrderingComposer get sourcePrescriptionId {
    final $$PrescriptionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourcePrescriptionId,
      referencedTable: $db.prescriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrescriptionsTableOrderingComposer(
            $db: $db,
            $table: $db.prescriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicationsTable> {
  $$MedicationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get dciOrGeneric => $composableBuilder(
    column: $table.dciOrGeneric,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dosageText => $composableBuilder(
    column: $table.dosageText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get form =>
      $composableBuilder(column: $table.form, builder: (column) => column);

  GeneratedColumn<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<bool> get privateNotification => $composableBuilder(
    column: $table.privateNotification,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$PatientProfilesTableAnnotationComposer get profileId {
    final $$PatientProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.patientProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.patientProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PrescriptionsTableAnnotationComposer get sourcePrescriptionId {
    final $$PrescriptionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourcePrescriptionId,
      referencedTable: $db.prescriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrescriptionsTableAnnotationComposer(
            $db: $db,
            $table: $db.prescriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> medicationSchedulesRefs<T extends Object>(
    Expression<T> Function($$MedicationSchedulesTableAnnotationComposer a) f,
  ) {
    final $$MedicationSchedulesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.medicationSchedules,
          getReferencedColumn: (t) => t.medicationId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicationSchedulesTableAnnotationComposer(
                $db: $db,
                $table: $db.medicationSchedules,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> intakeLogsRefs<T extends Object>(
    Expression<T> Function($$IntakeLogsTableAnnotationComposer a) f,
  ) {
    final $$IntakeLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.intakeLogs,
      getReferencedColumn: (t) => t.medicationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakeLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.intakeLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> prescriptionItemsRefs<T extends Object>(
    Expression<T> Function($$PrescriptionItemsTableAnnotationComposer a) f,
  ) {
    final $$PrescriptionItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.prescriptionItems,
          getReferencedColumn: (t) => t.convertedMedicationId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PrescriptionItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.prescriptionItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$MedicationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicationsTable,
          Medication,
          $$MedicationsTableFilterComposer,
          $$MedicationsTableOrderingComposer,
          $$MedicationsTableAnnotationComposer,
          $$MedicationsTableCreateCompanionBuilder,
          $$MedicationsTableUpdateCompanionBuilder,
          (Medication, $$MedicationsTableReferences),
          Medication,
          PrefetchHooks Function({
            bool profileId,
            bool sourcePrescriptionId,
            bool medicationSchedulesRefs,
            bool intakeLogsRefs,
            bool prescriptionItemsRefs,
          })
        > {
  $$MedicationsTableTableManager(_$AppDatabase db, $MedicationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String?> sourcePrescriptionId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> dciOrGeneric = const Value.absent(),
                Value<String> dosageText = const Value.absent(),
                Value<String> form = const Value.absent(),
                Value<String?> instructions = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> privateNotification = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicationsCompanion(
                id: id,
                profileId: profileId,
                sourcePrescriptionId: sourcePrescriptionId,
                name: name,
                dciOrGeneric: dciOrGeneric,
                dosageText: dosageText,
                form: form,
                instructions: instructions,
                startDate: startDate,
                endDate: endDate,
                isActive: isActive,
                privateNotification: privateNotification,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                Value<String?> sourcePrescriptionId = const Value.absent(),
                required String name,
                Value<String?> dciOrGeneric = const Value.absent(),
                required String dosageText,
                Value<String> form = const Value.absent(),
                Value<String?> instructions = const Value.absent(),
                required DateTime startDate,
                Value<DateTime?> endDate = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> privateNotification = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicationsCompanion.insert(
                id: id,
                profileId: profileId,
                sourcePrescriptionId: sourcePrescriptionId,
                name: name,
                dciOrGeneric: dciOrGeneric,
                dosageText: dosageText,
                form: form,
                instructions: instructions,
                startDate: startDate,
                endDate: endDate,
                isActive: isActive,
                privateNotification: privateNotification,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MedicationsTable, Medication>(table),
                  $$MedicationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                profileId = false,
                sourcePrescriptionId = false,
                medicationSchedulesRefs = false,
                intakeLogsRefs = false,
                prescriptionItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (medicationSchedulesRefs) db.medicationSchedules,
                    if (intakeLogsRefs) db.intakeLogs,
                    if (prescriptionItemsRefs) db.prescriptionItems,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (profileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable: $$MedicationsTableReferences
                                ._profileIdTable(db),
                            referencedColumn: $$MedicationsTableReferences
                                ._profileIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (sourcePrescriptionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sourcePrescriptionId,
                            referencedTable: $$MedicationsTableReferences
                                ._sourcePrescriptionIdTable(db),
                            referencedColumn: $$MedicationsTableReferences
                                ._sourcePrescriptionIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (medicationSchedulesRefs)
                        await $_getPrefetchedDataByColumns<
                          Medication,
                          $MedicationsTable,
                          MedicationSchedule,
                          $MedicationSchedulesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MedicationsTableReferences
                              ._medicationSchedulesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MedicationsTableReferences(
                                db,
                                table,
                                p0,
                              ).medicationSchedulesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'medication_id',
                          typedResults: items,
                        ),
                      if (intakeLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          Medication,
                          $MedicationsTable,
                          IntakeLog,
                          $IntakeLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MedicationsTableReferences
                              ._intakeLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MedicationsTableReferences(
                                db,
                                table,
                                p0,
                              ).intakeLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'medication_id',
                          typedResults: items,
                        ),
                      if (prescriptionItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Medication,
                          $MedicationsTable,
                          PrescriptionItem,
                          $PrescriptionItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MedicationsTableReferences
                              ._prescriptionItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MedicationsTableReferences(
                                db,
                                table,
                                p0,
                              ).prescriptionItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'converted_medication_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MedicationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicationsTable,
      Medication,
      $$MedicationsTableFilterComposer,
      $$MedicationsTableOrderingComposer,
      $$MedicationsTableAnnotationComposer,
      $$MedicationsTableCreateCompanionBuilder,
      $$MedicationsTableUpdateCompanionBuilder,
      (Medication, $$MedicationsTableReferences),
      Medication,
      PrefetchHooks Function({
        bool profileId,
        bool sourcePrescriptionId,
        bool medicationSchedulesRefs,
        bool intakeLogsRefs,
        bool prescriptionItemsRefs,
      })
    >;
typedef $$MedicationSchedulesTableCreateCompanionBuilder =
    MedicationSchedulesCompanion Function({
      required String id,
      required String medicationId,
      required int timeOfDayMinutes,
      Value<String> recurrenceType,
      Value<int?> weekdaysMask,
      Value<int?> intervalDays,
      Value<String> doseQuantityText,
      Value<bool> isEnabled,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$MedicationSchedulesTableUpdateCompanionBuilder =
    MedicationSchedulesCompanion Function({
      Value<String> id,
      Value<String> medicationId,
      Value<int> timeOfDayMinutes,
      Value<String> recurrenceType,
      Value<int?> weekdaysMask,
      Value<int?> intervalDays,
      Value<String> doseQuantityText,
      Value<bool> isEnabled,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$MedicationSchedulesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MedicationSchedulesTable,
          MedicationSchedule
        > {
  $$MedicationSchedulesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MedicationsTable _medicationIdTable(_$AppDatabase db) => db
      .medications
      .createAlias('medication_schedules__medication_id__medications__id');

  $$MedicationsTableProcessedTableManager get medicationId {
    final $_column = $_itemColumn<String>('medication_id')!;

    final manager = $$MedicationsTableTableManager(
      $_db,
      $_db.medications,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_medicationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$IntakeLogsTable, List<IntakeLog>>
  _intakeLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.intakeLogs,
    aliasName: 'medication_schedules__id__intake_logs__schedule_id',
  );

  $$IntakeLogsTableProcessedTableManager get intakeLogsRefs {
    final manager = $$IntakeLogsTableTableManager(
      $_db,
      $_db.intakeLogs,
    ).filter((f) => f.scheduleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_intakeLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MedicationSchedulesTableFilterComposer
    extends Composer<_$AppDatabase, $MedicationSchedulesTable> {
  $$MedicationSchedulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timeOfDayMinutes => $composableBuilder(
    column: $table.timeOfDayMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recurrenceType => $composableBuilder(
    column: $table.recurrenceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get doseQuantityText => $composableBuilder(
    column: $table.doseQuantityText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MedicationsTableFilterComposer get medicationId {
    final $$MedicationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicationId,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableFilterComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> intakeLogsRefs(
    Expression<bool> Function($$IntakeLogsTableFilterComposer f) f,
  ) {
    final $$IntakeLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.intakeLogs,
      getReferencedColumn: (t) => t.scheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakeLogsTableFilterComposer(
            $db: $db,
            $table: $db.intakeLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MedicationSchedulesTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicationSchedulesTable> {
  $$MedicationSchedulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timeOfDayMinutes => $composableBuilder(
    column: $table.timeOfDayMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recurrenceType => $composableBuilder(
    column: $table.recurrenceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doseQuantityText => $composableBuilder(
    column: $table.doseQuantityText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MedicationsTableOrderingComposer get medicationId {
    final $$MedicationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicationId,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableOrderingComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicationSchedulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicationSchedulesTable> {
  $$MedicationSchedulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get timeOfDayMinutes => $composableBuilder(
    column: $table.timeOfDayMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recurrenceType => $composableBuilder(
    column: $table.recurrenceType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get doseQuantityText => $composableBuilder(
    column: $table.doseQuantityText,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$MedicationsTableAnnotationComposer get medicationId {
    final $$MedicationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicationId,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableAnnotationComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> intakeLogsRefs<T extends Object>(
    Expression<T> Function($$IntakeLogsTableAnnotationComposer a) f,
  ) {
    final $$IntakeLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.intakeLogs,
      getReferencedColumn: (t) => t.scheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntakeLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.intakeLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MedicationSchedulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicationSchedulesTable,
          MedicationSchedule,
          $$MedicationSchedulesTableFilterComposer,
          $$MedicationSchedulesTableOrderingComposer,
          $$MedicationSchedulesTableAnnotationComposer,
          $$MedicationSchedulesTableCreateCompanionBuilder,
          $$MedicationSchedulesTableUpdateCompanionBuilder,
          (MedicationSchedule, $$MedicationSchedulesTableReferences),
          MedicationSchedule,
          PrefetchHooks Function({bool medicationId, bool intakeLogsRefs})
        > {
  $$MedicationSchedulesTableTableManager(
    _$AppDatabase db,
    $MedicationSchedulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicationSchedulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicationSchedulesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MedicationSchedulesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> medicationId = const Value.absent(),
                Value<int> timeOfDayMinutes = const Value.absent(),
                Value<String> recurrenceType = const Value.absent(),
                Value<int?> weekdaysMask = const Value.absent(),
                Value<int?> intervalDays = const Value.absent(),
                Value<String> doseQuantityText = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicationSchedulesCompanion(
                id: id,
                medicationId: medicationId,
                timeOfDayMinutes: timeOfDayMinutes,
                recurrenceType: recurrenceType,
                weekdaysMask: weekdaysMask,
                intervalDays: intervalDays,
                doseQuantityText: doseQuantityText,
                isEnabled: isEnabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String medicationId,
                required int timeOfDayMinutes,
                Value<String> recurrenceType = const Value.absent(),
                Value<int?> weekdaysMask = const Value.absent(),
                Value<int?> intervalDays = const Value.absent(),
                Value<String> doseQuantityText = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => MedicationSchedulesCompanion.insert(
                id: id,
                medicationId: medicationId,
                timeOfDayMinutes: timeOfDayMinutes,
                recurrenceType: recurrenceType,
                weekdaysMask: weekdaysMask,
                intervalDays: intervalDays,
                doseQuantityText: doseQuantityText,
                isEnabled: isEnabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MedicationSchedulesTable, MedicationSchedule>(
                    table,
                  ),
                  $$MedicationSchedulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({medicationId = false, intakeLogsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (intakeLogsRefs) db.intakeLogs],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (medicationId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.medicationId,
                            referencedTable:
                                $$MedicationSchedulesTableReferences
                                    ._medicationIdTable(db),
                            referencedColumn:
                                $$MedicationSchedulesTableReferences
                                    ._medicationIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (intakeLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          MedicationSchedule,
                          $MedicationSchedulesTable,
                          IntakeLog,
                          $IntakeLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MedicationSchedulesTableReferences
                              ._intakeLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MedicationSchedulesTableReferences(
                                db,
                                table,
                                p0,
                              ).intakeLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'schedule_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MedicationSchedulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicationSchedulesTable,
      MedicationSchedule,
      $$MedicationSchedulesTableFilterComposer,
      $$MedicationSchedulesTableOrderingComposer,
      $$MedicationSchedulesTableAnnotationComposer,
      $$MedicationSchedulesTableCreateCompanionBuilder,
      $$MedicationSchedulesTableUpdateCompanionBuilder,
      (MedicationSchedule, $$MedicationSchedulesTableReferences),
      MedicationSchedule,
      PrefetchHooks Function({bool medicationId, bool intakeLogsRefs})
    >;
typedef $$IntakeLogsTableCreateCompanionBuilder = IntakeLogsCompanion Function({
  required String id,
  required String scheduleId,
  required String medicationId,
  required String profileId,
  required DateTime scheduledAt,
  Value<String> timezoneId,
  required String status,
  Value<DateTime?> actionAt,
  Value<DateTime?> snoozedUntil,
  Value<String?> note,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$IntakeLogsTableUpdateCompanionBuilder = IntakeLogsCompanion Function({
  Value<String> id,
  Value<String> scheduleId,
  Value<String> medicationId,
  Value<String> profileId,
  Value<DateTime> scheduledAt,
  Value<String> timezoneId,
  Value<String> status,
  Value<DateTime?> actionAt,
  Value<DateTime?> snoozedUntil,
  Value<String?> note,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$IntakeLogsTableReferences
    extends BaseReferences<_$AppDatabase, $IntakeLogsTable, IntakeLog> {
  $$IntakeLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MedicationSchedulesTable _scheduleIdTable(_$AppDatabase db) => db
      .medicationSchedules
      .createAlias('intake_logs__schedule_id__medication_schedules__id');

  $$MedicationSchedulesTableProcessedTableManager get scheduleId {
    final $_column = $_itemColumn<String>('schedule_id')!;

    final manager = $$MedicationSchedulesTableTableManager(
      $_db,
      $_db.medicationSchedules,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_scheduleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MedicationsTable _medicationIdTable(_$AppDatabase db) =>
      db.medications.createAlias('intake_logs__medication_id__medications__id');

  $$MedicationsTableProcessedTableManager get medicationId {
    final $_column = $_itemColumn<String>('medication_id')!;

    final manager = $$MedicationsTableTableManager(
      $_db,
      $_db.medications,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_medicationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PatientProfilesTable _profileIdTable(_$AppDatabase db) => db
      .patientProfiles
      .createAlias('intake_logs__profile_id__patient_profiles__id');

  $$PatientProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$PatientProfilesTableTableManager(
      $_db,
      $_db.patientProfiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$IntakeLogsTableFilterComposer
    extends Composer<_$AppDatabase, $IntakeLogsTable> {
  $$IntakeLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actionAt => $composableBuilder(
    column: $table.actionAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get snoozedUntil => $composableBuilder(
    column: $table.snoozedUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MedicationSchedulesTableFilterComposer get scheduleId {
    final $$MedicationSchedulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.medicationSchedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationSchedulesTableFilterComposer(
            $db: $db,
            $table: $db.medicationSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicationsTableFilterComposer get medicationId {
    final $$MedicationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicationId,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableFilterComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PatientProfilesTableFilterComposer get profileId {
    final $$PatientProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.patientProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientProfilesTableFilterComposer(
            $db: $db,
            $table: $db.patientProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IntakeLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $IntakeLogsTable> {
  $$IntakeLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actionAt => $composableBuilder(
    column: $table.actionAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get snoozedUntil => $composableBuilder(
    column: $table.snoozedUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MedicationSchedulesTableOrderingComposer get scheduleId {
    final $$MedicationSchedulesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.scheduleId,
          referencedTable: $db.medicationSchedules,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicationSchedulesTableOrderingComposer(
                $db: $db,
                $table: $db.medicationSchedules,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$MedicationsTableOrderingComposer get medicationId {
    final $$MedicationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicationId,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableOrderingComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PatientProfilesTableOrderingComposer get profileId {
    final $$PatientProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.patientProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.patientProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IntakeLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $IntakeLogsTable> {
  $$IntakeLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get actionAt =>
      $composableBuilder(column: $table.actionAt, builder: (column) => column);

  GeneratedColumn<DateTime> get snoozedUntil => $composableBuilder(
    column: $table.snoozedUntil,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$MedicationSchedulesTableAnnotationComposer get scheduleId {
    final $$MedicationSchedulesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.scheduleId,
          referencedTable: $db.medicationSchedules,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicationSchedulesTableAnnotationComposer(
                $db: $db,
                $table: $db.medicationSchedules,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$MedicationsTableAnnotationComposer get medicationId {
    final $$MedicationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicationId,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableAnnotationComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PatientProfilesTableAnnotationComposer get profileId {
    final $$PatientProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.patientProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.patientProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IntakeLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IntakeLogsTable,
          IntakeLog,
          $$IntakeLogsTableFilterComposer,
          $$IntakeLogsTableOrderingComposer,
          $$IntakeLogsTableAnnotationComposer,
          $$IntakeLogsTableCreateCompanionBuilder,
          $$IntakeLogsTableUpdateCompanionBuilder,
          (IntakeLog, $$IntakeLogsTableReferences),
          IntakeLog,
          PrefetchHooks Function({
            bool scheduleId,
            bool medicationId,
            bool profileId,
          })
        > {
  $$IntakeLogsTableTableManager(_$AppDatabase db, $IntakeLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IntakeLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IntakeLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IntakeLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> scheduleId = const Value.absent(),
                Value<String> medicationId = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<DateTime> scheduledAt = const Value.absent(),
                Value<String> timezoneId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> actionAt = const Value.absent(),
                Value<DateTime?> snoozedUntil = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IntakeLogsCompanion(
                id: id,
                scheduleId: scheduleId,
                medicationId: medicationId,
                profileId: profileId,
                scheduledAt: scheduledAt,
                timezoneId: timezoneId,
                status: status,
                actionAt: actionAt,
                snoozedUntil: snoozedUntil,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String scheduleId,
                required String medicationId,
                required String profileId,
                required DateTime scheduledAt,
                Value<String> timezoneId = const Value.absent(),
                required String status,
                Value<DateTime?> actionAt = const Value.absent(),
                Value<DateTime?> snoozedUntil = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => IntakeLogsCompanion.insert(
                id: id,
                scheduleId: scheduleId,
                medicationId: medicationId,
                profileId: profileId,
                scheduledAt: scheduledAt,
                timezoneId: timezoneId,
                status: status,
                actionAt: actionAt,
                snoozedUntil: snoozedUntil,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IntakeLogsTable, IntakeLog>(table),
                  $$IntakeLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({scheduleId = false, medicationId = false, profileId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (scheduleId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.scheduleId,
                            referencedTable: $$IntakeLogsTableReferences
                                ._scheduleIdTable(db),
                            referencedColumn: $$IntakeLogsTableReferences
                                ._scheduleIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (medicationId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.medicationId,
                            referencedTable: $$IntakeLogsTableReferences
                                ._medicationIdTable(db),
                            referencedColumn: $$IntakeLogsTableReferences
                                ._medicationIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (profileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable: $$IntakeLogsTableReferences
                                ._profileIdTable(db),
                            referencedColumn: $$IntakeLogsTableReferences
                                ._profileIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$IntakeLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IntakeLogsTable,
      IntakeLog,
      $$IntakeLogsTableFilterComposer,
      $$IntakeLogsTableOrderingComposer,
      $$IntakeLogsTableAnnotationComposer,
      $$IntakeLogsTableCreateCompanionBuilder,
      $$IntakeLogsTableUpdateCompanionBuilder,
      (IntakeLog, $$IntakeLogsTableReferences),
      IntakeLog,
      PrefetchHooks Function({
        bool scheduleId,
        bool medicationId,
        bool profileId,
      })
    >;
typedef $$PrescriptionItemsTableCreateCompanionBuilder =
    PrescriptionItemsCompanion Function({
      required String id,
      required String prescriptionId,
      Value<String?> extractedName,
      Value<String?> extractedDosage,
      Value<String?> extractedFrequency,
      Value<String?> extractedDuration,
      Value<String?> extractedInstructions,
      Value<String?> suggestedTimesJson,
      Value<String> needsVerificationJson,
      Value<String?> pedagogicalExplanation,
      Value<String?> validatedName,
      Value<String?> validatedDosage,
      Value<String?> validatedFrequency,
      Value<bool> isUserValidated,
      Value<String?> convertedMedicationId,
      Value<int> rowid,
    });
typedef $$PrescriptionItemsTableUpdateCompanionBuilder =
    PrescriptionItemsCompanion Function({
      Value<String> id,
      Value<String> prescriptionId,
      Value<String?> extractedName,
      Value<String?> extractedDosage,
      Value<String?> extractedFrequency,
      Value<String?> extractedDuration,
      Value<String?> extractedInstructions,
      Value<String?> suggestedTimesJson,
      Value<String> needsVerificationJson,
      Value<String?> pedagogicalExplanation,
      Value<String?> validatedName,
      Value<String?> validatedDosage,
      Value<String?> validatedFrequency,
      Value<bool> isUserValidated,
      Value<String?> convertedMedicationId,
      Value<int> rowid,
    });

final class $$PrescriptionItemsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PrescriptionItemsTable,
          PrescriptionItem
        > {
  $$PrescriptionItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PrescriptionsTable _prescriptionIdTable(_$AppDatabase db) => db
      .prescriptions
      .createAlias('prescription_items__prescription_id__prescriptions__id');

  $$PrescriptionsTableProcessedTableManager get prescriptionId {
    final $_column = $_itemColumn<String>('prescription_id')!;

    final manager = $$PrescriptionsTableTableManager(
      $_db,
      $_db.prescriptions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_prescriptionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MedicationsTable _convertedMedicationIdTable(_$AppDatabase db) =>
      db.medications.createAlias(
        'prescription_items__converted_medication_id__medications__id',
      );

  $$MedicationsTableProcessedTableManager? get convertedMedicationId {
    final $_column = $_itemColumn<String>('converted_medication_id');
    if ($_column == null) return null;
    final manager = $$MedicationsTableTableManager(
      $_db,
      $_db.medications,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _convertedMedicationIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PrescriptionItemsTableFilterComposer
    extends Composer<_$AppDatabase, $PrescriptionItemsTable> {
  $$PrescriptionItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extractedName => $composableBuilder(
    column: $table.extractedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extractedDosage => $composableBuilder(
    column: $table.extractedDosage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extractedFrequency => $composableBuilder(
    column: $table.extractedFrequency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extractedDuration => $composableBuilder(
    column: $table.extractedDuration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extractedInstructions => $composableBuilder(
    column: $table.extractedInstructions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get suggestedTimesJson => $composableBuilder(
    column: $table.suggestedTimesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get needsVerificationJson => $composableBuilder(
    column: $table.needsVerificationJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pedagogicalExplanation => $composableBuilder(
    column: $table.pedagogicalExplanation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get validatedName => $composableBuilder(
    column: $table.validatedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get validatedDosage => $composableBuilder(
    column: $table.validatedDosage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get validatedFrequency => $composableBuilder(
    column: $table.validatedFrequency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isUserValidated => $composableBuilder(
    column: $table.isUserValidated,
    builder: (column) => ColumnFilters(column),
  );

  $$PrescriptionsTableFilterComposer get prescriptionId {
    final $$PrescriptionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.prescriptionId,
      referencedTable: $db.prescriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrescriptionsTableFilterComposer(
            $db: $db,
            $table: $db.prescriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicationsTableFilterComposer get convertedMedicationId {
    final $$MedicationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.convertedMedicationId,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableFilterComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PrescriptionItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $PrescriptionItemsTable> {
  $$PrescriptionItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extractedName => $composableBuilder(
    column: $table.extractedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extractedDosage => $composableBuilder(
    column: $table.extractedDosage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extractedFrequency => $composableBuilder(
    column: $table.extractedFrequency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extractedDuration => $composableBuilder(
    column: $table.extractedDuration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extractedInstructions => $composableBuilder(
    column: $table.extractedInstructions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get suggestedTimesJson => $composableBuilder(
    column: $table.suggestedTimesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get needsVerificationJson => $composableBuilder(
    column: $table.needsVerificationJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pedagogicalExplanation => $composableBuilder(
    column: $table.pedagogicalExplanation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get validatedName => $composableBuilder(
    column: $table.validatedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get validatedDosage => $composableBuilder(
    column: $table.validatedDosage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get validatedFrequency => $composableBuilder(
    column: $table.validatedFrequency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isUserValidated => $composableBuilder(
    column: $table.isUserValidated,
    builder: (column) => ColumnOrderings(column),
  );

  $$PrescriptionsTableOrderingComposer get prescriptionId {
    final $$PrescriptionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.prescriptionId,
      referencedTable: $db.prescriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrescriptionsTableOrderingComposer(
            $db: $db,
            $table: $db.prescriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicationsTableOrderingComposer get convertedMedicationId {
    final $$MedicationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.convertedMedicationId,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableOrderingComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PrescriptionItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrescriptionItemsTable> {
  $$PrescriptionItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get extractedName => $composableBuilder(
    column: $table.extractedName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get extractedDosage => $composableBuilder(
    column: $table.extractedDosage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get extractedFrequency => $composableBuilder(
    column: $table.extractedFrequency,
    builder: (column) => column,
  );

  GeneratedColumn<String> get extractedDuration => $composableBuilder(
    column: $table.extractedDuration,
    builder: (column) => column,
  );

  GeneratedColumn<String> get extractedInstructions => $composableBuilder(
    column: $table.extractedInstructions,
    builder: (column) => column,
  );

  GeneratedColumn<String> get suggestedTimesJson => $composableBuilder(
    column: $table.suggestedTimesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get needsVerificationJson => $composableBuilder(
    column: $table.needsVerificationJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pedagogicalExplanation => $composableBuilder(
    column: $table.pedagogicalExplanation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get validatedName => $composableBuilder(
    column: $table.validatedName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get validatedDosage => $composableBuilder(
    column: $table.validatedDosage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get validatedFrequency => $composableBuilder(
    column: $table.validatedFrequency,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isUserValidated => $composableBuilder(
    column: $table.isUserValidated,
    builder: (column) => column,
  );

  $$PrescriptionsTableAnnotationComposer get prescriptionId {
    final $$PrescriptionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.prescriptionId,
      referencedTable: $db.prescriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrescriptionsTableAnnotationComposer(
            $db: $db,
            $table: $db.prescriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicationsTableAnnotationComposer get convertedMedicationId {
    final $$MedicationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.convertedMedicationId,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableAnnotationComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PrescriptionItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PrescriptionItemsTable,
          PrescriptionItem,
          $$PrescriptionItemsTableFilterComposer,
          $$PrescriptionItemsTableOrderingComposer,
          $$PrescriptionItemsTableAnnotationComposer,
          $$PrescriptionItemsTableCreateCompanionBuilder,
          $$PrescriptionItemsTableUpdateCompanionBuilder,
          (PrescriptionItem, $$PrescriptionItemsTableReferences),
          PrescriptionItem,
          PrefetchHooks Function({
            bool prescriptionId,
            bool convertedMedicationId,
          })
        > {
  $$PrescriptionItemsTableTableManager(
    _$AppDatabase db,
    $PrescriptionItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrescriptionItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrescriptionItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrescriptionItemsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> prescriptionId = const Value.absent(),
                Value<String?> extractedName = const Value.absent(),
                Value<String?> extractedDosage = const Value.absent(),
                Value<String?> extractedFrequency = const Value.absent(),
                Value<String?> extractedDuration = const Value.absent(),
                Value<String?> extractedInstructions = const Value.absent(),
                Value<String?> suggestedTimesJson = const Value.absent(),
                Value<String> needsVerificationJson = const Value.absent(),
                Value<String?> pedagogicalExplanation = const Value.absent(),
                Value<String?> validatedName = const Value.absent(),
                Value<String?> validatedDosage = const Value.absent(),
                Value<String?> validatedFrequency = const Value.absent(),
                Value<bool> isUserValidated = const Value.absent(),
                Value<String?> convertedMedicationId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrescriptionItemsCompanion(
                id: id,
                prescriptionId: prescriptionId,
                extractedName: extractedName,
                extractedDosage: extractedDosage,
                extractedFrequency: extractedFrequency,
                extractedDuration: extractedDuration,
                extractedInstructions: extractedInstructions,
                suggestedTimesJson: suggestedTimesJson,
                needsVerificationJson: needsVerificationJson,
                pedagogicalExplanation: pedagogicalExplanation,
                validatedName: validatedName,
                validatedDosage: validatedDosage,
                validatedFrequency: validatedFrequency,
                isUserValidated: isUserValidated,
                convertedMedicationId: convertedMedicationId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String prescriptionId,
                Value<String?> extractedName = const Value.absent(),
                Value<String?> extractedDosage = const Value.absent(),
                Value<String?> extractedFrequency = const Value.absent(),
                Value<String?> extractedDuration = const Value.absent(),
                Value<String?> extractedInstructions = const Value.absent(),
                Value<String?> suggestedTimesJson = const Value.absent(),
                Value<String> needsVerificationJson = const Value.absent(),
                Value<String?> pedagogicalExplanation = const Value.absent(),
                Value<String?> validatedName = const Value.absent(),
                Value<String?> validatedDosage = const Value.absent(),
                Value<String?> validatedFrequency = const Value.absent(),
                Value<bool> isUserValidated = const Value.absent(),
                Value<String?> convertedMedicationId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrescriptionItemsCompanion.insert(
                id: id,
                prescriptionId: prescriptionId,
                extractedName: extractedName,
                extractedDosage: extractedDosage,
                extractedFrequency: extractedFrequency,
                extractedDuration: extractedDuration,
                extractedInstructions: extractedInstructions,
                suggestedTimesJson: suggestedTimesJson,
                needsVerificationJson: needsVerificationJson,
                pedagogicalExplanation: pedagogicalExplanation,
                validatedName: validatedName,
                validatedDosage: validatedDosage,
                validatedFrequency: validatedFrequency,
                isUserValidated: isUserValidated,
                convertedMedicationId: convertedMedicationId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrescriptionItemsTable, PrescriptionItem>(table),
                  $$PrescriptionItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({prescriptionId = false, convertedMedicationId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (prescriptionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.prescriptionId,
                            referencedTable: $$PrescriptionItemsTableReferences
                                ._prescriptionIdTable(db),
                            referencedColumn: $$PrescriptionItemsTableReferences
                                ._prescriptionIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (convertedMedicationId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.convertedMedicationId,
                            referencedTable: $$PrescriptionItemsTableReferences
                                ._convertedMedicationIdTable(db),
                            referencedColumn: $$PrescriptionItemsTableReferences
                                ._convertedMedicationIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$PrescriptionItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PrescriptionItemsTable,
      PrescriptionItem,
      $$PrescriptionItemsTableFilterComposer,
      $$PrescriptionItemsTableOrderingComposer,
      $$PrescriptionItemsTableAnnotationComposer,
      $$PrescriptionItemsTableCreateCompanionBuilder,
      $$PrescriptionItemsTableUpdateCompanionBuilder,
      (PrescriptionItem, $$PrescriptionItemsTableReferences),
      PrescriptionItem,
      PrefetchHooks Function({bool prescriptionId, bool convertedMedicationId})
    >;
typedef $$HealthMeasurementsTableCreateCompanionBuilder =
    HealthMeasurementsCompanion Function({
      required String id,
      required String profileId,
      required String type,
      required DateTime measuredAt,
      Value<int?> systolicMmhg,
      Value<int?> diastolicMmhg,
      Value<int?> pulseBpm,
      Value<double?> glucoseMgDl,
      Value<String?> glucoseInputUnit,
      Value<String?> glucoseContext,
      Value<String?> symptomCode,
      Value<String?> symptomLabel,
      Value<int?> symptomSeverity,
      Value<String?> note,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$HealthMeasurementsTableUpdateCompanionBuilder =
    HealthMeasurementsCompanion Function({
      Value<String> id,
      Value<String> profileId,
      Value<String> type,
      Value<DateTime> measuredAt,
      Value<int?> systolicMmhg,
      Value<int?> diastolicMmhg,
      Value<int?> pulseBpm,
      Value<double?> glucoseMgDl,
      Value<String?> glucoseInputUnit,
      Value<String?> glucoseContext,
      Value<String?> symptomCode,
      Value<String?> symptomLabel,
      Value<int?> symptomSeverity,
      Value<String?> note,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

final class $$HealthMeasurementsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $HealthMeasurementsTable,
          HealthMeasurement
        > {
  $$HealthMeasurementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PatientProfilesTable _profileIdTable(_$AppDatabase db) => db
      .patientProfiles
      .createAlias('health_measurements__profile_id__patient_profiles__id');

  $$PatientProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$PatientProfilesTableTableManager(
      $_db,
      $_db.patientProfiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HealthMeasurementsTableFilterComposer
    extends Composer<_$AppDatabase, $HealthMeasurementsTable> {
  $$HealthMeasurementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get measuredAt => $composableBuilder(
    column: $table.measuredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get systolicMmhg => $composableBuilder(
    column: $table.systolicMmhg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diastolicMmhg => $composableBuilder(
    column: $table.diastolicMmhg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pulseBpm => $composableBuilder(
    column: $table.pulseBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get glucoseMgDl => $composableBuilder(
    column: $table.glucoseMgDl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get glucoseInputUnit => $composableBuilder(
    column: $table.glucoseInputUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get glucoseContext => $composableBuilder(
    column: $table.glucoseContext,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get symptomCode => $composableBuilder(
    column: $table.symptomCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get symptomLabel => $composableBuilder(
    column: $table.symptomLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get symptomSeverity => $composableBuilder(
    column: $table.symptomSeverity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PatientProfilesTableFilterComposer get profileId {
    final $$PatientProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.patientProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientProfilesTableFilterComposer(
            $db: $db,
            $table: $db.patientProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HealthMeasurementsTableOrderingComposer
    extends Composer<_$AppDatabase, $HealthMeasurementsTable> {
  $$HealthMeasurementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get measuredAt => $composableBuilder(
    column: $table.measuredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get systolicMmhg => $composableBuilder(
    column: $table.systolicMmhg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diastolicMmhg => $composableBuilder(
    column: $table.diastolicMmhg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pulseBpm => $composableBuilder(
    column: $table.pulseBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get glucoseMgDl => $composableBuilder(
    column: $table.glucoseMgDl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get glucoseInputUnit => $composableBuilder(
    column: $table.glucoseInputUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get glucoseContext => $composableBuilder(
    column: $table.glucoseContext,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get symptomCode => $composableBuilder(
    column: $table.symptomCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get symptomLabel => $composableBuilder(
    column: $table.symptomLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get symptomSeverity => $composableBuilder(
    column: $table.symptomSeverity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PatientProfilesTableOrderingComposer get profileId {
    final $$PatientProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.patientProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.patientProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HealthMeasurementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HealthMeasurementsTable> {
  $$HealthMeasurementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<DateTime> get measuredAt => $composableBuilder(
    column: $table.measuredAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get systolicMmhg => $composableBuilder(
    column: $table.systolicMmhg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get diastolicMmhg => $composableBuilder(
    column: $table.diastolicMmhg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pulseBpm =>
      $composableBuilder(column: $table.pulseBpm, builder: (column) => column);

  GeneratedColumn<double> get glucoseMgDl => $composableBuilder(
    column: $table.glucoseMgDl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get glucoseInputUnit => $composableBuilder(
    column: $table.glucoseInputUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get glucoseContext => $composableBuilder(
    column: $table.glucoseContext,
    builder: (column) => column,
  );

  GeneratedColumn<String> get symptomCode => $composableBuilder(
    column: $table.symptomCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get symptomLabel => $composableBuilder(
    column: $table.symptomLabel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get symptomSeverity => $composableBuilder(
    column: $table.symptomSeverity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$PatientProfilesTableAnnotationComposer get profileId {
    final $$PatientProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.patientProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.patientProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HealthMeasurementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HealthMeasurementsTable,
          HealthMeasurement,
          $$HealthMeasurementsTableFilterComposer,
          $$HealthMeasurementsTableOrderingComposer,
          $$HealthMeasurementsTableAnnotationComposer,
          $$HealthMeasurementsTableCreateCompanionBuilder,
          $$HealthMeasurementsTableUpdateCompanionBuilder,
          (HealthMeasurement, $$HealthMeasurementsTableReferences),
          HealthMeasurement,
          PrefetchHooks Function({bool profileId})
        > {
  $$HealthMeasurementsTableTableManager(
    _$AppDatabase db,
    $HealthMeasurementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthMeasurementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthMeasurementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HealthMeasurementsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<DateTime> measuredAt = const Value.absent(),
                Value<int?> systolicMmhg = const Value.absent(),
                Value<int?> diastolicMmhg = const Value.absent(),
                Value<int?> pulseBpm = const Value.absent(),
                Value<double?> glucoseMgDl = const Value.absent(),
                Value<String?> glucoseInputUnit = const Value.absent(),
                Value<String?> glucoseContext = const Value.absent(),
                Value<String?> symptomCode = const Value.absent(),
                Value<String?> symptomLabel = const Value.absent(),
                Value<int?> symptomSeverity = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthMeasurementsCompanion(
                id: id,
                profileId: profileId,
                type: type,
                measuredAt: measuredAt,
                systolicMmhg: systolicMmhg,
                diastolicMmhg: diastolicMmhg,
                pulseBpm: pulseBpm,
                glucoseMgDl: glucoseMgDl,
                glucoseInputUnit: glucoseInputUnit,
                glucoseContext: glucoseContext,
                symptomCode: symptomCode,
                symptomLabel: symptomLabel,
                symptomSeverity: symptomSeverity,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                required String type,
                required DateTime measuredAt,
                Value<int?> systolicMmhg = const Value.absent(),
                Value<int?> diastolicMmhg = const Value.absent(),
                Value<int?> pulseBpm = const Value.absent(),
                Value<double?> glucoseMgDl = const Value.absent(),
                Value<String?> glucoseInputUnit = const Value.absent(),
                Value<String?> glucoseContext = const Value.absent(),
                Value<String?> symptomCode = const Value.absent(),
                Value<String?> symptomLabel = const Value.absent(),
                Value<int?> symptomSeverity = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthMeasurementsCompanion.insert(
                id: id,
                profileId: profileId,
                type: type,
                measuredAt: measuredAt,
                systolicMmhg: systolicMmhg,
                diastolicMmhg: diastolicMmhg,
                pulseBpm: pulseBpm,
                glucoseMgDl: glucoseMgDl,
                glucoseInputUnit: glucoseInputUnit,
                glucoseContext: glucoseContext,
                symptomCode: symptomCode,
                symptomLabel: symptomLabel,
                symptomSeverity: symptomSeverity,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HealthMeasurementsTable, HealthMeasurement>(
                    table,
                  ),
                  $$HealthMeasurementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$HealthMeasurementsTableReferences
                            ._profileIdTable(db),
                        referencedColumn: $$HealthMeasurementsTableReferences
                            ._profileIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$HealthMeasurementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HealthMeasurementsTable,
      HealthMeasurement,
      $$HealthMeasurementsTableFilterComposer,
      $$HealthMeasurementsTableOrderingComposer,
      $$HealthMeasurementsTableAnnotationComposer,
      $$HealthMeasurementsTableCreateCompanionBuilder,
      $$HealthMeasurementsTableUpdateCompanionBuilder,
      (HealthMeasurement, $$HealthMeasurementsTableReferences),
      HealthMeasurement,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$MedicalReferencesTableCreateCompanionBuilder =
    MedicalReferencesCompanion Function({
      required String id,
      required String category,
      required String topicCode,
      Value<String> locale,
      required String title,
      required String summary,
      required String sourceName,
      required String sourceUrl,
      required String sourceDate,
      required String contentVersion,
      Value<int> rowid,
    });
typedef $$MedicalReferencesTableUpdateCompanionBuilder =
    MedicalReferencesCompanion Function({
      Value<String> id,
      Value<String> category,
      Value<String> topicCode,
      Value<String> locale,
      Value<String> title,
      Value<String> summary,
      Value<String> sourceName,
      Value<String> sourceUrl,
      Value<String> sourceDate,
      Value<String> contentVersion,
      Value<int> rowid,
    });

class $$MedicalReferencesTableFilterComposer
    extends Composer<_$AppDatabase, $MedicalReferencesTable> {
  $$MedicalReferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topicCode => $composableBuilder(
    column: $table.topicCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceDate => $composableBuilder(
    column: $table.sourceDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentVersion => $composableBuilder(
    column: $table.contentVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MedicalReferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicalReferencesTable> {
  $$MedicalReferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topicCode => $composableBuilder(
    column: $table.topicCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceDate => $composableBuilder(
    column: $table.sourceDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentVersion => $composableBuilder(
    column: $table.contentVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MedicalReferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicalReferencesTable> {
  $$MedicalReferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get topicCode =>
      $composableBuilder(column: $table.topicCode, builder: (column) => column);

  GeneratedColumn<String> get locale =>
      $composableBuilder(column: $table.locale, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<String> get sourceDate => $composableBuilder(
    column: $table.sourceDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentVersion => $composableBuilder(
    column: $table.contentVersion,
    builder: (column) => column,
  );
}

class $$MedicalReferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicalReferencesTable,
          MedicalReference,
          $$MedicalReferencesTableFilterComposer,
          $$MedicalReferencesTableOrderingComposer,
          $$MedicalReferencesTableAnnotationComposer,
          $$MedicalReferencesTableCreateCompanionBuilder,
          $$MedicalReferencesTableUpdateCompanionBuilder,
          (
            MedicalReference,
            BaseReferences<
              _$AppDatabase,
              $MedicalReferencesTable,
              MedicalReference
            >,
          ),
          MedicalReference,
          PrefetchHooks Function()
        > {
  $$MedicalReferencesTableTableManager(
    _$AppDatabase db,
    $MedicalReferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicalReferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicalReferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicalReferencesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> topicCode = const Value.absent(),
                Value<String> locale = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> sourceName = const Value.absent(),
                Value<String> sourceUrl = const Value.absent(),
                Value<String> sourceDate = const Value.absent(),
                Value<String> contentVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicalReferencesCompanion(
                id: id,
                category: category,
                topicCode: topicCode,
                locale: locale,
                title: title,
                summary: summary,
                sourceName: sourceName,
                sourceUrl: sourceUrl,
                sourceDate: sourceDate,
                contentVersion: contentVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String category,
                required String topicCode,
                Value<String> locale = const Value.absent(),
                required String title,
                required String summary,
                required String sourceName,
                required String sourceUrl,
                required String sourceDate,
                required String contentVersion,
                Value<int> rowid = const Value.absent(),
              }) => MedicalReferencesCompanion.insert(
                id: id,
                category: category,
                topicCode: topicCode,
                locale: locale,
                title: title,
                summary: summary,
                sourceName: sourceName,
                sourceUrl: sourceUrl,
                sourceDate: sourceDate,
                contentVersion: contentVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MedicalReferencesTable, MedicalReference>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MedicalReferencesTable,
                    MedicalReference
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MedicalReferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicalReferencesTable,
      MedicalReference,
      $$MedicalReferencesTableFilterComposer,
      $$MedicalReferencesTableOrderingComposer,
      $$MedicalReferencesTableAnnotationComposer,
      $$MedicalReferencesTableCreateCompanionBuilder,
      $$MedicalReferencesTableUpdateCompanionBuilder,
      (
        MedicalReference,
        BaseReferences<
          _$AppDatabase,
          $MedicalReferencesTable,
          MedicalReference
        >,
      ),
      MedicalReference,
      PrefetchHooks Function()
    >;
typedef $$PoiCacheTableCreateCompanionBuilder = PoiCacheCompanion Function({
  required String id,
  required String category,
  Value<String?> subType,
  required String name,
  required double latitude,
  required double longitude,
  Value<String?> address,
  Value<String?> city,
  Value<String?> phone,
  Value<String?> openingHoursRaw,
  required String bboxKey,
  required DateTime cachedAt,
  required DateTime expiresAt,
  Value<int> rowid,
});
typedef $$PoiCacheTableUpdateCompanionBuilder = PoiCacheCompanion Function({
  Value<String> id,
  Value<String> category,
  Value<String?> subType,
  Value<String> name,
  Value<double> latitude,
  Value<double> longitude,
  Value<String?> address,
  Value<String?> city,
  Value<String?> phone,
  Value<String?> openingHoursRaw,
  Value<String> bboxKey,
  Value<DateTime> cachedAt,
  Value<DateTime> expiresAt,
  Value<int> rowid,
});

class $$PoiCacheTableFilterComposer
    extends Composer<_$AppDatabase, $PoiCacheTable> {
  $$PoiCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subType => $composableBuilder(
    column: $table.subType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get openingHoursRaw => $composableBuilder(
    column: $table.openingHoursRaw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bboxKey => $composableBuilder(
    column: $table.bboxKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PoiCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $PoiCacheTable> {
  $$PoiCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subType => $composableBuilder(
    column: $table.subType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get openingHoursRaw => $composableBuilder(
    column: $table.openingHoursRaw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bboxKey => $composableBuilder(
    column: $table.bboxKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PoiCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $PoiCacheTable> {
  $$PoiCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get subType =>
      $composableBuilder(column: $table.subType, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get openingHoursRaw => $composableBuilder(
    column: $table.openingHoursRaw,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bboxKey =>
      $composableBuilder(column: $table.bboxKey, builder: (column) => column);

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);
}

class $$PoiCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PoiCacheTable,
          PoiCacheData,
          $$PoiCacheTableFilterComposer,
          $$PoiCacheTableOrderingComposer,
          $$PoiCacheTableAnnotationComposer,
          $$PoiCacheTableCreateCompanionBuilder,
          $$PoiCacheTableUpdateCompanionBuilder,
          (
            PoiCacheData,
            BaseReferences<_$AppDatabase, $PoiCacheTable, PoiCacheData>,
          ),
          PoiCacheData,
          PrefetchHooks Function()
        > {
  $$PoiCacheTableTableManager(_$AppDatabase db, $PoiCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PoiCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PoiCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PoiCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String?> subType = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<String?> city = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> openingHoursRaw = const Value.absent(),
                Value<String> bboxKey = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<DateTime> expiresAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PoiCacheCompanion(
                id: id,
                category: category,
                subType: subType,
                name: name,
                latitude: latitude,
                longitude: longitude,
                address: address,
                city: city,
                phone: phone,
                openingHoursRaw: openingHoursRaw,
                bboxKey: bboxKey,
                cachedAt: cachedAt,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String category,
                Value<String?> subType = const Value.absent(),
                required String name,
                required double latitude,
                required double longitude,
                Value<String?> address = const Value.absent(),
                Value<String?> city = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> openingHoursRaw = const Value.absent(),
                required String bboxKey,
                required DateTime cachedAt,
                required DateTime expiresAt,
                Value<int> rowid = const Value.absent(),
              }) => PoiCacheCompanion.insert(
                id: id,
                category: category,
                subType: subType,
                name: name,
                latitude: latitude,
                longitude: longitude,
                address: address,
                city: city,
                phone: phone,
                openingHoursRaw: openingHoursRaw,
                bboxKey: bboxKey,
                cachedAt: cachedAt,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PoiCacheTable, PoiCacheData>(table),
                  BaseReferences<_$AppDatabase, $PoiCacheTable, PoiCacheData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PoiCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PoiCacheTable,
      PoiCacheData,
      $$PoiCacheTableFilterComposer,
      $$PoiCacheTableOrderingComposer,
      $$PoiCacheTableAnnotationComposer,
      $$PoiCacheTableCreateCompanionBuilder,
      $$PoiCacheTableUpdateCompanionBuilder,
      (
        PoiCacheData,
        BaseReferences<_$AppDatabase, $PoiCacheTable, PoiCacheData>,
      ),
      PoiCacheData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PatientProfilesTableTableManager get patientProfiles =>
      $$PatientProfilesTableTableManager(_db, _db.patientProfiles);
  $$PatientConditionsTableTableManager get patientConditions =>
      $$PatientConditionsTableTableManager(_db, _db.patientConditions);
  $$ConsentRecordsTableTableManager get consentRecords =>
      $$ConsentRecordsTableTableManager(_db, _db.consentRecords);
  $$PrescriptionsTableTableManager get prescriptions =>
      $$PrescriptionsTableTableManager(_db, _db.prescriptions);
  $$MedicationsTableTableManager get medications =>
      $$MedicationsTableTableManager(_db, _db.medications);
  $$MedicationSchedulesTableTableManager get medicationSchedules =>
      $$MedicationSchedulesTableTableManager(_db, _db.medicationSchedules);
  $$IntakeLogsTableTableManager get intakeLogs =>
      $$IntakeLogsTableTableManager(_db, _db.intakeLogs);
  $$PrescriptionItemsTableTableManager get prescriptionItems =>
      $$PrescriptionItemsTableTableManager(_db, _db.prescriptionItems);
  $$HealthMeasurementsTableTableManager get healthMeasurements =>
      $$HealthMeasurementsTableTableManager(_db, _db.healthMeasurements);
  $$MedicalReferencesTableTableManager get medicalReferences =>
      $$MedicalReferencesTableTableManager(_db, _db.medicalReferences);
  $$PoiCacheTableTableManager get poiCache =>
      $$PoiCacheTableTableManager(_db, _db.poiCache);
}
