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
import '../../territories/domain/territory_model.dart';
import '../../territories/presentation/territory_providers.dart';
import '../../territories/presentation/widgets/territory_context_sheet.dart';
import '../data/map_style_loader.dart';
import '../domain/map_viewport_state.dart';
import 'map_controller.dart';
import 'map_marker_icon_service.dart';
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
  double _renderedZoom = 12.6;
  bool _isUpdatingFromGesture = false;

  late final MapMarkerIconService _iconService;
  final Map<String, BitmapDescriptor> _iconDescriptors =
      <String, BitmapDescriptor>{};
  final Set<String> _pendingIconKeys = <String>{};

  @override
  void initState() {
    super.initState();
    _iconService = widget.markerIconService ?? MapMarkerIconService.instance;
    unawaited(_loadMapStyle());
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
  BitmapDescriptor _resolveIcon({
    required String cacheKey,
    required Future<BitmapDescriptor> Function() loader,
    required BitmapDescriptor fallback,
  }) {
    final cached = _iconDescriptors[cacheKey];
    if (cached != null) return cached;

    if (!_pendingIconKeys.contains(cacheKey)) {
      _pendingIconKeys.add(cacheKey);
      unawaited(
        loader().then((BitmapDescriptor descriptor) {
          _pendingIconKeys.remove(cacheKey);
          if (!mounted) return;
          setState(() {
            _iconDescriptors[cacheKey] = descriptor;
          });
        }).catchError((Object _) {
          _pendingIconKeys.remove(cacheKey);
        }),
      );
    }
    return fallback;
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

    // Zoom-bucket spatial clustering for wide state zoom levels.
    final zoomDelta = (11.4 - _renderedZoom).clamp(0.0, 6.0);
    final gridDegrees = 0.05 * math.pow(2.0, zoomDelta * 0.85);
    final buckets = <String, List<Incident>>{};

    for (final incident in incidents) {
      final latBucket = (incident.geo.latitude / gridDegrees).floor();
      final lngBucket = (incident.geo.longitude / gridDegrees).floor();
      final key = '${latBucket}_$lngBucket';
      buckets.putIfAbsent(key, () => <Incident>[]).add(incident);
    }

    final result = <Marker>{};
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
        cacheKey: 'mug_${incident.id}_$photoUrl',
        loader: () => _iconService.buildMugshotPin(
          incidentId: incident.id,
          photoUrl: photoUrl,
          ringColor: ringColor,
        ),
        fallback: BitmapDescriptor.defaultMarkerWithHue(
          _incidentMarkerHue(incident.category),
        ),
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
          _renderedZoom = next.zoom;
        }
        unawaited(_animateCameraToState(next));
      }
    });

    ref.listen<AsyncValue<UserLocationFix>>(userLocationStreamProvider,
        (AsyncValue<UserLocationFix>? previous,
            AsyncValue<UserLocationFix> next) {
      next.whenData((UserLocationFix fix) {
        if (!fix.isSimulated && ref.read(mapControllerProvider).carFollowMode) {
          ref.read(mapControllerProvider.notifier).updateFromUserLocation(
                latitude: fix.latitude,
                longitude: fix.longitude,
                heading: fix.heading,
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
      polygons: polygons,
      circles: circles,
      onMapCreated: (GoogleMapController controller) {
        _mapController = controller;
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

          // Single minimalist floating top search bar (+ optional active radar banner)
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
                    ),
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
