import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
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

  /// Vrai après un premier essai : les champs vides s'affichent alors en erreur.
  bool _submitted = false;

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
      _schedules.add(
        _EditableSchedule(time: const TimeOfDay(hour: 8, minute: 0)),
      );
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
      _submitted = true;
      _error = null;
    });
    if (_nameController.text.trim().isEmpty ||
        _dosageController.text.trim().isEmpty) {
      setState(() => _error = 'Complétez le nom et le dosage du médicament.');
      return;
    }
    setState(() => _saving = true);

    try {
      final drafts = _schedules.map((s) {
        return ScheduleDraft(
          id: s.id,
          timeOfDayMinutes: s.time.hour * 60 + s.time.minute,
          recurrenceType: s.recurrenceType,
          weekdaysMask:
              s.recurrenceType == ScheduleRecurrenceType.specificWeekdays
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
      showMessage(context, 'Médicament et rappels enregistrés.');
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

  void _addSchedule(int hour) => setState(
    () => _schedules.add(
      _EditableSchedule(time: TimeOfDay(hour: hour, minute: 0)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.medicationId != null;
    final fmtDate = DateFormat('d MMM yyyy', 'fr_FR');
    bool isMissing(TextEditingController c) =>
        _submitted && c.text.trim().isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Modifier le médicament' : 'Nouveau médicament'),
      ),
      bottomNavigationBar: _loading
          ? null
          : BottomActionBar(
              child: PrimaryButton(
                label: 'Enregistrer les rappels',
                busyLabel: 'Enregistrement…',
                icon: Icons.check,
                busy: _saving,
                onPressed: _save,
              ),
            ),
      body: _loading
          ? const AppLoadingView()
          : PageList(
              children: [
                if (_error != null) ...[
                  Notice.error(_error!),
                  const SizedBox(height: 16),
                ],
                TextField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Nom du médicament *',
                    helperText: 'Comme sur la boîte. Exemple : Metformine',
                    errorText: isMissing(_nameController)
                        ? 'Recopiez le nom écrit sur la boîte.'
                        : null,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _dosageController,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: 'Dosage *',
                    helperText: 'Exemple : 500 mg, 10 mL',
                    errorText: isMissing(_dosageController)
                        ? 'Recopiez le dosage écrit sur la boîte.'
                        : null,
                  ),
                ),
                const SectionTitle('Forme'),
                MedicationFormChips(
                  value: _form,
                  onChanged: (f) => setState(() => _form = f),
                ),
                const SectionTitle('Horaires de prise'),
                for (var idx = 0; idx < _schedules.length; idx++) ...[
                  _buildScheduleCard(idx, _schedules[idx]),
                  const SizedBox(height: 12),
                ],
                Text(
                  'Ajouter un horaire',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final (label, hour) in const [
                      ('Matin', 8),
                      ('Midi', 12),
                      ('Soir', 20),
                    ])
                      ActionChip(
                        avatar: const Icon(Icons.add),
                        label: Text('$label, $hour h'),
                        onPressed: () => _addSchedule(hour),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                const MedicalDisclaimerBanner(
                  message:
                      'Vous pouvez adapter les heures (jeûne, travail, voyage). '
                      'Ne changez jamais la dose sans avis médical.',
                ),
                const SectionTitle('Durée et consignes'),
                TileGroup(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.calendar_today),
                      title: const Text('Début'),
                      subtitle: Text(fmtDate.format(_startDate)),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: () => _pickDate(isStart: true),
                    ),
                    ListTile(
                      leading: const Icon(Icons.event),
                      title: const Text('Fin'),
                      subtitle: Text(
                        _endDate == null
                            ? 'Traitement sans date de fin'
                            : fmtDate.format(_endDate!),
                      ),
                      trailing: _endDate == null
                          ? const Icon(Icons.edit_outlined)
                          : IconButton(
                              tooltip: 'Retirer la date de fin',
                              onPressed: () => setState(() => _endDate = null),
                              icon: const Icon(Icons.close),
                            ),
                      onTap: () => _pickDate(isStart: false),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _instructionsController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Consignes (facultatif)',
                    helperText: 'Exemple : au milieu du repas',
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildScheduleCard(int index, _EditableSchedule s) {
    const weekdayLabels = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    final text = Theme.of(context).textTheme;
    final timeStr =
        '${s.time.hour.toString().padLeft(2, '0')}:${s.time.minute.toString().padLeft(2, '0')}';

    return Card(
      key: ObjectKey(s),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      textStyle: text.headlineSmall,
                    ),
                    onPressed: () => _pickTime(s),
                    icon: const Icon(Icons.access_time),
                    label: Text(timeStr),
                  ),
                ),
                if (_schedules.length > 1)
                  IconButton(
                    tooltip: 'Supprimer l\'horaire de $timeStr',
                    onPressed: () => setState(() => _schedules.removeAt(index)),
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: s.doseQuantity,
              decoration: const InputDecoration(
                labelText: 'Quantité par prise',
                helperText: 'Exemple : 1, 1/2, 2 cuillères',
              ),
              onChanged: (v) => s.doseQuantity = v,
            ),
            const SizedBox(height: 12),
            Text('Quels jours ?', style: text.titleSmall),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final r in ScheduleRecurrenceType.values)
                  ChoiceChip(
                    selected: s.recurrenceType == r,
                    label: Text(r.labelFr),
                    onSelected: (_) => setState(() => s.recurrenceType = r),
                  ),
              ],
            ),
            if (s.recurrenceType ==
                ScheduleRecurrenceType.specificWeekdays) ...[
              const Divider(height: 24),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: List.generate(7, (i) {
                  final isoDay = i + 1;
                  return FilterChip(
                    selected: s.weekdays.contains(isoDay),
                    label: Text(weekdayLabels[i]),
                    onSelected: (selected) => setState(() {
                      if (selected) {
                        s.weekdays.add(isoDay);
                      } else {
                        s.weekdays.remove(isoDay);
                      }
                    }),
                  );
                }),
              ),
            ],
            if (s.recurrenceType == ScheduleRecurrenceType.intervalDays) ...[
              const SizedBox(height: 12),
              TextFormField(
                initialValue: s.intervalDays.toString(),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Tous les combien de jours ?',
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

/// Forme du médicament, tous les choix visibles d'un coup d'œil.
class MedicationFormChips extends StatelessWidget {
  const MedicationFormChips({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final MedicationForm? value;
  final ValueChanged<MedicationForm> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final f in MedicationForm.values)
        ChoiceChip(
          selected: value == f,
          label: Text(f.labelFr),
          onSelected: (_) => onChanged(f),
        ),
    ],
  );
}
