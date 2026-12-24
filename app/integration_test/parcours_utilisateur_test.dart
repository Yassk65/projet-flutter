import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/support/parcours_utilisateur.dart';
import '../test/support/test_app.dart';

/// À lancer sur un émulateur ou un téléphone Android :
/// `flutter test integration_test -d <appareil>`
///
/// Attention : Flutter réinstalle puis désinstalle l'app, ses données locales
/// sur cet appareil sont donc perdues.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('parcours complet d\'un nouveau patient sur appareil', (
    tester,
  ) async {
    final app = await pumpTestApp(
      tester,
      withProfile: false,
      overpass: FakeOverpass(pois: [testPharmacy]),
    );

    await parcoursNouveauPatient(tester);

    expect(app.notifications.scheduled, isNotEmpty);
  });
}
