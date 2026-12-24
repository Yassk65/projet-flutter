import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sante_faso/core/providers/core_providers.dart';
import 'package:sante_faso/core/router/app_router.dart';
import 'package:sante_faso/core/theme/app_theme.dart';
import 'package:sante_faso/features/lock/domain/lock_state.dart';
import 'package:sante_faso/features/lock/presentation/lock_controller.dart';
import 'package:sante_faso/features/medications/presentation/medication_providers.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';
import 'package:sante_faso/l10n/app_localizations.dart';

class SanteFasoApp extends ConsumerStatefulWidget {
  const SanteFasoApp({super.key});

  @override
  ConsumerState<SanteFasoApp> createState() => _SanteFasoAppState();
}

class _SanteFasoAppState extends ConsumerState<SanteFasoApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = ref.read(lockControllerProvider.notifier);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      controller.onAppPaused();
    } else if (state == AppLifecycleState.resumed) {
      final profile = ref.read(primaryProfileProvider).value;
      controller.onAppResumed(profile?.autoLockSeconds ?? 60);
      if (profile != null &&
          ref.read(lockControllerProvider).status == AppGateStatus.unlocked) {
        ref.read(medicationRepositoryProvider.future).then((repo) {
          repo.reconcileAndSyncReminders(
            profileId: profile.id,
            missedDelayMinutes: profile.missedDelayMinutes,
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final sunMode = ref.watch(sunModeProvider);
    ref.listen<bool>(sunModeProvider, (_, active) {
      ref.read(deviceChannelProvider).setMaxBrightness(active);
    });

    return MaterialApp.router(
      title: 'SANTÉ+ FASO',
      debugShowCheckedModeBanner: false,
      theme: sunMode ? AppTheme.sun() : AppTheme.light(),
      darkTheme: AppTheme.dark(),
      // Réglage Android « Texte à contraste élevé ».
      highContrastTheme: AppTheme.sun(),
      themeMode: themeMode,
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr')],
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    );
  }
}
