import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:sante_faso/features/health_log/domain/health_log_entities.dart';
import 'package:sante_faso/features/health_log/domain/health_log_repository.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';
import 'package:sante_faso/features/medications/domain/medication_repository.dart';
import 'package:sante_faso/features/prescriptions/domain/prescription_entities.dart';
import 'package:sante_faso/features/prescriptions/domain/prescription_repository.dart';
import 'package:sante_faso/features/profile/domain/patient_profile.dart';
import 'package:sante_faso/features/profile/domain/profile_repository.dart';

class ExportBundle {
  const ExportBundle({
    required this.profile,
    required this.medications,
    required this.intakes,
    required this.measurements,
    required this.consents,
    required this.exportedAt,
  });

  final PatientProfileEntity profile;
  final List<MedicationEntity> medications;
  final List<IntakeLogEntity> intakes;
  final List<HealthMeasurementEntity> measurements;
  final List<ConsentRecordEntity> consents;
  final DateTime exportedAt;
}

/// Construit les exports PDF (lisible en consultation) et JSON (portabilité).
/// N'inclut JAMAIS les clés de chiffrement, hash PIN ni jetons JWT.
class PatientDataExporter {
  PatientDataExporter({
    required ProfileRepository profileRepository,
    required MedicationRepository medicationRepository,
    required HealthLogRepository healthLogRepository,
    required PrescriptionRepository prescriptionRepository,
  }) : _profileRepo = profileRepository,
       _medRepo = medicationRepository,
       _healthRepo = healthLogRepository,
       _presRepo = prescriptionRepository;

  final ProfileRepository _profileRepo;
  final MedicationRepository _medRepo;
  final HealthLogRepository _healthRepo;
  final PrescriptionRepository _presRepo;

  Future<ExportBundle> collectBundle() async {
    final profile = await _profileRepo.getPrimaryProfile();
    if (profile == null) {
      throw StateError('Aucun profil patient local à exporter.');
    }
    final meds = await _medRepo.listMedications(profile.id);
    final intakes = await _medRepo
        .watchIntakeHistory(profileId: profile.id, limit: 500)
        .first;
    final measurements = await _healthRepo.listAllMeasurements(profile.id);
    final consents = await _presRepo.watchConsents(profile.id).first;

    return ExportBundle(
      profile: profile,
      medications: meds,
      intakes: intakes,
      measurements: measurements,
      consents: consents,
      exportedAt: DateTime.now(),
    );
  }

  String buildJsonString(ExportBundle bundle) {
    final unit = bundle.profile.preferredGlucoseUnit;
    final data = <String, dynamic>{
      'application': 'SANTÉ+ FASO',
      'schema_version': '1.0',
      'exported_at': bundle.exportedAt.toIso8601String(),
      'medical_notice':
          'Export généré localement par le patient. Ne constitue pas un diagnostic médical.',
      'profile': {
        'id': bundle.profile.id,
        'display_name': bundle.profile.displayName,
        'birth_year': bundle.profile.birthYear,
        'preferred_glucose_unit': unit.code,
        'emergency_contact_name': bundle.profile.emergencyContactName,
        'emergency_contact_phone': bundle.profile.emergencyContactPhone,
        'conditions': bundle.profile.conditions
            .map((c) => {'code': c.code.code, 'label': c.displayLabel})
            .toList(),
      },
      'medications': bundle.medications
          .map(
            (m) => {
              'id': m.id,
              'name': m.name,
              'dosage': m.dosageText,
              'form': m.form.code,
              'instructions': m.instructions,
              'start_date': m.startDate.toIso8601String(),
              'end_date': m.endDate?.toIso8601String(),
              'is_active': m.isActive,
              'schedules': m.schedules
                  .map(
                    (s) => {
                      'time': s.formattedTime,
                      'recurrence': s.recurrenceType.code,
                      'dose_quantity': s.doseQuantityText,
                    },
                  )
                  .toList(),
            },
          )
          .toList(),
      'intake_history': bundle.intakes
          .map(
            (i) => {
              'medication_name': i.medicationName,
              'dosage': i.dosageText,
              'scheduled_at': i.scheduledAt.toIso8601String(),
              'status': i.status.code,
              'action_at': i.actionAt?.toIso8601String(),
            },
          )
          .toList(),
      'health_measurements': bundle.measurements
          .map(
            (m) => {
              'type': m.type.code,
              'measured_at': m.measuredAt.toIso8601String(),
              'systolic_mmhg': m.systolicMmhg,
              'diastolic_mmhg': m.diastolicMmhg,
              'pulse_bpm': m.pulseBpm,
              'glucose_mg_dl': m.glucoseMgDl,
              'glucose_display': m.glucoseMgDl == null
                  ? null
                  : unit.formatFromMgDl(m.glucoseMgDl!),
              'glucose_context': m.glucoseContext?.code,
              'symptom_label': m.symptomLabel,
              'symptom_severity': m.symptomSeverity,
              'note': m.note,
            },
          )
          .toList(),
      'consents': bundle.consents
          .map(
            (c) => {
              'consent_type': c.consentType,
              'consent_version': c.consentVersion,
              'ai_provider': c.aiProviderName,
              'granted_at': c.grantedAt.toIso8601String(),
              'revoked_at': c.revokedAt?.toIso8601String(),
              'is_active': c.isActive,
            },
          )
          .toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  /// Normalise quelques glyphes Unicode hors Latin-1 pour les polices PDF standard.
  static String _pdfSafe(String input) {
    return input
        .replaceAll('œ', 'oe')
        .replaceAll('Œ', 'OE')
        .replaceAll('’', "'")
        .replaceAll('‘', "'")
        .replaceAll('“', '"')
        .replaceAll('”', '"')
        .replaceAll('—', '-')
        .replaceAll('–', '-')
        .replaceAll('…', '...')
        .replaceAll('•', '-')
        .replaceAll('\u00A0', ' ');
  }

  Future<Uint8List> buildPdfBytes(ExportBundle bundle) async {
    final doc = pw.Document();
    final fmtDateTime = DateFormat('dd/MM/yyyy HH:mm');
    final fmtDate = DateFormat('dd/MM/yyyy');
    final unit = bundle.profile.preferredGlucoseUnit;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  _pdfSafe('SANTÉ+ FASO - Carnet patient'),
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  _pdfSafe(
                    'Exporté le ${fmtDateTime.format(bundle.exportedAt)} | '
                    'Document personnel de suivi - ne constitue pas un diagnostic médical.',
                  ),
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            _pdfSafe('1. Profil patient'),
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(_pdfSafe('Nom : ${bundle.profile.displayName}')),
          if (bundle.profile.birthYear != null)
            pw.Text(_pdfSafe('Année de naissance : ${bundle.profile.birthYear}')),
          pw.Text(
            _pdfSafe(
              'Maladies suivies : ${bundle.profile.conditions.isEmpty ? 'Non renseigné' : bundle.profile.conditions.map((c) => c.displayLabel).join(', ')}',
            ),
          ),
          if (bundle.profile.emergencyContactName != null ||
              bundle.profile.emergencyContactPhone != null)
            pw.Text(
              _pdfSafe(
                'Contact d\'urgence : ${bundle.profile.emergencyContactName ?? ''} ${bundle.profile.emergencyContactPhone ?? ''}',
              ),
            ),

          pw.SizedBox(height: 16),
          pw.Text(
            _pdfSafe('2. Traitements enregistrés (${bundle.medications.length})'),
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          if (bundle.medications.isEmpty)
            pw.Text(_pdfSafe('Aucun médicament enregistré.'))
          else
            pw.TableHelper.fromTextArray(
              headers: ['Médicament', 'Dosage', 'Horaires', 'Statut'],
              data: bundle.medications.map((m) {
                final times = m.schedules
                    .map((s) => '${s.formattedTime} (${s.recurrenceSummaryFr})')
                    .join(', ');
                return [
                  _pdfSafe(m.name),
                  _pdfSafe('${m.dosageText} (${m.form.labelFr})'),
                  _pdfSafe(times),
                  m.isActive
                      ? 'Actif depuis ${fmtDate.format(m.startDate)}'
                      : 'Arrêté',
                ];
              }).toList(),
            ),

          pw.SizedBox(height: 16),
          pw.Text(
            _pdfSafe(
              '3. Carnet de suivi - Tension, Glycémie, Symptômes (${bundle.measurements.length})',
            ),
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          if (bundle.measurements.isEmpty)
            pw.Text(_pdfSafe('Aucune mesure enregistrée.'))
          else
            pw.TableHelper.fromTextArray(
              headers: ['Date', 'Type', 'Valeur', 'Note'],
              data: bundle.measurements.take(150).map((m) {
                return [
                  fmtDateTime.format(m.measuredAt),
                  _pdfSafe(m.type.labelFr),
                  _pdfSafe(m.primaryDisplayValue(unit)),
                  _pdfSafe(m.note ?? ''),
                ];
              }).toList(),
            ),

          pw.SizedBox(height: 16),
          pw.Text(
            _pdfSafe('4. Dernières prises (${bundle.intakes.length})'),
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          if (bundle.intakes.isEmpty)
            pw.Text(_pdfSafe('Aucun historique de prise.'))
          else
            pw.TableHelper.fromTextArray(
              headers: ['Date prévue', 'Médicament', 'Statut'],
              data: bundle.intakes.take(100).map((i) {
                return [
                  fmtDateTime.format(i.scheduledAt),
                  _pdfSafe('${i.medicationName} (${i.dosageText})'),
                  _pdfSafe(i.status.labelFr),
                ];
              }).toList(),
            ),
        ],
      ),
    );

    return doc.save();
  }

  Future<File> writeExportFile({
    required String filename,
    required Uint8List bytes,
  }) async {
    final tmpDir = await getTemporaryDirectory();
    final exportDir = Directory(p.join(tmpDir.path, 'sante_faso_exports'));
    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }
    final file = File(p.join(exportDir.path, filename));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  static Future<void> cleanupTemporaryExports() async {
    try {
      final tmpDir = await getTemporaryDirectory();
      final exportDir = Directory(p.join(tmpDir.path, 'sante_faso_exports'));
      if (await exportDir.exists()) {
        await exportDir.delete(recursive: true);
      }
    } catch (_) {}
  }
}
