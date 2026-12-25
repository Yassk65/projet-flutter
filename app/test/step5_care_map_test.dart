import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sante_faso/core/database/app_database.dart';
import 'package:sante_faso/features/care_map/data/drift_care_map_repository.dart';
import 'package:sante_faso/features/care_map/domain/care_poi.dart';

class _StubOverpassClient implements OverpassClient {
  int callCount = 0;
  bool shouldFail = false;
  List<CarePoiEntity> response = const [];

  @override
  Future<List<CarePoiEntity>> queryNearby({
    required double latitude,
    required double longitude,
    required double radiusMeters,
  }) async {
    callCount++;
    if (shouldFail) throw Exception('offline');
    return response;
  }
}

/// Remplace les serveurs : chaque requête reçoit la réponse suivante.
class _FakeServers implements HttpClientAdapter {
  _FakeServers(this.replies);

  /// Code HTTP et corps, ou `null` si le réseau est coupé.
  final List<(int, Object)?> replies;
  final hosts = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final reply = replies[hosts.length];
    hosts.add(options.uri.host);
    if (reply == null) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    return ResponseBody.fromString(
      jsonEncode(reply.$2),
      reply.$1,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Future<List<CarePoiEntity>> _queryWith(_FakeServers servers) =>
    HttpOverpassClient(
      dio: Dio()..httpClientAdapter = servers,
      retryPauses: const [Duration.zero],
    ).queryNearby(latitude: 12.3714, longitude: -1.5197, radiusMeters: 5000);

const _busy = (504, {'error': 'busy'});
const _onePharmacy = (
  200,
  {
    'elements': [
      {
        'type': 'node',
        'id': 1,
        'lat': 12.37,
        'lon': -1.52,
        'tags': {'amenity': 'pharmacy'},
      },
    ],
  },
);

void main() {
  test('serveur saturé : essaie les autres, puis recommence', () async {
    final servers = _FakeServers([_busy, _busy, _busy, _busy, _onePharmacy]);
    expect(await _queryWith(servers), hasLength(1));
    expect(servers.hosts.toSet(), hasLength(3));
    expect(servers.hosts, hasLength(5));
  });

  test('hors ligne : un seul tour, sans insister', () async {
    final servers = _FakeServers([null, null, null]);
    await expectLater(_queryWith(servers), throwsA(isA<DioException>()));
    expect(servers.hosts, hasLength(3));
  });

  test('réponse vide pour cause de surcharge : passe au serveur suivant', () async {
    final servers = _FakeServers([
      (200, {'elements': <Object>[], 'remark': 'runtime error: timed out'}),
      _onePharmacy,
    ]);
    expect(await _queryWith(servers), hasLength(1));
  });

  test('parseOverpassElements extrait pharmacies et centres de santé sans inventer de statut de garde', () {
    final now = DateTime(2026, 12, 23);
    final pois = HttpOverpassClient.parseOverpassElements(
      [
        {
          'type': 'node',
          'id': 101,
          'lat': 12.3714,
          'lon': -1.5197,
          'tags': {
            'amenity': 'pharmacy',
            'name': 'Pharmacie du Centre',
            'phone': '+226 25 30 00 00',
            'addr:city': 'Ouagadougou',
          },
        },
        {
          'type': 'way',
          'id': 202,
          'center': {'lat': 12.3800, 'lon': -1.5100},
          'tags': {
            'amenity': 'hospital',
            'name': 'CHU Yalgado Ouédraogo',
          },
        },
      ],
      now,
    );

    expect(pois.length, equals(2));
    expect(pois[0].category, equals(CarePoiCategory.pharmacy));
    expect(pois[0].phone, equals('+226 25 30 00 00'));
    expect(pois[1].category, equals(CarePoiCategory.healthCenter));
  });

  test('DriftCareMapRepository met en cache les POI et bascule sur le cache en mode hors ligne', () async {
    final db = AppDatabase.forTesting();
    addTearDown(db.close);
    var now = DateTime(2026, 12, 23, 10, 0);
    final stub = _StubOverpassClient()
      ..response = [
        CarePoiEntity(
          id: 'node:1',
          category: CarePoiCategory.healthCenter,
          name: 'CSPS Secteur 15',
          latitude: 12.372,
          longitude: -1.520,
          cachedAt: now,
        ),
        CarePoiEntity(
          id: 'node:2',
          category: CarePoiCategory.pharmacy,
          name: 'Pharmacie Faso',
          latitude: 12.375,
          longitude: -1.522,
          cachedAt: now,
        ),
      ];

    final repo = DriftCareMapRepository(
      db,
      stub,
      cacheTtl: const Duration(hours: 24),
      nowProvider: () => now,
    );

    // 1er appel : interroge Overpass et met en cache
    final first = await repo.findNearbyPois(latitude: 12.3714, longitude: -1.5197);
    expect(first.fromCache, isFalse);
    expect(first.pois.length, equals(2));
    expect(stub.callCount, equals(1));

    // 2e appel : lit directement le cache sans re-solliciter Overpass
    final second = await repo.findNearbyPois(latitude: 12.3714, longitude: -1.5197);
    expect(second.fromCache, isTrue);
    expect(stub.callCount, equals(1));

    // Après expiration + hors ligne => repli gracieux sur les données en cache
    now = now.add(const Duration(hours: 30));
    stub.shouldFail = true;
    final offline = await repo.findNearbyPois(latitude: 12.3714, longitude: -1.5197);
    expect(offline.fromCache, isTrue);
    expect(offline.pois.length, equals(2));
    expect(offline.warningMessage, isNotNull);
  
    // Une ville éloignée n'affiche pas les lieux d'une autre.
    final far = await repo.findNearbyPois(latitude: 11.1771, longitude: -4.2979);
    expect(far.pois, isEmpty);
    expect(far.warningMessage, isNotNull);
  });
}
