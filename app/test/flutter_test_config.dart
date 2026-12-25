import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Chargé automatiquement avant chaque fichier de test.
///
/// Charge Outfit, la police de l'app, et Roboto (repli sur Android) : la police de test par défaut est
/// beaucoup plus large et signalerait de faux débordements.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final outfit = FontLoader('Outfit');
  for (final weight in ['Regular', 'Bold']) {
    outfit.addFont(
      File('assets/fonts/Outfit-$weight.ttf')
          .readAsBytes()
          .then(ByteData.sublistView),
    );
  }
  await outfit.load();
  // Seuls des clients simulés sont utilisés : aucun test ne dépend du réseau.
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    final fonts = [
      for (final weight in ['regular', 'medium', 'bold'])
        File('$root/bin/cache/artifacts/material_fonts/roboto-$weight.ttf'),
    ].where((f) => f.existsSync()).toList();
    // « FlutterTest » : police utilisée quand un style ne précise pas de famille
    // (libellés des boutons). Sur Android, c'est aussi Roboto.
    for (final family in ['Roboto', 'FlutterTest']) {
      final loader = FontLoader(family);
      for (final file in fonts) {
        loader.addFont(file.readAsBytes().then((b) => ByteData.sublistView(b)));
      }
      await loader.load();
    }
  }
  await testMain();
}
