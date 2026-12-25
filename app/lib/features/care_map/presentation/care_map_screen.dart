import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sante_faso/core/config/app_config.dart';
import 'package:sante_faso/core/providers/core_providers.dart';
import 'package:sante_faso/core/theme/app_theme.dart';
import 'package:sante_faso/core/widgets/scene.dart';
import 'package:sante_faso/core/widgets/sky.dart';
import 'package:sante_faso/core/widgets/state_views.dart';
import 'package:sante_faso/core/widgets/ui_kit.dart';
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

  /// Vrai si l'avertissement vient d'une recherche qu'on peut relancer.
  bool _canRetry = false;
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
          _warningBanner = 'Le GPS est désactivé sur votre téléphone. Activez-le ou choisissez une ville ci-dessous.';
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
        _warningBanner = 'Position GPS indisponible. Vous pouvez rechercher autour d\'une ville.';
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

  /// Numéro de la dernière recherche : une réponse tardive pour une ancienne
  /// zone ne remplace pas la nouvelle.
  int _searchId = 0;

  Future<void> _loadPois({required bool forceRefresh}) async {
    final searchId = ++_searchId;
    setState(() {
      _loading = true;
      _warningBanner = null;
      _canRetry = false;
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
      if (!mounted || searchId != _searchId) return;
      setState(() {
        _pois = result.pois;
        _fromCache = result.fromCache;
        _warningBanner = result.warningMessage;
        _canRetry = result.warningMessage != null;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || searchId != _searchId) return;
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

  String _distanceLabel(CarePoiEntity poi) {
    final meters = poi.distanceMetersFrom(_centerLat, _centerLng);
    return meters < 1000
        ? '${meters.round()} m'
        : '${(meters / 1000).toStringAsFixed(1).replaceAll('.', ',')} km';
  }

  void _showPoiSheet(CarePoiEntity poi) {
    final distLabel = _distanceLabel(poi);
    showAppSheet<void>(
      context,
      title: poi.name,
      subtitle: '${poi.category.labelFr}, à $distLabel',
      children: (ctx) => [
        if (poi.address != null) Text('Adresse : ${poi.address!}'),
        if (poi.openingHoursRaw != null)
          Text('Horaires indiqués : ${poi.openingHoursRaw!}'),
        if (poi.category == CarePoiCategory.pharmacy) ...[
          const SizedBox(height: 10),
          const Notice(
            tone: Tone.attention,
            icon: Icons.schedule,
            message:
                'Vérifiez par téléphone ou sur place que la pharmacie est ouverte. '
                'L\'application ne connaît pas les pharmacies de garde.',
          ),
        ],
        const SizedBox(height: 16),
        PrimaryButton(
          label: 'Itinéraire',
          icon: Icons.directions,
          onPressed: () => _openDirections(poi),
        ),
        if (poi.phone != null) ...[
          const SizedBox(height: 10),
          SecondaryButton(
            onPressed: () => _callPhone(poi.phone!),
            icon: Icons.phone_outlined,
            label: 'Appeler le ${poi.phone!}',
          ),
        ],
      ],
    );
  }

  Future<void> _showCityPicker() async {
    final chosen = await showAppSheet<BurkinaCityPreset>(
      context,
      title: 'Choisir une ville',
      children: (ctx) => [
        for (final c in burkinaCities)
          ListTile(
            leading: const Icon(Icons.location_city),
            title: Text(c.name),
            onTap: () => Navigator.of(ctx).pop(c),
          ),
      ],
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
    final tones = AppTones.of(context);
    final showMap =
        !_locationPermissionDenied && _errorMessage == null && !_showList;

    final header = SkyHeader(
      // La carte garde au moins 40 % de l'écran, même en paysage ou avec un
      // texte très agrandi : l'en-tête défile alors sur lui-même.
      maxHeight: MediaQuery.sizeOf(context).height * 0.6,
      title: 'Carte — $_selectedAreaLabel',
      actions: [
        SkyIconButton(
          tooltip: 'Actualiser cette zone',
          icon: Icons.refresh,
          onPressed: _loading ? null : () => _loadPois(forceRefresh: true),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_warningBanner != null) ...[
            Notice(
              tone: Tone.neutral,
              onSky: true,
              icon: _canRetry ? Icons.cloud_off : Icons.info_outline,
              message: _warningBanner!,
              actions: [
                if (_canRetry)
                  OutlinedButton.icon(
                    onPressed: () => _loadPois(forceRefresh: true),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                  ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          ButtonPair(
            first: OutlinedButton.icon(
              style: pageButtonStyle(context, onSky: true),
              onPressed: _showCityPicker,
              icon: const Icon(Icons.location_city_outlined),
              label: const Text('Ville'),
            ),
            second: Tooltip(
              message: 'Ma position GPS',
              child: OutlinedButton.icon(
                style: pageButtonStyle(context, onSky: true),
                onPressed: _useCurrentLocation,
                icon: const Icon(Icons.my_location),
                label: const Text('Près de moi'),
              ),
            ),
            secondFlex: 2,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (category, label) in const [
                (null, 'Tout'),
                (CarePoiCategory.healthCenter, 'Centres de santé'),
                (CarePoiCategory.pharmacy, 'Pharmacies'),
              ])
                ChoicePill(
                  onSky: true,
                  selected: _categoryFilter == category,
                  label: label,
                  onSelected: (_) => setState(() => _categoryFilter = category),
                ),
              ActionChip(
                backgroundColor: tones.skyButton,
                side: tones.isSun ? null : BorderSide(color: tones.skyButton),
                avatar: Icon(_showList ? Icons.map_outlined : Icons.list),
                label: Text(_showList ? 'Voir la carte' : 'Liste'),
                onPressed: () => setState(() => _showList = !_showList),
              ),
            ],
          ),
        ],
      ),
    );

    return Scaffold(
      // De bas en haut : l'en-tête est peint par-dessus la carte, qui remonte
      // ainsi sous ses coins arrondis.
      body: Column(
        verticalDirection: VerticalDirection.up,
        children: [
          Expanded(
            child: showMap
                ? Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        top: -32,
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: _buildMapView(filtered),
                      ),
                    ],
                  )
                : _locationPermissionDenied
                ? _scrolling(
                    AppPermissionDeniedView(
                      icon: Icons.location_off_outlined,
                      title: 'Localisation refusée',
                      explanation:
                          'Autorisez la localisation pour centrer la carte autour de vous, '
                          'ou sélectionnez directement une ville au Burkina Faso.',
                      requestLabel: 'Choisir une ville',
                      onRequestAgain: _showCityPicker,
                      onOpenSettings: () =>
                          ref.read(deviceChannelProvider).openAppSettings(),
                    ),
                  )
                : _errorMessage != null
                ? _scrolling(
                    AppErrorView(
                      message: _errorMessage!,
                      onRetry: () => _loadPois(forceRefresh: true),
                    ),
                  )
                : _loading
                ? _scrolling(
                    const AppLoadingView(
                      message: 'Recherche des centres de santé et pharmacies…',
                    ),
                  )
                : _buildListView(filtered),
          ),
          header,
        ],
      ),
    );
  }

  /// Contenu qui passe sous la barre du bas sans y rester caché.
  Widget _scrolling(Widget child) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      12,
      16,
      12,
      24 + MediaQuery.paddingOf(context).bottom,
    ),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );

  Widget _buildListView(List<CarePoiEntity> items) {
    if (items.isEmpty) {
      return _scrolling(
        AppEmptyView(
          icon: Icons.location_off_outlined,
          scene: Scenes.centre,
          title: _canRetry
              ? 'Lieux non chargés'
              : 'Aucun lieu trouvé dans cette zone',
          subtitle: 'La carte est parfois incomplète. Essayez une autre ville, ou actualisez avec une connexion.',
          actionLabel: 'Choisir une ville',
          actionIcon: Icons.location_city,
          onAction: _showCityPicker,
        ),
      );
    }

    return _scrolling(
      TileGroup(
        indent: 70,
        children: [
          for (final poi in items)
            ListTile(
              leading: _PoiSymbol(category: poi.category),
              title: Text(poi.name),
              subtitle: Text(
                '${poi.category.labelFr}, à ${_distanceLabel(poi)}'
                '${poi.address != null ? '\n${poi.address}' : ''}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showPoiSheet(poi),
            ),
        ],
      ),
    );
  }

  String _countLabel(int count) {
    if (_loading) return 'Recherche des lieux…';
    if (count == 0) {
      return _canRetry ? 'Lieux non chargés' : 'Aucun lieu trouvé ici';
    }
    final places = count == 1 ? '1 lieu' : '$count lieux';
    if (!_fromCache) return places;
    return count == 1 ? '$places enregistré' : '$places enregistrés';
  }

  Widget _buildMapView(List<CarePoiEntity> items) {
    final scheme = Theme.of(context).colorScheme;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Stack(
      children: [
        Semantics(
          label:
              'Carte de ${items.length} lieu${items.length > 1 ? 'x' : ''} de soins. '
              'La liste donne les mêmes lieux.',
          child: FlutterMap(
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
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.my_location,
                        color: Color(0xFF121316),
                        size: 28,
                      ),
                    ),
                  ),
                  for (final poi in items)
                    Marker(
                      point: LatLng(poi.latitude, poi.longitude),
                      width: 48,
                      height: 48,
                      child: Semantics(
                        button: true,
                        label: '${poi.name}, ${poi.category.labelFr}',
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _showPoiSheet(poi),
                          child: ExcludeSemantics(
                            child: _PoiSymbol(category: poi.category),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          bottom: bottom + 12,
          right: 12,
          child: Material(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => launchUrl(
                Uri.parse('https://www.openstreetmap.org/copyright'),
                mode: LaunchMode.externalApplication,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      '© OpenStreetMap (ODbL)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 46,
          left: 12,
          child: Semantics(
            liveRegion: true,
            child: StatusBadge(
              tone: Tone.neutral,
              onMap: true,
              icon: _loading ? Icons.sync : Icons.place_outlined,
              label: _countLabel(items.length),
            ),
          ),
        ),
        Positioned(
          bottom: bottom + 72,
          left: 16,
          right: 16,
          child: Center(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                side: const BorderSide(color: Colors.white, width: 3),
              ),
              onPressed: _loading
                  ? null
                  : () {
                      final c = _mapController.camera.center;
                      setState(() {
                        _centerLat = c.latitude;
                        _centerLng = c.longitude;
                        _selectedAreaLabel = 'Zone choisie';
                      });
                      _loadPois(forceRefresh: true);
                    },
              icon: const Icon(Icons.search),
              label: const Text('Rechercher ici'),
            ),
          ),
        ),
      ],
    );
  }
}

/// Repère d'un lieu : pharmacie = carré et croix, centre de santé = rond et H.
/// La forme suffit à les distinguer, sans la couleur.
class _PoiSymbol extends StatelessWidget {
  const _PoiSymbol({required this.category});

  final CarePoiCategory category;

  @override
  Widget build(BuildContext context) {
    final pharmacy = category == CarePoiCategory.pharmacy;
    // Couleurs fixes : le fond de carte est clair dans tous les thèmes.
    return Center(
      widthFactor: 1,
      child: Container(
        width: 38,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: pharmacy ? const Color(0xFF0A6B3B) : const Color(0xFF121316),
          shape: pharmacy ? BoxShape.rectangle : BoxShape.circle,
          borderRadius: pharmacy ? BorderRadius.circular(9) : null,
          border: Border.all(color: Colors.white, width: 3),
        ),
        child: pharmacy
            ? const Icon(Icons.add, size: 26, color: Colors.white)
            : const Text(
                'H',
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}
