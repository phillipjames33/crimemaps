import 'dart:convert';

import 'package:crime_maps/core/theme/app_theme.dart';
import 'package:crime_maps/features/geo_radio/data/audio_player_service.dart';
import 'package:crime_maps/features/geo_radio/data/firestore_track_repository.dart';
import 'package:crime_maps/features/geo_radio/presentation/geo_radio_controller.dart';
import 'package:crime_maps/features/geo_radio/presentation/widgets/persistent_mini_player.dart';
import 'package:crime_maps/features/roots_streams/data/curated_roots_catalog.dart';
import 'package:crime_maps/features/roots_streams/data/itunes_preview_service.dart';
import 'package:crime_maps/features/roots_streams/data/roots_repository.dart';
import 'package:crime_maps/features/roots_streams/domain/roots_models.dart';
import 'package:crime_maps/features/roots_streams/presentation/roots_controller.dart';
import 'package:crime_maps/features/roots_streams/presentation/roots_streams_screen.dart';
import 'package:crime_maps/features/roots_streams/presentation/widgets/preview_countdown_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

ItunesPreviewService _buildMockPreviewService() {
  final client = MockClient((http.Request req) async {
    final id = req.url.queryParameters['id'];
    final term = (req.url.queryParameters['term'] ?? 'OutKast').trim();
    final artistName = id == '460287' ? 'OutKast' : term;
    final tracks = artistName == 'OutKast'
        ? <Map<String, dynamic>>[
            <String, dynamic>{
              'wrapperType': 'track',
              'kind': 'song',
              'trackId': 9001,
              'artistName': 'OutKast',
              'trackName': 'Hey Ya!',
              'collectionName': 'Speakerboxxx/The Love Below',
              'releaseDate': '2003-09-23T00:00:00Z',
              'previewUrl': 'https://audio-ssl.itunes.apple.com/heyya.m4a',
              'trackViewUrl': 'https://music.apple.com/us/album/hey-ya/9001',
            },
            <String, dynamic>{
              'wrapperType': 'track',
              'kind': 'song',
              'trackId': 9002,
              'artistName': 'OutKast',
              'trackName': 'Ms. Jackson',
              'collectionName': 'Stankonia',
              'releaseDate': '2000-10-31T00:00:00Z',
              'previewUrl': 'https://audio-ssl.itunes.apple.com/msjackson.m4a',
              'trackViewUrl':
                  'https://music.apple.com/us/album/ms-jackson/9002',
            },
            <String, dynamic>{
              'wrapperType': 'track',
              'kind': 'song',
              'trackId': 9003,
              'artistName': 'OutKast',
              'trackName': 'Rosa Parks',
              'collectionName': 'Aquemini',
              'releaseDate': '1998-09-29T00:00:00Z',
              'previewUrl': 'https://audio-ssl.itunes.apple.com/rosaparks.m4a',
              'trackViewUrl':
                  'https://music.apple.com/us/album/rosa-parks/9003',
            },
          ]
        : <Map<String, dynamic>>[
            <String, dynamic>{
              'wrapperType': 'track',
              'kind': 'song',
              'trackId': 9101,
              'artistName': artistName,
              'trackName': '$artistName Classic',
              'collectionName': 'Essential Roots',
              'releaseDate': '1965-01-01T00:00:00Z',
              'previewUrl': 'https://audio-ssl.itunes.apple.com/classic.m4a',
              'trackViewUrl': 'https://music.apple.com/us/album/classic/9101',
            },
          ];

    return http.Response(
      jsonEncode(<String, dynamic>{
        'resultCount': tracks.length,
        'results': tracks,
      }),
      200,
    );
  });

  return ItunesPreviewService(
    httpClient: client,
    enableHiveCache: false,
  );
}

RootsRepository _buildTestRootsRepository() {
  return RootsRepository(
    enableHive: false,
    enableFirestoreEnrichment: false,
    previewService: _buildMockPreviewService(),
  );
}

void main() {
  group('P0 Audio Player Split — Indie Radio vs 30s Roots Preview', () {
    test(
      'preview completion NEVER triggers GeoRadioController.next() and preserves Indie resume point',
      () async {
        final audio = AudioPlayerService.headless();
        final trackRepo = FirestoreTrackRepository(
          liveModeOverride: () => false,
        );
        final rootsRepo = _buildTestRootsRepository();
        addTearDown(audio.dispose);

        final container = ProviderContainer(
          overrides: <Override>[
            audioPlayerServiceProvider.overrideWithValue(audio),
            trackRepositoryProvider.overrideWithValue(trackRepo),
            rootsRepositoryProvider.overrideWithValue(rootsRepo),
          ],
        );
        addTearDown(container.dispose);

        final geoCtrl = container.read(geoRadioControllerProvider.notifier);
        await geoCtrl.refreshQueue();

        final firstIndie = container.read(geoRadioControllerProvider).queue.first;
        await geoCtrl.playTrack(firstIndie);
        audio.debugSetPosition(const Duration(seconds: 42));
        await Future<void>.delayed(Duration.zero);

        expect(audio.currentSource, PlaybackSource.indie);
        expect(container.read(geoRadioControllerProvider).isPlaying, isTrue);
        expect(
          container.read(geoRadioControllerProvider).currentTrack?.id,
          firstIndie.id,
        );

        // Start 30s Apple iTunes preview
        const preview = PreviewTrack(
          id: 'itunes_9001',
          title: 'Hey Ya!',
          artistName: 'OutKast',
          previewUrl: 'https://audio-ssl.itunes.apple.com/heyya.m4a',
          storeUrl: 'https://music.apple.com/us/album/hey-ya/9001',
          providerTrackId: '9001',
        );

        final previewCtrl = container.read(
          rootsPreviewPlaybackProvider.notifier,
        );
        await previewCtrl.playPreview(preview);
        await Future<void>.delayed(Duration.zero);

        expect(audio.currentSource, PlaybackSource.preview);
        final pausedIndie = container.read(geoRadioControllerProvider);
        expect(pausedIndie.isPlaying, isFalse);
        expect(pausedIndie.currentTrack?.id, firstIndie.id);
        expect(pausedIndie.position, const Duration(seconds: 42));

        final activePreview = container.read(rootsPreviewPlaybackProvider);
        expect(activePreview.activeTrack?.id, 'itunes_9001');
        expect(activePreview.isPlaying, isTrue);
        expect(activePreview.hasFinished, isFalse);
        expect(activePreview.canResumeIndie, isTrue);
        expect(activePreview.resumeIndieTrack?.id, firstIndie.id);
        expect(
          activePreview.resumeIndiePosition,
          const Duration(seconds: 42),
        );

        // Ring turns amber in the final 5 seconds
        expect(
          PreviewCountdownRing.ringColorFor(
            position: const Duration(seconds: 10),
            duration: const Duration(seconds: 30),
          ),
          AppTheme.accentCyan,
        );
        expect(
          PreviewCountdownRing.ringColorFor(
            position: const Duration(seconds: 26),
            duration: const Duration(seconds: 30),
          ),
          AppTheme.accentAmber,
        );

        // Complete the 30s preview clip naturally
        audio.debugCompleteCurrentPlayback();
        await Future<void>.delayed(Duration.zero);

        final finishedPreview = container.read(rootsPreviewPlaybackProvider);
        expect(finishedPreview.isPlaying, isFalse);
        expect(finishedPreview.hasFinished, isTrue);

        // P0 invariant: Indie Radio must NOT advance to next track and must NOT auto-resume!
        final indieAfterFinish = container.read(geoRadioControllerProvider);
        expect(indieAfterFinish.currentTrack?.id, firstIndie.id);
        expect(indieAfterFinish.isPlaying, isFalse);
        expect(indieAfterFinish.position, const Duration(seconds: 42));

        // Explicit car-safe resume returns to Indie Radio cleanly
        await previewCtrl.resumeIndieStream();
        await Future<void>.delayed(Duration.zero);
        expect(audio.currentSource, PlaybackSource.indie);
        final resumedIndie = container.read(geoRadioControllerProvider);
        expect(resumedIndie.isPlaying, isTrue);
        expect(resumedIndie.currentTrack?.id, firstIndie.id);
        expect(resumedIndie.position, const Duration(seconds: 42));
        expect(container.read(rootsPreviewPlaybackProvider).activeTrack, isNull);
      },
    );

    testWidgets(
      'PersistentMiniPlayer switches cleanly to Preview Mode, hides DMCA flag, and shows car-safe Resume chip',
      (WidgetTester tester) async {
        final audio = AudioPlayerService.headless();
        final trackRepo = FirestoreTrackRepository(
          liveModeOverride: () => false,
        );
        final rootsRepo = _buildTestRootsRepository();
        addTearDown(audio.dispose);

        final container = ProviderContainer(
          overrides: <Override>[
            audioPlayerServiceProvider.overrideWithValue(audio),
            trackRepositoryProvider.overrideWithValue(trackRepo),
            rootsRepositoryProvider.overrideWithValue(rootsRepo),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const Scaffold(
                body: SizedBox.shrink(),
                bottomNavigationBar: PersistentMiniPlayer(hideWhenIdle: false),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Indie mode shows DMCA button initially
        expect(
          find.byKey(const ValueKey<String>('mini-player-report-dmca')),
          findsOneWidget,
        );

        // Start Indie track, then launch a 30s Apple iTunes preview
        final geoCtrl = container.read(geoRadioControllerProvider.notifier);
        await geoCtrl.playTrack(
          container.read(geoRadioControllerProvider).queue.first,
        );
        await container
            .read(rootsPreviewPlaybackProvider.notifier)
            .playPreview(
              const PreviewTrack(
                id: 'itunes_9001',
                title: 'Hey Ya!',
                artistName: 'OutKast',
                previewUrl: 'https://audio-ssl.itunes.apple.com/heyya.m4a',
                storeUrl: 'https://music.apple.com/us/album/hey-ya/9001',
                providerTrackId: '9001',
              ),
            );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('mini-player-preview-mode')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('mini-player-countdown-ring')),
          findsOneWidget,
        );
        expect(find.text('PREVIEW'), findsOneWidget);
        expect(find.text('Preview · Apple Music ↗'), findsOneWidget);
        // DMCA icon must be hidden in preview mode
        expect(
          find.byKey(const ValueKey<String>('mini-player-report-dmca')),
          findsNothing,
        );

        // Finish preview -> car-safe "↩ Resume Indie Stream" chip visible
        audio.debugCompleteCurrentPlayback();
        await tester.pumpAndSettle();
        final resumeBtn = find.byKey(
          const ValueKey<String>('mini-player-resume-indie'),
        );
        expect(resumeBtn, findsOneWidget);
        expect(find.text('↩ Resume Indie Stream'), findsOneWidget);
        expect(container.read(geoRadioControllerProvider).isPlaying, isFalse);

        // Tap resume chip -> returns to Indie Radio mode cleanly
        await tester.tap(resumeBtn);
        await tester.pumpAndSettle();
        expect(container.read(geoRadioControllerProvider).isPlaying, isTrue);
        expect(
          find.byKey(const ValueKey<String>('mini-player-preview-mode')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey<String>('mini-player-report-dmca')),
          findsOneWidget,
        );
      },
    );
  });

  group('HipHop Family Tree Mobile + Wide Ego-Graph, Trails, Bookmarks & DNA', () {
    testWidgets(
      'Mobile Ego-Graph renders OutKast, re-centers on follower, loads Museum Trail, fires map/claim/memorial callbacks, and exports Sonic DNA',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final audio = AudioPlayerService.headless();
        final trackRepo = FirestoreTrackRepository(
          liveModeOverride: () => false,
        );
        final rootsRepo = _buildTestRootsRepository();
        addTearDown(audio.dispose);

        var shareCalls = 0;
        final shareClient = MockClient((http.Request req) async {
          shareCalls++;
          final body = jsonDecode(req.body) as Map<String, dynamic>;
          expect(body['kind'], 'dna');
          return http.Response(
            jsonEncode(<String, dynamic>{
              'ok': true,
              'id': 'dna_test_123',
              'kind': 'dna',
              'shareUrl': 'https://crimemaps-515702.web.app/r/dna/dna_test_123',
              'ogImageUrl':
                  'https://crimemaps-515702.web.app/api/og/roots/dna/dna_test_123.png',
            }),
            201,
          );
        });

        String? viewedCitySlug;
        String? claimedMentorMbid;
        String? claimedMentorName;
        String? openedMemorialId;

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              audioPlayerServiceProvider.overrideWithValue(audio),
              trackRepositoryProvider.overrideWithValue(trackRepo),
              rootsRepositoryProvider.overrideWithValue(rootsRepo),
              rootsShareHttpClientProvider.overrideWithValue(shareClient),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: RootsStreamsScreen(
                initialArtistMbid: CuratedRootsCatalog.outkast,
                onViewCityOnMap: (slug, name, state, lat, lng) {
                  viewedCitySlug = slug;
                },
                onClaimLineage: (mbid, name, city, state) {
                  claimedMentorMbid = mbid;
                  claimedMentorName = name;
                },
                onOpenMemorial: (memId) {
                  openedMemorialId = memId;
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('HipHop Maps • HipHop Family Tree'), findsOneWidget);
        expect(find.text('Bookmarks (0)'), findsOneWidget);
        expect(find.textContaining('Roots & Streams'), findsNothing);
        expect(find.textContaining('Wristband'), findsNothing);
        expect(find.textContaining('🎟'), findsNothing);
        expect(find.text('Bookmark'), findsOneWidget);
        expect(find.text('Bookmark Trail'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('roots-mobile-ego-graph')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('roots-wide-ego-graph')),
          findsNothing,
        );
        expect(find.byType(PersistentMiniPlayer), findsOneWidget);

        // 4 hand-curated Museum Trails
        expect(find.text('Gospel-to-Hip-Hop Highway'), findsOneWidget);
        expect(find.text('Memphis: Blues to Phonk'), findsOneWidget);
        expect(find.text('Queens of the Mic'), findsOneWidget);
        expect(find.text("Atlanta's Musical DNA"), findsOneWidget);

        // Center Hub & 30s Apple iTunes preview tracks
        expect(find.text('OutKast'), findsWidgets);
        expect(find.text('Hey Ya!'), findsOneWidget);
        expect(find.text('Apple Music ↗'), findsWidgets);

        // Next-Gen Indie Descendants + Claim Your Spot CTA + Map callback
        expect(
          find.textContaining('Influence ≠ endorsement or affiliation.'),
          findsOneWidget,
        );
        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('roots-view-city-on-map')),
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('roots-view-city-on-map')),
        );
        await tester.pump();
        expect(viewedCitySlug, 'atlanta');

        final claimBtn = find.byKey(
          const ValueKey<String>('roots-claim-lineage-cta'),
        );
        await tester.ensureVisible(claimBtn);
        await tester.tap(claimBtn);
        await tester.pump();
        expect(claimedMentorMbid, CuratedRootsCatalog.outkast);
        expect(claimedMentorName, 'OutKast');

        // Bookmark OutKast -> count increments to Bookmarks (1)
        final saveBtn = find.byKey(
          const ValueKey<String>('roots-save-to-wristband'),
        );
        await tester.ensureVisible(saveBtn);
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();
        expect(find.text('Bookmarks (1)'), findsOneWidget);
        expect(find.text('Bookmarked'), findsOneWidget);
        expect(find.byIcon(Icons.bookmark), findsWidgets);

        // Open Bookmarks & Sonic DNA Passport Poster generator
        await tester.tap(
          find.byKey(const ValueKey<String>('roots-wristband-button')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('digital-wristband-sheet')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('sonic-dna-passport-card')),
          findsOneWidget,
        );
        expect(find.text('Bookmarks & Sonic DNA'), findsOneWidget);
        expect(find.textContaining('Wristband'), findsNothing);
        expect(find.textContaining('Roots & Streams'), findsNothing);

        final genBtn = find.byKey(
          const ValueKey<String>('wristband-generate-dna-poster'),
        );
        await tester.ensureVisible(genBtn);
        await tester.tap(genBtn);
        await tester.pumpAndSettle();
        expect(shareCalls, 1);
        expect(
          find.text('https://crimemaps-515702.web.app/r/dna/dna_test_123'),
          findsOneWidget,
        );

        // All 3 Bookmark sections (Artists / Songs / Trails) remain intact.
        final sheetScrollable = find
            .descendant(
              of: find.byKey(
                const ValueKey<String>('digital-wristband-sheet'),
              ),
              matching: find.byType(Scrollable),
            )
            .first;
        for (final heading in <String>[
          'Bookmarked Artists (1)',
          'Bookmarked Songs (0)',
          'Bookmarked Trails (0)',
        ]) {
          await tester.scrollUntilVisible(
            find.text(heading),
            200,
            scrollable: sheetScrollable,
          );
          expect(find.text(heading), findsOneWidget);
        }
        expect(find.textContaining('Wristband'), findsNothing);

        // Close Bookmarks sheet
        await tester.tap(
          find.byKey(const ValueKey<String>('wristband-close-button')),
        );
        await tester.pumpAndSettle();

        // Tap a visible follower to re-center & append breadcrumb
        final outkastArtist =
            CuratedRootsCatalog.artistsByMbid[CuratedRootsCatalog.outkast]!;
        final firstFollower = outkastArtist.followers
            .where((f) => f.type.isDefaultVisible && !f.isAlgorithmic)
            .first;
        final followerNode = find.byKey(
          ValueKey<String>('follower-node-${firstFollower.mbid}'),
        );
        await tester.ensureVisible(followerNode);
        await tester.tap(followerNode);
        await tester.pumpAndSettle();
        expect(
          find.byKey(
            ValueKey<String>('breadcrumb-item-${firstFollower.mbid}'),
          ),
          findsOneWidget,
        );

        // Tap Queens of the Mic Museum Trail -> loads Ma Rainey -> Megan trail
        final queensTrailChip = find.byKey(
          const ValueKey<String>('museum-trail-trail-queens-of-the-mic'),
        );
        await tester.ensureVisible(queensTrailChip);
        await tester.pumpAndSettle();
        await tester.tap(queensTrailChip);
        await tester.pumpAndSettle();
        expect(
          find.byKey(
            const ValueKey<String>(
              'breadcrumb-item-${CuratedRootsCatalog.maRainey}',
            ),
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(
            const ValueKey<String>(
              'breadcrumb-item-${CuratedRootsCatalog.meganTheeStallion}',
            ),
          ),
          findsOneWidget,
        );

        // Search autocomplete over 139 artists -> jump to Tupac & test Memorial Pin
        await tester.enterText(
          find.byKey(const ValueKey<String>('roots-search-input')),
          'Tupac',
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(
            const ValueKey<String>(
              'roots-search-hit-${CuratedRootsCatalog.tupacShakur}',
            ),
          ),
        );
        await tester.pumpAndSettle();

        final memorialChip = find.byKey(
          const ValueKey<String>('roots-memorial-pin-chip'),
        );
        await tester.ensureVisible(memorialChip);
        await tester.tap(memorialChip);
        await tester.pump();
        expect(openedMemorialId, 'mem-tupac-vegas');

        // Music Data Credits dialog
        await tester.tap(
          find.byKey(const ValueKey<String>('roots-music-credits-button')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('music-data-credits-dialog')),
          findsOneWidget,
        );
        expect(find.textContaining('Wikidata'), findsOneWidget);
        expect(find.textContaining('MusicBrainz'), findsOneWidget);
        expect(find.textContaining('Apple iTunes'), findsOneWidget);
      },
    );

    testWidgets(
      'Wide 3-Column Interactive Ego-Graph (>= 900px) renders Beziers, clickable midpoint EdgeEvidenceSheet, and Era Range filter',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 860);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final audio = AudioPlayerService.headless();
        final trackRepo = FirestoreTrackRepository(
          liveModeOverride: () => false,
        );
        final rootsRepo = _buildTestRootsRepository();
        addTearDown(audio.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              audioPlayerServiceProvider.overrideWithValue(audio),
              trackRepositoryProvider.overrideWithValue(trackRepo),
              rootsRepositoryProvider.overrideWithValue(rootsRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const RootsStreamsScreen(
                initialArtistMbid: CuratedRootsCatalog.outkast,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('roots-wide-ego-graph')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('wide-ego-bezier-canvas')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('roots-era-range-slider')),
          findsOneWidget,
        );

        // Algorithmic "Similar" filter starts OFF by default
        final similarChip = tester.widget<FilterChip>(
          find.byKey(const ValueKey<String>('edge-filter-similar-algorithmic')),
        );
        expect(similarChip.selected, isFalse);

        // Tap first visible mentor's midpoint edge badge -> opens EdgeEvidenceSheet
        final outkast =
            CuratedRootsCatalog.artistsByMbid[CuratedRootsCatalog.outkast]!;
        final firstEdgeId = outkast.mentors
            .where((m) => m.type.isDefaultVisible && !m.isAlgorithmic)
            .first
            .edgeId;
        final badgeFinder = find.byKey(
          ValueKey<String>('wide-edge-badge-$firstEdgeId'),
        );
        await tester.ensureVisible(badgeFinder);
        await tester.tap(badgeFinder);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('edge-evidence-sheet')),
          findsOneWidget,
        );
        expect(find.textContaining('Confidence'), findsOneWidget);
      },
    );
  });
}
