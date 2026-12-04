import 'package:crime_maps/features/incidents/domain/incident_model.dart';
import 'package:crime_maps/features/incidents/domain/incident_repository.dart';
import 'package:crime_maps/features/incidents/presentation/incident_providers.dart';
import 'package:crime_maps/features/map/presentation/map_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MapController', () {
    test('defaults to MapScope.city with 11.5 zoom, 30 tilt, carFollowMode off',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final initial = container.read(mapControllerProvider);
      expect(initial.scope, equals(MapScope.city));
      expect(initial.zoom, equals(11.5));
      expect(initial.tilt, equals(30.0));
      expect(initial.carFollowMode, isFalse);
      expect(initial.activeCitySlug, equals('atlanta'));
      expect(initial.activeStateCode, equals('GA'));
    });

    test('switches between city, area, and state scopes with appropriate zoom',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(mapControllerProvider.notifier);

      notifier.setScope(MapScope.state);
      expect(
        container.read(mapControllerProvider).scope,
        equals(MapScope.state),
      );
      expect(container.read(mapControllerProvider).zoom, equals(6.8));
      expect(container.read(mapControllerProvider).tilt, equals(0.0));

      notifier.setScope(MapScope.area);
      expect(container.read(mapControllerProvider).scope, equals(MapScope.area));
      expect(container.read(mapControllerProvider).zoom, equals(12.6));
      expect(container.read(mapControllerProvider).tilt, equals(30.0));

      // Enabling car-follow in area scope tilts up to 45 deg
      notifier.toggleCarFollowMode();
      expect(container.read(mapControllerProvider).carFollowMode, isTrue);
      expect(container.read(mapControllerProvider).tilt, equals(45.0));

      notifier.setScope(MapScope.city);
      expect(container.read(mapControllerProvider).scope, equals(MapScope.city));
      expect(container.read(mapControllerProvider).zoom, equals(11.5));
      expect(container.read(mapControllerProvider).tilt, equals(30.0));
    });

    test(
        'includes Oklahoma City near top and 35 major U.S. cities across mugshot-permitting states',
        () {
      expect(MapController.cityPresets.length, greaterThanOrEqualTo(34));

      final okcIndex = MapController.cityPresets.indexWhere(
        (CityPreset p) => p.citySlug == 'oklahoma_city',
      );
      expect(okcIndex, greaterThanOrEqualTo(0));
      expect(okcIndex, lessThanOrEqualTo(2));

      final okc = MapController.cityPresets[okcIndex];
      expect(okc.cityName, equals('Oklahoma City'));
      expect(okc.stateCode, equals('OK'));
      expect(okc.zipCode, equals('73102'));
      expect(okc.latitude, closeTo(35.4676, 0.001));
      expect(okc.longitude, closeTo(-97.5164, 0.001));

      final slugs = MapController.cityPresets.map((CityPreset p) => p.citySlug);
      expect(
        slugs,
        containsAll(<String>[
          'atlanta',
          'oklahoma_city',
          'tulsa',
          'dallas',
          'houston',
          'austin',
          'miami',
          'jacksonville',
          'orlando',
          'tampa',
          'chicago',
          'detroit',
          'memphis',
          'nashville',
          'phoenix',
          'little_rock',
          'denver',
          'indianapolis',
          'des_moines',
          'wichita',
          'louisville',
          'new_orleans',
          'kansas_city',
          'las_vegas',
          'charlotte',
          'columbus',
          'philadelphia',
          'columbia',
          'birmingham',
          'milwaukee',
          'seattle',
          'savannah',
          'los_angeles',
          'san_francisco',
          'new_york',
        ]),
      );
    });

    test('findClosestCityPreset returns nearest major U.S. metro via Haversine',
        () {
      // Norman, OK -> snaps to Oklahoma City, OK
      final nearOkc = MapController.findClosestCityPreset(35.2226, -97.4395);
      expect(nearOkc.citySlug, equals('oklahoma_city'));

      // Fort Worth, TX -> snaps to Dallas, TX
      final nearDallas = MapController.findClosestCityPreset(32.7555, -97.3308);
      expect(nearDallas.citySlug, equals('dallas'));

      // Bellevue, WA -> snaps to Seattle, WA
      final nearSeattle = MapController.findClosestCityPreset(47.6101, -122.2015);
      expect(nearSeattle.citySlug, equals('seattle'));

      // St. Petersburg, FL -> snaps to Tampa, FL
      final nearTampa = MapController.findClosestCityPreset(27.7676, -82.6403);
      expect(nearTampa.citySlug, equals('tampa'));
    });

    test(
        'snapToClosestMajorCityIfUnset snaps once on launch and never overrides manual jump',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(mapControllerProvider.notifier);

      // Initial launch near Oklahoma City snaps to Oklahoma City in MapScope.city
      final snapped = notifier.snapToClosestMajorCityIfUnset(
        latitude: 35.47,
        longitude: -97.52,
      );
      expect(snapped?.citySlug, equals('oklahoma_city'));
      final afterSnap = container.read(mapControllerProvider);
      expect(afterSnap.scope, equals(MapScope.city));
      expect(afterSnap.activeCitySlug, equals('oklahoma_city'));
      expect(afterSnap.activeStateCode, equals('OK'));
      expect(afterSnap.zoom, equals(11.5));
      expect(afterSnap.tilt, equals(30.0));
      expect(afterSnap.carFollowMode, isFalse);

      // Second auto-snap call is ignored
      final secondSnap = notifier.snapToClosestMajorCityIfUnset(
        latitude: 41.88,
        longitude: -87.62,
      );
      expect(secondSnap, isNull);
      expect(
        container.read(mapControllerProvider).activeCitySlug,
        equals('oklahoma_city'),
      );

      // Fresh container where user manually jumps before GPS resolves
      final manualContainer = ProviderContainer();
      addTearDown(manualContainer.dispose);
      final manualNotifier =
          manualContainer.read(mapControllerProvider.notifier);

      manualNotifier.selectCityBySlug('miami');
      final skipped = manualNotifier.snapToClosestMajorCityIfUnset(
        latitude: 35.47,
        longitude: -97.52,
      );
      expect(skipped, isNull);
      expect(
        manualContainer.read(mapControllerProvider).activeCitySlug,
        equals('miami'),
      );
    });

    test('switches city presets directly and via search query match', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(mapControllerProvider.notifier);

      final chicago = MapController.cityPresets.firstWhere(
        (CityPreset p) => p.citySlug == 'chicago',
      );
      notifier.selectCityPreset(chicago);

      final chicagoState = container.read(mapControllerProvider);
      expect(chicagoState.activeCitySlug, equals('chicago'));
      expect(chicagoState.activeCityName, equals('Chicago'));
      expect(chicagoState.activeStateCode, equals('IL'));
      expect(chicagoState.activeZipCode, equals('60601'));
      expect(chicagoState.centerLat, equals(chicago.latitude));
      expect(chicagoState.centerLng, equals(chicago.longitude));

      // Jump by slug
      expect(notifier.selectCityBySlug('oklahoma_city'), isTrue);
      expect(
        container.read(mapControllerProvider).activeCitySlug,
        equals('oklahoma_city'),
      );
      expect(
        container.read(mapControllerProvider).activeStateCode,
        equals('OK'),
      );

      // Jump by ZIP code via submitSearch
      notifier.submitSearch('90028');
      expect(
        container.read(mapControllerProvider).activeCitySlug,
        equals('los_angeles'),
      );
      expect(
        container.read(mapControllerProvider).activeStateCode,
        equals('CA'),
      );
    });

    test('toggles map overlay layers and car-nav follow mode', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(mapControllerProvider.notifier);

      expect(
        container.read(mapControllerProvider).showTerritoriesLayer,
        isTrue,
      );
      notifier.toggleTerritoriesLayer();
      expect(
        container.read(mapControllerProvider).showTerritoriesLayer,
        isFalse,
      );

      expect(container.read(mapControllerProvider).showCamerasLayer, isTrue);
      notifier.toggleCamerasLayer();
      expect(container.read(mapControllerProvider).showCamerasLayer, isFalse);

      expect(
        container.read(mapControllerProvider).showResidentialDensityLayer,
        isFalse,
      );
      notifier.toggleResidentialDensityLayer();
      expect(
        container.read(mapControllerProvider).showResidentialDensityLayer,
        isTrue,
      );

      expect(container.read(mapControllerProvider).showIncidentsLayer, isTrue);
      notifier.toggleIncidentsLayer();
      expect(container.read(mapControllerProvider).showIncidentsLayer, isFalse);

      expect(container.read(mapControllerProvider).showMemorialsLayer, isTrue);
      notifier.toggleMemorialsLayer();
      expect(container.read(mapControllerProvider).showMemorialsLayer, isFalse);

      expect(container.read(mapControllerProvider).showMugshotsOnly, isFalse);
      notifier.toggleMugshotsOnly();
      expect(container.read(mapControllerProvider).showMugshotsOnly, isTrue);

      expect(container.read(mapControllerProvider).showSavedOnly, isFalse);
      notifier.toggleSavedOnly();
      expect(container.read(mapControllerProvider).showSavedOnly, isTrue);

      // Defaults to carFollowMode == false
      expect(container.read(mapControllerProvider).carFollowMode, isFalse);
      notifier.toggleCarFollowMode();
      expect(container.read(mapControllerProvider).carFollowMode, isTrue);
      expect(container.read(mapControllerProvider).tilt, equals(45.0));

      notifier.toggleCarFollowMode();
      expect(container.read(mapControllerProvider).carFollowMode, isFalse);
      expect(container.read(mapControllerProvider).tilt, equals(0.0));

      notifier.toggleTilt3d();
      expect(container.read(mapControllerProvider).tilt, equals(45.0));
      notifier.toggleTilt3d();
      expect(container.read(mapControllerProvider).tilt, equals(0.0));
    });

    test('filters scopedIncidents by category and highSeverityOnly cleanly',
        () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(mapControllerProvider.notifier);
      notifier.setScope(MapScope.city);

      final allAtlanta = await container.read(scopedIncidentsProvider.future);
      expect(allAtlanta, isNotEmpty);

      notifier.setCategoryFilter(IncidentCategory.violent);
      final violentOnly = await container.read(scopedIncidentsProvider.future);
      expect(violentOnly, isNotEmpty);
      expect(
        violentOnly.every((Incident i) => i.category == IncidentCategory.violent),
        isTrue,
      );

      notifier.setCategoryFilter(null);
      notifier.toggleHighSeverityOnly();
      final highCritOnly = await container.read(scopedIncidentsProvider.future);
      expect(highCritOnly, isNotEmpty);
      expect(
        highCritOnly.every(
          (Incident i) =>
              i.severity == IncidentSeverity.high ||
              i.severity == IncidentSeverity.critical,
        ),
        isTrue,
      );

      notifier.toggleMugshotsOnly();
      notifier.toggleSavedOnly();
      notifier.clearIncidentFilters();
      final reset = container.read(mapControllerProvider);
      expect(reset.selectedCategory, isNull);
      expect(reset.highSeverityOnly, isFalse);
      expect(reset.showMugshotsOnly, isFalse);
      expect(reset.showSavedOnly, isFalse);
      expect(reset.searchQuery, isEmpty);
    });
  });
}
