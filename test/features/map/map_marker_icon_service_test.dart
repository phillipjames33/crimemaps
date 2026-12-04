import 'dart:async';
import 'dart:io';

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

    test('buildMugshotPin fetches image bytes once, renders 54x64 PNG, and caches by photoUrl',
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
      expect((first as BytesMapBitmap).width, 54.0);
      expect(first.height, 64.0);
      expect(first.byteData.sublist(0, 4), <int>[0x89, 0x50, 0x4E, 0x47]);
      expect(identical(first, second), isTrue);
      expect(third, isA<BytesMapBitmap>());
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
  });
}
