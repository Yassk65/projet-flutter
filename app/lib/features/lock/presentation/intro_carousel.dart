import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/theme/app_theme.dart';
import 'package:sante_faso/core/widgets/scene.dart';
import 'package:sante_faso/core/widgets/sky.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
import 'package:sante_faso/l10n/app_localizations.dart';

/// Quatre pages illustrées au tout premier lancement, avant les formulaires.
class IntroCarousel extends StatefulWidget {
  const IntroCarousel({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<IntroCarousel> createState() => _IntroCarouselState();
}

class _IntroCarouselState extends State<IntroCarousel> {
  final _pages = PageController();
  int _index = 0;

  static const _look = [
    (Scenes.famille, Hue.sun),
    (Scenes.rappel, Hue.sky),
    (Scenes.soignante, Hue.coral),
    (Scenes.securite, Hue.mint),
  ];

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    if (_index == _look.length - 1) return widget.onDone();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(_index + 1);
    } else {
      _pages.nextPage(
        duration: const Duration(milliseconds: 480),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  /// Position réelle, fractionnaire pendant le glissement.
  double get _position => _pages.hasClients && _pages.position.haveDimensions
      ? _pages.page ?? _index.toDouble()
      : _index.toDouble();

  Color _background(AppTones tones, double position) {
    final i = position.floor().clamp(0, _look.length - 1);
    final j = math.min(i + 1, _look.length - 1);
    return Color.lerp(
      tones.hues[_look[i].$2]!.$1,
      tones.hues[_look[j].$2]!.$1,
      (position - i).clamp(0, 1).toDouble(),
    )!;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final tones = AppTones.of(context);
    final dark = scheme.brightness == Brightness.dark;
    final last = _index == _look.length - 1;
    final words = [
      (l10n.onboardingWelcomeTitle, l10n.onboardingWelcomeBody),
      (l10n.introRemindersTitle, l10n.introRemindersBody),
      (l10n.introLogTitle, l10n.introLogBody),
      (l10n.introPrivacyTitle, l10n.introPrivacyBody),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pages,
                onPageChanged: (i) => setState(() => _index = i),
                itemCount: _look.length,
                itemBuilder: (context, i) => AnimatedBuilder(
                  animation: _pages,
                  builder: (context, _) => _IntroPage(
                    scene: _look[i].$1,
                    background: _background(tones, _position),
                    title: words[i].$1,
                    body: words[i].$2,
                    shift: i - _position,
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Semantics(
                          container: true,
                          label: 'Page ${_index + 1} sur ${_look.length}',
                          excludeSemantics: true,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (var i = 0; i < _look.length; i++)
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 320),
                                  curve: Curves.easeOutCubic,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  width: i == _index ? 34 : 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: i == _index
                                        ? scheme.primary
                                        : scheme.outline,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        PrimaryButton(
                          label: last ? l10n.introStart : l10n.introNext,
                          icon: last ? Icons.favorite : Icons.arrow_forward,
                          onPressed: _next,
                        ),
                        // Garde sa place sur la dernière page : le bouton
                        // principal ne bouge pas sous le doigt.
                        Visibility(
                          visible: !last,
                          maintainSize: true,
                          maintainAnimation: true,
                          maintainState: true,
                          child: TextButton(
                            onPressed: widget.onDone,
                            child: Text(l10n.introSkip),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IntroPage extends StatelessWidget {
  const _IntroPage({
    required this.scene,
    required this.background,
    required this.title,
    required this.body,
    required this.shift,
  });

  final String scene;
  final Color background;
  final String title;
  final String body;

  /// Distance à la page affichée : l'image, le décor et le texte ne glissent
  /// pas à la même vitesse, ce qui donne de la profondeur.
  final double shift;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, box) {
        final stage = canShowScene(context) ? box.maxHeight * 0.64 : 0.0;
        final ratio = Scenes.aspectRatios[scene] ?? 560 / 480;
        final width = math.min(box.maxWidth * 0.94, (stage - 76) * ratio);
        return SingleChildScrollView(
          child: Column(
            children: [
              if (stage > 0)
                ClipPath(
                  clipper: const _CurveClipper(),
                  child: SizedBox(
                    height: stage,
                    width: double.infinity,
                    child: ColoredBox(
                      color: background,
                      child: Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _HaloPainter(
                                scheme.surface.withValues(alpha: 0.5),
                                shift,
                              ),
                            ),
                          ),
                          Transform.translate(
                            offset: Offset(shift * box.maxWidth * 0.35, 0),
                            child: Transform.scale(
                              scale: 1 - shift.abs().clamp(0, 1) * 0.12,
                              alignment: Alignment.bottomCenter,
                              child: Scene(scene, width: width),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SizedBox(height: MediaQuery.paddingOf(context).top + 24),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Transform.translate(
                    offset: Offset(shift * 60, 0),
                    child: DefaultTextStyle.merge(
                      textAlign: TextAlign.center,
                      child: Column(
                        children: [
                          HeadlineText(title),
                          const SizedBox(height: 10),
                          Text(
                            body,
                            style: text.bodyLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Bas de la scène en arc de cercle.
class _CurveClipper extends CustomClipper<Path> {
  const _CurveClipper();

  @override
  Path getClip(Size size) => Path()
    ..lineTo(0, size.height - 34)
    ..quadraticBezierTo(
      size.width / 2,
      size.height + 34,
      size.width,
      size.height - 34,
    )
    ..lineTo(size.width, 0)
    ..close();

  @override
  bool shouldReclip(_CurveClipper old) => false;
}

/// Grand cercle clair derrière les personnages, et deux petits ronds.
class _HaloPainter extends CustomPainter {
  const _HaloPainter(this.color, this.shift);

  final Color color;
  final double shift;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final w = size.width, h = size.height;
    canvas
      ..drawCircle(
        Offset(w * (0.5 - shift * 0.1), h * 0.66),
        math.min(w, h) * 0.46,
        paint,
      )
      ..drawCircle(Offset(w * (0.12 - shift * 0.4), h * 0.3), 16, paint)
      ..drawCircle(Offset(w * (0.9 - shift * 0.6), h * 0.24), 26, paint);
  }

  @override
  bool shouldRepaint(_HaloPainter old) =>
      old.shift != shift || old.color != color;
}
