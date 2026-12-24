import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

import '../../../core/config/app_env.dart';
import '../../culture_spots/domain/culture_spot_model.dart';
import '../domain/decluttered_pin_feed.dart';

enum _StackPillStyle {
  liveCrime,
  hipHopMemorial,
  indieStream,
  livePins,
  cityLegends,
  cultureSpots,
  topDjs,
  topProducers,
}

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
  static const double _creatorLogicalWidth = 62.0;
  static const double _creatorLogicalHeight = 74.0;
  static const double _livePinLogicalWidth = 50.0;
  static const double _livePinLogicalHeight = 60.0;
  static const double _legendLogicalWidth = 56.0;
  static const double _legendLogicalHeight = 66.0;
  static const double _artistLogicalWidth = 58.0;
  static const double _artistLogicalHeight = 68.0;
  static const double _djLogicalWidth = 58.0;
  static const double _djLogicalHeight = 68.0;
  static const double _producerLogicalWidth = 58.0;
  static const double _producerLogicalHeight = 68.0;
  static const double _cultureLogicalWidth = 44.0;
  static const double _cultureLogicalHeight = 52.0;
  static const double _badgeLogicalWidth = 38.0;
  static const double _badgeLogicalHeight = 44.0;
  static const double _cameraLogicalSize = 34.0;
  static const double _clusterLogicalSize = 44.0;

  /// Additional logical height added above a pin when rendering a multi-item
  /// Hero Pin stack band (`stackCount >= 2`).
  static const double stackBandHeight = 16.0;

  static String? _resolveStackBadgeLabel(int? stackCount) {
    if (stackCount == null || stackCount < 2) return null;
    return formatStackCount(stackCount);
  }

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
  final Map<String, BitmapDescriptor> _creatorCache =
      <String, BitmapDescriptor>{};
  final Map<String, Future<BitmapDescriptor>> _creatorInFlight =
      <String, Future<BitmapDescriptor>>{};
  final Map<String, BitmapDescriptor> _livePinCache =
      <String, BitmapDescriptor>{};
  final Map<String, BitmapDescriptor> _legendCache =
      <String, BitmapDescriptor>{};
  final Map<String, BitmapDescriptor> _artistCache =
      <String, BitmapDescriptor>{};
  final Map<String, Future<BitmapDescriptor>> _artistInFlight =
      <String, Future<BitmapDescriptor>>{};
  final Map<String, BitmapDescriptor> _djCache = <String, BitmapDescriptor>{};
  final Map<String, Future<BitmapDescriptor>> _djInFlight =
      <String, Future<BitmapDescriptor>>{};
  final Map<String, BitmapDescriptor> _producerCache =
      <String, BitmapDescriptor>{};
  final Map<String, Future<BitmapDescriptor>> _producerInFlight =
      <String, Future<BitmapDescriptor>>{};
  final Map<String, BitmapDescriptor> _cultureSpotCache =
      <String, BitmapDescriptor>{};

  /// Number of cached marker descriptors currently held in memory.
  int get cacheSize =>
      _memorialCache.length +
      _mugshotCache.length +
      _badgeCache.length +
      _cameraCache.length +
      _clusterCache.length +
      _creatorCache.length +
      _livePinCache.length +
      _legendCache.length +
      _artistCache.length +
      _djCache.length +
      _producerCache.length +
      _cultureSpotCache.length;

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
    _creatorCache.clear();
    _livePinCache.clear();
    _legendCache.clear();
    _artistCache.clear();
    _djCache.clear();
    _producerCache.clear();
    _cultureSpotCache.clear();
  }

  String _mugshotCacheKey(
    String normalizedUrl,
    Color ringColor, [
    String? stackLabel,
  ]) =>
      stackLabel == null
          ? '$normalizedUrl|${ringColor.toARGB32()}'
          : '$normalizedUrl|${ringColor.toARGB32()}|s$stackLabel';

  /// Returns true when a real decoded mugshot photo pin for [photoUrl] and
  /// [ringColor] (and optional [stackCount] band) is cached in memory.
  bool hasCachedMugshotPhoto({
    required String photoUrl,
    required Color ringColor,
    int? stackCount,
  }) {
    final normalized = photoUrl.trim();
    if (normalized.isEmpty) return false;
    final stackLabel = _resolveStackBadgeLabel(stackCount);
    return _mugshotCache.containsKey(
      _mugshotCacheKey(normalized, ringColor, stackLabel),
    );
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

  String _memorialCacheKey(String memorialId, String? stackLabel) =>
      stackLabel == null ? memorialId : '$memorialId|s$stackLabel';

  /// Returns true when the memorial marker pin for [memorialId] (with optional
  /// [stackCount] band) is permanently cached in memory.
  ///
  /// Failed remote portrait fetches never insert into [_memorialCache], so
  /// this returns `false` on transient network errors and allows retry.
  bool hasCachedMemorialPhoto(
    String memorialId, {
    String? photoUrl,
    int? stackCount,
  }) {
    final stackLabel = _resolveStackBadgeLabel(stackCount);
    final key = _memorialCacheKey(memorialId, stackLabel);
    if (!_memorialCache.containsKey(key)) return false;
    final normalizedUrl = (photoUrl ?? '').trim();
    if (_isRemoteUrl(normalizedUrl) &&
        !_fetchedPhotoBytesCache.containsKey(normalizedUrl)) {
      return _memorialCache.containsKey(key);
    }
    return true;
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
    int? stackCount,
    String? photoUrl,
  }) {
    final stackLabel = _resolveStackBadgeLabel(stackCount);
    final cacheKey = _memorialCacheKey(memorialId, stackLabel);
    final cached = _memorialCache[cacheKey];
    if (cached != null) {
      return Future<BitmapDescriptor>.value(cached);
    }
    final inFlight = _memorialInFlight[cacheKey];
    if (inFlight != null) {
      return inFlight;
    }

    final future = _createMemorialPin(
      cacheKey: cacheKey,
      assetPath: assetPath,
      photoUrl: photoUrl,
      ringColor: ringColor,
      artistInitials: artistInitials,
      stackLabel: stackLabel,
    ).whenComplete(() {
      _memorialInFlight.remove(cacheKey);
    });
    _memorialInFlight[cacheKey] = future;
    return future;
  }

  static bool _isRemoteUrl(String? raw) {
    final value = (raw ?? '').trim().toLowerCase();
    return value.startsWith('https://') || value.startsWith('http://');
  }

  /// Fetches + decodes a remote photo with the same bounded-retry /
  /// non-poisoning cache semantics as mugshots. Returns `null` on failure.
  Future<ui.Image?> _loadRemotePhotoImage(String photoUrl) async {
    final url = photoUrl.trim();
    if (url.isEmpty) return null;
    final cachedBytes = _fetchedPhotoBytesCache[url];
    if (cachedBytes != null && cachedBytes.isNotEmpty) {
      return _decodeUiImage(cachedBytes);
    }
    if (!canRetryMugshot(url)) return null;
    final bytes = await _fetchRemotePhotoBytes(url);
    if (bytes == null || bytes.isEmpty) {
      _recordFetchFailure(url);
      return null;
    }
    final image = await _decodeUiImage(bytes);
    if (image == null) {
      _recordFetchFailure(url);
      return null;
    }
    _fetchedPhotoBytesCache[url] = bytes;
    _failedFetchTimestamps.remove(url);
    _failedFetchCounts.remove(url);
    return image;
  }

  /// Whether a real decoded Top 20 Rapper photo pin is cached for [artistMbid]
  /// (with optional [rank] and hero [stackCount] band).
  bool hasCachedArtistPhoto({
    required String artistMbid,
    int? rank,
    int? stackCount,
  }) {
    final stackLabel = _resolveStackBadgeLabel(stackCount);
    return _artistCache.containsKey(
      _artistCacheKey(artistMbid, rank, stackLabel),
    );
  }

  String _artistCacheKey(String mbid, int? rank, String? stackLabel) {
    final base = 'artist|$mbid|${rank ?? 0}';
    return stackLabel == null ? base : '$base|s$stackLabel';
  }

  /// Renders a crisp circular **Artist Photo Pin** for a Top 20 Rapper: gold /
  /// emerald glow ring, `#1`..`#20` rank pill, and a clean monogram fallback
  /// while the photo loads. Only a successfully decoded photo is cached
  /// (failures never poison the cache and retry after a short cooldown).
  Future<BitmapDescriptor> buildArtistPhotoPin({
    required String artistMbid,
    required String? photoUrl,
    required String artistInitials,
    int? rank,
    int? stackCount,
  }) {
    final stackLabel = _resolveStackBadgeLabel(stackCount);
    final cacheKey = _artistCacheKey(artistMbid, rank, stackLabel);
    final cached = _artistCache[cacheKey];
    if (cached != null) {
      return Future<BitmapDescriptor>.value(cached);
    }
    final inFlight = _artistInFlight[cacheKey];
    if (inFlight != null) return inFlight;

    final future = _createArtistPhotoPin(
      cacheKey: cacheKey,
      photoUrl: photoUrl,
      artistInitials: artistInitials,
      rank: rank,
      stackLabel: stackLabel,
    ).whenComplete(() {
      _artistInFlight.remove(cacheKey);
    });
    _artistInFlight[cacheKey] = future;
    return future;
  }

  Future<BitmapDescriptor> _createArtistPhotoPin({
    required String cacheKey,
    required String? photoUrl,
    required String artistInitials,
    required int? rank,
    required String? stackLabel,
  }) async {
    final url = (photoUrl ?? '').trim();
    ui.Image? photo;
    if (_isRemoteUrl(url)) {
      photo = await _loadRemotePhotoImage(url);
    } else if (url.isNotEmpty) {
      final bytes = await _loadAssetBytes(url);
      if (bytes != null && bytes.isNotEmpty) {
        photo = await _decodeUiImage(bytes);
      }
    }

    final totalHeight =
        _artistLogicalHeight + (stackLabel != null ? stackBandHeight : 0.0);
    try {
      final pngBytes = await _paintPhotoPin(
        width: _artistLogicalWidth,
        baseHeight: _artistLogicalHeight,
        ringColor: const Color(0xFF10B981),
        innerRimColor: const Color(0xFFF59E0B),
        outerGlowColor: const Color(0xFFF59E0B).withValues(alpha: 0.50),
        photo: photo,
        fallbackInitials: _sanitizeInitials(artistInitials),
        isMemorial: false,
        isArtist: true,
        rankLabel: rank == null ? null : '#$rank',
        stackLabel: stackLabel,
      );
      final descriptor = BitmapDescriptor.bytes(
        pngBytes,
        width: _artistLogicalWidth,
        height: totalHeight,
      );
      // Cache only real photos (or intentionally photo-less artists).
      if (photo != null || url.isEmpty) {
        _artistCache[cacheKey] = descriptor;
      }
      return descriptor;
    } finally {
      photo?.dispose();
    }
  }

  /// Whether a real decoded Top 20 DJ photo pin is cached for [djId]
  /// (with optional [photoUrl], [rank], and hero [stackCount] band).
  ///
  /// Transient remote photo failures never insert into [_djCache], so this
  /// returns `false` on error and enables automatic retry after cooldown.
  bool hasCachedDjPhoto(
    String djId, {
    String? photoUrl,
    int? rank,
    int? stackCount,
  }) {
    final stackLabel = _resolveStackBadgeLabel(stackCount);
    final key = _djCacheKey(djId, rank, stackLabel);
    if (!_djCache.containsKey(key)) return false;
    final normalizedUrl = (photoUrl ?? '').trim();
    if (_isRemoteUrl(normalizedUrl) &&
        !_fetchedPhotoBytesCache.containsKey(normalizedUrl)) {
      return false;
    }
    return true;
  }

  String _djCacheKey(String djId, int? rank, String? stackLabel) {
    final base = 'dj|$djId|${rank ?? 0}';
    return stackLabel == null ? base : '$base|s$stackLabel';
  }

  /// Renders a crisp circular **DJ Photo Pin** for a Top 20 Hip-Hop DJ:
  /// electric violet/cyan vinyl halo ring (`#8B5CF6` -> `#06B6D4`), `#1..#20`
  /// rank pill badge (or `'DJ'` + stack count band), turntable vinyl emblem,
  /// and monogram fallback while loading. Only a successfully decoded photo is
  /// cached (failures never poison the cache and retry after cooldown).
  Future<BitmapDescriptor> buildDjPhotoPin({
    required String djId,
    String? photoUrl,
    required String djInitials,
    int? rank,
    int? stackCount,
  }) {
    final stackLabel = _resolveStackBadgeLabel(stackCount);
    final cacheKey = _djCacheKey(djId, rank, stackLabel);
    final cached = _djCache[cacheKey];
    if (cached != null) {
      return Future<BitmapDescriptor>.value(cached);
    }
    final inFlight = _djInFlight[cacheKey];
    if (inFlight != null) return inFlight;

    final future = _createDjPhotoPin(
      cacheKey: cacheKey,
      photoUrl: photoUrl,
      djInitials: djInitials,
      rank: rank,
      stackLabel: stackLabel,
    ).whenComplete(() {
      _djInFlight.remove(cacheKey);
    });
    _djInFlight[cacheKey] = future;
    return future;
  }

  Future<BitmapDescriptor> _createDjPhotoPin({
    required String cacheKey,
    required String? photoUrl,
    required String djInitials,
    required int? rank,
    required String? stackLabel,
  }) async {
    final url = (photoUrl ?? '').trim();
    ui.Image? photo;
    if (_isRemoteUrl(url)) {
      photo = await _loadRemotePhotoImage(url);
    } else if (url.isNotEmpty) {
      final bytes = await _loadAssetBytes(url);
      if (bytes != null && bytes.isNotEmpty) {
        photo = await _decodeUiImage(bytes);
      }
    }

    final totalHeight =
        _djLogicalHeight + (stackLabel != null ? stackBandHeight : 0.0);
    final resolvedRankPill =
        rank != null ? '#$rank' : (stackLabel != null ? 'DJ' : null);

    try {
      final pngBytes = await _paintPhotoPin(
        width: _djLogicalWidth,
        baseHeight: _djLogicalHeight,
        ringColor: const Color(0xFF8B5CF6),
        innerRimColor: const Color(0xFF06B6D4),
        outerGlowColor: const Color(0xFF8B5CF6).withValues(alpha: 0.56),
        photo: photo,
        fallbackInitials: _sanitizeInitials(djInitials),
        isMemorial: false,
        isDj: true,
        rankLabel: resolvedRankPill,
        stackLabel: stackLabel,
      );
      final descriptor = BitmapDescriptor.bytes(
        pngBytes,
        width: _djLogicalWidth,
        height: totalHeight,
      );
      // Cache only real photos (or intentionally photo-less DJs).
      if (photo != null || url.isEmpty) {
        _djCache[cacheKey] = descriptor;
      }
      return descriptor;
    } finally {
      photo?.dispose();
    }
  }

  /// Whether a real decoded Top 20 Producer photo pin is cached for [producerId]
  /// (with optional [photoUrl], [rank], and hero [stackCount] band).
  ///
  /// Transient remote photo failures never insert into [_producerCache], so
  /// this returns `false` on error and enables automatic retry after cooldown.
  bool hasCachedProducerPhoto(
    String producerId, {
    String? photoUrl,
    int? rank,
    int? stackCount,
  }) {
    final stackLabel = _resolveStackBadgeLabel(stackCount);
    final key = _producerCacheKey(producerId, rank, stackLabel);
    if (!_producerCache.containsKey(key)) return false;
    final normalizedUrl = (photoUrl ?? '').trim();
    if (_isRemoteUrl(normalizedUrl) &&
        !_fetchedPhotoBytesCache.containsKey(normalizedUrl)) {
      return false;
    }
    return true;
  }

  String _producerCacheKey(String producerId, int? rank, String? stackLabel) {
    final base = 'producer|$producerId|${rank ?? 0}';
    return stackLabel == null ? base : '$base|s$stackLabel';
  }

  /// Renders a crisp circular **Producer Photo Pin** for a Top 20 Hip-Hop
  /// Producer: warm gold/amber studio-pad halo ring (`#F59E0B` -> `#FB923C`),
  /// subtle MPC 2x2 studio-pad perimeter badge, `#1..#20` rank pill (or
  /// `'PROD'` + stack count band), and monogram fallback while loading. Only a
  /// successfully decoded photo is cached (failures never poison the cache and
  /// retry after cooldown).
  Future<BitmapDescriptor> buildProducerPhotoPin({
    required String producerId,
    String? photoUrl,
    required String producerInitials,
    int? rank,
    int? stackCount,
  }) {
    final stackLabel = _resolveStackBadgeLabel(stackCount);
    final cacheKey = _producerCacheKey(producerId, rank, stackLabel);
    final cached = _producerCache[cacheKey];
    if (cached != null) {
      return Future<BitmapDescriptor>.value(cached);
    }
    final inFlight = _producerInFlight[cacheKey];
    if (inFlight != null) return inFlight;

    final future = _createProducerPhotoPin(
      cacheKey: cacheKey,
      photoUrl: photoUrl,
      producerInitials: producerInitials,
      rank: rank,
      stackLabel: stackLabel,
    ).whenComplete(() {
      _producerInFlight.remove(cacheKey);
    });
    _producerInFlight[cacheKey] = future;
    return future;
  }

  Future<BitmapDescriptor> _createProducerPhotoPin({
    required String cacheKey,
    required String? photoUrl,
    required String producerInitials,
    required int? rank,
    required String? stackLabel,
  }) async {
    final url = (photoUrl ?? '').trim();
    ui.Image? photo;
    if (_isRemoteUrl(url)) {
      photo = await _loadRemotePhotoImage(url);
    } else if (url.isNotEmpty) {
      final bytes = await _loadAssetBytes(url);
      if (bytes != null && bytes.isNotEmpty) {
        photo = await _decodeUiImage(bytes);
      }
    }

    final totalHeight =
        _producerLogicalHeight + (stackLabel != null ? stackBandHeight : 0.0);
    final resolvedRankPill =
        rank != null ? '#$rank' : (stackLabel != null ? 'PROD' : null);

    try {
      final pngBytes = await _paintPhotoPin(
        width: _producerLogicalWidth,
        baseHeight: _producerLogicalHeight,
        ringColor: const Color(0xFFF59E0B),
        innerRimColor: const Color(0xFFFDE68A),
        outerGlowColor: const Color(0xFFF59E0B).withValues(alpha: 0.56),
        photo: photo,
        fallbackInitials: _sanitizeInitials(producerInitials),
        isMemorial: false,
        isProducer: true,
        rankLabel: resolvedRankPill,
        stackLabel: stackLabel,
      );
      final descriptor = BitmapDescriptor.bytes(
        pngBytes,
        width: _producerLogicalWidth,
        height: totalHeight,
      );
      // Cache only real photos (or intentionally photo-less producers).
      if (photo != null || url.isEmpty) {
        _producerCache[cacheKey] = descriptor;
      }
      return descriptor;
    } finally {
      photo?.dispose();
    }
  }

  /// Renders a distinct, category-accented **Culture Spot Pin** (Studio mic /
  /// Label vinyl / Media broadcast / Venue stage / Streetwear tag) using
  /// [CultureSpotCategory.accentArgb].
  Future<BitmapDescriptor> buildCultureSpotPin({
    required CultureSpotCategory category,
    int? stackCount,
  }) async {
    final stackLabel = _resolveStackBadgeLabel(stackCount);
    final baseKey = 'culture|${category.wireValue}';
    final cacheKey = stackLabel == null ? baseKey : '$baseKey|s$stackLabel';
    final cached = _cultureSpotCache[cacheKey];
    if (cached != null) return cached;

    final totalHeight =
        _cultureLogicalHeight + (stackLabel != null ? stackBandHeight : 0.0);
    final pngBytes = await _paintCultureSpotPin(
      category: category,
      stackLabel: stackLabel,
    );
    final descriptor = BitmapDescriptor.bytes(
      pngBytes,
      width: _cultureLogicalWidth,
      height: totalHeight,
    );
    _cultureSpotCache[cacheKey] = descriptor;
    return descriptor;
  }

  Future<BitmapDescriptor> _createMemorialPin({
    required String cacheKey,
    required String? assetPath,
    required String? photoUrl,
    required Color ringColor,
    required String artistInitials,
    required String? stackLabel,
  }) async {
    ui.Image? portrait;
    var attemptedRemote = false;

    final remoteCandidate =
        (photoUrl ?? '').trim().isNotEmpty ? photoUrl!.trim() : null;
    final assetCandidate =
        (assetPath ?? '').trim().isNotEmpty ? assetPath!.trim() : null;

    if (remoteCandidate != null) {
      if (_isRemoteUrl(remoteCandidate)) {
        attemptedRemote = true;
        portrait = await _loadRemotePhotoImage(remoteCandidate);
      } else {
        final bytes = await _loadAssetBytes(remoteCandidate);
        if (bytes != null && bytes.isNotEmpty) {
          portrait = await _decodeUiImage(bytes);
        }
      }
    }

    if (portrait == null && assetCandidate != null) {
      if (_isRemoteUrl(assetCandidate)) {
        attemptedRemote = true;
        portrait = await _loadRemotePhotoImage(assetCandidate);
      } else {
        final bytes = await _loadAssetBytes(assetCandidate);
        if (bytes != null && bytes.isNotEmpty) {
          portrait = await _decodeUiImage(bytes);
        }
      }
    }

    final totalHeight =
        _memorialLogicalHeight + (stackLabel != null ? stackBandHeight : 0.0);

    try {
      final pngBytes = await _paintPhotoPin(
        width: _memorialLogicalWidth,
        baseHeight: _memorialLogicalHeight,
        ringColor: ringColor,
        innerRimColor: const Color(0xFFFDE68A),
        outerGlowColor: ringColor.withValues(alpha: 0.42),
        photo: portrait,
        fallbackInitials: _sanitizeInitials(artistInitials),
        isMemorial: true,
        stackLabel: stackLabel,
      );
      final descriptor = BitmapDescriptor.bytes(
        pngBytes,
        width: _memorialLogicalWidth,
        height: totalHeight,
      );
      // Do not poison the cache when a remote memorial portrait failed to load.
      if (portrait != null || !attemptedRemote) {
        _memorialCache[cacheKey] = descriptor;
      }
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
    int? stackCount,
  }) {
    final normalizedUrl = photoUrl.trim();
    final stackLabel = _resolveStackBadgeLabel(stackCount);
    final cacheKey = normalizedUrl.isNotEmpty
        ? _mugshotCacheKey(normalizedUrl, ringColor, stackLabel)
        : (stackLabel == null
            ? 'fallback|$incidentId|${ringColor.toARGB32()}'
            : 'fallback|$incidentId|${ringColor.toARGB32()}|s$stackLabel');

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
      stackLabel: stackLabel,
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
    required String? stackLabel,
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

    final totalHeight =
        _mugshotLogicalHeight + (stackLabel != null ? stackBandHeight : 0.0);

    try {
      final pngBytes = await _paintPhotoPin(
        width: _mugshotLogicalWidth,
        baseHeight: _mugshotLogicalHeight,
        ringColor: ringColor,
        innerRimColor: Colors.white,
        outerGlowColor: ringColor.withValues(alpha: 0.56),
        photo: mugshot,
        fallbackInitials: null,
        isMemorial: false,
        stackLabel: stackLabel,
      );
      final descriptor = BitmapDescriptor.bytes(
        pngBytes,
        width: _mugshotLogicalWidth,
        height: totalHeight,
      );
      if (mugshot != null) {
        _mugshotCache[cacheKey] = descriptor;
      }
      return descriptor;
    } finally {
      mugshot?.dispose();
    }
  }

  /// Convenience alias for [buildIncidentBadgePin].
  Future<BitmapDescriptor> buildIncidentBadge({
    required Color ringColor,
    required IconData glyph,
    required bool hasBooking,
    int? stackCount,
  }) =>
      buildIncidentBadgePin(
        ringColor: ringColor,
        glyph: glyph,
        hasBooking: hasBooking,
        stackCount: stackCount,
      );

  /// Renders a sleek dark circular incident badge pin (`#111827` center,
  /// colored luminous ring, vector glyph, optional booking indicator dot),
  /// cached by color + glyph + booking flag (+ optional hero stack badge).
  Future<BitmapDescriptor> buildIncidentBadgePin({
    required Color ringColor,
    required IconData glyph,
    required bool hasBooking,
    int? stackCount,
  }) async {
    final stackLabel = _resolveStackBadgeLabel(stackCount);
    final baseKey =
        '${ringColor.toARGB32()}|${glyph.codePoint}|${glyph.fontFamily ?? ''}|$hasBooking';
    final cacheKey = stackLabel == null ? baseKey : '$baseKey|s$stackLabel';
    final cached = _badgeCache[cacheKey];
    if (cached != null) {
      return cached;
    }

    final totalHeight =
        _badgeLogicalHeight + (stackLabel != null ? stackBandHeight : 0.0);
    final pngBytes = await _paintIncidentBadgePin(
      ringColor: ringColor,
      glyph: glyph,
      hasBooking: hasBooking,
      stackLabel: stackLabel,
    );
    final descriptor = BitmapDescriptor.bytes(
      pngBytes,
      width: _badgeLogicalWidth,
      height: totalHeight,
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

  /// Renders a distinctive glowing neon cyan/magenta circular Creator Pin
  /// (`62×74` logical px) with an outer neon halo, pulsing live ring, bottom
  /// pointer, and either decoded [coverImageUrl] art or a crisp neon
  /// equalizer/podcast-mic glyph.
  Future<BitmapDescriptor> buildCreatorPin({
    required String trackId,
    String? coverImageUrl,
    bool isPodcast = false,
    int? stackCount,
  }) {
    final normalizedUrl = (coverImageUrl ?? '').trim();
    final stackLabel = _resolveStackBadgeLabel(stackCount);
    final baseKey = 'creator|$trackId|$normalizedUrl|$isPodcast';
    final cacheKey = stackLabel == null ? baseKey : '$baseKey|s$stackLabel';
    final cached = _creatorCache[cacheKey];
    if (cached != null) {
      return Future<BitmapDescriptor>.value(cached);
    }
    final inFlight = _creatorInFlight[cacheKey];
    if (inFlight != null) {
      return inFlight;
    }

    final future = _createCreatorPin(
      cacheKey: cacheKey,
      coverImageUrl: normalizedUrl,
      isPodcast: isPodcast,
      stackLabel: stackLabel,
    ).whenComplete(() {
      _creatorInFlight.remove(cacheKey);
    });
    _creatorInFlight[cacheKey] = future;
    return future;
  }

  Future<BitmapDescriptor> _createCreatorPin({
    required String cacheKey,
    required String coverImageUrl,
    required bool isPodcast,
    required String? stackLabel,
  }) async {
    ui.Image? coverArt;
    if (coverImageUrl.isNotEmpty) {
      final cachedBytes = _fetchedPhotoBytesCache[coverImageUrl];
      if (cachedBytes != null && cachedBytes.isNotEmpty) {
        coverArt = await _decodeUiImage(cachedBytes);
      } else if (canRetryMugshot(coverImageUrl)) {
        final bytes = await _fetchRemotePhotoBytes(coverImageUrl);
        if (bytes != null && bytes.isNotEmpty) {
          coverArt = await _decodeUiImage(bytes);
          if (coverArt != null) {
            _fetchedPhotoBytesCache[coverImageUrl] = bytes;
            _failedFetchTimestamps.remove(coverImageUrl);
            _failedFetchCounts.remove(coverImageUrl);
          } else {
            _recordFetchFailure(coverImageUrl);
          }
        } else {
          _recordFetchFailure(coverImageUrl);
        }
      }
    }

    final totalHeight =
        _creatorLogicalHeight + (stackLabel != null ? stackBandHeight : 0.0);

    try {
      final pngBytes = await _paintCreatorPin(
        coverArt: coverArt,
        isPodcast: isPodcast,
        stackLabel: stackLabel,
      );
      final descriptor = BitmapDescriptor.bytes(
        pngBytes,
        width: _creatorLogicalWidth,
        height: totalHeight,
      );
      if (coverArt != null || coverImageUrl.isEmpty) {
        _creatorCache[cacheKey] = descriptor;
      }
      return descriptor;
    } finally {
      coverArt?.dispose();
    }
  }

  /// Renders a glowing crimson/gold Live Pin community thread badge (`50×60`
  /// logical px, or `50×76` with hero [stackCount] band) with a live halo,
  /// chat/thread icon, and comment count badge.
  Future<BitmapDescriptor> buildLivePin({
    required int commentCount,
    int? stackCount,
  }) async {
    final safeCount = commentCount < 0 ? 0 : commentCount;
    final bucketLabel = safeCount > 99 ? '99+' : '$safeCount';
    final stackLabel = _resolveStackBadgeLabel(stackCount);
    final baseKey = 'live_pin|$bucketLabel';
    final cacheKey = stackLabel == null ? baseKey : '$baseKey|s$stackLabel';
    final cached = _livePinCache[cacheKey];
    if (cached != null) {
      return cached;
    }

    final totalHeight =
        _livePinLogicalHeight + (stackLabel != null ? stackBandHeight : 0.0);
    final pngBytes = await _paintLivePin(
      countLabel: bucketLabel,
      stackLabel: stackLabel,
    );
    final descriptor = BitmapDescriptor.bytes(
      pngBytes,
      width: _livePinLogicalWidth,
      height: totalHeight,
    );
    _livePinCache[cacheKey] = descriptor;
    return descriptor;
  }

  /// Renders a cyan/gold City Legends • Roots Hero Pin (`56×66` logical px, or
  /// `56×82` with hero [stackCount] band) with zero crimson tones, displaying
  /// the legend's initials and a gold musical roots node emblem.
  Future<BitmapDescriptor> buildCityLegendPin({
    required String artistMbid,
    required String artistInitials,
    int? stackCount,
  }) async {
    final stackLabel = _resolveStackBadgeLabel(stackCount);
    final normalizedInitials = artistInitials.trim().isEmpty
        ? 'RL'
        : artistInitials.trim().toUpperCase();
    final baseKey = 'legend|$artistMbid|$normalizedInitials';
    final cacheKey = stackLabel == null ? baseKey : '$baseKey|s$stackLabel';
    final cached = _legendCache[cacheKey];
    if (cached != null) {
      return cached;
    }

    final totalHeight =
        _legendLogicalHeight + (stackLabel != null ? stackBandHeight : 0.0);
    final pngBytes = await _paintCityLegendPin(
      initials: normalizedInitials.length > 2
          ? normalizedInitials.substring(0, 2)
          : normalizedInitials,
      stackLabel: stackLabel,
    );
    final descriptor = BitmapDescriptor.bytes(
      pngBytes,
      width: _legendLogicalWidth,
      height: totalHeight,
    );
    _legendCache[cacheKey] = descriptor;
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
    required double baseHeight,
    required Color ringColor,
    required Color innerRimColor,
    required Color outerGlowColor,
    required ui.Image? photo,
    required String? fallbackInitials,
    required bool isMemorial,
    required String? stackLabel,
    bool isArtist = false,
    bool isDj = false,
    bool isProducer = false,
    String? rankLabel,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(_rasterScale, _rasterScale);

    final dyOffset = stackLabel != null ? stackBandHeight : 0.0;
    final totalHeight = baseHeight + dyOffset;
    final cx = width / 2;
    final circleRadius = (width / 2) - 5.5;
    final circleCy = circleRadius + 4.5;
    final tipY = baseHeight - 2.5;

    if (stackLabel != null) {
      _drawStackGhostRings(
        canvas: canvas,
        cx: cx,
        translatedCircleCy: circleCy + dyOffset,
        ringRadius: circleRadius + (isMemorial ? 2.0 : 1.6),
        accentColor: isMemorial ? const Color(0xFFF59E0B) : ringColor,
      );
      canvas.save();
      canvas.translate(0.0, dyOffset);
    }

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
    if (isDj) {
      // Electric violet + cyan vinyl dual glow halo.
      canvas.drawCircle(
        Offset(cx - 1.5, circleCy),
        circleRadius + 4.4,
        Paint()
          ..color = const Color(0xFF8B5CF6).withValues(alpha: 0.44)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0),
      );
      canvas.drawCircle(
        Offset(cx + 1.5, circleCy),
        circleRadius + 4.4,
        Paint()
          ..color = const Color(0xFF06B6D4).withValues(alpha: 0.42)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0),
      );
      canvas.drawCircle(
        Offset(cx, circleCy),
        circleRadius + 3.4,
        Paint()
          ..shader = ui.Gradient.sweep(
            Offset(cx, circleCy),
            const <Color>[
              Color(0xFF8B5CF6),
              Color(0xFF06B6D4),
              Color(0xFF8B5CF6),
            ],
            const <double>[0.0, 0.5, 1.0],
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    } else if (isProducer) {
      // Warm gold + amber MPC/studio-pad dual glow halo.
      canvas.drawCircle(
        Offset(cx - 1.5, circleCy),
        circleRadius + 4.4,
        Paint()
          ..color = const Color(0xFFF59E0B).withValues(alpha: 0.46)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0),
      );
      canvas.drawCircle(
        Offset(cx + 1.5, circleCy),
        circleRadius + 4.4,
        Paint()
          ..color = const Color(0xFFFB923C).withValues(alpha: 0.42)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0),
      );
      canvas.drawCircle(
        Offset(cx, circleCy),
        circleRadius + 3.4,
        Paint()
          ..shader = ui.Gradient.sweep(
            Offset(cx, circleCy),
            const <Color>[
              Color(0xFFF59E0B),
              Color(0xFFFB923C),
              Color(0xFFF59E0B),
            ],
            const <double>[0.0, 0.5, 1.0],
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    } else {
      canvas.drawCircle(
        Offset(cx, circleCy),
        circleRadius + (isMemorial ? 3.2 : 3.5),
        Paint()
          ..color = outerGlowColor
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.4),
      );
    }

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
    } else if (isDj) {
      // Electric violet -> cyan gradient vinyl ring + crisp cyan inner rim.
      canvas.drawCircle(
        Offset(cx, circleCy),
        circleRadius + 1.8,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(cx - circleRadius, circleCy - circleRadius),
            Offset(cx + circleRadius, circleCy + circleRadius),
            const <Color>[Color(0xFF8B5CF6), Color(0xFF06B6D4)],
          ),
      );
      canvas.drawCircle(
        Offset(cx, circleCy),
        circleRadius - 1.2,
        Paint()..color = innerRimColor,
      );
    } else if (isProducer) {
      // Warm gold -> amber gradient studio ring + crisp champagne inner rim.
      canvas.drawCircle(
        Offset(cx, circleCy),
        circleRadius + 1.8,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(cx - circleRadius, circleCy - circleRadius),
            Offset(cx + circleRadius, circleCy + circleRadius),
            const <Color>[Color(0xFFF59E0B), Color(0xFFFB923C)],
          ),
      );
      canvas.drawCircle(
        Offset(cx, circleCy),
        circleRadius - 1.2,
        Paint()..color = innerRimColor,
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
    } else if (isArtist) {
      // Gold ♪ badge node for Top 20 Rapper photo pins.
      canvas.drawCircle(
        badgeCenter,
        6.6,
        Paint()..color = const Color(0xFF0B0F17),
      );
      canvas.drawCircle(badgeCenter, 5.0, Paint()..color = innerRimColor);
      final notePainter = TextPainter(
        text: const TextSpan(
          text: '♪',
          style: TextStyle(
            color: Color(0xFF0B0F17),
            fontSize: 7.6,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      notePainter.paint(
        canvas,
        Offset(
          badgeCenter.dx - notePainter.width / 2,
          badgeCenter.dy - notePainter.height / 2,
        ),
      );
    } else if (isDj) {
      // Turntable vinyl disc badge node for Top 20 DJ photo pins.
      canvas.drawCircle(
        badgeCenter,
        7.0,
        Paint()..color = const Color(0xFF0B0F17),
      );
      canvas.drawCircle(
        badgeCenter,
        5.8,
        Paint()
          ..color = const Color(0xFF8B5CF6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      canvas.drawCircle(
        badgeCenter,
        3.2,
        Paint()..color = const Color(0xFF06B6D4),
      );
      canvas.drawCircle(
        badgeCenter,
        1.1,
        Paint()..color = const Color(0xFF0B0F17),
      );
    } else if (isProducer) {
      // MPC / 2x2 studio drum-pad badge node for Top 20 Producer photo pins.
      canvas.drawCircle(
        badgeCenter,
        7.0,
        Paint()..color = const Color(0xFF0B0F17),
      );
      canvas.drawCircle(
        badgeCenter,
        5.9,
        Paint()
          ..color = const Color(0xFFF59E0B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
      const padSize = 2.4;
      const padGap = 0.8;
      final padColors = <Color>[
        const Color(0xFFFDE68A),
        const Color(0xFFF59E0B),
        const Color(0xFFFB923C),
        const Color(0xFFFDE68A),
      ];
      for (var idx = 0; idx < 4; idx++) {
        final col = idx % 2;
        final row = idx ~/ 2;
        final left =
            badgeCenter.dx - padSize - padGap / 2 + col * (padSize + padGap);
        final top =
            badgeCenter.dy - padSize - padGap / 2 + row * (padSize + padGap);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(left, top, padSize, padSize),
            const Radius.circular(0.6),
          ),
          Paint()..color = padColors[idx],
        );
      }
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

    if (rankLabel != null) {
      // `#1`..`#20` (or `DJ`) rank pill centered on the bottom of the photo ring.
      final rankPainter = TextPainter(
        text: TextSpan(
          text: rankLabel,
          style: TextStyle(
            color: isDj ? Colors.white : const Color(0xFF0B0F17),
            fontSize: 9.2,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.1,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final pillW = math.max(22.0, rankPainter.width + 10.0);
      const pillH = 13.0;
      final pillRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, circleCy + circleRadius - 1.0),
          width: pillW,
          height: pillH,
        ),
        const Radius.circular(pillH / 2),
      );
      canvas.drawRRect(
        pillRect.inflate(1.4),
        Paint()..color = const Color(0xFF0B0F17),
      );
      if (isDj) {
        canvas.drawRRect(
          pillRect,
          Paint()
            ..shader = ui.Gradient.linear(
              pillRect.outerRect.centerLeft,
              pillRect.outerRect.centerRight,
              const <Color>[Color(0xFF8B5CF6), Color(0xFF06B6D4)],
            ),
        );
      } else if (isProducer) {
        canvas.drawRRect(
          pillRect,
          Paint()
            ..shader = ui.Gradient.linear(
              pillRect.outerRect.centerLeft,
              pillRect.outerRect.centerRight,
              const <Color>[Color(0xFFF59E0B), Color(0xFFFB923C)],
            ),
        );
      } else {
        canvas.drawRRect(pillRect, Paint()..color = innerRimColor);
      }
      rankPainter.paint(
        canvas,
        Offset(
          pillRect.center.dx - rankPainter.width / 2,
          pillRect.center.dy - rankPainter.height / 2,
        ),
      );
    }

    if (stackLabel != null) {
      canvas.restore();
      _drawStackCountPill(
        canvas: canvas,
        cx: cx,
        label: stackLabel,
        style: isMemorial
            ? _StackPillStyle.hipHopMemorial
            : (isArtist
                ? _StackPillStyle.cityLegends
                : (isDj
                    ? _StackPillStyle.topDjs
                    : (isProducer
                        ? _StackPillStyle.topProducers
                        : _StackPillStyle.liveCrime))),
      );
    }

    return _finishPng(recorder, width, totalHeight);
  }

  Future<Uint8List> _paintIncidentBadgePin({
    required Color ringColor,
    required IconData glyph,
    required bool hasBooking,
    required String? stackLabel,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(_rasterScale, _rasterScale);

    final dyOffset = stackLabel != null ? stackBandHeight : 0.0;
    final totalHeight = _badgeLogicalHeight + dyOffset;
    const cx = _badgeLogicalWidth / 2;
    const cy = 17.5;
    const radius = 14.5;
    const tipY = _badgeLogicalHeight - 2.0;

    if (stackLabel != null) {
      _drawStackGhostRings(
        canvas: canvas,
        cx: cx,
        translatedCircleCy: cy + dyOffset,
        ringRadius: radius,
        accentColor: ringColor,
      );
      canvas.save();
      canvas.translate(0.0, dyOffset);
    }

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

    if (stackLabel != null) {
      canvas.restore();
      _drawStackCountPill(
        canvas: canvas,
        cx: cx,
        label: stackLabel,
        style: _StackPillStyle.liveCrime,
      );
    }

    return _finishPng(recorder, _badgeLogicalWidth, totalHeight);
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

  Future<Uint8List> _paintCreatorPin({
    required ui.Image? coverArt,
    required bool isPodcast,
    required String? stackLabel,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(_rasterScale, _rasterScale);

    const width = _creatorLogicalWidth;
    const height = _creatorLogicalHeight;
    final dyOffset = stackLabel != null ? stackBandHeight : 0.0;
    final totalHeight = height + dyOffset;
    const cx = width / 2;
    const circleRadius = 22.0;
    const cy = 29.0;
    const tipY = height - 2.5;
    const neonCyan = Color(0xFF22D3EE);
    const neonMagenta = Color(0xFFEC4899);

    if (stackLabel != null) {
      _drawStackGhostRings(
        canvas: canvas,
        cx: cx,
        translatedCircleCy: cy + dyOffset,
        ringRadius: circleRadius + 1.8,
        accentColor: neonCyan,
      );
      canvas.save();
      canvas.translate(0.0, dyOffset);
    }

    // Outer neon cyan + magenta dual glow halo.
    canvas.drawCircle(
      const Offset(cx - 2.0, cy),
      circleRadius + 6.5,
      Paint()
        ..color = neonCyan.withValues(alpha: 0.36)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.5),
    );
    canvas.drawCircle(
      const Offset(cx + 2.0, cy),
      circleRadius + 6.5,
      Paint()
        ..color = neonMagenta.withValues(alpha: 0.36)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.5),
    );

    // Pulsing outer live ring.
    canvas.drawCircle(
      const Offset(cx, cy),
      circleRadius + 4.8,
      Paint()
        ..shader = ui.Gradient.sweep(
          const Offset(cx, cy),
          <Color>[neonCyan, neonMagenta, neonCyan],
          const <double>[0.0, 0.5, 1.0],
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Bottom pointer triangle in neon magenta/cyan gradient.
    final pointerPath = Path()
      ..moveTo(cx - 9.2, cy + circleRadius - 4.0)
      ..lineTo(cx, tipY)
      ..lineTo(cx + 9.2, cy + circleRadius - 4.0)
      ..close();
    canvas.drawPath(
      pointerPath,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(cx, cy + circleRadius - 4.0),
          const Offset(cx, tipY),
          <Color>[neonMagenta, neonCyan],
        ),
    );

    // Primary luminous neon gradient ring.
    canvas.drawCircle(
      const Offset(cx, cy),
      circleRadius + 1.8,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(cx - circleRadius, cy - circleRadius),
          const Offset(cx + circleRadius, cy + circleRadius),
          <Color>[neonCyan, neonMagenta],
        ),
    );

    // Dark center disc.
    const innerRadius = circleRadius - 2.2;
    final avatarRect = Rect.fromCircle(
      center: const Offset(cx, cy),
      radius: innerRadius,
    );
    canvas.drawCircle(
      const Offset(cx, cy),
      innerRadius,
      Paint()..color = const Color(0xFF0B1020),
    );

    if (coverArt != null) {
      canvas.save();
      canvas.clipPath(Path()..addOval(avatarRect));
      _drawCoverImage(canvas: canvas, image: coverArt, dstRect: avatarRect);
      canvas.restore();
    } else if (isPodcast) {
      _drawNeonMicIcon(canvas: canvas, center: const Offset(cx, cy));
    } else {
      _drawNeonEqualizerIcon(canvas: canvas, center: const Offset(cx, cy));
    }

    // Crisp inner rim.
    canvas.drawCircle(
      const Offset(cx, cy),
      innerRadius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Top-right glowing LIVE dot badge.
    const liveDot = Offset(cx + 16.5, cy - 16.5);
    canvas.drawCircle(
      liveDot,
      6.2,
      Paint()..color = const Color(0xFF0B0F17),
    );
    canvas.drawCircle(
      liveDot,
      4.5,
      Paint()..color = neonMagenta,
    );
    canvas.drawCircle(
      liveDot,
      2.1,
      Paint()..color = Colors.white,
    );

    if (stackLabel != null) {
      canvas.restore();
      _drawStackCountPill(
        canvas: canvas,
        cx: cx,
        label: stackLabel,
        style: _StackPillStyle.indieStream,
      );
    }

    return _finishPng(recorder, width, totalHeight);
  }

  void _drawNeonEqualizerIcon({
    required Canvas canvas,
    required Offset center,
  }) {
    final bars = <({double dx, double height, Color color})>[
      (dx: -8.5, height: 10.0, color: const Color(0xFF22D3EE)),
      (dx: -3.0, height: 19.0, color: const Color(0xFF67E8F9)),
      (dx: 2.5, height: 14.5, color: const Color(0xFFF472B6)),
      (dx: 8.0, height: 21.0, color: const Color(0xFFEC4899)),
    ];
    for (final bar in bars) {
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx + bar.dx, center.dy + 1.0),
          width: 3.4,
          height: bar.height,
        ),
        const Radius.circular(2.0),
      );
      canvas.drawRRect(rect, Paint()..color = bar.color);
    }
  }

  void _drawNeonMicIcon({
    required Canvas canvas,
    required Offset center,
  }) {
    final capsule = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy - 3.5),
        width: 9.0,
        height: 14.0,
      ),
      const Radius.circular(4.5),
    );
    canvas.drawRRect(
      capsule,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(center.dx, center.dy - 10.5),
          Offset(center.dx, center.dy + 3.5),
          <Color>[const Color(0xFF22D3EE), const Color(0xFFEC4899)],
        ),
    );
    final arcPaint = Paint()
      ..color = const Color(0xFF67E8F9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy - 1.5),
        width: 15.0,
        height: 15.0,
      ),
      0.15,
      math.pi - 0.3,
      false,
      arcPaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy + 6.0),
      Offset(center.dx, center.dy + 10.5),
      arcPaint,
    );
    canvas.drawLine(
      Offset(center.dx - 4.5, center.dy + 10.5),
      Offset(center.dx + 4.5, center.dy + 10.5),
      arcPaint,
    );
  }

  Future<Uint8List> _paintLivePin({
    required String countLabel,
    required String? stackLabel,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(_rasterScale, _rasterScale);

    const width = _livePinLogicalWidth;
    const height = _livePinLogicalHeight;
    final dyOffset = stackLabel != null ? stackBandHeight : 0.0;
    final totalHeight = height + dyOffset;
    const cx = width / 2;
    const cy = 23.0;
    const radius = 17.5;
    const tipY = height - 2.5;
    const crimson = Color(0xFFEF4444);
    const gold = Color(0xFFF59E0B);

    if (stackLabel != null) {
      _drawStackGhostRings(
        canvas: canvas,
        cx: cx,
        translatedCircleCy: cy + dyOffset,
        ringRadius: radius + 1.5,
        accentColor: gold,
      );
      canvas.save();
      canvas.translate(0.0, dyOffset);
    }

    // Outer crimson/gold glow halo.
    canvas.drawCircle(
      const Offset(cx, cy),
      radius + 4.5,
      Paint()
        ..color = crimson.withValues(alpha: 0.42)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0),
    );

    // Pointer triangle.
    final pointer = Path()
      ..moveTo(cx - 7.5, cy + radius - 3.5)
      ..lineTo(cx, tipY)
      ..lineTo(cx + 7.5, cy + radius - 3.5)
      ..close();
    canvas.drawPath(pointer, Paint()..color = crimson);

    // Crimson/gold ring + dark interior.
    canvas.drawCircle(
      const Offset(cx, cy),
      radius + 1.5,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(cx - radius, cy - radius),
          const Offset(cx + radius, cy + radius),
          <Color>[crimson, gold],
        ),
    );
    canvas.drawCircle(
      const Offset(cx, cy),
      radius - 1.8,
      Paint()..color = const Color(0xFF131B29),
    );

    // Speech bubble icon in gold/white.
    final bubble = RRect.fromRectAndRadius(
      const Rect.fromLTWH(cx - 8.5, cy - 6.5, 17.0, 11.5),
      const Radius.circular(4.0),
    );
    canvas.drawRRect(bubble, Paint()..color = gold);
    final bubbleTail = Path()
      ..moveTo(cx - 3.5, cy + 4.5)
      ..lineTo(cx - 6.5, cy + 8.2)
      ..lineTo(cx + 0.5, cy + 4.5)
      ..close();
    canvas.drawPath(bubbleTail, Paint()..color = gold);

    // Crisp count inside bubble.
    final textPainter = TextPainter(
      text: TextSpan(
        text: countLabel,
        style: const TextStyle(
          color: Color(0xFF0B0F17),
          fontSize: 8.5,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(cx - textPainter.width / 2, cy - 0.8 - textPainter.height / 2),
    );

    // Top-right live pulse dot.
    const liveDot = Offset(cx + 12.5, cy - 12.5);
    canvas.drawCircle(liveDot, 4.8, Paint()..color = const Color(0xFF0B0F17));
    canvas.drawCircle(liveDot, 3.2, Paint()..color = crimson);

    if (stackLabel != null) {
      canvas.restore();
      _drawStackCountPill(
        canvas: canvas,
        cx: cx,
        label: stackLabel,
        style: _StackPillStyle.livePins,
      );
    }

    return _finishPng(recorder, width, totalHeight);
  }

  Future<Uint8List> _paintCityLegendPin({
    required String initials,
    required String? stackLabel,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(_rasterScale, _rasterScale);

    const width = _legendLogicalWidth;
    const height = _legendLogicalHeight;
    final dyOffset = stackLabel != null ? stackBandHeight : 0.0;
    final totalHeight = height + dyOffset;
    const cx = width / 2;
    const cy = 25.0;
    const radius = 20.0;
    const tipY = height - 2.5;
    const cyan = Color(0xFF06B6D4);
    const brightCyan = Color(0xFF22D3EE);
    const gold = Color(0xFFF59E0B);

    if (stackLabel != null) {
      _drawStackGhostRings(
        canvas: canvas,
        cx: cx,
        translatedCircleCy: cy + dyOffset,
        ringRadius: radius + 1.8,
        accentColor: cyan,
      );
      canvas.save();
      canvas.translate(0.0, dyOffset);
    }

    // Soft cyan/gold ambient glow (strictly zero crimson).
    canvas.drawCircle(
      const Offset(cx, cy),
      radius + 5.0,
      Paint()
        ..color = cyan.withValues(alpha: 0.40)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.2),
    );

    // Pointer triangle.
    final pointer = Path()
      ..moveTo(cx - 8.2, cy + radius - 3.6)
      ..lineTo(cx, tipY)
      ..lineTo(cx + 8.2, cy + radius - 3.6)
      ..close();
    canvas.drawPath(
      pointer,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(cx, cy + radius - 4),
          const Offset(cx, tipY),
          const <Color>[cyan, gold],
        ),
    );

    // Cyan-to-gold emblem ring + deep obsidian interior.
    canvas.drawCircle(
      const Offset(cx, cy),
      radius + 1.8,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(cx - radius, cy - radius),
          const Offset(cx + radius, cy + radius),
          const <Color>[brightCyan, cyan, gold],
          const <double>[0.0, 0.55, 1.0],
        ),
    );
    canvas.drawCircle(
      const Offset(cx, cy),
      radius - 2.0,
      Paint()..color = const Color(0xFF0E1726),
    );

    // Subtle branching roots motif behind initials.
    final branchPaint = Paint()
      ..color = cyan.withValues(alpha: 0.28)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      const Offset(cx, cy + 5.0),
      const Offset(cx - 7.5, cy + 12.0),
      branchPaint,
    );
    canvas.drawLine(
      const Offset(cx, cy + 5.0),
      const Offset(cx + 7.5, cy + 12.0),
      branchPaint,
    );
    canvas.drawLine(
      const Offset(cx, cy - 11.5),
      const Offset(cx, cy + 5.0),
      branchPaint,
    );

    // Crisp artist initials.
    final textPainter = TextPainter(
      text: TextSpan(
        text: initials,
        style: const TextStyle(
          color: Color(0xFFFDE68A),
          fontSize: 13.5,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.4,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(cx - textPainter.width / 2, cy - 1.5 - textPainter.height / 2),
    );

    // Top-right gold music/roots badge node.
    const badgeCenter = Offset(cx + 14.0, cy - 13.5);
    canvas.drawCircle(
      badgeCenter,
      6.4,
      Paint()..color = const Color(0xFF0B0F17),
    );
    canvas.drawCircle(badgeCenter, 4.9, Paint()..color = gold);
    final notePainter = TextPainter(
      text: const TextSpan(
        text: '♪',
        style: TextStyle(
          color: Color(0xFF0B0F17),
          fontSize: 7.4,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    notePainter.paint(
      canvas,
      Offset(
        badgeCenter.dx - notePainter.width / 2,
        badgeCenter.dy - notePainter.height / 2,
      ),
    );

    if (stackLabel != null) {
      canvas.restore();
      _drawStackCountPill(
        canvas: canvas,
        cx: cx,
        label: stackLabel,
        style: _StackPillStyle.cityLegends,
      );
    }

    return _finishPng(recorder, width, totalHeight);
  }

  Future<Uint8List> _paintCultureSpotPin({
    required CultureSpotCategory category,
    required String? stackLabel,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(_rasterScale, _rasterScale);

    const width = _cultureLogicalWidth;
    const height = _cultureLogicalHeight;
    final dyOffset = stackLabel != null ? stackBandHeight : 0.0;
    final totalHeight = height + dyOffset;
    const cx = width / 2;
    const cy = 20.0;
    const radius = 15.5;
    const tipY = height - 2.0;
    final accent = Color(category.accentArgb);

    if (stackLabel != null) {
      _drawStackGhostRings(
        canvas: canvas,
        cx: cx,
        translatedCircleCy: cy + dyOffset,
        ringRadius: radius + 1.4,
        accentColor: accent,
      );
      canvas.save();
      canvas.translate(0.0, dyOffset);
    }

    // Ambient category glow.
    canvas.drawCircle(
      const Offset(cx, cy),
      radius + 3.8,
      Paint()
        ..color = accent.withValues(alpha: 0.36)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.2),
    );

    // Bottom pointer triangle.
    final pointer = Path()
      ..moveTo(cx - 6.6, cy + radius - 3.2)
      ..lineTo(cx, tipY)
      ..lineTo(cx + 6.6, cy + radius - 3.2)
      ..close();
    canvas.drawPath(pointer, Paint()..color = accent);

    // Category accent ring + obsidian core.
    canvas.drawCircle(
      const Offset(cx, cy),
      radius + 1.4,
      Paint()..color = accent,
    );
    canvas.drawCircle(
      const Offset(cx, cy),
      radius - 1.8,
      Paint()..color = const Color(0xFF0E1624),
    );

    // Distinct category vector glyph in crisp accent/white.
    _drawCultureSpotGlyph(
      canvas: canvas,
      center: const Offset(cx, cy),
      category: category,
      accent: accent,
    );

    if (stackLabel != null) {
      canvas.restore();
      _drawStackCountPill(
        canvas: canvas,
        cx: cx,
        label: stackLabel,
        style: _StackPillStyle.cultureSpots,
      );
    }

    return _finishPng(recorder, width, totalHeight);
  }

  void _drawCultureSpotGlyph({
    required Canvas canvas,
    required Offset center,
    required CultureSpotCategory category,
    required Color accent,
  }) {
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final accentFill = Paint()..color = accent;

    switch (category) {
      case CultureSpotCategory.studio:
        // Studio condenser mic.
        final capsule = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(center.dx, center.dy - 2.6),
            width: 6.4,
            height: 9.4,
          ),
          const Radius.circular(3.2),
        );
        canvas.drawRRect(capsule, accentFill);
        canvas.drawRRect(capsule, stroke..strokeWidth = 1.2);
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(center.dx, center.dy - 1.2),
            width: 11.4,
            height: 11.0,
          ),
          0.15,
          math.pi - 0.3,
          false,
          stroke..strokeWidth = 1.5,
        );
        canvas.drawLine(
          Offset(center.dx, center.dy + 4.3),
          Offset(center.dx, center.dy + 7.6),
          stroke,
        );
        canvas.drawLine(
          Offset(center.dx - 3.6, center.dy + 7.6),
          Offset(center.dx + 3.6, center.dy + 7.6),
          stroke,
        );
      case CultureSpotCategory.label:
        // Vinyl record disc with center spindle.
        canvas.drawCircle(center, 7.6, stroke..strokeWidth = 1.6);
        canvas.drawCircle(
          center,
          4.8,
          Paint()
            ..color = accent.withValues(alpha: 0.75)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0,
        );
        canvas.drawCircle(center, 2.5, accentFill);
        canvas.drawCircle(center, 1.0, Paint()..color = const Color(0xFF0E1624));
      case CultureSpotCategory.mediaRadioPodcast:
        // Broadcast tower / podcast waves.
        canvas.drawCircle(center, 2.2, accentFill);
        for (final r in const <double>[5.2, 8.2]) {
          canvas.drawArc(
            Rect.fromCircle(center: center, radius: r),
            -0.75,
            1.5,
            false,
            stroke..strokeWidth = 1.4,
          );
          canvas.drawArc(
            Rect.fromCircle(center: center, radius: r),
            math.pi - 0.75,
            1.5,
            false,
            stroke..strokeWidth = 1.4,
          );
        }
        canvas.drawLine(
          Offset(center.dx, center.dy + 2.4),
          Offset(center.dx, center.dy + 7.5),
          stroke..strokeWidth = 1.5,
        );
      case CultureSpotCategory.venueClub:
        // Stage spotlight / crowd star.
        _drawStar(
          canvas: canvas,
          center: Offset(center.dx, center.dy - 0.5),
          outerRadius: 7.4,
          innerRadius: 3.4,
          color: accent,
        );
        canvas.drawCircle(
          Offset(center.dx, center.dy - 0.5),
          2.2,
          Paint()..color = Colors.white,
        );
      case CultureSpotCategory.streetwear:
        // Streetwear hang-tag / tee silhouette.
        final tag = Path()
          ..moveTo(center.dx - 6.0, center.dy - 5.5)
          ..lineTo(center.dx + 0.5, center.dy - 5.5)
          ..lineTo(center.dx + 6.6, center.dy + 0.8)
          ..lineTo(center.dx + 0.8, center.dy + 6.6)
          ..lineTo(center.dx - 5.5, center.dy + 0.3)
          ..close();
        canvas.drawPath(tag, accentFill);
        canvas.drawPath(tag, stroke..strokeWidth = 1.3);
        canvas.drawCircle(
          Offset(center.dx - 2.6, center.dy - 2.4),
          1.3,
          Paint()..color = const Color(0xFF0E1624),
        );
    }
  }

  void _drawStackGhostRings({
    required Canvas canvas,
    required double cx,
    required double translatedCircleCy,
    required double ringRadius,
    required Color accentColor,
  }) {
    const baseFill = Color(0xFF0B0F17);

    // Ghost ring 2 (backmost, offset y -6).
    final center2 = Offset(cx, translatedCircleCy - 6.0);
    canvas.drawCircle(center2, ringRadius, Paint()..color = baseFill);
    canvas.drawCircle(
      center2,
      ringRadius,
      Paint()
        ..color = accentColor.withValues(alpha: 0.30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // Ghost ring 1 (middle, offset y -3).
    final center1 = Offset(cx, translatedCircleCy - 3.0);
    canvas.drawCircle(center1, ringRadius, Paint()..color = baseFill);
    canvas.drawCircle(
      center1,
      ringRadius,
      Paint()
        ..color = accentColor.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  void _drawStackCountPill({
    required Canvas canvas,
    required double cx,
    required String label,
    required _StackPillStyle style,
  }) {
    final Color textColor = switch (style) {
      _StackPillStyle.liveCrime => Colors.white,
      _StackPillStyle.hipHopMemorial => const Color(0xFF0B0F17),
      _StackPillStyle.indieStream => Colors.white,
      _StackPillStyle.livePins => const Color(0xFFF59E0B),
      _StackPillStyle.cityLegends => const Color(0xFF0B0F17),
      _StackPillStyle.cultureSpots => Colors.white,
      _StackPillStyle.topDjs => Colors.white,
      _StackPillStyle.topProducers => const Color(0xFF0B0F17),
    };

    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: textColor,
          fontSize: 9.5,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.2,
          shadows: (style == _StackPillStyle.indieStream ||
                  style == _StackPillStyle.topDjs)
              ? const <Shadow>[
                  Shadow(
                    color: Color(0x99000000),
                    blurRadius: 1.0,
                    offset: Offset(0, 0.8),
                  ),
                ]
              : null,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    const pillHeight = 15.0;
    const pillRadius = Radius.circular(7.5);
    final pillWidth = math.max(20.0, textPainter.width + 10.0);
    final pillRect = Rect.fromLTWH(
      cx - pillWidth / 2,
      0.5,
      pillWidth,
      pillHeight,
    );
    final pillRRect = RRect.fromRectAndRadius(pillRect, pillRadius);

    // Drop shadow (#000000@45%, blur 2).
    canvas.drawRRect(
      pillRRect.shift(const Offset(0, 1.0)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0),
    );

    // 1.6px dark outline (#0B0F17) behind pill for crisp contrast.
    canvas.drawRRect(
      pillRRect.inflate(0.8),
      Paint()..color = const Color(0xFF0B0F17),
    );

    switch (style) {
      case _StackPillStyle.liveCrime:
        canvas.drawRRect(
          pillRRect,
          Paint()..color = const Color(0xFFEF4444),
        );
      case _StackPillStyle.hipHopMemorial:
        canvas.drawRRect(
          pillRRect,
          Paint()
            ..shader = ui.Gradient.linear(
              pillRect.topCenter,
              pillRect.bottomCenter,
              const <Color>[Color(0xFFFDE68A), Color(0xFFF59E0B)],
            ),
        );
      case _StackPillStyle.indieStream:
        canvas.drawRRect(
          pillRRect,
          Paint()
            ..shader = ui.Gradient.linear(
              pillRect.centerLeft,
              pillRect.centerRight,
              const <Color>[Color(0xFF22D3EE), Color(0xFFEC4899)],
            ),
        );
      case _StackPillStyle.livePins:
        canvas.drawRRect(
          pillRRect,
          Paint()..color = const Color(0xFF131B29),
        );
        canvas.drawRRect(
          pillRRect.deflate(0.7),
          Paint()
            ..shader = ui.Gradient.linear(
              pillRect.centerLeft,
              pillRect.centerRight,
              const <Color>[Color(0xFFEF4444), Color(0xFFF59E0B)],
            )
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
      case _StackPillStyle.cityLegends:
        canvas.drawRRect(
          pillRRect,
          Paint()
            ..shader = ui.Gradient.linear(
              pillRect.centerLeft,
              pillRect.centerRight,
              const <Color>[Color(0xFF06B6D4), Color(0xFFF59E0B)],
            ),
        );
      case _StackPillStyle.cultureSpots:
        canvas.drawRRect(
          pillRRect,
          Paint()
            ..shader = ui.Gradient.linear(
              pillRect.centerLeft,
              pillRect.centerRight,
              const <Color>[Color(0xFFA855F7), Color(0xFF38BDF8)],
            ),
        );
      case _StackPillStyle.topDjs:
        canvas.drawRRect(
          pillRRect,
          Paint()
            ..shader = ui.Gradient.linear(
              pillRect.centerLeft,
              pillRect.centerRight,
              const <Color>[Color(0xFF8B5CF6), Color(0xFF06B6D4)],
            ),
        );
      case _StackPillStyle.topProducers:
        canvas.drawRRect(
          pillRRect,
          Paint()
            ..shader = ui.Gradient.linear(
              pillRect.centerLeft,
              pillRect.centerRight,
              const <Color>[Color(0xFFF59E0B), Color(0xFFFB923C)],
            ),
        );
    }

    textPainter.paint(
      canvas,
      Offset(
        cx - textPainter.width / 2,
        pillRect.center.dy - textPainter.height / 2,
      ),
    );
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
