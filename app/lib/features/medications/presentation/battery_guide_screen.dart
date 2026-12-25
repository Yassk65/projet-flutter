import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/theme/app_theme.dart';
import 'package:sante_faso/core/widgets/sky.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
import 'package:sante_faso/core/providers/core_providers.dart';
import 'package:sante_faso/features/medications/presentation/medication_providers.dart';

class _BrandGuide {
  const _BrandGuide({
    required this.key,
    required this.label,
    required this.steps,
  });

  final String key;
  final String label;
  final List<String> steps;
}

const List<_BrandGuide> _brandGuides = [
  _BrandGuide(
    key: 'tecno',
    label: 'Tecno / Infinix / itel (HiOS / XOS)',
    steps: [
      'Ouvrez « Gestionnaire de téléphone » (Phone Master) → « Gestion du démarrage automatique ».',
      'Activez le démarrage automatique pour SANTÉ+ FASO.',
      'Dans Paramètres → Batterie → Économie d\'énergie des applications, sélectionnez SANTÉ+ FASO puis « Ne pas optimiser / Sans restriction ».',
      'Dans les applications récentes, verrouillez la carte SANTÉ+ FASO (icône cadenas si disponible).',
    ],
  ),
  _BrandGuide(
    key: 'xiaomi',
    label: 'Xiaomi / Redmi / POCO (MIUI / HyperOS)',
    steps: [
      'Ouvrez Paramètres → Applications → Gérer les applications → SANTÉ+ FASO.',
      'Activez « Démarrage automatique en arrière-plan ».',
      'Appuyez sur « Économiseur de batterie » et choisissez « Pas de restriction ».',
      'Vérifiez que « Afficher sur l\'écran de verrouillage » est activé dans Notifications.',
    ],
  ),
  _BrandGuide(
    key: 'samsung',
    label: 'Samsung (One UI)',
    steps: [
      'Ouvrez Paramètres → Applications → SANTÉ+ FASO → Batterie.',
      'Sélectionnez « Non restreinte ».',
      'Dans Maintenance de l\'appareil → Batterie → Limites d\'utilisation en arrière-plan, ajoutez SANTÉ+ FASO aux « Applications jamais en veille ».',
    ],
  ),
  _BrandGuide(
    key: 'android',
    label: 'Autres téléphones Android',
    steps: [
      'Ouvrez Paramètres → Applications → SANTÉ+ FASO → Batterie.',
      'Choisissez « Non restreinte » ou « Ne pas optimiser ».',
      'Dans Paramètres → Applications → Accès spéciaux → Alarmes et rappels, autorisez SANTÉ+ FASO.',
    ],
  ),
];

class BatteryGuideScreen extends ConsumerStatefulWidget {
  const BatteryGuideScreen({super.key});

  @override
  ConsumerState<BatteryGuideScreen> createState() => _BatteryGuideScreenState();
}

class _BatteryGuideScreenState extends ConsumerState<BatteryGuideScreen> {
  String? _selectedKey;

  @override
  Widget build(BuildContext context) {
    final deviceAsync = ref.watch(deviceInfoProvider);
    final detected = deviceAsync.value?.normalizedBrand ?? 'android';
    final normalizedDetected = (detected == 'infinix' || detected == 'itel')
        ? 'tecno'
        : _brandGuides.any((g) => g.key == detected)
        ? detected
        : 'android';
    final activeKey = _selectedKey ?? normalizedDetected;
    final activeGuide = _brandGuides.firstWhere(
      (g) => g.key == activeKey,
      orElse: () => _brandGuides.last,
    );

    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return SkyPage(
      header: const SkyHeader(
        back: true,
        title: 'Aide batterie et rappels',
        art: 'batterie',
      ),
      children: [
        PageText(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pourquoi certains téléphones bloquent les rappels ?',
                style: text.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                'Pour économiser la batterie, certains constructeurs (Tecno, Infinix, itel, Xiaomi…) '
                'coupent les applications en arrière-plan. Suivez ces étapes pour fiabiliser vos rappels.',
                style: text.bodyLarge,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: RadioRows<String>(
            inset: 16,
            value: activeKey,
            options: {for (final g in _brandGuides) g.key: g.label},
            onChanged: (key) => setState(() => _selectedKey = key),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(activeGuide.label, style: text.titleLarge),
                for (final (i, step) in activeGuide.steps.indexed) ...[
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          shape: BoxShape.circle,
                          border: AppTones.of(context).isSun
                              ? Border.all(color: scheme.outline, width: 2)
                              : null,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: text.titleSmall,
                          textScaler: cappedScaler(context, 17, 20),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(step, style: text.bodyLarge),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: 'Ouvrir les paramètres batterie',
          compact: true,
          onPressed: () =>
              ref.read(deviceChannelProvider).openBatterySettings(),
        ),
        const SizedBox(height: 10),
        SecondaryButton(
          label: 'Envoyer une notification test',
          icon: Icons.notifications_active_outlined,
          onPage: true,
          onPressed: () async {
            final ok = await ref
                .read(notificationServiceProvider)
                .sendTestNotification();
            if (!context.mounted) return;
            showMessage(
              context,
              ok ? 'Notification test envoyée.' : 'Notifications bloquées : autorisez-les dans les paramètres.',
            );
          },
        ),
      ],
    );
  }
}
