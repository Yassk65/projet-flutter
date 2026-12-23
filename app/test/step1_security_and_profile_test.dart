import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sante_faso/core/database/app_database.dart';
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/core/security/key_manager.dart';
import 'package:sante_faso/core/security/photo_cipher.dart';
import 'package:sante_faso/core/security/pin_service.dart';
import 'package:sante_faso/core/security/secure_kv_store.dart';
import 'package:sante_faso/features/profile/data/drift_profile_repository.dart';
import 'package:sante_faso/features/profile/domain/patient_profile.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  group('PinService', () {
    test('valide le format, vérifie le PIN et applique un délai après 5 échecs', () async {
      final store = InMemorySecureKvStore();
      var now = DateTime(2026, 12, 23, 10, 0, 0);
      final pinService = PinService(
        store,
        nowProvider: () => now,
        pbkdf2Iterations: 1000, // rapide en test unitaire
      );

      expect(pinService.isValidPinFormat('123'), isFalse);
      expect(pinService.isValidPinFormat('1234567'), isFalse);
      expect(pinService.isValidPinFormat('12ab'), isFalse);
      expect(pinService.isValidPinFormat('2468'), isTrue);

      await pinService.setPin('2468');
      expect(await pinService.hasPinConfigured(), isTrue);

      // Le PIN en clair ne doit jamais être écrit dans le store
      expect(await store.read('pin_hash_b64_v1'), isNot(contains('2468')));

      // 4 échecs sans blocage
      for (var i = 1; i <= 4; i++) {
        final r = await pinService.verifyPin('0000');
        expect(r, isA<PinVerifyFailed>());
        expect((r as PinVerifyFailed).failedAttempts, equals(i));
      }

      // 5e échec => verrouillage 30 secondes
      final locked = await pinService.verifyPin('0000');
      expect(locked, isA<PinVerifyLockedOut>());
      expect((locked as PinVerifyLockedOut).remaining.inSeconds, equals(30));

      // Même le bon PIN est refusé pendant le délai
      final stillLocked = await pinService.verifyPin('2468');
      expect(stillLocked, isA<PinVerifyLockedOut>());

      // Après expiration du délai, le bon PIN passe et réinitialise le compteur
      now = now.add(const Duration(seconds: 31));
      final ok = await pinService.verifyPin('2468');
      expect(ok, isA<PinVerifySuccess>());
      expect(await pinService.getFailedAttempts(), equals(0));
    });
  });

  group('PhotoCipher & KeyManager', () {
    test('chiffre et déchiffre une image en AES-256-GCM sans texte en clair', () async {
      final store = InMemorySecureKvStore();
      final km = KeyManager(store);
      final cipher = PhotoCipher(km);

      final plain = Uint8List.fromList('ORDONNANCE_TEST_CONFIDENTIELLE'.codeUnits);
      final encrypted = await cipher.encryptBytes(plain);

      expect(encrypted.length, greaterThan(plain.length));
      expect(String.fromCharCodes(encrypted), isNot(contains('ORDONNANCE')));

      final decrypted = await cipher.decryptBytes(encrypted);
      expect(decrypted, equals(plain));

      // Altération d'un octet => échec d'authentification GCM
      final tampered = Uint8List.fromList(encrypted);
      tampered[tampered.length - 1] ^= 0xFF;
      await expectLater(
        cipher.decryptBytes(tampered),
        throwsA(isA<SecurityFailure>()),
      );
    });
  });

  group('AppDatabase chiffrée (sqlite3mc)', () {
    test('chiffre réellement le fichier sur disque et rejette une mauvaise clé', () async {
      final tempDir = await Directory.systemTemp.createTemp('sante_faso_enc_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final dbFile = File(p.join(tempDir.path, 'encrypted_test.sqlite'));
      final km = KeyManager(InMemorySecureKvStore());
      final hexKey = await km.getOrCreateDatabaseHexKey();
      expect(hexKey.length, equals(64));

      final db = AppDatabase.encrypted(
        dbFile: dbFile,
        hexKey: hexKey,
        inBackground: false,
      );
      final repo = DriftProfileRepository(db);
      await repo.upsertPrimaryProfile(
        displayName: 'Amina Ouédraogo',
        birthYear: 1988,
        conditions: [
          ChronicConditionCode.diabetes,
          ChronicConditionCode.hypertension,
        ],
      );
      await db.close();

      // Vérifie que le fichier sur disque n'est PAS du SQLite en clair
      final rawBytes = await dbFile.readAsBytes();
      final header = String.fromCharCodes(rawBytes.take(16));
      expect(header, isNot(startsWith('SQLite format 3')));
      expect(String.fromCharCodes(rawBytes), isNot(contains('Amina')));

      // Ouverture avec une mauvaise clé => SqliteException (code 26)
      final wrongKey = '0' * 64;
      final wrongDb = AppDatabase.encrypted(
        dbFile: dbFile,
        hexKey: wrongKey,
        inBackground: false,
      );
      await expectLater(
        wrongDb.select(wrongDb.patientProfiles).get(),
        throwsA(isA<sqlite.SqliteException>()),
      );
      await wrongDb.close();

      // Réouverture avec la bonne clé => données intactes
      final reopened = AppDatabase.encrypted(
        dbFile: dbFile,
        hexKey: hexKey,
        inBackground: false,
      );
      final reopenedRepo = DriftProfileRepository(reopened);
      final profile = await reopenedRepo.getPrimaryProfile();
      expect(profile, isNotNull);
      expect(profile!.displayName, equals('Amina Ouédraogo'));
      expect(profile.preferredGlucoseUnit, equals(GlucoseDisplayUnit.gPerL));
      expect(profile.conditions.length, equals(2));
      await reopened.close();
    });
  });

  group('DriftProfileRepository & conversions glycémie', () {
    test('enregistre profil, préférences et charge les liens OMS', () async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final repo = DriftProfileRepository(db);

      final saved = await repo.upsertPrimaryProfile(
        displayName: 'Moussa Kaboré',
        birthYear: 1975,
        emergencyContactName: 'Fatou Kaboré',
        emergencyContactPhone: '+22670000000',
        conditions: [ChronicConditionCode.sickleCell],
      );

      expect(saved.preferredGlucoseUnit, equals(GlucoseDisplayUnit.gPerL));
      expect(saved.missedDelayMinutes, equals(120));

      await repo.updatePreferences(
        profileId: saved.id,
        preferredGlucoseUnit: GlucoseDisplayUnit.mmolPerL,
        themeMode: 'dark',
        missedDelayMinutes: 180,
      );

      final reloaded = await repo.getPrimaryProfile();
      expect(reloaded!.preferredGlucoseUnit, equals(GlucoseDisplayUnit.mmolPerL));
      expect(reloaded.themeMode, equals('dark'));
      expect(reloaded.missedDelayMinutes, equals(180));

      final refs = await repo.listMedicalReferences();
      expect(refs, isNotEmpty);
      expect(refs.every((r) => r.sourceUrl.startsWith('https://')), isTrue);
    });

    test('convertit correctement g/L, mg/dL et mmol/L', () {
      expect(GlucoseDisplayUnit.gPerL.toMgDl(1.10), closeTo(110.0, 0.01));
      expect(GlucoseDisplayUnit.gPerL.fromMgDl(110.0), closeTo(1.10, 0.001));
      expect(GlucoseDisplayUnit.mmolPerL.toMgDl(6.1), closeTo(109.91, 0.1));
    });
  });
}
