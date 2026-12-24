import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sante_faso/core/database/app_database.dart';
import 'package:sante_faso/core/logging/safe_logger.dart';
import 'package:sante_faso/core/security/biometric_service.dart';
import 'package:sante_faso/core/security/key_manager.dart';
import 'package:sante_faso/core/security/photo_cipher.dart';
import 'package:sante_faso/core/security/pin_service.dart';
import 'package:sante_faso/core/security/secure_kv_store.dart';
import 'package:sante_faso/core/services/device_channel.dart';
import 'package:sante_faso/core/services/notification_service.dart';

final secureKvStoreProvider = Provider<SecureKvStore>((ref) {
  return FlutterSecureKvStore();
});

final keyManagerProvider = Provider<KeyManager>((ref) {
  return KeyManager(ref.watch(secureKvStoreProvider));
});

final pinServiceProvider = Provider<PinService>((ref) {
  return PinService(ref.watch(secureKvStoreProvider));
});

final biometricServiceProvider = Provider<BiometricService>((ref) {
  return LocalAuthBiometricService();
});

final photoCipherProvider = Provider<PhotoCipher>((ref) {
  return PhotoCipher(ref.watch(keyManagerProvider));
});

final deviceChannelProvider = Provider<DeviceChannel>((ref) {
  return DeviceChannel();
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return LocalNotificationService();
});

/// Fournit l'instance unique d'`AppDatabase` chiffrée via `sqlite3mc`.
/// Surchargée par une base en mémoire dans les tests de widgets/repositories.
final appDatabaseProvider = FutureProvider<AppDatabase>((ref) async {
  final keyManager = ref.watch(keyManagerProvider);
  final hexKey = await keyManager.getOrCreateDatabaseHexKey();
  final docsDir = await getApplicationDocumentsDirectory();
  final dbFile = File(p.join(docsDir.path, AppDatabase.databaseFileName));

  final db = AppDatabase.encrypted(dbFile: dbFile, hexKey: hexKey);
  ref.onDispose(db.close);
  SafeLogger.info('database', 'encrypted_db_opened');
  return db;
});

/// Service de réinitialisation complète des données locales (utilisé pour
/// « PIN oublié » et « Supprimer toutes mes données »).
class LocalWipeService {
  LocalWipeService(this._ref);

  final Ref _ref;

  Future<void> wipeAllLocalData() async {
    SafeLogger.info('wipe', 'start_local_wipe');

    // 1. Annuler toutes les notifications OS
    await _ref.read(notificationServiceProvider).cancelAll();

    // 2. Fermer la base Drift si ouverte
    final dbState = _ref.read(appDatabaseProvider);
    if (dbState.hasValue) {
      await dbState.requireValue.close();
    }

    // 3. Supprimer les fichiers SQLite (.sqlite, -wal, -shm)
    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final basePath = p.join(docsDir.path, AppDatabase.databaseFileName);
      for (final suffix in ['', '-wal', '-shm']) {
        final f = File('$basePath$suffix');
        if (await f.exists()) {
          await f.delete();
        }
      }
    } catch (e) {
      SafeLogger.warn('wipe', 'db_file_delete_warning');
    }

    // 4. Supprimer toutes les photos d'ordonnances chiffrées et exports temporaires
    try {
      final supportDir = await getApplicationSupportDirectory();
      await _ref.read(photoCipherProvider).deleteAllEncryptedScans(supportDir);
    } catch (e) {
      SafeLogger.warn('wipe', 'photo_wipe_warning');
    }
    try {
      final tmpDir = await getTemporaryDirectory();
      final exportDir = Directory(p.join(tmpDir.path, 'sante_faso_exports'));
      if (await exportDir.exists()) {
        await exportDir.delete(recursive: true);
      }
    } catch (_) {}

    // 5. Effacer clés, PIN, biométrie, jetons dans SecureKvStore
    await _ref.read(secureKvStoreProvider).deleteAll();

    // 6. Invalider le provider de base pour repartir proprement
    _ref.invalidate(appDatabaseProvider);
    SafeLogger.info('wipe', 'local_wipe_done');
  }
}

final localWipeServiceProvider = Provider<LocalWipeService>((ref) {
  return LocalWipeService(ref);
});

/// Convertit le mode thème stocké en `ThemeMode` Flutter.
/// Valeur enregistrée dans le profil pour le mode plein soleil.
const sunThemeMode = 'sun';

ThemeMode parseThemeMode(String raw) {
  return switch (raw) {
    'light' || sunThemeMode => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
}
