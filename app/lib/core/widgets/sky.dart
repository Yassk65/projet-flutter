import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/theme/app_theme.dart';
import 'package:sante_faso/core/widgets/scene.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';

/// Couleurs du ciel : il suit l'heure du téléphone en thème clair, reste
/// nocturne en thème sombre et disparaît en plein soleil.
class SkyTones {
  const SkyTones(this.top, this.bottom, this.ink, this.halo, this.orb);

  final Color top;
  final Color bottom;

  /// Couleur du texte posé sur le ciel.
  final Color ink;

  /// Opacité des nuages, des collines et de la lueur du soleil.
  final double halo;

  /// Soleil ou lune.
  final Color orb;

  bool get isDark => ink.computeLuminance() > 0.5;

  /// Horloge, remplacée dans les tests pour vérifier chaque moment du jour.
  static DateTime Function() clock = DateTime.now;

  static const _ink = Color(0xFF17292B);
  static const morning = SkyTones(
    Color(0xFFFFD2AE),
    Color(0xFFFFEEDC),
    _ink,
    0.6,
    Color(0xFFFFC04D),
  );
  static const noon = SkyTones(
    Color(0xFFAFE0E6),
    Color(0xFFE3F5EE),
    _ink,
    0.6,
    Color(0xFFFFD166),
  );
  static const evening = SkyTones(
    Color(0xFFFFBE9F),
    Color(0xFFF1DAEC),
    _ink,
    0.5,
    Color(0xFFFF9A62),
  );
  static const night = SkyTones(
    Color(0xFF123047),
    Color(0xFF25505F),
    Color(0xFFFFFFFF),
    0.07,
    Color(0x59FFF3D0),
  );
  static const darkTheme = SkyTones(
    Color(0xFF143738),
    Color(0xFF122425),
    Color(0xFFF4F1EA),
    0.05,
    Color(0x33FFF3D0),
  );
  static const sun = SkyTones(
    Color(0xFFFFFFFF),
    Color(0xFFFFFFFF),
    Color(0xFF000000),
    0,
    Color(0x00000000),
  );

  static SkyTones atHour(int hour) => switch (hour) {
    >= 5 && < 11 => morning,
    >= 11 && < 17 => noon,
    >= 17 && < 20 => evening,
    _ => night,
  };

  static SkyTones of(BuildContext context) {
    if (AppTones.of(context).isSun) return sun;
    if (Theme.of(context).brightness == Brightness.dark) return darkTheme;
    return atHour(clock().hour);
  }
}

/// Peint le ciel derrière [child].
///
/// [fade] : hauteur sur laquelle le ciel déborde sous [child] en se fondant
/// dans la page. Sinon il s'arrête net, coins bas arrondis.
class SkyBackground extends StatelessWidget {
  const SkyBackground({
    super.key,
    required this.child,
    this.fade = 0,
    this.radius = 32,
  });

  final Widget child;
  final double fade;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final sky = SkyTones.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _overlay(dark: sky.isDark),
      child: CustomPaint(
        painter: _SkyPainter(
          sky: sky,
          page: Theme.of(context).scaffoldBackgroundColor,
          fade: fade,
          radius: radius,
          sun: AppTones.of(context).isSun,
        ),
        child: child,
      ),
    );
  }
}

/// Icônes de la barre d'état : claires sur un fond sombre, foncées sinon.
SystemUiOverlayStyle _overlay({required bool dark}) =>
    (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    );

class _SkyPainter extends CustomPainter {
  const _SkyPainter({
    required this.sky,
    required this.page,
    required this.fade,
    required this.radius,
    required this.sun,
  });

  final SkyTones sky;
  final Color page;
  final double fade;
  final double radius;
  final bool sun;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height + fade);
    if (sun) {
      canvas.drawRect(Offset.zero & size, Paint()..color = sky.top);
      if (fade == 0 && radius > 0) {
        canvas.drawRect(
          Rect.fromLTWH(0, size.height - 2, size.width, 2),
          Paint()..color = sky.ink,
        );
      }
      return;
    }
    canvas
      ..save()
      ..clipRRect(
        RRect.fromRectAndCorners(
          rect,
          bottomLeft: Radius.circular(fade > 0 ? 0 : radius),
          bottomRight: Radius.circular(fade > 0 ? 0 : radius),
        ),
      )
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [sky.top, sky.bottom],
          ).createShader(rect),
      );
    _paintLandscape(canvas, rect, size.height);
    if (fade > 0) {
      final tail = Rect.fromLTWH(0, size.height, size.width, fade + 1);
      canvas.drawRect(
        tail,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [page.withValues(alpha: 0), page],
          ).createShader(tail),
      );
    }
    canvas.restore();
  }

  /// Soleil ou lune, deux nuages et des collines douces au pied du ciel.
  void _paintLandscape(Canvas canvas, Rect rect, double horizon) {
    final w = rect.width;
    final orb = Offset(w - 74, 62);
    canvas
      ..drawCircle(orb, 96, Paint()..color = sky.orb.withValues(alpha: 0.16))
      ..drawCircle(
        orb,
        62,
        Paint()..color = sky.orb.withValues(alpha: sky.orb.a * 0.75),
      );

    final cloud = Paint()..color = Colors.white.withValues(alpha: sky.halo);
    void drawCloud(double x, double y, double s) {
      canvas.drawPath(
        Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, 96 * s, 24 * s),
              Radius.circular(12 * s),
            ),
          )
          ..addOval(Rect.fromLTWH(x + 16 * s, y - 16 * s, 36 * s, 36 * s))
          ..addOval(Rect.fromLTWH(x + 42 * s, y - 24 * s, 44 * s, 44 * s)),
        cloud,
      );
    }

    drawCloud(w * 0.5, 34, 0.8);
    drawCloud(-34, horizon * 0.5, 1);

    void drawHill(double left, double peak, double right, double alpha) {
      canvas.drawPath(
        Path()
          ..moveTo(0, horizon - left)
          ..cubicTo(
            w * 0.3,
            horizon - peak,
            w * 0.6,
            horizon - peak * 0.2,
            w,
            horizon - right,
          )
          ..lineTo(w, rect.bottom)
          ..lineTo(0, rect.bottom)
          ..close(),
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
    }

    drawHill(34, 92, 70, sky.halo * 0.6);
    drawHill(8, 14, 52, sky.halo * 0.7);
  }

  @override
  bool shouldRepaint(_SkyPainter old) =>
      old.sky != sky || old.page != page || old.fade != fade || old.sun != sun;
}

/// Bouton rond posé sur le ciel.
class SkyIconButton extends StatelessWidget {
  const SkyIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.selected = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tones = AppTones.of(context);
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 25),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(48),
        padding: EdgeInsets.zero,
        backgroundColor: selected ? scheme.primary : tones.skyButton,
        foregroundColor: selected ? scheme.onPrimary : scheme.onSurface,
        disabledBackgroundColor: tones.skyButton,
        disabledForegroundColor: scheme.onSurfaceVariant,
        side: tones.isSun ? BorderSide(color: scheme.outline, width: 2) : null,
      ),
    );
  }
}

/// Limite l'agrandissement d'un grand texte, pour ne jamais couper un mot.
TextScaler cappedScaler(BuildContext context, double base, double max) =>
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: max / base);

/// Titre d'écran ou message en grand : 44 au plus (36 sur petit téléphone).
class HeadlineText extends StatelessWidget {
  const HeadlineText(this.text, {super.key, this.color, this.style});

  final String text;
  final Color? color;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = style ?? Theme.of(context).textTheme.headlineMedium!;
    final narrow = MediaQuery.sizeOf(context).width < 360;
    return Semantics(
      header: true,
      child: Text(
        // Le nom de l'app ne se coupe pas en fin de ligne.
        text.replaceAll('SANTÉ+ FASO', 'SANTÉ+\u00A0FASO'),
        style: base.copyWith(color: color),
        textScaler: cappedScaler(context, 28, narrow ? 36 : 44),
      ),
    );
  }
}

/// Le chiffre à voir en premier (heure de la prise, dernière mesure).
class HeroNumber extends StatelessWidget {
  const HeroNumber(this.value, {super.key, this.unit, this.color});

  /// Couleur du texte ; celle du ciel par défaut.
  final Color? color;

  final String value;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ink = color ?? SkyTones.of(context).ink;
    final narrow = MediaQuery.sizeOf(context).width < 360;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text.rich(
        TextSpan(
          text: value,
          children: [
            if (unit != null)
              TextSpan(
                text: ' $unit',
                style: text.headlineMedium?.copyWith(color: ink),
              ),
          ],
        ),
        style: text.displayLarge?.copyWith(color: ink),
        textScaler: cappedScaler(context, 82, narrow ? 104 : 132),
      ),
    );
  }
}

/// En-tête d'écran posé sur le ciel.
///
/// Avec [panel], le ciel descend derrière ce panneau et se fond dans la page.
class SkyHeader extends StatelessWidget {
  const SkyHeader({
    super.key,
    this.title,
    this.titleStyle,
    this.subtitle,
    this.back = false,
    this.actions = const [],
    this.art,
    this.scene,
    this.child,
    this.childInset = 20,
    this.panel,
    this.maxHeight,
    this.flush = false,
  });

  final String? title;
  final TextStyle? titleStyle;
  final String? subtitle;
  final bool back;
  final List<Widget> actions;

  /// Nom du dessin de décor (`assets/images`).
  final String? art;

  /// Nom de l'illustration (`assets/scenes`) : elle se tient à droite du titre,
  /// derrière le premier élément qui suit.
  final String? scene;
  final Widget? child;
  final double childInset;
  final Widget? panel;

  /// Hauteur maximale : au-delà, l'en-tête défile (écran de la carte).
  final double? maxHeight;

  /// Colle [child] au bas du ciel : ses personnages se tiennent alors derrière
  /// ce qui suit.
  final bool flush;

  static const double _fade = 170;

  /// Largeur laissée à l'illustration sans jamais couper un mot du titre.
  double _sceneWidth(BuildContext context, double available) {
    final style = titleStyle ?? Theme.of(context).textTheme.headlineMedium!;
    var longest = 0.0;
    for (final word in (title ?? '').split(' ')) {
      final painter = TextPainter(
        text: TextSpan(text: word, style: style),
        textDirection: TextDirection.ltr,
        textScaler: cappedScaler(context, 28, 44),
      )..layout();
      longest = math.max(longest, painter.width);
      painter.dispose();
    }
    return math.min(172, available - longest - 24);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final sky = SkyTones.of(context);
    final showArt = art != null && !hasLargeText(context);
    final showScene = scene != null && canShowScene(context);

    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          HeadlineText(title!, color: sky.ink, style: titleStyle),
        if (subtitle != null) ...[
          SizedBox(height: titleStyle == null ? 6 : 0),
          Text(subtitle!, style: text.bodyLarge?.copyWith(color: sky.ink)),
        ],
      ],
    );
    final buttons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, action) in actions.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          action,
        ],
      ],
    );

    Widget centered(double inset, Widget child) => Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: kMaxContentWidth + 24),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: inset),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );

    Widget content = Padding(
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 10,
        bottom: flush || (showScene && (child == null || panel != null))
            ? 0
            : panel == null
            ? 26
            : 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showScene)
            centered(
              20,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (back || actions.isNotEmpty)
                    Row(
                      children: [
                        if (back) const _BackButton(),
                        const Spacer(),
                        buttons,
                      ],
                    ),
                  LayoutBuilder(
                    builder: (context, box) {
                      final width = _sceneWidth(context, box.maxWidth);
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(
                                top: 14,
                                bottom: 26,
                              ),
                              child: heading,
                            ),
                          ),
                          if (width >= 84)
                            Padding(
                              // Laisse l'arrondi du panneau dégagé.
                              padding: const EdgeInsets.only(
                                left: 8,
                                right: 14,
                              ),
                              child: Entrance(
                                offset: 24,
                                child: Scene(scene!, width: width),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            )
          else if (back || title != null)
            centered(
              20,
              back
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _BackButton(),
                              const SizedBox(height: 14),
                              heading,
                            ],
                          ),
                        ),
                        if (actions.isNotEmpty || showArt)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (actions.isNotEmpty)
                                buttons
                              else
                                const SizedBox(height: 26),
                              if (showArt) Art(art!, size: 128),
                            ],
                          ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(child: heading),
                        if (actions.isNotEmpty) ...[
                          const SizedBox(width: 10),
                          buttons,
                        ],
                      ],
                    ),
            ),
          if (child != null) ...[
            if (!showScene && (back || title != null))
              const SizedBox(height: 16),
            centered(childInset, child!),
          ],
        ],
      ),
    );
    if (maxHeight != null) {
      content = ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight!),
        child: SingleChildScrollView(child: content),
      );
    }

    // La nuit, un liseré détache les boutons noirs du ciel foncé.
    final theme = Theme.of(context);
    if (sky.isDark && theme.brightness == Brightness.light) {
      content = Theme(
        data: theme.copyWith(
          filledButtonTheme: FilledButtonThemeData(
            style: theme.filledButtonTheme.style?.copyWith(
              side: WidgetStatePropertyAll(
                BorderSide(color: sky.ink, width: 1.5),
              ),
            ),
          ),
        ),
        child: content,
      );
    }
    if (panel == null) return SkyBackground(child: content);
    return Column(
      children: [
        SkyBackground(fade: _fade, child: content),
        centered(12, panel!),
      ],
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) => SkyIconButton(
    icon: Icons.arrow_back,
    tooltip: 'Retour',
    onPressed: () => context.canPop() ? context.pop() : context.go('/today'),
  );
}

/// Écran standard : en-tête de ciel qui défile avec le contenu.
class SkyPage extends StatefulWidget {
  const SkyPage({
    super.key,
    required this.header,
    required this.children,
    this.onRefresh,
    this.bottomBar,
  });

  final SkyHeader header;
  final List<Widget> children;
  final Future<void> Function()? onRefresh;
  final Widget? bottomBar;

  @override
  State<SkyPage> createState() => _SkyPageState();
}

class _SkyPageState extends State<SkyPage> {
  final _headerKey = GlobalKey();

  /// Vrai quand l'en-tête est passé : un fond protège alors l'heure et la
  /// batterie du téléphone du texte qui défile dessous.
  bool _headerGone = false;

  bool _onScroll(ScrollNotification notification) {
    if (notification is ScrollUpdateNotification && notification.depth == 0) {
      // Le défilement peut être corrigé pendant la mise en page : on mesure
      // l'en-tête une fois l'image terminée.
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkHeader());
    }
    return false;
  }

  void _checkHeader() {
    if (!mounted) return;
    final box = _headerKey.currentContext?.findRenderObject() as RenderBox?;
    final gone =
        box == null ||
        !box.attached ||
        box.localToGlobal(Offset(0, box.size.height)).dy <=
            MediaQuery.paddingOf(context).top;
    if (gone != _headerGone) setState(() => _headerGone = gone);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget list = LayoutBuilder(
      builder: (context, constraints) {
        final side = math.max(
          12.0,
          (constraints.maxWidth - kMaxContentWidth) / 2,
        );
        return NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: ListView(
            physics: widget.onRefresh == null
                ? null
                : const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + 24,
            ),
            children: [
              KeyedSubtree(key: _headerKey, child: widget.header),
              SizedBox(
                height: widget.children.firstOrNull is SectionTitle
                    ? 0
                    : widget.header.panel == null
                    ? 28
                    : 12,
              ),
              for (final child in widget.children)
                Padding(
                  key: child.key == null ? null : ValueKey(child.key),
                  padding: EdgeInsets.symmetric(horizontal: side),
                  child: child,
                ),
            ],
          ),
        );
      },
    );
    if (widget.onRefresh != null) {
      list = RefreshIndicator(
        onRefresh: widget.onRefresh!,
        edgeOffset: MediaQuery.paddingOf(context).top,
        child: list,
      );
    }
    return Scaffold(
      bottomNavigationBar: widget.bottomBar,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: _overlay(dark: theme.brightness == Brightness.dark),
        child: Stack(
          children: [
            Positioned.fill(child: list),
            if (_headerGone)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: MediaQuery.paddingOf(context).top,
                child: ColoredBox(color: theme.scaffoldBackgroundColor),
              ),
          ],
        ),
      ),
    );
  }
}
