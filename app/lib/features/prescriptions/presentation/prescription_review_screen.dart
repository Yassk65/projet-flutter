import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';
import 'package:sante_faso/features/medications/presentation/medication_form_screen.dart';
import 'package:sante_faso/features/prescriptions/domain/prescription_entities.dart';
import 'package:sante_faso/features/prescriptions/presentation/prescription_providers.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';

/// Écran de comparaison photo zoomable + champs modifiables médicament par médicament.
/// Aucun rappel n'est créé tant que le patient n'a pas relu, corrigé et validé chaque médicament.
class PrescriptionReviewScreen extends ConsumerStatefulWidget {
  const PrescriptionReviewScreen({super.key, required this.prescriptionId});

  final String prescriptionId;

  @override
  ConsumerState<PrescriptionReviewScreen> createState() =>
      _PrescriptionReviewScreenState();
}

class _PrescriptionReviewScreenState
    extends ConsumerState<PrescriptionReviewScreen> {
  PrescriptionEntity? _prescription;
  Uint8List? _decryptedPhoto;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = await ref.read(prescriptionRepositoryProvider.future);
      final p = await repo.getPrescriptionById(widget.prescriptionId);
      if (p == null) {
        if (mounted) {
          setState(() {
            _loading = false;
            _error = 'Ordonnance introuvable.';
          });
        }
        return;
      }
      Uint8List? photo;
      if (p.encryptedImagePath != null) {
        try {
          photo = await repo.loadDecryptedPhotoBytes(p.encryptedImagePath!);
        } catch (_) {
          photo = null;
        }
      }
      if (!mounted) return;
      setState(() {
        _prescription = p;
        _decryptedPhoto = photo;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Impossible de charger l\'ordonnance.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _prescription;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Relecture et validation')),
      body: _loading
          ? const AppLoadingView(message: 'Déchiffrement local de la photo…')
          : _error != null || p == null
          ? AppErrorView(
              message: _error ?? 'Ordonnance introuvable.',
              onRetry: _load,
            )
          : PageList(
              children: [
                Text(
                  'Comparez chaque ligne à votre photo. Aucun rappel n\'est créé sans votre validation.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 12),
                if (_decryptedPhoto != null) ...[
                  Semantics(
                    label: 'Photo de votre ordonnance',
                    image: true,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: ColoredBox(
                        color: scheme.surfaceContainerHighest,
                        child: SizedBox(
                          height: 240,
                          width: double.infinity,
                          child: _photo(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _openPhoto,
                      icon: const Icon(Icons.zoom_in),
                      label: const Text('Agrandir la photo'),
                    ),
                  ),
                ] else
                  const Notice.error('Photo introuvable sur ce téléphone.'),
                const SizedBox(height: 14),
                MedicalDisclaimerBanner(
                  message:
                      p.aiDisclaimerText ??
                      'Lecture automatique non vérifiée. '
                          'En cas de doute, demandez à un médecin ou à un pharmacien.',
                ),
                if (p.aiSummary != null) ...[
                  const SizedBox(height: 14),
                  Notice(
                    tone: Tone.neutral,
                    title: 'Résumé automatique, non vérifié',
                    message: p.aiSummary!,
                  ),
                ],
                SectionTitle('Médicaments à valider (${p.items.length})'),
                if (p.items.isEmpty)
                  AppEmptyView(
                    icon: Icons.image_search_outlined,
                    title: 'Aucun médicament lu',
                    subtitle: 'La photo est peut-être floue. Reprenez-la, ou ajoutez vos médicaments à la main.',
                    actionLabel: 'Ajouter un médicament',
                    onAction: () => context.push('/medications/new'),
                  )
                else
                  for (final (index, item) in p.items.indexed) ...[
                    _ReviewItemCard(
                      key: ValueKey(item.id),
                      position: '${index + 1} sur ${p.items.length}',
                      prescriptionId: p.id,
                      item: item,
                      onValidated: _load,
                    ),
                    const SizedBox(height: 14),
                  ],
              ],
            ),
    );
  }

  Widget _photo() => Image.memory(
    _decryptedPhoto!,
    fit: BoxFit.contain,
    errorBuilder: (_, _, _) => const Center(child: Text('Aperçu impossible.')),
  );

  /// Zoom en plein écran : pincer dans la page gênait le défilement.
  Future<void> _openPhoto() => showDialog<void>(
    context: context,
    builder: (ctx) => Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(title: const Text('Photo de l\'ordonnance')),
        body: InteractiveViewer(
          maxScale: 6,
          child: SizedBox.expand(child: _photo()),
        ),
      ),
    ),
  );
}

class _ReviewItemCard extends ConsumerStatefulWidget {
  const _ReviewItemCard({
    super.key,
    required this.position,
    required this.prescriptionId,
    required this.item,
    required this.onValidated,
  });

  final String position;
  final String prescriptionId;
  final PrescriptionItemEntity item;
  final VoidCallback onValidated;

  @override
  ConsumerState<_ReviewItemCard> createState() => _ReviewItemCardState();
}

class _ReviewItemCardState extends ConsumerState<_ReviewItemCard> {
  late final TextEditingController _nameController;
  late final TextEditingController _dosageController;
  late final TextEditingController _instructionsController;
  late final List<TimeOfDay> _times;

  /// L'API ne renvoie pas la forme : le patient la choisit lui-même.
  MedicationForm? _form;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.item.validatedName ?? widget.item.extractedName ?? '',
    );
    _dosageController = TextEditingController(
      text: widget.item.validatedDosage ?? widget.item.extractedDosage ?? '',
    );
    _instructionsController = TextEditingController(
      text: widget.item.extractedInstructions ?? '',
    );
    // Si fréquence ambiguë, suggestedTimesMinutes est vide => rien n'est prérempli !
    _times = widget.item.suggestedTimesMinutes
        .map((m) => TimeOfDay(hour: m ~/ 60, minute: m % 60))
        .toList();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  Future<void> _addTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child ?? const SizedBox.shrink(),
      ),
    );
    if (picked != null) {
      setState(() => _times.add(picked));
    }
  }

  Future<void> _confirmAndCreate() async {
    final profile = ref.read(primaryProfileProvider).value;
    if (profile == null) return;
    final form = _form;
    final problem = _nameController.text.trim().isEmpty
        ? 'Écrivez le nom du médicament.'
        : _dosageController.text.trim().isEmpty
        ? 'Écrivez le dosage.'
        : form == null
        ? 'Choisissez la forme du médicament.'
        : _times.isEmpty
        ? 'Ajoutez au moins un horaire de prise.'
        : null;
    if (problem != null || form == null) {
      setState(() => _error = problem);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final repo = await ref.read(prescriptionRepositoryProvider.future);
      await repo.validateItemAndCreateMedication(
        profileId: profile.id,
        prescriptionId: widget.prescriptionId,
        itemId: widget.item.id,
        name: _nameController.text,
        dosageText: _dosageController.text,
        form: form,
        instructions: _instructionsController.text,
        startDate: DateTime.now(),
        schedules: _times
            .map((t) => ScheduleDraft(timeOfDayMinutes: t.hour * 60 + t.minute))
            .toList(),
        missedDelayMinutes: profile.missedDelayMinutes,
      );
      if (!mounted) return;
      showMessage(context, 'Médicament validé, rappels programmés.');
      widget.onValidated();
    } on AppFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.userMessage;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Impossible de valider ce médicament.';
      });
    }
  }

  static const _toCheck = Padding(
    padding: EdgeInsets.only(bottom: 8),
    child: StatusBadge(
      tone: Tone.attention,
      icon: Icons.visibility_outlined,
      label: 'À vérifier sur la photo',
    ),
  );

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final text = Theme.of(context).textTheme;

    if (item.isUserValidated) return _buildValidated(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Médicament ${widget.position}', style: text.titleMedium),
            const SizedBox(height: 14),
            if (item.needsCheck('name') || _nameController.text.trim().isEmpty)
              _toCheck,
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nom du médicament *',
              ),
            ),
            const SizedBox(height: 14),
            if (item.needsCheck('dosage') ||
                _dosageController.text.trim().isEmpty)
              _toCheck,
            TextField(
              controller: _dosageController,
              decoration: const InputDecoration(labelText: 'Dosage *'),
            ),
            const SizedBox(height: 14),
            Text('Forme *', style: text.titleSmall),
            const SizedBox(height: 4),
            MedicationFormChips(
              value: _form,
              onChanged: (f) => setState(() => _form = f),
            ),
            const SizedBox(height: 14),
            Text('Horaires de prise *', style: text.titleSmall),
            const SizedBox(height: 4),
            Text(
              'Lu sur l\'ordonnance : ${item.extractedFrequency ?? 'fréquence illisible'}'
              '${item.extractedDuration == null ? '' : ', ${item.extractedDuration}'}',
              style: text.bodyMedium,
            ),
            const SizedBox(height: 8),
            if (item.needsCheck('frequency') || _times.isEmpty) _toCheck,
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (var i = 0; i < _times.length; i++)
                  InputChip(
                    label: Text(_formatTime(_times[i])),
                    deleteButtonTooltipMessage:
                        'Retirer ${_formatTime(_times[i])}',
                    onDeleted: () => setState(() => _times.removeAt(i)),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.add),
                  label: const Text('Ajouter un horaire'),
                  onPressed: _addTime,
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _instructionsController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Consignes (facultatif)',
              ),
            ),
            if (item.pedagogicalExplanation != null) ...[
              const SizedBox(height: 14),
              Notice(
                tone: Tone.neutral,
                title: 'Explication automatique, non vérifiée',
                message: item.pedagogicalExplanation!,
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 14),
              Notice.error(_error!),
            ],
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'J\'ai vérifié, créer le rappel',
              busyLabel: 'Création du rappel…',
              icon: Icons.check,
              busy: _saving,
              onPressed: _confirmAndCreate,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildValidated(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const StatusBadge(
              tone: Tone.success,
              icon: Icons.check_circle,
              label: 'Validé, rappels créés',
            ),
            const SizedBox(height: 8),
            Text(_nameController.text, style: text.titleLarge),
            Text(_dosageController.text, style: text.bodyLarge),
          ],
        ),
      ),
    );
  }

  static String _formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}
