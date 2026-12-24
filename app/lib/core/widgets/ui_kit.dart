import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/theme/app_theme.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';

/// Composants communs de SANTÉ+ FASO (voir `docs/DESIGN_UX.md`).

/// Largeur maximale du contenu : au-delà, les lignes deviennent pénibles à lire.
const double kMaxContentWidth = 680;

/// Vrai si le texte est trop agrandi (ou l'écran trop étroit) pour placer deux
/// boutons côte à côte.
bool needsStackedLayout(BuildContext context) {
  final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
  return MediaQuery.sizeOf(context).width / scale < 330;
}

/// Page défilante : marges constantes, contenu centré sur grand écran.
class PageList extends StatelessWidget {
  const PageList({
    super.key,
    required this.children,
    this.bottomPadding = 24,
    this.physics,
  });

  final List<Widget> children;
  final double bottomPadding;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final side = math.max(
        16.0,
        (constraints.maxWidth - kMaxContentWidth) / 2,
      );
      return ListView(
        physics: physics,
        padding: EdgeInsets.fromLTRB(side, 12, side, bottomPadding),
        children: children,
      );
    },
  );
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
          const Divider(),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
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
    required this.icon,
    required this.onPressed,
    this.busy = false,
    this.busyLabel = 'Un instant…',
  });

  final String label;
  final String busyLabel;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton.icon(
      onPressed: busy ? null : onPressed,
      icon: busy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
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
        const SizedBox(width: 12),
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
    padding: const EdgeInsets.only(top: 24, bottom: 10),
    child: SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Semantics(
            header: true,
            child: Text(text, style: Theme.of(context).textTheme.titleMedium),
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
    border: strong ? Border.all(color: foreground, width: 2) : null,
  );
}

/// Étiquette d'état : icône + mot.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.tone,
    required this.icon,
    required this.label,
  });

  final Tone tone;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final (_, foreground) = toneColors(context, tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: _toneDecoration(context, tone, 8),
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
  });

  /// Erreur : lue immédiatement par TalkBack.
  const Notice.error(this.message, {super.key, this.actions = const []})
    : tone = Tone.danger,
      title = null,
      icon = null,
      announce = true;

  final Tone tone;
  final String message;
  final String? title;
  final IconData? icon;
  final List<Widget> actions;
  final bool announce;

  @override
  Widget build(BuildContext context) {
    final (_, foreground) = toneColors(context, tone);
    final text = Theme.of(context).textTheme;
    final defaultIcon = switch (tone) {
      Tone.success => Icons.check_circle,
      Tone.attention => Icons.health_and_safety_outlined,
      Tone.danger => Icons.error_outline,
      _ => Icons.info_outline,
    };
    return Semantics(
      container: true,
      liveRegion: announce,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: _toneDecoration(context, tone, 12),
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
                        const SizedBox(height: 4),
                      ],
                      Text(
                        message,
                        style: text.bodyMedium?.copyWith(color: foreground),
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
  required List<Widget> Function(BuildContext) children,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (ctx) {
    final text = Theme.of(ctx).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(header: true, child: Text(title, style: text.titleLarge)),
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

/// Confirmation réservée aux actions irréversibles.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      final scheme = Theme.of(ctx).colorScheme;
      return AlertDialog(
        scrollable: true,
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return result == true;
}

/// Message bref en bas d'écran, avec une annulation possible.
void showMessage(BuildContext context, String message, {VoidCallback? onUndo}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        persist: false,
        duration: Duration(seconds: onUndo == null ? 4 : 8),
        action: onUndo == null
            ? null
            : SnackBarAction(label: 'Annuler', onPressed: onUndo),
      ),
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
  });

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
        for (final entry in options.entries)
          ListTile(
            selected: entry.key == value,
            leading: Icon(
              entry.key == value
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
            ),
            title: Text(entry.value),
            onTap: () => Navigator.of(ctx).pop(entry.key),
          ),
      ],
    );
    if (chosen != null && chosen != value) onChanged(chosen);
  }

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    subtitle: Text(options[value] ?? '$value'),
    trailing: const Icon(Icons.expand_more),
    onTap: () => _open(context),
  );
}

/// Groupe de lignes dans une même carte, séparées par un filet.
class TileGroup extends StatelessWidget {
  const TileGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const Divider(),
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
    return IconButton(
      tooltip: active ? 'Quitter le mode plein soleil' : 'Mode plein soleil',
      isSelected: active,
      icon: const Icon(Icons.wb_sunny_outlined),
      selectedIcon: const Icon(Icons.wb_sunny),
      onPressed: () => toggleSunMode(ref),
    );
  }
}
