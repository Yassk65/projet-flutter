import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sante_faso/core/config/app_config.dart';
import 'package:sante_faso/core/database/app_database.dart';
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/core/network/backend_api_client.dart';
import 'package:sante_faso/core/security/photo_cipher.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';
import 'package:sante_faso/features/medications/domain/medication_repository.dart';
import 'package:sante_faso/features/prescriptions/domain/prescription_entities.dart';
import 'package:sante_faso/features/prescriptions/domain/prescription_repository.dart';
import 'package:uuid/uuid.dart';

class DriftPrescriptionRepository implements PrescriptionRepository {
  DriftPrescriptionRepository(
    this._db,
    this._photoCipher,
    this._apiClient,
    this._medicationRepository, {
    Future<Directory> Function()? supportDirProvider,
    Uuid? uuid,
  }) : _supportDirProvider =
           supportDirProvider ?? getApplicationSupportDirectory,
       _uuid = uuid ?? const Uuid();

  static const String prescriptionConsentType = 'prescription_ai_upload';

  final AppDatabase _db;
  final PhotoCipher _photoCipher;
  final BackendApiClient _apiClient;
  final MedicationRepository _medicationRepository;
  final Future<Directory> Function() _supportDirProvider;
  final Uuid _uuid;

  @override
  Stream<List<PrescriptionEntity>> watchPrescriptions(String profileId) {
    final query = (_db.select(_db.prescriptions)
          ..where((t) => t.profileId.equals(profileId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();

    return query.asyncMap(_hydrateList);
  }

  @override
  Future<List<PrescriptionEntity>> listPrescriptions(String profileId) async {
    final rows = await (_db.select(_db.prescriptions)
          ..where((t) => t.profileId.equals(profileId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
    return _hydrateList(rows);
  }

  @override
  Future<PrescriptionEntity?> getPrescriptionById(String prescriptionId) async {
    final row = await (_db.select(_db.prescriptions)
          ..where((t) => t.id.equals(prescriptionId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (row == null) return null;
    final items = await (_db.select(
      _db.prescriptionItems,
    )..where((i) => i.prescriptionId.equals(row.id))).get();
    return _mapPrescription(row, items);
  }

  @override
  Stream<List<ConsentRecordEntity>> watchConsents(String profileId) {
    return (_db.select(_db.consentRecords)
          ..where((t) => t.profileId.equals(profileId))
          ..orderBy([(t) => OrderingTerm.desc(t.grantedAt)]))
        .watch()
        .map((rows) => rows.map(_mapConsent).toList());
  }

  @override
  Future<ConsentRecordEntity?> getActiveConsent({
    required String profileId,
    required String aiProviderName,
  }) async {
    final row = await (_db.select(_db.consentRecords)
          ..where(
            (t) =>
                t.profileId.equals(profileId) &
                t.consentType.equals(prescriptionConsentType) &
                t.aiProviderName.equals(aiProviderName) &
                t.granted.equals(true) &
                t.revokedAt.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.grantedAt)])
          ..limit(1))
        .getSingleOrNull();
    return row == null ? null : _mapConsent(row);
  }

  @override
  Future<ConsentRecordEntity> grantPrescriptionConsent({
    required String profileId,
    required String aiProviderName,
    required String aiProviderLabel,
    required bool sendsImageAbroad,
  }) async {
    final now = DateTime.now();
    final snapshot = buildPrescriptionConsentText(
      providerLabel: aiProviderLabel,
      sendsImageAbroad: sendsImageAbroad,
    );

    var synced = false;
    if (await _apiClient.isSignedIn()) {
      await _apiClient.grantConsent(
        consentType: prescriptionConsentType,
        consentVersion: AppConfig.currentConsentVersion,
      );
      synced = true;
    }

    final id = _uuid.v4();
    await _db.transaction(() async {
      await (_db.update(_db.consentRecords)
            ..where(
              (t) =>
                  t.profileId.equals(profileId) &
                  t.consentType.equals(prescriptionConsentType) &
                  t.revokedAt.isNull(),
            ))
          .write(ConsentRecordsCompanion(revokedAt: Value(now)));

      await _db.into(_db.consentRecords).insert(
        ConsentRecordsCompanion.insert(
          id: id,
          profileId: profileId,
          consentType: prescriptionConsentType,
          consentVersion: AppConfig.currentConsentVersion,
          aiProviderName: aiProviderName,
          consentTextSnapshot: snapshot,
          granted: true,
          grantedAt: now,
          syncedToServer: Value(synced),
        ),
      );
    });

    return ConsentRecordEntity(
      id: id,
      profileId: profileId,
      consentType: prescriptionConsentType,
      consentVersion: AppConfig.currentConsentVersion,
      aiProviderName: aiProviderName,
      consentTextSnapshot: snapshot,
      granted: true,
      grantedAt: now,
      syncedToServer: synced,
    );
  }

  @override
  Future<void> revokePrescriptionConsent({required String profileId}) async {
    final now = DateTime.now();
    if (await _apiClient.isSignedIn()) {
      try {
        await _apiClient.revokeConsent(prescriptionConsentType);
      } catch (_) {
        // La révocation locale s'applique quoi qu'il arrive
      }
    }
    await (_db.update(_db.consentRecords)
          ..where(
            (t) =>
                t.profileId.equals(profileId) &
                t.consentType.equals(prescriptionConsentType) &
                t.revokedAt.isNull(),
          ))
        .write(ConsentRecordsCompanion(revokedAt: Value(now)));
  }

  @override
  Future<PrescriptionEntity> saveEncryptedOfflineScan({
    required String profileId,
    required Uint8List plainImageBytes,
  }) async {
    if (plainImageBytes.isEmpty) {
      throw const ValidationFailure('Photo d\'ordonnance vide.');
    }
    final id = _uuid.v4();
    final now = DateTime.now();
    final supportDir = await _supportDirProvider();
    final encPath = await _photoCipher.writeEncryptedFile(
      baseDirectory: supportDir,
      prescriptionId: id,
      plainBytes: plainImageBytes,
    );
    final digest = sha256.convert(plainImageBytes).toString();

    await _db.into(_db.prescriptions).insert(
      PrescriptionsCompanion.insert(
        id: id,
        profileId: profileId,
        encryptedImagePath: Value(encPath),
        imageSha256: Value(digest),
        status: PrescriptionStatus.pendingOffline.code,
        createdAt: now,
        updatedAt: now,
      ),
    );

    return (await getPrescriptionById(id))!;
  }

  @override
  Future<Uint8List> loadDecryptedPhotoBytes(String encryptedImagePath) {
    return _photoCipher.readEncryptedFile(encryptedImagePath);
  }

  @override
  Future<PrescriptionEntity> analyzeSavedPrescription({
    required String profileId,
    required String prescriptionId,
  }) async {
    final prescription = await getPrescriptionById(prescriptionId);
    if (prescription == null || prescription.encryptedImagePath == null) {
      throw const ValidationFailure('Ordonnance ou photo locale introuvable.');
    }

    if (!await _apiClient.isSignedIn()) {
      throw const AuthFailure(
        'not_signed_in',
        'Connectez-vous à un compte pour envoyer l\'ordonnance à l\'analyse.',
      );
    }

    // Vérifie le fournisseur actif côté serveur + consentement explicite local correspondant
    final health = await _apiClient.fetchHealth();
    final consent = await getActiveConsent(
      profileId: profileId,
      aiProviderName: health.aiProvider,
    );
    if (consent == null) {
      throw const ConsentRequiredFailure();
    }
    // Synchronise le consentement côté serveur si accordé hors ligne auparavant
    if (!consent.syncedToServer) {
      await _apiClient.grantConsent(
        consentType: prescriptionConsentType,
        consentVersion: consent.consentVersion,
      );
      await (_db.update(
        _db.consentRecords,
      )..where((t) => t.id.equals(consent.id))).write(
        const ConsentRecordsCompanion(syncedToServer: Value(true)),
      );
    }

    await (_db.update(
      _db.prescriptions,
    )..where((t) => t.id.equals(prescriptionId))).write(
      PrescriptionsCompanion(
        status: Value(PrescriptionStatus.analyzing.code),
        consentRecordId: Value(consent.id),
        errorMessage: const Value(null),
        updatedAt: Value(DateTime.now()),
      ),
    );

    try {
      final clearBytes = await _photoCipher.readEncryptedFile(
        prescription.encryptedImagePath!,
      );
      final mime = _detectMimeType(clearBytes);
      final analysis = await _apiClient.analyzePrescription(
        imageBytes: clearBytes,
        mimeType: mime,
        locale: 'fr',
      );

      final now = DateTime.now();
      await _db.transaction(() async {
        await (_db.delete(
          _db.prescriptionItems,
        )..where((i) => i.prescriptionId.equals(prescriptionId))).go();

        for (final item in analysis.items) {
          await _db.into(_db.prescriptionItems).insert(
            PrescriptionItemsCompanion.insert(
              id: _uuid.v4(),
              prescriptionId: prescriptionId,
              extractedName: Value(item.name),
              extractedDosage: Value(item.dosage),
              extractedFrequency: Value(item.frequency),
              extractedDuration: Value(item.duration),
              extractedInstructions: Value(item.instructions),
              suggestedTimesJson: Value(
                jsonEncode(
                  item.frequencyAmbiguous
                      ? const <int>[]
                      : item.suggestedTimesMinutes,
                ),
              ),
              needsVerificationJson: Value(
                jsonEncode(item.needsVerificationFields),
              ),
              pedagogicalExplanation: Value(item.pedagogicalExplanation),
              isUserValidated: const Value(false),
            ),
          );
        }

        await (_db.update(
          _db.prescriptions,
        )..where((t) => t.id.equals(prescriptionId))).write(
          PrescriptionsCompanion(
            status: Value(PrescriptionStatus.extractedPendingReview.code),
            aiSummary: Value(analysis.summary),
            aiDisclaimerText: Value(analysis.disclaimer),
            aiProviderLabel: Value(analysis.providerLabel),
            errorMessage: const Value(null),
            updatedAt: Value(now),
          ),
        );
      });

      return (await getPrescriptionById(prescriptionId))!;
    } catch (e) {
      final msg = e is AppFailure
          ? e.userMessage
          : 'Erreur lors de l\'analyse. Votre photo reste sauvegardée chiffrée.';
      await (_db.update(
        _db.prescriptions,
      )..where((t) => t.id.equals(prescriptionId))).write(
        PrescriptionsCompanion(
          status: Value(
            e is NetworkFailure
                ? PrescriptionStatus.pendingOffline.code
                : PrescriptionStatus.failed.code,
          ),
          errorMessage: Value(msg),
          updatedAt: Value(DateTime.now()),
        ),
      );
      rethrow;
    }
  }

  @override
  Future<MedicationEntity> validateItemAndCreateMedication({
    required String profileId,
    required String prescriptionId,
    required String itemId,
    required String name,
    required String dosageText,
    required MedicationForm form,
    String? instructions,
    required DateTime startDate,
    DateTime? endDate,
    required List<ScheduleDraft> schedules,
    required int missedDelayMinutes,
  }) async {
    final savedMed = await _medicationRepository.saveMedication(
      profileId: profileId,
      sourcePrescriptionId: prescriptionId,
      name: name,
      dosageText: dosageText,
      form: form,
      instructions: instructions,
      startDate: startDate,
      endDate: endDate,
      schedules: schedules,
    );

    final now = DateTime.now();
    await (_db.update(
      _db.prescriptionItems,
    )..where((t) => t.id.equals(itemId))).write(
      PrescriptionItemsCompanion(
        validatedName: Value(name.trim()),
        validatedDosage: Value(dosageText.trim()),
        isUserValidated: const Value(true),
        convertedMedicationId: Value(savedMed.id),
      ),
    );

    // Si tous les items de l'ordonnance sont validés, marque l'ordonnance validée
    final allItems = await (_db.select(
      _db.prescriptionItems,
    )..where((i) => i.prescriptionId.equals(prescriptionId))).get();
    final allDone = allItems.isNotEmpty && allItems.every((i) => i.isUserValidated);
    if (allDone) {
      await (_db.update(
        _db.prescriptions,
      )..where((t) => t.id.equals(prescriptionId))).write(
        PrescriptionsCompanion(
          status: Value(PrescriptionStatus.validated.code),
          validatedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
    }

    await _medicationRepository.reconcileAndSyncReminders(
      profileId: profileId,
      missedDelayMinutes: missedDelayMinutes,
    );
    return savedMed;
  }

  @override
  Future<void> deletePrescription(String prescriptionId) async {
    final row = await (_db.select(
      _db.prescriptions,
    )..where((t) => t.id.equals(prescriptionId))).getSingleOrNull();
    if (row?.encryptedImagePath != null) {
      await _photoCipher.deleteEncryptedFile(row!.encryptedImagePath);
    }
    await (_db.delete(
      _db.prescriptions,
    )..where((t) => t.id.equals(prescriptionId))).go();
  }

  Future<List<PrescriptionEntity>> _hydrateList(List<Prescription> rows) async {
    if (rows.isEmpty) return const [];
    final ids = rows.map((r) => r.id).toList();
    final items = await (_db.select(
      _db.prescriptionItems,
    )..where((i) => i.prescriptionId.isIn(ids))).get();
    final byPres = <String, List<PrescriptionItem>>{};
    for (final it in items) {
      byPres.putIfAbsent(it.prescriptionId, () => []).add(it);
    }
    return rows
        .map((r) => _mapPrescription(r, byPres[r.id] ?? const []))
        .toList();
  }

  static String _detectMimeType(Uint8List bytes) {
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'image/png';
    }
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'image/webp';
    }
    return 'image/jpeg';
  }

  static ConsentRecordEntity _mapConsent(ConsentRecord r) {
    return ConsentRecordEntity(
      id: r.id,
      profileId: r.profileId,
      consentType: r.consentType,
      consentVersion: r.consentVersion,
      aiProviderName: r.aiProviderName,
      consentTextSnapshot: r.consentTextSnapshot,
      granted: r.granted,
      grantedAt: r.grantedAt,
      revokedAt: r.revokedAt,
      syncedToServer: r.syncedToServer,
    );
  }

  static PrescriptionEntity _mapPrescription(
    Prescription r,
    List<PrescriptionItem> items,
  ) {
    return PrescriptionEntity(
      id: r.id,
      profileId: r.profileId,
      encryptedImagePath: r.encryptedImagePath,
      imageSha256: r.imageSha256,
      status: PrescriptionStatus.fromCode(r.status),
      aiSummary: r.aiSummary,
      aiDisclaimerText: r.aiDisclaimerText,
      aiProviderLabel: r.aiProviderLabel,
      errorMessage: r.errorMessage,
      consentRecordId: r.consentRecordId,
      validatedAt: r.validatedAt,
      createdAt: r.createdAt,
      items: items.map((i) {
        final suggested = _decodeIntList(i.suggestedTimesJson);
        final needs = _decodeStringList(i.needsVerificationJson);
        return PrescriptionItemEntity(
          id: i.id,
          prescriptionId: i.prescriptionId,
          extractedName: i.extractedName,
          extractedDosage: i.extractedDosage,
          extractedFrequency: i.extractedFrequency,
          extractedDuration: i.extractedDuration,
          extractedInstructions: i.extractedInstructions,
          suggestedTimesMinutes: suggested,
          needsVerificationFields: needs,
          pedagogicalExplanation: i.pedagogicalExplanation,
          validatedName: i.validatedName,
          validatedDosage: i.validatedDosage,
          validatedFrequency: i.validatedFrequency,
          isUserValidated: i.isUserValidated,
          convertedMedicationId: i.convertedMedicationId,
        );
      }).toList(),
    );
  }

  static List<int> _decodeIntList(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<num>().map((n) => n.toInt()).toList();
      }
    } catch (_) {}
    return const [];
  }

  static List<String> _decodeStringList(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<String>().toList();
      }
    } catch (_) {}
    return const [];
  }
}
