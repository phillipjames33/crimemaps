import 'package:crime_maps/core/geo/location_service.dart';
import 'package:crime_maps/core/mock/seed_data.dart';
import 'package:crime_maps/features/incidents/domain/incident_repository.dart';
import 'package:crime_maps/features/incidents/presentation/widgets/incident_detail_sheet.dart';
import 'package:crime_maps/features/map/data/google_navigation_service.dart';
import 'package:crime_maps/features/map/domain/navigation_route_model.dart';
import 'package:crime_maps/features/map/presentation/crime_map_screen.dart';
import 'package:crime_maps/features/map/presentation/map_controller.dart';
import 'package:crime_maps/features/map/presentation/navigation_controller.dart';
import 'package:crime_maps/features/map/presentation/widgets/navigation_hud.dart';
import 'package:crime_maps/features/map/presentation/widgets/scope_toggle_bar.dart';
import 'package:crime_maps/features/memorials/data/curated_memorial_repository.dart';
import 'package:crime_maps/features/memorials/presentation/widgets/memorial_detail_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _OkcLocationGateway implements LocationGateway {
  @override
  Future<UserLocationFix> getCurrentLocation() async => const UserLocationFix(
        latitude: 35.2226,
        longitude: -97.4395,
      );

  @override
  Stream<UserLocationFix> watchLocation() => const Stream.empty();
}

void main() {
  group('NavigationController', () {
    test(
        'previews route, starts navigation, auto-advances maneuvers by proximity, and arrives',
        () async {
      final container = ProviderContainer(
        overrides: <Override>[
          googleNavigationServiceProvider.overrideWithValue(
            GoogleNavigationService(apiKeyOverride: ''),
          ),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(navigationControllerProvider.notifier);

      final route = await notifier.previewRoute(
        origin: const GeoPoint(latitude: 35.4676, longitude: -97.5164),
        destination: const GeoPoint(latitude: 35.4800, longitude: -97.5164),
        destinationLabel: 'Midtown OKC',
        destinationAddress: '1000 N Walker Ave, Oklahoma City, OK',
      );

      expect(route, isNotNull);
      expect(
        container.read(navigationControllerProvider).status,
        equals(NavigationStatus.preview),
      );

      notifier.startNavigation();
      expect(
        container.read(navigationControllerProvider).status,
        equals(NavigationStatus.navigating),
      );
      expect(
        container.read(navigationControllerProvider).currentStepIndex,
        equals(0),
      );

      // Update mid-route position -> stays navigating & updates remaining distance
      notifier.updateUserPosition(latitude: 35.4750, longitude: -97.5164);
      final midState = container.read(navigationControllerProvider);
      expect(midState.status, equals(NavigationStatus.navigating));
      expect(midState.remainingDistanceMeters, lessThan(800));

      // Arrive within arrivalThresholdMeters of destination
      notifier.updateUserPosition(latitude: 35.4800, longitude: -97.5164);
      final arrivedState = container.read(navigationControllerProvider);
      expect(arrivedState.status, equals(NavigationStatus.arrived));
      expect(arrivedState.remainingDistanceMeters, equals(0));
      expect(arrivedState.remainingDurationSeconds, equals(0));

      // Stop resets to idle
      notifier.stopNavigation();
      expect(
        container.read(navigationControllerProvider).status,
        equals(NavigationStatus.idle),
      );
      expect(container.read(navigationControllerProvider).route, isNull);
    });

    test('previewRouteToQuery resolves built-in Oklahoma City preset offline',
        () async {
      final container = ProviderContainer(
        overrides: <Override>[
          googleNavigationServiceProvider.overrideWithValue(
            GoogleNavigationService(apiKeyOverride: ''),
          ),
        ],
      );
      addTearDown(container.dispose);

      final route = await container
          .read(navigationControllerProvider.notifier)
          .previewRouteToQuery(
            origin: const GeoPoint(latitude: 32.7767, longitude: -96.7970),
            query: 'Oklahoma City',
          );

      expect(route, isNotNull);
      expect(route!.destinationLabel, equals('Oklahoma City, OK'));
      expect(route.destination.latitude, closeTo(35.4676, 0.001));
    });
  });

  group('NavigationHud & ScopeToggleBar Widgets', () {
    testWidgets(
        'NavigationHud stays hidden when idle and renders preview/start/stop/external actions',
        (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: <Override>[
          googleNavigationServiceProvider.overrideWithValue(
            GoogleNavigationService(apiKeyOverride: ''),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: NavigationHud()),
          ),
        ),
      );

      expect(find.byKey(const Key('navigation_hud_card')), findsNothing);

      await container.read(navigationControllerProvider.notifier).previewRoute(
            origin: const GeoPoint(latitude: 35.4676, longitude: -97.5164),
            destination: const GeoPoint(latitude: 35.4900, longitude: -97.5164),
            destinationLabel: 'Bricktown OKC',
          );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('navigation_hud_card')), findsOneWidget);
      expect(find.text('Bricktown OKC'), findsOneWidget);
      expect(find.byKey(const Key('nav_hud_start_button')), findsOneWidget);
      expect(
        find.byKey(const Key('nav_hud_external_maps_button')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('nav_hud_start_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('nav_hud_stop_button')), findsOneWidget);
      expect(find.byKey(const Key('nav_hud_next_step_button')), findsOneWidget);

      await tester.tap(find.byKey(const Key('nav_hud_stop_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('navigation_hud_card')), findsNothing);
    });

    testWidgets(
        'ScopeToggleBar puts City first, My Area second, filters Oklahoma City, and fires Navigate on search query',
        (WidgetTester tester) async {
      String? navigatedQuery;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: ScopeToggleBar(
                onNavigateToQuery: (String q) => navigatedQuery = q,
              ),
            ),
          ),
        ),
      );

      // Expand panel
      await tester.tap(find.byKey(const Key('map_filter_toggle_button')));
      await tester.pumpAndSettle();

      final cityBox =
          tester.getTopLeft(find.byKey(const Key('scope_pill_city')));
      final areaBox =
          tester.getTopLeft(find.byKey(const Key('scope_pill_area')));
      final stateBox =
          tester.getTopLeft(find.byKey(const Key('scope_pill_state')));

      // City is first (leftmost), My Area second, State third
      expect(cityBox.dx, lessThan(areaBox.dx));
      expect(areaBox.dx, lessThan(stateBox.dx));

      // Oklahoma City preset is visible and filterable
      await tester.enterText(
        find.byKey(const Key('city_preset_filter_field')),
        'Oklahoma',
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('city_preset_oklahoma_city')),
        findsOneWidget,
      );

      // Type a destination in search bar -> Navigate icon appears & triggers callback
      await tester.enterText(
        find.byKey(const Key('map_search_field')),
        '200 N Walker Ave, Oklahoma City',
      );
      await tester.pumpAndSettle();

      final navButton = find.byKey(const Key('map_search_navigate_button'));
      expect(navButton, findsOneWidget);
      await tester.tap(navButton);
      await tester.pumpAndSettle();

      expect(navigatedQuery, equals('200 N Walker Ave, Oklahoma City'));
    });

    testWidgets('IncidentDetailSheet and MemorialDetailSheet expose Navigate CTA',
        (WidgetTester tester) async {
      final incident = SeedData.buildSeedIncidents().first;
      String? navigatedIncidentId;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: IncidentDetailSheet(
                incident: incident,
                onNavigate: (item) => navigatedIncidentId = item.id,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final incNavBtn = find.byKey(const Key('incident_navigate_button'));
      expect(incNavBtn, findsOneWidget);
      await tester.ensureVisible(incNavBtn);
      await tester.tap(incNavBtn);
      await tester.pump();
      expect(navigatedIncidentId, equals(incident.id));

      final memorials = await CuratedMemorialRepository().fetchMemorials();
      final memorial = memorials.first;
      String? navigatedMemorialId;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: MemorialDetailSheet(
                memorial: memorial,
                onNavigate: (item) => navigatedMemorialId = item.id,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final memNavBtn =
          find.byKey(Key('memorial_sheet_navigate_${memorial.id}'));
      expect(memNavBtn, findsOneWidget);
      await tester.ensureVisible(memNavBtn);
      await tester.tap(memNavBtn);
      await tester.pump();
      expect(navigatedMemorialId, equals(memorial.id));
    });

    testWidgets(
        'CrimeMapScreen snaps automatically to closest major city (Oklahoma City) on launch in MapScope.city',
        (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: <Override>[
          locationGatewayProvider.overrideWithValue(_OkcLocationGateway()),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: CrimeMapScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final viewport = container.read(mapControllerProvider);
      expect(viewport.scope, equals(MapScope.city));
      expect(viewport.activeCitySlug, equals('oklahoma_city'));
      expect(viewport.activeCityName, equals('Oklahoma City'));
      expect(viewport.activeStateCode, equals('OK'));
      expect(viewport.carFollowMode, isFalse);
      // Navigation HUD stays hidden on clean default launch
      expect(find.byKey(const Key('navigation_hud_card')), findsNothing);
    });
  });
}
