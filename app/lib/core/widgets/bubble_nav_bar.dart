import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/theme/app_theme.dart';

typedef NavDestination = ({IconData icon, IconData selected, String label});

/// Barre du bas faite de bulles indépendantes : il n'y a pas de fond commun.
///
/// Chaque destination a sa propre bulle. Celle qu'on choisit se déroule en
/// pastille et dévoile son nom, pendant que la précédente s'enroule en cercle.
/// Le nom des autres reste annoncé par TalkBack et visible par appui long.
class BubbleNavBar extends StatefulWidget {
  const BubbleNavBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<NavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  State<BubbleNavBar> createState() => _BubbleNavBarState();
}

class _BubbleNavBarState extends State<BubbleNavBar>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: 1,
  );

  /// Ouverture de chaque bulle (0 : cercle, 1 : pastille) au début du
  /// mouvement. Leur somme reste 1 : la largeur totale ne bouge jamais, même
  /// si on change d'avis en cours de route.
  late List<double> _from = [
    for (var i = 0; i < widget.destinations.length; i++) _target(i),
  ];

  double _target(int i) => i == widget.selectedIndex ? 1 : 0;

  double _openness(int i) {
    final t = Curves.easeOutBack.transform(_controller.value);
    return _from[i] + (_target(i) - _from[i]) * t;
  }

  @override
  void didUpdateWidget(BubbleNavBar old) {
    super.didUpdateWidget(old);
    if (old.selectedIndex == widget.selectedIndex) return;
    final t = Curves.easeOutBack.transform(_controller.value);
    _from = [
      for (var i = 0; i < _from.length; i++)
        _from[i] + ((i == old.selectedIndex ? 1 : 0) - _from[i]) * t,
    ];
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(int index) {
    if (index != widget.selectedIndex) HapticFeedback.selectionClick();
    widget.onSelected(index);
  }

  @override
  Widget build(BuildContext context) {
    final page = Theme.of(context).scaffoldBackgroundColor;
    final width = MediaQuery.sizeOf(context).width;
    final side = width < 380 ? 8.0 : 14.0;
    final gap = width < 380 ? 5.0 : 6.0;
    final count = widget.destinations.length;
    final available = math.min(width - side * 2, 460.0) - gap * (count - 1);
    // Jamais moins de 48 dp par cible ; le reste va au nom de l'onglet ouvert.
    final circle = ((available - 150) / (count - 1)).clamp(48.0, 58.0);
    final open = math.min(156.0, available - circle * (count - 1));

    return DecoratedBox(
      // Le contenu qui défile s'efface sous les bulles au lieu de les gêner.
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [page.withValues(alpha: 0), page],
          stops: const [0, 0.42],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          0,
          26,
          0,
          math.max(16, MediaQuery.viewPaddingOf(context).bottom + 6),
        ),
        child: SizedBox(
          height: 58,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final (i, d) in widget.destinations.indexed) ...[
                  if (i > 0) SizedBox(width: gap),
                  _Bubble(
                    destination: d,
                    selected: i == widget.selectedIndex,
                    openness: _openness(i),
                    width: circle + (open - circle) * _openness(i),
                    circle: circle,
                    stacked: open < 140,
                    onTap: () => _select(i),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.destination,
    required this.selected,
    required this.openness,
    required this.width,
    required this.circle,
    required this.stacked,
    required this.onTap,
  });

  final NavDestination destination;
  final bool selected;
  final double openness;
  final double width;
  final double circle;

  /// Petit écran : le nom passe sous l'icône pour rester lisible.
  final bool stacked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tones = AppTones.of(context);
    final t = openness.clamp(0.0, 1.0);
    final ink = Color.lerp(scheme.onSurfaceVariant, scheme.onPrimary, t)!;
    final light = scheme.brightness == Brightness.light && !tones.isSun;
    final shape = BorderRadius.circular(29);

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: destination.label,
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: destination.label,
        child: Container(
          width: width,
          height: 58,
          decoration: BoxDecoration(
            borderRadius: shape,
            boxShadow: light
                ? [
                    BoxShadow(
                      color: Color.lerp(
                        const Color(0x24115052),
                        const Color(0x590A6656),
                        t,
                      )!,
                      offset: const Offset(0, 6),
                      blurRadius: 16,
                      spreadRadius: -2,
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Color.lerp(tones.navBubble, scheme.primary, t),
            shape: RoundedRectangleBorder(
              borderRadius: shape,
              side: tones.isSun
                  ? BorderSide(color: scheme.outline, width: 2)
                  : BorderSide.none,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  // Le nom se dévoile à mesure que la bulle se déroule.
                  Positioned(
                    left: stacked ? 8 : 41,
                    right: stacked ? 8 : 12,
                    top: stacked ? 30 : 0,
                    bottom: stacked ? 5 : 0,
                    child: t < 0.3
                        ? const SizedBox.shrink()
                        : Opacity(
                            opacity: (t - 0.3) / 0.7,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                destination.label,
                                maxLines: 1,
                                softWrap: false,
                                textScaler: MediaQuery.textScalerOf(context)
                                    .clamp(maxScaleFactor: 1.2),
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: stacked ? 14 : 15,
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onPrimary,
                                ),
                              ),
                            ),
                          ),
                  ),
                  Positioned(
                    left: stacked
                        ? width / 2 - 13
                        : circle / 2 - 13 + (13 - circle / 2 + 13) * t,
                    top: 16 - (stacked ? 10 * t : 0),
                    child: Transform.scale(
                      // Petit rebond : la bulle dépasse un peu, puis se pose.
                      scale: 1 + (openness - t) * 1.6,
                      child: Icon(
                        selected ? destination.selected : destination.icon,
                        size: 26,
                        color: ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
