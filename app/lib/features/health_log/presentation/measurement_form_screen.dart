import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
import 'package:sante_faso/features/health_log/domain/health_log_entities.dart';
import 'package:sante_faso/features/health_log/presentation/health_log_providers.dart';
import 'package:sante_faso/features/profile/domain/patient_profile.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';

class MeasurementFormScreen extends ConsumerStatefulWidget {
  const MeasurementFormScreen({super.key, this.initialTypeCode});

  final String? initialTypeCode;

  @override
  ConsumerState<MeasurementFormScreen> createState() =>
      _MeasurementFormScreenState();
}

class _MeasurementFormScreenState extends ConsumerState<MeasurementFormScreen> {
  late HealthMeasurementType _type;
  DateTime _measuredAt = DateTime.now();

  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();
  final _pulseController = TextEditingController();

  final _glucoseController = TextEditingController();
  GlucoseContext _glucoseContext = GlucoseContext.fasting;

  final _symptomController = TextEditingController();
  int _symptomSeverity = 2;

  final _noteController = TextEditingController();
  bool _saving = false;
  String? _error;

  /// Vrai après un premier essai : les champs vides s'affichent alors en erreur.
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _type = widget.initialTypeCode == null
        ? HealthMeasurementType.bloodPressure
        : HealthMeasurementType.fromCode(widget.initialTypeCode!);
  }

  @override
  void dispose() {
    _systolicController.dispose();
    _diastolicController.dispose();
    _pulseController.dispose();
    _glucoseController.dispose();
    _symptomController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _measuredAt,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale('fr'),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_measuredAt),
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child ?? const SizedBox.shrink(),
      ),
    );
    if (time == null) return;
    setState(() {
      _measuredAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _save() async {
    final profile = ref.read(primaryProfileProvider).value;
    if (profile == null) return;
    setState(() {
      _saving = true;
      _submitted = true;
      _error = null;
    });

    try {
      final repo = await ref.read(healthLogRepositoryProvider.future);
      switch (_type) {
        case HealthMeasurementType.bloodPressure:
          final sys = int.tryParse(_systolicController.text.trim());
          final dia = int.tryParse(_diastolicController.text.trim());
          final pulseText = _pulseController.text.trim();
          final pulse = pulseText.isEmpty ? null : int.tryParse(pulseText);
          if (sys == null || dia == null) {
            throw const ValidationFailure(
              'Entrez les valeurs systolique et diastolique.',
            );
          }
          if (pulseText.isNotEmpty && pulse == null) {
            throw const ValidationFailure('Valeur de pouls invalide.');
          }
          await repo.addBloodPressure(
            profileId: profile.id,
            systolicMmhg: sys,
            diastolicMmhg: dia,
            pulseBpm: pulse,
            measuredAt: _measuredAt,
            note: _noteController.text,
          );

        case HealthMeasurementType.bloodGlucose:
          final normalized = _glucoseController.text.trim().replaceAll(
            ',',
            '.',
          );
          final val = double.tryParse(normalized);
          if (val == null) {
            throw const ValidationFailure(
              'Entrez une valeur numérique valide.',
            );
          }
          await repo.addBloodGlucose(
            profileId: profile.id,
            inputValue: val,
            inputUnit: profile.preferredGlucoseUnit,
            context: _glucoseContext,
            measuredAt: _measuredAt,
            note: _noteController.text,
          );

        case HealthMeasurementType.symptom:
          await repo.addSymptom(
            profileId: profile.id,
            label: _symptomController.text,
            severity: _symptomSeverity,
            measuredAt: _measuredAt,
            note: _noteController.text,
          );
      }

      if (!mounted) return;
      showMessage(context, 'Mesure enregistrée dans votre carnet.');
      Navigator.of(context).pop();
    } on ValidationFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.userMessage;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Impossible d\'enregistrer cette mesure.';
      });
    }
  }

  /// Message sous un champ obligatoire laissé vide.
  String? _missing(TextEditingController controller, String message) =>
      _submitted && controller.text.trim().isEmpty ? message : null;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(primaryProfileProvider).value;
    final unit = profile?.preferredGlucoseUnit ?? GlucoseDisplayUnit.gPerL;
    final text = Theme.of(context).textTheme;
    final numberStyle = text.headlineSmall;

    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle mesure')),
      bottomNavigationBar: BottomActionBar(
        child: PrimaryButton(
          label: 'Enregistrer',
          busyLabel: 'Enregistrement…',
          icon: Icons.check,
          busy: _saving,
          onPressed: _save,
        ),
      ),
      body: PageList(
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final type in HealthMeasurementType.values)
                ChoiceChip(
                  selected: _type == type,
                  label: Text(type.labelFr),
                  onSelected: (_) => setState(() {
                    _type = type;
                    _error = null;
                    _submitted = false;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (_error != null) ...[
            Notice.error(_error!),
            const SizedBox(height: 16),
          ],
          ...switch (_type) {
            HealthMeasurementType.bloodPressure => [
              TextField(
                controller: _systolicController,
                style: numberStyle,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                decoration: InputDecoration(
                  labelText: 'Systolique (mmHg) *',
                  helperText:
                      'Le plus grand chiffre du tensiomètre. Exemple : 125',
                  errorText: _missing(
                    _systolicController,
                    'Recopiez le plus grand chiffre du tensiomètre.',
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _diastolicController,
                style: numberStyle,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                decoration: InputDecoration(
                  labelText: 'Diastolique (mmHg) *',
                  helperText:
                      'Le plus petit chiffre de la tension. Exemple : 80',
                  errorText: _missing(
                    _diastolicController,
                    'Recopiez le plus petit chiffre de la tension.',
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _pulseController,
                style: numberStyle,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                decoration: const InputDecoration(
                  labelText: 'Pouls (facultatif)',
                  helperText: 'Battements par minute. Exemple : 74',
                ),
              ),
            ],
            HealthMeasurementType.bloodGlucose => [
              TextField(
                controller: _glucoseController,
                style: numberStyle,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Glycémie (${unit.symbol}) *',
                  helperText:
                      '${switch (unit) {
                        GlucoseDisplayUnit.gPerL => 'Exemple : 1,05',
                        GlucoseDisplayUnit.mgPerDl => 'Exemple : 105',
                        GlucoseDisplayUnit.mmolPerL => 'Exemple : 5,8',
                      }}. L\'unité se change dans Plus, Préférences.',
                  errorText: _missing(
                    _glucoseController,
                    'Recopiez le chiffre de votre lecteur.',
                  ),
                ),
              ),
              const SectionTitle('Moment de la mesure'),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final c in GlucoseContext.values)
                    ChoiceChip(
                      selected: _glucoseContext == c,
                      label: Text(c.labelFr),
                      onSelected: (_) => setState(() => _glucoseContext = c),
                    ),
                ],
              ),
            ],
            HealthMeasurementType.symptom => [
              TextField(
                controller: _symptomController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Symptôme observé *',
                  helperText: 'Écrivez-le ou choisissez ci-dessous.',
                  errorText: _missing(
                    _symptomController,
                    'Écrivez ou choisissez un symptôme.',
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final s in commonSymptomSuggestions)
                    ActionChip(
                      label: Text(s),
                      onPressed: () =>
                          setState(() => _symptomController.text = s),
                    ),
                ],
              ),
              const SectionTitle('Gravité ressentie'),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final (i, label) in const [
                    'Très légère',
                    'Légère',
                    'Moyenne',
                    'Forte',
                    'Très forte',
                  ].indexed)
                    ChoiceChip(
                      selected: _symptomSeverity == i + 1,
                      label: Text('${i + 1} · $label'),
                      onSelected: (_) =>
                          setState(() => _symptomSeverity = i + 1),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              const MedicalDisclaimerBanner(
                message: 'En cas de symptôme sévère ou inhabituel, consultez immédiatement un médecin ou le CSPS le plus proche.',
              ),
            ],
          },
          const SectionTitle('Date et note'),
          OutlinedButton.icon(
            onPressed: _pickDateTime,
            icon: const Icon(Icons.event),
            label: Text(
              DateFormat('EEEE d MMMM à HH:mm', 'fr_FR').format(_measuredAt),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _noteController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Note personnelle (facultatif)',
            ),
          ),
        ],
      ),
    );
  }
}
