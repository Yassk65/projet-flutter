import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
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

    return Scaffold(
      appBar: AppBar(title: const Text('Aide batterie et rappels')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Pourquoi certains téléphones bloquent les rappels ?',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Pour économiser la batterie, certains constructeurs (Tecno, Infinix, itel, Xiaomi…) '
            'coupent les applications en arrière-plan. Suivez ces étapes pour fiabiliser vos rappels.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _brandGuides.map((g) {
              return ChoiceChip(
                selected: g.key == activeKey,
                label: Text(g.label),
                onSelected: (_) => setState(() => _selectedKey = g.key),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activeGuide.label,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < activeGuide.steps.length; i++) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 13,
                          child: Text('${i + 1}'),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            activeGuide.steps[i],
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () async {
              await ref.read(deviceChannelProvider).openBatterySettings();
            },
            icon: const Icon(Icons.battery_saver),
            label: const Text('Ouvrir les paramètres batterie'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final ok = await ref
                  .read(notificationServiceProvider)
                  .sendTestNotification();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    ok
                        ? 'Notification test envoyée.'
                        : 'Notifications bloquées : autorisez-les dans les paramètres.',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.notifications_active_outlined),
            label: const Text('Envoyer une notification test'),
          ),
        ],
      ),
    );
  }
}
