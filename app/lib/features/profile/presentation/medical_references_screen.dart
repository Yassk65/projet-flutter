import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/features/profile/presentation/profile_providers.dart';
import 'package:sante_faso/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Écran des ressources médicales officielles :
/// contient uniquement des liens vers l'OMS et l'orientation vers un médecin ou un CSPS.
/// Aucune fiche médicale n'est rédigée de mémoire.
class MedicalReferencesScreen extends ConsumerWidget {
  const MedicalReferencesScreen({super.key});

  Future<void> _openUrl(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Impossible d\'ouvrir le lien externe (vérifiez votre connexion internet).',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final refsAsync = ref.watch(medicalReferencesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Ressources médicales OMS')),
      body: refsAsync.when(
        loading: () => const AppLoadingView(),
        error: (_, _) => AppErrorView(
          message: 'Impossible de charger les ressources locales.',
          onRetry: () => ref.invalidate(medicalReferencesProvider),
        ),
        data: (refs) {
          if (refs.isEmpty) {
            return const AppEmptyView(
              icon: Icons.menu_book_outlined,
              title: 'Aucune ressource disponible',
              subtitle:
                  'En cas de doute médical, consultez directement un médecin, un pharmacien ou un CSPS.',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              MedicalDisclaimerBanner(message: l10n.medicalDisclaimerFull),
              const SizedBox(height: 16),
              for (final item in refs) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.summary,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Source : ${item.sourceName} (${item.sourceDate})',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => _openUrl(context, item.sourceUrl),
                          icon: const Icon(Icons.open_in_new),
                          label: const Text('Consulter la page officielle'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
          );
        },
      ),
    );
  }
}
