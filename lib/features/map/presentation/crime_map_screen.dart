import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../core/geo/location_service.dart';
import '../../../core/mock/seed_data.dart';
import '../../../core/routing/crime_maps_nav_drawer.dart';
import '../../../core/theme/app_theme.dart';
import '../../camera_radar/domain/camera_model.dart';
import '../../camera_radar/presentation/camera_map_providers.dart';
import '../../camera_radar/presentation/camera_radar_controller.dart';
import '../../community/domain/community_models.dart';
import '../../community/presentation/community_controller.dart';
import '../../community/presentation/creator_pin_detail_sheet.dart';
import '../../geo_radio/data/audio_player_service.dart';
import '../../geo_radio/data/firestore_track_repository.dart';
import '../../geo_radio/domain/track_model.dart';
import '../../geo_radio/presentation/geo_radio_controller.dart';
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
import '../domain/map_visibility_filter.dart';
import '../domain/navigation_route_model.dart';
import 'creator_pin_placement.dart';
import 'interest_preferences_controller.dart';
import 'map_controller.dart';
import 'map_marker_icon_service.dart';
import 'navigation_controller.dart';
import 'widgets/free_navigation_choice_sheet.dart';
import 'widgets/interest_onboarding_sheet.dart';
import 'widgets/navigation_hud.dart';
import 'widgets/scope_toggle_bar.dart';

/// All 16 coast-to-coast Hip-Hop Memorials for direct portrait-pin rendering
/// on the live crime map (independent of the Memorials screen's region filter).
final FutureProvider<List<HipHopMemorial>> _allMapMemorialsProvider =
    FutureProvider<List<HipHopMemorial>>((Ref ref) {
  return ref.watch(memorialRepositoryProvider).fetchMemorials();
});

/// Active indie music & podcast uploads across all cities for glowing Creator
/// Pins on the live map. Re-evaluates reactively whenever tracks are added,
/// boosted, or DMCA-flagged in [geoRadioControllerProvider].
final FutureProvider<List<IndieTrack>> _allCreatorTracksProvider =
    FutureProvider<List<IndieTrack>>((Ref ref) async {
  final queueTracks = ref.watch(
    geoRadioControllerProvider.select((GeoRadioState s) => s.queue),
  );
  final repoTracks = await ref.watch(trackRepositoryProvider).fetchGeoQueue(
        citySlug: '',
        limit: 50,
      );
  final byId = <String, IndieTrack>{};
  for (final track in repoTracks) {
    if (track.status == TrackStatus.active) {
      byId[track.id] = track;
    }
  }
  for (final track in queueTracks) {
    if (track.status == TrackStatus.active) {
      byId[track.id] = track;
    }
  }
  return byId.values.toList(growable: false);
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
    this.introRevealDuration = MapVisibilityFilter.introRevealDuration,
    this.enableBounceAnimationForTest = false,
  });

  final List<PublicCamera>? cameras;
  final List<ResidentialDensityCell>? densityCells;
  final Widget? topBanner;
  final void Function(Incident incident)? onRequestOffenderRemoval;
  final VoidCallback? onUpgradeToPro;
  final MapMarkerIconService? markerIconService;

  /// Duration of the initial camera/memorial visibility window before auto-fade
  /// switches to live GPS proximity reveal (defaults to 30 seconds).
  final Duration introRevealDuration;

  /// Enables the periodic Creator Pin bounce timer in headless widget tests
  /// even before a platform `GoogleMapController` attaches.
  final bool enableBounceAnimationForTest;

  @override
  ConsumerState<CrimeMapScreen> createState() => _CrimeMapScreenState();
}

class _CrimeMapScreenState extends ConsumerState<CrimeMapScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  GoogleMapController? _mapController;
  String? _darkMapStyle;
  double _renderedZoom = 11.5;
  bool _isUpdatingFromGesture = false;
  bool _isLocatingUser = false;

  Timer? _introRevealTimer;
  Timer? _creatorBounceTimer;
  int _creatorBounceTick = 0;

  UserLocationFix? _lastRealUserFix;
  final Set<String> _insideMemorialIds = <String>{};
  ({HipHopMemorial memorial, double distanceMeters})? _nearbyMemorialAlert;
  bool _onboardingPromptOpenedThisSession = false;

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
    _startIntroRevealTimer();
    if (widget.enableBounceAnimationForTest) {
      _ensureCreatorBounceTimerRunning();
    }
    unawaited(_loadMapStyle());
    unawaited(_snapToClosestCityOnLaunch());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _maybeOpenFirstLaunchOnboarding(
        ref.read(interestPreferencesControllerProvider).shouldPromptFirstLaunch,
      );
    });
  }

  void _maybeOpenFirstLaunchOnboarding(bool shouldPrompt) {
    if (!shouldPrompt || _onboardingPromptOpenedThisSession || !mounted) return;
    _onboardingPromptOpenedThisSession = true;
    ref
        .read(interestPreferencesControllerProvider.notifier)
        .markPromptShown();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(InterestOnboardingSheet.show(context));
    });
  }

  void _startIntroRevealTimer() {
    _introRevealTimer?.cancel();
    if (!ref.read(mapControllerProvider).introRevealActive) return;
    _introRevealTimer = Timer(widget.introRevealDuration, () {
      if (!mounted) return;
      ref.read(mapControllerProvider.notifier).endIntroReveal();
    });
  }

  void _ensureCreatorBounceTimerRunning() {
    if (_creatorBounceTimer != null && _creatorBounceTimer!.isActive) return;
    _creatorBounceTimer = Timer.periodic(
      const Duration(milliseconds: 140),
      (_) {
        if (!mounted) {
          _stopCreatorBounceTimer();
          return;
        }
        final viewport = ref.read(mapControllerProvider);
        if (!viewport.showCreatorPinsLayer) return;
        setState(() {
          _creatorBounceTick = (_creatorBounceTick + 1) % 100000;
        });
      },
    );
  }

  void _stopCreatorBounceTimer() {
    _creatorBounceTimer?.cancel();
    _creatorBounceTimer = null;
  }

  void _syncCreatorBounceTimer({
    required bool showCreatorPins,
    required bool hasCreatorPins,
  }) {
    final shouldRun = showCreatorPins &&
        hasCreatorPins &&
        (_mapController != null || widget.enableBounceAnimationForTest);
    if (shouldRun) {
      _ensureCreatorBounceTimerRunning();
    } else {
      _stopCreatorBounceTimer();
    }
  }

  Future<void> _snapToClosestCityOnLaunch() async {
    try {
      final fix = await ref
          .read(locationGatewayProvider)
          .getCurrentLocation()
          .timeout(const Duration(seconds: 4));
      if (!mounted) return;
      if (!fix.isSimulated) {
        setState(() {
          _lastRealUserFix = fix;
        });
      }
      ref.read(mapControllerProvider.notifier).snapToClosestMajorCityIfUnset(
            latitude: fix.latitude,
            longitude: fix.longitude,
          );
    } catch (_) {
      // Gracefully keep default major city viewport on timeout or GPS error.
    }
  }

  Future<void> _centerOnMyLocation() async {
    if (_isLocatingUser) return;
    setState(() => _isLocatingUser = true);
    try {
      final fix = await ref
          .read(locationGatewayProvider)
          .getCurrentLocation()
          .timeout(const Duration(seconds: 6));
      if (!mounted) return;
      if (fix.isSimulated) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Location permission is disabled — enable GPS in settings to center on your live location.',
            ),
          ),
        );
        return;
      }
      setState(() {
        _lastRealUserFix = fix;
      });
      ref.read(mapControllerProvider.notifier).focusUserLocation(
            latitude: fix.latitude,
            longitude: fix.longitude,
          );
      await _focusCoordinate(fix.latitude, fix.longitude, zoom: 14.8);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to access GPS location. Please enable location permissions.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLocatingUser = false);
      }
    }
  }

  void _evaluateMemorialProximity({
    required double userLat,
    required double userLng,
    required List<HipHopMemorial> memorials,
    required bool showMemorialsLayer,
  }) {
    if (!showMemorialsLayer || memorials.isEmpty) {
      if (_nearbyMemorialAlert != null) {
        setState(() => _nearbyMemorialAlert = null);
      }
      _insideMemorialIds.clear();
      return;
    }

    final nearest = MapVisibilityFilter.findNearestMemorialWithinRadius(
      memorials: memorials,
      userLat: userLat,
      userLng: userLng,
      proximityMeters: MapVisibilityFilter.defaultMemorialProximityMeters,
    );

    if (nearest == null) {
      _insideMemorialIds.clear();
      if (_nearbyMemorialAlert != null) {
        setState(() => _nearbyMemorialAlert = null);
      }
      return;
    }

    final isNewEntry = _insideMemorialIds.add(nearest.memorial.id);
    if (isNewEntry) {
      ref.read(audioPlayerServiceProvider).duckForCameraChime();
      setState(() {
        _nearbyMemorialAlert = nearest;
      });
    } else if (_nearbyMemorialAlert != null &&
        _nearbyMemorialAlert!.memorial.id == nearest.memorial.id) {
      setState(() {
        _nearbyMemorialAlert = nearest;
      });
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
    _introRevealTimer?.cancel();
    _introRevealTimer = null;
    _stopCreatorBounceTimer();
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

  void _openCreatorPinSheet(CreatorPinLocation location) {
    unawaited(
      _focusCoordinate(
        location.latitude,
        location.longitude,
        zoom: 14.2,
      ),
    );
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppTheme.surfaceDark,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (BuildContext sheetContext) {
          return CreatorPinDetailSheet(
            track: location.track,
            lat: location.latitude,
            lng: location.longitude,
          );
        },
      ),
    );
  }

  void _openLivePinDestination(LivePin pin) {
    unawaited(
      _focusCoordinate(
        pin.lat,
        pin.lng,
        zoom: 14.5,
      ),
    );
    GoRouter.maybeOf(context)?.go('/live-pins');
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
    required List<CreatorPinLocation> creatorLocations,
    required List<LivePin> livePins,
    required bool showMemorials,
    required bool showIncidents,
    required bool showCameras,
    required bool showCreatorPins,
    required bool showLivePins,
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

    if (showCreatorPins && creatorLocations.isNotEmpty) {
      for (final location in creatorLocations) {
        final track = location.track;
        final isPodcast = isPodcastGenre(track.genre);
        final coverUrl = track.coverArtUrl.trim();
        final icon = _resolveIcon(
          cacheKey: 'creator_${track.id}_${coverUrl}_$isPodcast',
          loader: () => _iconService.buildCreatorPin(
            trackId: track.id,
            coverImageUrl: coverUrl.isEmpty ? null : coverUrl,
            isPodcast: isPodcast,
          ),
          fallback: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueMagenta,
          ),
        );
        final bounceY = CreatorPinPlacement.computeBounceAnchorY(
          trackId: track.id,
          tick: _creatorBounceTick,
        );
        markers.add(
          Marker(
            markerId: MarkerId('creator_${track.id}'),
            position: LatLng(location.latitude, location.longitude),
            anchor: Offset(0.5, bounceY),
            zIndexInt: 5,
            icon: icon,
            infoWindow: InfoWindow(
              title: '${track.artistName} — ${track.title}',
              snippet: '${track.genre} • ${location.cityLabel}',
              onTap: () => _openCreatorPinSheet(location),
            ),
            onTap: () => _openCreatorPinSheet(location),
          ),
        );
      }
    }

    if (showLivePins && livePins.isNotEmpty) {
      for (final pin in livePins) {
        if (pin.isRedacted) continue;
        final icon = _resolveIcon(
          cacheKey: 'livepin_icon_${pin.commentCount > 99 ? 100 : pin.commentCount}',
          loader: () => _iconService.buildLivePin(commentCount: pin.commentCount),
          fallback: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueOrange,
          ),
        );
        markers.add(
          Marker(
            markerId: MarkerId('livepin_${pin.id}'),
            position: LatLng(pin.lat, pin.lng),
            anchor: const Offset(0.5, 1.0),
            zIndexInt: 5,
            icon: icon,
            infoWindow: InfoWindow(
              title: 'LIVE: ${pin.title}',
              snippet: '${pin.commentCount} comments • Tap to join thread',
              onTap: () => _openLivePinDestination(pin),
            ),
            onTap: () => _openLivePinDestination(pin),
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
    // Keep Interest Onboarding controller hydrated.
    ref.watch(interestPreferencesControllerProvider);
    final radarRadiusMeters = ref.watch(
      cameraRadarControllerProvider.select((s) => s.settings.radiusMeters),
    );
    final incidentsAsync = ref.watch(scopedIncidentsProvider);
    final memorialsAsync = ref.watch(_allMapMemorialsProvider);
    final creatorTracksAsync = ref.watch(_allCreatorTracksProvider);
    final livePinsAsync = ref.watch(livePinsStreamProvider);
    final territoriesAsync = ref.watch(territoriesForAreaProvider);
    final savedIncidentIds = ref.watch(savedIncidentsControllerProvider);
    final camerasAsync = widget.cameras == null
        ? ref.watch(camerasForMapViewportProvider)
        : AsyncValue<List<PublicCamera>>.data(widget.cameras!);

    ref.listen<bool>(
      interestPreferencesControllerProvider.select(
        (InterestPreferencesState s) => s.shouldPromptFirstLaunch,
      ),
      (bool? previous, bool next) {
        _maybeOpenFirstLaunchOnboarding(next);
      },
    );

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
        setState(() {
          _lastRealUserFix = fix;
        });
        final mapViewport = ref.read(mapControllerProvider);
        if (mapViewport.carFollowMode) {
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
        final loadedMemorials =
            ref.read(_allMapMemorialsProvider).valueOrNull ??
                const <HipHopMemorial>[];
        _evaluateMemorialProximity(
          userLat: fix.latitude,
          userLng: fix.longitude,
          memorials: loadedMemorials,
          showMemorialsLayer: mapViewport.showMemorialsLayer,
        );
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
    final searchFilteredMemorials =
        _filterMemorials(allMemorials, viewport.searchQuery);

    final liveFix = _lastRealUserFix ??
        (() {
          final streamFix = ref.watch(userLocationStreamProvider).valueOrNull;
          return (streamFix != null && !streamFix.isSimulated)
              ? streamFix
              : null;
        })();

    final visibleMemorials = MapVisibilityFilter.visibleMemorials(
      memorials: searchFilteredMemorials,
      showMemorialsLayer: viewport.showMemorialsLayer,
      introRevealActive: viewport.introRevealActive,
      memorialsAlwaysOn: viewport.memorialsAlwaysOn,
      userLat: liveFix?.latitude,
      userLng: liveFix?.longitude,
      proximityMeters: MapVisibilityFilter.defaultMemorialProximityMeters,
    );

    final territories = territoriesAsync.when(
      data: (List<Territory> data) => data,
      loading: () => const <Territory>[],
      error: (Object error, StackTrace stackTrace) => const <Territory>[],
    );

    final allActiveCameras = camerasAsync.when(
      data: (List<PublicCamera> data) => data,
      loading: () => const <PublicCamera>[],
      error: (Object error, StackTrace stackTrace) => const <PublicCamera>[],
    );
    final visibleCameras = MapVisibilityFilter.visibleCameras(
      cameras: allActiveCameras,
      showCamerasLayer: viewport.showCamerasLayer,
      introRevealActive: viewport.introRevealActive,
      camerasAlwaysOn: viewport.camerasAlwaysOn,
      userLat: liveFix?.latitude,
      userLng: liveFix?.longitude,
      proximityMeters: math.max(
        MapVisibilityFilter.defaultCameraProximityMeters,
        radarRadiusMeters,
      ),
    );

    final creatorTracks = creatorTracksAsync.when(
      data: (List<IndieTrack> data) => data,
      loading: () => const <IndieTrack>[],
      error: (Object error, StackTrace stackTrace) => const <IndieTrack>[],
    );
    final creatorLocations = viewport.showCreatorPinsLayer
        ? creatorTracks
            .map(CreatorPinPlacement.placeTrack)
            .toList(growable: false)
        : const <CreatorPinLocation>[];

    final activeLivePins = livePinsAsync.when(
      data: (List<LivePin> data) => data,
      loading: () => const <LivePin>[],
      error: (Object error, StackTrace stackTrace) => const <LivePin>[],
    );

    _syncCreatorBounceTimer(
      showCreatorPins: viewport.showCreatorPinsLayer,
      hasCreatorPins: creatorLocations.isNotEmpty,
    );

    final densityCells =
        widget.densityCells ?? SeedData.buildSeedResidentialDensityCells();

    final markers = _buildMarkers(
      memorials: visibleMemorials,
      incidents: incidents,
      cameras: visibleCameras,
      creatorLocations: creatorLocations,
      livePins: activeLivePins,
      showMemorials: viewport.showMemorialsLayer,
      showIncidents: viewport.showIncidentsLayer,
      showCameras: viewport.showCamerasLayer,
      showCreatorPins: viewport.showCreatorPinsLayer,
      showLivePins: viewport.showLivePinsLayer,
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
        final currentViewport = ref.read(mapControllerProvider);
        final currentZoom = currentViewport.zoom;
        if ((_renderedZoom - currentZoom).abs() >= 0.1) {
          setState(() {
            _renderedZoom = currentZoom;
          });
        }
        _syncCreatorBounceTimer(
          showCreatorPins: currentViewport.showCreatorPinsLayer,
          hasCreatorPins: creatorLocations.isNotEmpty,
        );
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
                    if (_nearbyMemorialAlert != null) ...<Widget>[
                      const SizedBox(height: 8),
                      _MemorialProximityBanner(
                        memorial: _nearbyMemorialAlert!.memorial,
                        distanceMeters: _nearbyMemorialAlert!.distanceMeters,
                        onTap: () =>
                            _openMemorialSheet(_nearbyMemorialAlert!.memorial),
                        onDismiss: () =>
                            setState(() => _nearbyMemorialAlert = null),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // 1-Tap "My Location" floating car-nav GPS crosshair button
          Positioned(
            right: 16,
            bottom: 20,
            child: SafeArea(
              top: false,
              child: Tooltip(
                message: 'Center on my location',
                child: Material(
                  color: const Color(0xEB0E1624),
                  elevation: 8,
                  shape: const CircleBorder(
                    side: BorderSide(
                      color: AppTheme.accentCyan,
                      width: 1.4,
                    ),
                  ),
                  child: InkWell(
                    key: const Key('map_my_location_button'),
                    customBorder: const CircleBorder(),
                    onTap: _isLocatingUser
                        ? null
                        : () => unawaited(_centerOnMyLocation()),
                    child: SizedBox(
                      width: 50,
                      height: 50,
                      child: Center(
                        child: _isLocatingUser
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: AppTheme.accentCyan,
                                ),
                              )
                            : const Icon(
                                Icons.my_location_rounded,
                                color: AppTheme.accentCyan,
                                size: 24,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemorialProximityBanner extends StatelessWidget {
  const _MemorialProximityBanner({
    required this.memorial,
    required this.distanceMeters,
    required this.onTap,
    required this.onDismiss,
  });

  final HipHopMemorial memorial;
  final double distanceMeters;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final meters = distanceMeters.round();
    return Material(
      key: const Key('memorial_proximity_banner'),
      color: AppTheme.surfaceElevated,
      elevation: 6,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.accentAmber.withValues(alpha: 0.85),
              width: 1.2,
            ),
          ),
          child: Row(
            children: <Widget>[
              const Icon(
                Icons.auto_stories_rounded,
                color: AppTheme.accentAmber,
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'Nearby Hip-Hop Memorial • $meters m',
                      style: const TextStyle(
                        color: AppTheme.accentAmber,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${memorial.artistName} — ${memorial.landmarkName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Dismiss',
                onPressed: onDismiss,
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppTheme.textSecondary,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
