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

void main() {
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
  });
}
