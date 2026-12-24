import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/config/app_config.dart';
import 'package:sante_faso/core/providers/core_providers.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/features/care_map/domain/care_poi.dart';
import 'package:sante_faso/features/care_map/presentation/care_map_providers.dart';
import 'package:url_launcher/url_launcher.dart';

class CareMapScreen extends ConsumerStatefulWidget {
  const CareMapScreen({super.key});

  @override
  ConsumerState<CareMapScreen> createState() => _CareMapScreenState();
}

class _CareMapScreenState extends ConsumerState<CareMapScreen> {
  final MapController _mapController = MapController();

  // Centre par défaut : Ouagadougou
  double _centerLat = burkinaCities.first.latitude;
  double _centerLng = burkinaCities.first.longitude;
  String _selectedAreaLabel = burkinaCities.first.name;

  CarePoiCategory? _categoryFilter;
  bool _showList = false;
  bool _loading = true;
  bool _locationPermissionDenied = false;
  bool _fromCache = false;
  String? _warningBanner;
  String? _errorMessage;
  List<CarePoiEntity> _pois = const [];

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _loadPois(forceRefresh: false));
  }

  /// Recentre la carte si elle a déjà été affichée. Sinon, elle s'ouvrira
  /// directement sur `_centerLat` / `_centerLng` (voir `initialCenter`).
  void _recenterMap(double zoom) {
    if (_showList) return;
    try {
      _mapController.move(LatLng(_centerLat, _centerLng), zoom);
    } catch (_) {
      // Carte pas encore affichée (premier chargement en cours).
    }
  }

  Future<void> _useCurrentLocation() async {
    setState(() {
      _loading = true;
      _locationPermissionDenied = false;
      _errorMessage = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!mounted) return;
      if (!serviceEnabled) {
        setState(() {
          _loading = false;
          _warningBanner =
              'Le GPS est désactivé sur votre téléphone. Activez-le ou choisissez une ville ci-dessous.';
        });
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (!mounted) return;
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          _loading = false;
          _locationPermissionDenied = true;
        });
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 12),
        ),
      );
      if (!mounted) return;
      setState(() {
        _centerLat = pos.latitude;
        _centerLng = pos.longitude;
        _selectedAreaLabel = 'Ma position';
      });
      _recenterMap(14);
      await _loadPois(forceRefresh: false);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _warningBanner =
            'Position GPS indisponible. Vous pouvez rechercher autour d\'une ville.';
      });
    }
  }

  Future<void> _selectCity(BurkinaCityPreset city) async {
    setState(() {
      _centerLat = city.latitude;
      _centerLng = city.longitude;
      _selectedAreaLabel = city.name;
      _locationPermissionDenied = false;
    });
    _recenterMap(13.5);
    await _loadPois(forceRefresh: false);
  }

  Future<void> _loadPois({required bool forceRefresh}) async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final repo = await ref.read(careMapRepositoryProvider.future);
      final result = await repo.findNearbyPois(
        latitude: _centerLat,
        longitude: _centerLng,
        radiusMeters: 6000,
        forceRefresh: forceRefresh,
      );
      if (!mounted) return;
      setState(() {
        _pois = result.pois;
        _fromCache = result.fromCache;
        _warningBanner = result.warningMessage;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = 'Impossible de charger les lieux de soins.';
      });
    }
  }

  Future<void> _callPhone(String phone) async {
    final cleaned = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri(scheme: 'tel', path: cleaned);
    await launchUrl(uri);
  }

  Future<void> _openDirections(CarePoiEntity poi) async {
    final geoUri = Uri.parse(
      'geo:${poi.latitude},${poi.longitude}?q=${poi.latitude},${poi.longitude}(${Uri.encodeComponent(poi.name)})',
    );
    final ok = await launchUrl(geoUri, mode: LaunchMode.externalApplication);
    if (!ok) {
      final webUri = Uri.parse(
        'https://www.openstreetmap.org/directions?to=${poi.latitude}%2C${poi.longitude}',
      );
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    }
  }

  void _showPoiSheet(CarePoiEntity poi) {
    final distM = poi.distanceMetersFrom(_centerLat, _centerLng);
    final distLabel = distM < 1000
        ? '${distM.round()} m'
        : '${(distM / 1000).toStringAsFixed(1)} km';

    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    poi.category == CarePoiCategory.pharmacy
                        ? Icons.local_pharmacy_outlined
                        : Icons.local_hospital_outlined,
                    size: 32,
                    color: Theme.of(ctx).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          poi.name,
                          style: Theme.of(ctx).textTheme.titleLarge,
                        ),
                        Text('${poi.category.labelFr} • à $distLabel'),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (poi.address != null)
                Text('Adresse : ${poi.address!}'),
              if (poi.openingHoursRaw != null)
                Text('Horaires (OSM) : ${poi.openingHoursRaw!}'),
              if (poi.category == CarePoiCategory.pharmacy) ...[
                const SizedBox(height: 8),
                Text(
                  'Vérifiez toujours sur place ou par téléphone si la pharmacie est ouverte. '
                  'SANTÉ+ FASO n\'indique pas de statut « pharmacie de garde » sans source officielle datée.',
                  style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  if (poi.phone != null)
                    FilledButton.icon(
                      onPressed: () => _callPhone(poi.phone!),
                      icon: const Icon(Icons.phone),
                      label: Text('Appeler (${poi.phone!})'),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => _openDirections(poi),
                    icon: const Icon(Icons.directions),
                    label: const Text('Itinéraire'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showCityPicker() async {
    final chosen = await showModalBottomSheet<BurkinaCityPreset>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Choisir une ville au Burkina Faso',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
            ),
            for (final c in burkinaCities)
              ListTile(
                leading: const Icon(Icons.location_city),
                title: Text(c.name),
                onTap: () => Navigator.of(ctx).pop(c),
              ),
          ],
        ),
      ),
    );
    if (chosen != null) {
      await _selectCity(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _categoryFilter == null
        ? _pois
        : _pois.where((p) => p.category == _categoryFilter).toList();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Carte — $_selectedAreaLabel'),
        actions: [
          IconButton(
            tooltip: 'Choisir une ville',
            onPressed: _showCityPicker,
            icon: const Icon(Icons.location_city_outlined),
          ),
          IconButton(
            tooltip: 'Ma position GPS',
            onPressed: _useCurrentLocation,
            icon: const Icon(Icons.my_location),
          ),
          IconButton(
            tooltip: 'Actualiser cette zone',
            onPressed: () => _loadPois(forceRefresh: true),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_warningBanner != null)
            AppOfflineBanner(message: _warningBanner!),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          selected: _categoryFilter == null,
                          label: const Text('Tout'),
                          onSelected: (_) =>
                              setState(() => _categoryFilter = null),
                        ),
                        const SizedBox(width: 6),
                        ChoiceChip(
                          selected:
                              _categoryFilter == CarePoiCategory.healthCenter,
                          label: const Text('Centres de santé'),
                          onSelected: (_) => setState(
                            () =>
                                _categoryFilter = CarePoiCategory.healthCenter,
                          ),
                        ),
                        const SizedBox(width: 6),
                        ChoiceChip(
                          selected: _categoryFilter == CarePoiCategory.pharmacy,
                          label: const Text('Pharmacies'),
                          onSelected: (_) => setState(
                            () => _categoryFilter = CarePoiCategory.pharmacy,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: false,
                      icon: Icon(Icons.map_outlined),
                      label: Text('Carte'),
                    ),
                    ButtonSegment(
                      value: true,
                      icon: Icon(Icons.list),
                      label: Text('Liste'),
                    ),
                  ],
                  selected: {_showList},
                  onSelectionChanged: (s) =>
                      setState(() => _showList = s.first),
                ),
              ],
            ),
          ),
          Expanded(
            child: _locationPermissionDenied
                ? AppPermissionDeniedView(
                    title: 'Localisation refusée',
                    explanation:
                        'Autorisez la localisation pour centrer la carte autour de vous, '
                        'ou sélectionnez directement une ville au Burkina Faso.',
                    requestLabel: 'Choisir une ville',
                    onRequestAgain: _showCityPicker,
                    onOpenSettings: () =>
                        ref.read(deviceChannelProvider).openAppSettings(),
                  )
                : _loading
                ? const AppLoadingView(
                    message: 'Recherche des centres de santé et pharmacies…',
                  )
                : _errorMessage != null
                ? AppErrorView(
                    message: _errorMessage!,
                    onRetry: () => _loadPois(forceRefresh: true),
                  )
                : _showList
                ? _buildListView(filtered, scheme)
                : _buildMapView(filtered, scheme),
          ),
        ],
      ),
    );
  }

  Widget _buildListView(List<CarePoiEntity> items, ColorScheme scheme) {
    if (items.isEmpty) {
      return AppEmptyView(
        icon: Icons.location_off_outlined,
        title: 'Aucun lieu trouvé dans cette zone',
        subtitle:
            'Les données OpenStreetMap peuvent être incomplètes dans certaines localités. '
            'Essayez une autre ville ou actualisez avec une connexion.',
        actionLabel: 'Choisir une ville',
        actionIcon: Icons.location_city,
        onAction: _showCityPicker,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final poi = items[index];
        final distM = poi.distanceMetersFrom(_centerLat, _centerLng);
        final distLabel = distM < 1000
            ? '${distM.round()} m'
            : '${(distM / 1000).toStringAsFixed(1)} km';

        return Card(
          child: ListTile(
            leading: Icon(
              poi.category == CarePoiCategory.pharmacy
                  ? Icons.local_pharmacy_outlined
                  : Icons.local_hospital_outlined,
              color: poi.category == CarePoiCategory.pharmacy
                  ? scheme.primary
                  : scheme.error,
              size: 30,
            ),
            title: Text(poi.name),
            subtitle: Text(
              '${poi.category.labelFr} • à $distLabel'
              '${poi.address != null ? '\n${poi.address}' : ''}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showPoiSheet(poi),
          ),
        );
      },
    );
  }

  Widget _buildMapView(List<CarePoiEntity> items, ColorScheme scheme) {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: LatLng(_centerLat, _centerLng),
            initialZoom: 13.5,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: AppConfig.osmUserAgentPackageName,
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: LatLng(_centerLat, _centerLng),
                  width: 36,
                  height: 36,
                  child: Icon(
                    Icons.my_location,
                    color: scheme.primary,
                    size: 28,
                  ),
                ),
                for (final poi in items)
                  Marker(
                    point: LatLng(poi.latitude, poi.longitude),
                    width: 44,
                    height: 44,
                    child: IconButton(
                      tooltip: poi.name,
                      onPressed: () => _showPoiSheet(poi),
                      icon: Icon(
                        poi.category == CarePoiCategory.pharmacy
                            ? Icons.local_pharmacy
                            : Icons.local_hospital,
                        color: poi.category == CarePoiCategory.pharmacy
                            ? Colors.green.shade800
                            : Colors.red.shade700,
                        size: 30,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        Positioned(
          bottom: 16,
          right: 12,
          child: Material(
            color: scheme.surface.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => launchUrl(
                Uri.parse('https://www.openstreetmap.org/copyright'),
                mode: LaunchMode.externalApplication,
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text(
                  '© OpenStreetMap (ODbL)',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 10,
          left: 12,
          child: Chip(
            label: Text(
              '${items.length} lieu(x)${_fromCache ? ' (cache)' : ''}',
            ),
          ),
        ),
        Positioned(
          bottom: 16,
          left: 16,
          child: FilledButton.tonalIcon(
            onPressed: () {
              final c = _mapController.camera.center;
              setState(() {
                _centerLat = c.latitude;
                _centerLng = c.longitude;
                _selectedAreaLabel = 'Zone carte';
              });
              _loadPois(forceRefresh: true);
            },
            icon: const Icon(Icons.search),
            label: const Text('Rechercher ici'),
          ),
        ),
      ],
    );
  }
}
