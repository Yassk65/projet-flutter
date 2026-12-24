import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Permissions renvoyées par le canal natif de `geolocator`.
const permissionDenied = 0;
const permissionDeniedForever = 1;
const permissionWhileInUse = 2;

/// Remplace les services natifs absents des tests sur PC.
void mockPlatformChannels({
  bool gpsEnabled = true,
  int locationPermission = permissionWhileInUse,
}) {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final tmp = Directory.systemTemp.createTempSync('sante_faso_test');
  addTearDown(() {
    try {
      tmp.deleteSync(recursive: true);
    } on FileSystemException {
      // Cache de tuiles encore ouvert sous Windows : dossier temporaire laissé au système.
    }
  });

  messenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (_) async => tmp.path,
  );
  messenger.setMockMethodCallHandler(
    const MethodChannel('flutter.baseflow.com/geolocator'),
    (call) async => switch (call.method) {
      'isLocationServiceEnabled' => gpsEnabled,
      'checkPermission' || 'requestPermission' => locationPermission,
      'getCurrentPosition' => <String, dynamic>{
        'latitude': 11.1771,
        'longitude': -4.2979,
        'timestamp': DateTime(2026, 12, 24).millisecondsSinceEpoch,
        'accuracy': 10.0,
        'altitude': 0.0,
        'heading': 0.0,
        'speed': 0.0,
        'speed_accuracy': 0.0,
      },
      _ => null,
    },
  );
}

void usePhoneSize(WidgetTester tester) =>
    useScreenSize(tester, const Size(400, 860));

void useScreenSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
