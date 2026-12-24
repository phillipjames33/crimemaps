import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../culture_spots/data/curated_culture_spots_repository.dart';
import '../../culture_spots/domain/culture_spot_model.dart';
import '../../geo_radio/data/audio_player_service.dart';
import '../../geo_radio/data/firestore_track_repository.dart';
import '../../geo_radio/domain/track_model.dart';
import '../../geo_radio/presentation/geo_radio_controller.dart';
import '../../incidents/domain/incident_model.dart';
import '../../incidents/domain/incident_repository.dart';
import '../../incidents/presentation/incident_providers.dart';
import '../../incidents/presentation/saved_incidents_controller.dart';
import '../../memorials/data/curated_memorial_repository.dart';
import '../../memorials/domain/memorial_model.dart';
import '../../monetization/presentation/monetization_controller.dart';
import '../../monetization/presentation/paywall_screen.dart';
import '../../roots_streams/data/curated_roots_catalog.dart';
import '../../roots_streams/data/roots_repository.dart';
import '../../roots_streams/domain/roots_models.dart';
import '../../roots_streams/presentation/widgets/roots_theme_tokens.dart';
import '../../territories/domain/territory_model.dart';
import '../../territories/presentation/territory_providers.dart';
import '../../territories/presentation/widgets/territory_context_sheet.dart';
import '../../top_djs/data/curated_top_djs_repository.dart';
import '../../top_djs/domain/hiphop_dj_model.dart';
import '../../top_producers/data/curated_top_producers_repository.dart';
import '../../top_producers/domain/hiphop_producer_model.dart';
import '../data/map_style_loader.dart';
import '../domain/decluttered_pin_feed.dart';
import '../domain/hero_pin_layout.dart';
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
import 'widgets/vertical_pin_feed_sheet.dart';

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
  final RootsRepository _rootsRepository = RootsRepository();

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

  /// Snapshot of the feed items used when entering Exact Location Focus mode,
  /// enabling instant "Back to Feed" reopening at the exact swiped index.
  List<HeroFeedItem> _focusSourceItems = const <HeroFeedItem>[];
  HeroPinCategory? _focusSourceCategory;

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
    double? tilt,
  }) async {
    final controller = _mapController;
    if (controller == null) return;
    try {
      final currentViewport = ref.read(mapControllerProvider);
      await controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(latitude, longitude),
            zoom: zoom ?? math.max(_renderedZoom, 14.5),
            tilt: tilt ?? currentViewport.tilt,
            bearing: currentViewport.bearing,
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

  String _scopeLabel(MapViewportState viewport) {
    return switch (viewport.scope) {
      MapScope.city => viewport.activeCityName.toUpperCase(),
      MapScope.state => viewport.activeStateCode.toUpperCase(),
      MapScope.area => 'MY AREA',
    };
  }

  void _enterExactLocationFocus(
    ExactLocationFocus focus, {
    required List<HeroFeedItem> sourceItems,
  }) {
    if (!mounted) return;
    setState(() {
      _focusSourceItems = List<HeroFeedItem>.unmodifiable(sourceItems);
      _focusSourceCategory = focus.category;
    });
    final isNavigating =
        ref.read(navigationControllerProvider).status ==
        NavigationStatus.navigating;
    ref.read(mapControllerProvider.notifier).focusExactLocation(
          focus,
          disableCarFollow: !isNavigating,
        );
  }

  void _exitExactLocationFocus() {
    if (!mounted) return;
    setState(() {
      _focusSourceItems = const <HeroFeedItem>[];
      _focusSourceCategory = null;
    });
    ref.read(mapControllerProvider.notifier).clearExactLocationFocus();
  }

  List<HeroFeedItem> _resolveFocusSourceItems(
    ExactLocationFocus focus,
    DeclutteredHeroBundle bundle,
  ) {
    if (_focusSourceCategory == focus.category &&
        _focusSourceItems.isNotEmpty) {
      return _focusSourceItems;
    }
    return bundle.stackFor(focus.category).items;
  }

  void _openCategoryFeed({
    required HeroPinCategory category,
    required List<HeroFeedItem> items,
    required int initialIndex,
    required String scopeLabel,
  }) {
    if (items.isEmpty || !mounted) return;
    final snapshot = List<HeroFeedItem>.unmodifiable(items);
    unawaited(
      VerticalPinFeedSheet.show(
        context,
        category: category,
        items: snapshot,
        initialIndex: initialIndex,
        scopeLabel: scopeLabel,
        onRequestRemoval: widget.onRequestOffenderRemoval,
        onUpgradeToPro: widget.onUpgradeToPro,
        onNavigateIncident: _startNavigationToIncident,
        onNavigateMemorial: _startNavigationToMemorial,
        onExploreArtistTree: (RootsArtist artist) {
          final router = GoRouter.maybeOf(context);
          if (router != null) {
            unawaited(router.push('/roots/a/${artist.mbid}'));
          }
        },
        onClaimLineage: (RootsArtist artist) {
          final router = GoRouter.maybeOf(context);
          if (router != null) {
            final uri = Uri(
              path: '/creator',
              queryParameters: <String, String>{
                'mentorMbid': artist.mbid,
                'mentorName': artist.name,
                if (artist.originCity.trim().isNotEmpty)
                  'city': artist.originCity.trim(),
                if ((artist.originStateCode ?? '').trim().isNotEmpty)
                  'state': artist.originStateCode!.trim(),
              },
            );
            unawaited(router.push(uri.toString()));
          }
        },
        onClaimCreatorSpot: (HipHopDj dj) {
          final router = GoRouter.maybeOf(context);
          if (router != null) {
            final uri = Uri(
              path: '/creator',
              queryParameters: <String, String>{
                if (dj.cityName.trim().isNotEmpty) 'city': dj.cityName.trim(),
                if (dj.stateCode.trim().isNotEmpty)
                  'state': dj.stateCode.trim(),
              },
            );
            unawaited(router.push(uri.toString()));
          }
        },
        onShowAllDjsOnMap: category == HeroPinCategory.topDjs
            ? () {
                ref.read(mapControllerProvider.notifier).setTopDjsFocus(true);
              }
            : null,
        onOpenRootsArtist: (String mbid) {
          final router = GoRouter.maybeOf(context);
          if (router != null && mbid.trim().isNotEmpty) {
            unawaited(router.push('/roots/a/${mbid.trim()}'));
          }
        },
        onClaimProducerSpot: (HipHopProducer producer) {
          final router = GoRouter.maybeOf(context);
          if (router != null) {
            final uri = Uri(
              path: '/creator',
              queryParameters: <String, String>{
                if (producer.cityName.trim().isNotEmpty)
                  'city': producer.cityName.trim(),
                if (producer.stateCode.trim().isNotEmpty)
                  'state': producer.stateCode.trim(),
              },
            );
            unawaited(router.push(uri.toString()));
          }
        },
        onShowAllProducersOnMap: category == HeroPinCategory.topProducers
            ? () {
                ref
                    .read(mapControllerProvider.notifier)
                    .setTopProducersFocus(true);
              }
            : null,
        onGoToExactLocation: (ExactLocationFocus focus) {
          _enterExactLocationFocus(focus, sourceItems: snapshot);
        },
      ),
    );
  }

  void _reopenFocusedFeed({
    required ExactLocationFocus focus,
    required DeclutteredHeroBundle bundle,
    required MapViewportState viewport,
  }) {
    final items = _resolveFocusSourceItems(focus, bundle);
    if (items.isEmpty) return;
    final stack = HeroPinStack(category: focus.category, items: items);
    final reopenIndex = stack.resolveFocusIndex(focus);
    _openCategoryFeed(
      category: focus.category,
      items: items,
      initialIndex: reopenIndex,
      scopeLabel: _scopeLabel(viewport),
    );
  }

  void _openNearbyMemorialInFeed({
    required HipHopMemorial memorial,
    required DeclutteredHeroBundle bundle,
    required MapViewportState viewport,
  }) {
    final stack = bundle.stackFor(HeroPinCategory.hipHopMemorial);
    final existingIdx = stack.indexOfItemId(memorial.id);
    if (existingIdx >= 0) {
      _openCategoryFeed(
        category: HeroPinCategory.hipHopMemorial,
        items: stack.items,
        initialIndex: existingIdx,
        scopeLabel: _scopeLabel(viewport),
      );
      return;
    }
    _openCategoryFeed(
      category: HeroPinCategory.hipHopMemorial,
      items: <HeroFeedItem>[MemorialFeedItem(memorial)],
      initialIndex: 0,
      scopeLabel: _scopeLabel(viewport),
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

  BitmapDescriptor _resolveIncidentMarkerIcon(
    Incident incident, {
    int? stackCount,
  }) {
    final ringColor = _incidentRingColor(incident);
    final hasPhoto = _hasMugshotPhoto(incident);
    final hasBooking =
        incident.allegedOffender != null && !incident.allegedOffender!.redacted;
    final stackKey = (stackCount != null && stackCount >= 2)
        ? '_s${formatStackCount(stackCount)}'
        : '';

    if (hasPhoto) {
      final photoUrl = incident.allegedOffender!.bookingPhotoUrl!.trim();
      return _resolveIcon(
        cacheKey:
            'mug_${incident.id}_${ringColor.toARGB32()}_$photoUrl$stackKey',
        loader: () => _iconService.buildMugshotPin(
          incidentId: incident.id,
          photoUrl: photoUrl,
          ringColor: ringColor,
          stackCount: stackCount,
        ),
        fallback: BitmapDescriptor.defaultMarkerWithHue(
          _incidentMarkerHue(incident.category),
        ),
        isPermanent: () => _iconService.hasCachedMugshotPhoto(
          photoUrl: photoUrl,
          ringColor: ringColor,
          stackCount: stackCount,
        ),
        retryPhotoUrl: photoUrl,
      );
    }

    final glyph = _incidentGlyph(incident.category);
    return _resolveIcon(
      cacheKey:
          'badge_${incident.category.name}_${incident.severity.name}_$hasBooking$stackKey',
      loader: () => _iconService.buildIncidentBadgePin(
        ringColor: ringColor,
        glyph: glyph,
        hasBooking: hasBooking,
        stackCount: stackCount,
      ),
      fallback: BitmapDescriptor.defaultMarkerWithHue(
        _incidentMarkerHue(incident.category),
      ),
    );
  }

  BitmapDescriptor _resolveMemorialMarkerIcon(
    HipHopMemorial memorial, {
    int? stackCount,
  }) {
    final ringColor = _memorialRingColor(memorial.region);
    final stackKey = (stackCount != null && stackCount >= 2)
        ? '_s${formatStackCount(stackCount)}'
        : '';
    final linkedArtistUrl =
        CuratedRootsCatalog.artistsByMemorialId[memorial.id]?.imageUrl;
    final rawPortrait = memorial.portraitUrl.trim();
    final remotePhotoUrl =
        ArtistPortraitAvatar.resolveDisplayUrl(rawPortrait) ??
        ArtistPortraitAvatar.resolveDisplayUrl(linkedArtistUrl);
    final assetPath =
        rawPortrait.startsWith('assets/')
            ? rawPortrait
            : memorial.artistPhotoAsset;
    return _resolveIcon(
      cacheKey: 'mem_${memorial.id}_${remotePhotoUrl ?? ''}$stackKey',
      loader: () => _iconService.buildMemorialPin(
        memorialId: memorial.id,
        assetPath: assetPath,
        photoUrl: remotePhotoUrl,
        ringColor: ringColor,
        artistInitials: _artistInitials(memorial.artistName),
        stackCount: stackCount,
      ),
      fallback: BitmapDescriptor.defaultMarkerWithHue(
        BitmapDescriptor.hueYellow,
      ),
      isPermanent: () =>
          remotePhotoUrl == null ||
          _iconService.hasCachedMemorialPhoto(
            memorial.id,
            photoUrl: remotePhotoUrl,
            stackCount: stackCount,
          ),
      retryPhotoUrl: remotePhotoUrl,
    );
  }

  BitmapDescriptor _resolveCreatorMarkerIcon(
    IndieTrack track, {
    int? stackCount,
  }) {
    final isPodcast = isPodcastGenre(track.genre);
    final coverUrl = track.coverArtUrl.trim();
    final stackKey = (stackCount != null && stackCount >= 2)
        ? '_s${formatStackCount(stackCount)}'
        : '';
    return _resolveIcon(
      cacheKey: 'creator_${track.id}_${coverUrl}_$isPodcast$stackKey',
      loader: () => _iconService.buildCreatorPin(
        trackId: track.id,
        coverImageUrl: coverUrl.isEmpty ? null : coverUrl,
        isPodcast: isPodcast,
        stackCount: stackCount,
      ),
      fallback: BitmapDescriptor.defaultMarkerWithHue(
        BitmapDescriptor.hueMagenta,
      ),
    );
  }

  BitmapDescriptor _resolveLivePinMarkerIcon(
    LivePin pin, {
    int? stackCount,
  }) {
    final commentBucket = pin.commentCount > 99 ? 100 : pin.commentCount;
    final stackKey = (stackCount != null && stackCount >= 2)
        ? '_s${formatStackCount(stackCount)}'
        : '';
    return _resolveIcon(
      cacheKey: 'livepin_icon_$commentBucket$stackKey',
      loader: () => _iconService.buildLivePin(
        commentCount: pin.commentCount,
        stackCount: stackCount,
      ),
      fallback: BitmapDescriptor.defaultMarkerWithHue(
        BitmapDescriptor.hueOrange,
      ),
    );
  }

  BitmapDescriptor _resolveCityLegendMarkerIcon(
    RootsArtist artist, {
    int? stackCount,
  }) {
    final initials = _artistInitials(artist.name);
    final rank = artist.cityRank;
    final stackKey = (stackCount != null && stackCount >= 2)
        ? '_s${formatStackCount(stackCount)}'
        : '';
    final resolvedPhotoUrl =
        ArtistPortraitAvatar.resolveDisplayUrl(artist.imageUrl) ??
        ArtistPortraitAvatar.resolveDisplayUrl(
          ArtistPortraitAvatar.firstArtworkUrl(<Iterable<PreviewTrack>>[
            artist.topTracks,
          ]),
        );
    return _resolveIcon(
      cacheKey:
          'artist_photo_${artist.mbid}_${rank ?? 0}_${resolvedPhotoUrl ?? ''}$stackKey',
      loader: () => _iconService.buildArtistPhotoPin(
        artistMbid: artist.mbid,
        photoUrl: resolvedPhotoUrl,
        artistInitials: initials,
        rank: rank,
        stackCount: stackCount,
      ),
      fallback: BitmapDescriptor.defaultMarkerWithHue(
        BitmapDescriptor.hueGreen,
      ),
      isPermanent: () =>
          resolvedPhotoUrl == null ||
          _iconService.hasCachedArtistPhoto(
            artistMbid: artist.mbid,
            rank: rank,
            stackCount: stackCount,
          ),
      retryPhotoUrl: resolvedPhotoUrl,
    );
  }

  BitmapDescriptor _resolveCultureSpotMarkerIcon(
    CultureSpot spot, {
    int? stackCount,
  }) {
    final stackKey = (stackCount != null && stackCount >= 2)
        ? '_s${formatStackCount(stackCount)}'
        : '';
    return _resolveIcon(
      cacheKey: 'culture_${spot.category.wireValue}$stackKey',
      loader: () => _iconService.buildCultureSpotPin(
        category: spot.category,
        stackCount: stackCount,
      ),
      fallback: BitmapDescriptor.defaultMarkerWithHue(
        BitmapDescriptor.hueViolet,
      ),
    );
  }

  BitmapDescriptor _resolveDjMarkerIcon(
    HipHopDj dj, {
    int? stackCount,
    bool showRankBadge = true,
  }) {
    final initials = _artistInitials(dj.name);
    final rank = showRankBadge ? dj.cityRank : null;
    final stackKey = (stackCount != null && stackCount >= 2)
        ? '_s${formatStackCount(stackCount)}'
        : '';
    final resolvedPhotoUrl = ArtistPortraitAvatar.resolveDisplayUrl(dj.imageUrl);
    return _resolveIcon(
      cacheKey:
          'dj_photo_${dj.id}_${rank ?? 0}_${resolvedPhotoUrl ?? ''}$stackKey',
      loader: () => _iconService.buildDjPhotoPin(
        djId: dj.id,
        photoUrl: resolvedPhotoUrl,
        djInitials: initials,
        rank: rank,
        stackCount: stackCount,
      ),
      fallback: BitmapDescriptor.defaultMarkerWithHue(
        BitmapDescriptor.hueViolet,
      ),
      isPermanent: () =>
          resolvedPhotoUrl == null ||
          _iconService.hasCachedDjPhoto(
            dj.id,
            photoUrl: resolvedPhotoUrl,
            rank: rank,
            stackCount: stackCount,
          ),
      retryPhotoUrl: resolvedPhotoUrl,
    );
  }

  BitmapDescriptor _resolveProducerMarkerIcon(
    HipHopProducer producer, {
    int? stackCount,
    bool showRankBadge = true,
  }) {
    final initials = _artistInitials(producer.name);
    final rank = showRankBadge ? producer.cityRank : null;
    final stackKey = (stackCount != null && stackCount >= 2)
        ? '_s${formatStackCount(stackCount)}'
        : '';
    final resolvedPhotoUrl =
        ArtistPortraitAvatar.resolveDisplayUrl(producer.imageUrl);
    return _resolveIcon(
      cacheKey:
          'producer_photo_${producer.id}_${rank ?? 0}_${resolvedPhotoUrl ?? ''}$stackKey',
      loader: () => _iconService.buildProducerPhotoPin(
        producerId: producer.id,
        photoUrl: resolvedPhotoUrl,
        producerInitials: initials,
        rank: rank,
        stackCount: stackCount,
      ),
      fallback: BitmapDescriptor.defaultMarkerWithHue(
        BitmapDescriptor.hueOrange,
      ),
      isPermanent: () =>
          resolvedPhotoUrl == null ||
          _iconService.hasCachedProducerPhoto(
            producer.id,
            photoUrl: resolvedPhotoUrl,
            rank: rank,
            stackCount: stackCount,
          ),
      retryPhotoUrl: resolvedPhotoUrl,
    );
  }

  BitmapDescriptor _resolveFocusMarkerIcon({
    required ExactLocationFocus focus,
    required HeroFeedItem? matchedItem,
  }) {
    if (matchedItem != null) {
      return switch (matchedItem) {
        IncidentFeedItem(:final incident) =>
          _resolveIncidentMarkerIcon(incident),
        MemorialFeedItem(:final memorial) =>
          _resolveMemorialMarkerIcon(memorial),
        TrackFeedItem(:final track) => _resolveCreatorMarkerIcon(track),
        LivePinFeedItem(:final pin) => _resolveLivePinMarkerIcon(pin),
        LegendFeedItem(:final artist) => _resolveCityLegendMarkerIcon(artist),
        CultureSpotFeedItem(:final spot) => _resolveCultureSpotMarkerIcon(spot),
        DjFeedItem(:final dj) => _resolveDjMarkerIcon(dj),
        ProducerFeedItem(:final producer) =>
          _resolveProducerMarkerIcon(producer),
      };
    }

    return switch (focus.category) {
      HeroPinCategory.liveCrime => _resolveIcon(
          cacheKey: 'focus_fallback_live_crime',
          loader: () => _iconService.buildIncidentBadgePin(
            ringColor: AppTheme.accentCrimson,
            glyph: Icons.warning_amber_rounded,
            hasBooking: false,
          ),
          fallback: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueRed,
          ),
        ),
      HeroPinCategory.hipHopMemorial => _resolveIcon(
          cacheKey: 'focus_fallback_memorial_${focus.itemId}',
          loader: () => _iconService.buildMemorialPin(
            memorialId: 'focus_${focus.itemId}',
            assetPath: null,
            ringColor: AppTheme.accentAmber,
            artistInitials: _artistInitials(focus.title),
          ),
          fallback: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueYellow,
          ),
        ),
      HeroPinCategory.indieStream => _resolveIcon(
          cacheKey: 'focus_fallback_creator_${focus.itemId}',
          loader: () => _iconService.buildCreatorPin(
            trackId: 'focus_${focus.itemId}',
          ),
          fallback: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueMagenta,
          ),
        ),
      HeroPinCategory.livePins => _resolveIcon(
          cacheKey: 'focus_fallback_livepin',
          loader: () => _iconService.buildLivePin(commentCount: 0),
          fallback: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueOrange,
          ),
        ),
      HeroPinCategory.cityLegends => _resolveIcon(
          cacheKey: 'focus_fallback_legend_${focus.itemId}',
          loader: () => _iconService.buildArtistPhotoPin(
            artistMbid: focus.itemId,
            photoUrl: null,
            artistInitials: _artistInitials(focus.title),
          ),
          fallback: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
        ),
      HeroPinCategory.cultureSpots => _resolveIcon(
          cacheKey: 'focus_fallback_culture',
          loader: () => _iconService.buildCultureSpotPin(
            category: CultureSpotCategory.studio,
          ),
          fallback: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueViolet,
          ),
        ),
      HeroPinCategory.topDjs => _resolveIcon(
          cacheKey: 'focus_fallback_dj_${focus.itemId}',
          loader: () => _iconService.buildDjPhotoPin(
            djId: focus.itemId,
            photoUrl: null,
            djInitials: _artistInitials(focus.title),
          ),
          fallback: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueViolet,
          ),
        ),
      HeroPinCategory.topProducers => _resolveIcon(
          cacheKey: 'focus_fallback_producer_${focus.itemId}',
          loader: () => _iconService.buildProducerPhotoPin(
            producerId: focus.itemId,
            photoUrl: null,
            producerInitials: _artistInitials(focus.title),
          ),
          fallback: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueOrange,
          ),
        ),
    };
  }

  Set<Marker> _buildMarkers({
    required DeclutteredHeroBundle heroBundle,
    required List<HeroPinPlacement> heroPlacements,
    required List<PublicCamera> cameras,
    required bool showCameras,
    required ExactLocationFocus? activeFocus,
    required MapViewportState viewport,
  }) {
    final markers = <Marker>{};
    final isHipHopMode =
        viewport.activeCategoryMode == MapCategoryMode.hipHop;

    // STRICT ZERO-BLEED: Civic Cameras render ONLY on the Crime tab.
    if (!isHipHopMode && showCameras && cameras.isNotEmpty) {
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

    if (activeFocus != null) {
      final focusItems = _resolveFocusSourceItems(activeFocus, heroBundle);
      HeroFeedItem? matchedItem;
      for (final candidate in focusItems) {
        if (candidate.id == activeFocus.itemId) {
          matchedItem = candidate;
          break;
        }
      }
      final focusIcon = _resolveFocusMarkerIcon(
        focus: activeFocus,
        matchedItem: matchedItem,
      );
      markers.add(
        Marker(
          markerId: const MarkerId('focus_exact_location'),
          position: LatLng(activeFocus.lat, activeFocus.lng),
          anchor: const Offset(0.5, 1.0),
          zIndexInt: 20,
          icon: focusIcon,
          infoWindow: InfoWindow.noText,
          onTap: () {
            unawaited(HapticFeedback.selectionClick());
            _reopenFocusedFeed(
              focus: activeFocus,
              bundle: heroBundle,
              viewport: viewport,
            );
          },
        ),
      );
      return markers;
    }

    final scopeLabel = _scopeLabel(viewport);

    // On the HipHop tab in City / Area scope:
    // - When `showTopDjsFocus` is active ("Top 20 DJs" chip), render ALL 20
    //   ranked DJs at their real neighborhood/club/radio coordinates using
    //   circular DJ Photo Pins so the map stays razor-sharp and uncluttered.
    // - Otherwise ("All" HipHop view), render Top 20 Rappers photo pins,
    //   Memorial photo pins, Culture Spot pins, PLUS the decluttered Hero
    //   Stack Pins for Top 20 DJs (`stackCount: 20`), Indie Stream, and
    //   Hip-Hop Live Pins.
    // On the Crime tab: ZERO DJ markers, ZERO Hip-Hop bleed.
    final bool renderRichHipHopCityLayer =
        isHipHopMode && viewport.scope != MapScope.state;

    if (renderRichHipHopCityLayer && viewport.showTopDjsFocus) {
      final djsStack = heroBundle.stackFor(HeroPinCategory.topDjs);
      for (var i = 0; i < djsStack.items.length; i++) {
        final item = djsStack.items[i];
        if (item is! DjFeedItem) continue;
        final dj = item.dj;
        final index = i;
        markers.add(
          Marker(
            markerId: MarkerId('dj_${dj.id}'),
            position: LatLng(dj.latitude, dj.longitude),
            anchor: const Offset(0.5, 1.0),
            zIndexInt: 17,
            icon: _resolveDjMarkerIcon(dj),
            infoWindow: InfoWindow.noText,
            onTap: () {
              unawaited(HapticFeedback.selectionClick());
              _openCategoryFeed(
                category: HeroPinCategory.topDjs,
                items: djsStack.items,
                initialIndex: index,
                scopeLabel: scopeLabel,
              );
            },
          ),
        );
      }
      return markers;
    }

    if (renderRichHipHopCityLayer && viewport.showTopProducersFocus) {
      final producersStack = heroBundle.stackFor(HeroPinCategory.topProducers);
      for (var i = 0; i < producersStack.items.length; i++) {
        final item = producersStack.items[i];
        if (item is! ProducerFeedItem) continue;
        final producer = item.producer;
        final index = i;
        markers.add(
          Marker(
            markerId: MarkerId('producer_${producer.id}'),
            position: LatLng(producer.latitude, producer.longitude),
            anchor: const Offset(0.5, 1.0),
            zIndexInt: 17,
            icon: _resolveProducerMarkerIcon(producer),
            infoWindow: InfoWindow.noText,
            onTap: () {
              unawaited(HapticFeedback.selectionClick());
              _openCategoryFeed(
                category: HeroPinCategory.topProducers,
                items: producersStack.items,
                initialIndex: index,
                scopeLabel: scopeLabel,
              );
            },
          ),
        );
      }
      return markers;
    }

    // On the Crime tab when "Mugshots Only" is active, render up to 60 crisp
    // circular Mugshot Photo Pins directly on top while preserving strict
    // zero-HipHop-bleed.
    final bool renderExpandedMugshotPins =
        !isHipHopMode && viewport.showMugshotsOnly && viewport.showIncidentsLayer;
    if (renderExpandedMugshotPins) {
      final crimeStack = heroBundle.stackFor(HeroPinCategory.liveCrime);
      var renderedMugshots = 0;
      for (var i = 0; i < crimeStack.items.length && renderedMugshots < 60; i++) {
        final item = crimeStack.items[i];
        if (item is! IncidentFeedItem) continue;
        final incident = item.incident;
        if (!_hasMugshotPhoto(incident)) continue;
        final index = i;
        renderedMugshots++;
        markers.add(
          Marker(
            markerId: MarkerId('mugshot_${incident.id}'),
            position: LatLng(incident.geo.latitude, incident.geo.longitude),
            anchor: const Offset(0.5, 1.0),
            zIndexInt: 16,
            icon: _resolveIncidentMarkerIcon(incident),
            infoWindow: InfoWindow.noText,
            onTap: () {
              unawaited(HapticFeedback.selectionClick());
              _openCategoryFeed(
                category: HeroPinCategory.liveCrime,
                items: crimeStack.items,
                initialIndex: index,
                scopeLabel: scopeLabel,
              );
            },
          ),
        );
      }
    }

    if (renderRichHipHopCityLayer) {
      // 1. Top 20 Rappers with circular Artist Photo + #rank badge.
      final legendsStack = heroBundle.stackFor(HeroPinCategory.cityLegends);
      for (var i = 0; i < legendsStack.items.length; i++) {
        final item = legendsStack.items[i];
        if (item is! LegendFeedItem) continue;
        final artist = item.artist;
        final index = i;
        markers.add(
          Marker(
            markerId: MarkerId('rapper_${artist.mbid}'),
            position: LatLng(artist.originLat, artist.originLng),
            anchor: const Offset(0.5, 1.0),
            zIndexInt: 16,
            icon: _resolveCityLegendMarkerIcon(artist),
            infoWindow: InfoWindow.noText,
            onTap: () {
              unawaited(HapticFeedback.selectionClick());
              _openCategoryFeed(
                category: HeroPinCategory.cityLegends,
                items: legendsStack.items,
                initialIndex: index,
                scopeLabel: scopeLabel,
              );
            },
          ),
        );
      }

      // 2. City Hip-Hop Memorials with circular Memorial Photo Pins.
      final memorialsStack =
          heroBundle.stackFor(HeroPinCategory.hipHopMemorial);
      for (var i = 0; i < memorialsStack.items.length; i++) {
        final item = memorialsStack.items[i];
        if (item is! MemorialFeedItem) continue;
        final memorial = item.memorial;
        final index = i;
        markers.add(
          Marker(
            markerId: MarkerId('memorial_${memorial.id}'),
            position: LatLng(memorial.latitude, memorial.longitude),
            anchor: const Offset(0.5, 1.0),
            zIndexInt: 13,
            icon: _resolveMemorialMarkerIcon(memorial),
            infoWindow: InfoWindow.noText,
            onTap: () {
              unawaited(HapticFeedback.selectionClick());
              _openCategoryFeed(
                category: HeroPinCategory.hipHopMemorial,
                items: memorialsStack.items,
                initialIndex: index,
                scopeLabel: scopeLabel,
              );
            },
          ),
        );
      }

      // 3. Filtered Culture Spots (Studios, Labels, Media/Radio, Venues, Streetwear).
      final cultureStack = heroBundle.stackFor(HeroPinCategory.cultureSpots);
      for (var i = 0; i < cultureStack.items.length; i++) {
        final item = cultureStack.items[i];
        if (item is! CultureSpotFeedItem) continue;
        final spot = item.spot;
        final index = i;
        markers.add(
          Marker(
            markerId: MarkerId('culture_${spot.id}'),
            position: LatLng(spot.latitude, spot.longitude),
            anchor: const Offset(0.5, 1.0),
            zIndexInt: 10,
            icon: _resolveCultureSpotMarkerIcon(spot),
            infoWindow: InfoWindow.noText,
            onTap: () {
              unawaited(HapticFeedback.selectionClick());
              _openCategoryFeed(
                category: HeroPinCategory.cultureSpots,
                items: cultureStack.items,
                initialIndex: index,
                scopeLabel: scopeLabel,
              );
            },
          ),
        );
      }
    }

    for (final placement in heroPlacements) {
      if (renderRichHipHopCityLayer &&
          (placement.category == HeroPinCategory.cityLegends ||
              placement.category == HeroPinCategory.hipHopMemorial ||
              placement.category == HeroPinCategory.cultureSpots)) {
        continue;
      }
      if (renderExpandedMugshotPins &&
          placement.category == HeroPinCategory.liveCrime) {
        continue;
      }
      final stack = heroBundle.stackFor(placement.category);
      final heroItem = stack.hero;
      if (heroItem == null) continue;
      final stackCount = stack.totalCount;

      final BitmapDescriptor icon;
      Offset anchor = const Offset(0.5, 1.0);

      switch (heroItem) {
        case IncidentFeedItem(:final incident):
          icon = _resolveIncidentMarkerIcon(incident, stackCount: stackCount);
        case MemorialFeedItem(:final memorial):
          icon = _resolveMemorialMarkerIcon(memorial, stackCount: stackCount);
        case TrackFeedItem(:final track):
          icon = _resolveCreatorMarkerIcon(track, stackCount: stackCount);
          final rawBounceY = CreatorPinPlacement.computeBounceAnchorY(
            trackId: track.id,
            tick: _creatorBounceTick,
          );
          final effectiveBounceY = stackCount >= 2
              ? 1.0 +
                  (rawBounceY - 1.0) *
                      (74.0 / (74.0 + MapMarkerIconService.stackBandHeight))
              : rawBounceY;
          anchor = Offset(0.5, effectiveBounceY);
        case LivePinFeedItem(:final pin):
          icon = _resolveLivePinMarkerIcon(pin, stackCount: stackCount);
        case LegendFeedItem(:final artist):
          icon = _resolveCityLegendMarkerIcon(artist, stackCount: stackCount);
        case CultureSpotFeedItem(:final spot):
          icon = _resolveCultureSpotMarkerIcon(spot, stackCount: stackCount);
        case DjFeedItem(:final dj):
          icon = _resolveDjMarkerIcon(
            dj,
            stackCount: stackCount,
            showRankBadge: false,
          );
        case ProducerFeedItem(:final producer):
          icon = _resolveProducerMarkerIcon(
            producer,
            stackCount: stackCount,
            showRankBadge: false,
          );
      }

      markers.add(
        Marker(
          markerId: MarkerId(placement.category.heroMarkerId),
          position: LatLng(placement.displayLat, placement.displayLng),
          anchor: anchor,
          zIndexInt: placement.category.markerZIndex,
          icon: icon,
          infoWindow: InfoWindow.noText,
          onTap: () {
            unawaited(HapticFeedback.selectionClick());
            _openCategoryFeed(
              category: placement.category,
              items: stack.items,
              initialIndex: 0,
              scopeLabel: scopeLabel,
            );
          },
        ),
      );
    }

    return markers;
  }

  Set<Polyline> _buildHeroLeaderPolylines(
    List<HeroPinPlacement> heroPlacements,
  ) {
    final leaders = <Polyline>{};
    for (final placement in heroPlacements) {
      if (!placement.isDisplaced) continue;
      leaders.add(
        Polyline(
          polylineId: PolylineId('hero_leader_${placement.category.wireValue}'),
          points: <LatLng>[
            LatLng(placement.displayLat, placement.displayLng),
            LatLng(placement.exactLat, placement.exactLng),
          ],
          width: 1,
          color: placement.category.accent.withValues(alpha: 0.50),
          patterns: <PatternItem>[PatternItem.dash(6), PatternItem.gap(4)],
          zIndex: 1,
        ),
      );
    }
    return leaders;
  }

  Set<Circle> _buildFocusHaloCircles(ExactLocationFocus focus) {
    final center = LatLng(focus.lat, focus.lng);
    final accent = focus.category.accent;
    return <Circle>{
      Circle(
        circleId: const CircleId('focus_halo_inner'),
        center: center,
        radius: 18,
        fillColor: accent.withValues(alpha: 0.20),
        strokeColor: accent.withValues(alpha: 0.90),
        strokeWidth: 2,
        zIndex: 2,
      ),
      Circle(
        circleId: const CircleId('focus_halo_outer'),
        center: center,
        radius: 55,
        fillColor: Colors.transparent,
        strokeColor: accent.withValues(alpha: 0.45),
        strokeWidth: 1,
        zIndex: 2,
      ),
    };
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

  List<RootsArtist> _filterLegends(
    List<RootsArtist> artists,
    String searchQuery,
  ) {
    final trimmed = searchQuery.trim().toLowerCase();
    if (trimmed.isEmpty) return artists;
    return artists.where((RootsArtist a) {
      return a.name.toLowerCase().contains(trimmed) ||
          a.originCity.toLowerCase().contains(trimmed) ||
          (a.neighborhood ?? '').toLowerCase().contains(trimmed) ||
          (a.originStateCode ?? '').toLowerCase().contains(trimmed) ||
          a.primaryGenres.any((String g) => g.toLowerCase().contains(trimmed));
    }).toList(growable: false);
  }

  List<CultureSpot> _filterCultureSpots(
    List<CultureSpot> spots,
    String searchQuery,
  ) {
    final trimmed = searchQuery.trim().toLowerCase();
    if (trimmed.isEmpty) return spots;
    return spots.where((CultureSpot s) {
      return s.name.toLowerCase().contains(trimmed) ||
          s.neighborhood.toLowerCase().contains(trimmed) ||
          s.cityName.toLowerCase().contains(trimmed) ||
          s.category.displayLabel.toLowerCase().contains(trimmed) ||
          s.category.shortLabel.toLowerCase().contains(trimmed) ||
          s.address.toLowerCase().contains(trimmed) ||
          s.notableArtists.any((String n) => n.toLowerCase().contains(trimmed));
    }).toList(growable: false);
  }

  List<HipHopDj> _filterTopDjs(List<HipHopDj> djs, String searchQuery) {
    final trimmed = searchQuery.trim().toLowerCase();
    if (trimmed.isEmpty) return djs;
    return djs.where((HipHopDj dj) {
      return dj.name.toLowerCase().contains(trimmed) ||
          dj.neighborhood.toLowerCase().contains(trimmed) ||
          dj.cityName.toLowerCase().contains(trimmed) ||
          dj.stateCode.toLowerCase().contains(trimmed) ||
          dj.specialty.label.toLowerCase().contains(trimmed) ||
          dj.specialty.shortLabel.toLowerCase().contains(trimmed) ||
          dj.knownFor.toLowerCase().contains(trimmed) ||
          dj.eraLabel.toLowerCase().contains(trimmed) ||
          dj.affiliations.any((String a) => a.toLowerCase().contains(trimmed));
    }).toList(growable: false);
  }

  List<HipHopProducer> _filterTopProducers(
    List<HipHopProducer> producers,
    String searchQuery,
  ) {
    final trimmed = searchQuery.trim().toLowerCase();
    if (trimmed.isEmpty) return producers;
    return producers.where((HipHopProducer p) {
      return p.name.toLowerCase().contains(trimmed) ||
          p.neighborhood.toLowerCase().contains(trimmed) ||
          p.cityName.toLowerCase().contains(trimmed) ||
          p.stateCode.toLowerCase().contains(trimmed) ||
          p.specialty.label.toLowerCase().contains(trimmed) ||
          p.specialty.shortLabel.toLowerCase().contains(trimmed) ||
          p.eraLabel.toLowerCase().contains(trimmed) ||
          p.signatureTracks
              .any((String t) => t.toLowerCase().contains(trimmed)) ||
          p.affiliations.any((String a) => a.toLowerCase().contains(trimmed));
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
    final blockedUserIds =
        ref.watch(blockedUserIdsProvider).valueOrNull ?? const <String>{};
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

    final heroScope = HeroScope(
      scope: viewport.scope,
      activeCitySlug: viewport.activeCitySlug,
      activeStateCode: viewport.activeStateCode,
      centerLat: viewport.centerLat,
      centerLng: viewport.centerLng,
    );

    final categoryMode = viewport.activeCategoryMode;
    final isHipHopMode = categoryMode == MapCategoryMode.hipHop;
    final top10CitySlugs =
        CuratedCultureSpotsRepository.top10CitySlugs.toSet();

    final allMemorialsRaw = memorialsAsync.when(
      data: (List<HipHopMemorial> data) => data,
      loading: () => const <HipHopMemorial>[],
      error: (Object error, StackTrace stackTrace) => const <HipHopMemorial>[],
    );
    final top10Memorials = allMemorialsRaw.isNotEmpty
        ? allMemorialsRaw
            .where((HipHopMemorial m) => top10CitySlugs.contains(m.citySlug))
            .toList(growable: false)
        : CuratedMemorialRepository.getTop10CitiesMemorials();
    final allMemorials =
        top10Memorials.isNotEmpty ? top10Memorials : allMemorialsRaw;
    final scopedMemorials = viewport.scope == MapScope.city
        ? allMemorials
            .where((HipHopMemorial m) => m.citySlug == viewport.activeCitySlug)
            .toList(growable: false)
        : allMemorials.where(heroScope.includesMemorial).toList(growable: false);
    final scopedSearchMemorials =
        _filterMemorials(scopedMemorials, viewport.searchQuery);
    final fallbackMemorials = scopedSearchMemorials.isNotEmpty
        ? scopedSearchMemorials
        : (viewport.scope == MapScope.state
            ? _filterMemorials(allMemorials, viewport.searchQuery)
            : _filterMemorials(
                CuratedMemorialRepository.getMemorialsForCity(
                  viewport.activeCitySlug,
                ),
                viewport.searchQuery,
              ));
    final bool memorialUsingNationwideFallback =
        viewport.scope == MapScope.state &&
            scopedSearchMemorials.isEmpty &&
            fallbackMemorials.isNotEmpty;

    final liveFix = _lastRealUserFix ??
        (() {
          final streamFix = ref.watch(userLocationStreamProvider).valueOrNull;
          return (streamFix != null && !streamFix.isSimulated)
              ? streamFix
              : null;
        })();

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
    final allPlacedTrackItems = creatorTracks.map((IndieTrack track) {
      final placed = CreatorPinPlacement.placeTrack(track);
      return TrackFeedItem(
        track: placed.track,
        lat: placed.latitude,
        lng: placed.longitude,
        cityLabel: placed.cityLabel,
      );
    }).toList(growable: false);
    final scopedTrackItems = allPlacedTrackItems
        .where(heroScope.includesTrack)
        .toList(growable: false);
    final effectiveTrackItems =
        scopedTrackItems.isNotEmpty ? scopedTrackItems : allPlacedTrackItems;
    final bool tracksUsingNationwideFallback =
        scopedTrackItems.isEmpty && effectiveTrackItems.isNotEmpty;

    final activeLivePins = livePinsAsync.when(
      data: (List<LivePin> data) => data,
      loading: () => const <LivePin>[],
      error: (Object error, StackTrace stackTrace) => const <LivePin>[],
    );
    final modeLivePins = activeLivePins
        .where((LivePin p) => livePinAllowedIn(p, categoryMode))
        .toList(growable: false);
    final scopedLivePins = modeLivePins
        .where(heroScope.includesLivePin)
        .toList(growable: false);
    final effectiveLivePins =
        scopedLivePins.isNotEmpty ? scopedLivePins : modeLivePins;
    final bool livePinsUsingNationwideFallback =
        scopedLivePins.isEmpty && effectiveLivePins.isNotEmpty;

    // Top 20 Rappers for the active city (or Top 10 cities in State/National scope).
    final cityTop20Rappers =
        _rootsRepository.getTop20ForCity(viewport.activeCitySlug);
    final top10RankedRappers = CuratedRootsCatalog.artists
        .where(
          (RootsArtist a) =>
              a.cityRank != null &&
              top10CitySlugs.contains((a.originCitySlug ?? '').toLowerCase()),
        )
        .toList(growable: false);
    final rawLegends = viewport.scope == MapScope.state
        ? top10RankedRappers
        : (cityTop20Rappers.isNotEmpty ? cityTop20Rappers : top10RankedRappers);
    final effectiveLegends = _filterLegends(rawLegends, viewport.searchQuery);
    final bool legendsUsingNationwideFallback =
        viewport.scope == MapScope.state && effectiveLegends.isNotEmpty;

    // Culture Spots for the active city (or all Top 10 cities in State scope),
    // filtered by the active CultureSpotCategory chip (`null` = All Spots).
    final rawCultureSpots = viewport.scope == MapScope.state
        ? CuratedCultureSpotsRepository.getAllSpots()
            .where(
              (CultureSpot s) =>
                  viewport.activeCultureSpotFilter == null ||
                  s.category == viewport.activeCultureSpotFilter,
            )
            .toList(growable: false)
        : CuratedCultureSpotsRepository.getSpotsForCity(
            viewport.activeCitySlug,
            category: viewport.activeCultureSpotFilter,
          );
    final effectiveCultureSpots =
        _filterCultureSpots(rawCultureSpots, viewport.searchQuery);

    // Top 20 DJs for the active city (or all 200 ranked DJs in State scope).
    final cityTop20Djs =
        CuratedTopDjsRepository.getTop20ForCity(viewport.activeCitySlug);
    final rawTopDjs = viewport.scope == MapScope.state
        ? CuratedTopDjsRepository.getAllDjs()
        : (cityTop20Djs.isNotEmpty
            ? cityTop20Djs
            : CuratedTopDjsRepository.getAllDjs());
    final effectiveTopDjs = _filterTopDjs(rawTopDjs, viewport.searchQuery);
    final bool topDjsUsingNationwideFallback =
        viewport.scope == MapScope.state && effectiveTopDjs.isNotEmpty;

    // Top 20 Producers for the active city (or all 200 ranked producers in
    // State scope).
    final cityTop20Producers =
        CuratedTopProducersRepository.getTop20ForCity(viewport.activeCitySlug);
    final rawTopProducers = viewport.scope == MapScope.state
        ? CuratedTopProducersRepository.getAllProducers()
        : (cityTop20Producers.isNotEmpty
            ? cityTop20Producers
            : CuratedTopProducersRepository.getAllProducers());
    final effectiveTopProducers =
        _filterTopProducers(rawTopProducers, viewport.searchQuery);
    final bool topProducersUsingNationwideFallback =
        viewport.scope == MapScope.state && effectiveTopProducers.isNotEmpty;

    // Mutually exclusive enabled categories: DeclutteredHeroBundle.build ALSO
    // enforces strict zero-bleed via `categoryMode`.
    final enabledHeroCategories = <HeroPinCategory>{
      if (!isHipHopMode && viewport.showIncidentsLayer)
        HeroPinCategory.liveCrime,
      if (isHipHopMode && viewport.showMemorialsLayer)
        HeroPinCategory.hipHopMemorial,
      if (isHipHopMode && viewport.showCreatorPinsLayer)
        HeroPinCategory.indieStream,
      if (viewport.showLivePinsLayer) HeroPinCategory.livePins,
      if (isHipHopMode) HeroPinCategory.cityLegends,
      if (isHipHopMode) HeroPinCategory.cultureSpots,
      if (isHipHopMode &&
          (viewport.scope != MapScope.state || viewport.showTopDjsFocus))
        HeroPinCategory.topDjs,
      if (isHipHopMode &&
          (viewport.scope != MapScope.state || viewport.showTopProducersFocus))
        HeroPinCategory.topProducers,
    };

    final heroBundle = DeclutteredHeroBundle.build(
      incidents: isHipHopMode ? const <Incident>[] : incidents,
      memorials: isHipHopMode ? fallbackMemorials : const <HipHopMemorial>[],
      tracks: isHipHopMode ? effectiveTrackItems : const <TrackFeedItem>[],
      livePins: effectiveLivePins,
      legends: isHipHopMode ? effectiveLegends : const <RootsArtist>[],
      cultureSpots:
          isHipHopMode ? effectiveCultureSpots : const <CultureSpot>[],
      topDjs: isHipHopMode ? effectiveTopDjs : const <HipHopDj>[],
      topProducers:
          isHipHopMode ? effectiveTopProducers : const <HipHopProducer>[],
      blockedUserIds: blockedUserIds,
      categoryMode: categoryMode,
      enabledCategories: enabledHeroCategories,
    );

    final activeFocus = viewport.exactLocationFocus;
    final List<HeroFeedItem> heroDisplayAnchors = activeFocus == null
        ? heroBundle.visibleStacks.map((HeroPinStack s) {
            final HeroFeedItem hero = s.hero!;
            final bool needsCityAnchor = switch (s.category) {
              HeroPinCategory.hipHopMemorial => memorialUsingNationwideFallback,
              HeroPinCategory.indieStream => tracksUsingNationwideFallback,
              HeroPinCategory.livePins => livePinsUsingNationwideFallback,
              HeroPinCategory.cityLegends => legendsUsingNationwideFallback,
              HeroPinCategory.cultureSpots => false,
              HeroPinCategory.topDjs => topDjsUsingNationwideFallback,
              HeroPinCategory.topProducers =>
                topProducersUsingNationwideFallback,
              HeroPinCategory.liveCrime => false,
            };
            if (!needsCityAnchor) return hero;
            return switch (hero) {
              MemorialFeedItem(:final memorial) => MemorialFeedItem(
                  memorial.copyWith(
                    latitude: viewport.centerLat,
                    longitude: viewport.centerLng,
                  ),
                ),
              TrackFeedItem(:final track, :final cityLabel) => TrackFeedItem(
                  track: track,
                  lat: viewport.centerLat,
                  lng: viewport.centerLng,
                  cityLabel: cityLabel,
                ),
              LivePinFeedItem(:final pin) => LivePinFeedItem(
                  pin.copyWith(
                    lat: viewport.centerLat,
                    lng: viewport.centerLng,
                  ),
                ),
              LegendFeedItem(:final artist) => LegendFeedItem(
                  artist.copyWith(
                    originLat: viewport.centerLat,
                    originLng: viewport.centerLng,
                  ),
                ),
              CultureSpotFeedItem(:final spot) => CultureSpotFeedItem(
                  spot.copyWith(
                    latitude: viewport.centerLat,
                    longitude: viewport.centerLng,
                  ),
                ),
              DjFeedItem(:final dj) => DjFeedItem(
                  dj.copyWith(
                    latitude: viewport.centerLat,
                    longitude: viewport.centerLng,
                  ),
                ),
              ProducerFeedItem(:final producer) => ProducerFeedItem(
                  producer.copyWith(
                    latitude: viewport.centerLat,
                    longitude: viewport.centerLng,
                  ),
                ),
              IncidentFeedItem() => hero,
            };
          }).toList(growable: false)
        : const <HeroFeedItem>[];

    final heroPlacements = activeFocus == null
        ? layoutHeroPins(
            heroDisplayAnchors,
            minSeparationDegrees: heroSeparationDegreesForZoom(_renderedZoom),
          )
        : const <HeroPinPlacement>[];

    final hasVisibleCreatorHero = activeFocus == null &&
        !heroBundle.stackFor(HeroPinCategory.indieStream).isEmpty;
    _syncCreatorBounceTimer(
      showCreatorPins: viewport.showCreatorPinsLayer && activeFocus == null,
      hasCreatorPins: hasVisibleCreatorHero,
    );

    final densityCells =
        widget.densityCells ?? SeedData.buildSeedResidentialDensityCells();

    final markers = _buildMarkers(
      heroBundle: heroBundle,
      heroPlacements: heroPlacements,
      cameras: isHipHopMode ? const <PublicCamera>[] : visibleCameras,
      showCameras: !isHipHopMode && viewport.showCamerasLayer,
      activeFocus: activeFocus,
      viewport: viewport,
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

    final polylines = <Polyline>{
      if (navState.status != NavigationStatus.idle)
        ..._buildRoutePolylines(activeRoute),
      if (activeFocus == null) ..._buildHeroLeaderPolylines(heroPlacements),
    };

    // STRICT ZERO-BLEED: Historical crime zones & residential density overlays
    // render ONLY on the Crime tab.
    final polygons = (!isHipHopMode && viewport.showTerritoriesLayer)
        ? _buildTerritoryPolygons(territories)
        : const <Polygon>{};

    final circles = <Circle>{
      if (!isHipHopMode && viewport.showResidentialDensityLayer)
        ..._buildDensityCircles(densityCells),
      if (activeFocus != null) ..._buildFocusHaloCircles(activeFocus),
    };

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
          showCreatorPins: currentViewport.showCreatorPinsLayer &&
              currentViewport.exactLocationFocus == null,
          hasCreatorPins: hasVisibleCreatorHero,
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

    return PopScope(
      canPop: activeFocus == null,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop && activeFocus != null) {
          _exitExactLocationFocus();
        }
      },
      child: Scaffold(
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
                        liveMugshotCount:
                            allIncidents.where(_hasMugshotPhoto).length,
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
                      if (isHipHopMode && _nearbyMemorialAlert != null) ...<Widget>[
                        const SizedBox(height: 8),
                        _MemorialProximityBanner(
                          memorial: _nearbyMemorialAlert!.memorial,
                          distanceMeters: _nearbyMemorialAlert!.distanceMeters,
                          onTap: () => _openNearbyMemorialInFeed(
                            memorial: _nearbyMemorialAlert!.memorial,
                            bundle: heroBundle,
                            viewport: viewport,
                          ),
                          onDismiss: () =>
                              setState(() => _nearbyMemorialAlert = null),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // Bottom-floating Exact Location Focus banner
            if (activeFocus != null)
              Positioned(
                left: 12,
                right: 12,
                bottom: 16,
                child: SafeArea(
                  top: false,
                  child: _ExactLocationFocusBanner(
                    focus: activeFocus,
                    heroPinCount: heroBundle.heroPinCount,
                    onBackToFeed: () => _reopenFocusedFeed(
                      focus: activeFocus,
                      bundle: heroBundle,
                      viewport: viewport,
                    ),
                    onShowAllHeroPins: _exitExactLocationFocus,
                  ),
                ),
              ),

            // 1-Tap "My Location" floating car-nav GPS crosshair button
            Positioned(
              right: 16,
              bottom: activeFocus != null ? 148 : 20,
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
      ),
    );
  }
}

class _ExactLocationFocusBanner extends StatelessWidget {
  const _ExactLocationFocusBanner({
    required this.focus,
    required this.heroPinCount,
    required this.onBackToFeed,
    required this.onShowAllHeroPins,
  });

  final ExactLocationFocus focus;
  final int heroPinCount;
  final VoidCallback onBackToFeed;
  final VoidCallback onShowAllHeroPins;

  @override
  Widget build(BuildContext context) {
    final accent = focus.category.accent;
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final resetLabel = heroPinCount > 0
        ? 'Show All $heroPinCount Hero Pins'
        : 'Show All Hero Pins';

    return TweenAnimationBuilder<Offset>(
      key: ValueKey<String>(
        'focus_banner_${focus.category.wireValue}_${focus.itemId}',
      ),
      tween: Tween<Offset>(
        begin: disableAnimations ? Offset.zero : const Offset(0, 0.4),
        end: Offset.zero,
      ),
      duration: disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, Offset slideOffset, Widget? child) {
        return FractionalTranslation(
          translation: slideOffset,
          child: child,
        );
      },
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: Container(
                key: const Key('focus_location_banner'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xEB0E1624),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: accent.withValues(alpha: 0.55),
                    width: 1.0,
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.50),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: focus.category.ctaGradient,
                          ),
                          child: Icon(
                            focus.category.icon,
                            color: focus.category.ctaForeground,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                'EXACT LOCATION • ${focus.category.shortLabel.toUpperCase()}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: accent,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.1,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                focus.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (focus.subtitle.trim().isNotEmpty) ...<Widget>[
                                const SizedBox(height: 1),
                                Text(
                                  focus.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        TextButton.icon(
                          key: const Key('focus_back_to_feed'),
                          onPressed: onBackToFeed,
                          style: TextButton.styleFrom(
                            backgroundColor: accent.withValues(alpha: 0.18),
                            foregroundColor: accent,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            minimumSize: const Size(44, 36),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: accent.withValues(alpha: 0.35),
                              ),
                            ),
                          ),
                          icon: Icon(
                            Icons.keyboard_arrow_up_rounded,
                            size: 18,
                            color: accent,
                          ),
                          label: Text(
                            'Back to Feed',
                            style: TextStyle(
                              color: accent,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              key: const Key('focus_show_all_hero_pins'),
                              onPressed: onShowAllHeroPins,
                              style: TextButton.styleFrom(
                                foregroundColor: AppTheme.textSecondary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                minimumSize: const Size(44, 36),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                resetLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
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
