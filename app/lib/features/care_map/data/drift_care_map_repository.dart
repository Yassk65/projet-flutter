import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:sante_faso/core/config/app_config.dart';
import 'package:sante_faso/core/database/app_database.dart';
import 'package:sante_faso/core/logging/safe_logger.dart';
import 'package:sante_faso/features/care_map/domain/care_map_repository.dart';
import 'package:sante_faso/features/care_map/domain/care_poi.dart';

/// Client Overpass abstrait pour permettre les tests sans accès réseau.
abstract interface class OverpassClient {
  Future<List<CarePoiEntity>> queryNearby({
    required double latitude,
    required double longitude,
    required double radiusMeters,
  });
}

class HttpOverpassClient implements OverpassClient {
  HttpOverpassClient({
    Dio? dio,
    this.retryPauses = const [Duration(seconds: 3), Duration(seconds: 8)],
    this.maxDuration = const Duration(seconds: 45),
  })
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 12),
              receiveTimeout: const Duration(seconds: 22),
              headers: const {
                'User-Agent':
                    'SanteFaso/1.0 (${AppConfig.osmUserAgentPackageName})',
                'Accept': 'application/json',
              },
            ),
          );

  /// Serveurs publics gratuits, souvent saturés : essayés l'un après l'autre.
  static const List<String> endpoints = [
    'https://overpass-api.de/api/interpreter',
    'https://overpass.kumi.systems/api/interpreter',
    'https://overpass.private.coffee/api/interpreter',
  ];

  final Dio _dio;

  /// Pause avant chaque nouveau tour des serveurs, comme ils le demandent.
  final List<Duration> retryPauses;

  /// Au-delà, aucun nouvel essai n'est lancé.
  final Duration maxDuration;

  @override
  Future<List<CarePoiEntity>> queryNearby({
    required double latitude,
    required double longitude,
    required double radiusMeters,
  }) async {
    final radius = radiusMeters.clamp(500, 15000).round();
    // Position arrondie à ~100 m : suffisant pour chercher, plus discret.
    final around =
        '(around:$radius,${latitude.toStringAsFixed(3)},${longitude.toStringAsFixed(3)});';
    final query =
        '[out:json][timeout:18];('
        'nwr["amenity"="pharmacy"]$around'
        r'nwr["amenity"~"^(hospital|clinic|doctors)$"]'
        '$around'
        r'nwr["healthcare"~"^(hospital|clinic|centre|pharmacy)$"]'
        '$around'
        ');out center 600;';

    final watch = Stopwatch()..start();
    Object? lastError;
    for (var round = 0; round <= retryPauses.length; round++) {
      if (round > 0) await Future<void>.delayed(retryPauses[round - 1]);
      var serverAnswered = false;
      for (final endpoint in endpoints) {
        if (watch.elapsed >= maxDuration) break;
        try {
          return await _query(endpoint, query);
        } on DioException catch (e) {
          lastError = e;
          if (e.type != DioExceptionType.connectionError) serverAnswered = true;
        } on FormatException catch (e) {
          lastError = e;
          serverAnswered = true;
        }
      }
      // Aucun serveur joignable : c'est le téléphone qui est hors ligne.
      if (!serverAnswered) break;
    }
    throw lastError ?? const FormatException('overpass_unavailable');
  }

  Future<List<CarePoiEntity>> _query(String endpoint, String query) async {
    final res = await _dio.post<Map<String, dynamic>>(
      endpoint,
      data: {'data': query},
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
    final elements = res.data?['elements'];
    // Surchargé, Overpass peut répondre 200 avec une liste vide et une
    // remarque : ce n'est pas « aucun lieu ».
    if (elements is! List ||
        (elements.isEmpty && res.data?['remark'] != null)) {
      throw const FormatException('overpass_incomplete');
    }
    return parseOverpassElements(elements, DateTime.now());
  }

  /// Parse purement les éléments Overpass en `CarePoiEntity`.
  /// Ne crée JAMAIS de statut « pharmacie de garde ».
  static List<CarePoiEntity> parseOverpassElements(
    List<dynamic> elements,
    DateTime cachedAt,
  ) {
    final seen = <String>{};
    final out = <CarePoiEntity>[];

    for (final raw in elements) {
      if (raw is! Map<String, dynamic>) continue;
      final type = (raw['type'] as String?) ?? 'node';
      final osmId = raw['id'];
      if (osmId == null) continue;
      final id = '$type:$osmId';
      if (!seen.add(id)) continue;

      final center = raw['center'] as Map<String, dynamic>?;
      final lat = (raw['lat'] as num?)?.toDouble() ??
          (center?['lat'] as num?)?.toDouble();
      final lon = (raw['lon'] as num?)?.toDouble() ??
          (center?['lon'] as num?)?.toDouble();
      if (lat == null || lon == null) continue;

      final tags = (raw['tags'] as Map<String, dynamic>?) ?? const {};
      final amenity = (tags['amenity'] as String?)?.toLowerCase();
      final healthcare = (tags['healthcare'] as String?)?.toLowerCase();

      final isPharmacy = amenity == 'pharmacy' || healthcare == 'pharmacy';
      final category = isPharmacy
          ? CarePoiCategory.pharmacy
          : CarePoiCategory.healthCenter;

      final rawName = (tags['name'] as String?)?.trim();
      final fallbackName = isPharmacy
          ? 'Pharmacie (nom non renseigné sur OSM)'
          : 'Centre de santé (nom non renseigné sur OSM)';

      final street = (tags['addr:street'] as String?)?.trim();
      final suburb = (tags['addr:suburb'] as String?)?.trim();
      final city = (tags['addr:city'] as String?)?.trim();
      final addressParts = [
        if (street != null && street.isNotEmpty) street,
        if (suburb != null && suburb.isNotEmpty) suburb,
        if (city != null && city.isNotEmpty) city,
      ];

      final phone =
          (tags['phone'] as String?)?.trim() ??
          (tags['contact:phone'] as String?)?.trim();

      out.add(
        CarePoiEntity(
          id: id,
          category: category,
          subType: amenity ?? healthcare,
          name: (rawName != null && rawName.isNotEmpty) ? rawName : fallbackName,
          latitude: lat,
          longitude: lon,
          address: addressParts.isEmpty ? null : addressParts.join(', '),
          city: city,
          phone: (phone != null && phone.isNotEmpty) ? phone : null,
          openingHoursRaw: (tags['opening_hours'] as String?)?.trim(),
          cachedAt: cachedAt,
        ),
      );
    }

    return out;
  }
}

class DriftCareMapRepository implements CareMapRepository {
  DriftCareMapRepository(
    this._db,
    this._overpass, {
    this.cacheTtl = const Duration(hours: 48),
    this.minRequestInterval = const Duration(seconds: 5),
    DateTime Function()? nowProvider,
  }) : _now = nowProvider ?? DateTime.now;

  final AppDatabase _db;
  final OverpassClient _overpass;
  final Duration cacheTtl;
  final Duration minRequestInterval;
  final DateTime Function() _now;

  DateTime? _lastNetworkCall;

  /// Arrondit les coordonnées sur une grille de ~5 km (0.05°) pour maximiser
  /// la réutilisation du cache local et réduire les appels Overpass.
  static String buildGridKey(double lat, double lng) {
    final gLat = (lat * 20).round() / 20.0;
    final gLng = (lng * 20).round() / 20.0;
    return '${gLat.toStringAsFixed(2)},${gLng.toStringAsFixed(2)}';
  }

  @override
  Future<CarePoiSearchResult> findNearbyPois({
    required double latitude,
    required double longitude,
    double radiusMeters = 5000,
    bool forceRefresh = false,
  }) async {
    final now = _now();
    final key = buildGridKey(latitude, longitude);

    // 1. Vérifie le cache valide pour cette zone
    final cachedRows = await (_db.select(
      _db.poiCache,
    )..where((t) => t.bboxKey.equals(key))).get();
    final hasFreshCache =
        cachedRows.isNotEmpty &&
        cachedRows.any((r) => r.expiresAt.isAfter(now));

    if (hasFreshCache && !forceRefresh) {
      return CarePoiSearchResult(
        pois: _sortByDistance(cachedRows.map(_mapRow).toList(), latitude, longitude),
        fromCache: true,
      );
    }

    // 2. Respecte l'intervalle minimal entre appels Overpass (anti-429)
    if (_lastNetworkCall != null &&
        now.difference(_lastNetworkCall!) < minRequestInterval &&
        cachedRows.isNotEmpty) {
      return CarePoiSearchResult(
        pois: _sortByDistance(cachedRows.map(_mapRow).toList(), latitude, longitude),
        fromCache: true,
        warningMessage: 'Résultats en cache affichés pour respecter les limites OpenStreetMap.',
      );
    }

    // 3. Requête Overpass avec repli sur cache local en cas d'échec ou hors ligne
    try {
      _lastNetworkCall = now;
      final fetched = await _overpass.queryNearby(
        latitude: latitude,
        longitude: longitude,
        radiusMeters: radiusMeters,
      );
      final expires = now.add(cacheTtl);

      await _db.transaction(() async {
        await (_db.delete(_db.poiCache)..where((t) => t.bboxKey.equals(key))).go();
        for (final poi in fetched) {
          await _db.into(_db.poiCache).insertOnConflictUpdate(
            PoiCacheCompanion.insert(
              id: poi.id,
              category: poi.category.code,
              subType: Value(poi.subType),
              name: poi.name,
              latitude: poi.latitude,
              longitude: poi.longitude,
              address: Value(poi.address),
              city: Value(poi.city),
              phone: Value(poi.phone),
              openingHoursRaw: Value(poi.openingHoursRaw),
              bboxKey: key,
              cachedAt: now,
              expiresAt: expires,
            ),
          );
        }
      });

      SafeLogger.info('care_map', 'overpass_loaded');
      return CarePoiSearchResult(
        pois: _sortByDistance(fetched, latitude, longitude),
        fromCache: false,
      );
    } catch (e) {
      SafeLogger.warn('care_map', 'overpass_fallback_cache');
      // Repli sur le cache de cette zone, sinon sur les lieux proches déjà vus.
      final rows = cachedRows.isNotEmpty
          ? cachedRows
          : await _db.select(_db.poiCache).get();
      final fallback = [
        for (final poi in rows.map(_mapRow))
          if (poi.distanceMetersFrom(latitude, longitude) <= 30000) poi,
      ];
      return CarePoiSearchResult(
        pois: _sortByDistance(fallback, latitude, longitude),
        fromCache: true,
        warningMessage: fallback.isEmpty
            ? 'Hors ligne, ou serveur de carte occupé.'
            : 'Hors ligne, ou serveur de carte occupé : voici les lieux enregistrés.',
      );
    }
  }

  static List<CarePoiEntity> _sortByDistance(
    List<CarePoiEntity> items,
    double lat,
    double lng,
  ) {
    final sorted = List<CarePoiEntity>.from(items);
    sorted.sort(
      (a, b) => a
          .distanceMetersFrom(lat, lng)
          .compareTo(b.distanceMetersFrom(lat, lng)),
    );
    return sorted;
  }

  static CarePoiEntity _mapRow(PoiCacheData r) {
    return CarePoiEntity(
      id: r.id,
      category: CarePoiCategory.fromCode(r.category),
      subType: r.subType,
      name: r.name,
      latitude: r.latitude,
      longitude: r.longitude,
      address: r.address,
      city: r.city,
      phone: r.phone,
      openingHoursRaw: r.openingHoursRaw,
      cachedAt: r.cachedAt,
    );
  }
}
