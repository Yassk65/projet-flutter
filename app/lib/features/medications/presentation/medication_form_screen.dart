import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/core/theme/app_theme.dart';
import 'package:sante_faso/core/widgets/sky.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';
import 'package:sante_faso/features/medications/presentation/intake_widgets.dart';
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

    return SkyPage(
      header: SkyHeader(
        back: true,
        title: isEdit ? 'Modifier le médicament' : 'Nouveau médicament',
        art: _form.code,
      ),
      children: _loading
          ? const [AppLoadingView()]
          : [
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
              MedicationFormGrid(
                value: _form,
                onChanged: (f) => setState(() => _form = f),
              ),
              const SectionTitle('Horaires de prise'),
              for (var idx = 0; idx < _schedules.length; idx++) ...[
                _buildScheduleCard(idx, _schedules[idx]),
                const SizedBox(height: 12),
              ],
              PageText(
                child: Text(
                  'Ajouter un horaire',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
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
              if (_error != null) ...[
                const SizedBox(height: 14),
                Notice.error(_error!),
              ],
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Enregistrer les rappels',
                busyLabel: 'Enregistrement…',
                icon: Icons.check,
                busy: _saving,
                onPressed: _save,
              ),
            ],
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
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    button: true,
                    label: 'Heure de la prise : $timeStr. Modifier',
                    excludeSemantics: true,
                    onTap: () => _pickTime(s),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(56, 62),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () => _pickTime(s),
                      child: Row(
                        children: [
                          const Icon(Icons.schedule, size: 26),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              timeStr,
                              style: text.headlineMedium,
                              textScaler: cappedScaler(context, 28, 40),
                            ),
                          ),
                          const Icon(Icons.edit_outlined, size: 24),
                        ],
                      ),
                    ),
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
              runSpacing: 8,
              children: [
                for (final r in ScheduleRecurrenceType.values)
                  ChoicePill(
                    selected: s.recurrenceType == r,
                    label: r.labelFr,
                    onSelected: (_) => setState(() => s.recurrenceType = r),
                  ),
              ],
            ),
            if (s.recurrenceType ==
                ScheduleRecurrenceType.specificWeekdays) ...[
              const Divider(height: 24),
              for (final row in const [
                [1, 2, 3, 4],
                [5, 6, 7],
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      for (var i = 0; i < 4; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: i >= row.length
                              ? const SizedBox.shrink()
                              : _DayCell(
                                  label: weekdayLabels[row[i] - 1],
                                  selected: s.weekdays.contains(row[i]),
                                  onTap: () => setState(() {
                                    if (!s.weekdays.remove(row[i])) {
                                      s.weekdays.add(row[i]);
                                    }
                                  }),
                                ),
                        ),
                      ],
                    ],
                  ),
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

/// Jour de la semaine : fond plein et coche quand il est choisi.
class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final ink = selected ? scheme.onPrimary : scheme.onSurface;
    return Semantics(
      container: true,
      button: true,
      checked: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? scheme.primary : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outline,
            width: AppTones.of(context).borderWidth,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 56,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 18,
                  child: selected
                      ? Icon(Icons.check, size: 18, color: ink)
                      : null,
                ),
                Flexible(
                  child: FittedBox(
                    child: Text(
                      label,
                      style: (selected ? text.titleSmall : text.bodyMedium)
                          ?.copyWith(color: ink),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Forme du médicament, choisie sur des dessins.
class MedicationFormGrid extends StatelessWidget {
  const MedicationFormGrid({
    super.key,
    required this.value,
    required this.onChanged,
    this.inCard = false,
  });

  final MedicationForm? value;
  final ValueChanged<MedicationForm> onChanged;

  /// Dans une carte blanche, les vignettes prennent un fond gris.
  final bool inCard;

  @override
  Widget build(BuildContext context) {
    const forms = MedicationForm.values;
    final scale = MediaQuery.textScalerOf(context).scale(17) / 17;
    final width = MediaQuery.sizeOf(context).width;
    final columns = scale <= 1.3
        ? 3
        : width / scale < 200
        ? 1
        : 2;
    return Column(
      children: [
        for (var i = 0; i < forms.length; i += columns) ...[
          if (i > 0) const SizedBox(height: 10),
          Row(
            children: [
              for (var c = 0; c < columns; c++) ...[
                if (c > 0) const SizedBox(width: 10),
                Expanded(child: _tile(context, forms[i + c])),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _tile(BuildContext context, MedicationForm form) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final sun = AppTones.of(context).isSun;
    final selected = value == form;
    return Semantics(
      container: true,
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: form.labelFr,
      excludeSemantics: true,
      onTap: () => onChanged(form),
      child: Material(
        color: inCard ? scheme.primaryContainer : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: selected
              ? BorderSide(color: scheme.primary, width: 3)
              : sun
              ? BorderSide(color: scheme.outline, width: 2)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onChanged(form),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 10, 6, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    children: [
                      MedicationArt(form, size: 60),
                      const SizedBox(height: 4),
                      Text(
                        form.labelFr,
                        textAlign: TextAlign.center,
                        textScaler: cappedScaler(context, 17, 29),
                        style: selected ? text.titleSmall : text.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              if (selected)
                Positioned(
                  top: 9,
                  right: 9,
                  child: CircleAvatar(
                    radius: 13,
                    backgroundColor: scheme.primary,
                    child: Icon(Icons.check, size: 18, color: scheme.onPrimary),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
