import 'package:sante_faso/features/care_map/domain/care_poi.dart';

abstract interface class CareMapRepository {
  /// Recherche les centres de santé et pharmacies dans un rayon autour de (lat, lng).
  /// Respecte le cache local Drift (`poi_cache`) et bascule dessus si hors ligne / quota Overpass.
  Future<CarePoiSearchResult> findNearbyPois({
    required double latitude,
    required double longitude,
    double radiusMeters = 5000,
    bool forceRefresh = false,
  });
}
