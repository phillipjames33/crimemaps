import 'dart:io';

import 'package:crime_maps/core/geo/location_service.dart';
import 'package:crime_maps/core/mock/seed_data.dart';
import 'package:crime_maps/core/theme/app_theme.dart';
import 'package:crime_maps/features/camera_radar/domain/camera_model.dart';
import 'package:crime_maps/features/community/domain/community_models.dart';
import 'package:crime_maps/features/community/presentation/community_controller.dart';
import 'package:crime_maps/features/incidents/domain/incident_model.dart';
import 'package:crime_maps/features/incidents/domain/incident_repository.dart';
import 'package:crime_maps/features/incidents/presentation/incident_providers.dart';
import 'package:crime_maps/features/map/domain/decluttered_pin_feed.dart';
import 'package:crime_maps/features/map/domain/map_interest.dart';
import 'package:crime_maps/features/map/presentation/crime_map_screen.dart';
import 'package:crime_maps/features/map/presentation/interest_preferences_controller.dart';
import 'package:crime_maps/features/map/presentation/map_controller.dart';
import 'package:crime_maps/features/map/presentation/map_marker_icon_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class _FixedLocationGateway implements LocationGateway {
  _FixedLocationGateway(this.fix);

  final UserLocationFix fix;

  @override
  Future<UserLocationFix> getCurrentLocation() async => fix;

  @override
  Stream<UserLocationFix> watchLocation() => const Stream<UserLocationFix>.empty();
}

class _OnboardedInterestStorage implements InterestStorage {
  @override
  Future<MapInterestPreferences?> load() async =>
      MapInterestPreferences.allEnabled(hasCompletedOnboarding: true);

  @override
  Future<void> save(MapInterestPreferences preferences) async {}
}

class _SeededIncidentRepository implements IncidentRepository {
  _SeededIncidentRepository(this._all);

  final List<Incident> _all;

  @override
  Future<List<Incident>> fetchIncidentsByScope({
    required MapScope scope,
    required double centerLat,
    required double centerLng,
    String? citySlug,
    String? stateCode,
    int limit = 150,
  }) async {
    switch (scope) {
      case MapScope.city:
        return _all
            .where((Incident i) => i.citySlug == citySlug)
            .toList(growable: false);
      case MapScope.state:
        return _all
            .where((Incident i) => i.stateCode == stateCode)
            .toList(growable: false);
      case MapScope.area:
        return _all
            .where((Incident i) => i.citySlug == citySlug)
            .toList(growable: false);
    }
  }

  @override
  Stream<List<Incident>> watchIncidentsInRadius({
    required double centerLat,
    required double centerLng,
    required double radiusKm,
    int limit = 100,
  }) =>
      Stream<List<Incident>>.value(_all);

  @override
  Future<Incident?> getIncidentById(String id) async {
    for (final item in _all) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<void> markOffenderRedacted(String incidentId) async {}
}

List<LivePin> _buildSampleLivePins() {
  return <LivePin>[
    LivePin(
      id: 'lp-atl-blocked',
      targetType: LivePinTargetType.incident,
      targetId: 'inc-atl-001',
      title: 'Blocked Author Thread',
      subtitle: 'Midtown Atlanta',
      cityKey: 'atlanta_ga',
      lat: 33.7757,
      lng: -84.3962,
      creatorUid: 'uid-blocked',
      creatorName: 'Blocked Poster',
      initialComment: 'Hidden when author is blocked',
      commentCount: 5,
      createdAt: DateTime.utc(2026, 12, 10, 15, 0),
      lastActivityAt: DateTime.utc(2026, 12, 10, 15, 30),
    ),
    LivePin(
      id: 'lp-atl-redacted',
      targetType: LivePinTargetType.incident,
      targetId: 'inc-atl-002',
      title: 'Redacted Thread',
      subtitle: 'Ponce City',
      cityKey: 'atlanta_ga',
      lat: 33.7726,
      lng: -84.3655,
      creatorUid: 'uid-clean-1',
      creatorName: 'Civic Reporter',
      initialComment: 'Removed record',
      commentCount: 2,
      isRedacted: true,
      createdAt: DateTime.utc(2026, 12, 10, 14, 0),
      lastActivityAt: DateTime.utc(2026, 12, 10, 14, 10),
    ),
    LivePin(
      id: 'lp-atl-newest',
      targetType: LivePinTargetType.incident,
      targetId: 'inc-atl-001',
      title: 'Peachtree Corridor Live Update',
      subtitle: 'Midtown Corner Market • Atlanta, GA',
      cityKey: 'atlanta_ga',
      lat: 33.7758,
      lng: -84.3961,
      creatorUid: 'uid-clean-1',
      creatorName: 'Midtown Watch',
      initialComment: 'Heavy patrol presence on Peachtree right now.',
      commentCount: 18,
      createdAt: DateTime.utc(2026, 12, 10, 12, 0),
      lastActivityAt: DateTime.utc(2026, 12, 10, 12, 45),
    ),
    LivePin(
      id: 'lp-atl-older',
      targetType: LivePinTargetType.track,
      targetId: 'trk-atl-003',
      title: 'BeltLine Late-Night Session',
      subtitle: 'Eastside Trail • Atlanta, GA',
      cityKey: 'atlanta_ga',
      lat: 33.7710,
      lng: -84.3640,
      creatorUid: 'uid-clean-2',
      creatorName: 'Zone 6 Sound',
      initialComment: 'Spinning the new Trap Soul upload live.',
      commentCount: 7,
      createdAt: DateTime.utc(2026, 12, 9, 20, 0),
      lastActivityAt: DateTime.utc(2026, 12, 10, 13, 0),
    ),
  ];
}

Set<Marker> _extractContentMarkers(GoogleMap map) {
  return map.markers
      .where(
        (Marker m) =>
            !m.markerId.value.startsWith('cam_') &&
            m.markerId.value != 'nav_destination',
      )
      .toSet();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MapMarkerIconService — Hero Pin Stack Count Badges', () {
    test(
        'renders byte-identical base pins when stackCount is null or 1, and adds +16px stack band for >= 2 and 99+ while preserving non-poisoning mugshot cache',
        () async {
      final sampleBytes = Uint8List.fromList(
        File('assets/memorials/kingvon.jpg').readAsBytesSync(),
      );
      var fetchCount = 0;
      var shouldFail = false;
      var now = DateTime.utc(2026, 12, 12, 12, 0);

      final service = MapMarkerIconService(
        clock: () => now,
        retryCooldown: const Duration(seconds: 15),
        fetchBytes: (String url) async {
          fetchCount += 1;
          if (shouldFail) return null;
          return sampleBytes;
        },
      );

      // 1. Mugshot pin: null vs 1 are identical 58x68; 47 & 140 ('99+') are 58x84 and reuse HTTP bytes (fetchCount == 1).
      const mugUrl = 'https://example.com/booking-hero.jpg';
      const crimson = Color(0xFFEF4444);

      final mugBase = await service.buildMugshotPin(
        incidentId: 'inc-1',
        photoUrl: mugUrl,
        ringColor: crimson,
      );
      final mugOne = await service.buildMugshotPin(
        incidentId: 'inc-1',
        photoUrl: mugUrl,
        ringColor: crimson,
        stackCount: 1,
      );
      final mug47 = await service.buildMugshotPin(
        incidentId: 'inc-1',
        photoUrl: mugUrl,
        ringColor: crimson,
        stackCount: 47,
      );
      final mug99Plus = await service.buildMugshotPin(
        incidentId: 'inc-1',
        photoUrl: mugUrl,
        ringColor: crimson,
        stackCount: 140,
      );
      final mug99PlusCached = await service.buildMugshotPin(
        incidentId: 'inc-2',
        photoUrl: mugUrl,
        ringColor: crimson,
        stackCount: 250,
      );

      expect(fetchCount, equals(1));
      expect(identical(mugBase, mugOne), isTrue);
      expect((mugBase as BytesMapBitmap).width, equals(58.0));
      expect(mugBase.height, equals(68.0));

      expect((mug47 as BytesMapBitmap).width, equals(58.0));
      expect(mug47.height, equals(84.0));
      expect((mug99Plus as BytesMapBitmap).height, equals(84.0));
      expect(mug47.byteData, isNot(equals(mug99Plus.byteData)));
      expect(identical(mug99Plus, mug99PlusCached), isTrue);
      expect(
        service.hasCachedMugshotPhoto(
          photoUrl: mugUrl,
          ringColor: crimson,
          stackCount: 47,
        ),
        isTrue,
      );

      // Non-poisoning check with stackCount >= 2 when transient fetch fails.
      shouldFail = true;
      const transientUrl = 'https://example.com/transient-hero.jpg';
      final fallbackHero = await service.buildMugshotPin(
        incidentId: 'inc-transient',
        photoUrl: transientUrl,
        ringColor: crimson,
        stackCount: 12,
      );
      expect((fallbackHero as BytesMapBitmap).height, equals(84.0));
      expect(
        service.hasCachedMugshotPhoto(
          photoUrl: transientUrl,
          ringColor: crimson,
          stackCount: 12,
        ),
        isFalse,
      );

      shouldFail = false;
      now = now.add(const Duration(seconds: 16));
      final recoveredHero = await service.buildMugshotPin(
        incidentId: 'inc-transient',
        photoUrl: transientUrl,
        ringColor: crimson,
        stackCount: 12,
      );
      expect(
        service.hasCachedMugshotPhoto(
          photoUrl: transientUrl,
          ringColor: crimson,
          stackCount: 12,
        ),
        isTrue,
      );
      expect(
        (recoveredHero as BytesMapBitmap).byteData,
        isNot(equals(fallbackHero.byteData)),
      );

      // 2. Incident badge, Memorial, Creator, and LivePin stack dimensions & caching.
      final badgeBase = await service.buildIncidentBadgePin(
        ringColor: crimson,
        glyph: Icons.warning_amber_rounded,
        hasBooking: true,
      );
      final badgeStack = await service.buildIncidentBadge(
        ringColor: crimson,
        glyph: Icons.warning_amber_rounded,
        hasBooking: true,
        stackCount: 19,
      );
      expect((badgeBase as BytesMapBitmap).height, equals(44.0));
      expect((badgeStack as BytesMapBitmap).height, equals(60.0));

      final memBase = await service.buildMemorialPin(
        memorialId: 'mem-takeoff',
        assetPath: null,
        ringColor: const Color(0xFFF59E0B),
        artistInitials: 'TK',
      );
      final memStack = await service.buildMemorialPin(
        memorialId: 'mem-takeoff',
        assetPath: null,
        ringColor: const Color(0xFFF59E0B),
        artistInitials: 'TK',
        stackCount: 69,
      );
      expect((memBase as BytesMapBitmap).height, equals(64.0));
      expect((memStack as BytesMapBitmap).height, equals(80.0));

      final creatorBase = await service.buildCreatorPin(
        trackId: 'trk-1',
        isPodcast: false,
      );
      final creatorStack = await service.buildCreatorPin(
        trackId: 'trk-1',
        isPodcast: false,
        stackCount: 8,
      );
      expect((creatorBase as BytesMapBitmap).height, equals(74.0));
      expect((creatorStack as BytesMapBitmap).height, equals(90.0));

      final liveBase = await service.buildLivePin(commentCount: 18);
      final liveStack = await service.buildLivePin(
        commentCount: 18,
        stackCount: 34,
      );
      expect((liveBase as BytesMapBitmap).height, equals(60.0));
      expect((liveStack as BytesMapBitmap).height, equals(76.0));
    });
  });

  group('CrimeMapScreen — Decluttered 5-Hero-Pin Map & Exact Location Focus', () {
    final seedIncidents = SeedData.buildSeedIncidents();
    final seedCameras = <PublicCamera>[
      PublicCamera(
        id: 'cam-atl-1',
        type: PublicCameraType.alprFlock,
        operatorName: 'Midtown Civic ALPR',
        latitude: 33.7768,
        longitude: -84.3955,
        geohash: 'djq5c',
        source: CameraSource.osmDeflock,
        citySlug: 'atlanta',
        stateCode: 'GA',
        updatedAt: DateTime.utc(2026, 12, 1),
      ),
    ];

    ProviderContainer buildTestContainer() {
      return ProviderContainer(
        overrides: <Override>[
          locationGatewayProvider.overrideWithValue(
            _FixedLocationGateway(UserLocationFix.atlantaDefault),
          ),
          interestStorageProvider.overrideWithValue(
            _OnboardedInterestStorage(),
          ),
          incidentRepositoryProvider.overrideWithValue(
            _SeededIncidentRepository(seedIncidents),
          ),
          livePinsStreamProvider.overrideWith(
            (Ref ref) => Stream<List<LivePin>>.value(_buildSampleLivePins()),
          ),
          blockedUserIdsProvider.overrideWith(
            (Ref ref) => Stream<Set<String>>.value(
              const <String>{'uid-blocked'},
            ),
          ),
        ],
      );
    }

    testWidgets(
        'renders at most 1 Hero Pin per category (<= 5 total) across City, Area, and State scopes with zero multi-pin clutter and respects layer/auto-fade gates',
        (WidgetTester tester) async {
      final container = buildTestContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: CrimeMapScreen(cameras: seedCameras),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      // 1. Default MapScope.city (Atlanta, GA): max 5 Hero Pins (1 per category) + 1 public camera.
      expect(container.read(mapControllerProvider).scope, equals(MapScope.city));
      var googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      var contentMarkers = _extractContentMarkers(googleMap);

      expect(contentMarkers.length, equals(5));
      expect(
        contentMarkers.map((Marker m) => m.markerId.value).toSet(),
        equals(<String>{
          'hero_live_crime',
          'hero_hip_hop_memorial',
          'hero_indie_stream',
          'hero_live_pins',
          'hero_city_legends',
        }),
      );
      // Public camera pin remains present during 30s intro reveal.
      expect(
        googleMap.markers.any((Marker m) => m.markerId.value == 'cam_cam-atl-1'),
        isTrue,
      );

      // Verify all 4 Hero Pins have mutually separated screen coordinates (>= 0.0025 deg).
      final heroPositions =
          contentMarkers.map((Marker m) => m.position).toList(growable: false);
      for (var i = 0; i < heroPositions.length; i++) {
        for (var j = i + 1; j < heroPositions.length; j++) {
          final dLat = (heroPositions[i].latitude - heroPositions[j].latitude).abs();
          final dLng = (heroPositions[i].longitude - heroPositions[j].longitude).abs();
          expect(dLat > 0.001 || dLng > 0.001, isTrue);
        }
      }

      // 2. Switch to MapScope.state (Georgia): still <= 5 Hero Pins (1 per category, zero cluster_* or multi-pin clutter!).
      container.read(mapControllerProvider.notifier).setScope(MapScope.state);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      contentMarkers = _extractContentMarkers(googleMap);
      expect(contentMarkers.length, lessThanOrEqualTo(5));
      expect(contentMarkers.length, equals(5));
      expect(
        contentMarkers.every((Marker m) => m.markerId.value.startsWith('hero_')),
        isTrue,
      );

      // 3. Switch to MapScope.area (5 mi): still <= 5 Hero Pins!
      container.read(mapControllerProvider.notifier).setScope(MapScope.area);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      contentMarkers = _extractContentMarkers(googleMap);
      expect(contentMarkers.length, lessThanOrEqualTo(5));
      expect(
        contentMarkers.every((Marker m) => m.markerId.value.startsWith('hero_')),
        isTrue,
      );

      // 4. Advance past 30s auto-fade: multi-pin public camera fades off cleanly,
      // while the single decluttered Hip-Hop Memorial Hero Pin stays visible
      // whenever showMemorialsLayer is enabled (and hides when layer toggled off).
      container.read(mapControllerProvider.notifier).setScope(MapScope.city);
      await tester.pump();
      await tester.pump(const Duration(seconds: 31));
      await tester.pump();

      googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      expect(
        googleMap.markers.any((Marker m) => m.markerId.value == 'cam_cam-atl-1'),
        isFalse,
      );
      contentMarkers = _extractContentMarkers(googleMap);
      expect(
        contentMarkers.map((Marker m) => m.markerId.value).toSet(),
        equals(<String>{
          'hero_live_crime',
          'hero_hip_hop_memorial',
          'hero_indie_stream',
          'hero_live_pins',
          'hero_city_legends',
        }),
      );

      // 5. Switch to Oklahoma City (a metro with 0 local OKC memorials):
      // Hip-Hop Memorial Hero Pin MUST still render via coast-to-coast fallback
      // anchored inside the active OKC viewport!
      final okcPreset = MapController.cityPresets.firstWhere(
        (CityPreset c) => c.citySlug == 'oklahoma_city',
      );
      container.read(mapControllerProvider.notifier).selectCityPreset(okcPreset);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      contentMarkers = _extractContentMarkers(googleMap);
      final okcMemorialMarker = contentMarkers.firstWhere(
        (Marker m) => m.markerId.value == 'hero_hip_hop_memorial',
      );
      expect(
        (okcMemorialMarker.position.latitude - okcPreset.latitude).abs(),
        lessThan(0.1),
      );
      expect(
        (okcMemorialMarker.position.longitude - okcPreset.longitude).abs(),
        lessThan(0.1),
      );

      // Turning off showMemorialsLayer hides the Memorial Hero Pin cleanly.
      container.read(mapControllerProvider.notifier).toggleMemorialsLayer();
      await tester.pump();
      googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      contentMarkers = _extractContentMarkers(googleMap);
      expect(
        contentMarkers.any(
          (Marker m) => m.markerId.value == 'hero_hip_hop_memorial',
        ),
        isFalse,
      );
    });

    testWidgets(
        'tapping Hero Pin opens VerticalPinFeedSheet at #1 newest, swiping to #2 and tapping Exact Location on Map focuses exact lat/lng, reopens at #2, and resets to 5 Hero Pins',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1290, 2796);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final container = buildTestContainer();
      addTearDown(container.dispose);

      final atlantaSorted = sortIncidentsChronological(
        seedIncidents.where((Incident i) => i.citySlug == 'atlanta'),
      );
      expect(atlantaSorted.length, greaterThanOrEqualTo(2));
      final newestIncident = atlantaSorted[0];
      final secondIncident = atlantaSorted[1];

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: CrimeMapScreen(cameras: seedCameras),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      // 1. Tap the Live Crime Hero Pin on GoogleMap -> opens VerticalPinFeedSheet at index 0 (#1 newest).
      var googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      final liveCrimeHero = googleMap.markers.firstWhere(
        (Marker m) => m.markerId.value == 'hero_live_crime',
      );
      liveCrimeHero.onTap!();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('vertical_pin_feed')), findsOneWidget);
      expect(find.textContaining('1 of ${atlantaSorted.length}'), findsOneWidget);
      expect(find.text(newestIncident.title), findsWidgets);

      // 2. Advance vertically to chronological item #2 via TikTok rail Next button.
      await tester.tap(find.byKey(const Key('feed_rail_next')));
      await tester.pumpAndSettle();

      expect(find.textContaining('2 of ${atlantaSorted.length}'), findsOneWidget);
      expect(find.text(secondIncident.title), findsWidgets);

      // 3. Tap "Exact Location on Map" on item #2 -> feed pops and Focus Mode activates at item #2's exact coordinates.
      await tester.tap(find.byKey(const Key('feed_exact_location_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('vertical_pin_feed')), findsNothing);

      final focusedViewport = container.read(mapControllerProvider);
      expect(focusedViewport.exactLocationFocus, isNotNull);
      expect(
        focusedViewport.exactLocationFocus!.category,
        equals(HeroPinCategory.liveCrime),
      );
      expect(
        focusedViewport.exactLocationFocus!.itemId,
        equals(secondIncident.id),
      );
      expect(focusedViewport.exactLocationFocus!.initialFeedIndex, equals(1));
      expect(
        focusedViewport.centerLat,
        closeTo(secondIncident.geo.latitude, 1e-6),
      );
      expect(
        focusedViewport.centerLng,
        closeTo(secondIncident.geo.longitude, 1e-6),
      );
      expect(focusedViewport.zoom, equals(16.2));
      expect(focusedViewport.tilt, equals(40.0));
      expect(focusedViewport.carFollowMode, isFalse);

      // GoogleMap now hides all 4 hero_* markers, renders focus_exact_location + 2 halo circles, and shows Focus Banner.
      googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      final focusedMarkers = _extractContentMarkers(googleMap);
      expect(focusedMarkers.length, equals(1));
      final focusMarker = focusedMarkers.single;
      expect(focusMarker.markerId.value, equals('focus_exact_location'));
      expect(
        focusMarker.position.latitude,
        closeTo(secondIncident.geo.latitude, 1e-6),
      );
      expect(
        focusMarker.position.longitude,
        closeTo(secondIncident.geo.longitude, 1e-6),
      );
      expect(focusMarker.zIndexInt, equals(20));

      final circleIds =
          googleMap.circles.map((Circle c) => c.circleId.value).toSet();
      expect(
        circleIds,
        containsAll(<String>{'focus_halo_inner', 'focus_halo_outer'}),
      );

      expect(find.byKey(const Key('focus_location_banner')), findsOneWidget);
      expect(find.text(secondIncident.title), findsOneWidget);
      expect(find.byKey(const Key('focus_back_to_feed')), findsOneWidget);
      expect(find.byKey(const Key('focus_show_all_hero_pins')), findsOneWidget);
      expect(find.text('Show All 5 Hero Pins'), findsOneWidget);

      // 4. Tap "Back to Feed" -> VerticalPinFeedSheet reopens directly at item #2 (index 1)!
      await tester.tap(find.byKey(const Key('focus_back_to_feed')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('vertical_pin_feed')), findsOneWidget);
      expect(find.textContaining('2 of ${atlantaSorted.length}'), findsOneWidget);
      expect(find.text(secondIncident.title), findsWidgets);

      // Close feed via X button -> Focus Mode remains active on the map.
      await tester.tap(find.byKey(const Key('feed_close_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('focus_location_banner')), findsOneWidget);

      // 5. Tap "Show All 5 Hero Pins" -> exits Focus Mode without moving camera and restores all 5 Hero Pins!
      await tester.tap(find.byKey(const Key('focus_show_all_hero_pins')));
      await tester.pumpAndSettle();

      final restoredViewport = container.read(mapControllerProvider);
      expect(restoredViewport.exactLocationFocus, isNull);
      expect(
        restoredViewport.centerLat,
        closeTo(secondIncident.geo.latitude, 1e-6),
      );
      expect(
        restoredViewport.centerLng,
        closeTo(secondIncident.geo.longitude, 1e-6),
      );
      expect(find.byKey(const Key('focus_location_banner')), findsNothing);

      googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      final restoredMarkers = _extractContentMarkers(googleMap);
      expect(restoredMarkers.length, equals(5));
      expect(
        restoredMarkers.map((Marker m) => m.markerId.value).toSet(),
        equals(<String>{
          'hero_live_crime',
          'hero_hip_hop_memorial',
          'hero_indie_stream',
          'hero_live_pins',
          'hero_city_legends',
        }),
      );
    });

    testWidgets(
        'blocked user Live Pins are excluded from hero_live_pins stack and tapping hero_live_pins opens newest unblocked Live Pin',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1290, 2796);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final container = buildTestContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: CrimeMapScreen(cameras: seedCameras),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      final googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      final livePinsHero = googleMap.markers.firstWhere(
        (Marker m) => m.markerId.value == 'hero_live_pins',
      );
      livePinsHero.onTap!();
      await tester.pumpAndSettle();

      // Blocked ('lp-atl-blocked') and redacted ('lp-atl-redacted') are excluded -> 2 active pins, starting at 'Peachtree Corridor Live Update'.
      expect(find.byKey(const Key('vertical_pin_feed')), findsOneWidget);
      expect(find.textContaining('1 of 2'), findsOneWidget);
      expect(find.text('Peachtree Corridor Live Update'), findsWidgets);
      expect(find.text('Blocked Author Thread'), findsNothing);
    });
  });
}
