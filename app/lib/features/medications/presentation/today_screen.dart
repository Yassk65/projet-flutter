import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/providers/core_providers.dart';
import 'package:sante_faso/core/widgets/scene.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/core/widgets/sky.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
import 'package:sante_faso/features/medications/presentation/intake_widgets.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';
import 'package:sante_faso/features/medications/presentation/medication_providers.dart';
import 'package:sante_faso/features/medications/presentation/today_shortcuts.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    // Garde « dans 25 min » exact tant que l'écran reste ouvert.
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  Future<void> _reconcile() async {
    final profile = ref.read(primaryProfileProvider).value;
    if (profile == null) return;
    final repo = await ref.read(medicationRepositoryProvider.future);
    await repo.reconcileAndSyncReminders(
      profileId: profile.id,
      missedDelayMinutes: profile.missedDelayMinutes,
    );
    ref.invalidate(notificationPermissionStatusProvider);
  }

  Future<void> _reset(IntakeLogEntity intake) async {
    final repo = await ref.read(medicationRepositoryProvider.future);
    await repo.resetIntake(intake.id);
    await _reconcile();
  }

  Future<void> _markTaken(IntakeLogEntity intake) async {
    HapticFeedback.mediumImpact();
    final repo = await ref.read(medicationRepositoryProvider.future);
    await repo.markIntakeTaken(intake.id);
    await _reconcile();
    if (!mounted) return;
    showMessage(
      context,
      '${intake.medicationName} : pris.',
      onUndo: () => _reset(intake),
    );
  }

  Future<void> _markSkipped(IntakeLogEntity intake) async {
    final repo = await ref.read(medicationRepositoryProvider.future);
    await repo.markIntakeSkipped(intake.id);
    await _reconcile();
    if (!mounted) return;
    showMessage(
      context,
      '${intake.medicationName} : noté « Non pris ».',
      onUndo: () => _reset(intake),
    );
  }

  Future<void> _snooze(IntakeLogEntity intake) async {
    final minutes = await showAppSheet<int>(
      context,
      title: 'Reporter la prise',
      subtitle: 'Dans combien de temps voulez-vous être rappelé ?',
      children: (ctx) => [
        for (final m in const [10, 30, 60]) ...[
          SecondaryButton(
            onPressed: () => Navigator.of(ctx).pop(m),
            label: m == 60 ? 'Dans 1 heure' : 'Dans $m minutes',
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
    if (minutes == null) return;
    final repo = await ref.read(medicationRepositoryProvider.future);
    await repo.snoozeIntake(intake.id, minutes: minutes);
    await _reconcile();
    if (!mounted) return;
    showMessage(
      context,
      'Rappel reporté de $minutes minutes.',
      onUndo: () => _reset(intake),
    );
  }

  /// Une prise ne connaît que l'identifiant de son médicament.
  MedicationForm _formOf(IntakeLogEntity intake) {
    final meds = ref.read(medicationsListProvider).value ?? const [];
    for (final med in meds) {
      if (med.id == intake.medicationId) return med.form;
    }
    return MedicationForm.other;
  }

  /// Réponse ou correction pour une prise de la liste.
  Future<void> _openIntake(IntakeLogEntity intake) async {
    final open = isOpenIntake(intake);
    final action = await showAppSheet<Future<void> Function(IntakeLogEntity)>(
      context,
      title: intake.medicationName,
      leading: MedicationTile(_formOf(intake), size: 60),
      subtitle:
          '${formatTime(intake.scheduledAt)} · ${intake.dosageText} · Quantité : ${intake.doseQuantityText}',
      children: (ctx) => [
        if (intake.status != IntakeStatus.taken)
          PrimaryButton(
            label: 'Pris',
            icon: Icons.check,
            onPressed: () => Navigator.of(ctx).pop(_markTaken),
          ),
        if (open) ...[
          const SizedBox(height: 10),
          SecondaryButton(
            onPressed: () => Navigator.of(ctx).pop(_snooze),
            icon: Icons.snooze,
            label: 'Reporter',
          ),
        ],
        if (intake.status != IntakeStatus.skipped &&
            intake.status != IntakeStatus.taken) ...[
          const SizedBox(height: 10),
          SecondaryButton(
            onPressed: () => Navigator.of(ctx).pop(_markSkipped),
            icon: Icons.close,
            label: 'Non pris',
          ),
        ],
        if (intake.status == IntakeStatus.taken ||
            intake.status == IntakeStatus.skipped) ...[
          const SizedBox(height: 10),
          SecondaryButton(
            onPressed: () => Navigator.of(ctx).pop(_reset),
            icon: Icons.undo,
            label: 'Annuler cette réponse',
          ),
        ],
      ],
    );
    await action?.call(intake);
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(primaryProfileProvider).value;
    final intakes = ref.watch(todayIntakesProvider);
    final permission = ref.watch(notificationPermissionStatusProvider).value;
    final upcoming = nextDoseSentence(
      ref.watch(medicationsListProvider).value ?? const [],
      DateTime.now(),
    );
    final list = intakes.value ?? const <IntakeLogEntity>[];
    final next = nextIntakes(list);

    return SkyPage(
      onRefresh: _reconcile,
      header: SkyHeader(
        title: profile == null ? 'Bonjour' : 'Bonjour ${profile.displayName}',
        titleStyle: Theme.of(context).textTheme.titleLarge,
        subtitle: DateFormat('EEEE d MMMM', 'fr_FR').format(DateTime.now()),
        actions: [
          const SunModeButton(),
          SkyIconButton(
            tooltip: 'Actualiser les rappels',
            icon: Icons.refresh,
            onPressed: _reconcile,
          ),
        ],
        flush: next.isNotEmpty,
        childInset: next.isEmpty ? 20 : 0,
        panel: next.isEmpty
            ? null
            : NextIntakePanel(
                intakes: next,
                formOf: _formOf,
                onTaken: _markTaken,
                onSnooze: _snooze,
                onSkipped: _markSkipped,
              ),
        child: next.isEmpty
            ? _buildSkyMessage(intakes, upcoming)
            : NextIntakeSky(intakes: next),
      ),
      children: [
        if (permission != null && !permission.isFullyOperational)
          Notice(
            tone: Tone.danger,
            icon: Icons.notifications_off_outlined,
            title: permission.notificationsEnabled
                ? 'Vos rappels peuvent arriver en retard'
                : 'Vos rappels sont bloqués',
            message: permission.notificationsEnabled
                ? 'Autorisez les alarmes exactes pour être prévenu à l\'heure.'
                : 'Autorisez les notifications pour être prévenu de vos prises.',
            actions: [
              FilledButton(
                onPressed: () async {
                  await ref
                      .read(notificationServiceProvider)
                      .requestPermissions();
                  await _reconcile();
                },
                child: const Text('Autoriser'),
              ),
              OutlinedButton(
                onPressed: () => context.push('/battery-guide'),
                child: const Text('Aide batterie'),
              ),
            ],
          ),
        const SizedBox(height: 4),
        const QuickActions(),
        if (list.isNotEmpty) ..._buildDay(list, next),
        const SectionTitle('Mes proches'),
        LovedOneCard(
          name: profile?.emergencyContactName,
          phone: profile?.emergencyContactPhone,
        ),
      ],
    );
  }

  /// Ce que dit le ciel quand il n'y a pas de prochaine prise.
  Widget _buildSkyMessage(
    AsyncValue<List<IntakeLogEntity>> intakes,
    String? upcoming,
  ) {
    final ink = SkyTones.of(context).ink;
    if (intakes.hasError && !intakes.hasValue) {
      return StateMessage(
        icon: Icons.error_outline,
        title: 'Impossible de charger les prises du jour.',
        color: ink,
        inset: 0,
        announce: true,
        actions: [
          PrimaryButton(
            label: 'Réessayer',
            icon: Icons.refresh,
            onPressed: () => ref.invalidate(todayIntakesProvider),
          ),
        ],
      );
    }
    if (!intakes.hasValue) {
      return StateMessage(
        icon: Icons.schedule,
        title: 'Calcul des prises du jour…',
        color: ink,
        inset: 0,
      );
    }
    if (intakes.requireValue.isNotEmpty) {
      return StateMessage(
        icon: Icons.check,
        scene: Scenes.repos,
        title: 'Rien d\'autre à prendre aujourd\'hui',
        message:
            upcoming ??
            'Toutes les prises du jour sont passées ou ont une réponse.',
        color: ink,
        inset: 0,
      );
    }
    if (upcoming != null) {
      return StateMessage(
        icon: Icons.check,
        scene: Scenes.repos,
        title: 'Rien à prendre aujourd\'hui',
        message: upcoming,
        color: ink,
        inset: 0,
      );
    }
    return StateMessage(
      icon: Icons.medication_outlined,
      scene: Scenes.medicaments,
      title: 'Aucune prise prévue aujourd\'hui',
      message:
          'Ajoutez un médicament pour recevoir un rappel à chaque prise, '
          'même sans internet.',
      color: ink,
      inset: 0,
      actions: [
        PrimaryButton(
          label: 'Ajouter un médicament',
          icon: Icons.add,
          onPressed: () => context.push('/medications/new'),
        ),
      ],
    );
  }

  List<Widget> _buildDay(
    List<IntakeLogEntity> intakes,
    List<IntakeLogEntity> next,
  ) {
    final others = intakes.where((i) => !next.contains(i)).toList();
    return [
      SectionTitle(
        'Prises du jour',
        trailing: TextButton.icon(
          onPressed: () => context.push('/medications/history'),
          icon: const Icon(Icons.history),
          label: const Text('Historique'),
        ),
      ),
      DayProgressCard(intakes: intakes),
      const SizedBox(height: 12),
      if (intakes.any((i) => i.status == IntakeStatus.missed)) ...[
        const Notice(
          tone: Tone.attention,
          title: 'Une prise a été oubliée',
          message:
              'Ne doublez jamais la dose suivante sans l\'avis d\'un médecin '
              'ou d\'un pharmacien.',
        ),
        const SizedBox(height: 12),
      ],
      if (others.isNotEmpty)
        IntakeTimeline(intakes: others, formOf: _formOf, onTap: _openIntake),
    ];
  }
}
