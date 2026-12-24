import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:crime_maps/core/geo/location_service.dart';
import 'package:crime_maps/core/theme/app_theme.dart';
import 'package:crime_maps/features/community/domain/community_models.dart';
import 'package:crime_maps/features/community/presentation/community_controller.dart';
import 'package:crime_maps/features/culture_spots/domain/culture_spot_model.dart';
import 'package:crime_maps/features/geo_radio/domain/track_model.dart';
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
import 'package:crime_maps/features/top_djs/domain/hiphop_dj_model.dart';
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

  group('Pure-Dart Top 20 DJs Feed & Hero Layout', () {
    test(
      'buildDeclutteredHeroBundle populates HeroPinCategory.topDjs in #1..#20 order on HipHop tab and strictly excludes on Crime tab',
      () {
        final atlDjs = CuratedTopDjsRepository.getTop20ForCity('atlanta');
        expect(atlDjs.length, 20);
        final shuffled = atlDjs.reversed.toList(growable: false);

        expect(HeroPinCategory.topDjs.label, 'Top 20 DJs');
        expect(HeroPinCategory.topDjs.accentHex, '#8B5CF6');
        expect(HeroPinCategory.topDjs.heroMarkerId, 'hero_top_djs');
        expect(HeroPinCategory.topDjs.exclusiveMode, MapCategoryMode.hipHop);
        expect(
          HeroPinCategory.topDjs.isAllowedIn(MapCategoryMode.hipHop),
          isTrue,
        );
        expect(
          HeroPinCategory.topDjs.isAllowedIn(MapCategoryMode.crime),
          isFalse,
        );

        final hipHopBundle = buildDeclutteredHeroBundle(
          topDjs: shuffled,
          categoryMode: MapCategoryMode.hipHop,
        );
        final djStack = hipHopBundle.stackFor(HeroPinCategory.topDjs);
        expect(djStack.totalCount, 20);
        expect(djStack.stackBadgeLabel, '20');
        expect(djStack.hero, isA<DjFeedItem>());

        final items = djStack.items.cast<DjFeedItem>().toList(growable: false);
        expect(
          items.map((DjFeedItem e) => e.rank).toList(),
          List<int>.generate(20, (int i) => i + 1),
        );

        final first = items.first;
        expect(first.id, atlDjs.first.id);
        expect(first.title, 'DJ Drama');
        expect(first.subtitle, contains('#1 • Midtown'));
        expect(first.latitude, closeTo(atlDjs.first.latitude, 1e-6));
        expect(first.longitude, closeTo(atlDjs.first.longitude, 1e-6));
        expect(first.cityName, 'Atlanta');
        expect(first.stateCode, 'GA');
        expect(first.category, HeroPinCategory.topDjs);
        for (var i = 0; i < items.length - 1; i++) {
          expect(items[i].sortEpochMs, greaterThan(items[i + 1].sortEpochMs));
        }

        // STRICT ZERO-BLEED: Crime tab MUST exclude HeroPinCategory.topDjs (0 items)
        // even if caller passes topDjs and enables topDjs explicitly.
        final crimeBundle = buildDeclutteredHeroBundle(
          topDjs: atlDjs,
          categoryMode: MapCategoryMode.crime,
          enabledCategories: const <HeroPinCategory>{
            HeroPinCategory.liveCrime,
            HeroPinCategory.livePins,
            HeroPinCategory.topDjs,
          },
        );
        expect(crimeBundle.stackFor(HeroPinCategory.topDjs).isEmpty, isTrue);
        expect(crimeBundle.stackFor(HeroPinCategory.topDjs).totalCount, 0);
        expect(
          crimeBundle.visibleStacks.any(
            (HeroPinStack s) => s.category == HeroPinCategory.topDjs,
          ),
          isFalse,
        );
      },
    );

    test(
      'hero_pin_layout assigns HeroPinCategory.topDjs to SW (225°) without colliding with other HipHop heroes',
      () {
        const lat = 33.7756;
        const lng = -84.3963;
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
              signedAt: DateTime.utc(2026, 12, 1),
              version: '1.0',
            ),
          ),
          lat: lat,
          lng: lng,
          cityLabel: 'Atlanta, GA',
        );

        const minSep = 0.01;
        final placements = layoutHeroPins(
          <HeroFeedItem>[
            DjFeedItem(dj),
            LegendFeedItem(legend),
            const MemorialFeedItem(memorial),
            CultureSpotFeedItem(spot),
            track,
          ],
          minSeparationDegrees: minSep,
        );

        expect(placements.length, 5);
        final djPlacement = placements.firstWhere(
          (HeroPinPlacement p) => p.category == HeroPinCategory.topDjs,
        );
        // SW (225°): south of centroid AND west of centroid.
        expect(djPlacement.isDisplaced, isTrue);
        expect(djPlacement.displayLat, lessThan(lat));
        expect(djPlacement.displayLng, lessThan(lng));

        // Zero overlap across all 5 HipHop hero pins (including SW vs S / SE / NE / E).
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

  group('MapController showTopDjsFocus mutual exclusion', () {
    test(
      'toggleTopDjsFocus toggles cleanly and auto-resets on CultureSpotCategory or Crime tab switch',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final notifier = container.read(mapControllerProvider.notifier);
        expect(container.read(mapControllerProvider).showTopDjsFocus, isFalse);

        // Activate a CultureSpot filter first, then toggle Top 20 DJs -> clears culture filter!
        notifier.setCultureSpotFilter(CultureSpotCategory.studio);
        expect(
          container.read(mapControllerProvider).activeCultureSpotFilter,
          CultureSpotCategory.studio,
        );

        notifier.toggleTopDjsFocus();
        var state = container.read(mapControllerProvider);
        expect(state.showTopDjsFocus, isTrue);
        expect(state.activeCultureSpotFilter, isNull);

        // Selecting a CultureSpotCategory automatically resets showTopDjsFocus -> false.
        notifier.setCultureSpotFilter(CultureSpotCategory.venueClub);
        state = container.read(mapControllerProvider);
        expect(state.showTopDjsFocus, isFalse);
        expect(state.activeCultureSpotFilter, CultureSpotCategory.venueClub);

        // Re-enable Top 20 DJs, then switch to Crime tab -> resets showTopDjsFocus -> false!
        notifier.setTopDjsFocus(true);
        expect(container.read(mapControllerProvider).showTopDjsFocus, isTrue);

        notifier.setCategoryMode(MapCategoryMode.crime);
        state = container.read(mapControllerProvider);
        expect(state.activeCategoryMode, MapCategoryMode.crime);
        expect(state.showTopDjsFocus, isFalse);

        // Attempting to enable Top 20 DJs while on Crime tab is strictly ignored.
        notifier.setTopDjsFocus(true);
        expect(container.read(mapControllerProvider).showTopDjsFocus, isFalse);

        // Switching back to HipHop allows toggling cleanly again.
        notifier.setCategoryMode(MapCategoryMode.hipHop);
        notifier.toggleTopDjsFocus();
        expect(container.read(mapControllerProvider).showTopDjsFocus, isTrue);
        notifier.toggleTopDjsFocus();
        expect(container.read(mapControllerProvider).showTopDjsFocus, isFalse);
      },
    );
  });

  group('MapMarkerIconService Circular DJ Photo Pins', () {
    test(
      'buildDjPhotoPin renders 58x68 / 58x84 PNG, caches decoded photos, and never poisons cache on transient error',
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

        const djId = 'dj-atl-01-drama';
        const url = 'https://cdn-images.dzcdn.net/images/artist/drama/500x500.jpg';

        // Attempt 1 fails -> fallback monogram PNG rendered, NOT permanently cached!
        final fallbackPin = await service.buildDjPhotoPin(
          djId: djId,
          photoUrl: url,
          djInitials: 'DD',
          rank: 1,
        );
        expect(fallbackPin, isA<BytesMapBitmap>());
        expect((fallbackPin as BytesMapBitmap).width, 58.0);
        expect(fallbackPin.height, 68.0);
        expect(fallbackPin.byteData.sublist(0, 4), <int>[0x89, 0x50, 0x4E, 0x47]);
        expect(
          service.hasCachedDjPhoto(djId, photoUrl: url, rank: 1),
          isFalse,
        );

        // Past cooldown -> retries, decodes real photo, caches permanently.
        now = now.add(const Duration(seconds: 20));
        final realPin = await service.buildDjPhotoPin(
          djId: djId,
          photoUrl: url,
          djInitials: 'DD',
          rank: 1,
        );
        expect(attempts, 2);
        expect(
          service.hasCachedDjPhoto(djId, photoUrl: url, rank: 1),
          isTrue,
        );
        expect(
          (realPin as BytesMapBitmap).byteData,
          isNot(equals(fallbackPin.byteData)),
        );

        // Stacked Hero DJ Pin (`stackCount: 20`) adds +16px stack band and reuses fetched bytes!
        final heroStackPin = await service.buildDjPhotoPin(
          djId: djId,
          photoUrl: url,
          djInitials: 'DD',
          stackCount: 20,
        );
        expect(attempts, 2);
        expect((heroStackPin as BytesMapBitmap).width, 58.0);
        expect(heroStackPin.height, 84.0);
        expect(
          service.hasCachedDjPhoto(djId, photoUrl: url, stackCount: 20),
          isTrue,
        );
      },
    );
  });

  group('ScopeToggleBar Top 20 DJs Chip', () {
    testWidgets(
      'shows map_chip_top_djs ONLY on HipHop tab, toggles focus cleanly, and hides completely on Crime tab',
      (WidgetTester tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: Scaffold(body: ScopeToggleBar()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final djChip = find.byKey(const ValueKey<String>('map_chip_top_djs'));
        expect(djChip, findsOneWidget);
        expect(find.text('Top 20 DJs'), findsOneWidget);

        // Tapping Top 20 DJs chip activates showTopDjsFocus.
        await tester.tap(djChip);
        await tester.pumpAndSettle();
        expect(container.read(mapControllerProvider).showTopDjsFocus, isTrue);

        // Tapping a Culture Spot chip resets showTopDjsFocus cleanly.
        await tester.tap(find.byKey(const Key('culture_filter_studio')));
        await tester.pumpAndSettle();
        expect(container.read(mapControllerProvider).showTopDjsFocus, isFalse);
        expect(
          container.read(mapControllerProvider).activeCultureSpotFilter,
          CultureSpotCategory.studio,
        );

        // Re-activate Top 20 DJs -> clears studio filter.
        await tester.tap(djChip);
        await tester.pumpAndSettle();
        expect(container.read(mapControllerProvider).showTopDjsFocus, isTrue);
        expect(
          container.read(mapControllerProvider).activeCultureSpotFilter,
          isNull,
        );

        // Switch to Crime tab -> map_chip_top_djs disappears & focus resets to false!
        await tester.tap(find.byKey(const Key('map_tab_crime')));
        await tester.pumpAndSettle();
        expect(djChip, findsNothing);
        expect(container.read(mapControllerProvider).showTopDjsFocus, isFalse);

        // Switch back to HipHop tab -> map_chip_top_djs returns cleanly.
        await tester.tap(find.byKey(const Key('map_tab_hiphop')));
        await tester.pumpAndSettle();
        expect(djChip, findsOneWidget);
      },
    );
  });

  group('CrimeMapScreen Top 20 DJs Rendering & Zero Crime Bleed', () {
    testWidgets(
      'renders hero_top_djs on default HipHop city view, expands to all 20 DJ pins when chip active, and has 0 DJ markers on Crime tab',
      (WidgetTester tester) async {
        final container = ProviderContainer(
          overrides: <Override>[
            locationGatewayProvider.overrideWithValue(
              _FixedLocationGateway(UserLocationFix.atlantaDefault),
            ),
            interestStorageProvider.overrideWithValue(
              _OnboardedInterestStorage(),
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

        // 1. Default HipHop City view (showTopDjsFocus == false): single crisp hero_top_djs pin.
        var googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
        var markerIds = googleMap.markers
            .map((Marker m) => m.markerId.value)
            .toSet();
        expect(markerIds, contains('hero_top_djs'));
        expect(
          markerIds.any((String id) => id.startsWith('dj_')),
          isFalse,
        );

        // 2. Tap Top 20 DJs chip -> renders all 20 ranked Atlanta DJs cleanly!
        await tester.tap(
          find.byKey(const ValueKey<String>('map_chip_top_djs')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
        markerIds = googleMap.markers
            .map((Marker m) => m.markerId.value)
            .toSet();
        final djMarkerIds =
            markerIds.where((String id) => id.startsWith('dj_')).toList();
        expect(djMarkerIds.length, 20);
        expect(markerIds, contains('dj_dj-atl-01-drama'));
        expect(
          markerIds.any((String id) => id.startsWith('rapper_')),
          isFalse,
        );

        // 3. Switch to Crime tab -> ZERO DJ markers, ZERO hero_top_djs, ZERO chip!
        await tester.tap(find.byKey(const Key('map_tab_crime')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
        markerIds = googleMap.markers
            .map((Marker m) => m.markerId.value)
            .toSet();
        expect(markerIds, isNot(contains('hero_top_djs')));
        expect(
          markerIds.any((String id) => id.startsWith('dj_')),
          isFalse,
        );
        expect(
          find.byKey(const ValueKey<String>('map_chip_top_djs')),
          findsNothing,
        );
      },
    );
  });

  group('VerticalPinFeedSheet _DjDetailCard Swipe-Up Feed', () {
    testWidgets(
      'renders #1 DJ card with Debate Top 20 DJs share flow, Claim Your Glowing Pin CTA, and Exact Location focus',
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

        final atlDjs = CuratedTopDjsRepository.getTop20ForCity('atlanta');
        final items = atlDjs.map(DjFeedItem.new).toList(growable: false);

        HipHopDj? claimedDj;
        ExactLocationFocus? focusedLocation;

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: Scaffold(
                body: Builder(
                  builder: (BuildContext context) {
                    return ElevatedButton(
                      key: const Key('open_dj_feed'),
                      onPressed: () {
                        unawaited(
                          VerticalPinFeedSheet.show(
                            context,
                            category: HeroPinCategory.topDjs,
                            items: items,
                            scopeLabel: 'ATLANTA',
                            onClaimCreatorSpot: (HipHopDj dj) {
                              claimedDj = dj;
                            },
                            onGoToExactLocation: (ExactLocationFocus focus) {
                              focusedLocation = focus;
                            },
                          ),
                        );
                      },
                      child: const Text('Open DJs'),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.byKey(const Key('open_dj_feed')));
        await tester.pumpAndSettle();

        // Verify #1 DJ card content, badges, affiliations, bio, and both CTAs.
        expect(find.textContaining('TOP 20 DJS • 1 of 20 • #1'), findsOneWidget);
        expect(find.text('#1 in Atlanta'), findsOneWidget);
        expect(find.text('#1 DJ Drama'), findsOneWidget);
        expect(find.text('Mixtape Pioneer'), findsOneWidget);
        expect(find.textContaining('Midtown'), findsWidgets);
        expect(find.text('2000s–Present'), findsOneWidget);
        expect(find.text('Gangsta Grillz'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('debate-top20-dj-share-btn')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('claim-dj-pin-btn')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('feed_exact_location_button')),
          findsOneWidget,
        );

        // Tap "Debate Top 20 DJs" -> opens Debate Share Sheet with exact debate-djs-atlanta URL!
        final debateBtn = find.byKey(
          const ValueKey<String>('debate-top20-dj-share-btn'),
        );
        await tester.ensureVisible(debateBtn);
        await tester.tap(debateBtn);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('debate-top20-dj-share-sheet')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('debate-dj-share-sms-btn')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('debate-dj-share-whatsapp-btn')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('debate-dj-share-telegram-btn')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('debate-dj-share-open-btn')),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const ValueKey<String>('debate-dj-share-copy-btn')),
        );
        await tester.pumpAndSettle();
        expect(
          copiedClipboardText,
          contains(
            'https://crimemaps-515702.web.app/d/hiphop-maps/debate-djs-atlanta',
          ),
        );

        // Allow copy confirmation SnackBar to dismiss before tapping bottom bar.
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        // Tap rail Next -> advances to #2 DJ Toomp, then tap Exact Location on Map.
        await tester.tap(find.byKey(const Key('feed_rail_next')));
        await tester.pumpAndSettle();
        expect(find.text('#2 in Atlanta'), findsOneWidget);
        expect(find.text('#2 DJ Toomp'), findsOneWidget);

        await tester.tap(find.byKey(const Key('feed_exact_location_button')));
        await tester.pumpAndSettle();
        expect(focusedLocation, isNotNull);
        expect(focusedLocation!.category, HeroPinCategory.topDjs);
        expect(focusedLocation!.itemId, atlDjs[1].id);
        expect(focusedLocation!.initialFeedIndex, 1);

        // Re-open feed and verify "DJ in This City? Claim Your Glowing Pin →" callback.
        await tester.tap(find.byKey(const Key('open_dj_feed')));
        await tester.pumpAndSettle();
        final claimBtn = find.byKey(const ValueKey<String>('claim-dj-pin-btn'));
        await tester.ensureVisible(claimBtn);
        await tester.tap(claimBtn);
        await tester.pumpAndSettle();
        expect(claimedDj, isNotNull);
        expect(claimedDj!.id, atlDjs.first.id);
      },
    );
  });
}
