import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

import '../../../core/config/app_env.dart';

/// Signature for injectable HTTP image byte fetching (useful in unit tests).
typedef MarkerImageByteFetcher = Future<Uint8List?> Function(String url);

/// Fast, in-memory cached custom Google Maps marker bitmap generator powered
/// by `dart:ui` (`PictureRecorder` + `Canvas` -> PNG bytes).
///
/// Generates `BitmapDescriptor.bytes(...)` with explicit logical `width` and
/// `height` so markers render razor-sharp on HiDPI mobile screens and properly
/// sized on Flutter Web.
class MapMarkerIconService {
  MapMarkerIconService({
    AssetBundle? bundle,
    http.Client? httpClient,
    MarkerImageByteFetcher? fetchBytes,
    Duration httpTimeout = const Duration(seconds: 10),
    Duration retryCooldown = const Duration(seconds: 15),
    int maxRetries = 3,
    DateTime Function()? clock,
    double rasterScale = 2.0,
  }) : _bundle = bundle,
       _httpClient = httpClient,
       _fetchBytes = fetchBytes,
       _httpTimeout = httpTimeout,
       _retryCooldown = retryCooldown,
       _maxRetries = maxRetries < 0 ? 0 : maxRetries,
       _clock = clock ?? DateTime.now,
       _rasterScale = rasterScale.clamp(1.0, 3.0);

  /// Shared default singleton instance for convenient reuse across map rebuilds.
  static final MapMarkerIconService instance = MapMarkerIconService();

  static const double _memorialLogicalWidth = 54.0;
  static const double _memorialLogicalHeight = 64.0;
  static const double _mugshotLogicalWidth = 58.0;
  static const double _mugshotLogicalHeight = 68.0;
  static const double _badgeLogicalWidth = 38.0;
  static const double _badgeLogicalHeight = 44.0;
  static const double _cameraLogicalSize = 34.0;
  static const double _clusterLogicalSize = 44.0;

  final AssetBundle? _bundle;
  final http.Client? _httpClient;
  final MarkerImageByteFetcher? _fetchBytes;
  final Duration _httpTimeout;
  final Duration _retryCooldown;
  final int _maxRetries;
  final DateTime Function() _clock;
  final double _rasterScale;

  final Map<String, BitmapDescriptor> _memorialCache =
      <String, BitmapDescriptor>{};
  final Map<String, Future<BitmapDescriptor>> _memorialInFlight =
      <String, Future<BitmapDescriptor>>{};

  /// Permanent cache for mugshot descriptors ONLY when the actual photo
  /// downloaded and decoded successfully. Fallback silhouettes are never
  /// permanently cached here.
  final Map<String, BitmapDescriptor> _mugshotCache =
      <String, BitmapDescriptor>{};
  final Map<String, Future<BitmapDescriptor>> _mugshotInFlight =
      <String, Future<BitmapDescriptor>>{};

  /// Stores ONLY verified, decodable photo bytes. Never caches `null`.
  final Map<String, Uint8List> _fetchedPhotoBytesCache = <String, Uint8List>{};

  /// Tracks transient fetch failures with short cooldown & bounded retries so
  /// cold-start proxy timeouts auto-recover without infinite hammering.
  final Map<String, DateTime> _failedFetchTimestamps = <String, DateTime>{};
  final Map<String, int> _failedFetchCounts = <String, int>{};

  final Map<String, BitmapDescriptor> _badgeCache =
      <String, BitmapDescriptor>{};
  final Map<String, BitmapDescriptor> _cameraCache =
      <String, BitmapDescriptor>{};
  final Map<String, BitmapDescriptor> _clusterCache =
      <String, BitmapDescriptor>{};

  /// Number of cached marker descriptors currently held in memory.
  int get cacheSize =>
      _memorialCache.length +
      _mugshotCache.length +
      _badgeCache.length +
      _cameraCache.length +
      _clusterCache.length;

  /// Clears all cached marker descriptors, fetched mugshot bytes, and retry
  /// failure cooldown trackers.
  void clearCache() {
    _memorialCache.clear();
    _mugshotCache.clear();
    _fetchedPhotoBytesCache.clear();
    _failedFetchTimestamps.clear();
    _failedFetchCounts.clear();
    _badgeCache.clear();
    _cameraCache.clear();
    _clusterCache.clear();
  }

  String _mugshotCacheKey(String normalizedUrl, Color ringColor) =>
      '$normalizedUrl|${ringColor.toARGB32()}';

  /// Returns true when a real decoded mugshot photo pin for [photoUrl] and
  /// [ringColor] is cached in memory.
  bool hasCachedMugshotPhoto({
    required String photoUrl,
    required Color ringColor,
  }) {
    final normalized = photoUrl.trim();
    if (normalized.isEmpty) return false;
    return _mugshotCache.containsKey(_mugshotCacheKey(normalized, ringColor));
  }

  /// Returns true when [photoUrl] is eligible for a fresh fetch/retry (either
  /// never failed, already cached, or past its transient retry cooldown and
  /// within [_maxRetries]).
  bool canRetryMugshot(String photoUrl) {
    final normalized = photoUrl.trim();
    if (normalized.isEmpty) return false;
    if (_fetchedPhotoBytesCache.containsKey(normalized)) return true;
    final failCount = _failedFetchCounts[normalized] ?? 0;
    if (failCount == 0) return true;
    if (failCount > _maxRetries) return false;
    final lastFailedAt = _failedFetchTimestamps[normalized];
    if (lastFailedAt == null) return true;
    return _clock().difference(lastFailedAt) >= _retryCooldown;
  }

  /// Builds the ordered list of candidate URIs to try when fetching [photoUrl].
  ///
  /// Uses proxy-first ordering across Android, iOS, and Web for all allowlisted
  /// official `.gov`, INTERPOL, and sheriff URLs so Cloud Function browser
  /// headers, CDN 403 bypasses, and 24-hour caching apply everywhere, falling
  /// back to the direct URL if the proxy fails. Already-proxied URLs are
  /// requested directly without double-wrapping.
  static List<Uri> buildCandidatePhotoUris(String photoUrl) {
    final trimmed = photoUrl.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme) return const <Uri>[];

    final candidates = <Uri>[];
    if (AppEnv.isMugshotProxyUrl(trimmed)) {
      candidates.add(uri);
      final unwrapped = AppEnv.unwrapMugshotProxyUrl(trimmed);
      if (unwrapped != null) {
        final rawUri = Uri.tryParse(unwrapped);
        if (rawUri != null && rawUri.toString() != uri.toString()) {
          candidates.add(rawUri);
        }
      }
      return candidates;
    }

    if (AppEnv.isProxyableMugshotUrl(trimmed)) {
      final proxied = Uri.tryParse(AppEnv.buildMugshotProxyUrl(trimmed));
      if (proxied != null && proxied.hasScheme) {
        candidates.add(proxied);
      }
    }

    if (candidates.isEmpty || candidates.first.toString() != uri.toString()) {
      candidates.add(uri);
    }
    return candidates;
  }

  /// Renders a 54x64 logical-px circular Hip-Hop Memorial portrait pin with a
  /// glowing gold/white-accented ring, bottom pointer, and subtle star badge.
  ///
  /// Cached by [memorialId]. Falls back gracefully to an initials avatar pin
  /// if [assetPath] is missing or fails to load/decode.
  Future<BitmapDescriptor> buildMemorialPin({
    required String memorialId,
    required String? assetPath,
    required Color ringColor,
    required String artistInitials,
  }) {
    final cached = _memorialCache[memorialId];
    if (cached != null) {
      return Future<BitmapDescriptor>.value(cached);
    }
    final inFlight = _memorialInFlight[memorialId];
    if (inFlight != null) {
      return inFlight;
    }

    final future = _createMemorialPin(
      memorialId: memorialId,
      assetPath: assetPath,
      ringColor: ringColor,
      artistInitials: artistInitials,
    ).whenComplete(() {
      _memorialInFlight.remove(memorialId);
    });
    _memorialInFlight[memorialId] = future;
    return future;
  }

  Future<BitmapDescriptor> _createMemorialPin({
    required String memorialId,
    required String? assetPath,
    required Color ringColor,
    required String artistInitials,
  }) async {
    ui.Image? portrait;
    if (assetPath != null && assetPath.trim().isNotEmpty) {
      final bytes = await _loadAssetBytes(assetPath.trim());
      if (bytes != null && bytes.isNotEmpty) {
        portrait = await _decodeUiImage(bytes);
      }
    }

    try {
      final pngBytes = await _paintPhotoPin(
        width: _memorialLogicalWidth,
        height: _memorialLogicalHeight,
        ringColor: ringColor,
        innerRimColor: const Color(0xFFFDE68A),
        outerGlowColor: ringColor.withValues(alpha: 0.42),
        photo: portrait,
        fallbackInitials: _sanitizeInitials(artistInitials),
        isMemorial: true,
      );
      final descriptor = BitmapDescriptor.bytes(
        pngBytes,
        width: _memorialLogicalWidth,
        height: _memorialLogicalHeight,
      );
      _memorialCache[memorialId] = descriptor;
      return descriptor;
    } finally {
      portrait?.dispose();
    }
  }

  /// Fetches a public mugshot URL (proxy-first across Android, iOS, and Web)
  /// and renders a crisp 58x68 logical-px circular photo pin with a white inner
  /// ring, luminous outer severity ring, and bottom pointer.
  ///
  /// Permanently caches in memory ONLY when the photo downloads and decodes
  /// cleanly; transient failures return a fallback silhouette pin without
  /// poisoning the cache and auto-retry after a short cooldown.
  Future<BitmapDescriptor> buildMugshotPin({
    required String incidentId,
    required String photoUrl,
    required Color ringColor,
  }) {
    final normalizedUrl = photoUrl.trim();
    final cacheKey = normalizedUrl.isNotEmpty
        ? _mugshotCacheKey(normalizedUrl, ringColor)
        : 'fallback|$incidentId|${ringColor.toARGB32()}';

    final cached = _mugshotCache[cacheKey];
    if (cached != null) {
      return Future<BitmapDescriptor>.value(cached);
    }
    final inFlight = _mugshotInFlight[cacheKey];
    if (inFlight != null) {
      return inFlight;
    }

    final future = _createMugshotPin(
      cacheKey: cacheKey,
      photoUrl: normalizedUrl,
      ringColor: ringColor,
    ).whenComplete(() {
      _mugshotInFlight.remove(cacheKey);
    });
    _mugshotInFlight[cacheKey] = future;
    return future;
  }

  Future<BitmapDescriptor> _createMugshotPin({
    required String cacheKey,
    required String photoUrl,
    required Color ringColor,
  }) async {
    ui.Image? mugshot;
    if (photoUrl.isNotEmpty) {
      final cachedBytes = _fetchedPhotoBytesCache[photoUrl];
      if (cachedBytes != null && cachedBytes.isNotEmpty) {
        mugshot = await _decodeUiImage(cachedBytes);
      } else if (canRetryMugshot(photoUrl)) {
        final bytes = await _fetchRemotePhotoBytes(photoUrl);
        if (bytes != null && bytes.isNotEmpty) {
          mugshot = await _decodeUiImage(bytes);
          if (mugshot != null) {
            _fetchedPhotoBytesCache[photoUrl] = bytes;
            _failedFetchTimestamps.remove(photoUrl);
            _failedFetchCounts.remove(photoUrl);
          } else {
            _recordFetchFailure(photoUrl);
          }
        } else {
          _recordFetchFailure(photoUrl);
        }
      }
    }

    try {
      final pngBytes = await _paintPhotoPin(
        width: _mugshotLogicalWidth,
        height: _mugshotLogicalHeight,
        ringColor: ringColor,
        innerRimColor: Colors.white,
        outerGlowColor: ringColor.withValues(alpha: 0.56),
        photo: mugshot,
        fallbackInitials: null,
        isMemorial: false,
      );
      final descriptor = BitmapDescriptor.bytes(
        pngBytes,
        width: _mugshotLogicalWidth,
        height: _mugshotLogicalHeight,
      );
      if (mugshot != null) {
        _mugshotCache[cacheKey] = descriptor;
      }
      return descriptor;
    } finally {
      mugshot?.dispose();
    }
  }

  /// Renders a sleek dark circular incident badge pin (`#111827` center,
  /// colored luminous ring, vector glyph, optional booking indicator dot),
  /// cached by color + glyph + booking flag.
  Future<BitmapDescriptor> buildIncidentBadgePin({
    required Color ringColor,
    required IconData glyph,
    required bool hasBooking,
  }) async {
    final cacheKey =
        '${ringColor.toARGB32()}|${glyph.codePoint}|${glyph.fontFamily ?? ''}|$hasBooking';
    final cached = _badgeCache[cacheKey];
    if (cached != null) {
      return cached;
    }

    final pngBytes = await _paintIncidentBadgePin(
      ringColor: ringColor,
      glyph: glyph,
      hasBooking: hasBooking,
    );
    final descriptor = BitmapDescriptor.bytes(
      pngBytes,
      width: _badgeLogicalWidth,
      height: _badgeLogicalHeight,
    );
    _badgeCache[cacheKey] = descriptor;
    return descriptor;
  }

  /// Renders a compact circular civic-camera badge pin with custom lens vector.
  Future<BitmapDescriptor> buildCameraPin({required Color ringColor}) async {
    final cacheKey = 'cam|${ringColor.toARGB32()}';
    final cached = _cameraCache[cacheKey];
    if (cached != null) {
      return cached;
    }

    final pngBytes = await _paintCameraPin(ringColor: ringColor);
    final descriptor = BitmapDescriptor.bytes(
      pngBytes,
      width: _cameraLogicalSize,
      height: _cameraLogicalSize,
    );
    _cameraCache[cacheKey] = descriptor;
    return descriptor;
  }

  /// Renders a dark circular cluster count badge (`12`, `45+`, `99+`) with a
  /// glowing rose (when [hasPhoto] is true) or cyan ring.
  Future<BitmapDescriptor> buildClusterPin({
    required int count,
    required bool hasPhoto,
  }) async {
    final safeCount = count < 1 ? 1 : count;
    final cacheKey = 'cluster|$safeCount|$hasPhoto';
    final cached = _clusterCache[cacheKey];
    if (cached != null) {
      return cached;
    }

    final pngBytes = await _paintClusterPin(
      count: safeCount,
      hasPhoto: hasPhoto,
    );
    final descriptor = BitmapDescriptor.bytes(
      pngBytes,
      width: _clusterLogicalSize,
      height: _clusterLogicalSize,
    );
    _clusterCache[cacheKey] = descriptor;
    return descriptor;
  }

  Future<Uint8List?> _loadAssetBytes(String assetPath) async {
    try {
      final activeBundle = _bundle ?? rootBundle;
      final data = await activeBundle.load(assetPath);
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } catch (_) {
      return null;
    }
  }

  void _recordFetchFailure(String photoUrl) {
    _failedFetchTimestamps[photoUrl] = _clock();
    _failedFetchCounts[photoUrl] = (_failedFetchCounts[photoUrl] ?? 0) + 1;
  }

  Future<Uint8List?> _fetchRemotePhotoBytes(String photoUrl) async {
    final cached = _fetchedPhotoBytesCache[photoUrl];
    if (cached != null && cached.isNotEmpty) {
      return cached;
    }

    final candidateUris = buildCandidatePhotoUris(photoUrl);
    if (candidateUris.isEmpty) {
      return null;
    }

    if (_fetchBytes != null) {
      for (final candidate in candidateUris) {
        try {
          final bytes =
              await _fetchBytes(candidate.toString()).timeout(_httpTimeout);
          if (bytes != null && bytes.isNotEmpty) {
            return bytes;
          }
        } catch (_) {
          // Try next candidate URL (e.g. direct fallback after proxy failure).
        }
      }
      return null;
    }

    final ownedClient = _httpClient == null;
    final client = _httpClient ?? http.Client();

    try {
      for (final candidate in candidateUris) {
        try {
          const headers = kIsWeb
              ? null
              : <String, String>{
                  'User-Agent': 'CrimeMapsCivicSafety/1.0',
                  'Accept': 'image/*',
                };
          final response =
              await client.get(candidate, headers: headers).timeout(_httpTimeout);
          final contentType =
              response.headers['content-type']?.toLowerCase() ?? '';
          final isNonImageContent = contentType.isNotEmpty &&
              !contentType.startsWith('image/') &&
              !contentType.contains('octet-stream');
          if (response.statusCode >= 200 &&
              response.statusCode < 300 &&
              response.bodyBytes.isNotEmpty &&
              !isNonImageContent) {
            return response.bodyBytes;
          }
        } catch (_) {
          // Try next candidate URL (e.g. direct fallback after proxy failure).
        }
      }
    } finally {
      if (ownedClient) {
        client.close();
      }
    }

    return null;
  }

  Future<ui.Image?> _decodeUiImage(Uint8List bytes) async {
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      codec.dispose();
      return frame.image;
    } catch (_) {
      return null;
    }
  }

  Future<Uint8List> _paintPhotoPin({
    required double width,
    required double height,
    required Color ringColor,
    required Color innerRimColor,
    required Color outerGlowColor,
    required ui.Image? photo,
    required String? fallbackInitials,
    required bool isMemorial,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(_rasterScale, _rasterScale);

    final cx = width / 2;
    final circleRadius = (width / 2) - 5.5;
    final circleCy = circleRadius + 4.5;
    final tipY = height - 2.5;

    // Soft drop shadow beneath pointer and avatar disc.
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.56)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
    canvas.drawCircle(
      Offset(cx, circleCy + 1.8),
      circleRadius + 1.6,
      shadowPaint,
    );

    // Bottom pointer triangle anchored seamlessly into the ring.
    final pointerHalfWidth = isMemorial ? 8.5 : 9.2;
    final pointerPath = Path()
      ..moveTo(cx - pointerHalfWidth, circleCy + circleRadius - 5.0)
      ..lineTo(cx, tipY)
      ..lineTo(cx + pointerHalfWidth, circleCy + circleRadius - 5.0)
      ..close();
    canvas.drawPath(
      pointerPath,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0),
    );
    canvas.drawPath(
      pointerPath,
      Paint()
        ..color = ringColor
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      pointerPath,
      Paint()
        ..color = Colors.white.withValues(alpha: isMemorial ? 0.65 : 0.88)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Luminous outer halo.
    canvas.drawCircle(
      Offset(cx, circleCy),
      circleRadius + (isMemorial ? 3.2 : 3.5),
      Paint()
        ..color = outerGlowColor
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.4),
    );

    // Outer accent rim + bold primary colored ring.
    if (isMemorial) {
      canvas.drawCircle(
        Offset(cx, circleCy),
        circleRadius + 2.4,
        Paint()..color = innerRimColor,
      );
      canvas.drawCircle(
        Offset(cx, circleCy),
        circleRadius + 1.2,
        Paint()..color = ringColor,
      );
    } else {
      // Bold luminous crimson/amber outer ring + crisp white inner ring.
      canvas.drawCircle(
        Offset(cx, circleCy),
        circleRadius + 1.6,
        Paint()..color = ringColor,
      );
      canvas.drawCircle(
        Offset(cx, circleCy),
        circleRadius - 1.2,
        Paint()..color = innerRimColor,
      );
    }

    // Dark base inside the portrait circle.
    final avatarRect = Rect.fromCircle(
      center: Offset(cx, circleCy),
      radius: circleRadius - (isMemorial ? 1.8 : 2.8),
    );
    canvas.drawCircle(
      Offset(cx, circleCy),
      avatarRect.width / 2,
      Paint()..color = const Color(0xFF111827),
    );

    if (photo != null) {
      canvas.save();
      canvas.clipPath(Path()..addOval(avatarRect));
      _drawCoverImage(canvas: canvas, image: photo, dstRect: avatarRect);
      canvas.restore();
    } else if (fallbackInitials != null) {
      _drawInitialsAvatar(
        canvas: canvas,
        rect: avatarRect,
        initials: fallbackInitials,
        accent: ringColor,
      );
    } else {
      _drawOffenderFallbackAvatar(
        canvas: canvas,
        rect: avatarRect,
        accent: ringColor,
      );
    }

    // Crisp inner hairline rim so photo edges never bleed into the ring.
    canvas.drawCircle(
      Offset(cx, circleCy),
      avatarRect.width / 2,
      Paint()
        ..color = isMemorial
            ? Colors.white.withValues(alpha: 0.85)
            : innerRimColor.withValues(alpha: 0.95)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isMemorial ? 1.4 : 1.3,
    );

    // Top-right perimeter badge: gold star for memorials, crimson/amber dot for mugshots.
    final badgeCenter =
        Offset(cx + circleRadius * 0.72, circleCy - circleRadius * 0.72);
    if (isMemorial) {
      canvas.drawCircle(
        badgeCenter,
        7.5,
        Paint()..color = const Color(0xFF0B0F17),
      );
      canvas.drawCircle(
        badgeCenter,
        7.5,
        Paint()
          ..color = const Color(0xFFFDE68A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
      _drawStar(
        canvas: canvas,
        center: badgeCenter,
        outerRadius: 4.5,
        innerRadius: 2.0,
        color: const Color(0xFFFBBF24),
      );
    } else {
      canvas.drawCircle(
        badgeCenter,
        6.0,
        Paint()..color = const Color(0xFF0B0F17),
      );
      canvas.drawCircle(
        badgeCenter,
        5.2,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
      canvas.drawCircle(
        badgeCenter,
        3.8,
        Paint()..color = ringColor,
      );
    }

    return _finishPng(recorder, width, height);
  }

  Future<Uint8List> _paintIncidentBadgePin({
    required Color ringColor,
    required IconData glyph,
    required bool hasBooking,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(_rasterScale, _rasterScale);

    const cx = _badgeLogicalWidth / 2;
    const cy = 17.5;
    const radius = 14.5;
    const tipY = _badgeLogicalHeight - 2.0;

    // Pointer triangle.
    final pointer = Path()
      ..moveTo(cx - 5.8, cy + radius - 3.5)
      ..lineTo(cx, tipY)
      ..lineTo(cx + 5.8, cy + radius - 3.5)
      ..close();
    canvas.drawPath(pointer, Paint()..color = ringColor);

    // Outer glow + dark circular badge.
    canvas.drawCircle(
      const Offset(cx, cy),
      radius + 2.4,
      Paint()
        ..color = ringColor.withValues(alpha: 0.36)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    );
    canvas.drawCircle(
      const Offset(cx, cy),
      radius,
      Paint()..color = const Color(0xFF111827),
    );
    canvas.drawCircle(
      const Offset(cx, cy),
      radius - 1.0,
      Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    // Vector glyph centered inside the badge.
    final glyphPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(glyph.codePoint),
        style: TextStyle(
          fontSize: 15.5,
          fontFamily: glyph.fontFamily,
          package: glyph.fontPackage,
          color: ringColor,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    glyphPainter.paint(
      canvas,
      Offset(cx - glyphPainter.width / 2, cy - glyphPainter.height / 2),
    );

    if (hasBooking) {
      const dotCenter = Offset(cx + 10.5, cy - 10.5);
      canvas.drawCircle(
        dotCenter,
        4.4,
        Paint()..color = const Color(0xFF0B0F17),
      );
      canvas.drawCircle(
        dotCenter,
        3.0,
        Paint()..color = const Color(0xFFEF4444),
      );
    }

    return _finishPng(recorder, _badgeLogicalWidth, _badgeLogicalHeight);
  }

  Future<Uint8List> _paintCameraPin({required Color ringColor}) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(_rasterScale, _rasterScale);

    const cx = _cameraLogicalSize / 2;
    const cy = _cameraLogicalSize / 2;
    const radius = 13.5;

    canvas.drawCircle(
      const Offset(cx, cy),
      radius + 2.2,
      Paint()
        ..color = ringColor.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
    );
    canvas.drawCircle(
      const Offset(cx, cy),
      radius,
      Paint()..color = const Color(0xFF0B1220),
    );
    canvas.drawCircle(
      const Offset(cx, cy),
      radius - 1.0,
      Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    // Crisp custom civic-camera vector silhouette (body + lens + status LED).
    final camBody = RRect.fromRectAndRadius(
      const Rect.fromLTWH(cx - 6.8, cy - 4.2, 13.6, 9.2),
      const Radius.circular(2.4),
    );
    canvas.drawRRect(camBody, Paint()..color = ringColor);

    final topBump = RRect.fromRectAndRadius(
      const Rect.fromLTWH(cx - 3.2, cy - 6.2, 6.4, 2.6),
      const Radius.circular(1.2),
    );
    canvas.drawRRect(topBump, Paint()..color = ringColor);

    canvas.drawCircle(
      const Offset(cx, cy + 0.4),
      3.1,
      Paint()..color = const Color(0xFF0B1220),
    );
    canvas.drawCircle(
      const Offset(cx, cy + 0.4),
      1.6,
      Paint()..color = Colors.white,
    );

    return _finishPng(recorder, _cameraLogicalSize, _cameraLogicalSize);
  }

  Future<Uint8List> _paintClusterPin({
    required int count,
    required bool hasPhoto,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(_rasterScale, _rasterScale);

    const cx = _clusterLogicalSize / 2;
    const cy = _clusterLogicalSize / 2;
    const radius = 18.0;
    final ringColor =
        hasPhoto ? const Color(0xFFFB7185) : const Color(0xFF38BDF8);

    canvas.drawCircle(
      const Offset(cx, cy),
      radius + 3.0,
      Paint()
        ..color = ringColor.withValues(alpha: 0.36)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0),
    );
    canvas.drawCircle(
      const Offset(cx, cy),
      radius,
      Paint()..color = const Color(0xFF111827),
    );
    canvas.drawCircle(
      const Offset(cx, cy),
      radius - 1.2,
      Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );
    canvas.drawCircle(
      const Offset(cx, cy),
      radius - 4.2,
      Paint()
        ..color = ringColor.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    final label = count > 99 ? '99+' : '$count';
    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: const Color(0xFFF8FAFC),
          fontSize: label.length >= 3 ? 11.5 : 13.5,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(cx - textPainter.width / 2, cy - textPainter.height / 2),
    );

    return _finishPng(recorder, _clusterLogicalSize, _clusterLogicalSize);
  }

  Future<Uint8List> _finishPng(
    ui.PictureRecorder recorder,
    double logicalWidth,
    double logicalHeight,
  ) async {
    final picture = recorder.endRecording();
    final pixelWidth = (logicalWidth * _rasterScale).round();
    final pixelHeight = (logicalHeight * _rasterScale).round();
    final image = await picture.toImage(pixelWidth, pixelHeight);
    picture.dispose();
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        return Uint8List(0);
      }
      return byteData.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  void _drawCoverImage({
    required Canvas canvas,
    required ui.Image image,
    required Rect dstRect,
  }) {
    final srcWidth = image.width.toDouble();
    final srcHeight = image.height.toDouble();
    final srcAspect = srcWidth / srcHeight;
    final dstAspect = dstRect.width / dstRect.height;

    Rect srcRect;
    if (srcAspect > dstAspect) {
      final croppedWidth = srcHeight * dstAspect;
      srcRect = Rect.fromLTWH(
        (srcWidth - croppedWidth) / 2,
        0,
        croppedWidth,
        srcHeight,
      );
    } else {
      final croppedHeight = srcWidth / dstAspect;
      // Bias slightly upward (25%) so portraits keep heads/eyes framed cleanly.
      srcRect = Rect.fromLTWH(
        0,
        (srcHeight - croppedHeight) * 0.25,
        srcWidth,
        croppedHeight,
      );
    }

    canvas.drawImageRect(
      image,
      srcRect,
      dstRect,
      Paint()..filterQuality = FilterQuality.high,
    );
  }

  void _drawInitialsAvatar({
    required Canvas canvas,
    required Rect rect,
    required String initials,
    required Color accent,
  }) {
    canvas.drawOval(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topLeft,
          rect.bottomRight,
          <Color>[
            accent.withValues(alpha: 0.38),
            const Color(0xFF0F172A),
          ],
        ),
    );
    final painter = TextPainter(
      text: TextSpan(
        text: initials,
        style: const TextStyle(
          color: Color(0xFFF8FAFC),
          fontSize: 15.0,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(
        rect.center.dx - painter.width / 2,
        rect.center.dy - painter.height / 2,
      ),
    );
  }

  void _drawOffenderFallbackAvatar({
    required Canvas canvas,
    required Rect rect,
    required Color accent,
  }) {
    canvas.drawOval(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topCenter,
          rect.bottomCenter,
          <Color>[
            accent.withValues(alpha: 0.26),
            const Color(0xFF0B0F17),
          ],
        ),
    );

    final cx = rect.center.dx;
    final cy = rect.center.dy;
    final headPaint = Paint()..color = const Color(0xFFE2E8F0);
    canvas.drawCircle(Offset(cx, cy - 4.5), 5.4, headPaint);

    final shoulders = Path()
      ..moveTo(cx - 10.0, cy + 11.5)
      ..quadraticBezierTo(cx, cy + 1.5, cx + 10.0, cy + 11.5)
      ..close();
    canvas.drawPath(shoulders, headPaint);
  }

  void _drawStar({
    required Canvas canvas,
    required Offset center,
    required double outerRadius,
    required double innerRadius,
    required Color color,
  }) {
    final path = Path();
    const points = 5;
    for (int i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerRadius : innerRadius;
      final angle = -math.pi / 2 + (i * math.pi / points);
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  String _sanitizeInitials(String raw) {
    final trimmed = raw.trim().toUpperCase();
    if (trimmed.isEmpty) return 'HM';
    if (trimmed.length <= 3) return trimmed;
    return trimmed.substring(0, 2);
  }
}
