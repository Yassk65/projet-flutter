import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/theme/app_theme.dart';
import 'package:sante_faso/core/widgets/scene.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
import 'package:url_launcher/url_launcher.dart';

/// Les trois gestes les plus utiles après la prise, en cartes de couleur.
class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        'Noter une mesure',
        Icons.favorite,
        Hue.coral,
        () => context.push('/health-log/new'),
      ),
      (
        'Scanner une ordonnance',
        Icons.document_scanner_outlined,
        Hue.lilac,
        () => context.push('/scan'),
      ),
      ('Trouver des soins', Icons.place, Hue.sky, () => context.go('/map')),
    ];
    final stacked = needsStackedLayout(context);
    final cards = [
      for (final (i, (label, icon, hue, onTap)) in items.indexed)
        Entrance(
          delay: i + 1,
          child: _ShortcutCard(
            label: label,
            icon: icon,
            hue: hue,
            onTap: onTap,
            row: stacked,
          ),
        ),
    ];
    if (stacked) {
      return Column(
        children: [
          for (final (i, card) in cards.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            card,
          ],
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, card) in cards.indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(child: card),
          ],
        ],
      ),
    );
  }
}

class _ShortcutCard extends StatelessWidget {
  const _ShortcutCard({
    required this.label,
    required this.icon,
    required this.hue,
    required this.onTap,
    required this.row,
  });

  final String label;
  final IconData icon;
  final Hue hue;
  final VoidCallback onTap;

  /// Icône et texte sur une ligne, quand le texte est agrandi.
  final bool row;

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    final (background, ink) = tones.hues[hue]!;
    final words = Text(
      label,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(color: ink),
    );
    final badge = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, color: ink, size: 25),
    );
    return Semantics(
      container: true,
      button: true,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: tones.isSun
              ? BorderSide(color: ink, width: 2)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: row
                ? Row(
                    children: [
                      badge,
                      const SizedBox(width: 12),
                      Expanded(child: words),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [badge, const SizedBox(height: 14), words],
                  ),
          ),
        ),
      ),
    );
  }
}

/// La personne de confiance du profil, à joindre d'une touche.
class LovedOneCard extends StatelessWidget {
  const LovedOneCard({super.key, this.name, this.phone});

  final String? name;
  final String? phone;

  Future<void> _call(BuildContext context) async {
    final number = phone!.replaceAll(RegExp(r'[^0-9+]'), '');
    var opened = false;
    try {
      opened = await launchUrl(Uri(scheme: 'tel', path: number));
    } catch (_) {
      // Pas d'application téléphone (tablette) : message ci-dessous.
    }
    if (!opened && context.mounted) {
      showMessage(context, 'Appel impossible depuis cet appareil.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    final text = Theme.of(context).textTheme;
    final (background, ink) = tones.hues[Hue.sun]!;
    final callable = phone?.trim().isNotEmpty ?? false;
    final who = name?.trim().isNotEmpty ?? false ? name!.trim() : 'mon proche';

    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(32),
        side: tones.isSun ? BorderSide(color: ink, width: 2) : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Jamais loin de vos proches',
                    style: text.titleLarge?.copyWith(color: ink),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    callable ? 'Besoin de parler ou d\'un coup de main ?' : 'Ajoutez une personne de confiance à joindre d\'une touche.',
                    style: text.bodyMedium?.copyWith(color: ink),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: callable
                        ? () => _call(context)
                        : () => context.push('/profile/edit'),
                    icon: Icon(callable ? Icons.phone : Icons.person_add_alt_1),
                    label: Text(
                      callable ? 'Appeler $who' : 'Ajouter un proche',
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (canShowScene(context))
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Scene(Scenes.famille, width: 138),
            ),
        ],
      ),
    );
  }
}
