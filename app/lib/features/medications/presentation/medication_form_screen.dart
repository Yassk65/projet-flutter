import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';
import 'package:sante_faso/features/medications/presentation/medication_providers.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';

class _EditableSchedule {
  _EditableSchedule({
    this.id,
    required this.time,
    this.recurrenceType = ScheduleRecurrenceType.daily,
    Set<int>? weekdays,
    this.intervalDays = 2,
    this.doseQuantity = '1',
  }) : weekdays = weekdays ?? {1, 2, 3, 4, 5, 6, 7};

  final String? id;
  TimeOfDay time;
  ScheduleRecurrenceType recurrenceType;
  final Set<int> weekdays;
  int intervalDays;
  String doseQuantity;
}

class MedicationFormScreen extends ConsumerStatefulWidget {
  const MedicationFormScreen({super.key, this.medicationId});

  final String? medicationId;

  @override
  ConsumerState<MedicationFormScreen> createState() =>
      _MedicationFormScreenState();
}

class _MedicationFormScreenState extends ConsumerState<MedicationFormScreen> {
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _instructionsController = TextEditingController();

  MedicationForm _form = MedicationForm.tablet;
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  bool _isActive = true;
  final List<_EditableSchedule> _schedules = [];

  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    if (widget.medicationId == null) {
      _schedules.add(_EditableSchedule(time: const TimeOfDay(hour: 8, minute: 0)));
      setState(() => _loading = false);
      return;
    }
    try {
      final repo = await ref.read(medicationRepositoryProvider.future);
      final med = await repo.getMedicationById(widget.medicationId!);
      if (!mounted) return;
      if (med == null) {
        setState(() {
          _loading = false;
          _error = 'Médicament introuvable.';
        });
        return;
      }
      _nameController.text = med.name;
      _dosageController.text = med.dosageText;
      _instructionsController.text = med.instructions ?? '';
      _form = med.form;
      _startDate = med.startDate;
      _endDate = med.endDate;
      _isActive = med.isActive;
      _schedules.clear();
      for (final s in med.schedules) {
        final days = <int>{};
        for (var i = 1; i <= 7; i++) {
          if (s.includesWeekday(i)) days.add(i);
        }
        _schedules.add(
          _EditableSchedule(
            id: s.id,
            time: TimeOfDay(hour: s.hour, minute: s.minute),
            recurrenceType: s.recurrenceType,
            weekdays: days.isEmpty ? {1, 2, 3, 4, 5, 6, 7} : days,
            intervalDays: s.intervalDays ?? 2,
            doseQuantity: s.doseQuantityText,
          ),
        );
      }
      if (_schedules.isEmpty) {
        _schedules.add(
          _EditableSchedule(time: const TimeOfDay(hour: 8, minute: 0)),
        );
      }
      setState(() => _loading = false);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Erreur lors du chargement du médicament.';
      });
    }
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : (_endDate ?? _startDate);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
      locale: const Locale('fr'),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
      } else {
        _endDate = picked;
      }
    });
  }

  Future<void> _pickTime(_EditableSchedule sched) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: sched.time,
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child ?? const SizedBox.shrink(),
      ),
    );
    if (picked != null) {
      setState(() => sched.time = picked);
    }
  }

  Future<void> _save() async {
    final profile = ref.read(primaryProfileProvider).value;
    if (profile == null) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final drafts = _schedules.map((s) {
        return ScheduleDraft(
          id: s.id,
          timeOfDayMinutes: s.time.hour * 60 + s.time.minute,
          recurrenceType: s.recurrenceType,
          weekdaysMask: s.recurrenceType == ScheduleRecurrenceType.specificWeekdays
              ? MedicationScheduleEntity.buildWeekdaysMask(s.weekdays)
              : null,
          intervalDays: s.recurrenceType == ScheduleRecurrenceType.intervalDays
              ? s.intervalDays
              : null,
          doseQuantityText: s.doseQuantity,
        );
      }).toList();

      final repo = await ref.read(medicationRepositoryProvider.future);
      await repo.saveMedication(
        id: widget.medicationId,
        profileId: profile.id,
        name: _nameController.text,
        dosageText: _dosageController.text,
        form: _form,
        instructions: _instructionsController.text,
        startDate: _startDate,
        endDate: _endDate,
        isActive: _isActive,
        schedules: drafts,
      );
      await repo.reconcileAndSyncReminders(
        profileId: profile.id,
        missedDelayMinutes: profile.missedDelayMinutes,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Médicament et rappels enregistrés.')),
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
        _error = 'Impossible d\'enregistrer ce médicament.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.medicationId != null;
    final fmtDate = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Modifier le médicament' : 'Nouveau médicament'),
      ),
      body: _loading
          ? const AppLoadingView()
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const MedicalDisclaimerBanner(
                  compact: true,
                  message:
                      'Vous pouvez ajuster librement vos horaires (jeûne, travail, voyage). '
                      'Ne modifiez jamais votre posologie sans avis médical ou pharmaceutique.',
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nom du médicament *',
                    hintText: 'Ex. Metformine, Amlodipine, Acide folique',
                    prefixIcon: Icon(Icons.medication_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _dosageController,
                  decoration: const InputDecoration(
                    labelText: 'Dosage *',
                    hintText: 'Ex. 500 mg, 5 mg, 10 mL',
                    prefixIcon: Icon(Icons.scale_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<MedicationForm>(
                  initialValue: _form,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Forme',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: MedicationForm.values
                      .map(
                        (f) => DropdownMenuItem(
                          value: f,
                          child: Text(f.labelFr),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _form = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _instructionsController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Consignes du médecin / pharmacien (facultatif)',
                    hintText: 'Ex. Au milieu du repas',
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickDate(isStart: true),
                        icon: const Icon(Icons.calendar_today),
                        label: Text('Début : ${fmtDate.format(_startDate)}'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickDate(isStart: false),
                        icon: const Icon(Icons.event),
                        label: Text(
                          _endDate == null
                              ? 'Fin : aucune'
                              : 'Fin : ${fmtDate.format(_endDate!)}',
                        ),
                      ),
                    ),
                  ],
                ),
                if (_endDate != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => setState(() => _endDate = null),
                      child: const Text('Retirer la date de fin'),
                    ),
                  ),
                const SizedBox(height: 18),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Horaires de prise',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    TextButton.icon(
                      onPressed: () => setState(() {
                        _schedules.add(
                          _EditableSchedule(
                            time: const TimeOfDay(hour: 20, minute: 0),
                          ),
                        );
                      }),
                      icon: const Icon(Icons.add_alarm),
                      label: const Text('Ajouter un horaire'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (var idx = 0; idx < _schedules.length; idx++) ...[
                  _buildScheduleCard(idx, _schedules[idx]),
                  const SizedBox(height: 12),
                ],
                if (_error != null) ...[
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(
                    _saving ? 'Enregistrement…' : 'Enregistrer les rappels',
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildScheduleCard(int index, _EditableSchedule s) {
    const weekdayLabels = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    final timeStr =
        '${s.time.hour.toString().padLeft(2, '0')}:${s.time.minute.toString().padLeft(2, '0')}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => _pickTime(s),
                  icon: const Icon(Icons.access_time),
                  label: Text(timeStr),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: s.doseQuantity,
                    decoration: const InputDecoration(
                      labelText: 'Quantité',
                      isDense: true,
                    ),
                    onChanged: (v) => s.doseQuantity = v,
                  ),
                ),
                if (_schedules.length > 1)
                  IconButton(
                    tooltip: 'Supprimer cet horaire',
                    onPressed: () => setState(() => _schedules.removeAt(index)),
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ScheduleRecurrenceType>(
              initialValue: s.recurrenceType,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Fréquence',
                isDense: true,
              ),
              items: ScheduleRecurrenceType.values
                  .map(
                    (r) => DropdownMenuItem(value: r, child: Text(r.labelFr)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => s.recurrenceType = v);
              },
            ),
            if (s.recurrenceType == ScheduleRecurrenceType.specificWeekdays) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: List.generate(7, (i) {
                  final isoDay = i + 1;
                  return FilterChip(
                    selected: s.weekdays.contains(isoDay),
                    label: Text(weekdayLabels[i]),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          s.weekdays.add(isoDay);
                        } else {
                          s.weekdays.remove(isoDay);
                        }
                      });
                    },
                  );
                }),
              ),
            ],
            if (s.recurrenceType == ScheduleRecurrenceType.intervalDays) ...[
              const SizedBox(height: 10),
              TextFormField(
                initialValue: s.intervalDays.toString(),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Tous les combien de jours ?',
                  isDense: true,
                ),
                onChanged: (v) {
                  final parsed = int.tryParse(v);
                  if (parsed != null && parsed >= 1) {
                    s.intervalDays = parsed;
                  }
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
