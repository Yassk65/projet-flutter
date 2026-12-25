import 'package:flutter_test/flutter_test.dart';

import 'support/mock_channels.dart';
import 'support/parcours_utilisateur.dart';
import 'support/test_app.dart';

void main() {
  setUp(mockPlatformChannels);

  testWidgets('parcours complet d\'un nouveau patient', (tester) async {
    usePhoneSize(tester);
    final app = await pumpTestApp(
      tester,
      withProfile: false,
      overpass: FakeOverpass(pois: [testPharmacy]),
    );

    await parcoursNouveauPatient(tester);

    expect(
      app.notifications.scheduled,
      isNotEmpty,
      reason: 'le médicament ajouté doit programmer des rappels',
    );
  });
}
