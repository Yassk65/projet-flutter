import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

/// Parcours complet d'un nouveau patient, partagé par le test sur PC
/// (`test/parcours_utilisateur_test.dart`) et le test sur appareil Android
/// (`integration_test/parcours_utilisateur_test.dart`) :
/// premier lancement → PIN → profil → médicament → prise du jour → tension → carte.
Future<void> parcoursNouveauPatient(WidgetTester tester) async {
  Finder field(String label) => find.widgetWithText(TextField, label);
  Future<void> next() => tapVisible(tester, find.text('Continuer'));

  // 1. Premier lancement : pages de bienvenue, puis la mention médicale est obligatoire.
  await pumpUntilFound(tester, find.textContaining('Bienvenue sur'));
  for (final title in ['Vos prises', 'Un carnet', 'Vos données,']) {
    await tapVisible(tester, find.text('Suivant'));
    await pumpUntilFound(tester, find.textContaining(title));
  }
  await tapVisible(tester, find.text('Commencer'));
  await pumpUntilFound(tester, find.byType(CheckboxListTile));
  await next();
  await pumpUntilFound(
    tester,
    find.text('Veuillez confirmer avoir lu la mention de sécurité médicale.'),
  );
  await tapVisible(tester, find.byType(CheckboxListTile));
  await next();

  // 2. Code PIN.
  await pumpUntilFound(tester, find.text('Créer votre code PIN'));
  await tester.enterText(field('Code PIN (4 à 6 chiffres)'), testPin);
  await tester.enterText(field('Confirmer le code PIN'), testPin);
  await next();

  // 3. Biométrie facultative, puis 4. profil.
  await pumpUntilFound(tester, find.text('Déverrouillage par biométrie'));
  await next();
  await pumpUntilFound(tester, field('Nom ou prénom'));
  await tester.enterText(field('Nom ou prénom'), 'Awa');
  await next();

  // 5. Notifications : on termine sans déclencher la fenêtre système.
  await pumpUntilFound(tester, find.text('Terminer et ouvrir'));
  await tapVisible(tester, find.text('Terminer et ouvrir'));
  await pumpUntilFound(tester, find.text('Bonjour Awa'));

  // 6. Ajout d'un médicament avec le rappel quotidien proposé.
  await openTab(tester, 'Médicaments');
  await pumpUntilFound(tester, find.text('Ajouter un médicament'));
  await tapVisible(tester, find.text('Ajouter un médicament').last);
  await pumpUntilFound(tester, field('Nom du médicament *'));
  await tester.enterText(field('Nom du médicament *'), 'Metformine');
  await tester.enterText(field('Dosage *'), '500 mg');
  FocusManager.instance.primaryFocus?.unfocus();
  await scrollTo(tester, find.text('Enregistrer les rappels'));
  await tapVisible(tester, find.text('Enregistrer les rappels'));
  await pumpUntilFound(tester, find.textContaining('Metformine'));

  // 7. La prochaine prise apparaît sur l'accueil (demain si l'heure est passée).
  await openTab(tester, "Aujourd'hui");
  await pumpUntilFound(tester, find.textContaining('Metformine'));

  // 8. Mesure de tension dans le carnet.
  // Le message « enregistré » (4 s) couvrirait le bouton du bas de page.
  await tester.pump(const Duration(seconds: 5));
  await tester.pump(const Duration(seconds: 1));
  await openTab(tester, 'Carnet');
  await pumpUntilFound(tester, find.text('Aucune mesure sur cette période'));
  await tapVisible(tester, find.text('Ajouter une mesure'));
  await pumpUntilFound(tester, field('Systolique (mmHg) *'));
  await tester.enterText(field('Systolique (mmHg) *'), '130');
  await tester.enterText(field('Diastolique (mmHg) *'), '82');
  FocusManager.instance.primaryFocus?.unfocus();
  await scrollTo(tester, find.text('Enregistrer'));
  await tapVisible(tester, find.text('Enregistrer'));
  await pumpUntilFound(tester, find.textContaining('130/82'));

  // 9. Carte des soins : la pharmacie renvoyée par l'API est listée.
  await openTab(tester, 'Carte');
  await pumpUntilFound(tester, find.text('Liste'));
  await tapVisible(tester, find.text('Liste'));
  await pumpUntilFound(tester, find.text('Pharmacie de test'));
}
