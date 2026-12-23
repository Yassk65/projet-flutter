import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';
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
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                MedicalDisclaimerBanner(
                  message:
                      p.aiDisclaimerText ??
                      'Explication pédagogique NON VÉRIFIÉE générée par IA. '
                          'Comparez chaque champ à votre photo avant toute validation et consultez un médecin ou un pharmacien.',
                ),
                const SizedBox(height: 12),
                // Photo zoomable de l'ordonnance pour comparaison directe
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                        child: Row(
                          children: [
                            const Icon(Icons.zoom_in),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Photo originale (pincez pour zoomer et comparer)',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_decryptedPhoto != null)
                        SizedBox(
                          height: 240,
                          width: double.infinity,
                          child: InteractiveViewer(
                            minScale: 1.0,
                            maxScale: 5.0,
                            child: Image.memory(
                              _decryptedPhoto!,
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => const Center(
                                child: Text('Aperçu image non affichable.'),
                              ),
                            ),
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Photo locale indisponible.',
                            style: TextStyle(color: scheme.error),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (p.aiSummary != null) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Chip(
                                label: const Text('IA — Non vérifiée'),
                                backgroundColor: scheme.secondaryContainer,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(p.aiSummary!),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                Text(
                  'Médicaments à valider un par un (${p.items.length})',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                if (p.items.isEmpty)
                  const AppEmptyView(
                    icon: Icons.warning_amber_outlined,
                    title: 'Aucun médicament extrait',
                    subtitle:
                        'La photo était peut-être floue. Ajoutez vos médicaments manuellement en lisant votre ordonnance.',
                  )
                else
                  for (final item in p.items) ...[
                    _ReviewItemCard(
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
}

class _ReviewItemCard extends ConsumerStatefulWidget {
  const _ReviewItemCard({
    required this.prescriptionId,
    required this.item,
    required this.onValidated,
  });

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
    if (_times.isEmpty) {
      setState(
        () => _error =
            'Ajoutez et confirmez au moins un horaire de prise avant de valider.',
      );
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
        form: MedicationForm.tablet,
        instructions: _instructionsController.text,
        startDate: DateTime.now(),
        schedules: _times
            .map((t) => ScheduleDraft(timeOfDayMinutes: t.hour * 60 + t.minute))
            .toList(),
        missedDelayMinutes: profile.missedDelayMinutes,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Médicament validé et rappels programmés.'),
        ),
      );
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

  Widget _checkBadge(BuildContext context, bool show) {
    if (!show) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'À vérifier face à la photo',
        style: TextStyle(
          color: scheme.onErrorContainer,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item.isUserValidated
                      ? 'Validé et ajouté aux rappels'
                      : 'En attente de votre validation',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: item.isUserValidated
                        ? scheme.primary
                        : scheme.secondary,
                  ),
                ),
                Icon(
                  item.isUserValidated ? Icons.check_circle : Icons.edit_note,
                  color: item.isUserValidated
                      ? scheme.primary
                      : scheme.secondary,
                ),
              ],
            ),
            if (item.pedagogicalExplanation != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Explication pédagogique (non vérifiée)',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(item.pedagogicalExplanation!),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            _checkBadge(
              context,
              item.needsCheck('name') || _nameController.text.trim().isEmpty,
            ),
            TextField(
              controller: _nameController,
              enabled: !item.isUserValidated,
              decoration: InputDecoration(
                labelText: 'Nom du médicament *',
                hintText: item.needsCheck('name') ? 'À vérifier' : null,
              ),
            ),
            const SizedBox(height: 12),
            _checkBadge(
              context,
              item.needsCheck('dosage') ||
                  _dosageController.text.trim().isEmpty,
            ),
            TextField(
              controller: _dosageController,
              enabled: !item.isUserValidated,
              decoration: InputDecoration(
                labelText: 'Dosage *',
                hintText: item.needsCheck('dosage') ? 'À vérifier' : null,
              ),
            ),
            const SizedBox(height: 12),
            if (item.extractedFrequency != null || item.needsCheck('frequency'))
              Text(
                'Fréquence lue : ${item.extractedFrequency ?? 'À vérifier (illisible)'}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (item.extractedDuration != null)
              Text('Durée lue : ${item.extractedDuration}'),
            const SizedBox(height: 10),
            TextField(
              controller: _instructionsController,
              enabled: !item.isUserValidated,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Consignes (facultatif)',
              ),
            ),
            const SizedBox(height: 14),
            _checkBadge(context, item.needsCheck('frequency') || _times.isEmpty),
            Text(
              'Horaires confirmés par vous :',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            if (_times.isEmpty)
              Text(
                'Aucun horaire prérempli (fréquence ambiguë ou à vérifier). Ajoutez vos horaires manuellement.',
                style: TextStyle(color: scheme.onSurfaceVariant),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (var i = 0; i < _times.length; i++)
                    InputChip(
                      label: Text(
                        '${_times[i].hour.toString().padLeft(2, '0')}:${_times[i].minute.toString().padLeft(2, '0')}',
                      ),
                      onDeleted: item.isUserValidated
                          ? null
                          : () => setState(() => _times.removeAt(i)),
                    ),
                ],
              ),
            if (!item.isUserValidated) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _addTime,
                icon: const Icon(Icons.add_alarm),
                label: const Text('Ajouter un horaire'),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: TextStyle(
                    color: scheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _confirmAndCreate,
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(
                    _saving
                        ? 'Validation…'
                        : 'J\'ai vérifié — Créer le rappel',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
