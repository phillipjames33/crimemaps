import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../core/geo/location_service.dart';
import '../../../core/mock/seed_data.dart';
import '../../../core/routing/crime_maps_nav_drawer.dart';
import '../../../core/theme/app_theme.dart';
import '../../camera_radar/domain/camera_model.dart';
import '../../camera_radar/presentation/camera_map_providers.dart';
import '../../incidents/domain/incident_model.dart';
import '../../incidents/presentation/incident_providers.dart';
import '../../incidents/presentation/saved_incidents_controller.dart';
import '../../incidents/presentation/widgets/incident_detail_sheet.dart';
import '../../memorials/data/curated_memorial_repository.dart';
import '../../memorials/domain/memorial_model.dart';
import '../../memorials/presentation/widgets/memorial_detail_sheet.dart';
import '../../monetization/presentation/monetization_controller.dart';
import '../../monetization/presentation/paywall_screen.dart';
import '../../territories/domain/territory_model.dart';
import '../../territories/presentation/territory_providers.dart';
import '../../territories/presentation/widgets/territory_context_sheet.dart';
import '../data/map_style_loader.dart';
import '../domain/map_viewport_state.dart';
import '../domain/navigation_route_model.dart';
import 'map_controller.dart';
import 'map_marker_icon_service.dart';
import 'navigation_controller.dart';
import 'widgets/free_navigation_choice_sheet.dart';
import 'widgets/navigation_hud.dart';
import 'widgets/scope_toggle_bar.dart';

/// All 16 coast-to-coast Hip-Hop Memorials for direct portrait-pin rendering
/// on the live crime map (independent of the Memorials screen's region filter).
final FutureProvider<List<HipHopMemorial>> _allMapMemorialsProvider =
    FutureProvider<List<HipHopMemorial>>((Ref ref) {
  return ref.watch(memorialRepositoryProvider).fetchMemorials();
});

/// Full-screen dark-mode car-navigation Google Map:
/// - Hip-Hop Memorial artist portrait pins (tapping opens [MemorialDetailSheet])
/// - Offender mugshot photo pins & custom severity incident badge pins
///   (tapping opens [IncidentDetailSheet])
/// - Civic transparency public camera pins (ALPR / Traffic / Red-Light)
/// - Translucent Historical Territory polygon overlays & anonymized density cells
/// - Single minimalist floating top search bar with upper-left `☰` menu drawer
///   and expandable Filter Control Panel (zero bottom carousel / floating layer clutter)
class CrimeMapScreen extends ConsumerStatefulWidget {
  const CrimeMapScreen({
    super.key,
    this.cameras,
    this.densityCells,
    this.topBanner,
    this.onRequestOffenderRemoval,
    this.onUpgradeToPro,
    this.markerIconService,
  });

  final List<PublicCamera>? cameras;
  final List<ResidentialDensityCell>? densityCells;
  final Widget? topBanner;
  final void Function(Incident incident)? onRequestOffenderRemoval;
  final VoidCallback? onUpgradeToPro;
  final MapMarkerIconService? markerIconService;

  @override
  ConsumerState<CrimeMapScreen> createState() => _CrimeMapScreenState();
}

class _CrimeMapScreenState extends ConsumerState<CrimeMapScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  GoogleMapController? _mapController;
  String? _darkMapStyle;
  double _renderedZoom = 11.5;
  bool _isUpdatingFromGesture = false;

  static const int _maxUnclusteredMugshotPins = 60;

  late final MapMarkerIconService _iconService;
  final Map<String, BitmapDescriptor> _iconDescriptors =
      <String, BitmapDescriptor>{};
  final Map<String, BitmapDescriptor> _transientFallbackDescriptors =
      <String, BitmapDescriptor>{};
  final Map<String, String> _transientRetryUrls = <String, String>{};
  final Set<String> _pendingIconKeys = <String>{};

  @override
  void initState() {
    super.initState();
    _iconService = widget.markerIconService ?? MapMarkerIconService.instance;
    _renderedZoom = ref.read(mapControllerProvider).zoom;
    unawaited(_loadMapStyle());
    unawaited(_snapToClosestCityOnLaunch());
  }

  Future<void> _snapToClosestCityOnLaunch() async {
    try {
      final fix = await ref
          .read(locationGatewayProvider)
          .getCurrentLocation()
          .timeout(const Duration(seconds: 4));
      if (!mounted) return;
      ref.read(mapControllerProvider.notifier).snapToClosestMajorCityIfUnset(
            latitude: fix.latitude,
            longitude: fix.longitude,
          );
    } catch (_) {
      // Gracefully keep default major city viewport on timeout or GPS error.
    }
  }

  Future<void> _loadMapStyle() async {
    final styleJson = await MapStyleLoader.loadDarkCarNavStyle();
    if (!mounted) return;
    setState(() {
      _darkMapStyle = styleJson;
    });
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _mapController = null;
    super.dispose();
  }

  /// Resolves a custom marker bitmap icon asynchronously and triggers a
  /// rebuild once ready, returning a clean immediate fallback in the meantime.
  ///
  /// When [isPermanent] returns `false` (e.g. a transient mugshot network
  /// timeout), the fallback descriptor is shown without permanently caching it
  /// in [_iconDescriptors] so it automatically refreshes on retry.
  BitmapDescriptor _resolveIcon({
    required String cacheKey,
    required Future<BitmapDescriptor> Function() loader,
    required BitmapDescriptor fallback,
    bool Function()? isPermanent,
    String? retryPhotoUrl,
  }) {
    final cached = _iconDescriptors[cacheKey];
    if (cached != null) return cached;

    final transientFallback = _transientFallbackDescriptors[cacheKey];
    final canRetry =
        retryPhotoUrl != null && _iconService.canRetryMugshot(retryPhotoUrl);
    final shouldLoad =
        !_pendingIconKeys.contains(cacheKey) &&
        (transientFallback == null || canRetry);

    if (shouldLoad) {
      _pendingIconKeys.add(cacheKey);
      unawaited(
        loader().then((BitmapDescriptor descriptor) {
          _pendingIconKeys.remove(cacheKey);
          if (!mounted) return;
          final permanent = isPermanent == null || isPermanent();
          setState(() {
            if (permanent) {
              _iconDescriptors[cacheKey] = descriptor;
              _transientFallbackDescriptors.remove(cacheKey);
              _transientRetryUrls.remove(cacheKey);
            } else {
              _transientFallbackDescriptors[cacheKey] = descriptor;
              if (retryPhotoUrl != null) {
                _transientRetryUrls[cacheKey] = retryPhotoUrl;
              }
            }
          });
        }).catchError((Object _) {
          _pendingIconKeys.remove(cacheKey);
        }),
      );
    }
    return transientFallback ?? fallback;
  }

  Future<void> _animateCameraToState(MapViewportState viewport) async {
    final controller = _mapController;
    if (controller == null) return;
    try {
      await controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(viewport.centerLat, viewport.centerLng),
            zoom: viewport.zoom,
            tilt: viewport.tilt,
            bearing: viewport.bearing,
          ),
        ),
      );
    } catch (_) {
      // Ignore camera animation errors if platform map view is detached.
    }
  }

  Future<void> _focusCoordinate(
    double latitude,
    double longitude, {
    double? zoom,
  }) async {
    final controller = _mapController;
    if (controller == null) return;
    try {
      await controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(latitude, longitude),
            zoom: zoom ?? math.max(_renderedZoom, 14.5),
            tilt: ref.read(mapControllerProvider).tilt,
          ),
        ),
      );
    } catch (_) {
      // Ignore if map view is detached.
    }
  }

  GeoPoint _resolveNavigationOrigin() {
    final liveFix = ref.read(userLocationStreamProvider).valueOrNull;
    if (liveFix != null && !liveFix.isSimulated) {
      return GeoPoint(
        latitude: liveFix.latitude,
        longitude: liveFix.longitude,
      );
    }
    final viewport = ref.read(mapControllerProvider);
    return GeoPoint(
      latitude: viewport.centerLat,
      longitude: viewport.centerLng,
    );
  }

  Future<void> _fitRouteBounds(NavigationRoute route) async {
    final controller = _mapController;
    if (controller == null || route.polylinePoints.isEmpty) return;

    var minLat = route.origin.latitude;
    var maxLat = route.origin.latitude;
    var minLng = route.origin.longitude;
    var maxLng = route.origin.longitude;

    for (final point in route.polylinePoints) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }

    if ((maxLat - minLat).abs() < 0.002) {
      minLat -= 0.002;
      maxLat += 0.002;
    }
    if ((maxLng - minLng).abs() < 0.002) {
      minLng -= 0.002;
      maxLng += 0.002;
    }

    try {
      await controller.animateCamera(
        CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: LatLng(minLat, minLng),
            northeast: LatLng(maxLat, maxLng),
          ),
          72,
        ),
      );
    } catch (_) {
      // Ignore if platform map view is detached or bounds cannot animate yet.
    }
  }

  bool get _isPro =>
      ref.read(monetizationControllerProvider).valueOrNull?.isPro ?? false;

  void _openPaywall() {
    if (widget.onUpgradeToPro != null) {
      widget.onUpgradeToPro!();
      return;
    }
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext routeContext) => const PaywallScreen(),
        ),
      ),
    );
  }

  void _showFreeNavigationChoice({
    required String destinationLabel,
    required String destinationAddress,
    required GeoPoint origin,
    required GeoPoint destination,
  }) {
    if (!mounted) return;
    unawaited(
      FreeNavigationChoiceSheet.show(
        context,
        destinationLabel: destinationLabel,
        destinationAddress: destinationAddress,
        destinationLat: destination.latitude,
        destinationLng: destination.longitude,
        originLat: origin.latitude,
        originLng: origin.longitude,
        onUpgradeToPro: _openPaywall,
      ),
    );
  }

  void _startNavigationToIncident(Incident incident) {
    final origin = _resolveNavigationOrigin();
    final destination = GeoPoint(
      latitude: incident.geo.latitude,
      longitude: incident.geo.longitude,
    );
    final label =
        incident.placeName.isNotEmpty ? incident.placeName : incident.title;

    if (!_isPro) {
      _showFreeNavigationChoice(
        destinationLabel: label,
        destinationAddress: incident.address,
        origin: origin,
        destination: destination,
      );
      return;
    }

    unawaited(
      ref.read(navigationControllerProvider.notifier).previewRoute(
            origin: origin,
            destination: destination,
            destinationLabel: label,
            destinationAddress: incident.address,
          ),
    );
  }

  void _startNavigationToMemorial(HipHopMemorial memorial) {
    final origin = _resolveNavigationOrigin();
    final destination = GeoPoint(
      latitude: memorial.latitude,
      longitude: memorial.longitude,
    );
    final label = '${memorial.artistName} Memorial';

    if (!_isPro) {
      _showFreeNavigationChoice(
        destinationLabel: label,
        destinationAddress: memorial.address,
        origin: origin,
        destination: destination,
      );
      return;
    }

    unawaited(
      ref.read(navigationControllerProvider.notifier).previewRoute(
            origin: origin,
            destination: destination,
            destinationLabel: label,
            destinationAddress: memorial.address,
          ),
    );
  }

  Future<void> _startNavigationToSearchQuery(
    String query,
    List<HipHopMemorial> allMemorials,
    List<Incident> allIncidents,
  ) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    final origin = _resolveNavigationOrigin();
    final isPro = _isPro;
    final lower = trimmed.toLowerCase();

    // 1. Check built-in city presets first.
    final preset = MapController.matchCityPreset(trimmed);
    if (preset != null) {
      final destination = GeoPoint(
        latitude: preset.latitude,
        longitude: preset.longitude,
      );
      final address = '${preset.displayLabel} ${preset.zipCode}';
      if (!isPro) {
        _showFreeNavigationChoice(
          destinationLabel: preset.displayLabel,
          destinationAddress: address,
          origin: origin,
          destination: destination,
        );
        return;
      }
      await ref.read(navigationControllerProvider.notifier).previewRoute(
            origin: origin,
            destination: destination,
            destinationLabel: preset.displayLabel,
            destinationAddress: address,
          );
      return;
    }

    // 2. Check loaded Hip-Hop Memorials locally (resilient if Geocoding API is restricted).
    for (final memorial in allMemorials) {
      if (memorial.artistName.toLowerCase().contains(lower) ||
          memorial.landmarkName.toLowerCase().contains(lower) ||
          memorial.address.toLowerCase().contains(lower)) {
        final destination = GeoPoint(
          latitude: memorial.latitude,
          longitude: memorial.longitude,
        );
        final label = '${memorial.artistName} Memorial';
        if (!isPro) {
          _showFreeNavigationChoice(
            destinationLabel: label,
            destinationAddress: memorial.address,
            origin: origin,
            destination: destination,
          );
          return;
        }
        await ref.read(navigationControllerProvider.notifier).previewRoute(
              origin: origin,
              destination: destination,
              destinationLabel: label,
              destinationAddress: memorial.address,
            );
        return;
      }
    }

    // 3. Check loaded incidents locally.
    for (final incident in allIncidents) {
      if (incident.title.toLowerCase().contains(lower) ||
          incident.placeName.toLowerCase().contains(lower) ||
          incident.address.toLowerCase().contains(lower)) {
        final destination = GeoPoint(
          latitude: incident.geo.latitude,
          longitude: incident.geo.longitude,
        );
        final label =
            incident.placeName.isNotEmpty ? incident.placeName : incident.title;
        if (!isPro) {
          _showFreeNavigationChoice(
            destinationLabel: label,
            destinationAddress: incident.address,
            origin: origin,
            destination: destination,
          );
          return;
        }
        await ref.read(navigationControllerProvider.notifier).previewRoute(
              origin: origin,
              destination: destination,
              destinationLabel: label,
              destinationAddress: incident.address,
            );
        return;
      }
    }

    // 4. Geocode freeform street address or coordinates via Google Geocoding API.
    if (!isPro) {
      final place = await ref
          .read(googleNavigationServiceProvider)
          .geocodeAddress(trimmed);
      if (!mounted) return;
      if (place == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not resolve "$trimmed". Try a street address, city, or ZIP.',
            ),
          ),
        );
        return;
      }
      _showFreeNavigationChoice(
        destinationLabel: place.label,
        destinationAddress: place.formattedAddress,
        origin: origin,
        destination: place.location,
      );
      return;
    }

    await ref.read(navigationControllerProvider.notifier).previewRouteToQuery(
          origin: origin,
          query: trimmed,
        );
  }

  void _openIncidentSheet(Incident incident) {
    unawaited(
      _focusCoordinate(
        incident.geo.latitude,
        incident.geo.longitude,
        zoom: 15.2,
      ),
    );
    unawaited(
      IncidentDetailSheet.show(
        context,
        incident: incident,
        onRequestRemoval: widget.onRequestOffenderRemoval,
        onUpgradeToPro: widget.onUpgradeToPro,
        onNavigate: _startNavigationToIncident,
      ),
    );
  }

  void _openMemorialSheet(HipHopMemorial memorial) {
    unawaited(
      _focusCoordinate(
        memorial.latitude,
        memorial.longitude,
        zoom: 15.2,
      ),
    );
    unawaited(
      MemorialDetailSheet.show(
        context,
        memorial: memorial,
        onUpgradeToPro: widget.onUpgradeToPro,
        onNavigate: _startNavigationToMemorial,
      ),
    );
  }

  void _openTerritorySheet(Territory territory) {
    unawaited(
      TerritoryContextSheet.show(
        context,
        territory: territory,
      ),
    );
  }

  bool _hasMugshotPhoto(Incident incident) {
    final offender = incident.allegedOffender;
    return offender != null &&
        !offender.redacted &&
        (offender.bookingPhotoUrl ?? '').trim().isNotEmpty;
  }

  String _artistInitials(String artistName) {
    final parts = artistName
        .replaceAll('"', '')
        .replaceAll("'", '')
        .split(RegExp(r'\s+'))
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'HM';
    if (parts.length == 1) {
      return parts.first
          .substring(0, math.min(2, parts.first.length))
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Color _memorialRingColor(MemorialRegion region) {
    switch (region) {
      case MemorialRegion.westCoast:
        return AppTheme.accentAmber;
      case MemorialRegion.south:
        return AppTheme.accentCrimson;
      case MemorialRegion.eastCoast:
        return AppTheme.accentCyan;
      case MemorialRegion.midwest:
        return AppTheme.accentPurple;
    }
  }

  Color _incidentRingColor(Incident incident) {
    if (incident.severity == IncidentSeverity.critical) {
      return AppTheme.accentCrimson;
    }
    switch (incident.category) {
      case IncidentCategory.violent:
        return AppTheme.accentCrimson;
      case IncidentCategory.property:
        return AppTheme.accentAmber;
      case IncidentCategory.trafficDui:
        return AppTheme.accentCyan;
      case IncidentCategory.other:
        return AppTheme.accentPurple;
    }
  }

  IconData _incidentGlyph(IncidentCategory category) {
    switch (category) {
      case IncidentCategory.violent:
        return Icons.warning_amber_rounded;
      case IncidentCategory.property:
        return Icons.home_outlined;
      case IncidentCategory.trafficDui:
        return Icons.directions_car_rounded;
      case IncidentCategory.other:
        return Icons.info_outline_rounded;
    }
  }

  Color _cameraRingColor(PublicCameraType type) {
    switch (type) {
      case PublicCameraType.alprFlock:
        return AppTheme.accentCyan;
      case PublicCameraType.traffic:
        return AppTheme.accentEmerald;
      case PublicCameraType.redLight:
        return AppTheme.accentAmber;
    }
  }

  Set<Marker> _buildMarkers({
    required List<HipHopMemorial> memorials,
    required List<Incident> incidents,
    required List<PublicCamera> cameras,
    required bool showMemorials,
    required bool showIncidents,
    required bool showCameras,
  }) {
    final markers = <Marker>{};

    if (showIncidents && incidents.isNotEmpty) {
      markers.addAll(_buildZoomClusteredIncidentMarkers(incidents));
    }

    if (showCameras && cameras.isNotEmpty) {
      for (final camera in cameras) {
        final ringColor = _cameraRingColor(camera.type);
        final icon = _resolveIcon(
          cacheKey: 'cam_${camera.type.name}',
          loader: () => _iconService.buildCameraPin(ringColor: ringColor),
          fallback: BitmapDescriptor.defaultMarkerWithHue(
            _cameraMarkerHue(camera.type),
          ),
        );
        markers.add(
          Marker(
            markerId: MarkerId('cam_${camera.id}'),
            position: LatLng(camera.latitude, camera.longitude),
            anchor: const Offset(0.5, 0.5),
            zIndexInt: 1,
            icon: icon,
            infoWindow: InfoWindow(
              title: _cameraTypeLabel(camera.type),
              snippet: camera.operatorName,
            ),
          ),
        );
      }
    }

    if (showMemorials && memorials.isNotEmpty) {
      for (final memorial in memorials) {
        final ringColor = _memorialRingColor(memorial.region);
        final icon = _resolveIcon(
          cacheKey: 'mem_${memorial.id}',
          loader: () => _iconService.buildMemorialPin(
            memorialId: memorial.id,
            assetPath: memorial.artistPhotoAsset,
            ringColor: ringColor,
            artistInitials: _artistInitials(memorial.artistName),
          ),
          fallback: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueYellow,
          ),
        );
        markers.add(
          Marker(
            markerId: MarkerId('mem_${memorial.id}'),
            position: LatLng(memorial.latitude, memorial.longitude),
            anchor: const Offset(0.5, 1.0),
            zIndexInt: 4,
            icon: icon,
            infoWindow: InfoWindow(
              title: memorial.artistName,
              snippet: '${memorial.landmarkName} • ${memorial.cityName}',
              onTap: () => _openMemorialSheet(memorial),
            ),
            onTap: () => _openMemorialSheet(memorial),
          ),
        );
      }
    }

    return markers;
  }

  Set<Marker> _buildZoomClusteredIncidentMarkers(List<Incident> incidents) {
    // At neighborhood/city zoom, render every incident & mugshot pin cleanly.
    if (_renderedZoom >= 11.4 || incidents.length <= 1) {
      return incidents.map(_buildSingleIncidentMarker).toSet();
    }

    // Always keep up to 60 mugshot photo pins unclustered on top (zIndexInt: 3)
    // at EVERY zoom level so circular mugshot faces remain unmistakably visible.
    final result = <Marker>{};
    final otherIncidents = <Incident>[];
    int renderedMugshots = 0;
    for (final incident in incidents) {
      if (_hasMugshotPhoto(incident) &&
          renderedMugshots < _maxUnclusteredMugshotPins) {
        result.add(_buildSingleIncidentMarker(incident));
        renderedMugshots += 1;
      } else {
        otherIncidents.add(incident);
      }
    }

    if (otherIncidents.isEmpty) {
      return result;
    }

    // Zoom-bucket spatial clustering for non-mugshot incidents at wide zoom.
    final zoomDelta = (11.4 - _renderedZoom).clamp(0.0, 6.0);
    final gridDegrees = 0.05 * math.pow(2.0, zoomDelta * 0.85);
    final buckets = <String, List<Incident>>{};

    for (final incident in otherIncidents) {
      final latBucket = (incident.geo.latitude / gridDegrees).floor();
      final lngBucket = (incident.geo.longitude / gridDegrees).floor();
      final key = '${latBucket}_$lngBucket';
      buckets.putIfAbsent(key, () => <Incident>[]).add(incident);
    }

    for (final entry in buckets.entries) {
      final group = entry.value;
      if (group.length == 1) {
        result.add(_buildSingleIncidentMarker(group.first));
      } else {
        double sumLat = 0.0;
        double sumLng = 0.0;
        bool hasPhoto = false;
        for (final item in group) {
          sumLat += item.geo.latitude;
          sumLng += item.geo.longitude;
          if (_hasMugshotPhoto(item)) hasPhoto = true;
        }
        final avgLat = sumLat / group.length;
        final avgLng = sumLng / group.length;

        final icon = _resolveIcon(
          cacheKey: 'cluster_${group.length}_$hasPhoto',
          loader: () => _iconService.buildClusterPin(
            count: group.length,
            hasPhoto: hasPhoto,
          ),
          fallback: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueRose,
          ),
        );

        result.add(
          Marker(
            markerId: MarkerId('cluster_${entry.key}'),
            position: LatLng(avgLat, avgLng),
            anchor: const Offset(0.5, 0.5),
            zIndexInt: 2,
            icon: icon,
            infoWindow: InfoWindow(
              title: '${group.length} Incidents in Sector',
              snippet: 'Tap to zoom into street level',
            ),
            onTap: () {
              final nextZoom = (_renderedZoom + 2.4).clamp(12.5, 16.0);
              unawaited(_focusCoordinate(avgLat, avgLng, zoom: nextZoom));
            },
          ),
        );
      }
    }
    return result;
  }

  Marker _buildSingleIncidentMarker(Incident incident) {
    final ringColor = _incidentRingColor(incident);
    final hasPhoto = _hasMugshotPhoto(incident);
    final hasBooking =
        incident.allegedOffender != null && !incident.allegedOffender!.redacted;

    final BitmapDescriptor icon;
    if (hasPhoto) {
      final photoUrl = incident.allegedOffender!.bookingPhotoUrl!.trim();
      icon = _resolveIcon(
        cacheKey: 'mug_${incident.id}_${ringColor.toARGB32()}_$photoUrl',
        loader: () => _iconService.buildMugshotPin(
          incidentId: incident.id,
          photoUrl: photoUrl,
          ringColor: ringColor,
        ),
        fallback: BitmapDescriptor.defaultMarkerWithHue(
          _incidentMarkerHue(incident.category),
        ),
        isPermanent: () => _iconService.hasCachedMugshotPhoto(
          photoUrl: photoUrl,
          ringColor: ringColor,
        ),
        retryPhotoUrl: photoUrl,
      );
    } else {
      final glyph = _incidentGlyph(incident.category);
      icon = _resolveIcon(
        cacheKey:
            'badge_${incident.category.name}_${incident.severity.name}_$hasBooking',
        loader: () => _iconService.buildIncidentBadgePin(
          ringColor: ringColor,
          glyph: glyph,
          hasBooking: hasBooking,
        ),
        fallback: BitmapDescriptor.defaultMarkerWithHue(
          _incidentMarkerHue(incident.category),
        ),
      );
    }

    return Marker(
      markerId: MarkerId('inc_${incident.id}'),
      position: LatLng(incident.geo.latitude, incident.geo.longitude),
      anchor: const Offset(0.5, 1.0),
      zIndexInt: hasPhoto ? 3 : 2,
      icon: icon,
      infoWindow: InfoWindow(
        title: incident.title,
        snippet: incident.placeName,
        onTap: () => _openIncidentSheet(incident),
      ),
      onTap: () => _openIncidentSheet(incident),
    );
  }

  Set<Polygon> _buildTerritoryPolygons(List<Territory> territories) {
    final polygons = <Polygon>{};
    for (final territory in territories) {
      if (territory.polygonPoints.length < 3) continue;
      final baseColor = _parseHexColor(territory.colorHex);
      polygons.add(
        Polygon(
          polygonId: PolygonId('terr_${territory.id}'),
          points: territory.polygonPoints
              .map(
                (TerritoryVertex v) => LatLng(v.latitude, v.longitude),
              )
              .toList(),
          fillColor: baseColor.withValues(alpha: 0.18),
          strokeColor: baseColor.withValues(alpha: 0.85),
          strokeWidth: 2,
          consumeTapEvents: true,
          onTap: () => _openTerritorySheet(territory),
        ),
      );
    }
    return polygons;
  }

  Set<Polyline> _buildRoutePolylines(NavigationRoute? route) {
    if (route == null || route.polylinePoints.length < 2) {
      return const <Polyline>{};
    }

    final points = route.polylinePoints
        .map((GeoPoint p) => LatLng(p.latitude, p.longitude))
        .toList(growable: false);

    return <Polyline>{
      Polyline(
        polylineId: const PolylineId('nav_route_glow'),
        points: points,
        color: AppTheme.accentCyan.withValues(alpha: 0.28),
        width: 11,
        jointType: JointType.round,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
        zIndex: 4,
      ),
      Polyline(
        polylineId: const PolylineId('nav_route_core'),
        points: points,
        color: AppTheme.accentCyan,
        width: 5,
        jointType: JointType.round,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
        zIndex: 5,
      ),
    };
  }

  Set<Circle> _buildDensityCircles(List<ResidentialDensityCell> cells) {
    final circles = <Circle>{};
    for (final cell in cells) {
      final opacity = (0.10 + (cell.normalizedDensity * 0.22)).clamp(0.10, 0.34);
      circles.add(
        Circle(
          circleId: CircleId('density_${cell.geohashCell}'),
          center: LatLng(cell.centerLat, cell.centerLng),
          radius: cell.radiusMeters,
          fillColor: AppTheme.accentPurple.withValues(alpha: opacity),
          strokeColor: AppTheme.accentPurple.withValues(alpha: 0.65),
          strokeWidth: 1,
        ),
      );
    }
    return circles;
  }

  double _incidentMarkerHue(IncidentCategory category) {
    switch (category) {
      case IncidentCategory.violent:
        return BitmapDescriptor.hueRed;
      case IncidentCategory.property:
        return BitmapDescriptor.hueOrange;
      case IncidentCategory.trafficDui:
        return BitmapDescriptor.hueAzure;
      case IncidentCategory.other:
        return BitmapDescriptor.hueViolet;
    }
  }

  double _cameraMarkerHue(PublicCameraType type) {
    switch (type) {
      case PublicCameraType.alprFlock:
        return BitmapDescriptor.hueCyan;
      case PublicCameraType.traffic:
        return BitmapDescriptor.hueGreen;
      case PublicCameraType.redLight:
        return BitmapDescriptor.hueYellow;
    }
  }

  String _cameraTypeLabel(PublicCameraType type) {
    switch (type) {
      case PublicCameraType.alprFlock:
        return 'Public ALPR Camera (Civic Transparency)';
      case PublicCameraType.traffic:
        return 'Public DOT Traffic Camera';
      case PublicCameraType.redLight:
        return 'Intersection Red-Light Camera';
    }
  }

  Color _parseHexColor(String hex) {
    final clean = hex.replaceFirst('#', '').trim();
    if (clean.length == 6) {
      final parsed = int.tryParse('FF$clean', radix: 16);
      if (parsed != null) return Color(parsed);
    }
    return AppTheme.accentAmber;
  }

  List<HipHopMemorial> _filterMemorials(
    List<HipHopMemorial> allMemorials,
    String searchQuery,
  ) {
    final trimmed = searchQuery.trim().toLowerCase();
    if (trimmed.isEmpty) return allMemorials;
    return allMemorials.where((HipHopMemorial m) {
      return m.artistName.toLowerCase().contains(trimmed) ||
          m.cityName.toLowerCase().contains(trimmed) ||
          m.stateCode.toLowerCase().contains(trimmed) ||
          m.landmarkName.toLowerCase().contains(trimmed) ||
          m.address.toLowerCase().contains(trimmed);
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final viewport = ref.watch(mapControllerProvider);
    final navState = ref.watch(navigationControllerProvider);
    // Keep Pro entitlement state warm for immediate navigation gating.
    ref.watch(
      monetizationControllerProvider.select(
        (asyncState) => asyncState.valueOrNull?.isPro ?? false,
      ),
    );
    final incidentsAsync = ref.watch(scopedIncidentsProvider);
    final memorialsAsync = ref.watch(_allMapMemorialsProvider);
    final territoriesAsync = ref.watch(territoriesForAreaProvider);
    final savedIncidentIds = ref.watch(savedIncidentsControllerProvider);
    final camerasAsync = widget.cameras == null
        ? ref.watch(camerasForMapViewportProvider)
        : AsyncValue<List<PublicCamera>>.data(widget.cameras!);

    ref.listen<MapViewportState>(mapControllerProvider,
        (MapViewportState? previous, MapViewportState next) {
      if (_isUpdatingFromGesture) return;
      final cameraChanged = previous == null ||
          previous.centerLat != next.centerLat ||
          previous.centerLng != next.centerLng ||
          previous.zoom != next.zoom ||
          previous.tilt != next.tilt ||
          previous.bearing != next.bearing;
      if (cameraChanged) {
        if ((next.zoom - _renderedZoom).abs() >= 0.1) {
          setState(() {
            _renderedZoom = next.zoom;
          });
        }
        unawaited(_animateCameraToState(next));
      }
    });

    ref.listen<NavigationState>(navigationControllerProvider,
        (NavigationState? previous, NavigationState next) {
      if (next.status == NavigationStatus.preview &&
          next.route != null &&
          next.route != previous?.route) {
        unawaited(_fitRouteBounds(next.route!));
      } else if (next.status == NavigationStatus.navigating &&
          previous?.status != NavigationStatus.navigating) {
        final origin = next.route?.origin;
        ref.read(mapControllerProvider.notifier).setCarFollowMode(
              true,
              zoom: 16.5,
              tilt: 45.0,
              centerLat: origin?.latitude,
              centerLng: origin?.longitude,
            );
      } else if (next.status == NavigationStatus.idle &&
          previous?.status != NavigationStatus.idle &&
          ref.read(mapControllerProvider).carFollowMode) {
        ref.read(mapControllerProvider.notifier).setCarFollowMode(
              false,
              zoom: 11.5,
              tilt: 30.0,
            );
      }
    });

    ref.listen<AsyncValue<UserLocationFix>>(userLocationStreamProvider,
        (AsyncValue<UserLocationFix>? previous,
            AsyncValue<UserLocationFix> next) {
      next.whenData((UserLocationFix fix) {
        if (fix.isSimulated) return;
        if (ref.read(mapControllerProvider).carFollowMode) {
          ref.read(mapControllerProvider.notifier).updateFromUserLocation(
                latitude: fix.latitude,
                longitude: fix.longitude,
                heading: fix.heading,
              );
        }
        if (ref.read(navigationControllerProvider).status ==
            NavigationStatus.navigating) {
          ref.read(navigationControllerProvider.notifier).updateUserPosition(
                latitude: fix.latitude,
                longitude: fix.longitude,
              );
        }
      });
    });

    final allIncidents = incidentsAsync.when(
      data: (List<Incident> data) => data,
      loading: () => const <Incident>[],
      error: (Object error, StackTrace stackTrace) => const <Incident>[],
    );

    Iterable<Incident> filteredIncidents = allIncidents;
    if (viewport.showSavedOnly) {
      filteredIncidents = filteredIncidents.where(
        (Incident i) => savedIncidentIds.contains(i.id),
      );
    }
    if (viewport.showMugshotsOnly) {
      filteredIncidents = filteredIncidents.where(_hasMugshotPhoto);
    }
    final incidents = filteredIncidents.toList(growable: false);

    final allMemorials = memorialsAsync.when(
      data: (List<HipHopMemorial> data) => data,
      loading: () => const <HipHopMemorial>[],
      error: (Object error, StackTrace stackTrace) => const <HipHopMemorial>[],
    );
    final memorials = _filterMemorials(allMemorials, viewport.searchQuery);

    final territories = territoriesAsync.when(
      data: (List<Territory> data) => data,
      loading: () => const <Territory>[],
      error: (Object error, StackTrace stackTrace) => const <Territory>[],
    );

    final activeCameras = camerasAsync.when(
      data: (List<PublicCamera> data) => data,
      loading: () => const <PublicCamera>[],
      error: (Object error, StackTrace stackTrace) => const <PublicCamera>[],
    );

    final densityCells =
        widget.densityCells ?? SeedData.buildSeedResidentialDensityCells();

    final markers = _buildMarkers(
      memorials: memorials,
      incidents: incidents,
      cameras: activeCameras,
      showMemorials: viewport.showMemorialsLayer,
      showIncidents: viewport.showIncidentsLayer,
      showCameras: viewport.showCamerasLayer,
    );

    final activeRoute = navState.route;
    if (activeRoute != null && navState.status != NavigationStatus.idle) {
      markers.add(
        Marker(
          markerId: const MarkerId('nav_destination'),
          position: LatLng(
            activeRoute.destination.latitude,
            activeRoute.destination.longitude,
          ),
          zIndexInt: 6,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueCyan,
          ),
          infoWindow: InfoWindow(
            title: activeRoute.destinationLabel,
            snippet: activeRoute.destinationAddress,
          ),
        ),
      );
    }

    final polylines = navState.status != NavigationStatus.idle
        ? _buildRoutePolylines(activeRoute)
        : const <Polyline>{};

    final polygons = viewport.showTerritoriesLayer
        ? _buildTerritoryPolygons(territories)
        : const <Polygon>{};

    final circles = viewport.showResidentialDensityLayer
        ? _buildDensityCircles(densityCells)
        : const <Circle>{};

    final mapWidget = GoogleMap(
      initialCameraPosition: CameraPosition(
        target: LatLng(viewport.centerLat, viewport.centerLng),
        zoom: viewport.zoom,
        tilt: viewport.tilt,
        bearing: viewport.bearing,
      ),
      style: _darkMapStyle,
      myLocationEnabled: false,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      compassEnabled: false,
      buildingsEnabled: true,
      tiltGesturesEnabled: true,
      rotateGesturesEnabled: true,
      markers: markers,
      polylines: polylines,
      polygons: polygons,
      circles: circles,
      onMapCreated: (GoogleMapController controller) {
        _mapController = controller;
        final currentZoom = ref.read(mapControllerProvider).zoom;
        if ((_renderedZoom - currentZoom).abs() >= 0.1) {
          setState(() {
            _renderedZoom = currentZoom;
          });
        }
      },
      onCameraMove: (CameraPosition position) {
        if ((position.zoom - _renderedZoom).abs() >= 0.4) {
          setState(() {
            _renderedZoom = position.zoom;
          });
        }
      },
      onCameraIdle: () {
        _isUpdatingFromGesture = false;
        if (_transientRetryUrls.values.any(_iconService.canRetryMugshot)) {
          setState(() {});
        }
      },
      onCameraMoveStarted: () {
        _isUpdatingFromGesture = true;
      },
    );

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppTheme.bgDark,
      drawer: const CrimeMapsNavDrawer(),
      body: Stack(
        children: <Widget>[
          // Full-screen dark car-navigation Google Map
          Positioned.fill(child: mapWidget),

          // Single minimalist floating top search bar (+ optional active nav HUD / radar banner)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    ScopeToggleBar(
                      onOpenMenu: () =>
                          _scaffoldKey.currentState?.openDrawer(),
                      onNavigateToQuery: (String query) => unawaited(
                        _startNavigationToSearchQuery(
                          query,
                          allMemorials,
                          allIncidents,
                        ),
                      ),
                    ),
                    if (navState.status != NavigationStatus.idle) ...<Widget>[
                      const SizedBox(height: 8),
                      const NavigationHud(),
                    ],
                    if (widget.topBanner != null) ...<Widget>[
                      const SizedBox(height: 8),
                      widget.topBanner!,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
