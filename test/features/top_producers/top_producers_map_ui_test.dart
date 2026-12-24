import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:crime_maps/core/config/app_env.dart';
import 'package:crime_maps/core/config/compliance_constants.dart';
import 'package:crime_maps/core/geo/location_service.dart';
import 'package:crime_maps/core/mock/seed_data.dart';
import 'package:crime_maps/core/theme/app_theme.dart';
import 'package:crime_maps/features/community/data/firestore_community_repository.dart';
import 'package:crime_maps/features/community/domain/community_models.dart';
import 'package:crime_maps/features/community/presentation/community_controller.dart';
import 'package:crime_maps/features/culture_spots/domain/culture_spot_model.dart';
import 'package:crime_maps/features/geo_radio/domain/track_model.dart';
import 'package:crime_maps/features/incidents/domain/incident_model.dart';
import 'package:crime_maps/features/incidents/domain/incident_repository.dart';
import 'package:crime_maps/features/incidents/presentation/incident_providers.dart';
import 'package:crime_maps/features/map/domain/decluttered_pin_feed.dart';
import 'package:crime_maps/features/map/domain/hero_pin_layout.dart';
import 'package:crime_maps/features/map/domain/map_interest.dart';
import 'package:crime_maps/features/map/presentation/crime_map_screen.dart';
import 'package:crime_maps/features/map/presentation/interest_preferences_controller.dart';
import 'package:crime_maps/features/map/presentation/map_controller.dart';
import 'package:crime_maps/features/map/presentation/map_marker_icon_service.dart';
import 'package:crime_maps/features/map/presentation/widgets/scope_toggle_bar.dart';
import 'package:crime_maps/features/map/presentation/widgets/vertical_pin_feed_sheet.dart';
import 'package:crime_maps/features/memorials/domain/memorial_model.dart';
import 'package:crime_maps/features/roots_streams/data/curated_roots_catalog.dart';
import 'package:crime_maps/features/top_djs/data/curated_top_djs_repository.dart';
import 'package:crime_maps/features/top_producers/data/curated_top_producers_repository.dart';
import 'package:crime_maps/features/top_producers/domain/hiphop_producer_model.dart';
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
  Stream<UserLocationFix> watchLocation() =>
      const Stream<UserLocationFix>.empty();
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
    return _all
        .where((Incident i) => citySlug == null || i.citySlug == citySlug)
        .toList(growable: false);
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

void _configureTallSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1290, 2796);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

double _scaledDist(HeroPinPlacement a, HeroPinPlacement b) {
  final avgLat = (a.displayLat + b.displayLat) * 0.5;
  final cosLat = math.max(0.25, math.cos(avgLat * math.pi / 180.0).abs());
  final dLat = a.displayLat - b.displayLat;
  final dLng = (a.displayLng - b.displayLng) * cosLat;
  return math.sqrt(dLat * dLat + dLng * dLng);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Proxy Parity & Official 10-City Compliance Data Sources', () {
    test(
      'AppEnv allows memphismostwanted.org and ComplianceConstants includes all new official portals without duplicates',
      () {
        expect(
          AppEnv.isProxyableMugshotUrl(
            'https://www.memphismostwanted.org/wp-content/uploads/2026/05/mug.jpg',
          ),
          isTrue,
        );
        expect(
          AppEnv.isProxyableMugshotUrl(
            'https://memphismostwanted.org/wp-content/uploads/2026/05/mug.jpg',
          ),
          isTrue,
        );

        final urls = ComplianceConstants.officialDataSources
            .map((OfficialDataSource s) => s.url)
            .toList(growable: false);
        expect(urls.toSet().length, equals(urls.length));
        expect(
          urls,
          containsAll(<String>[
            'https://data.cityofnewyork.us/',
            'https://data.lacity.org/',
            'https://www.opendataphilly.org/',
            'https://opendata.atlantapd.org/',
            'https://www.houstontx.gov/police/cs/index-2.htm',
            'https://www.memphismostwanted.org/',
          ]),
        );
      },
    );
  });

  group('Pure-Dart Top 20 Producers Feed & 8-Slot Hero Layout', () {
    test(
      'buildDeclutteredHeroBundle populates HeroPinCategory.topProducers in #1..#20 order on HipHop tab and strictly excludes on Crime tab',
      () {
        final atlProducers =
            CuratedTopProducersRepository.getTop20ForCity('atlanta');
        expect(atlProducers.length, 20);
        final shuffled = atlProducers.reversed.toList(growable: false);

        expect(HeroPinCategory.topProducers.label, 'Top 20 Producers');
        expect(HeroPinCategory.topProducers.accentHex, '#F59E0B');
        expect(HeroPinCategory.topProducers.accentArgb, 0xFFF59E0B);
        expect(HeroPinCategory.topProducers.secondaryArgb, 0xFFFB923C);
        expect(HeroPinCategory.topProducers.heroMarkerId, 'hero_top_producers');
        expect(
          HeroPinCategory.topProducers.exclusiveMode,
          MapCategoryMode.hipHop,
        );
        expect(
          HeroPinCategory.topProducers.isAllowedIn(MapCategoryMode.hipHop),
          isTrue,
        );
        expect(
          HeroPinCategory.topProducers.isAllowedIn(MapCategoryMode.crime),
          isFalse,
        );

        // HeroScope.includesProducer across city, state, and area scopes.
        const atlScope = HeroScope(
          scope: MapScope.city,
          activeCitySlug: 'atlanta',
          activeStateCode: 'GA',
          centerLat: 33.7842,
          centerLng: -84.3834,
        );
        final nycProducer =
            CuratedTopProducersRepository.getTop20ForCity('new_york').first;
        expect(atlScope.includesProducer(atlProducers.first), isTrue);
        expect(atlScope.includesProducer(nycProducer), isFalse);

        const stateScope = HeroScope(
          scope: MapScope.state,
          activeCitySlug: 'atlanta',
          activeStateCode: 'GA',
          centerLat: 33.7842,
          centerLng: -84.3834,
        );
        expect(stateScope.includesProducer(atlProducers.first), isTrue);
        expect(stateScope.includesProducer(nycProducer), isFalse);

        final hipHopBundle = buildDeclutteredHeroBundle(
          topProducers: shuffled,
          categoryMode: MapCategoryMode.hipHop,
        );
        final prodStack = hipHopBundle.stackFor(HeroPinCategory.topProducers);
        expect(prodStack.totalCount, 20);
        expect(prodStack.stackBadgeLabel, '20');
        expect(prodStack.hero, isA<ProducerFeedItem>());

        final items =
            prodStack.items.cast<ProducerFeedItem>().toList(growable: false);
        expect(
          items.map((ProducerFeedItem e) => e.rank).toList(),
          List<int>.generate(20, (int i) => i + 1),
        );

        final first = items.first;
        expect(first.id, atlProducers.first.id);
        expect(first.title, 'Metro Boomin');
        expect(first.subtitle, contains('#1 • Midtown'));
        expect(first.latitude, closeTo(atlProducers.first.latitude, 1e-6));
        expect(first.longitude, closeTo(atlProducers.first.longitude, 1e-6));
        expect(first.cityName, 'Atlanta');
        expect(first.stateCode, 'GA');
        expect(first.category, HeroPinCategory.topProducers);
        for (var i = 0; i < items.length - 1; i++) {
          expect(items[i].sortEpochMs, greaterThan(items[i + 1].sortEpochMs));
        }

        // STRICT ZERO-BLEED: Crime tab MUST exclude HeroPinCategory.topProducers (0 items)
        // even if caller passes topProducers and enables topProducers explicitly.
        final crimeBundle = buildDeclutteredHeroBundle(
          topProducers: atlProducers,
          categoryMode: MapCategoryMode.crime,
          enabledCategories: const <HeroPinCategory>{
            HeroPinCategory.liveCrime,
            HeroPinCategory.livePins,
            HeroPinCategory.topProducers,
          },
        );
        expect(
          crimeBundle.stackFor(HeroPinCategory.topProducers).isEmpty,
          isTrue,
        );
        expect(crimeBundle.stackFor(HeroPinCategory.topProducers).totalCount, 0);
        expect(
          crimeBundle.visibleStacks.any(
            (HeroPinStack s) => s.category == HeroPinCategory.topProducers,
          ),
          isFalse,
        );
      },
    );

    test(
      'hero_pin_layout assigns HeroPinCategory.topProducers to NW (135°) with zero collision across all 8 categories',
      () {
        const lat = 33.7756;
        const lng = -84.3963;
        final t0 = DateTime.utc(2026, 12, 24);
        final producer = CuratedTopProducersRepository.getTop20ForCity(
          'atlanta',
        ).first.copyWith(latitude: lat, longitude: lng);
        final dj = CuratedTopDjsRepository.getTop20ForCity(
          'atlanta',
        ).first.copyWith(latitude: lat, longitude: lng);
        final legend = CuratedRootsCatalog
            .artistsByMbid[CuratedRootsCatalog.outkast]!
            .copyWith(originLat: lat, originLng: lng);
        const memorial = HipHopMemorial(
          id: 'mem-test',
          artistName: 'Test Legend',
          subtitle: 'Sub',
          dateLabel: '2022',
          citySlug: 'atlanta',
          cityName: 'Atlanta',
          stateCode: 'GA',
          region: MemorialRegion.south,
          landmarkName: 'Landmark',
          address: '100 Main St',
          latitude: lat,
          longitude: lng,
          summary: 'Summary',
          sourceCitation: 'Archive',
        );
        final spot = CultureSpot(
          id: 'spot-test',
          name: 'Test Studio',
          category: CultureSpotCategory.studio,
          citySlug: 'atlanta',
          cityName: 'Atlanta',
          stateCode: 'GA',
          neighborhood: 'Midtown',
          address: '200 Main St',
          latitude: lat,
          longitude: lng,
          description: 'Historic studio.',
          notableArtists: const <String>['OutKast'],
        );
        final track = TrackFeedItem(
          track: IndieTrack(
            id: 'trk-test',
            artistId: 'artist-1',
            artistName: 'Indie',
            title: 'Track',
            genre: 'Hip-Hop',
            audioUrl: 'https://example.com/a.mp3',
            coverArtUrl: '',
            durationSec: 120,
            citySlug: 'atlanta',
            cityName: 'Atlanta',
            stateCode: 'GA',
            zipCode: '30308',
            rightsWarranty: RightsWarranty(
              owns100Percent: true,
              signedName: 'Indie',
              signedAt: t0,
              version: '1.0',
            ),
          ),
          lat: lat,
          lng: lng,
          cityLabel: 'Atlanta, GA',
        );
        final incident = Incident(
          id: 'inc-test',
          title: 'Incident',
          category: IncidentCategory.violent,
          severity: IncidentSeverity.high,
          address: '100 Peachtree St',
          placeName: 'Midtown',
          placeType: 'street',
          geo: const GeoCoordinate(
            latitude: lat,
            longitude: lng,
            geohash: 'dn5bp',
          ),
          citySlug: 'atlanta',
          cityName: 'Atlanta',
          stateCode: 'GA',
          occurredAt: t0,
          sourceAgency: 'APD',
        );
        final livePin = LivePin(
          id: 'lp-test',
          targetType: LivePinTargetType.track,
          targetId: 'trk-test',
          title: 'Live Thread',
          subtitle: 'Atlanta',
          cityKey: 'atlanta',
          lat: lat,
          lng: lng,
          creatorUid: 'u1',
          creatorName: 'User',
          initialComment: 'Live',
          createdAt: t0,
          lastActivityAt: t0,
        );

        const minSep = 0.01;
        final placements = layoutHeroPins(
          <HeroFeedItem>[
            ProducerFeedItem(producer),
            DjFeedItem(dj),
            LegendFeedItem(legend),
            const MemorialFeedItem(memorial),
            CultureSpotFeedItem(spot),
            track,
            IncidentFeedItem(incident),
            LivePinFeedItem(livePin),
          ],
          minSeparationDegrees: minSep,
        );

        expect(placements.length, 8);
        final prodPlacement = placements.firstWhere(
          (HeroPinPlacement p) => p.category == HeroPinCategory.topProducers,
        );
        // NW (135°): north of centroid AND west of centroid.
        expect(prodPlacement.isDisplaced, isTrue);
        expect(prodPlacement.displayLat, greaterThan(lat));
        expect(prodPlacement.displayLng, lessThan(lng));

        // Zero overlap across all 8 Hero categories.
        for (var i = 0; i < placements.length; i++) {
          for (var j = i + 1; j < placements.length; j++) {
            expect(
              _scaledDist(placements[i], placements[j]),
              greaterThan(0.005),
              reason:
                  '${placements[i].category} and ${placements[j].category} must remain separated',
            );
          }
        }
      },
    );
  });

  group('MapController Mutual Exclusion & Mugshots Quick-Filter', () {
    test(
      'showTopProducersFocus is mutually exclusive with showTopDjsFocus, activeCultureSpotFilter, and Crime tab',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final notifier = container.read(mapControllerProvider.notifier);
        expect(
          container.read(mapControllerProvider).showTopProducersFocus,
          isFalse,
        );

        // 1. Activate Top 20 DJs first -> enabling Top 20 Producers clears Top 20 DJs!
        notifier.setTopDjsFocus(true);
        expect(container.read(mapControllerProvider).showTopDjsFocus, isTrue);

        notifier.setTopProducersFocus(true);
        var state = container.read(mapControllerProvider);
        expect(state.showTopProducersFocus, isTrue);
        expect(state.showTopDjsFocus, isFalse);
        expect(state.activeCultureSpotFilter, isNull);

        // 2. Enabling Top 20 DJs clears Top 20 Producers!
        notifier.setTopDjsFocus(true);
        state = container.read(mapControllerProvider);
        expect(state.showTopDjsFocus, isTrue);
        expect(state.showTopProducersFocus, isFalse);

        // 3. Re-enable Top 20 Producers, then pick CultureSpotCategory -> resets Top 20 Producers!
        notifier.toggleTopProducersFocus();
        expect(
          container.read(mapControllerProvider).showTopProducersFocus,
          isTrue,
        );

        notifier.setCultureSpotFilter(CultureSpotCategory.studio);
        state = container.read(mapControllerProvider);
        expect(state.showTopProducersFocus, isFalse);
        expect(state.showTopDjsFocus, isFalse);
        expect(state.activeCultureSpotFilter, CultureSpotCategory.studio);

        // 4. Enabling Top 20 Producers clears activeCultureSpotFilter!
        notifier.toggleTopProducersFocus();
        state = container.read(mapControllerProvider);
        expect(state.showTopProducersFocus, isTrue);
        expect(state.activeCultureSpotFilter, isNull);

        // 5. Switching to Crime tab resets showTopProducersFocus -> false!
        notifier.setCategoryMode(MapCategoryMode.crime);
        state = container.read(mapControllerProvider);
        expect(state.activeCategoryMode, MapCategoryMode.crime);
        expect(state.showTopProducersFocus, isFalse);

        // 6. Attempting to enable Top 20 Producers on Crime tab is strictly ignored.
        notifier.setTopProducersFocus(true);
        expect(
          container.read(mapControllerProvider).showTopProducersFocus,
          isFalse,
        );

        // 7. setOnlyWithMugshots toggles Crime tab mugshots filter cleanly.
        expect(container.read(mapControllerProvider).showMugshotsOnly, isFalse);
        notifier.setOnlyWithMugshots(true);
        expect(container.read(mapControllerProvider).showMugshotsOnly, isTrue);
        notifier.setOnlyWithMugshots(false);
        expect(container.read(mapControllerProvider).showMugshotsOnly, isFalse);
      },
    );
  });

  group('MapMarkerIconService Circular Producer Photo Pins', () {
    test(
      'buildProducerPhotoPin renders 58x68 / 58x84 PNG, caches decoded photos, and never poisons cache on transient error',
      () async {
        final sampleImageBytes = Uint8List.fromList(
          File('assets/memorials/kingvon.jpg').readAsBytesSync(),
        );
        var now = DateTime.utc(2026, 12, 24, 12, 0, 0);
        var attempts = 0;

        final service = MapMarkerIconService(
          retryCooldown: const Duration(seconds: 15),
          maxRetries: 3,
          clock: () => now,
          fetchBytes: (String url) async {
            attempts++;
            if (attempts == 1) return null;
            return sampleImageBytes;
          },
        );

        const producerId = 'prod-atl-01-metro-boomin';
        const url =
            'https://cdn-images.dzcdn.net/images/artist/metro/500x500.jpg';

        // Attempt 1 fails -> fallback monogram PNG rendered, NOT permanently cached!
        final fallbackPin = await service.buildProducerPhotoPin(
          producerId: producerId,
          photoUrl: url,
          producerInitials: 'MB',
          rank: 1,
        );
        expect(fallbackPin, isA<BytesMapBitmap>());
        expect((fallbackPin as BytesMapBitmap).width, 58.0);
        expect(fallbackPin.height, 68.0);
        expect(
          fallbackPin.byteData.sublist(0, 4),
          <int>[0x89, 0x50, 0x4E, 0x47],
        );
        expect(
          service.hasCachedProducerPhoto(producerId, photoUrl: url, rank: 1),
          isFalse,
        );

        // Past cooldown -> retries, decodes real photo, caches permanently.
        now = now.add(const Duration(seconds: 20));
        final realPin = await service.buildProducerPhotoPin(
          producerId: producerId,
          photoUrl: url,
          producerInitials: 'MB',
          rank: 1,
        );
        expect(attempts, 2);
        expect(
          service.hasCachedProducerPhoto(producerId, photoUrl: url, rank: 1),
          isTrue,
        );
        expect(
          (realPin as BytesMapBitmap).byteData,
          isNot(equals(fallbackPin.byteData)),
        );

        // Stacked Hero Producer Pin (`stackCount: 20`) adds +16px stack band and reuses fetched bytes!
        final heroStackPin = await service.buildProducerPhotoPin(
          producerId: producerId,
          photoUrl: url,
          producerInitials: 'MB',
          stackCount: 20,
        );
        expect(attempts, 2);
        expect((heroStackPin as BytesMapBitmap).width, 58.0);
        expect(heroStackPin.height, 84.0);
        expect(
          service.hasCachedProducerPhoto(
            producerId,
            photoUrl: url,
            stackCount: 20,
          ),
          isTrue,
        );
      },
    );
  });

  group('ScopeToggleBar Top 20 Producers Chip & Crime Quick-Filter Strip', () {
    testWidgets(
      'shows map_chip_top_producers ONLY on HipHop tab and crime_quick_filter_strip ONLY on Crime tab with 1-tap Mugshots Only toggle',
      (WidgetTester tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: Scaffold(body: ScopeToggleBar(liveMugshotCount: 18)),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final prodChip =
            find.byKey(const ValueKey<String>('map_chip_top_producers'));
        final crimeStrip =
            find.byKey(const ValueKey<String>('crime_quick_filter_strip'));
        final mugshotsOnlyChip =
            find.byKey(const ValueKey<String>('crime_chip_mugshots_only'));
        final crimeAllChip =
            find.byKey(const ValueKey<String>('crime_chip_all'));
        final liveSyncPill =
            find.byKey(const ValueKey<String>('crime_live_sync_pill'));

        // HipHop tab: Top 20 Producers visible, Crime strip STRICTLY hidden.
        expect(prodChip, findsOneWidget);
        expect(find.text('Top 20 Producers'), findsOneWidget);
        expect(crimeStrip, findsNothing);
        expect(mugshotsOnlyChip, findsNothing);

        // Tap Top 20 Producers -> activates showTopProducersFocus.
        await tester.tap(prodChip);
        await tester.pumpAndSettle();
        expect(
          container.read(mapControllerProvider).showTopProducersFocus,
          isTrue,
        );

        // Tap Top 20 DJs -> clears showTopProducersFocus cleanly!
        await tester.tap(find.byKey(const ValueKey<String>('map_chip_top_djs')));
        await tester.pumpAndSettle();
        expect(
          container.read(mapControllerProvider).showTopProducersFocus,
          isFalse,
        );
        expect(container.read(mapControllerProvider).showTopDjsFocus, isTrue);

        // Re-tap Top 20 Producers -> clears Top 20 DJs cleanly!
        await tester.tap(prodChip);
        await tester.pumpAndSettle();
        expect(
          container.read(mapControllerProvider).showTopProducersFocus,
          isTrue,
        );
        expect(container.read(mapControllerProvider).showTopDjsFocus, isFalse);

        // Switch to Crime tab -> map_chip_top_producers disappears & resets,
        // crime_quick_filter_strip + All Arrests & Crime + Mugshots Only + Live • 15m Sync appear!
        await tester.tap(find.byKey(const Key('map_tab_crime')));
        await tester.pumpAndSettle();
        expect(prodChip, findsNothing);
        expect(
          container.read(mapControllerProvider).showTopProducersFocus,
          isFalse,
        );
        expect(crimeStrip, findsOneWidget);
        expect(crimeAllChip, findsOneWidget);
        expect(mugshotsOnlyChip, findsOneWidget);
        expect(liveSyncPill, findsOneWidget);
        expect(find.text('All Arrests & Crime'), findsOneWidget);
        expect(find.text('Mugshots Only'), findsOneWidget);
        expect(find.text('Live • 15m Sync'), findsOneWidget);
        expect(find.text('18'), findsOneWidget);

        // 1-tap Mugshots Only toggles showMugshotsOnly on & off!
        expect(container.read(mapControllerProvider).showMugshotsOnly, isFalse);
        await tester.tap(mugshotsOnlyChip);
        await tester.pumpAndSettle();
        expect(container.read(mapControllerProvider).showMugshotsOnly, isTrue);

        await tester.tap(mugshotsOnlyChip);
        await tester.pumpAndSettle();
        expect(container.read(mapControllerProvider).showMugshotsOnly, isFalse);

        // Turn Mugshots Only back on, then tap "All Arrests & Crime" -> resets to false!
        await tester.tap(mugshotsOnlyChip);
        await tester.pumpAndSettle();
        expect(container.read(mapControllerProvider).showMugshotsOnly, isTrue);

        await tester.tap(crimeAllChip);
        await tester.pumpAndSettle();
        expect(container.read(mapControllerProvider).showMugshotsOnly, isFalse);

        // Switch back to HipHop tab -> Crime strip disappears, Top 20 Producers returns!
        await tester.tap(find.byKey(const Key('map_tab_hiphop')));
        await tester.pumpAndSettle();
        expect(crimeStrip, findsNothing);
        expect(prodChip, findsOneWidget);
      },
    );
  });

  group('CrimeMapScreen Top 20 Producers & Crime Mugshots Rendering', () {
    testWidgets(
      'renders hero_top_producers on HipHop city view, expands to 20 producer pins on chip tap, has 0 producer pins on Crime tab, and expands mugshots on Mugshots Only',
      (WidgetTester tester) async {
        final now = DateTime.utc(2026, 12, 24, 15, 0);
        final seedIncidents = <Incident>[
          ...SeedData.buildSeedIncidents(),
          Incident(
            id: 'inc-atl-mug-01',
            title: 'Verified Booking Record — Fulton County',
            category: IncidentCategory.violent,
            severity: IncidentSeverity.high,
            address: '901 Rice St NW, Atlanta, GA 30318',
            placeName: 'Fulton County Detention Center',
            placeType: 'civic',
            geo: const GeoCoordinate(
              latitude: 33.7795,
              longitude: -84.4172,
              geohash: 'dn5bp',
            ),
            citySlug: 'atlanta',
            cityName: 'Atlanta',
            stateCode: 'GA',
            occurredAt: now,
            sourceAgency: 'Fulton County Sheriff',
            allegedOffender: AllegedOffender(
              name: 'Verified Booking Subject',
              bookingPhotoUrl:
                  'https://www.fbi.gov/wanted/topten/sample/mugshot.jpg',
              charges: const <String>['Public Arrest Record'],
              bookingDate: now,
              sourceAgency: 'FBI Atlanta Field Office',
              disclaimer: ComplianceConstants.presumedInnocentDisclaimer,
              expiresAt: now.add(const Duration(days: 45)),
            ),
          ),
        ];
        final container = ProviderContainer(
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
              (Ref ref) => Stream<List<LivePin>>.value(const <LivePin>[]),
            ),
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
        await tester.pump(const Duration(milliseconds: 250));

        // 1. Default HipHop City view: single crisp hero_top_producers stack pin.
        var googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
        var markerIds =
            googleMap.markers.map((Marker m) => m.markerId.value).toSet();
        expect(markerIds, contains('hero_top_producers'));
        expect(
          markerIds.any((String id) => id.startsWith('producer_')),
          isFalse,
        );

        // 2. Tap Top 20 Producers chip -> renders all 20 ranked Atlanta Producers cleanly!
        await tester.tap(
          find.byKey(const ValueKey<String>('map_chip_top_producers')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
        markerIds =
            googleMap.markers.map((Marker m) => m.markerId.value).toSet();
        final producerMarkerIds =
            markerIds.where((String id) => id.startsWith('producer_')).toList();
        expect(producerMarkerIds.length, 20);
        expect(markerIds, contains('producer_prod-atl-01-metro-boomin'));
        expect(
          markerIds.any((String id) => id.startsWith('rapper_')),
          isFalse,
        );
        expect(markerIds.any((String id) => id.startsWith('dj_')), isFalse);

        // 3. Switch to Crime tab -> ZERO Producer markers, ZERO hero_top_producers, ZERO HipHop chips!
        await tester.tap(find.byKey(const Key('map_tab_crime')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
        markerIds =
            googleMap.markers.map((Marker m) => m.markerId.value).toSet();
        expect(markerIds, isNot(contains('hero_top_producers')));
        expect(
          markerIds.any((String id) => id.startsWith('producer_')),
          isFalse,
        );
        expect(
          find.byKey(const ValueKey<String>('map_chip_top_producers')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey<String>('crime_quick_filter_strip')),
          findsOneWidget,
        );

        // 4. Tap "Mugshots Only" quick chip -> expands circular mugshot photo pins on Crime tab!
        await tester.tap(
          find.byKey(const ValueKey<String>('crime_chip_mugshots_only')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
        markerIds =
            googleMap.markers.map((Marker m) => m.markerId.value).toSet();
        expect(markerIds, contains('mugshot_inc-atl-mug-01'));
        expect(
          markerIds.any((String id) => id.startsWith('producer_')),
          isFalse,
        );
      },
    );
  });

  group('VerticalPinFeedSheet _ProducerDetailCard & Crime Card Polish', () {
    testWidgets(
      'renders #1 Producer card with Family Tree bridge, Debate Top 20 Producers share flow, Claim Your Glowing Pin CTA, and Exact Location focus',
      (WidgetTester tester) async {
        _configureTallSurface(tester);

        String? copiedClipboardText;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (MethodCall call) async {
            if (call.method == 'Clipboard.setData') {
              final args = call.arguments as Map<Object?, Object?>?;
              copiedClipboardText = args?['text'] as String?;
            }
            return null;
          },
        );
        addTearDown(() {
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          );
        });

        final atlProducers =
            CuratedTopProducersRepository.getTop20ForCity('atlanta');
        final items =
            atlProducers.map(ProducerFeedItem.new).toList(growable: false);

        String? openedRootsMbid;
        HipHopProducer? claimedProducer;
        ExactLocationFocus? focusedLocation;

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: Scaffold(
                body: Builder(
                  builder: (BuildContext context) {
                    return ElevatedButton(
                      key: const Key('open_producer_feed'),
                      onPressed: () {
                        unawaited(
                          VerticalPinFeedSheet.show(
                            context,
                            category: HeroPinCategory.topProducers,
                            items: items,
                            scopeLabel: 'ATLANTA',
                            onOpenRootsArtist: (String mbid) {
                              openedRootsMbid = mbid;
                            },
                            onClaimProducerSpot: (HipHopProducer producer) {
                              claimedProducer = producer;
                            },
                            onGoToExactLocation: (ExactLocationFocus focus) {
                              focusedLocation = focus;
                            },
                          ),
                        );
                      },
                      child: const Text('Open Producers'),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.byKey(const Key('open_producer_feed')));
        await tester.pumpAndSettle();

        // Verify #1 Producer card content, badges, signature beats, affiliations, bio, and all CTAs.
        expect(
          find.textContaining('TOP 20 PRODUCERS • 1 of 20 • #1'),
          findsOneWidget,
        );
        expect(find.text('#1 in Atlanta'), findsOneWidget);
        expect(find.text('#1 Metro Boomin'), findsOneWidget);
        expect(find.text('Trap & 808 Architect'), findsOneWidget);
        expect(find.textContaining('Midtown'), findsWidgets);
        expect(find.text('2010s–Present'), findsOneWidget);
        expect(find.text('Mask Off'), findsOneWidget);
        expect(find.text('Boominati Worldwide'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('producer-family-tree-btn')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('debate-top20-producer-share-btn')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('claim-producer-pin-btn')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('feed_exact_location_button')),
          findsOneWidget,
        );

        // Tap "Debate Top 20 Producers" -> opens Debate Share Sheet with exact debate-producers-atlanta URL!
        final debateBtn = find.byKey(
          const ValueKey<String>('debate-top20-producer-share-btn'),
        );
        await tester.ensureVisible(debateBtn);
        await tester.tap(debateBtn);
        await tester.pumpAndSettle();

        expect(
          find.byKey(
            const ValueKey<String>('debate-top20-producer-share-sheet'),
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('debate-producer-share-sms-btn')),
          findsOneWidget,
        );
        expect(
          find.byKey(
            const ValueKey<String>('debate-producer-share-whatsapp-btn'),
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(
            const ValueKey<String>('debate-producer-share-telegram-btn'),
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('debate-producer-share-open-btn')),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const ValueKey<String>('debate-producer-share-copy-btn')),
        );
        await tester.pumpAndSettle();
        expect(
          copiedClipboardText,
          contains(
            'https://crimemaps-515702.web.app/d/hiphop-maps/debate-producers-atlanta',
          ),
        );

        // Allow copy confirmation SnackBar to dismiss before tapping next controls.
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        // Tap rail Next -> advances to #2 Organized Noize, then tap Exact Location on Map.
        await tester.tap(find.byKey(const Key('feed_rail_next')));
        await tester.pumpAndSettle();
        expect(find.text('#2 in Atlanta'), findsOneWidget);
        expect(find.text('#2 Organized Noize'), findsOneWidget);

        await tester.tap(find.byKey(const Key('feed_exact_location_button')));
        await tester.pumpAndSettle();
        expect(focusedLocation, isNotNull);
        expect(focusedLocation!.category, HeroPinCategory.topProducers);
        expect(focusedLocation!.itemId, atlProducers[1].id);
        expect(focusedLocation!.initialFeedIndex, 1);

        // Re-open feed and verify "Explore HipHop Family Tree →" calls onOpenRootsArtist with relatedArtistMbids.first.
        await tester.tap(find.byKey(const Key('open_producer_feed')));
        await tester.pumpAndSettle();
        final familyTreeBtn = find.byKey(
          const ValueKey<String>('producer-family-tree-btn'),
        );
        await tester.ensureVisible(familyTreeBtn);
        await tester.tap(familyTreeBtn);
        await tester.pumpAndSettle();
        expect(openedRootsMbid, equals(atlProducers.first.relatedArtistMbids.first));

        // Re-open feed and verify "Producer in This City? Claim Your Glowing Pin →" callback.
        await tester.tap(find.byKey(const Key('open_producer_feed')));
        await tester.pumpAndSettle();
        final claimBtn = find.byKey(
          const ValueKey<String>('claim-producer-pin-btn'),
        );
        await tester.ensureVisible(claimBtn);
        await tester.tap(claimBtn);
        await tester.pumpAndSettle();
        expect(claimedProducer, isNotNull);
        expect(claimedProducer!.id, atlProducers.first.id);
      },
    );

    testWidgets(
      'Crime tab _IncidentDetailCard surfaces official agency badge and Live • 15m Sync alongside Presumed Innocent and 100% Free Removal',
      (WidgetTester tester) async {
        _configureTallSurface(tester);

        final communityRepo = FirestoreCommunityRepository(
          liveModeOverride: () => false,
          enableLocalHiveStorage: false,
        );
        addTearDown(communityRepo.dispose);

        final now = DateTime.utc(2026, 12, 24, 15, 0);
        final incident = Incident(
          id: 'inc-mem-warrant-01',
          title: 'Active Warrant — Shelby County',
          category: IncidentCategory.violent,
          severity: IncidentSeverity.high,
          address: '201 Poplar Ave',
          placeName: 'Downtown Memphis',
          placeType: 'civic',
          geo: const GeoCoordinate(
            latitude: 35.1501,
            longitude: -90.0504,
            geohash: 'dn11c',
          ),
          citySlug: 'memphis',
          cityName: 'Memphis',
          stateCode: 'TN',
          occurredAt: now,
          sourceAgency: 'Memphis PD',
          allegedOffender: AllegedOffender(
            name: 'Public Record Subject',
            bookingPhotoUrl:
                'https://www.memphismostwanted.org/wp-content/uploads/2026/05/warrant.jpg',
            charges: const <String>['Public Warrant Record'],
            bookingDate: now,
            sourceAgency: 'CrimeStoppers Memphis & Shelby County',
            disclaimer: ComplianceConstants.presumedInnocentDisclaimer,
            expiresAt: now.add(const Duration(days: 45)),
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              communityRepositoryProvider.overrideWithValue(communityRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: VerticalPinFeedSheet(
                category: HeroPinCategory.liveCrime,
                items: <HeroFeedItem>[IncidentFeedItem(incident)],
                scopeLabel: 'MEMPHIS',
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(
          find.byKey(const ValueKey<String>('crime-card-agency-freshness-bar')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('crime-card-agency-badge')),
          findsOneWidget,
        );
        expect(
          find.text('CrimeStoppers Memphis & Shelby County'),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('crime-card-live-sync-badge')),
          findsOneWidget,
        );
        expect(find.text('Live • 15m Sync'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('crime-card-mugshot-badge')),
          findsOneWidget,
        );
        expect(find.text('Mugshot Verified'), findsOneWidget);

        // Scroll inside page 0 to confirm Presumed Innocent & 100% Free Removal remain intact.
        final scrollable0 = find.descendant(
          of: find.byKey(const Key('vertical_pin_feed_page_0')),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          find.text(ComplianceConstants.presumedInnocentDisclaimer),
          250,
          scrollable: scrollable0.first,
        );
        expect(
          find.text(ComplianceConstants.presumedInnocentDisclaimer),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(
          find.text('Request Record Removal / Expungement'),
          250,
          scrollable: scrollable0.first,
        );
        expect(
          find.text('Request Record Removal / Expungement'),
          findsOneWidget,
        );
        expect(find.textContaining('100% Free'), findsOneWidget);
      },
    );
  });
}
