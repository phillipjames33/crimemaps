import 'package:crime_maps/core/config/app_env.dart';
import 'package:crime_maps/features/community/domain/community_models.dart';
import 'package:crime_maps/features/culture_spots/data/curated_culture_spots_repository.dart';
import 'package:crime_maps/features/culture_spots/domain/culture_spot_model.dart';
import 'package:crime_maps/features/geo_radio/domain/track_model.dart';
import 'package:crime_maps/features/incidents/domain/incident_model.dart';
import 'package:crime_maps/features/map/domain/decluttered_pin_feed.dart';
import 'package:crime_maps/features/map/presentation/creator_pin_placement.dart';
import 'package:crime_maps/features/map/presentation/map_controller.dart';
import 'package:crime_maps/features/map/presentation/widgets/scope_toggle_bar.dart';
import 'package:crime_maps/features/memorials/data/curated_memorial_repository.dart';
import 'package:crime_maps/features/memorials/domain/memorial_model.dart';
import 'package:crime_maps/features/roots_streams/data/roots_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const List<String> _expectedTop10Slugs = <String>[
  'atlanta',
  'new_york',
  'chicago',
  'los_angeles',
  'detroit',
  'memphis',
  'houston',
  'dallas',
  'miami',
  'philadelphia',
];

Incident _sampleIncident(String id) {
  final now = DateTime.utc(2026, 12, 20, 12);
  return Incident(
    id: id,
    title: 'Arrest $id',
    category: IncidentCategory.violent,
    severity: IncidentSeverity.high,
    address: '100 Peachtree St NW',
    placeName: 'Midtown',
    placeType: 'street',
    geo: const GeoCoordinate(
      latitude: 33.7756,
      longitude: -84.3963,
      geohash: 'dn5bp',
    ),
    citySlug: 'atlanta',
    cityName: 'Atlanta',
    stateCode: 'GA',
    occurredAt: now,
    sourceAgency: 'APD',
    allegedOffender: AllegedOffender(
      name: 'Subject $id',
      bookingPhotoUrl:
          'https://www.fultoncountyga.gov/booking/mugshot_$id.jpg',
      charges: const <String>['Charge A'],
      bookingDate: now,
      sourceAgency: 'Fulton County Sheriff',
      disclaimer: 'Presumed innocent.',
      expiresAt: now.add(const Duration(days: 30)),
    ),
  );
}

IndieTrack _sampleTrack({
  required String id,
  required String citySlug,
  required String cityName,
  required String stateCode,
}) {
  return IndieTrack(
    id: id,
    artistId: 'artist-$id',
    artistName: 'Indie Artist $id',
    title: 'Track $id',
    genre: 'Hip-Hop',
    audioUrl: 'https://example.com/$id.mp3',
    coverArtUrl: 'https://example.com/$id.jpg',
    durationSec: 180,
    citySlug: citySlug,
    cityName: cityName,
    stateCode: stateCode,
    zipCode: '30308',
    rightsWarranty: RightsWarranty(
      owns100Percent: true,
      signedName: 'Indie Artist $id',
      signedAt: DateTime.utc(2026, 12, 20),
      version: '1.0',
    ),
  );
}

LivePin _sampleLivePin({
  required String id,
  required LivePinTargetType targetType,
}) {
  final now = DateTime.utc(2026, 12, 20, 12);
  return LivePin(
    id: id,
    targetType: targetType,
    targetId: 'target-$id',
    title: 'Live Pin $id',
    subtitle: 'Atlanta, GA',
    cityKey: 'atlanta',
    lat: 33.7756,
    lng: -84.3963,
    creatorUid: 'user-1',
    creatorName: 'Creator',
    initialComment: 'Live thread',
    createdAt: now,
    lastActivityAt: now,
  );
}

void main() {
  group('10-City Tightening', () {
    test('MapController.cityPresets has strictly the exact 10 Hip-Hop cities', () {
      expect(MapController.cityPresets.length, 10);
      expect(
        MapController.cityPresets.map((CityPreset p) => p.citySlug).toList(),
        _expectedTop10Slugs,
      );
      expect(MapController.cityPresets.first.citySlug, 'atlanta');
    });

    test('borough & metro aliases resolve cleanly to their Top 10 city', () {
      final aliases = <String, String>{
        'Brooklyn': 'new_york',
        'Bronx': 'new_york',
        'Queens': 'new_york',
        'Harlem': 'new_york',
        'Compton': 'los_angeles',
        'Watts': 'los_angeles',
        'Inglewood': 'los_angeles',
        'Decatur': 'atlanta',
        'Fort Worth': 'dallas',
        'North Philly': 'philadelphia',
      };

      for (final entry in aliases.entries) {
        final track = _sampleTrack(
          id: 'trk-${entry.key}',
          citySlug: entry.key.toLowerCase(),
          cityName: entry.key,
          stateCode: '',
        );
        final resolved = CreatorPinPlacement.resolveCityPreset(track);
        expect(
          resolved.citySlug,
          entry.value,
          reason: '${entry.key} should resolve to ${entry.value}',
        );
      }
    });
  });

  group('Mutually Exclusive HipHop | Crime Two-Tab Zero-Bleed Engine', () {
    test('MapCategoryMode.hipHop returns ONLY Hip-Hop categories and 0 Crime items', () {
      final rootsRepo = RootsRepository();
      final atlTop20 = rootsRepo.getTop20ForCity('atlanta');
      final atlMemorials =
          CuratedMemorialRepository.getMemorialsForCity('atlanta');
      final atlSpots = CuratedCultureSpotsRepository.getSpotsForCity('atlanta');

      final bundle = buildDeclutteredHeroBundle(
        incidents: <Incident>[_sampleIncident('inc-1')],
        memorials: atlMemorials,
        tracks: <TrackFeedItem>[
          TrackFeedItem(
            track: _sampleTrack(
              id: 'trk-atl',
              citySlug: 'atlanta',
              cityName: 'Atlanta',
              stateCode: 'GA',
            ),
            lat: 33.7756,
            lng: -84.3963,
            cityLabel: 'Atlanta, GA',
          ),
        ],
        livePins: <LivePin>[
          _sampleLivePin(
            id: 'lp-crime',
            targetType: LivePinTargetType.incident,
          ),
          _sampleLivePin(
            id: 'lp-track',
            targetType: LivePinTargetType.track,
          ),
          _sampleLivePin(
            id: 'lp-memorial',
            targetType: LivePinTargetType.memorial,
          ),
        ],
        legends: atlTop20,
        cultureSpots: atlSpots,
        categoryMode: MapCategoryMode.hipHop,
      );

      // STRICT ZERO-BLEED: 0 Crime incidents, 0 Crime live pins.
      expect(bundle.stackFor(HeroPinCategory.liveCrime).isEmpty, isTrue);
      final livePins = bundle.stackFor(HeroPinCategory.livePins).items;
      expect(livePins.length, 2);
      for (final item in livePins) {
        final pin = (item as LivePinFeedItem).pin;
        expect(pin.targetType, isNot(LivePinTargetType.incident));
      }

      // All Hip-Hop categories present & populated.
      expect(bundle.stackFor(HeroPinCategory.cityLegends).totalCount, 20);
      expect(
        bundle.stackFor(HeroPinCategory.hipHopMemorial).totalCount,
        greaterThan(0),
      );
      expect(
        bundle.stackFor(HeroPinCategory.cultureSpots).totalCount,
        greaterThanOrEqualTo(15),
      );
      expect(bundle.stackFor(HeroPinCategory.indieStream).totalCount, 1);

      final visibleCategories =
          bundle.visibleStacks.map((HeroPinStack s) => s.category).toSet();
      expect(visibleCategories.contains(HeroPinCategory.liveCrime), isFalse);
      expect(
        visibleCategories,
        const <HeroPinCategory>{
          HeroPinCategory.hipHopMemorial,
          HeroPinCategory.indieStream,
          HeroPinCategory.livePins,
          HeroPinCategory.cityLegends,
          HeroPinCategory.cultureSpots,
        },
      );
    });

    test('MapCategoryMode.crime returns ONLY Crime categories and 0 Hip-Hop items', () {
      final rootsRepo = RootsRepository();
      final atlTop20 = rootsRepo.getTop20ForCity('atlanta');
      final atlMemorials =
          CuratedMemorialRepository.getMemorialsForCity('atlanta');
      final atlSpots = CuratedCultureSpotsRepository.getSpotsForCity('atlanta');

      final bundle = buildDeclutteredHeroBundle(
        incidents: <Incident>[_sampleIncident('inc-1')],
        memorials: atlMemorials,
        tracks: <TrackFeedItem>[
          TrackFeedItem(
            track: _sampleTrack(
              id: 'trk-atl',
              citySlug: 'atlanta',
              cityName: 'Atlanta',
              stateCode: 'GA',
            ),
            lat: 33.7756,
            lng: -84.3963,
            cityLabel: 'Atlanta, GA',
          ),
        ],
        livePins: <LivePin>[
          _sampleLivePin(
            id: 'lp-crime',
            targetType: LivePinTargetType.incident,
          ),
          _sampleLivePin(
            id: 'lp-track',
            targetType: LivePinTargetType.track,
          ),
          _sampleLivePin(
            id: 'lp-memorial',
            targetType: LivePinTargetType.memorial,
          ),
        ],
        legends: atlTop20,
        cultureSpots: atlSpots,
        categoryMode: MapCategoryMode.crime,
      );

      // STRICT ZERO-BLEED: 0 Rappers, 0 Memorials, 0 Culture Spots, 0 Indie Streams.
      expect(bundle.stackFor(HeroPinCategory.cityLegends).isEmpty, isTrue);
      expect(bundle.stackFor(HeroPinCategory.hipHopMemorial).isEmpty, isTrue);
      expect(bundle.stackFor(HeroPinCategory.cultureSpots).isEmpty, isTrue);
      expect(bundle.stackFor(HeroPinCategory.indieStream).isEmpty, isTrue);

      // Crime categories populated with ONLY incident live pins.
      expect(bundle.stackFor(HeroPinCategory.liveCrime).totalCount, 1);
      final crimeLivePins = bundle.stackFor(HeroPinCategory.livePins).items;
      expect(crimeLivePins.length, 1);
      expect(
        (crimeLivePins.single as LivePinFeedItem).pin.targetType,
        LivePinTargetType.incident,
      );

      final visibleCategories =
          bundle.visibleStacks.map((HeroPinStack s) => s.category).toSet();
      expect(
        visibleCategories,
        const <HeroPinCategory>{
          HeroPinCategory.liveCrime,
          HeroPinCategory.livePins,
        },
      );
    });

    test('MapController defaults to atlanta + HipHop tab and switches cleanly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final initial = container.read(mapControllerProvider);
      expect(initial.activeCitySlug, 'atlanta');
      expect(initial.activeCategoryMode, MapCategoryMode.hipHop);
      expect(initial.activeCultureSpotFilter, isNull);

      final notifier = container.read(mapControllerProvider.notifier);
      notifier.setCultureSpotFilter(CultureSpotCategory.studio);
      expect(
        container.read(mapControllerProvider).activeCultureSpotFilter,
        CultureSpotCategory.studio,
      );

      // Focus a Hip-Hop item, then switch to Crime -> focus must clear (zero bleed).
      notifier.focusExactLocation(
        const ExactLocationFocus(
          category: HeroPinCategory.cityLegends,
          itemId: 'rapper-1',
          title: 'OutKast',
          subtitle: '#1 • East Point • Atlanta, GA',
          lat: 33.6796,
          lng: -84.4394,
          initialFeedIndex: 0,
        ),
      );
      expect(container.read(mapControllerProvider).exactLocationFocus, isNotNull);

      notifier.setCategoryMode(MapCategoryMode.crime);
      final afterSwitch = container.read(mapControllerProvider);
      expect(afterSwitch.activeCategoryMode, MapCategoryMode.crime);
      expect(afterSwitch.exactLocationFocus, isNull);
    });
  });

  group('All 10 Hip-Hop Cities Data Completeness', () {
    test(
      'every Top 10 city has 20 ranked rappers, >=15 Culture Spots, and Memorials with portraitUrl',
      () {
        final rootsRepo = RootsRepository();

        for (final city in MapController.cityPresets) {
          final slug = city.citySlug;
          final top20 = rootsRepo.getTop20ForCity(slug);
          expect(
            top20.length,
            20,
            reason: '$slug must have exactly 20 ranked rappers',
          );
          expect(
            top20.map((a) => a.cityRank).toList(),
            List<int>.generate(20, (int i) => i + 1),
            reason: '$slug rappers must be ranked 1..20',
          );

          final spots = CuratedCultureSpotsRepository.getSpotsForCity(slug);
          expect(
            spots.length,
            greaterThanOrEqualTo(15),
            reason: '$slug must have >=15 Culture Spots',
          );

          final memorials = CuratedMemorialRepository.getMemorialsForCity(slug);
          expect(
            memorials,
            isNotEmpty,
            reason: '$slug must have verified Hip-Hop Memorials',
          );
          for (final HipHopMemorial m in memorials) {
            expect(
              m.portraitUrl.trim(),
              isNotEmpty,
              reason: '${m.id} (${m.artistName}) must resolve a non-empty portraitUrl',
            );
          }
        }
      },
    );
  });

  group('Photo Proxy Allowlist', () {
    test(
      'AppEnv.isProxyableMugshotUrl allows Wikimedia & *.mzstatic.com HTTPS URLs',
      () {
        expect(
          AppEnv.isProxyableMugshotUrl(
            'https://upload.wikimedia.org/wikipedia/commons/a/ab/Portrait.jpg',
          ),
          isTrue,
        );
        expect(
          AppEnv.isProxyableMugshotUrl(
            'https://commons.wikimedia.org/wiki/Special:FilePath/Outkast_Coachella_2014.jpg',
          ),
          isTrue,
        );
        expect(
          AppEnv.isProxyableMugshotUrl(
            'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ab/DJ.jpg/400px-DJ.jpg',
          ),
          isTrue,
        );
        expect(
          AppEnv.isProxyableMugshotUrl(
            'https://is1-ssl.mzstatic.com/image/thumb/Music/600x600bb.jpg',
          ),
          isTrue,
        );
        expect(
          AppEnv.isProxyableMugshotUrl(
            'https://is5-ssl.mzstatic.com/image/thumb/Music/600x600bb.jpg',
          ),
          isTrue,
        );
        expect(
          AppEnv.isProxyableMugshotUrl(
            'https://www.memphismostwanted.org/wp-content/uploads/2026/05/warrant-photo.jpg',
          ),
          isTrue,
        );
        expect(
          AppEnv.isProxyableMugshotUrl(
            'https://memphismostwanted.org/wp-content/uploads/2026/05/warrant-photo.jpg',
          ),
          isTrue,
        );

        // Non-HTTPS or untrusted hosts remain blocked.
        expect(
          AppEnv.isProxyableMugshotUrl(
            'http://upload.wikimedia.org/wikipedia/commons/a/ab/Portrait.jpg',
          ),
          isFalse,
        );
        expect(
          AppEnv.isProxyableMugshotUrl('https://evil.example.com/photo.jpg'),
          isFalse,
        );
      },
    );
  });

  group('ScopeToggleBar Two-Tab UI', () {
    testWidgets(
      'shows HipHop | Crime segmented tabs and hides Culture Spot chips on Crime tab',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: ScopeToggleBar(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('map_category_two_tab_bar')), findsOneWidget);
        expect(find.byKey(const Key('map_tab_hiphop')), findsOneWidget);
        expect(find.byKey(const Key('map_tab_crime')), findsOneWidget);
        expect(find.byKey(const Key('culture_spot_filter_strip')), findsOneWidget);
        expect(find.byKey(const Key('culture_filter_studio')), findsOneWidget);

        // Switch to Crime tab -> Culture Spot filter chips disappear.
        await tester.tap(find.byKey(const Key('map_tab_crime')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('culture_spot_filter_strip')), findsNothing);

        // Switch back to HipHop tab -> Culture Spot filter chips return.
        await tester.tap(find.byKey(const Key('map_tab_hiphop')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('culture_spot_filter_strip')), findsOneWidget);
      },
    );
  });
}
