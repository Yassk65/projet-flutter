import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sante_faso/core/widgets/bubble_nav_bar.dart';
import 'package:sante_faso/features/care_map/presentation/care_map_screen.dart';
import 'package:sante_faso/features/health_log/presentation/health_log_screen.dart';
import 'package:sante_faso/features/health_log/presentation/measurement_form_screen.dart';
import 'package:sante_faso/features/lock/domain/lock_state.dart';
import 'package:sante_faso/features/lock/presentation/lock_controller.dart';
import 'package:sante_faso/features/lock/presentation/lock_screen.dart';
import 'package:sante_faso/features/lock/presentation/onboarding_screen.dart';
import 'package:sante_faso/features/lock/presentation/splash_screen.dart';
import 'package:sante_faso/features/medications/presentation/battery_guide_screen.dart';
import 'package:sante_faso/features/medications/presentation/intake_history_screen.dart';
import 'package:sante_faso/features/medications/presentation/medication_form_screen.dart';
import 'package:sante_faso/features/medications/presentation/medications_screen.dart';
import 'package:sante_faso/features/medications/presentation/today_screen.dart';
import 'package:sante_faso/features/prescriptions/presentation/account_screen.dart';
import 'package:sante_faso/features/prescriptions/presentation/consents_screen.dart';
import 'package:sante_faso/features/prescriptions/presentation/prescription_review_screen.dart';
import 'package:sante_faso/features/prescriptions/presentation/scan_hub_screen.dart';
import 'package:sante_faso/features/profile/presentation/medical_references_screen.dart';
import 'package:sante_faso/features/profile/presentation/profile_edit_screen.dart';
import 'package:sante_faso/features/settings_export/presentation/legal_screen.dart';
import 'package:sante_faso/features/settings_export/presentation/more_screen.dart';
import 'package:sante_faso/l10n/app_localizations.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.listen<AppLockState>(lockControllerProvider, (_, _) {
    refreshNotifier.refresh();
  });
  ref.listen<bool>(splashDoneProvider, (_, _) => refreshNotifier.refresh());
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: '/today',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final gate = ref.read(lockControllerProvider).status;
      final loc = state.matchedLocation;

      if (gate == AppGateStatus.loading || !ref.read(splashDoneProvider)) {
        return loc == '/loading' ? null : '/loading';
      }
      if (gate == AppGateStatus.needsOnboarding) {
        return loc == '/onboarding' ? null : '/onboarding';
      }
      if (gate == AppGateStatus.locked) {
        return loc == '/lock' ? null : '/lock';
      }
      if (loc == '/loading' || loc == '/onboarding' || loc == '/lock') {
        return '/today';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/loading',
        pageBuilder: (_, state) => _fade(state, const SplashScreen()),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (_, state) => _fade(state, const OnboardingScreen()),
      ),
      GoRoute(
        path: '/lock',
        pageBuilder: (_, state) => _fade(state, const LockScreen()),
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (_, _) => const ProfileEditScreen(),
      ),
      GoRoute(
        path: '/medical-references',
        builder: (_, _) => const MedicalReferencesScreen(),
      ),
      GoRoute(path: '/legal', builder: (_, _) => const LegalScreen()),
      GoRoute(
        path: '/battery-guide',
        builder: (_, _) => const BatteryGuideScreen(),
      ),
      GoRoute(
        path: '/medications/new',
        builder: (_, _) => const MedicationFormScreen(),
      ),
      GoRoute(
        path: '/medications/edit/:id',
        builder: (_, state) =>
            MedicationFormScreen(medicationId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/medications/history',
        builder: (_, state) => IntakeHistoryScreen(
          medicationId: state.uri.queryParameters['medicationId'],
        ),
      ),
      GoRoute(
        path: '/health-log/new',
        builder: (_, state) => MeasurementFormScreen(
          initialTypeCode: state.uri.queryParameters['type'],
        ),
      ),
      GoRoute(path: '/scan', builder: (_, _) => const ScanHubScreen()),
      GoRoute(
        path: '/scan/review/:id',
        builder: (_, state) => PrescriptionReviewScreen(
          prescriptionId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(path: '/account', builder: (_, _) => const AccountScreen()),
      GoRoute(path: '/consents', builder: (_, _) => const ConsentsScreen()),
      StatefulShellRoute.indexedStack(
        pageBuilder: (_, state, navigationShell) => _fade(
          state,
          _MainNavigationShell(navigationShell: navigationShell),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/today', builder: (_, _) => const TodayScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/medications',
                builder: (_, _) => const MedicationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/health-log',
                builder: (_, _) => const HealthLogScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/map', builder: (_, _) => const CareMapScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/more', builder: (_, _) => const MoreScreen()),
            ],
          ),
        ],
      ),
    ],
  );
});

/// Fondu entre l'ouverture, le verrouillage et l'accueil.
Page<void> _fade(GoRouterState state, Widget child) => CustomTransitionPage(
  key: state.pageKey,
  transitionDuration: const Duration(milliseconds: 380),
  transitionsBuilder: (_, animation, _, child) => FadeTransition(
    opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
    child: child,
  ),
  child: child,
);

class _MainNavigationShell extends StatelessWidget {
  const _MainNavigationShell({required this.navigationShell});

  /// Largeur (dp) à partir de laquelle la barre du bas devient un rail latéral
  /// (tablettes et téléphones en paysage).
  static const double _railBreakpoint = 600;

  final StatefulNavigationShell navigationShell;

  void _goTo(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final destinations = [
      (icon: Icons.home_outlined, selected: Icons.home, label: l10n.navToday),
      (
        icon: Icons.medication_outlined,
        selected: Icons.medication,
        label: l10n.navMedications,
      ),
      (
        icon: Icons.favorite_outline,
        selected: Icons.favorite,
        label: l10n.navHealthLog,
      ),
      (icon: Icons.place_outlined, selected: Icons.place, label: l10n.navMap),
      (icon: Icons.person_outline, selected: Icons.person, label: l10n.navMore),
    ];

    if (MediaQuery.sizeOf(context).width >= _railBreakpoint) {
      return Scaffold(
        body: SafeArea(
          top: false,
          bottom: false,
          child: Row(
            children: [
              // Défilement : cinq entrées ne tiennent pas sur un écran très bas.
              LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: NavigationRail(
                        selectedIndex: navigationShell.currentIndex,
                        onDestinationSelected: _goTo,
                        labelType: NavigationRailLabelType.all,
                        destinations: [
                          for (final d in destinations)
                            NavigationRailDestination(
                              icon: Icon(d.icon),
                              selectedIcon: Icon(d.selected),
                              label: Text(d.label),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(child: navigationShell),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: BubbleNavBar(
        destinations: destinations,
        selectedIndex: navigationShell.currentIndex,
        onSelected: _goTo,
      ),
    );
  }
}
