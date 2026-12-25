import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/widgets/scene.dart';
import 'package:sante_faso/core/widgets/sky.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
import 'package:sante_faso/l10n/app_localizations.dart';

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return SkyPage(
      header: const SkyHeader(
        back: true,
        title: 'Mentions légales et sécurité',
        scene: Scenes.securite,
      ),
      children: [
        MedicalDisclaimerBanner(message: l10n.medicalDisclaimerFull),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'À propos de SANTÉ+ FASO',
          body:
              'SANTÉ+ FASO accompagne au quotidien les patients chroniques du Burkina Faso '
              '(diabète, hypertension, drépanocytose, paludisme récurrent), leurs familles et leurs aidants : '
              'rappels de prises, carnet de suivi, lecture d\'ordonnance et carte des lieux de soins.\n'
              'Application créée par Yassine Ouedraogo, Sadia Segda et Jordy Poda.\n'
              'Contact : +00 000 000 000 000',
        ),
        const SizedBox(height: 12),
        const _SectionCard(
          title: 'Protection de vos données',
          body:
              '• Vos données de santé (profil, médicaments, rappels, carnet) sont stockées localement '
              'dans une base chiffrée (SQLite3MultipleCiphers) dont la clé reste sur cet appareil.\n'
              '• Aucun compte n\'est requis pour les rappels ni pour le carnet.\n'
              '• Les photos d\'ordonnances en attente hors ligne sont chiffrées en AES-256-GCM.\n'
              '• Le serveur d\'analyse IA ne conserve ni vos images ni le texte de vos ordonnances.\n'
              '• Aucune porte dérobée n\'existe sur le code PIN.',
        ),
        const SizedBox(height: 12),
        const _SectionCard(
          title: 'Intelligence artificielle et ordonnances',
          body:
              '• Toute explication générée par IA est affichée comme « non vérifiée ».\n'
              '• Un champ illisible est laissé vide et marqué « À vérifier ».\n'
              '• Aucun rappel n\'est créé sans votre relecture face à la photo et votre validation explicite.',
        ),
        const SizedBox(height: 12),
        const _SectionCard(
          title: 'Carte et pharmacies',
          body:
              'Les données cartographiques proviennent d\'OpenStreetMap (contributeurs ODbL). '
              'Elles peuvent être incomplètes selon la zone. SANTÉ+ FASO n\'affiche jamais de statut '
              '« pharmacie de garde » sans source officielle fiable et datée.',
        ),
        const SizedBox(height: 16),
        PageText(
          child: Text(
            'Version 1.0.0. En cas d\'urgence médicale, rendez-vous immédiatement au CSPS ou hôpital le plus proche.',
            style: text.bodyMedium,
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            BulletText(body, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
