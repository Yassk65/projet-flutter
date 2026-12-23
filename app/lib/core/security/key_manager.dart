import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:sante_faso/core/security/secure_kv_store.dart';

/// Gère la génération locale et la conservation sécurisée des clés 256 bits :
/// - clé SQLite (`sqlite3mc`) en hexadécimal (64 caractères = 32 octets)
/// - clé AES-256-GCM pour les photos d'ordonnances hors ligne
class KeyManager {
  KeyManager(this._store);

  final SecureKvStore _store;

  static const String dbKeyStorageKey = 'db_encryption_key_hex_v1';
  static const String photoKeyStorageKey = 'photo_encryption_key_b64_v1';
  static final RegExp _hex64Pattern = RegExp(r'^[0-9a-f]{64}$');

  Future<String> getOrCreateDatabaseHexKey() async {
    final existing = await _store.read(dbKeyStorageKey);
    if (existing != null && _hex64Pattern.hasMatch(existing)) {
      return existing;
    }
    final bytes = _randomBytes(32);
    final hex = _toHex(bytes);
    await _store.write(dbKeyStorageKey, hex);
    return hex;
  }

  Future<Uint8List> getOrCreatePhotoKeyBytes() async {
    final existing = await _store.read(photoKeyStorageKey);
    if (existing != null && existing.isNotEmpty) {
      final decoded = base64Decode(existing);
      if (decoded.length == 32) {
        return Uint8List.fromList(decoded);
      }
    }
    final bytes = _randomBytes(32);
    await _store.write(photoKeyStorageKey, base64Encode(bytes));
    return bytes;
  }

  Future<void> wipeAllKeys() async {
    await _store.delete(dbKeyStorageKey);
    await _store.delete(photoKeyStorageKey);
  }

  static Uint8List _randomBytes(int length) {
    final rng = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => rng.nextInt(256)),
    );
  }

  static String _toHex(Uint8List bytes) {
    final buffer = StringBuffer();
    for (final b in bytes) {
      buffer.write(b.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}
