import 'dart:convert';
import 'dart:io';

import 'package:crime_maps/features/geo_radio/domain/track_model.dart';
import 'package:crime_maps/features/map/presentation/map_controller.dart';
import 'package:crime_maps/features/memorials/data/curated_memorial_repository.dart';
import 'package:crime_maps/features/roots_streams/data/curated_roots_catalog.dart';
import 'package:crime_maps/features/roots_streams/data/itunes_preview_service.dart';
import 'package:crime_maps/features/roots_streams/data/roots_repository.dart';
import 'package:crime_maps/features/roots_streams/domain/roots_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late Directory tempHiveDir;

  setUp(() async {
    tempHiveDir = await Directory.systemTemp.createTemp('roots_repo_test_');
    Hive.init(tempHiveDir.path);
  });

  tearDown(() async {
    await Hive.close();
    if (tempHiveDir.existsSync()) {
      await tempHiveDir.delete(recursive: true);
    }
  });

  group('CuratedRootsCatalog coverage & graph integrity', () {
    test('covers ALL 10 Top Hip-Hop MapController.cityPresets with Top 20 Rappers each',
        () async {
      final repo = RootsRepository(
        enableHive: false,
        enableFirestoreEnrichment: false,
        previewService: ItunesPreviewService(
          offlineOnly: true,
          enableHiveCache: false,
        ),
      );

      expect(MapController.cityPresets.length, 10);
      for (final preset in MapController.cityPresets) {
        final artists = await repo.getArtistsForCity(preset.citySlug);
        final legends = artists.where((a) => a.isHipHopLegend).toList();
        expect(
          legends.length,
          greaterThanOrEqualTo(20),
          reason:
              'City ${preset.cityName} (${preset.citySlug}) must have Top 20 Hip-Hop legends',
        );
        expect(
          legends.every((a) => a.originStateCode == preset.stateCode),
          isTrue,
          reason:
              'All legends in ${preset.citySlug} should align with stateCode ${preset.stateCode}',
        );
      }

      final allLegends = await repo.getAllCityLegends();
      expect(allLegends.length, greaterThanOrEqualTo(200));
    });

    test('all memorialIds reference real memorials in CuratedMemorialRepository',
        () async {
      final memRepo = CuratedMemorialRepository();
      final memorials = await memRepo.fetchMemorials();
      final validMemorialIds = memorials.map((m) => m.id).toSet();

      var linkedCount = 0;
      for (final artist in CuratedRootsCatalog.artists) {
        for (final memId in artist.memorialIds) {
          expect(
            validMemorialIds.contains(memId),
            isTrue,
            reason:
                'Artist ${artist.name} links unknown memorialId: $memId',
          );
          linkedCount++;
        }
      }
      expect(linkedCount, greaterThanOrEqualTo(25));
    });

    test('cross-genre lineage paths connect Ma Rainey to modern stars', () {
      final repo = RootsRepository(
        enableHive: false,
        enableFirestoreEnrichment: false,
      );

      final toMegan = repo.findLineagePath(
        CuratedRootsCatalog.maRainey,
        CuratedRootsCatalog.meganTheeStallion,
      );
      expect(toMegan, isNotEmpty);
      expect(toMegan.first.name, 'Ma Rainey');
      expect(toMegan.last.name, 'Megan Thee Stallion');

      final toKendrick = repo.findLineagePath(
        CuratedRootsCatalog.maRainey,
        CuratedRootsCatalog.kendrickLamar,
      );
      expect(toKendrick, isNotEmpty);
      expect(toKendrick.first.name, 'Ma Rainey');
      expect(toKendrick.last.name, 'Kendrick Lamar');
    });

    test('inverted followers[] and peer evidence populate automatically',
        () async {
      final repo = RootsRepository(
        enableHive: false,
        enableFirestoreEnrichment: false,
      );

      final maRainey = await repo.getArtistByMbid(CuratedRootsCatalog.maRainey);
      expect(maRainey, isNotNull);
      expect(maRainey!.followers, isNotEmpty);
      expect(maRainey.followerTotal, maRainey.followers.length);
      expect(
        maRainey.followers.any((f) => f.mbid == CuratedRootsCatalog.bessieSmith),
        isTrue,
      );

      final jamesBrown =
          await repo.getArtistByMbid(CuratedRootsCatalog.jamesBrown);
      expect(jamesBrown, isNotNull);
      expect(jamesBrown!.followerTotal, greaterThanOrEqualTo(4));

      final tupac = await repo.getArtistByMbid(CuratedRootsCatalog.tupacShakur);
      expect(tupac, isNotNull);
      expect(
        tupac!.followers.any((f) => f.mbid == CuratedRootsCatalog.kendrickLamar),
        isTrue,
      );

      final outkast = await repo.getArtistByMbid(CuratedRootsCatalog.outkast);
      expect(outkast, isNotNull);
      expect(outkast!.peers, isNotEmpty);
      expect(outkast.followers, isNotEmpty);

      // Every mentor/follower edge has lazy evidence resolvable by edgeId.
      final firstEdgeId = outkast.mentors.first.edgeId;
      final evidence = await repo.getEdgeEvidence(firstEdgeId);
      expect(evidence, isNotNull);
      expect(evidence!.citations, isNotEmpty);
    });

    test('4 hand-curated Museum Trails reference only valid MBIDs', () {
      final repo = RootsRepository(
        enableHive: false,
        enableFirestoreEnrichment: false,
      );
      final trails = repo.getMuseumTrails();
      expect(trails.length, 4);
      for (final trail in trails) {
        expect(trail.artistMbids.length, greaterThanOrEqualTo(6));
        for (final mbid in trail.artistMbids) {
          expect(
            CuratedRootsCatalog.artistsByMbid.containsKey(mbid),
            isTrue,
            reason: 'Trail ${trail.id} contains unknown MBID $mbid',
          );
        }
      }
    });
  });

  group('Memorial -> Artist bridge', () {
    test('resolves flagship memorials (Tupac, Biggie, Nipsey, Young Dolph, Takeoff)',
        () async {
      final repo = RootsRepository(
        enableHive: false,
        enableFirestoreEnrichment: false,
      );

      final expected = <String, String>{
        'mem-tupac-vegas': 'Tupac Shakur (2Pac)',
        'mem-biggie-la': 'The Notorious B.I.G.',
        'mem-nipsey-la': 'Nipsey Hussle',
        'mem-youngdolph-memphis': 'Young Dolph',
        'mem-takeoff-houston': 'Takeoff (Migos)',
      };

      for (final entry in expected.entries) {
        final artist = await repo.getArtistForMemorial(entry.key);
        expect(artist, isNotNull, reason: 'Missing bridge for ${entry.key}');
        expect(artist!.name, entry.value);
      }
    });
  });

  group('Sonic DNA & Local Indie Descendants', () {
    test('computeSonicDna produces slices summing strictly to 100%', () {
      final repo = RootsRepository(
        enableHive: false,
        enableFirestoreEnrichment: false,
      );
      final now = DateTime.utc(2026, 12, 21);
      final bookmarks = <RootsBookmark>[
        RootsBookmark(
          id: CuratedRootsCatalog.outkast,
          type: 'artist',
          mbid: CuratedRootsCatalog.outkast,
          title: 'OutKast',
          savedAt: now,
        ),
        RootsBookmark(
          id: CuratedRootsCatalog.kendrickLamar,
          type: 'artist',
          mbid: CuratedRootsCatalog.kendrickLamar,
          title: 'Kendrick Lamar',
          savedAt: now,
        ),
        RootsBookmark(
          id: CuratedRootsCatalog.maRainey,
          type: 'artist',
          mbid: CuratedRootsCatalog.maRainey,
          title: 'Ma Rainey',
          savedAt: now,
        ),
      ];

      final profile = repo.computeSonicDna(bookmarks);
      expect(profile.artistCount, 3);
      expect(profile.slices, isNotEmpty);
      final totalPercent =
          profile.slices.fold<int>(0, (sum, s) => sum + s.percent);
      expect(totalPercent, 100);
      // 2-hop ancestor walk reaches Louis Armstrong (1919) via OutKast -> James Brown!
      expect(profile.earliestRootName, 'Louis Armstrong');
      expect(profile.earliestRootYear, 1919);
      expect(profile.summaryLine, contains('1919'));

      final maOnly = repo.computeSonicDna(<RootsBookmark>[
        RootsBookmark(
          id: CuratedRootsCatalog.maRainey,
          type: 'artist',
          mbid: CuratedRootsCatalog.maRainey,
          title: 'Ma Rainey',
          savedAt: now,
        ),
      ]);
      expect(maOnly.earliestRootName, 'Ma Rainey');
      expect(maOnly.earliestRootYear, 1923);
      expect(maOnly.slices.fold<int>(0, (acc, s) => acc + s.percent), 100);
    });

    test('fetchLocalIndieDescendants ranks active local matches cleanly', () {
      final repo = RootsRepository(
        enableHive: false,
        enableFirestoreEnrichment: false,
      );
      final warranty = RightsWarranty(
        owns100Percent: true,
        signedName: 'Test Creator',
        signedAt: DateTime.utc(2026, 1, 1),
        version: 'v1',
      );
      final tracks = <IndieTrack>[
        IndieTrack(
          id: 't1',
          artistId: 'u1',
          artistName: 'ATL Rising',
          title: 'East Point Echo',
          genre: 'Southern Hip-Hop',
          audioUrl: 'https://example.com/1.mp3',
          coverArtUrl: '',
          durationSec: 180,
          citySlug: 'atlanta',
          cityName: 'Atlanta',
          stateCode: 'GA',
          zipCode: '30308',
          rightsWarranty: warranty,
          playCount: 40,
        ),
        IndieTrack(
          id: 't2',
          artistId: 'u2',
          artistName: 'Compton Next',
          title: 'Rosecrans Loop',
          genre: 'West Coast Hip-Hop',
          audioUrl: 'https://example.com/2.mp3',
          coverArtUrl: '',
          durationSec: 195,
          citySlug: 'los_angeles',
          cityName: 'Los Angeles',
          stateCode: 'CA',
          zipCode: '90028',
          rightsWarranty: warranty,
          playCount: 99,
        ),
        IndieTrack(
          id: 't3',
          artistId: 'u3',
          artistName: 'Removed',
          title: 'DMCA Track',
          genre: 'Trap',
          audioUrl: 'https://example.com/3.mp3',
          coverArtUrl: '',
          durationSec: 160,
          citySlug: 'atlanta',
          cityName: 'Atlanta',
          stateCode: 'GA',
          zipCode: '30308',
          rightsWarranty: warranty,
          status: TrackStatus.flaggedDmca,
          playCount: 500,
        ),
      ];

      final tagged = repo.fetchLocalIndieDescendants(
        CuratedRootsCatalog.outkast,
        tracks,
        influenceMbidsByTrackId: <String, List<String>>{
          't1': <String>[CuratedRootsCatalog.outkast],
          't2': <String>[CuratedRootsCatalog.outkast],
          't3': <String>[CuratedRootsCatalog.outkast],
        },
        preferredCitySlug: 'atlanta',
      );
      expect(tagged.map((t) => t.id).toList(), <String>['t1', 't2']);
    });
  });

  group('Bookmarks persistence (Hive)', () {
    test('persists, reloads across repository instances, and removes cleanly',
        () async {
      final repo1 = RootsRepository(
        enableHive: true,
        enableFirestoreEnrichment: false,
      );
      final outkast =
          (await repo1.getArtistByMbid(CuratedRootsCatalog.outkast))!;
      final bookmark = repo1.bookmarkForArtist(outkast);

      await repo1.saveBookmark(bookmark);
      expect(await repo1.isBookmarked(outkast.mbid), isTrue);

      // Fresh instance reads back directly from Hive box.
      final repo2 = RootsRepository(
        enableHive: true,
        enableFirestoreEnrichment: false,
      );
      final loaded = await repo2.getBookmarks();
      expect(loaded.length, 1);
      expect(loaded.first.title, 'OutKast');
      expect(loaded.first.mbid, CuratedRootsCatalog.outkast);

      await repo2.removeBookmark(outkast.mbid);
      expect(await repo2.isBookmarked(outkast.mbid), isFalse);
      expect(await repo2.getBookmarks(), isEmpty);
    });
  });

  group('ItunesPreviewService', () {
    test('guards against song-title collisions and caches results offline',
        () async {
      var hits = 0;
      final client = MockClient((http.Request req) async {
        hits++;
        return http.Response(
          jsonEncode(<String, dynamic>{
            'resultCount': 2,
            'results': <Map<String, dynamic>>[
              <String, dynamic>{
                'wrapperType': 'track',
                'kind': 'song',
                'trackId': 111,
                'artistName': 'Memphis Minnie',
                'trackName': 'Ma Rainey',
                'collectionName': 'Blues Classics',
                'releaseDate': '1940-01-01T00:00:00Z',
                'previewUrl': 'https://audio-ssl.itunes.apple.com/wrong.m4a',
                'trackViewUrl': 'https://music.apple.com/us/album/wrong',
                'artworkUrl100': 'https://is1-ssl.mzstatic.com/100x100bb.jpg',
              },
              <String, dynamic>{
                'wrapperType': 'track',
                'kind': 'song',
                'trackId': 222,
                'artistName': 'Ma Rainey',
                'trackName': 'See See Rider Blues',
                'collectionName': 'Mother of the Blues',
                'releaseDate': '1924-10-01T00:00:00Z',
                'previewUrl': 'https://audio-ssl.itunes.apple.com/correct.m4a',
                'trackViewUrl': 'https://music.apple.com/us/album/correct',
                'artworkUrl100': 'https://is1-ssl.mzstatic.com/100x100bb.jpg',
              },
            ],
          }),
          200,
        );
      });

      final service = ItunesPreviewService(
        httpClient: client,
        enableHiveCache: true,
      );

      final first = await service.fetchPreviews(artistName: 'Ma Rainey');
      expect(first.length, 1);
      expect(first.first.title, 'See See Rider Blues');
      expect(first.first.provider, 'itunes');
      expect(first.first.releaseYear, 1924);
      expect(first.first.artworkUrl, contains('600x600bb'));
      expect(hits, 1);

      // Second call hits in-memory cache without firing HTTP.
      final second = await service.fetchPreviews(artistName: 'Ma Rainey');
      expect(second.first.id, 'itunes_222');
      expect(hits, 1);
    });

    test('pure-Dart JSON round-trip preserves RootsArtist & EdgeEvidence',
        () async {
      final outkast = CuratedRootsCatalog.artistsByMbid[
          CuratedRootsCatalog.outkast]!;
      expect(outkast.cityRank, 1);
      expect(outkast.neighborhood, 'East Point');
      final roundTrip = RootsArtist.fromJson(outkast.toJson());
      expect(roundTrip, outkast);
      expect(roundTrip.cityRank, 1);
      expect(roundTrip.neighborhood, 'East Point');

      // Firestore Schema B alias keys deserialize cleanly too.
      final schemaB = RootsArtist.fromJson(<String, dynamic>{
        'mbid': outkast.mbid,
        'name': 'OutKast',
        'originCity': 'Atlanta',
        'citySlug': 'atlanta',
        'stateCode': 'GA',
        'lat': 33.749,
        'lng': -84.388,
        'bioSummary': 'East Point duo.',
        'isHipHopLegend': true,
        'cityRank': 1,
        'neighborhood': 'East Point',
      });
      expect(schemaB.originCitySlug, 'atlanta');
      expect(schemaB.originStateCode, 'GA');
      expect(schemaB.originLat, 33.749);
      expect(schemaB.cityRank, 1);
      expect(schemaB.neighborhood, 'East Point');
    });
  });

  group('Top 20 Ranked Rappers across all 10 Hip-Hop cities', () {
    const cityBounds = <String, ({
      String state,
      double minLat,
      double maxLat,
      double minLng,
      double maxLng,
    })>{
      'atlanta': (
        state: 'GA',
        minLat: 33.45,
        maxLat: 34.05,
        minLng: -84.65,
        maxLng: -84.05,
      ),
      'new_york': (
        state: 'NY',
        minLat: 40.50,
        maxLat: 41.05,
        minLng: -74.30,
        maxLng: -73.25,
      ),
      'chicago': (
        state: 'IL',
        minLat: 41.60,
        maxLat: 42.05,
        minLng: -87.95,
        maxLng: -87.45,
      ),
      'los_angeles': (
        state: 'CA',
        minLat: 33.65,
        maxLat: 34.25,
        minLng: -118.65,
        maxLng: -117.95,
      ),
      'detroit': (
        state: 'MI',
        minLat: 42.15,
        maxLat: 42.55,
        minLng: -83.75,
        maxLng: -82.85,
      ),
      'memphis': (
        state: 'TN',
        minLat: 34.95,
        maxLat: 35.35,
        minLng: -90.25,
        maxLng: -89.70,
      ),
      'houston': (
        state: 'TX',
        minLat: 29.45,
        maxLat: 30.05,
        minLng: -95.75,
        maxLng: -95.05,
      ),
      'dallas': (
        state: 'TX',
        minLat: 32.55,
        maxLat: 33.10,
        minLng: -97.45,
        maxLng: -96.55,
      ),
      'miami': (
        state: 'FL',
        minLat: 25.60,
        maxLat: 26.35,
        minLng: -80.45,
        maxLng: -80.05,
      ),
      'philadelphia': (
        state: 'PA',
        minLat: 39.85,
        maxLat: 40.20,
        minLng: -75.35,
        maxLng: -74.95,
      ),
    };

    test('each of the 10 cities has strictly ranked #1..#20 rappers with distinct coords & lineage', () {
      final repo = RootsRepository(
        enableHive: false,
        enableFirestoreEnrichment: false,
      );

      var totalRanked = 0;
      for (final entry in cityBounds.entries) {
        final slug = entry.key;
        final bounds = entry.value;
        final top20 = repo.getTop20ForCity(slug);

        expect(
          top20.length,
          20,
          reason: '$slug must have exactly 20 ranked rappers',
        );
        expect(
          top20.map((a) => a.cityRank).toList(),
          List<int>.generate(20, (i) => i + 1),
          reason: '$slug ranks must be strictly 1..20 ascending',
        );

        final seenCoords = <String>{};
        for (final artist in top20) {
          expect(artist.originCitySlug, slug);
          expect(artist.originStateCode, bounds.state);
          expect(artist.isHipHopLegend, isTrue);
          expect(
            artist.neighborhood,
            isNotNull,
            reason: '${artist.name} ($slug) missing neighborhood',
          );
          expect(
            artist.neighborhood!.trim(),
            isNotEmpty,
            reason: '${artist.name} ($slug) blank neighborhood',
          );
          expect(
            artist.bioSummary.trim().length,
            greaterThanOrEqualTo(40),
            reason: '${artist.name} ($slug) bio too short',
          );
          expect(
            artist.originLat,
            allOf(isNot(0), inInclusiveRange(bounds.minLat, bounds.maxLat)),
            reason: '${artist.name} ($slug) lat ${artist.originLat} out of bounds',
          );
          expect(
            artist.originLng,
            allOf(isNot(0), inInclusiveRange(bounds.minLng, bounds.maxLng)),
            reason: '${artist.name} ($slug) lng ${artist.originLng} out of bounds',
          );

          final coordKey =
              '${artist.originLat.toStringAsFixed(4)},${artist.originLng.toStringAsFixed(4)}';
          expect(
            seenCoords.add(coordKey),
            isTrue,
            reason: '$slug duplicate coord $coordKey on ${artist.name}',
          );

          expect(
            artist.mentors.isNotEmpty || artist.followers.isNotEmpty,
            isTrue,
            reason:
                '${artist.name} ($slug) must have non-empty mentors or followers connections',
          );

          final photo = (artist.imageUrl ?? '').trim();
          expect(
            photo.startsWith('https://'),
            isTrue,
            reason:
                '${artist.name} ($slug #${artist.cityRank}) must have a direct https:// photo URL',
          );
          expect(
            photo.toLowerCase().contains('signature') ||
                photo.toLowerCase().contains('_sig.') ||
                photo.toLowerCase().endsWith('.svg'),
            isFalse,
            reason:
                '${artist.name} ($slug #${artist.cityRank}) must use a real portrait, not a signature/SVG: $photo',
          );
          totalRanked++;
        }
      }
      expect(totalRanked, 200);

      // Every catalog artist (282/282) has a verified non-empty https:// portrait.
      for (final artist in CuratedRootsCatalog.artists) {
        final photo = (artist.imageUrl ?? '').trim();
        expect(
          photo.startsWith('https://'),
          isTrue,
          reason: '${artist.name} (${artist.mbid}) is missing a direct https:// photo URL',
        );
      }
    });

    test('resolveArtistPhotoUrl returns imageUrl directly or caches iTunes artwork', () async {
      var hits = 0;
      final client = MockClient((http.Request req) async {
        hits++;
        return http.Response(
          jsonEncode(<String, dynamic>{
            'resultCount': 1,
            'results': <Map<String, dynamic>>[
              <String, dynamic>{
                'wrapperType': 'track',
                'kind': 'song',
                'trackId': 999,
                'artistName': 'Test Fallback Rapper',
                'trackName': 'City Anthem',
                'trackViewUrl': 'https://music.apple.com/us/album/city',
                'previewUrl': 'https://audio-ssl.itunes.apple.com/city.m4a',
                'artworkUrl100': 'https://is1-ssl.mzstatic.com/art/100x100bb.jpg',
              },
            ],
          }),
          200,
        );
      });

      final repo = RootsRepository(
        enableHive: false,
        enableFirestoreEnrichment: false,
        previewService: ItunesPreviewService(
          httpClient: client,
          enableHiveCache: false,
        ),
      );

      // Artist with Wikimedia imageUrl returns immediately without HTTP.
      final outkast = CuratedRootsCatalog.artistsByMbid[
          CuratedRootsCatalog.outkast]!;
      expect(outkast.imageUrl, isNotNull);
      final outkastPhoto = await repo.resolveArtistPhotoUrl(outkast);
      expect(outkastPhoto, outkast.imageUrl);
      expect(hits, 0);

      // Artist with bundled topTrack artwork upgrades 100x100bb -> 300x300bb.
      const bundledArtist = RootsArtist(
        mbid: 'test-bundled-art',
        name: 'Bundled Artist',
        originCity: 'Atlanta',
        originLat: 33.75,
        originLng: -84.39,
        bioSummary: 'Bio.',
        topTracks: <PreviewTrack>[
          PreviewTrack(
            id: 't1',
            title: 'Track',
            artistName: 'Bundled Artist',
            storeUrl: 'https://music.apple.com/us/album/t1',
            artworkUrl: 'https://is1-ssl.mzstatic.com/art/100x100bb.jpg',
            providerTrackId: '1',
          ),
        ],
      );
      final bundledPhoto = await repo.resolveArtistPhotoUrl(bundledArtist);
      expect(bundledPhoto, 'https://is1-ssl.mzstatic.com/art/300x300bb.jpg');
      expect(hits, 0);

      // Artist with neither imageUrl nor topTracks falls back to iTunes and caches.
      const fallbackArtist = RootsArtist(
        mbid: 'test-fallback-art',
        name: 'Test Fallback Rapper',
        originCity: 'Dallas',
        originLat: 32.77,
        originLng: -96.79,
        bioSummary: 'Bio.',
      );
      final resolved1 = await repo.resolveArtistPhotoUrl(fallbackArtist);
      expect(resolved1, isNotNull);
      expect(resolved1, contains('mzstatic.com'));
      expect(hits, 1);

      final resolved2 = await repo.resolveArtistPhotoUrl(fallbackArtist);
      expect(resolved2, resolved1);
      expect(hits, 1);
    });
  });
}
