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
    test('covers ALL 35 MapController.cityPresets with >= 1 Hip-Hop legend',
        () async {
      final repo = RootsRepository(
        enableHive: false,
        enableFirestoreEnrichment: false,
        previewService: ItunesPreviewService(
          offlineOnly: true,
          enableHiveCache: false,
        ),
      );

      expect(MapController.cityPresets.length, 35);
      for (final preset in MapController.cityPresets) {
        final artists = await repo.getArtistsForCity(preset.citySlug);
        final legends = artists.where((a) => a.isHipHopLegend).toList();
        expect(
          legends,
          isNotEmpty,
          reason:
              'City ${preset.cityName} (${preset.citySlug}) must have at least 1 Hip-Hop legend',
        );
        expect(
          legends.every((a) => a.originStateCode == preset.stateCode),
          isTrue,
          reason:
              'All legends in ${preset.citySlug} should align with stateCode ${preset.stateCode}',
        );
      }

      final allLegends = await repo.getAllCityLegends();
      expect(allLegends.length, greaterThanOrEqualTo(35));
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
      final roundTrip = RootsArtist.fromJson(outkast.toJson());
      expect(roundTrip, outkast);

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
      });
      expect(schemaB.originCitySlug, 'atlanta');
      expect(schemaB.originStateCode, 'GA');
      expect(schemaB.originLat, 33.749);
    });
  });
}
