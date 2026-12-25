import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/widgets/scene.dart';
import 'package:sante_faso/core/widgets/sky.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';

/// Bandeau d'information médicale obligatoire sur les écrans médicaux et explicatifs.
class MedicalDisclaimerBanner extends StatelessWidget {
  const MedicalDisclaimerBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Avertissement médical',
    child: Notice(tone: Tone.attention, message: message),
  );
}

/// État d'un écran sans contenu : grande icône, titre, phrase et actions,
/// alignés à gauche comme le reste de la page.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actions = const [],
    this.color,
    this.announce = false,
    this.inset = 8,
    this.scene,
  });

  final IconData icon;
  final String title;
  final String? message;
  final List<Widget> actions;

  /// Couleur du texte posé sur le ciel ; celle de la page par défaut.
  final Color? color;
  final bool announce;
  final double inset;

  /// Illustration (`assets/scenes`) : remplace l'icône et centre le message.
  final String? scene;

  @override
  Widget build(BuildContext context) {
    final illustrated = scene != null && canShowScene(context);
    return Semantics(
      container: true,
      liveRegion: announce,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: inset, vertical: 8),
        child: DefaultTextStyle.merge(
          textAlign: illustrated ? TextAlign.center : null,
          child: Column(
            crossAxisAlignment: illustrated
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              if (illustrated)
                Entrance(child: Scene(scene!, width: 230))
              else
                Icon(
                  icon,
                  size: 44,
                  color: color ?? Theme.of(context).colorScheme.primary,
                ),
              const SizedBox(height: 14),
              HeadlineText(title, color: color),
              if (message != null) ...[
                const SizedBox(height: 6),
                Text(
                  message!,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: color),
                ),
              ],
              for (final (i, action) in actions.indexed) ...[
                SizedBox(height: i == 0 ? 18 : 10),
                action,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// État chargement standard accessible.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({super.key, this.message = 'Chargement en cours…'});

  final String message;

  @override
  Widget build(BuildContext context) =>
      StateMessage(icon: Icons.schedule, title: message, announce: true);
}

/// État vide standard avec action optionnelle.
class AppEmptyView extends StatelessWidget {
  const AppEmptyView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.scene,
  });

  final String? scene;

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => StateMessage(
    icon: icon,
    title: title,
    message: subtitle,
    scene: scene,
    actions: [
      if (actionLabel != null && onAction != null)
        PrimaryButton(
          label: actionLabel!,
          icon: actionIcon ?? Icons.add,
          onPressed: onAction,
        ),
    ],
  );
}

/// État erreur standard avec bouton Réessayer.
class AppErrorView extends StatelessWidget {
  const AppErrorView({
    super.key,
    required this.message,
    this.title = 'Une erreur est survenue',
    this.onRetry,
    this.retryLabel = 'Réessayer',
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) => StateMessage(
    icon: Icons.error_outline,
    title: title,
    message: message,
    announce: true,
    actions: [
      if (onRetry != null)
        PrimaryButton(
          label: retryLabel,
          icon: Icons.refresh,
          onPressed: onRetry,
        ),
    ],
  );
}

/// État permission refusée standard avec bouton vers les paramètres.
class AppPermissionDeniedView extends StatelessWidget {
  const AppPermissionDeniedView({
    super.key,
    required this.icon,
    required this.title,
    required this.explanation,
    this.onRequestAgain,
    this.onOpenSettings,
    this.requestLabel = 'Autoriser',
    this.settingsLabel = 'Ouvrir les paramètres',
  });

  final IconData icon;
  final String title;
  final String explanation;
  final VoidCallback? onRequestAgain;
  final VoidCallback? onOpenSettings;
  final String requestLabel;
  final String settingsLabel;

  @override
  Widget build(BuildContext context) => StateMessage(
    icon: icon,
    title: title,
    message: explanation,
    actions: [
      if (onRequestAgain != null)
        PrimaryButton(
          label: requestLabel,
          icon: Icons.check_circle_outline,
          onPressed: onRequestAgain,
        ),
      if (onOpenSettings != null)
        SecondaryButton(
          label: settingsLabel,
          icon: Icons.settings_outlined,
          onPage: true,
          onPressed: onOpenSettings,
        ),
    ],
  );
}
