import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/theme/app_theme.dart';
import 'package:sante_faso/core/widgets/sky.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';

/// Composants communs de SANTÉ+ FASO (voir `docs/maquettes/SPECIFICATIONS.md`).

/// Largeur maximale du contenu : au-delà, les lignes deviennent pénibles à lire.
const double kMaxContentWidth = 680;

/// Vrai si le texte est trop agrandi (ou l'écran trop étroit) pour placer deux
/// boutons côte à côte.
bool needsStackedLayout(BuildContext context) {
  final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
  return MediaQuery.sizeOf(context).width / scale < 330;
}

/// Vrai quand le texte est très agrandi : les dessins laissent la place aux mots.
bool hasLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(16) > 16 * 1.4 ||
    MediaQuery.sizeOf(context).width < 340;

/// Dessin décoratif de `assets/images`, ignoré par TalkBack.
class Art extends StatelessWidget {
  const Art(this.name, {super.key, required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Image.asset(
      'assets/images/$name.png',
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
    ),
  );
}

/// Icône dans une pastille de couleur : chaque rubrique garde la sienne.
class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, this.hue, {super.key, this.size = 44});

  final IconData icon;
  final Hue hue;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    final (background, foreground) = tones.hues[hue]!;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.34),
        border: tones.isSun ? Border.all(color: foreground, width: 2) : null,
      ),
      child: Icon(icon, size: size * 0.55, color: foreground),
    );
  }
}

/// Panneau arrondi, avec une ombre quand il est posé sur le ciel.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.raised = false});

  final Widget child;
  final bool raised;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sun = AppTones.of(context).isSun;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(32),
        border: sun ? Border.all(color: scheme.outline, width: 2) : null,
        boxShadow: raised && !sun && scheme.brightness == Brightness.light
            ? const [
                BoxShadow(
                  color: Color(0x33115052),
                  offset: Offset(0, 16),
                  blurRadius: 36,
                  spreadRadius: -12,
                ),
              ]
            : null,
      ),
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

/// Texte posé directement sur la page, aligné sur les titres de section.
class PageText extends StatelessWidget {
  const PageText({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: child);
}

/// Bouton secondaire posé sur la page ou le ciel : blanc plutôt que gris.
ButtonStyle pageButtonStyle(BuildContext context, {bool onSky = false}) =>
    OutlinedButton.styleFrom(
      backgroundColor: onSky
          ? AppTones.of(context).skyButton
          : Theme.of(context).colorScheme.surface,
    );

/// Bouton secondaire sur toute la largeur.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.onPage = false,
    this.onSky = false,
    this.color,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool onPage;
  final bool onSky;
  final Color? color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: OutlinedButton.icon(
      style:
          (onPage || onSky
                  ? pageButtonStyle(context, onSky: onSky)
                  : const ButtonStyle())
              .copyWith(
                foregroundColor: color == null
                    ? null
                    : WidgetStatePropertyAll(color),
              ),
      onPressed: onPressed,
      icon: icon == null ? null : Icon(icon, size: 24),
      label: Text(label, textAlign: TextAlign.center),
    ),
  );
}

/// Puce de choix : pleine et cochée quand elle est choisie.
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.onSky = false,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final bool onSky;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tones = AppTones.of(context);
    return FilterChip(
      selected: selected,
      onSelected: onSelected,
      backgroundColor: onSky ? tones.skyButton : null,
      side: selected || (onSky && !tones.isSun)
          ? BorderSide(
              color: selected ? scheme.primary : tones.skyButton,
              width: tones.borderWidth,
            )
          : null,
      label: Text(label),
      labelStyle: theme.textTheme.bodyMedium?.copyWith(
        color: selected ? scheme.onPrimary : scheme.onSurface,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
      ),
    );
  }
}

/// Paragraphes dont les lignes « • … » deviennent des puces alignées.
class BulletText extends StatelessWidget {
  const BulletText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final lines = text.split('\n').where((l) => l.trim().isNotEmpty).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, line) in lines.indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          if (line.trimLeft().startsWith('•'))
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(child: Text('•  ', style: style)),
                Expanded(
                  child: Text(
                    line.trimLeft().substring(1).trimLeft(),
                    style: style,
                  ),
                ),
              ],
            )
          else
            Text(line, style: style),
        ],
      ],
    );
  }
}

/// Action principale fixée en bas de l'écran, à portée du pouce.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.scaffoldBackgroundColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bouton principal. Un seul par écran ; le libellé est un verbe d'action.
/// Pendant le traitement, il se désactive et l'indique (pas de double envoi).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
    this.busyLabel = 'Un instant…',
    this.compact = false,
  });

  final String label;
  final String busyLabel;
  final IconData? icon;

  /// Hauteur et texte des autres boutons, à l'intérieur d'une carte.
  final bool compact;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton.icon(
      style: compact
          ? null
          : FilledButton.styleFrom(
              minimumSize: const Size(56, 66),
              iconSize: 26,
              textStyle: Theme.of(context).textTheme.titleLarge,
            ),
      onPressed: busy ? null : onPressed,
      icon: busy
          ? const Icon(Icons.schedule)
          : icon == null
          ? null
          : Icon(icon),
      label: Text(busy ? busyLabel : label, textAlign: TextAlign.center),
    ),
  );
}

/// Deux boutons côte à côte, ou empilés si la place manque.
class ButtonPair extends StatelessWidget {
  const ButtonPair({
    super.key,
    required this.first,
    required this.second,
    this.secondFlex = 1,
  });

  final Widget first;
  final Widget second;
  final int secondFlex;

  @override
  Widget build(BuildContext context) {
    if (needsStackedLayout(context)) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [second, const SizedBox(height: 10), first],
      );
    }
    return Row(
      children: [
        Expanded(child: first),
        const SizedBox(width: 10),
        Expanded(flex: secondFlex, child: second),
      ],
    );
  }
}

/// Titre de section, annoncé comme titre par TalkBack.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 28, 8, 10),
    child: SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Semantics(
            header: true,
            child: Text(text, style: Theme.of(context).textTheme.titleLarge),
          ),
          ?trailing,
        ],
      ),
    ),
  );
}

enum Tone { neutral, info, success, attention, danger }

/// Couleurs (fond, texte) d'un ton. Un ton est toujours doublé d'une icône et
/// d'un texte : l'information ne repose jamais sur la couleur seule.
(Color, Color) toneColors(BuildContext context, Tone tone) {
  final scheme = Theme.of(context).colorScheme;
  final tones = AppTones.of(context);
  return switch (tone) {
    Tone.neutral => (scheme.surfaceContainerHighest, scheme.onSurface),
    Tone.info => (scheme.primaryContainer, scheme.onPrimaryContainer),
    Tone.success => (tones.successContainer, tones.onSuccessContainer),
    Tone.attention => (scheme.secondaryContainer, scheme.onSecondaryContainer),
    Tone.danger => (scheme.errorContainer, scheme.onErrorContainer),
  };
}

BoxDecoration _toneDecoration(BuildContext context, Tone tone, double radius) {
  final (background, foreground) = toneColors(context, tone);
  final strong = AppTones.of(context).borderWidth >= 2;
  return BoxDecoration(
    color: background,
    borderRadius: BorderRadius.circular(radius),
    // En plein soleil les fonds teintés disparaissent : le contour prend le relais.
    border: strong
        ? Border.all(
            color: radius > 16
                ? Theme.of(context).colorScheme.outline
                : foreground,
            width: 2,
          )
        : null,
  );
}

/// Étiquette d'état : icône + mot.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.tone,
    required this.icon,
    required this.label,
    this.onMap = false,
  });

  final Tone tone;
  final IconData icon;
  final String label;

  /// Posé sur la carte : fond blanc opaque.
  final bool onMap;

  @override
  Widget build(BuildContext context) {
    final (_, foreground) = toneColors(context, tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: _toneDecoration(
        context,
        tone,
        16,
      ).copyWith(color: onMap ? Theme.of(context).colorScheme.surface : null),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: foreground),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

/// Message dans la page : information, réussite, attention ou erreur.
class Notice extends StatelessWidget {
  const Notice({
    super.key,
    required this.tone,
    required this.message,
    this.title,
    this.icon,
    this.actions = const [],
    this.announce = false,
    this.onSky = false,
  });

  /// Erreur : lue immédiatement par TalkBack.
  const Notice.error(this.message, {super.key, this.actions = const []})
    : tone = Tone.danger,
      title = null,
      icon = null,
      onSky = false,
      announce = true;

  final Tone tone;
  final String message;
  final String? title;
  final IconData? icon;
  final List<Widget> actions;
  final bool announce;

  /// Posé sur le ciel : fond opaque comme un panneau.
  final bool onSky;

  @override
  Widget build(BuildContext context) {
    final (_, foreground) = toneColors(context, tone);
    final text = Theme.of(context).textTheme;
    final defaultIcon = switch (tone) {
      Tone.success => Icons.check_circle_outline,
      Tone.attention => Icons.health_and_safety_outlined,
      Tone.danger => Icons.error_outline,
      _ => Icons.info_outline,
    };
    return Semantics(
      container: true,
      liveRegion: announce,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: _toneDecoration(
          context,
          tone,
          24,
        ).copyWith(color: onSky ? Theme.of(context).colorScheme.surface : null),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon ?? defaultIcon, color: foreground),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title != null) ...[
                        Text(
                          title!,
                          style: text.titleSmall?.copyWith(color: foreground),
                        ),
                      ],
                      Text(
                        message,
                        style: text.bodyMedium?.copyWith(
                          color: foreground,
                          fontWeight: tone == Tone.danger && title == null
                              ? FontWeight.w700
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(spacing: 10, runSpacing: 10, children: actions),
            ],
          ],
        ),
      ),
    );
  }
}

/// Feuille du bas défilante, utilisable avec un texte agrandi à 200 %.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required String title,
  String? subtitle,
  Widget? leading,
  required List<Widget> Function(BuildContext) children,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (ctx) {
    final text = Theme.of(ctx).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (leading != null) ...[leading, const SizedBox(width: 12)],
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title, style: text.titleLarge),
                  ),
                ),
              ],
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(subtitle, style: text.bodyLarge),
            ],
            const SizedBox(height: 16),
            ...children(ctx),
          ],
        ),
      ),
    );
  },
);

/// Question avec deux réponses : refuser à gauche, agir à droite (en rouge si
/// l'action est irréversible).
Future<bool> askConfirmation(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Annuler',
  bool destructive = false,
  bool dismissible = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: dismissible,
    builder: (ctx) {
      final scheme = Theme.of(ctx).colorScheme;
      final text = Theme.of(ctx).textTheme;
      return Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: text.titleLarge),
                ),
                const SizedBox(height: 10),
                BulletText(message, style: text.bodyLarge),
                const SizedBox(height: 20),
                ButtonPair(
                  first: OutlinedButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    child: Text(cancelLabel, textAlign: TextAlign.center),
                  ),
                  second: FilledButton(
                    style: destructive
                        ? FilledButton.styleFrom(
                            backgroundColor: scheme.error,
                            foregroundColor: scheme.onError,
                          )
                        : null,
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: Text(confirmLabel, textAlign: TextAlign.center),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
  return result == true;
}

/// Confirmation réservée aux actions irréversibles.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) => askConfirmation(
  context,
  title: title,
  message: message,
  confirmLabel: confirmLabel,
  destructive: true,
);

/// Message bref en bas d'écran, avec une annulation possible.
void showMessage(BuildContext context, String message, {VoidCallback? onUndo}) {
  final messenger = ScaffoldMessenger.of(context);
  final ink = Theme.of(context).colorScheme.onInverseSurface;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        persist: false,
        duration: Duration(seconds: onUndo == null ? 4 : 8),
        padding: EdgeInsets.fromLTRB(24, 8, onUndo == null ? 24 : 12, 8),
        content: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Expanded(child: Text(message)),
              if (onUndo != null)
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: ink),
                  onPressed: () {
                    messenger.hideCurrentSnackBar();
                    onUndo();
                  },
                  child: Text(
                    'Annuler',
                    style: TextStyle(
                      decoration: TextDecoration.underline,
                      decorationColor: ink,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
}

/// Lignes à choix unique, avec un rond plein devant le choix actuel.
class RadioRows<T> extends StatelessWidget {
  const RadioRows({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.inset = 0,
  });

  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;
  final double inset;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (i, entry) in options.entries.indexed) ...[
        if (i > 0) Divider(indent: inset + 40, endIndent: inset),
        Semantics(
          inMutuallyExclusiveGroup: true,
          checked: entry.key == value,
          child: ListTile(
            contentPadding: EdgeInsets.symmetric(horizontal: inset),
            leading: Icon(
              entry.key == value
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
            ),
            title: Text(entry.value),
            onTap: () => onChanged(entry.key),
          ),
        ),
      ],
    ],
  );
}

/// Réglage à choix unique : la valeur actuelle est visible, les choix s'ouvrent
/// dans une feuille avec de grandes cibles.
class ChoiceTile<T> extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
    this.help,
    this.hue = Hue.mint,
  });

  final Hue hue;
  final IconData icon;
  final String title;
  final String? help;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  Future<void> _open(BuildContext context) async {
    final chosen = await showAppSheet<T>(
      context,
      title: title,
      subtitle: help,
      children: (ctx) => [
        RadioRows<T>(
          value: value,
          options: options,
          onChanged: (v) => Navigator.of(ctx).pop(v),
        ),
      ],
    );
    if (chosen != null && chosen != value) onChanged(chosen);
  }

  @override
  Widget build(BuildContext context) => ListTile(
    leading: IconBadge(icon, hue),
    title: Text(title),
    subtitle: Text(options[value] ?? '$value'),
    trailing: const Icon(Icons.expand_more),
    onTap: () => _open(context),
  );
}

/// Groupe de lignes dans une même carte, séparées par un filet.
class TileGroup extends StatelessWidget {
  const TileGroup({super.key, required this.children, this.indent = 76});

  final List<Widget> children;

  /// Début du filet, aligné sur le texte des lignes.
  final double indent;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) Divider(indent: indent, endIndent: 16),
          children[i],
        ],
      ],
    ),
  );
}

/// Passe en mode plein soleil d'une seule touche, sans chercher dans les
/// réglages (l'écran est justement illisible à ce moment-là).
class SunModeButton extends ConsumerWidget {
  const SunModeButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(sunModeProvider);
    return SkyIconButton(
      tooltip: active ? 'Quitter le mode plein soleil' : 'Mode plein soleil',
      selected: active,
      icon: active ? Icons.light_mode : Icons.light_mode_outlined,
      onPressed: () => toggleSunMode(ref),
    );
  }
}
