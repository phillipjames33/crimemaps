import 'dart:async';
import 'dart:io';

import 'package:crime_maps/core/config/app_env.dart';
import 'package:crime_maps/core/config/compliance_constants.dart';
import 'package:crime_maps/features/map/presentation/map_marker_icon_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MapMarkerIconService', () {
    test('buildMemorialPin loads bundled portrait, renders 54x64 PNG, and caches by memorialId',
        () async {
      final service = MapMarkerIconService();

      final first = await service.buildMemorialPin(
        memorialId: 'mem-tupac-vegas',
        assetPath: 'assets/memorials/tupac.jpg',
        ringColor: const Color(0xFFF59E0B),
        artistInitials: '2P',
      );
      final second = await service.buildMemorialPin(
        memorialId: 'mem-tupac-vegas',
        assetPath: 'assets/memorials/tupac.jpg',
        ringColor: const Color(0xFFF59E0B),
        artistInitials: '2P',
      );

      expect(first, isA<BytesMapBitmap>());
      final bitmap = first as BytesMapBitmap;
      expect(bitmap.width, 54.0);
      expect(bitmap.height, 64.0);
      expect(bitmap.byteData.length, greaterThan(100));
      // PNG magic bytes: 89 50 4E 47
      expect(bitmap.byteData.sublist(0, 4), <int>[0x89, 0x50, 0x4E, 0x47]);
      expect(identical(first, second), isTrue);
      expect(service.cacheSize, 1);
    });

    test('buildMemorialPin falls back gracefully to initials pin when asset fails or is null',
        () async {
      final service = MapMarkerIconService();

      final missing = await service.buildMemorialPin(
        memorialId: 'mem-missing',
        assetPath: 'assets/memorials/does_not_exist.jpg',
        ringColor: const Color(0xFF38BDF8),
        artistInitials: 'NB',
      );
      final nullAsset = await service.buildMemorialPin(
        memorialId: 'mem-null',
        assetPath: null,
        ringColor: const Color(0xFFA855F7),
        artistInitials: '',
      );

      expect(missing, isA<BytesMapBitmap>());
      expect(nullAsset, isA<BytesMapBitmap>());
      expect((missing as BytesMapBitmap).byteData.sublist(0, 4),
          <int>[0x89, 0x50, 0x4E, 0x47]);
      expect((nullAsset as BytesMapBitmap).byteData.sublist(0, 4),
          <int>[0x89, 0x50, 0x4E, 0x47]);
    });

    test('buildMugshotPin fetches image bytes once, renders 58x68 PNG, and caches by photoUrl',
        () async {
      final sampleImageBytes =
          Uint8List.fromList(File('assets/memorials/kingvon.jpg').readAsBytesSync());
      int fetchCount = 0;

      final service = MapMarkerIconService(
        fetchBytes: (String url) async {
          fetchCount++;
          return sampleImageBytes;
        },
      );

      final first = await service.buildMugshotPin(
        incidentId: 'inc-1',
        photoUrl: 'https://example.com/mugshot1.jpg',
        ringColor: const Color(0xFFEF4444),
      );
      final second = await service.buildMugshotPin(
        incidentId: 'inc-2',
        photoUrl: 'https://example.com/mugshot1.jpg',
        ringColor: const Color(0xFFEF4444),
      );
      // Different ring color still reuses cached HTTP bytes without refetching.
      final third = await service.buildMugshotPin(
        incidentId: 'inc-3',
        photoUrl: 'https://example.com/mugshot1.jpg',
        ringColor: const Color(0xFFF97316),
      );

      expect(fetchCount, 1);
      expect(first, isA<BytesMapBitmap>());
      expect((first as BytesMapBitmap).width, 58.0);
      expect(first.height, 68.0);
      expect(first.byteData.sublist(0, 4), <int>[0x89, 0x50, 0x4E, 0x47]);
      expect(identical(first, second), isTrue);
      expect(
        service.hasCachedMugshotPhoto(
          photoUrl: 'https://example.com/mugshot1.jpg',
          ringColor: const Color(0xFFEF4444),
        ),
        isTrue,
      );
      expect(third, isA<BytesMapBitmap>());
    });

    test('failed mugshot fetch does NOT poison cache and succeeds cleanly on retry after cooldown',
        () async {
      final sampleImageBytes =
          Uint8List.fromList(File('assets/memorials/kingvon.jpg').readAsBytesSync());
      var now = DateTime.utc(2026, 12, 8, 12, 0, 0);
      var attempts = 0;

      final service = MapMarkerIconService(
        retryCooldown: const Duration(seconds: 15),
        maxRetries: 3,
        clock: () => now,
        fetchBytes: (String url) async {
          attempts++;
          if (attempts == 1) {
            throw Exception('Cold-start 504 timeout');
          }
          return sampleImageBytes;
        },
      );

      const url = 'https://example.com/transient.jpg';
      const ring = Color(0xFFEF4444);

      // Attempt 1 fails -> fallback pin returned, NOT cached permanently.
      final fallback = await service.buildMugshotPin(
        incidentId: 'inc-retry',
        photoUrl: url,
        ringColor: ring,
      );
      expect(attempts, 1);
      expect(fallback, isA<BytesMapBitmap>());
      expect(service.cacheSize, 0);
      expect(
        service.hasCachedMugshotPhoto(photoUrl: url, ringColor: ring),
        isFalse,
      );
      expect(service.canRetryMugshot(url), isFalse);

      // Within 15s cooldown -> does NOT hammer network.
      now = now.add(const Duration(seconds: 10));
      await service.buildMugshotPin(
        incidentId: 'inc-retry',
        photoUrl: url,
        ringColor: ring,
      );
      expect(attempts, 1);
      expect(service.canRetryMugshot(url), isFalse);

      // Past 15s cooldown -> retries, succeeds, and caches real photo permanently.
      now = now.add(const Duration(seconds: 6));
      expect(service.canRetryMugshot(url), isTrue);
      final recovered = await service.buildMugshotPin(
        incidentId: 'inc-retry',
        photoUrl: url,
        ringColor: ring,
      );
      expect(attempts, 2);
      expect(recovered, isA<BytesMapBitmap>());
      expect(service.cacheSize, 1);
      expect(
        service.hasCachedMugshotPhoto(photoUrl: url, ringColor: ring),
        isTrue,
      );
      expect(
        (recovered as BytesMapBitmap).byteData,
        isNot(equals((fallback as BytesMapBitmap).byteData)),
      );

      // Subsequent call returns identical cached real-photo descriptor without refetching.
      final cachedAgain = await service.buildMugshotPin(
        incidentId: 'inc-retry',
        photoUrl: url,
        ringColor: ring,
      );
      expect(attempts, 2);
      expect(identical(recovered, cachedAgain), isTrue);
    });

    test('failed mugshot fetch stops retrying after maxRetries is exhausted',
        () async {
      var now = DateTime.utc(2026, 12, 8, 12, 0, 0);
      var attempts = 0;

      final service = MapMarkerIconService(
        retryCooldown: const Duration(seconds: 15),
        maxRetries: 3,
        clock: () => now,
        fetchBytes: (String url) async {
          attempts++;
          return null;
        },
      );

      const url = 'https://example.com/permanently-404.jpg';
      const ring = Color(0xFFEF4444);

      // Initial attempt + 3 retries = 4 total attempts.
      for (int i = 0; i < 6; i++) {
        await service.buildMugshotPin(
          incidentId: 'inc-dead',
          photoUrl: url,
          ringColor: ring,
        );
        now = now.add(const Duration(seconds: 20));
      }

      expect(attempts, 4);
      expect(service.canRetryMugshot(url), isFalse);
      expect(service.cacheSize, 0);
    });

    test('proxy-first URL resolution handles .gov, INTERPOL, ccsheriff.net, jailbase.com, and already-proxied URLs',
        () async {
      final sampleImageBytes =
          Uint8List.fromList(File('assets/memorials/kingvon.jpg').readAsBytesSync());

      const proxyableSamples = <String>[
        'https://www.fbi.gov/wanted/topten/sample/@@images/image/thumb',
        'https://oklahoma.gov/content/dam/ok/en/oag/wanted/sample.jpg',
        'https://www.dps.texas.gov/Texas10MostWanted/images/sample.jpg',
        'https://www.tn.gov/content/dam/tn/tbi/images/sample.jpg',
        'https://www.usmarshals.gov/sites/default/files/sample.jpg',
        'https://ws-public.interpol.int/notices/v1/red/2025-12345/images/1',
        'https://www.ccsheriff.net/inmates/photos/12345.jpg',
        'https://www.sheriffleefl.org/booking/photo.jpg',
        'https://www.jailbase.com/images/mugshot-1.jpg',
        'https://imgstore.jailbase.com/small/abc.jpg',
        'https://jailbase-photos.s3.amazonaws.com/county/mugshot.jpg',
      ];

      for (final rawUrl in proxyableSamples) {
        expect(AppEnv.isProxyableMugshotUrl(rawUrl), isTrue, reason: rawUrl);
        final candidates = MapMarkerIconService.buildCandidatePhotoUris(rawUrl);
        expect(candidates.length, 2, reason: rawUrl);
        expect(
          candidates.first.toString(),
          startsWith('https://crimemaps-515702.web.app/api/mugshot-proxy?url='),
          reason: rawUrl,
        );
        expect(candidates.last.toString(), rawUrl, reason: rawUrl);
      }

      // Already-proxied direct endpoints (Lee County & Texas DPS): never double-wrapped.
      const directProxyUrls = <String>[
        'https://crimemaps-515702.web.app/api/mugshot-proxy?leeBookingId=987654',
        'https://crimemaps-515702.web.app/api/mugshot-proxy?txDpsPage=StillWantedDetails&txDpsId=42',
      ];
      for (final proxyUrl in directProxyUrls) {
        expect(AppEnv.isMugshotProxyUrl(proxyUrl), isTrue, reason: proxyUrl);
        expect(AppEnv.buildMugshotProxyUrl(proxyUrl), proxyUrl, reason: proxyUrl);
        expect(
          AppEnv.resolveMugshotImageUrl(proxyUrl, forceProxy: true),
          proxyUrl,
          reason: proxyUrl,
        );
        final directCandidates =
            MapMarkerIconService.buildCandidatePhotoUris(proxyUrl);
        expect(directCandidates.length, 1, reason: proxyUrl);
        expect(directCandidates.first.toString(), proxyUrl, reason: proxyUrl);
      }

      // Already-proxied `?url=...` link: requested directly first, raw URL fallback second.
      const wrappedFbiUrl =
          'https://crimemaps-515702.web.app/api/mugshot-proxy?url=https%3A%2F%2Fwww.fbi.gov%2Fwanted%2Fsample.jpg';
      expect(AppEnv.isMugshotProxyUrl(wrappedFbiUrl), isTrue);
      expect(AppEnv.buildMugshotProxyUrl(wrappedFbiUrl), wrappedFbiUrl);
      final wrappedCandidates =
          MapMarkerIconService.buildCandidatePhotoUris(wrappedFbiUrl);
      expect(wrappedCandidates.length, 2);
      expect(wrappedCandidates.first.toString(), wrappedFbiUrl);
      expect(
        wrappedCandidates.last.toString(),
        'https://www.fbi.gov/wanted/sample.jpg',
      );

      // Verify runtime proxy-first fetch falls back to direct URL when proxy fails.
      final requestedUrls = <String>[];
      final fallbackService = MapMarkerIconService(
        fetchBytes: (String url) async {
          requestedUrls.add(url);
          if (url.contains('/api/mugshot-proxy')) {
            return null;
          }
          return sampleImageBytes;
        },
      );

      const fbiUrl = 'https://www.fbi.gov/wanted/topten/sample.jpg';
      final pin = await fallbackService.buildMugshotPin(
        incidentId: 'inc-fbi',
        photoUrl: fbiUrl,
        ringColor: const Color(0xFFEF4444),
      );
      expect(pin, isA<BytesMapBitmap>());
      expect(requestedUrls.length, 2);
      expect(
        requestedUrls.first,
        startsWith('https://crimemaps-515702.web.app/api/mugshot-proxy?url='),
      );
      expect(requestedUrls.last, fbiUrl);
      expect(
        fallbackService.hasCachedMugshotPhoto(
          photoUrl: fbiUrl,
          ringColor: const Color(0xFFEF4444),
        ),
        isTrue,
      );
    });

    test('buildMugshotPin falls back gracefully on network error or timeout without throwing',
        () async {
      final failingService = MapMarkerIconService(
        fetchBytes: (String url) async => throw Exception('CORS / 403 error'),
      );
      final fallback1 = await failingService.buildMugshotPin(
        incidentId: 'inc-err',
        photoUrl: 'https://example.com/blocked.jpg',
        ringColor: const Color(0xFFEF4444),
      );

      final timeoutService = MapMarkerIconService(
        httpTimeout: const Duration(milliseconds: 20),
        fetchBytes: (String url) => Completer<Uint8List?>().future,
      );
      final fallback2 = await timeoutService.buildMugshotPin(
        incidentId: 'inc-timeout',
        photoUrl: 'https://example.com/slow.jpg',
        ringColor: const Color(0xFFEF4444),
      );

      expect(fallback1, isA<BytesMapBitmap>());
      expect(fallback2, isA<BytesMapBitmap>());
      expect((fallback1 as BytesMapBitmap).byteData.sublist(0, 4),
          <int>[0x89, 0x50, 0x4E, 0x47]);
      expect((fallback2 as BytesMapBitmap).byteData.sublist(0, 4),
          <int>[0x89, 0x50, 0x4E, 0x47]);
    });

    testWidgets('buildMugshotPin leaves zero pending timers in widget tests',
        (WidgetTester tester) async {
      final service = MapMarkerIconService();
      late BitmapDescriptor result;

      await tester.runAsync(() async {
        result = await service.buildMugshotPin(
          incidentId: 'inc-widget',
          photoUrl: 'https://example.invalid/mugshot.jpg',
          ringColor: const Color(0xFFEF4444),
        );
      });

      expect(result, isA<BytesMapBitmap>());
      expect((result as BytesMapBitmap).byteData, isNotEmpty);
    });

    test('buildIncidentBadgePin, buildCameraPin, and buildClusterPin render and cache',
        () async {
      final service = MapMarkerIconService();

      final badge1 = await service.buildIncidentBadgePin(
        ringColor: const Color(0xFFEF4444),
        glyph: Icons.warning_rounded,
        hasBooking: false,
      );
      final badge1Cached = await service.buildIncidentBadgePin(
        ringColor: const Color(0xFFEF4444),
        glyph: Icons.warning_rounded,
        hasBooking: false,
      );
      final badgeBooked = await service.buildIncidentBadgePin(
        ringColor: const Color(0xFFEF4444),
        glyph: Icons.warning_rounded,
        hasBooking: true,
      );

      expect(identical(badge1, badge1Cached), isTrue);
      expect((badge1 as BytesMapBitmap).width, 38.0);
      expect(badge1.height, 44.0);
      expect(
        (badge1).byteData,
        isNot(equals((badgeBooked as BytesMapBitmap).byteData)),
      );

      final cam = await service.buildCameraPin(
        ringColor: const Color(0xFF38BDF8),
      );
      final camCached = await service.buildCameraPin(
        ringColor: const Color(0xFF38BDF8),
      );
      expect(identical(cam, camCached), isTrue);
      expect((cam as BytesMapBitmap).width, 34.0);
      expect(cam.height, 34.0);

      final clusterSmall = await service.buildClusterPin(
        count: 12,
        hasPhoto: false,
      );
      final clusterLarge = await service.buildClusterPin(
        count: 120,
        hasPhoto: true,
      );
      expect((clusterSmall as BytesMapBitmap).width, 44.0);
      expect(clusterSmall.height, 44.0);
      expect(
        clusterSmall.byteData,
        isNot(equals((clusterLarge as BytesMapBitmap).byteData)),
      );

      service.clearCache();
      expect(service.cacheSize, 0);
    });

    test('hasCachedMemorialPhoto prevents permanent fallback caching on transient remote failure and supports stackCount',
        () async {
      final sampleImageBytes =
          Uint8List.fromList(File('assets/memorials/kingvon.jpg').readAsBytesSync());
      var now = DateTime.utc(2026, 12, 22, 12, 0, 0);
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

      const memId = 'mem-slimdunkin-atlanta';
      const remoteUrl = 'https://cdn-images.dzcdn.net/images/cover/3fd87dbb63fe4154f980f12d0d8ed80f/500x500-000000-80-0-0.jpg';

      // Attempt 1 fails -> fallback pin returned, NOT cached permanently.
      await service.buildMemorialPin(
        memorialId: memId,
        assetPath: null,
        photoUrl: remoteUrl,
        ringColor: const Color(0xFFF59E0B),
        artistInitials: 'SD',
        stackCount: 5,
      );
      expect(
        service.hasCachedMemorialPhoto(memId, photoUrl: remoteUrl, stackCount: 5),
        isFalse,
      );

      // Past cooldown -> retries, succeeds, and reports cached for exact stackCount.
      now = now.add(const Duration(seconds: 20));
      await service.buildMemorialPin(
        memorialId: memId,
        assetPath: null,
        photoUrl: remoteUrl,
        ringColor: const Color(0xFFF59E0B),
        artistInitials: 'SD',
        stackCount: 5,
      );
      expect(attempts, 2);
      expect(
        service.hasCachedMemorialPhoto(memId, photoUrl: remoteUrl, stackCount: 5),
        isTrue,
      );
      expect(
        service.hasCachedMemorialPhoto(memId, photoUrl: remoteUrl),
        isFalse,
      );
    });

    test('hasCachedArtistPhoto matches stacked Top 20 Rapper cache key with stackCount',
        () async {
      final sampleImageBytes =
          Uint8List.fromList(File('assets/memorials/kingvon.jpg').readAsBytesSync());
      final service = MapMarkerIconService(
        fetchBytes: (String url) async => sampleImageBytes,
      );

      await service.buildArtistPhotoPin(
        artistMbid: 'outkast-mbid',
        photoUrl: 'https://cdn-images.dzcdn.net/images/artist/outkast/500x500.jpg',
        artistInitials: 'OK',
        rank: 1,
        stackCount: 20,
      );

      expect(
        service.hasCachedArtistPhoto(
          artistMbid: 'outkast-mbid',
          rank: 1,
          stackCount: 20,
        ),
        isTrue,
      );
      expect(
        service.hasCachedArtistPhoto(
          artistMbid: 'outkast-mbid',
          rank: 1,
        ),
        isFalse,
      );
    });

    test(
      'zero-downtime mugshot proxy resolves Firebase CDN on mobile/localhost and relative path on hosted Web',
      () {
        expect(
          AppEnv.mugshotPhotoProxyUrl,
          equals('https://crimemaps-515702.web.app/api/mugshot-proxy'),
        );
        expect(AppEnv.hipHopMapsOrigin, equals('https://hiphopmaps.com'));
        expect(AppEnv.appStore411Origin, equals('https://411appstore.com'));

        const sampleFbi = 'https://www.fbi.gov/wanted/sample.jpg';
        final encodedSample = Uri.encodeQueryComponent(sampleFbi);

        // Hosted Web (hiphopmaps.com or crimemaps-515702.web.app) resolves relative path.
        expect(
          AppEnv.resolveMugshotImageUrl(
            sampleFbi,
            isWebOverride: true,
            baseUriOverride: Uri.parse('https://hiphopmaps.com/app/'),
          ),
          equals('/api/mugshot-proxy?url=$encodedSample'),
        );
        expect(
          AppEnv.resolveMugshotImageUrl(
            sampleFbi,
            isWebOverride: true,
            baseUriOverride: Uri.parse('https://crimemaps-515702.web.app/app/'),
          ),
          equals('/api/mugshot-proxy?url=$encodedSample'),
        );

        // Localhost Web dev harness falls back to Firebase CDN proxy URL.
        expect(
          AppEnv.resolveMugshotImageUrl(
            sampleFbi,
            isWebOverride: true,
            baseUriOverride: Uri.parse('http://localhost:8080/'),
          ),
          equals(
            'https://crimemaps-515702.web.app/api/mugshot-proxy?url=$encodedSample',
          ),
        );

        // Native mobile with forceProxy routes via Firebase CDN proxy URL.
        expect(
          AppEnv.resolveMugshotImageUrl(
            sampleFbi,
            forceProxy: true,
            isWebOverride: false,
          ),
          equals(
            'https://crimemaps-515702.web.app/api/mugshot-proxy?url=$encodedSample',
          ),
        );

        // Custom-domain & relative proxy URLs are recognized and never double-wrapped.
        const customProxyUrls = <String>[
          'https://hiphopmaps.com/api/mugshot-proxy?url=https%3A%2F%2Fwww.fbi.gov%2Fwanted%2Fsample.jpg',
          'https://411appstore.com/api/mugshot-proxy?url=https%3A%2F%2Fwww.fbi.gov%2Fwanted%2Fsample.jpg',
          '/api/mugshot-proxy?url=https%3A%2F%2Fwww.fbi.gov%2Fwanted%2Fsample.jpg',
        ];
        for (final url in customProxyUrls) {
          expect(AppEnv.isMugshotProxyUrl(url), isTrue, reason: url);
          expect(AppEnv.unwrapMugshotProxyUrl(url), sampleFbi, reason: url);
          expect(
            AppEnv.resolveMugshotImageUrl(url, forceProxy: true),
            url,
            reason: url,
          );
        }

        // Canonical legal & web portal URLs point to https://hiphopmaps.com.
        expect(ComplianceConstants.webRootUrl, 'https://hiphopmaps.com/');
        expect(ComplianceConstants.webAppUrl, 'https://hiphopmaps.com/app/');
        expect(
          ComplianceConstants.creatorPortalUrl,
          'https://hiphopmaps.com/creators',
        );
        expect(
          ComplianceConstants.privacyPolicyUrl,
          'https://hiphopmaps.com/privacy.html',
        );
        expect(
          ComplianceConstants.termsOfServiceUrl,
          'https://hiphopmaps.com/terms.html',
        );
        expect(
          ComplianceConstants.freeRemovalPortalUrl,
          'https://hiphopmaps.com/removal.html',
        );
        expect(
          ComplianceConstants.genericTrackCoverUrl,
          'https://hiphopmaps.com/generic-cover.png',
        );
      },
    );
  });
}
