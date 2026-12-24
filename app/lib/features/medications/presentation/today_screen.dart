import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/providers/core_providers.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
import 'package:sante_faso/features/medications/presentation/intake_widgets.dart';
import 'package:sante_faso/features/medications/domain/medication_entities.dart';
import 'package:sante_faso/features/medications/presentation/medication_providers.dart';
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
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(m),
            child: Text(m == 60 ? 'Dans 1 heure' : 'Dans $m minutes'),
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

  /// Réponse ou correction pour une prise de la liste.
  Future<void> _openIntake(IntakeLogEntity intake) async {
    final open = isOpenIntake(intake);
    final action = await showAppSheet<Future<void> Function(IntakeLogEntity)>(
      context,
      title: intake.medicationName,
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
          OutlinedButton.icon(
            onPressed: () => Navigator.of(ctx).pop(_snooze),
            icon: const Icon(Icons.snooze),
            label: const Text('Reporter'),
          ),
        ],
        if (intake.status != IntakeStatus.skipped &&
            intake.status != IntakeStatus.taken) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(ctx).pop(_markSkipped),
            icon: const Icon(Icons.close),
            label: const Text('Non pris'),
          ),
        ],
        if (intake.status == IntakeStatus.taken ||
            intake.status == IntakeStatus.skipped) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(ctx).pop(_reset),
            icon: const Icon(Icons.undo),
            label: const Text('Annuler cette réponse'),
          ),
        ],
      ],
    );
    await action?.call(intake);
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(primaryProfileProvider).value;
    final intakesAsync = ref.watch(todayIntakesProvider);
    final permission = ref.watch(notificationPermissionStatusProvider).value;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Aujourd'hui"),
        actions: [
          const SunModeButton(),
          IconButton(
            tooltip: 'Actualiser les rappels',
            onPressed: _reconcile,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _reconcile,
        child: PageList(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (profile != null)
              Text('Bonjour ${profile.displayName}', style: text.headlineSmall),
            Text(
              DateFormat('EEEE d MMMM', 'fr_FR').format(DateTime.now()),
              style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            if (permission != null && !permission.isFullyOperational) ...[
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
              const SizedBox(height: 16),
            ],
            ...intakesAsync.when(
              loading: () => const [
                AppLoadingView(message: 'Calcul des prises du jour…'),
              ],
              error: (_, _) => [
                AppErrorView(
                  message: 'Impossible de charger les prises du jour.',
                  onRetry: () => ref.invalidate(todayIntakesProvider),
                ),
              ],
              data: _buildDay,
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => context.push('/scan'),
              icon: const Icon(Icons.document_scanner_outlined),
              label: const Text('Scanner une ordonnance'),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildDay(List<IntakeLogEntity> intakes) {
    final upcoming = nextDoseSentence(
      ref.watch(medicationsListProvider).value ?? const [],
      DateTime.now(),
    );
    if (intakes.isEmpty && upcoming != null) {
      return [
        Notice(
          tone: Tone.info,
          icon: Icons.event_available,
          title: 'Rien à prendre aujourd\'hui',
          message: upcoming,
        ),
      ];
    }
    if (intakes.isEmpty) {
      return [
        AppEmptyView(
          icon: Icons.medication_outlined,
          title: 'Aucune prise prévue aujourd\'hui',
          subtitle: 'Ajoutez un médicament pour recevoir un rappel à chaque prise, même sans internet.',
          actionLabel: 'Ajouter un médicament',
          onAction: () => context.push('/medications/new'),
        ),
      ];
    }

    final next = nextIntakes(intakes);
    final others = intakes.where((i) => !next.contains(i)).toList();
    return [
      if (next.isEmpty)
        Notice(
          tone: Tone.success,
          title: 'Rien d\'autre à prendre aujourd\'hui',
          message:
              upcoming ??
              'Toutes les prises du jour sont passées ou ont une réponse.',
        )
      else
        NextIntakePanel(
          intakes: next,
          onTaken: _markTaken,
          onSnooze: _snooze,
          onSkipped: _markSkipped,
        ),
      SectionTitle(
        'Prises du jour',
        trailing: TextButton.icon(
          onPressed: () => context.push('/medications/history'),
          icon: const Icon(Icons.history),
          label: const Text('Historique'),
        ),
      ),
      DayBand(intakes: intakes),
      if (intakes.any((i) => i.status == IntakeStatus.missed)) ...[
        const SizedBox(height: 14),
        const Notice(
          tone: Tone.attention,
          title: 'Une prise a été oubliée',
          message: 'Ne doublez jamais la dose suivante sans l\'avis d\'un médecin ou d\'un pharmacien.',
        ),
      ],
      if (others.isNotEmpty) ...[
        const SizedBox(height: 14),
        TileGroup(
          children: [
            for (final intake in others)
              IntakeTile(intake: intake, onTap: () => _openIntake(intake)),
          ],
        ),
      ],
    ];
  }
}
