import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sante_faso/core/database/tables.dart';
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    PatientProfiles,
    PatientConditions,
    ConsentRecords,
    Prescriptions,
    Medications,
    MedicationSchedules,
    IntakeLogs,
    PrescriptionItems,
    HealthMeasurements,
    MedicalReferences,
    PoiCache,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  static const String databaseFileName = 'sante_faso_encrypted.sqlite';
  static final RegExp _hex64 = RegExp(r'^[0-9a-f]{64}$');

  /// Ouvre une base SQLite chiffrée via `sqlite3mc` (`PRAGMA hexkey`).
  /// Vérifie immédiatement la clé via `PRAGMA user_version;`.
  factory AppDatabase.encrypted({
    required File dbFile,
    required String hexKey,
    bool inBackground = true,
  }) {
    if (!_hex64.hasMatch(hexKey)) {
      throw const SecurityFailure(
        'invalid_db_key',
        'Clé de chiffrement locale invalide.',
      );
    }

    void setup(sqlite.Database rawDb) {
      rawDb.execute("PRAGMA hexkey = '$hexKey';");
      // Force la lecture de l'en-tête pour échouer immédiatement (code 26)
      // si la clé est incorrecte ou la base corrompue.
      rawDb.select('PRAGMA user_version;');
      rawDb.execute('PRAGMA foreign_keys = ON;');
      rawDb.execute('PRAGMA journal_mode = WAL;');
    }

    final executor = inBackground
        ? NativeDatabase.createInBackground(dbFile, setup: setup)
        : NativeDatabase(dbFile, setup: setup);

    return AppDatabase(executor);
  }

  /// Constructeur en mémoire pour les tests unitaires des repositories.
  factory AppDatabase.forTesting() {
    return AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute('PRAGMA foreign_keys = ON;');
        },
      ),
    );
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_intake_logs_profile_sched '
        'ON intake_logs (profile_id, scheduled_at);',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_measurements_profile_type_date '
        'ON health_measurements (profile_id, type, measured_at DESC);',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_poi_cache_bbox '
        'ON poi_cache (bbox_key, expires_at);',
      );
      await seedOfficialMedicalLinks();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON;');
    },
  );

  /// Insère uniquement des liens généraux officiels de l'OMS et des
  /// orientations vers un médecin, un pharmacien ou un CSPS.
  /// Aucune fiche médicale n'est rédigée de mémoire.
  Future<void> seedOfficialMedicalLinks() async {
    const entries = <MedicalReferencesCompanion>[
      MedicalReferencesCompanion(
        id: Value('who_orientation_general'),
        category: Value('orientation'),
        topicCode: Value('general'),
        locale: Value('fr'),
        title: Value('Quand consulter un professionnel de santé ?'),
        summary: Value(
          'SANTÉ+ FASO ne pose aucun diagnostic. Pour tout symptôme inhabituel, '
          'effet indésirable ou doute sur un traitement, consultez un médecin, '
          'un pharmacien ou le centre de santé (CSPS) le plus proche.',
        ),
        sourceName: Value('Orientation générale — SANTÉ+ FASO'),
        sourceUrl: Value('https://www.who.int/fr'),
        sourceDate: Value('2026'),
        contentVersion: Value('1.0'),
      ),
      MedicalReferencesCompanion(
        id: Value('who_diabetes_fr'),
        category: Value('who_link'),
        topicCode: Value('diabetes'),
        locale: Value('fr'),
        title: Value('Diabète — Portail d\'information OMS'),
        summary: Value(
          'Ressources publiques de l\'Organisation mondiale de la santé sur le diabète. '
          'Pour votre suivi personnel, référez-vous à votre médecin ou CSPS.',
        ),
        sourceName: Value('Organisation mondiale de la santé (OMS)'),
        sourceUrl: Value('https://www.who.int/fr/health-topics/diabetes'),
        sourceDate: Value('2026'),
        contentVersion: Value('1.0'),
      ),
      MedicalReferencesCompanion(
        id: Value('who_hypertension_fr'),
        category: Value('who_link'),
        topicCode: Value('hypertension'),
        locale: Value('fr'),
        title: Value('Hypertension artérielle — Portail OMS'),
        summary: Value(
          'Informations générales publiées par l\'OMS sur l\'hypertension. '
          'Seul un soignant peut interpréter vos chiffres de tension.',
        ),
        sourceName: Value('Organisation mondiale de la santé (OMS)'),
        sourceUrl: Value('https://www.who.int/fr/health-topics/hypertension'),
        sourceDate: Value('2026'),
        contentVersion: Value('1.0'),
      ),
      MedicalReferencesCompanion(
        id: Value('who_sickle_cell_fr'),
        category: Value('who_link'),
        topicCode: Value('sickle_cell'),
        locale: Value('fr'),
        title: Value('Drépanocytose — Portail OMS Afrique'),
        summary: Value(
          'Documentation institutionnelle de l\'OMS Afrique sur la drépanocytose. '
          'En cas de douleur intense, fièvre ou essoufflement, rendez-vous rapidement dans un centre de santé.',
        ),
        sourceName: Value('OMS Bureau régional pour l\'Afrique'),
        sourceUrl: Value('https://www.afro.who.int/fr/health-topics/drepanocytose'),
        sourceDate: Value('2026'),
        contentVersion: Value('1.0'),
      ),
      MedicalReferencesCompanion(
        id: Value('who_malaria_fr'),
        category: Value('who_link'),
        topicCode: Value('recurrent_malaria'),
        locale: Value('fr'),
        title: Value('Paludisme — Portail d\'information OMS'),
        summary: Value(
          'Informations publiques de l\'OMS sur le paludisme. '
          'En cas de fièvre, consultez rapidement un centre de santé pour un test de diagnostic.',
        ),
        sourceName: Value('Organisation mondiale de la santé (OMS)'),
        sourceUrl: Value('https://www.who.int/fr/health-topics/malaria'),
        sourceDate: Value('2026'),
        contentVersion: Value('1.0'),
      ),
      MedicalReferencesCompanion(
        id: Value('who_eml_fr'),
        category: Value('who_link'),
        topicCode: Value('general'),
        locale: Value('fr'),
        title: Value('Liste modèle OMS des médicaments essentiels'),
        summary: Value(
          'Référentiel public de l\'OMS. Ne modifiez jamais votre traitement sans l\'accord de votre prescripteur ou pharmacien.',
        ),
        sourceName: Value('Organisation mondiale de la santé (OMS)'),
        sourceUrl: Value('https://list.essentialmeds.org/'),
        sourceDate: Value('2026'),
        contentVersion: Value('1.0'),
      ),
    ];

    await batch((b) {
      b.insertAllOnConflictUpdate(medicalReferences, entries);
    });
  }
}
