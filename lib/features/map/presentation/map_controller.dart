import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/geo/geohash_util.dart';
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
/// closest major city auto-snapping on launch, 35 U.S. city quick-jump presets,
/// search filtering, and overlay layer toggles.
@Riverpod(keepAlive: true)
class MapController extends _$MapController {
  bool _hasUserSelectedLocation = false;
  bool _hasSnappedInitialCity = false;

  /// 35 major U.S. metros across mugshot-permitting and major civic open-data
  /// jurisdictions so users anywhere in the United States snap to a nearby
  /// major city on launch.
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
      citySlug: 'oklahoma_city',
      cityName: 'Oklahoma City',
      stateCode: 'OK',
      zipCode: '73102',
      latitude: 35.4676,
      longitude: -97.5164,
    ),
    CityPreset(
      citySlug: 'tulsa',
      cityName: 'Tulsa',
      stateCode: 'OK',
      zipCode: '74103',
      latitude: 36.1540,
      longitude: -95.9928,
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
      citySlug: 'houston',
      cityName: 'Houston',
      stateCode: 'TX',
      zipCode: '77027',
      latitude: 29.7418,
      longitude: -95.4581,
    ),
    CityPreset(
      citySlug: 'austin',
      cityName: 'Austin',
      stateCode: 'TX',
      zipCode: '78701',
      latitude: 30.2672,
      longitude: -97.7431,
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
      citySlug: 'jacksonville',
      cityName: 'Jacksonville',
      stateCode: 'FL',
      zipCode: '32202',
      latitude: 30.3322,
      longitude: -81.6557,
    ),
    CityPreset(
      citySlug: 'orlando',
      cityName: 'Orlando',
      stateCode: 'FL',
      zipCode: '32801',
      latitude: 28.5383,
      longitude: -81.3792,
    ),
    CityPreset(
      citySlug: 'tampa',
      cityName: 'Tampa',
      stateCode: 'FL',
      zipCode: '33602',
      latitude: 27.9506,
      longitude: -82.4572,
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
      citySlug: 'nashville',
      cityName: 'Nashville',
      stateCode: 'TN',
      zipCode: '37201',
      latitude: 36.1627,
      longitude: -86.7816,
    ),
    CityPreset(
      citySlug: 'phoenix',
      cityName: 'Phoenix',
      stateCode: 'AZ',
      zipCode: '85004',
      latitude: 33.4484,
      longitude: -112.0740,
    ),
    CityPreset(
      citySlug: 'little_rock',
      cityName: 'Little Rock',
      stateCode: 'AR',
      zipCode: '72201',
      latitude: 34.7465,
      longitude: -92.2896,
    ),
    CityPreset(
      citySlug: 'denver',
      cityName: 'Denver',
      stateCode: 'CO',
      zipCode: '80202',
      latitude: 39.7392,
      longitude: -104.9903,
    ),
    CityPreset(
      citySlug: 'indianapolis',
      cityName: 'Indianapolis',
      stateCode: 'IN',
      zipCode: '46204',
      latitude: 39.7684,
      longitude: -86.1581,
    ),
    CityPreset(
      citySlug: 'des_moines',
      cityName: 'Des Moines',
      stateCode: 'IA',
      zipCode: '50309',
      latitude: 41.5868,
      longitude: -93.6250,
    ),
    CityPreset(
      citySlug: 'wichita',
      cityName: 'Wichita',
      stateCode: 'KS',
      zipCode: '67202',
      latitude: 37.6872,
      longitude: -97.3301,
    ),
    CityPreset(
      citySlug: 'louisville',
      cityName: 'Louisville',
      stateCode: 'KY',
      zipCode: '40202',
      latitude: 38.2527,
      longitude: -85.7585,
    ),
    CityPreset(
      citySlug: 'new_orleans',
      cityName: 'New Orleans',
      stateCode: 'LA',
      zipCode: '70112',
      latitude: 29.9511,
      longitude: -90.0715,
    ),
    CityPreset(
      citySlug: 'kansas_city',
      cityName: 'Kansas City',
      stateCode: 'MO',
      zipCode: '64106',
      latitude: 39.0997,
      longitude: -94.5786,
    ),
    CityPreset(
      citySlug: 'las_vegas',
      cityName: 'Las Vegas',
      stateCode: 'NV',
      zipCode: '89101',
      latitude: 36.1699,
      longitude: -115.1398,
    ),
    CityPreset(
      citySlug: 'charlotte',
      cityName: 'Charlotte',
      stateCode: 'NC',
      zipCode: '28202',
      latitude: 35.2271,
      longitude: -80.8431,
    ),
    CityPreset(
      citySlug: 'columbus',
      cityName: 'Columbus',
      stateCode: 'OH',
      zipCode: '43215',
      latitude: 39.9612,
      longitude: -82.9988,
    ),
    CityPreset(
      citySlug: 'philadelphia',
      cityName: 'Philadelphia',
      stateCode: 'PA',
      zipCode: '19107',
      latitude: 39.9526,
      longitude: -75.1652,
    ),
    CityPreset(
      citySlug: 'columbia',
      cityName: 'Columbia',
      stateCode: 'SC',
      zipCode: '29201',
      latitude: 34.0007,
      longitude: -81.0348,
    ),
    CityPreset(
      citySlug: 'birmingham',
      cityName: 'Birmingham',
      stateCode: 'AL',
      zipCode: '35203',
      latitude: 33.5186,
      longitude: -86.8104,
    ),
    CityPreset(
      citySlug: 'milwaukee',
      cityName: 'Milwaukee',
      stateCode: 'WI',
      zipCode: '53202',
      latitude: 43.0389,
      longitude: -87.9065,
    ),
    CityPreset(
      citySlug: 'seattle',
      cityName: 'Seattle',
      stateCode: 'WA',
      zipCode: '98101',
      latitude: 47.6062,
      longitude: -122.3321,
    ),
    CityPreset(
      citySlug: 'savannah',
      cityName: 'Savannah',
      stateCode: 'GA',
      zipCode: '31401',
      latitude: 32.0809,
      longitude: -81.0912,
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
      citySlug: 'san_francisco',
      cityName: 'San Francisco',
      stateCode: 'CA',
      zipCode: '94103',
      latitude: 37.7749,
      longitude: -122.4194,
    ),
    CityPreset(
      citySlug: 'new_york',
      cityName: 'New York',
      stateCode: 'NY',
      zipCode: '10001',
      latitude: 40.7128,
      longitude: -74.0060,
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

  void toggleMugshotsOnly() {
    state = state.copyWith(showMugshotsOnly: !state.showMugshotsOnly);
  }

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
