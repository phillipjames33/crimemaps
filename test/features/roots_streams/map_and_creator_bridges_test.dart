import 'package:crime_maps/core/config/compliance_constants.dart';
import 'package:crime_maps/core/routing/crime_maps_nav_drawer.dart';
import 'package:crime_maps/core/theme/app_theme.dart';
import 'package:crime_maps/features/community/domain/community_models.dart';
import 'package:crime_maps/features/creator_portal/data/creator_upload_repository.dart';
import 'package:crime_maps/features/creator_portal/domain/track_upload_request.dart';
import 'package:crime_maps/features/creator_portal/presentation/creator_portal_screen.dart';
import 'package:crime_maps/features/geo_radio/domain/track_model.dart';
import 'package:crime_maps/features/incidents/domain/incident_model.dart';
import 'package:crime_maps/features/incidents/domain/incident_repository.dart';
import 'package:crime_maps/features/map/domain/decluttered_pin_feed.dart';
import 'package:crime_maps/features/map/domain/hero_pin_layout.dart';
import 'package:crime_maps/features/memorials/data/curated_memorial_repository.dart';
import 'package:crime_maps/features/memorials/domain/memorial_model.dart';
import 'package:crime_maps/features/memorials/presentation/widgets/memorial_detail_sheet.dart';
import 'package:crime_maps/features/roots_streams/data/curated_roots_catalog.dart';
import 'package:crime_maps/features/roots_streams/domain/roots_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HeroPinCategory.cityLegends & Top 10 cities bundle', () {
    test('uses vibrant cyan/gold palette (never crimson) and NE layout slot', () {
      expect(HeroPinCategory.cityLegends.heroMarkerId, 'hero_city_legends');
      expect(HeroPinCategory.cityLegends.accentArgb, 0xFF06B6D4);
      expect(HeroPinCategory.cityLegends.secondaryArgb, 0xFFF59E0B);
      expect(HeroPinCategory.cityLegends.accentArgb, isNot(0xFFEF4444));
      expect(HeroPinCategory.cityLegends.secondaryArgb, isNot(0xFFEF4444));
      expect(
        HeroPinCategory.displayOrder,
        contains(HeroPinCategory.cityLegends),
      );

      final outkast = CuratedRootsCatalog.artistsByMbid[CuratedRootsCatalog.outkast]!;
      final placements = layoutHeroPins(
        <HeroFeedItem>[
          LegendFeedItem(outkast),
          MemorialFeedItem(
            HipHopMemorial(
              id: 'mem-test',
              artistName: 'Test Artist',
              subtitle: 'Test',
              citySlug: 'atlanta',
              cityName: 'Atlanta',
              stateCode: 'GA',
              region: MemorialRegion.south,
              dateLabel: '2020',
              landmarkName: 'Test Landmark',
              address: '100 Main St',
              latitude: outkast.originLat,
              longitude: outkast.originLng,
              summary: 'Summary',
              sourceCitation: 'Source',
              photoAttribution: 'Attr',
              historicalLabel: 'Historical',
            ),
          ),
        ],
      );
      expect(placements.length, 2);
      final legendPlacement = placements
          .firstWhere((p) => p.category == HeroPinCategory.cityLegends);
      final memPlacement = placements
          .firstWhere((p) => p.category == HeroPinCategory.hipHopMemorial);
      expect(legendPlacement.displayLat, greaterThan(memPlacement.displayLat));
    });

    for (final entry in <String, ({double lat, double lng, String state})>{
      'atlanta': (lat: 33.7756, lng: -84.3963, state: 'GA'),
      'houston': (lat: 29.7418, lng: -95.4581, state: 'TX'),
      'memphis': (lat: 35.1495, lng: -90.0490, state: 'TN'),
      'chicago': (lat: 41.8858, lng: -87.6279, state: 'IL'),
      'new_york': (lat: 40.7128, lng: -74.0060, state: 'NY'),
      'los_angeles': (lat: 34.1022, lng: -118.3387, state: 'CA'),
    }.entries) {
      test('builds decluttered City Legends Hero Pin for ${entry.key}', () {
        final scope = HeroScope(
          scope: MapScope.city,
          activeCitySlug: entry.key,
          activeStateCode: entry.value.state,
          centerLat: entry.value.lat,
          centerLng: entry.value.lng,
        );
        final scopedLegends = CuratedRootsCatalog.artists
            .where(scope.includesLegend)
            .toList(growable: false);
        expect(scopedLegends, isNotEmpty);

        final bundle = DeclutteredHeroBundle.build(
          incidents: const <Incident>[],
          memorials: const <HipHopMemorial>[],
          tracks: const <TrackFeedItem>[],
          livePins: const <LivePin>[],
          legends: scopedLegends,
        );
        final stack = bundle.stackFor(HeroPinCategory.cityLegends);
        expect(stack.isEmpty, isFalse);
        expect(stack.hero, isA<LegendFeedItem>());
        expect(bundle.heroPinCount, 1);
      });
    }
  });

  group('CrimeMapsNavDrawer HipHop Maps rebrand', () {
    testWidgets('renders HipHop Maps brand & HipHop Family Tree right under Indie Stream/Podcast', (WidgetTester tester) async {
      final radioIdx = CrimeMapsNavDrawer.destinations
          .indexWhere((d) => d.route == '/radio');
      final rootsIdx = CrimeMapsNavDrawer.destinations
          .indexWhere((d) => d.route == '/roots');
      expect(radioIdx, greaterThanOrEqualTo(0));
      expect(rootsIdx, equals(radioIdx + 1));
      expect(
        CrimeMapsNavDrawer.destinations[rootsIdx].label,
        equals('HipHop Family Tree'),
      );
      expect(CrimeMapsNavDrawer.destinations[rootsIdx].pushOnTop, isTrue);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Scaffold(
              body: CrimeMapsNavDrawer(),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('HipHop Maps'), findsOneWidget);
      expect(find.text('HipHop Family Tree'), findsOneWidget);
      expect(find.textContaining('Roots & Streams'), findsNothing);
    });
  });

  group('MemorialDetailSheet -> HipHop Family Tree bridge', () {
    for (final entry in <String, String>{
      'mem-tupac-vegas': CuratedRootsCatalog.tupacShakur,
      'mem-nipsey-la': CuratedRootsCatalog.nipseyHussle,
      'mem-youngdolph-memphis': CuratedRootsCatalog.youngDolph,
    }.entries) {
      testWidgets('renders ad-free Musical Family Tree button for ${entry.key}', (WidgetTester tester) async {
        final memorials = await CuratedMemorialRepository().fetchMemorials();
        final memorial = memorials.firstWhere((m) => m.id == entry.key);
        RootsArtist? tappedArtist;

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: Scaffold(
                body: MemorialDetailSheet(
                  memorial: memorial,
                  onOpenRootsTree: (RootsArtist artist) {
                    tappedArtist = artist;
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        final bridgeCard = find.byKey(
          Key('memorial_roots_bridge_card_${memorial.id}'),
        );
        final bridgeButton = find.byKey(
          Key('memorial_sheet_roots_tree_${memorial.id}'),
        );
        expect(bridgeCard, findsOneWidget);
        expect(bridgeButton, findsOneWidget);
        expect(
          find.text('Explore HipHop Family Tree →'),
          findsOneWidget,
        );
        expect(find.text('MUSICAL LINEAGE • AD-FREE TRIBUTE'), findsOneWidget);

        await tester.ensureVisible(bridgeButton);
        await tester.tap(bridgeButton);
        await tester.pump();

        expect(tappedArtist, isNotNull);
        expect(tappedArtist!.mbid, equals(entry.value));
      });
    }
  });

  group('CreatorPortalScreen Claim Your Lineage', () {
    test('normalizeInfluenceMbids lowercases, dedupes, and caps at 3', () {
      final normalized = CreatorUploadRepositoryImpl.normalizeInfluenceMbids(
        <String>[
          '  ${CuratedRootsCatalog.outkast.toUpperCase()} ',
          CuratedRootsCatalog.outkast,
          CuratedRootsCatalog.tupacShakur,
          CuratedRootsCatalog.djScrew,
          CuratedRootsCatalog.kendrickLamar,
        ],
      );
      expect(normalized.length, 3);
      expect(normalized, <String>[
        CuratedRootsCatalog.outkast,
        CuratedRootsCatalog.tupacShakur,
        CuratedRootsCatalog.djScrew,
      ]);
    });

    test('CreatorUploadRepositoryImpl.uploadTrack persists capped influenceMbids in mock mode', () async {
      final repo = CreatorUploadRepositoryImpl(liveModeOverride: () => false);
      final req = TrackUploadRequest(
        artistId: 'artist-lineage-test',
        artistName: 'Next Gen ATL',
        title: 'Peachtree Dreams',
        genre: 'Southern Hip-Hop',
        citySlug: 'atlanta',
        cityName: 'Atlanta',
        stateCode: 'GA',
        zipCode: '30308',
        audioFileName: 'demo.wav',
        audioMimeType: 'audio/wav',
        audioSizeBytes: 1024,
        owns100Percent: true,
        signedName: 'Jordan Vance',
        signedAt: DateTime.utc(2026, 12, 20),
        attestationVersion: ComplianceConstants.rightsAttestationVersion,
        influenceMbids: const <String>[
          CuratedRootsCatalog.outkast,
          CuratedRootsCatalog.future,
          CuratedRootsCatalog.killerMike,
          CuratedRootsCatalog.gucciMane,
        ],
      );

      final IndieTrack published = await repo.uploadTrack(req);
      expect(published.influenceMbids, <String>[
        CuratedRootsCatalog.outkast,
        CuratedRootsCatalog.future,
        CuratedRootsCatalog.killerMike,
      ]);
    });

    testWidgets('pre-fills initial mentor and city/state, caps tagging at 3 mentors', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const CreatorPortalScreen(
              initialMentorMbid: CuratedRootsCatalog.outkast,
              initialMentorName: 'OutKast',
              initialCity: 'Houston',
              initialState: 'tx',
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Pre-filled city/state + mentor chip + compliance disclaimer.
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('creator_city_field')))
            .controller
            ?.text,
        'Houston',
      );
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('creator_state_field')))
            .controller
            ?.text,
        'TX',
      );
      expect(
        find.byKey(
          const Key(
            'creator_selected_mentor_chip_${CuratedRootsCatalog.outkast}',
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('Influence ≠ endorsement or affiliation.'),
        findsOneWidget,
      );

      // Search & tag a 2nd mentor (2Pac).
      final searchField = find.byKey(const Key('creator_mentor_search_field'));
      await tester.ensureVisible(searchField);
      await tester.enterText(searchField, '2Pac');
      await tester.pump();
      final tupacChip = find.byKey(
        const Key(
          'creator_mentor_suggestion_${CuratedRootsCatalog.tupacShakur}',
        ),
      );
      expect(tupacChip, findsOneWidget);
      await tester.ensureVisible(tupacChip);
      await tester.pumpAndSettle();
      await tester.tap(tupacChip);
      await tester.pump();

      // Search & tag a 3rd mentor (DJ Screw).
      await tester.enterText(searchField, 'DJ Screw');
      await tester.pump();
      final screwChip = find.byKey(
        const Key('creator_mentor_suggestion_${CuratedRootsCatalog.djScrew}'),
      );
      expect(screwChip, findsOneWidget);
      await tester.ensureVisible(screwChip);
      await tester.pumpAndSettle();
      await tester.tap(screwChip);
      await tester.pump();

      // Now 3/3 selected — search field is disabled & no more suggestions show.
      expect(find.text('3/3'), findsOneWidget);
      expect(
        tester.widget<TextFormField>(searchField).enabled,
        isFalse,
      );
      expect(
        find.text('Maximum 3 mentors selected'),
        findsOneWidget,
      );
    });
  });
}
