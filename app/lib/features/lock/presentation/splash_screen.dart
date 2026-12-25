import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/widgets/scene.dart';
import 'package:sante_faso/core/widgets/sky.dart';

/// Vrai quand l'animation d'ouverture est finie. Elle ne joue qu'au démarrage
/// de l'app, jamais au retour d'une mise en veille.
class SplashGate extends Notifier<bool> {
  @override
  bool build() => false;

  void finish() => state = true;
}

final splashDoneProvider = NotifierProvider<SplashGate, bool>(SplashGate.new);

/// Ouverture de l'app, pendant que la base chiffrée se prépare :
/// 1. le logo bat comme un cœur, sur le vert de l'écran de lancement Android ;
/// 2. le vert se referme en médaillon et le jour se lève ;
/// 3. la famille arrive, le tracé cardiaque se dessine, le nom apparaît.
///
/// Une touche suffit pour passer.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );
  Timer? _still;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && _still == null) _finish();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    unawaited(precacheImage(Scenes.image(Scenes.famille), context));
    if (_still != null || !_controller.isDismissed) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      // Moins d'animations demandées : image fixe, brièvement.
      _still = Timer(const Duration(milliseconds: 700), _finish);
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  void _finish() {
    if (mounted) ref.read(splashDoneProvider.notifier).finish();
  }

  @override
  void dispose() {
    _still?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// Avancement de 0 à 1 entre deux instants de l'animation.
  double _at(double begin, double end, [Curve curve = Curves.easeOutCubic]) =>
      Interval(begin, end, curve: curve).transform(_controller.value);

  @override
  Widget build(BuildContext context) {
    final opened = ref.watch(splashDoneProvider);
    return Scaffold(
      body: Semantics(
        container: true,
        liveRegion: true,
        label: 'SANTÉ+ FASO, ouverture sécurisée…',
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _finish,
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: SkyBackground(
              radius: 0,
              child: LayoutBuilder(
                builder: (context, constraints) => AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) =>
                      _buildFrame(context, constraints.biggest, opened),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFrame(BuildContext context, Size size, bool opened) {
    const green = Color(0xFF0E7262);
    final sky = SkyTones.of(context);
    final text = Theme.of(context).textTheme;

    // Deux battements, puis le médaillon se forme et monte.
    final beat = _at(0, 0.24, Curves.linear);
    final pulse = math.sin(beat * math.pi * 2).abs() * (1 - beat * 0.4) * 0.12;
    final close = _at(0.24, 0.5, Curves.easeInOutCubic);
    final short = size.height < 520;
    final medal = short ? 76.0 : 116.0;
    final center = Offset(
      size.width / 2,
      size.height / 2 +
          (size.height * (short ? 0.2 : 0.21) - size.height / 2) * close,
    );
    final radius = size.longestSide * (1 - close) + medal / 2 * close;
    final logo = 132 + (medal * 0.72 - 132) * close;

    final familyWidth = math.min(size.width * 1.02, size.height * 0.62);
    final family = _at(0.42, 0.74);
    final name = _at(0.52, 0.76);
    final trace = _at(0.56, 0.94, Curves.easeInOut);
    final words = _at(0.66, 0.88);

    return Stack(
      fit: StackFit.expand,
      children: [
        // Cœurs qui s'élèvent doucement derrière la famille.
        for (var i = 0; i < 6; i++) _buildHeart(size, i),
        Positioned(
          left: (size.width - familyWidth) / 2,
          bottom: -(1 - family) * familyWidth * 0.5,
          child: Opacity(
            opacity: family,
            child: Scene(Scenes.famille, width: familyWidth),
          ),
        ),
        Positioned(
          left: 24,
          right: 24,
          top: size.height * (short ? 0.33 : 0.31),
          child: Column(
            children: [
              Opacity(
                opacity: name,
                child: Transform.translate(
                  offset: Offset(0, 18 * (1 - name)),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'SANTÉ+ FASO',
                      style: text.displaySmall?.copyWith(color: sky.ink),
                      textScaler: cappedScaler(context, 44, 52),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 190,
                height: 30,
                child: CustomPaint(
                  painter: _HeartbeatPainter(
                    trace,
                    sky.isDark
                        ? const Color(0xFFFFB99F)
                        : const Color(0xFFD9623F),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Opacity(
                opacity: words,
                child: Text(
                  opened ? 'Ouverture sécurisée…' : 'Votre santé, en famille.',
                  textAlign: TextAlign.center,
                  style: text.titleLarge?.copyWith(
                    color: sky.ink,
                    fontWeight: FontWeight.w400,
                  ),
                  textScaler: cappedScaler(context, 22, 28),
                ),
              ),
            ],
          ),
        ),
        // Le vert de l'écran de lancement, qui se referme en médaillon.
        CustomPaint(painter: _DiscPainter(center, radius, green)),
        Positioned(
          left: center.dx - logo / 2,
          top: center.dy - logo / 2 - logo * 0.02,
          child: Transform.scale(
            scale: 1 + pulse,
            child: Scene(Scenes.logo, width: logo),
          ),
        ),
      ],
    );
  }

  Widget _buildHeart(Size size, int i) {
    const columns = [0.1, 0.86, 0.26, 0.72, 0.04, 0.94];
    const colors = [Color(0xFFF07F5F), Color(0xFFFFC857), Color(0xFF8E7CC9)];
    final t = _at(0.5 + i * 0.05, 1, Curves.easeOut);
    return Positioned(
      left: size.width * columns[i] - 12,
      bottom: size.height * (0.3 + t * (0.1 + (i % 3) * 0.03)),
      child: Opacity(
        opacity: math.sin(t * math.pi * 0.8).clamp(0, 1).toDouble(),
        child: Icon(
          Icons.favorite,
          size: 18 + (i % 3) * 7,
          color: colors[i % 3],
        ),
      ),
    );
  }
}

class _DiscPainter extends CustomPainter {
  const _DiscPainter(this.center, this.radius, this.color);

  final Offset center;
  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawCircle(center, radius, Paint()..color = color);

  @override
  bool shouldRepaint(_DiscPainter old) =>
      old.center != center || old.radius != radius;
}

/// Tracé cardiaque qui se dessine de gauche à droite.
class _HeartbeatPainter extends CustomPainter {
  const _HeartbeatPainter(this.progress, this.color);

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final w = size.width, h = size.height, y = h / 2;
    final path = Path()
      ..moveTo(0, y)
      ..lineTo(w * 0.32, y)
      ..lineTo(w * 0.38, h * 0.28)
      ..lineTo(w * 0.45, h * 0.95)
      ..lineTo(w * 0.53, h * 0.02)
      ..lineTo(w * 0.6, h * 0.72)
      ..lineTo(w * 0.65, y)
      ..lineTo(w, y);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_HeartbeatPainter old) =>
      old.progress != progress || old.color != color;
}
