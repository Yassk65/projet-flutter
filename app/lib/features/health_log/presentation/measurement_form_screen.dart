import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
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
          final normalized = _glucoseController.text.trim().replaceAll(',', '.');
          final val = double.tryParse(normalized);
          if (val == null) {
            throw const ValidationFailure('Entrez une valeur numérique valide.');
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mesure enregistrée dans votre carnet.')),
      );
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

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(primaryProfileProvider).value;
    final unit = profile?.preferredGlucoseUnit ?? GlucoseDisplayUnit.gPerL;
    final fmt = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');

    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle mesure')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SegmentedButton<HealthMeasurementType>(
            segments: const [
              ButtonSegment(
                value: HealthMeasurementType.bloodPressure,
                icon: Icon(Icons.favorite_outline),
                label: Text('Tension'),
              ),
              ButtonSegment(
                value: HealthMeasurementType.bloodGlucose,
                icon: Icon(Icons.water_drop_outlined),
                label: Text('Glycémie'),
              ),
              ButtonSegment(
                value: HealthMeasurementType.symptom,
                icon: Icon(Icons.healing_outlined),
                label: Text('Symptôme'),
              ),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() {
              _type = s.first;
              _error = null;
            }),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _pickDateTime,
            icon: const Icon(Icons.event),
            label: Text('Date et heure : ${fmt.format(_measuredAt)}'),
          ),
          const SizedBox(height: 16),

          if (_type == HealthMeasurementType.bloodPressure) ...[
            TextField(
              controller: _systolicController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Systolique (mmHg) *',
                hintText: 'Ex. 125',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _diastolicController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Diastolique (mmHg) *',
                hintText: 'Ex. 80',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pulseController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Pouls (bpm, facultatif)',
                hintText: 'Ex. 74',
              ),
            ),
          ],

          if (_type == HealthMeasurementType.bloodGlucose) ...[
            TextField(
              controller: _glucoseController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Glycémie (${unit.symbol}) *',
                hintText: switch (unit) {
                  GlucoseDisplayUnit.gPerL => 'Ex. 1.05',
                  GlucoseDisplayUnit.mgPerDl => 'Ex. 105',
                  GlucoseDisplayUnit.mmolPerL => 'Ex. 5.8',
                },
                helperText:
                    'Unité modifiable dans Plus → Préférences (stockée normalisée en mg/dL).',
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Moment de la mesure',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: GlucoseContext.values.map((c) {
                return ChoiceChip(
                  selected: _glucoseContext == c,
                  label: Text(c.labelFr),
                  onSelected: (_) => setState(() => _glucoseContext = c),
                );
              }).toList(),
            ),
          ],

          if (_type == HealthMeasurementType.symptom) ...[
            TextField(
              controller: _symptomController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Symptôme observé *',
                hintText: 'Ex. Douleur, fièvre, vertiges…',
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: commonSymptomSuggestions.map((s) {
                return ActionChip(
                  label: Text(s),
                  onPressed: () => setState(() => _symptomController.text = s),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              'Gravité ressentie : $_symptomSeverity / 5',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Slider(
              value: _symptomSeverity.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: '$_symptomSeverity / 5',
              onChanged: (v) => setState(() => _symptomSeverity = v.round()),
            ),
          ],

          const SizedBox(height: 14),
          TextField(
            controller: _noteController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Note personnelle (facultatif)',
            ),
          ),
          const SizedBox(height: 16),
          const MedicalDisclaimerBanner(
            compact: true,
            message:
                'En cas de symptôme sévère ou inhabituel, consultez immédiatement un médecin ou le CSPS le plus proche.',
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.save_outlined),
            label: Text(_saving ? 'Enregistrement…' : 'Enregistrer'),
          ),
        ],
      ),
    );
  }
}
