import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/geo/geohash_util.dart';
import '../../culture_spots/domain/culture_spot_model.dart';
import '../../incidents/domain/incident_model.dart';
import '../../incidents/domain/incident_repository.dart';
import '../domain/decluttered_pin_feed.dart';
import '../domain/map_viewport_state.dart';

part 'map_controller.g.dart';

/// Immutable preset city anchor used for instant car-nav city jumping,
/// closest-city launch snapping, and nationwide zoom navigation.
class CityPreset {
  const CityPreset({
    required this.citySlug,
    required this.cityName,
    required this.stateCode,
    required this.zipCode,
    required this.latitude,
    required this.longitude,
  });

  final String citySlug;
  final String cityName;
  final String stateCode;
  final String zipCode;
  final double latitude;
  final double longitude;

  String get displayLabel => '$cityName, $stateCode';
}

/// Manages car-navigation map viewport state, scope switching (`city`/`area`/`state`),
/// closest Top 10 Hip-Hop city auto-snapping on launch, 10 city quick-jump presets,
/// the mutually exclusive `HipHop` | `Crime` tab mode, culture spot filters,
/// search filtering, and overlay layer toggles.
@Riverpod(keepAlive: true)
class MapController extends _$MapController {
  bool _hasUserSelectedLocation = false;
  bool _hasSnappedInitialCity = false;

  /// Exactly the Top 10 U.S. Hip-Hop cities. HipHop Maps is strictly focused on
  /// these ten hubs (Top 20 Rappers, Memorials, Culture Spots, Crime layers).
  static const List<CityPreset> cityPresets = <CityPreset>[
    CityPreset(
      citySlug: 'atlanta',
      cityName: 'Atlanta',
      stateCode: 'GA',
      zipCode: '30308',
      latitude: 33.7756,
      longitude: -84.3963,
    ),
    CityPreset(
      citySlug: 'new_york',
      cityName: 'New York',
      stateCode: 'NY',
      zipCode: '10001',
      latitude: 40.7128,
      longitude: -74.0060,
    ),
    CityPreset(
      citySlug: 'chicago',
      cityName: 'Chicago',
      stateCode: 'IL',
      zipCode: '60601',
      latitude: 41.8858,
      longitude: -87.6279,
    ),
    CityPreset(
      citySlug: 'los_angeles',
      cityName: 'Los Angeles',
      stateCode: 'CA',
      zipCode: '90028',
      latitude: 34.1022,
      longitude: -118.3387,
    ),
    CityPreset(
      citySlug: 'detroit',
      cityName: 'Detroit',
      stateCode: 'MI',
      zipCode: '48201',
      latitude: 42.3314,
      longitude: -83.0458,
    ),
    CityPreset(
      citySlug: 'memphis',
      cityName: 'Memphis',
      stateCode: 'TN',
      zipCode: '38114',
      latitude: 35.1495,
      longitude: -90.0490,
    ),
    CityPreset(
      citySlug: 'houston',
      cityName: 'Houston',
      stateCode: 'TX',
      zipCode: '77027',
      latitude: 29.7418,
      longitude: -95.4581,
    ),
    CityPreset(
      citySlug: 'dallas',
      cityName: 'Dallas',
      stateCode: 'TX',
      zipCode: '75201',
      latitude: 32.7767,
      longitude: -96.7970,
    ),
    CityPreset(
      citySlug: 'miami',
      cityName: 'Miami',
      stateCode: 'FL',
      zipCode: '33127',
      latitude: 25.7617,
      longitude: -80.1918,
    ),
    CityPreset(
      citySlug: 'philadelphia',
      cityName: 'Philadelphia',
      stateCode: 'PA',
      zipCode: '19107',
      latitude: 39.9526,
      longitude: -75.1652,
    ),
  ];

  /// Returns the closest [CityPreset] to ([latitude], [longitude]) using
  /// Haversine great-circle distance.
  static CityPreset findClosestCityPreset(double latitude, double longitude) {
    var closest = cityPresets.first;
    var minDistanceMeters = double.infinity;
    for (final preset in cityPresets) {
      final distance = GeohashUtil.haversineDistanceMeters(
        lat1: latitude,
        lng1: longitude,
        lat2: preset.latitude,
        lng2: preset.longitude,
      );
      if (distance < minDistanceMeters) {
        minDistanceMeters = distance;
        closest = preset;
      }
    }
    return closest;
  }

  /// Looks up a [CityPreset] matching a city name, slug, ZIP code, or
  /// `"City, ST"` label.
  static CityPreset? matchCityPreset(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return null;
    for (final preset in cityPresets) {
      if (preset.cityName.toLowerCase() == normalized ||
          preset.citySlug == normalized ||
          preset.zipCode == normalized ||
          preset.displayLabel.toLowerCase() == normalized) {
        return preset;
      }
    }
    return null;
  }

  @override
  MapViewportState build() {
    _hasUserSelectedLocation = false;
    _hasSnappedInitialCity = false;
    return const MapViewportState();
  }

  /// Automatically centers the map on the closest major U.S. city in
  /// [MapScope.city] during initial launch.
  ///
  /// Never overrides if the user has already manually selected a city,
  /// memorial, scope, or custom viewport, or if auto-snap already ran.
  CityPreset? snapToClosestMajorCityIfUnset({
    required double latitude,
    required double longitude,
  }) {
    if (_hasUserSelectedLocation || _hasSnappedInitialCity) {
      return null;
    }
    _hasSnappedInitialCity = true;

    final closest = findClosestCityPreset(latitude, longitude);
    state = state.copyWith(
      scope: MapScope.city,
      centerLat: closest.latitude,
      centerLng: closest.longitude,
      activeCitySlug: closest.citySlug,
      activeCityName: closest.cityName,
      activeStateCode: closest.stateCode,
      activeZipCode: closest.zipCode,
      zoom: 11.5,
      tilt: 30.0,
      carFollowMode: false,
    );
    return closest;
  }

  /// Switches the mutually exclusive map tab (`HipHop` | `Crime`). Any Exact
  /// Location Focus owned by the other tab is cleared so nothing bleeds over,
  /// and switching to `Crime` automatically clears `showTopDjsFocus` and
  /// `showTopProducersFocus`.
  void setCategoryMode(MapCategoryMode mode) {
    if (state.activeCategoryMode == mode) return;
    final focus = state.exactLocationFocus;
    final clearFocus = focus != null && !focus.category.isAllowedIn(mode);
    state = state.copyWith(
      activeCategoryMode: mode,
      showTopDjsFocus:
          mode == MapCategoryMode.crime ? false : state.showTopDjsFocus,
      showTopProducersFocus:
          mode == MapCategoryMode.crime ? false : state.showTopProducersFocus,
      exactLocationFocus: clearFocus ? null : focus,
    );
  }

  /// Filters Culture Spots on the HipHop tab by [category]; `null` = All Spots.
  /// Automatically resets `showTopDjsFocus` and `showTopProducersFocus` so
  /// filters remain mutually exclusive.
  void setCultureSpotFilter(CultureSpotCategory? category) {
    final focus = state.exactLocationFocus;
    final clearFocus = focus != null &&
        focus.category == HeroPinCategory.cultureSpots &&
        category != null;
    state = state.copyWith(
      activeCultureSpotFilter: category,
      showTopDjsFocus: false,
      showTopProducersFocus: false,
      exactLocationFocus: clearFocus ? null : focus,
    );
  }

  /// Sets the dedicated "Top 20 DJs" map focus on the HipHop tab.
  ///
  /// When enabled, clears [MapViewportState.showTopProducersFocus] and
  /// [MapViewportState.activeCultureSpotFilter] cleanly so HipHop filter chips
  /// remain mutually exclusive. Ignored if enabling while on the Crime tab.
  void setTopDjsFocus(bool enabled) {
    if (enabled && state.activeCategoryMode != MapCategoryMode.hipHop) {
      return;
    }
    final focus = state.exactLocationFocus;
    final clearFocus =
        enabled && focus != null && focus.category != HeroPinCategory.topDjs;
    state = state.copyWith(
      showTopDjsFocus: enabled,
      showTopProducersFocus: enabled ? false : state.showTopProducersFocus,
      activeCultureSpotFilter: enabled ? null : state.activeCultureSpotFilter,
      exactLocationFocus: clearFocus ? null : focus,
    );
  }

  /// Toggles [MapViewportState.showTopDjsFocus] on the HipHop tab.
  void toggleTopDjsFocus() => setTopDjsFocus(!state.showTopDjsFocus);

  /// Sets the dedicated "Top 20 Producers" map focus on the HipHop tab.
  ///
  /// When enabled, clears [MapViewportState.showTopDjsFocus] and
  /// [MapViewportState.activeCultureSpotFilter] cleanly so HipHop filter chips
  /// remain mutually exclusive. Ignored if enabling while on the Crime tab.
  void setTopProducersFocus(bool enabled) {
    if (enabled && state.activeCategoryMode != MapCategoryMode.hipHop) {
      return;
    }
    final focus = state.exactLocationFocus;
    final clearFocus = enabled &&
        focus != null &&
        focus.category != HeroPinCategory.topProducers;
    state = state.copyWith(
      showTopProducersFocus: enabled,
      showTopDjsFocus: enabled ? false : state.showTopDjsFocus,
      activeCultureSpotFilter: enabled ? null : state.activeCultureSpotFilter,
      exactLocationFocus: clearFocus ? null : focus,
    );
  }

  /// Toggles [MapViewportState.showTopProducersFocus] on the HipHop tab.
  void toggleTopProducersFocus() =>
      setTopProducersFocus(!state.showTopProducersFocus);

  void setScope(MapScope scope) {
    _hasUserSelectedLocation = true;
    final targetZoom = _zoomForScope(scope);
    final targetTilt = _tiltForScope(scope, carFollowMode: state.carFollowMode);
    state = state.copyWith(
      scope: scope,
      zoom: targetZoom,
      tilt: targetTilt,
      exactLocationFocus: null,
    );
  }

  void selectCityPreset(CityPreset preset) {
    _hasUserSelectedLocation = true;
    state = state.copyWith(
      centerLat: preset.latitude,
      centerLng: preset.longitude,
      activeCitySlug: preset.citySlug,
      activeCityName: preset.cityName,
      activeStateCode: preset.stateCode,
      activeZipCode: preset.zipCode,
      zoom: _zoomForScope(state.scope),
      tilt: _tiltForScope(state.scope, carFollowMode: state.carFollowMode),
      searchQuery: '',
      exactLocationFocus: null,
    );
  }

  /// Flies the map viewport to any arbitrary U.S. landmark or memorial site
  /// (disabling car-follow so GPS does not pull the camera back immediately).
  void jumpToLocation({
    required double latitude,
    required double longitude,
    required String citySlug,
    required String cityName,
    required String stateCode,
    double zoom = 15.5,
  }) {
    _hasUserSelectedLocation = true;
    state = state.copyWith(
      centerLat: latitude,
      centerLng: longitude,
      activeCitySlug: citySlug,
      activeCityName: cityName,
      activeStateCode: stateCode,
      scope: MapScope.city,
      carFollowMode: false,
      zoom: zoom,
      tilt: 35.0,
      searchQuery: '',
      exactLocationFocus: null,
    );
  }

  /// Transitions the map into Exact Location Focus mode for [focus],
  /// zooming to street level (`16.2`, `40°` tilt) at the item's exact
  /// coordinates (`focus.lat`, `focus.lng`).
  void focusExactLocation(
    ExactLocationFocus focus, {
    bool disableCarFollow = true,
  }) {
    _hasUserSelectedLocation = true;
    state = state.copyWith(
      exactLocationFocus: focus,
      carFollowMode: disableCarFollow ? false : state.carFollowMode,
      centerLat: focus.lat,
      centerLng: focus.lng,
      zoom: 16.2,
      tilt: 40.0,
    );
  }

  /// Exits Exact Location Focus mode and restores the decluttered Hero Pins
  /// without moving the current camera viewport.
  void clearExactLocationFocus() {
    if (state.exactLocationFocus == null) return;
    state = state.copyWith(exactLocationFocus: null);
  }

  bool selectCityBySlug(String citySlug) {
    final normalized = citySlug.trim().toLowerCase();
    for (final preset in cityPresets) {
      if (preset.citySlug == normalized) {
        selectCityPreset(preset);
        return true;
      }
    }
    return false;
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  /// Checks whether [query] matches a known city preset (name, slug, or ZIP)
  /// and jumps the viewport if matched; otherwise applies it as an incident
  /// search filter.
  void submitSearch(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      state = state.copyWith(searchQuery: '');
      return;
    }

    final matched = matchCityPreset(normalized);
    if (matched != null) {
      selectCityPreset(matched);
      return;
    }

    state = state.copyWith(searchQuery: query.trim());
  }

  void updateCameraPosition({
    required double latitude,
    required double longitude,
    double? zoom,
    double? tilt,
    double? bearing,
  }) {
    _hasUserSelectedLocation = true;
    state = state.copyWith(
      centerLat: latitude,
      centerLng: longitude,
      zoom: zoom ?? state.zoom,
      tilt: tilt ?? state.tilt,
      bearing: bearing ?? state.bearing,
    );
  }

  void updateFromUserLocation({
    required double latitude,
    required double longitude,
    double? heading,
  }) {
    if (!state.carFollowMode) return;
    state = state.copyWith(
      centerLat: latitude,
      centerLng: longitude,
      bearing: heading ?? state.bearing,
    );
  }

  void setCarFollowMode(
    bool enabled, {
    double? zoom,
    double? tilt,
    double? centerLat,
    double? centerLng,
    double? bearing,
  }) {
    state = state.copyWith(
      carFollowMode: enabled,
      centerLat: centerLat ?? state.centerLat,
      centerLng: centerLng ?? state.centerLng,
      zoom: zoom ?? state.zoom,
      tilt: tilt ??
          (enabled
              ? (state.scope == MapScope.state ? 0.0 : 45.0)
              : (state.scope == MapScope.city ? 30.0 : 0.0)),
      bearing: bearing ?? state.bearing,
    );
  }

  void toggleCarFollowMode() {
    final nextFollow = !state.carFollowMode;
    state = state.copyWith(
      carFollowMode: nextFollow,
      tilt: nextFollow
          ? (state.scope == MapScope.state ? 0.0 : 45.0)
          : 0.0,
    );
  }

  void toggleIncidentsLayer() {
    final nextShow = !state.showIncidentsLayer;
    final clearFocus =
        !nextShow && state.exactLocationFocus?.category == HeroPinCategory.liveCrime;
    state = state.copyWith(
      showIncidentsLayer: nextShow,
      exactLocationFocus: clearFocus ? null : state.exactLocationFocus,
    );
  }

  void toggleMemorialsLayer() {
    final nextShow = !state.showMemorialsLayer;
    final clearFocus = !nextShow &&
        state.exactLocationFocus?.category == HeroPinCategory.hipHopMemorial;
    state = state.copyWith(
      showMemorialsLayer: nextShow,
      exactLocationFocus: clearFocus ? null : state.exactLocationFocus,
    );
  }

  /// Sets whether the Crime tab restricts incidents to records with verified
  /// booking mugshot photos.
  void setOnlyWithMugshots(bool enabled) {
    if (state.showMugshotsOnly == enabled) return;
    state = state.copyWith(showMugshotsOnly: enabled);
  }

  void toggleMugshotsOnly() => setOnlyWithMugshots(!state.showMugshotsOnly);

  void toggleSavedOnly() {
    state = state.copyWith(showSavedOnly: !state.showSavedOnly);
  }

  /// Toggles 3D tilt independently of car-follow mode (flat 2D <-> 45° tilt).
  void toggleTilt3d() {
    state = state.copyWith(tilt: state.tilt > 0.0 ? 0.0 : 45.0);
  }

  void toggleTerritoriesLayer() {
    state = state.copyWith(showTerritoriesLayer: !state.showTerritoriesLayer);
  }

  void toggleCamerasLayer() {
    state = state.copyWith(showCamerasLayer: !state.showCamerasLayer);
  }

  void toggleCreatorPinsLayer() {
    final nextShow = !state.showCreatorPinsLayer;
    final clearFocus = !nextShow &&
        state.exactLocationFocus?.category == HeroPinCategory.indieStream;
    state = state.copyWith(
      showCreatorPinsLayer: nextShow,
      exactLocationFocus: clearFocus ? null : state.exactLocationFocus,
    );
  }

  void toggleLivePinsLayer() {
    final nextShow = !state.showLivePinsLayer;
    final clearFocus =
        !nextShow && state.exactLocationFocus?.category == HeroPinCategory.livePins;
    state = state.copyWith(
      showLivePinsLayer: nextShow,
      exactLocationFocus: clearFocus ? null : state.exactLocationFocus,
    );
  }

  void toggleCamerasAlwaysOn() {
    state = state.copyWith(camerasAlwaysOn: !state.camerasAlwaysOn);
  }

  void setCamerasAlwaysOn(bool enabled) {
    state = state.copyWith(camerasAlwaysOn: enabled);
  }

  void toggleMemorialsAlwaysOn() {
    state = state.copyWith(memorialsAlwaysOn: !state.memorialsAlwaysOn);
  }

  void setMemorialsAlwaysOn(bool enabled) {
    state = state.copyWith(memorialsAlwaysOn: enabled);
  }

  /// Transitions the 30-second intro reveal off so public cameras and
  /// Hip-Hop memorials auto-fade unless Always On is enabled or the user
  /// enters live GPS proximity.
  void endIntroReveal() {
    if (!state.introRevealActive) return;
    state = state.copyWith(introRevealActive: false);
  }

  void setIntroRevealActive(bool active) {
    state = state.copyWith(introRevealActive: active);
  }

  /// Centers the map viewport directly on the user's live GPS coordinates
  /// (used by the 1-tap "My Location" floating button).
  void focusUserLocation({
    required double latitude,
    required double longitude,
    double zoom = 14.8,
  }) {
    _hasUserSelectedLocation = true;
    final closest = findClosestCityPreset(latitude, longitude);
    state = state.copyWith(
      centerLat: latitude,
      centerLng: longitude,
      activeCitySlug: closest.citySlug,
      activeCityName: closest.cityName,
      activeStateCode: closest.stateCode,
      activeZipCode: closest.zipCode,
      zoom: zoom,
      tilt: 35.0,
    );
  }

  /// Applies curated Interest Onboarding selections directly to map layers.
  void applyInterestSelections({
    required bool showIncidents,
    required bool showCameras,
    required bool showMemorials,
    required bool showCreatorPins,
    required bool showLivePins,
    required bool showTerritories,
  }) {
    final activeCategory = state.exactLocationFocus?.category;
    final clearFocus = switch (activeCategory) {
      HeroPinCategory.liveCrime => !showIncidents,
      HeroPinCategory.hipHopMemorial => !showMemorials,
      HeroPinCategory.indieStream => !showCreatorPins,
      HeroPinCategory.livePins => !showLivePins,
      HeroPinCategory.cityLegends => !showMemorials && !showCreatorPins,
      HeroPinCategory.cultureSpots => !showMemorials,
      HeroPinCategory.topDjs => !showMemorials && !showCreatorPins,
      HeroPinCategory.topProducers => !showMemorials && !showCreatorPins,
      null => false,
    };
    state = state.copyWith(
      showIncidentsLayer: showIncidents,
      showCamerasLayer: showCameras,
      showMemorialsLayer: showMemorials,
      showCreatorPinsLayer: showCreatorPins,
      showLivePinsLayer: showLivePins,
      showTerritoriesLayer: showTerritories,
      exactLocationFocus: clearFocus ? null : state.exactLocationFocus,
    );
  }

  void toggleResidentialDensityLayer() {
    state = state.copyWith(
      showResidentialDensityLayer: !state.showResidentialDensityLayer,
    );
  }

  void setCategoryFilter(IncidentCategory? category) {
    state = state.copyWith(selectedCategory: category);
  }

  void toggleHighSeverityOnly() {
    state = state.copyWith(highSeverityOnly: !state.highSeverityOnly);
  }

  void clearIncidentFilters() {
    state = state.copyWith(
      selectedCategory: null,
      highSeverityOnly: false,
      showMugshotsOnly: false,
      showSavedOnly: false,
      searchQuery: '',
    );
  }

  double _zoomForScope(MapScope scope) {
    switch (scope) {
      case MapScope.area:
        // Wide enough that a 5-mile neighborhood (incidents + nearby
        // memorials + civic cameras) is discoverable.
        return 12.6;
      case MapScope.city:
        return 11.5;
      case MapScope.state:
        return 6.8;
    }
  }

  double _tiltForScope(MapScope scope, {required bool carFollowMode}) {
    switch (scope) {
      case MapScope.area:
        return carFollowMode ? 45.0 : 30.0;
      case MapScope.city:
        return 30.0;
      case MapScope.state:
        return 0.0;
    }
  }
}