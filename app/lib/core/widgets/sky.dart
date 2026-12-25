import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/theme/app_theme.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';

/// Couleurs du ciel : il suit l'heure du téléphone en thème clair, reste
/// nocturne en thème sombre et disparaît en plein soleil.
class SkyTones {
  const SkyTones(this.top, this.bottom, this.ink, this.halo);

  final Color top;
  final Color bottom;

  /// Couleur du texte posé sur le ciel.
  final Color ink;

  /// Opacité du halo de lumière.
  final double halo;

  bool get isDark => ink.computeLuminance() > 0.5;

  /// Horloge, remplacée dans les tests pour vérifier chaque moment du jour.
  static DateTime Function() clock = DateTime.now;

  static const _ink = Color(0xFF121316);
  static const morning = SkyTones(
    Color(0xFFF9A98B),
    Color(0xFFFBD9C4),
    _ink,
    0.75,
  );
  static const noon = SkyTones(
    Color(0xFF6FB4F2),
    Color(0xFFB9DCFA),
    _ink,
    0.75,
  );
  static const evening = SkyTones(
    Color(0xFFE99A6C),
    Color(0xFFE9C3CF),
    _ink,
    0.75,
  );
  static const night = SkyTones(
    Color(0xFF14264A),
    Color(0xFF3A5484),
    Color(0xFFFFFFFF),
    0.075,
  );
  static const darkTheme = SkyTones(
    Color(0xFF17324F),
    Color(0xFF12202F),
    Color(0xFFF5F5F7),
    0.09,
  );
  static const sun = SkyTones(
    Color(0xFFFFFFFF),
    Color(0xFFFFFFFF),
    Color(0xFF000000),
    0,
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
    final center = Offset(rect.width * 0.78, rect.height * 0.34);
    final reach = Offset(
      math.max(center.dx, rect.width - center.dx),
      math.max(center.dy, rect.height - center.dy),
    ).distance;
    final halo = Rect.fromCircle(center: center, radius: reach * 0.46);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: sky.halo),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(halo),
    );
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
  const HeroNumber(this.value, {super.key, this.unit});

  final String value;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ink = SkyTones.of(context).ink;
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
    this.child,
    this.childInset = 20,
    this.panel,
    this.maxHeight,
  });

  final String? title;
  final TextStyle? titleStyle;
  final String? subtitle;
  final bool back;
  final List<Widget> actions;

  /// Nom du dessin de décor (`assets/images`).
  final String? art;
  final Widget? child;
  final double childInset;
  final Widget? panel;

  /// Hauteur maximale : au-delà, l'en-tête défile (écran de la carte).
  final double? maxHeight;

  static const double _fade = 170;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final sky = SkyTones.of(context);
    final showArt = art != null && !hasLargeText(context);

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
        bottom: panel == null ? 26 : 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (back || title != null)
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
            if (back || title != null) const SizedBox(height: 16),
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

/// Barre du bas flottante. Le texte n'y grossit que de 30 % : au-delà, cinq
/// entrées ne tiennent plus.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<({IconData icon, IconData selected, String label})> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < 360;
    final scaler = MediaQuery.textScalerOf(context).clamp(
      maxScaleFactor: narrow
          ? 1
          : width < 390
          ? 1.1
          : 1.2,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        narrow ? 6 : 12,
        8,
        narrow ? 6 : 12,
        math.max(14, MediaQuery.viewPaddingOf(context).bottom),
      ),
      child: Material(
        color: tones.navBar,
        borderRadius: BorderRadius.circular(38),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: 76,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final (i, d) in destinations.indexed)
                  _entry(context, i, d, scaler, narrow ? 12 : 13),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _entry(
    BuildContext context,
    int index,
    ({IconData icon, IconData selected, String label}) d,
    TextScaler scaler,
    double fontSize,
  ) {
    final tones = AppTones.of(context);
    final active = index == selectedIndex;
    return Semantics(
      container: true,
      button: true,
      selected: active,
      label: d.label,
      excludeSemantics: true,
      onTap: () => onSelected(index),
      child: InkResponse(
        onTap: () => onSelected(index),
        highlightShape: BoxShape.rectangle,
        containedInkWell: true,
        borderRadius: BorderRadius.circular(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 76),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 29,
                decoration: active
                    ? BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                      )
                    : null,
                child: Icon(
                  active ? d.selected : d.icon,
                  size: 25,
                  color: active ? const Color(0xFF121316) : tones.onNavBarMuted,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                d.label,
                textScaler: scaler,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: fontSize,
                  height: 1.4,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                  color: active ? Colors.white : tones.onNavBarMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
