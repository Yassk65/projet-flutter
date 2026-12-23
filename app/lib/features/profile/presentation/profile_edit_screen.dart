import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/features/profile/domain/patient_profile.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';

class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  final _nameController = TextEditingController();
  final _birthYearController = TextEditingController();
  final _otherConditionController = TextEditingController();
  final _emergencyNameController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final Set<ChronicConditionCode> _selectedConditions = {};
  bool _hydrated = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _birthYearController.dispose();
    _otherConditionController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    super.dispose();
  }

  void _hydrate(PatientProfileEntity profile) {
    if (_hydrated) return;
    _hydrated = true;
    _nameController.text = profile.displayName;
    _birthYearController.text = profile.birthYear?.toString() ?? '';
    _emergencyNameController.text = profile.emergencyContactName ?? '';
    _emergencyPhoneController.text = profile.emergencyContactPhone ?? '';
    _selectedConditions.clear();
    for (final c in profile.conditions) {
      _selectedConditions.add(c.code);
      if (c.code == ChronicConditionCode.other && c.customLabel != null) {
        _otherConditionController.text = c.customLabel!;
      }
    }
  }

  Future<void> _save() async {
    setState(() {
      _error = null;
      _saving = true;
    });
    try {
      final repo = await ref.read(profileRepositoryProvider.future);
      final birthYear = _birthYearController.text.trim().isEmpty
          ? null
          : int.tryParse(_birthYearController.text.trim());
      if (_birthYearController.text.trim().isNotEmpty && birthYear == null) {
        setState(() {
          _saving = false;
          _error = 'Année de naissance invalide.';
        });
        return;
      }
      await repo.upsertPrimaryProfile(
        displayName: _nameController.text,
        birthYear: birthYear,
        emergencyContactName: _emergencyNameController.text,
        emergencyContactPhone: _emergencyPhoneController.text,
        conditions: _selectedConditions.toList(),
        otherConditionLabel: _otherConditionController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil mis à jour et chiffré.')),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Impossible d\'enregistrer le profil. Vérifiez vos champs.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(primaryProfileProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil patient')),
      body: profileAsync.when(
        loading: () => const AppLoadingView(),
        error: (_, _) => AppErrorView(
          message: 'Impossible de charger le profil.',
          onRetry: () => ref.invalidate(primaryProfileProvider),
        ),
        data: (profile) {
          if (profile != null) _hydrate(profile);
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nom ou prénom',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _birthYearController,
                keyboardType: TextInputType.number,
                maxLength: 4,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Année de naissance (facultatif)',
                  prefixIcon: Icon(Icons.cake_outlined),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Maladies suivies',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ChronicConditionCode.values.map((c) {
                  return FilterChip(
                    selected: _selectedConditions.contains(c),
                    label: Text(c.labelFr),
                    onSelected: (v) {
                      setState(() {
                        if (v) {
                          _selectedConditions.add(c);
                        } else {
                          _selectedConditions.remove(c);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              if (_selectedConditions.contains(ChronicConditionCode.other)) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _otherConditionController,
                  decoration: const InputDecoration(
                    labelText: 'Précisez (facultatif)',
                  ),
                ),
              ],
              const SizedBox(height: 16),
              TextField(
                controller: _emergencyNameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Contact d\'urgence — Nom',
                  prefixIcon: Icon(Icons.contact_emergency_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _emergencyPhoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Contact d\'urgence — Téléphone',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Text(
                  _error!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Enregistrer'),
              ),
            ],
          );
        },
      ),
    );
  }
}
