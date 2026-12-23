import 'dart:math';

enum CarePoiCategory {
  healthCenter('health_center', 'Centre de santé'),
  pharmacy('pharmacy', 'Pharmacie');

  const CarePoiCategory(this.code, this.labelFr);

  final String code;
  final String labelFr;

  static CarePoiCategory fromCode(String raw) {
    return raw == 'pharmacy'
        ? CarePoiCategory.pharmacy
        : CarePoiCategory.healthCenter;
  }
}

class CarePoiEntity {
  const CarePoiEntity({
    required this.id,
    required this.category,
    this.subType,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.address,
    this.city,
    this.phone,
    this.openingHoursRaw,
    required this.cachedAt,
  });

  final String id;
  final CarePoiCategory category;
  final String? subType;
  final String name;
  final double latitude;
  final double longitude;
  final String? address;
  final String? city;
  final String? phone;
  final String? openingHoursRaw;
  final DateTime cachedAt;

  /// Distance approximative (formule de Haversine) en mètres.
  double distanceMetersFrom(double fromLat, double fromLng) {
    const earthRadius = 6371000.0;
    final dLat = _degToRad(latitude - fromLat);
    final dLng = _degToRad(longitude - fromLng);
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_degToRad(fromLat)) *
            cos(_degToRad(latitude)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  static double _degToRad(double deg) => deg * (pi / 180.0);
}

class CarePoiSearchResult {
  const CarePoiSearchResult({
    required this.pois,
    required this.fromCache,
    this.warningMessage,
  });

  final List<CarePoiEntity> pois;
  final bool fromCache;
  final String? warningMessage;
}

class BurkinaCityPreset {
  const BurkinaCityPreset({
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final double latitude;
  final double longitude;
}

/// Villes de référence au Burkina Faso pour rechercher même sans GPS ou si
/// l'autorisation de localisation est refusée.
const List<BurkinaCityPreset> burkinaCities = [
  BurkinaCityPreset(name: 'Ouagadougou', latitude: 12.3714, longitude: -1.5197),
  BurkinaCityPreset(name: 'Bobo-Dioulasso', latitude: 11.1771, longitude: -4.2979),
  BurkinaCityPreset(name: 'Koudougou', latitude: 12.2526, longitude: -2.3627),
  BurkinaCityPreset(name: 'Ouahigouya', latitude: 13.5828, longitude: -2.4216),
  BurkinaCityPreset(name: 'Banfora', latitude: 10.6333, longitude: -4.7667),
  BurkinaCityPreset(name: 'Dédougou', latitude: 12.4634, longitude: -3.4608),
  BurkinaCityPreset(name: 'Kaya', latitude: 13.0917, longitude: -1.0844),
  BurkinaCityPreset(name: 'Tenkodogo', latitude: 11.7800, longitude: -0.3697),
  BurkinaCityPreset(name: "Fada N'Gourma", latitude: 12.0616, longitude: 0.3584),
  BurkinaCityPreset(name: 'Gaoua', latitude: 10.3309, longitude: -3.1753),
  BurkinaCityPreset(name: 'Dori', latitude: 14.0354, longitude: -0.0345),
  BurkinaCityPreset(name: 'Manga', latitude: 11.6636, longitude: -1.0731),
  BurkinaCityPreset(name: 'Ziniaré', latitude: 12.5819, longitude: -1.2971),
];
