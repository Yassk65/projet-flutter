import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:path/path.dart' as p;
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/core/security/key_manager.dart';

/// Chiffrement AES-256-GCM des photos d'ordonnances conservées localement
/// (en particulier pour la file d'attente hors ligne et la relecture face à la photo).
/// Format binaire : [nonce 12 octets][mac 16 octets][ciphertext N octets].
class PhotoCipher {
  PhotoCipher(this._keyManager);

  final KeyManager _keyManager;
  static final AesGcm _algorithm = AesGcm.with256bits();
  static const int _nonceLength = 12;
  static const int _macLength = 16;

  Future<Uint8List> encryptBytes(Uint8List plainBytes) async {
    final keyBytes = await _keyManager.getOrCreatePhotoKeyBytes();
    final rng = Random.secure();
    final nonce = List<int>.generate(_nonceLength, (_) => rng.nextInt(256));

    final box = await _algorithm.encrypt(
      plainBytes,
      secretKey: SecretKey(keyBytes),
      nonce: nonce,
    );

    final out = BytesBuilder(copy: false)
      ..add(box.nonce)
      ..add(box.mac.bytes)
      ..add(box.cipherText);
    return out.toBytes();
  }

  Future<Uint8List> decryptBytes(Uint8List encryptedPayload) async {
    if (encryptedPayload.length <= _nonceLength + _macLength) {
      throw const SecurityFailure(
        'photo_corrupted',
        'Fichier image chiffré invalide ou tronqué.',
      );
    }
    final keyBytes = await _keyManager.getOrCreatePhotoKeyBytes();
    final nonce = encryptedPayload.sublist(0, _nonceLength);
    final macBytes = encryptedPayload.sublist(
      _nonceLength,
      _nonceLength + _macLength,
    );
    final cipherText = encryptedPayload.sublist(_nonceLength + _macLength);

    try {
      final clear = await _algorithm.decrypt(
        SecretBox(cipherText, nonce: nonce, mac: Mac(macBytes)),
        secretKey: SecretKey(keyBytes),
      );
      return Uint8List.fromList(clear);
    } catch (_) {
      throw const SecurityFailure(
        'photo_decrypt_failed',
        'Impossible de déchiffrer la photo locale.',
      );
    }
  }

  Future<String> writeEncryptedFile({
    required Directory baseDirectory,
    required String prescriptionId,
    required Uint8List plainBytes,
  }) async {
    final scansDir = Directory(p.join(baseDirectory.path, 'encrypted_scans'));
    if (!await scansDir.exists()) {
      await scansDir.create(recursive: true);
    }
    final targetFile = File(p.join(scansDir.path, '$prescriptionId.enc'));
    final encrypted = await encryptBytes(plainBytes);
    await targetFile.writeAsBytes(encrypted, flush: true);
    return targetFile.path;
  }

  Future<Uint8List> readEncryptedFile(String encryptedPath) async {
    final file = File(encryptedPath);
    if (!await file.exists()) {
      throw const SecurityFailure(
        'photo_missing',
        'La photo chiffrée est introuvable sur l\'appareil.',
      );
    }
    final payload = await file.readAsBytes();
    return decryptBytes(payload);
  }

  Future<void> deleteEncryptedFile(String? encryptedPath) async {
    if (encryptedPath == null || encryptedPath.isEmpty) return;
    final file = File(encryptedPath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> deleteAllEncryptedScans(Directory baseDirectory) async {
    final scansDir = Directory(p.join(baseDirectory.path, 'encrypted_scans'));
    if (await scansDir.exists()) {
      await scansDir.delete(recursive: true);
    }
  }
}
