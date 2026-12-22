import 'dart:async';
import 'dart:io';

import 'package:crime_maps/core/geo/location_service.dart';
import 'package:crime_maps/core/mock/seed_data.dart';
import 'package:crime_maps/core/routing/crime_maps_nav_drawer.dart';
import 'package:crime_maps/core/theme/app_theme.dart';
import 'package:crime_maps/features/camera_radar/domain/camera_model.dart';
import 'package:crime_maps/features/geo_radio/domain/track_model.dart';
import 'package:crime_maps/features/map/domain/map_interest.dart';
import 'package:crime_maps/features/map/domain/map_visibility_filter.dart';
import 'package:crime_maps/features/map/presentation/creator_pin_placement.dart';
import 'package:crime_maps/features/map/presentation/crime_map_screen.dart';
import 'package:crime_maps/features/map/presentation/interest_preferences_controller.dart';
import 'package:crime_maps/features/map/presentation/map_controller.dart';
import 'package:crime_maps/features/map/presentation/map_marker_icon_service.dart';
import 'package:crime_maps/features/memorials/domain/memorial_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class _ConfigurableLocationGateway implements LocationGateway {
  _ConfigurableLocationGateway({
    required this.currentFix,
    Stream<UserLocationFix>? stream,
  }) : _stream = stream ?? Stream<UserLocationFix>.value(currentFix);

  UserLocationFix currentFix;
  final Stream<UserLocationFix> _stream;
  int getCurrentLocationCalls = 0;

  @override
  Future<UserLocationFix> getCurrentLocation() async {
    getCurrentLocationCalls += 1;
    return currentFix;
  }

  @override
  Stream<UserLocationFix> watchLocation() => _stream;
}

class _InMemoryInterestStorage implements InterestStorage {
  _InMemoryInterestStorage({this.stored});

  MapInterestPreferences? stored;
  int saveCount = 0;

  @override
  Future<MapInterestPreferences?> load() async => stored;

  @override
  Future<void> save(MapInterestPreferences preferences) async {
    saveCount += 1;
    stored = preferences;
  }
}

IndieTrack _buildTrack({
  required String id,
  required String citySlug,
  required String cityName,
  String zipCode = '30308',
  String genre = 'Southern Hip-Hop',
  String coverArtUrl = '',
}) {
  return IndieTrack(
    id: id,
    artistId: 'artist-$id',
    artistName: 'Artist $id',
    title: 'Track $id',
    genre: genre,
    audioUrl: 'https://example.com/$id.m4a',
    coverArtUrl: coverArtUrl,
    durationSec: 185,
    citySlug: citySlug,
    cityName: cityName,
    stateCode: 'GA',
    zipCode: zipCode,
    rightsWarranty: RightsWarranty(
      owns100Percent: true,
      signedName: 'Artist $id',
      signedAt: DateTime.utc(2026, 12, 1),
      version: '1.0',
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('30-Second Auto-Fade + Proximity Reveal & Always-On Overrides', () {
    final cameras = <PublicCamera>[
      PublicCamera(
        id: 'cam-near',
        type: PublicCameraType.alprFlock,
        operatorName: 'Midtown Civic ALPR',
        latitude: 33.7760,
        longitude: -84.3960,
        geohash: 'djq5c',
        source: CameraSource.osmDeflock,
        citySlug: 'atlanta',
        stateCode: 'GA',
        updatedAt: DateTime.utc(2026, 12, 1),
      ),
      PublicCamera(
        id: 'cam-far',
        type: PublicCameraType.traffic,
        operatorName: 'Buckhead DOT Traffic',
        latitude: 33.8480,
        longitude: -84.3733,
        geohash: 'djq5u',
        source: CameraSource.osmDeflock,
        citySlug: 'atlanta',
        stateCode: 'GA',
        updatedAt: DateTime.utc(2026, 12, 1),
      ),
    ];

    final memorials = <HipHopMemorial>[
      const HipHopMemorial(
        id: 'mem-near',
        artistName: 'Takeoff',
        subtitle: 'Migos • Atlanta',
        landmarkName: 'Midtown Tribute',
        address: '100 Peachtree St, Atlanta, GA',
        citySlug: 'atlanta',
        cityName: 'Atlanta',
        stateCode: 'GA',
        region: MemorialRegion.south,
        latitude: 33.7762,
        longitude: -84.3965,
        dateLabel: 'November 1, 2022',
        summary: 'Publicly documented cultural memorial.',
        sourceCitation: 'Public record',
      ),
      const HipHopMemorial(
        id: 'mem-far',
        artistName: 'Tupac Shakur',
        subtitle: '2Pac • West Coast Icon',
        landmarkName: 'Flamingo & Koval',
        address: 'Las Vegas, NV',
        citySlug: 'las_vegas',
        cityName: 'Las Vegas',
        stateCode: 'NV',
        region: MemorialRegion.westCoast,
        latitude: 36.1147,
        longitude: -115.1642,
        dateLabel: 'September 13, 1996',
        summary: 'Publicly documented cultural memorial.',
        sourceCitation: 'Public record',
      ),
    ];

    test('shows all cameras & memorials during 30s intro, fades after 30s unless within proximity or Always On', () {
      // 1. Intro reveal active -> all cameras & memorials visible
      expect(
        MapVisibilityFilter.visibleCameras(
          cameras: cameras,
          showCamerasLayer: true,
          introRevealActive: true,
          camerasAlwaysOn: false,
        ).length,
        equals(2),
      );
      expect(
        MapVisibilityFilter.visibleMemorials(
          memorials: memorials,
          showMemorialsLayer: true,
          introRevealActive: true,
          memorialsAlwaysOn: false,
        ).length,
        equals(2),
      );

      // 2. Intro reveal ended, no GPS fix -> faded completely off
      expect(
        MapVisibilityFilter.visibleCameras(
          cameras: cameras,
          showCamerasLayer: true,
          introRevealActive: false,
          camerasAlwaysOn: false,
        ),
        isEmpty,
      );
      expect(
        MapVisibilityFilter.visibleMemorials(
          memorials: memorials,
          showMemorialsLayer: true,
          introRevealActive: false,
          memorialsAlwaysOn: false,
        ),
        isEmpty,
      );

      // 3. Intro reveal ended + live GPS near Midtown -> only nearby camera (~400m) & memorial (~500m) reappear
      final nearCams = MapVisibilityFilter.visibleCameras(
        cameras: cameras,
        showCamerasLayer: true,
        introRevealActive: false,
        camerasAlwaysOn: false,
        userLat: 33.7756,
        userLng: -84.3963,
      );
      expect(nearCams.map((PublicCamera c) => c.id), equals(<String>['cam-near']));

      final nearMemorials = MapVisibilityFilter.visibleMemorials(
        memorials: memorials,
        showMemorialsLayer: true,
        introRevealActive: false,
        memorialsAlwaysOn: false,
        userLat: 33.7756,
        userLng: -84.3963,
      );
      expect(
        nearMemorials.map((HipHopMemorial m) => m.id),
        equals(<String>['mem-near']),
      );

      // 4. Always-On override restores ALL cameras & memorials after intro ends
      expect(
        MapVisibilityFilter.visibleCameras(
          cameras: cameras,
          showCamerasLayer: true,
          introRevealActive: false,
          camerasAlwaysOn: true,
        ).length,
        equals(2),
      );
      expect(
        MapVisibilityFilter.visibleMemorials(
          memorials: memorials,
          showMemorialsLayer: true,
          introRevealActive: false,
          memorialsAlwaysOn: true,
        ).length,
        equals(2),
      );
    });

    testWidgets('CrimeMapScreen 30s timer ends introRevealActive and Filter Panel switches toggle Always On',
        (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: <Override>[
          locationGatewayProvider.overrideWithValue(
            _ConfigurableLocationGateway(currentFix: UserLocationFix.atlantaDefault),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: CrimeMapScreen(
              cameras: cameras,
            ),
          ),
        ),
      );
      await tester.pump();

      // Initially introRevealActive is true, Always-On flags default false.
      expect(container.read(mapControllerProvider).introRevealActive, isTrue);
      expect(container.read(mapControllerProvider).camerasAlwaysOn, isFalse);
      expect(container.read(mapControllerProvider).memorialsAlwaysOn, isFalse);

      // Advance 29s -> still active.
      await tester.pump(const Duration(seconds: 29));
      expect(container.read(mapControllerProvider).introRevealActive, isTrue);

      // Advance 1s (total 30s) -> introRevealActive switches to false!
      await tester.pump(const Duration(seconds: 1));
      expect(container.read(mapControllerProvider).introRevealActive, isFalse);

      // Open Filter Control Panel on HipHop tab -> toggle Memorials: Always On.
      await tester.tap(find.byKey(const Key('map_filter_toggle_button')));
      await tester.pumpAndSettle();

      final memorialsSwitch = find.byKey(const Key('switch_memorials_always_on'));
      await tester.ensureVisible(memorialsSwitch);
      await tester.tap(memorialsSwitch);
      await tester.pumpAndSettle();
      expect(container.read(mapControllerProvider).memorialsAlwaysOn, isTrue);

      // Switch to Crime tab -> toggle Cameras: Always On.
      await tester.tap(find.byKey(const Key('map_tab_crime')));
      await tester.pumpAndSettle();

      final camerasSwitch = find.byKey(const Key('switch_cameras_always_on'));
      await tester.ensureVisible(camerasSwitch);
      await tester.tap(camerasSwitch);
      await tester.pumpAndSettle();
      expect(container.read(mapControllerProvider).camerasAlwaysOn, isTrue);
    });
  });

  group('1-Tap My Location Floating Button', () {
    testWidgets('centers viewport on live GPS coordinates on tap',
        (WidgetTester tester) async {
      final gateway = _ConfigurableLocationGateway(
        currentFix: const UserLocationFix(
          latitude: 35.4676,
          longitude: -97.5164,
          isSimulated: false,
        ),
      );
      final container = ProviderContainer(
        overrides: <Override>[
          locationGatewayProvider.overrideWithValue(gateway),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const CrimeMapScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Jump manually away to Miami first.
      container.read(mapControllerProvider.notifier).selectCityBySlug('miami');
      await tester.pump();
      expect(container.read(mapControllerProvider).activeCitySlug, equals('miami'));

      // Tap My Location button -> snaps back to Oklahoma City GPS coordinates.
      final myLocationBtn = find.byKey(const Key('map_my_location_button'));
      expect(myLocationBtn, findsOneWidget);
      expect(find.byTooltip('Center on my location'), findsOneWidget);

      await tester.tap(myLocationBtn);
      await tester.pumpAndSettle();

      final viewport = container.read(mapControllerProvider);
      expect(viewport.centerLat, closeTo(35.4676, 0.001));
      expect(viewport.centerLng, closeTo(-97.5164, 0.001));
      expect(viewport.activeCitySlug, equals('dallas'));
    });

    testWidgets('shows clean snackbar when location permission is denied (simulated fallback)',
        (WidgetTester tester) async {
      final gateway = _ConfigurableLocationGateway(
        currentFix: UserLocationFix.atlantaDefault, // isSimulated == true
      );
      final container = ProviderContainer(
        overrides: <Override>[
          locationGatewayProvider.overrideWithValue(gateway),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const CrimeMapScreen(),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('map_my_location_button')));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('Location permission'), findsOneWidget);

      // Allow any 1.2s camera radar audio-duck timer from simulated GPS fix to finish.
      await tester.pump(const Duration(seconds: 2));
    });
  });

  group('Glowing, Bouncing Creator Pins & Live Pins', () {
    test('CreatorPinPlacement places tracks deterministically around city preset with micro-offset and bounded bounce', () {
      final atlTrack1 = _buildTrack(
        id: 'track-atl-001',
        citySlug: 'atlanta',
        cityName: 'Atlanta',
      );
      final atlTrack2 = _buildTrack(
        id: 'track-atl-002',
        citySlug: 'atlanta',
        cityName: 'Atlanta',
      );
      final chiTrack = _buildTrack(
        id: 'track-chi-001',
        citySlug: 'chicago',
        cityName: 'Chicago',
        zipCode: '60601',
      );

      final loc1a = CreatorPinPlacement.placeTrack(atlTrack1);
      final loc1b = CreatorPinPlacement.placeTrack(atlTrack1);
      final loc2 = CreatorPinPlacement.placeTrack(atlTrack2);
      final locChi = CreatorPinPlacement.placeTrack(chiTrack);

      // Deterministic across repeated invocations.
      expect(loc1a.latitude, equals(loc1b.latitude));
      expect(loc1a.longitude, equals(loc1b.longitude));

      // Distinct creators in same city spread around Atlanta downtown.
      expect(loc1a.latitude, closeTo(33.7756, 0.02));
      expect(loc1a.longitude, closeTo(-84.3963, 0.02));
      expect(
        loc1a.latitude != loc2.latitude || loc1a.longitude != loc2.longitude,
        isTrue,
      );

      // Chicago track resolves near Chicago downtown.
      expect(locChi.latitude, closeTo(41.8858, 0.02));
      expect(locChi.longitude, closeTo(-87.6279, 0.02));
      expect(locChi.cityLabel, equals('Chicago, IL'));

      // Sinusoidal bounce stays smoothly within [0.92, 1.08] and varies across ticks.
      final bounceValues = <double>[
        for (int tick = 0; tick < 20; tick++)
          CreatorPinPlacement.computeBounceAnchorY(
            trackId: atlTrack1.id,
            tick: tick,
          ),
      ];
      for (final y in bounceValues) {
        expect(y, inInclusiveRange(0.92, 1.08));
      }
      expect(bounceValues.toSet().length, greaterThan(5));
    });

    test('MapMarkerIconService.buildCreatorPin renders 62x74 glowing PNG (music, podcast, cover art) and caches cleanly', () async {
      final sampleImageBytes = Uint8List.fromList(
        File('assets/memorials/kingvon.jpg').readAsBytesSync(),
      );
      var fetchCount = 0;
      final service = MapMarkerIconService(
        fetchBytes: (String url) async {
          fetchCount += 1;
          return sampleImageBytes;
        },
      );

      final musicPin = await service.buildCreatorPin(
        trackId: 'track-music-1',
        isPodcast: false,
      );
      final musicPinCached = await service.buildCreatorPin(
        trackId: 'track-music-1',
        isPodcast: false,
      );
      final podcastPin = await service.buildCreatorPin(
        trackId: 'track-pod-1',
        isPodcast: true,
      );
      final coverArtPin = await service.buildCreatorPin(
        trackId: 'track-cover-1',
        coverImageUrl: 'https://example.com/cover.jpg',
        isPodcast: false,
      );

      expect(identical(musicPin, musicPinCached), isTrue);
      expect(musicPin, isA<BytesMapBitmap>());
      expect((musicPin as BytesMapBitmap).width, equals(62.0));
      expect(musicPin.height, equals(74.0));
      expect(musicPin.byteData.sublist(0, 4), <int>[0x89, 0x50, 0x4E, 0x47]);

      expect(podcastPin, isA<BytesMapBitmap>());
      expect(
        (podcastPin as BytesMapBitmap).byteData,
        isNot(equals(musicPin.byteData)),
      );

      expect(coverArtPin, isA<BytesMapBitmap>());
      expect(fetchCount, equals(1));

      final livePin = await service.buildLivePin(commentCount: 14);
      expect(livePin, isA<BytesMapBitmap>());
      expect((livePin as BytesMapBitmap).width, equals(50.0));
      expect(livePin.height, equals(60.0));
      expect(livePin.byteData.sublist(0, 4), <int>[0x89, 0x50, 0x4E, 0x47]);
    });
  });

  group('First-Launch Interest Onboarding & Top Live Pins Drawer', () {
    testWidgets('auto-opens InterestOnboardingSheet on first launch, curates MapController layers, and does not re-open once saved',
        (WidgetTester tester) async {
      final storage = _InMemoryInterestStorage(
        stored: MapInterestPreferences.allEnabled(hasCompletedOnboarding: false),
      );
      final container = ProviderContainer(
        overrides: <Override>[
          locationGatewayProvider.overrideWithValue(
            _ConfigurableLocationGateway(currentFix: UserLocationFix.atlantaDefault),
          ),
          interestStorageProvider.overrideWithValue(storage),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const CrimeMapScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pumpAndSettle();

      // Sheet opens automatically on first launch.
      expect(find.byKey(const Key('interest_onboarding_sheet')), findsOneWidget);
      expect(
        find.text('Curate Your Map — Pick Your Interests'),
        findsOneWidget,
      );

      // Unselect Civic Camera Radar and Historical Neighborhood Context.
      await tester.tap(find.byKey(const Key('interest_card_cameraRadar')));
      await tester.pump();
      final sheetScroll = find.descendant(
        of: find.byKey(const Key('interest_onboarding_sheet')),
        matching: find.byType(Scrollable),
      );
      final histCard =
          find.byKey(const Key('interest_card_historicalNeighborhoods'));
      await tester.scrollUntilVisible(
        histCard,
        120,
        scrollable: sheetScroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(histCard);
      await tester.pump();

      // Save selections.
      await tester.tap(find.byKey(const Key('interest_onboarding_save_button')));
      await tester.pumpAndSettle();

      // Sheet closes, MapController reflects curated layers, and storage persisted.
      expect(find.byKey(const Key('interest_onboarding_sheet')), findsNothing);
      expect(storage.saveCount, equals(1));
      expect(storage.stored?.hasCompletedOnboarding, isTrue);

      final viewport = container.read(mapControllerProvider);
      expect(viewport.showIncidentsLayer, isTrue);
      expect(viewport.showCamerasLayer, isFalse);
      expect(viewport.showMemorialsLayer, isTrue);
      expect(viewport.showCreatorPinsLayer, isTrue);
      expect(viewport.showLivePinsLayer, isTrue);
      expect(viewport.showTerritoriesLayer, isFalse);

      // Re-opening via "Customize My Map" in the navigation drawer works anytime!
      await tester.tap(find.byKey(const Key('map_nav_menu_button')));
      await tester.pumpAndSettle();

      final drawerScroll = find.descendant(
        of: find.byKey(const Key('crime_maps_nav_drawer')),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('nav_drawer_item_customize_map')),
        120,
        scrollable: drawerScroll,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('nav_drawer_item_customize_map')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('interest_onboarding_sheet')), findsOneWidget);

      // Allow any 1.2s camera radar audio-duck timer from simulated GPS fix to finish.
      await tester.pump(const Duration(seconds: 2));
    });

    test('CrimeMapsNavDrawer places Live Pins at #1 top spot right above Live Crime Map', () {
      expect(CrimeMapsNavDrawer.destinations.length, greaterThanOrEqualTo(7));
      final first = CrimeMapsNavDrawer.destinations[0];
      final second = CrimeMapsNavDrawer.destinations[1];

      expect(first.route, equals('/live-pins'));
      expect(first.label, equals('Live Pins'));
      expect(first.subtitle, equals('Real-time shared pins & threads'));
      expect(first.isLive, isTrue);

      expect(second.route, equals('/map'));
      expect(second.label, equals('Live Crime Map'));
    });

    test('Seed tracks map cleanly onto Creator Pins without throwing', () {
      final tracks = SeedData.buildSeedTracks();
      expect(tracks, isNotEmpty);
      for (final track in tracks) {
        final placed = CreatorPinPlacement.placeTrack(track);
        expect(placed.latitude.isFinite, isTrue);
        expect(placed.longitude.isFinite, isTrue);
      }
    });
  });
}
