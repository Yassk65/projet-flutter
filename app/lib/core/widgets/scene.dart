import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/theme/app_theme.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';

/// Illustrations de `assets/scenes`, dessinées pour l'app : la même famille et
/// la même soignante accompagnent le patient d'un écran à l'autre.
/// Sources : `docs/maquettes/illustrations`.
abstract final class Scenes {
  static const famille = 'famille';
  static const mamie = 'mamie';
  static const soignante = 'soignante';
  static const medicaments = 'medicaments';
  static const rappel = 'rappel';
  static const securite = 'securite';
  static const centre = 'centre';
  static const repos = 'repos';
  static const logo = 'logo';

  static const aspectRatios = {
    famille: 720 / 520,
    mamie: 520 / 480,
    centre: 600 / 440,
    logo: 1.0,
  };

  static ImageProvider image(String name) =>
      AssetImage('assets/scenes/$name.webp');
}

/// Vrai s'il reste de la place pour une illustration : le texte agrandi, les
/// écrans très bas et le mode plein soleil passent avant le décor.
bool canShowScene(BuildContext context) =>
    !hasLargeText(context) &&
    MediaQuery.sizeOf(context).height >= 480 &&
    !AppTones.of(context).isSun;

/// Illustration décorative, ignorée par TalkBack.
class Scene extends StatelessWidget {
  const Scene(this.name, {super.key, required this.width});

  final String name;
  final double width;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Image(
      image: Scenes.image(name),
      width: width,
      height: width / (Scenes.aspectRatios[name] ?? 560 / 480),
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
    ),
  );
}

/// Apparition douce, une seule fois : l'élément monte de [offset] en se
/// dévoilant. Sans effet si le téléphone demande moins d'animations.
class Entrance extends StatefulWidget {
  const Entrance({
    super.key,
    required this.child,
    this.offset = 16,
    this.delay = 0,
  });

  final Widget child;
  final double offset;

  /// Rang dans une suite d'éléments : chacun part un peu après le précédent.
  final int delay;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance>
    with SingleTickerProviderStateMixin {
  late final int _wait = widget.delay * 60;
  late final _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 480 + _wait),
  );
  late final _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(_wait / (480 + _wait), 1, curve: Curves.easeOutCubic),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _progress,
    child: AnimatedBuilder(
      animation: _progress,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, widget.offset * (1 - _progress.value)),
        child: child,
      ),
      child: widget.child,
    ),
  );
}
