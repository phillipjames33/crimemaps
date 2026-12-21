import 'dart:convert';

import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;

import '../domain/roots_models.dart';

/// Fetches official 30-second audio previews directly from Apple's iTunes
/// Search/Lookup API without proxying or caching audio bytes.
///
/// Guardrails enforced:
/// - Prefers `/lookup?id={itunesArtistId}&entity=song` to avoid song-title
///   collisions (e.g., searching "Ma Rainey" returning songs titled about her).
/// - Fallback `/search` applies a normalized artist-name guard.
/// - Caches metadata in memory + optional `hive_ce` box for 7 days.
/// - Enforces a sliding-window <= 20 req/min rate limiter.
/// - Fails gracefully offline so tests and air-gapped clients never throw.
class ItunesPreviewService {
  ItunesPreviewService({
    http.Client? httpClient,
    this.cacheTtl = const Duration(days: 7),
    this.maxRequestsPerMinute = 20,
    this.requestTimeout = const Duration(seconds: 6),
    this.enableHiveCache = true,
    this.offlineOnly = false,
    DateTime Function()? clock,
  }) : _httpClient = httpClient ?? http.Client(),
       _clock = clock ?? DateTime.now;

  static const String cacheBoxName = 'roots_itunes_previews_box';
  static const String _baseHost = 'itunes.apple.com';

  final http.Client _httpClient;
  final Duration cacheTtl;
  final int maxRequestsPerMinute;
  final Duration requestTimeout;
  final bool enableHiveCache;
  final bool offlineOnly;
  final DateTime Function() _clock;

  final Map<String, _CachedPreviewList> _memoryCache =
      <String, _CachedPreviewList>{};
  final List<DateTime> _requestTimestamps = <DateTime>[];

  /// Fetches up to [limit] playable 30-second preview tracks for [artistName].
  ///
  /// When [itunesArtistId] is provided, queries Apple's deterministic artist
  /// lookup endpoint directly.
  Future<List<PreviewTrack>> fetchPreviews({
    required String artistName,
    int? itunesArtistId,
    int limit = 5,
  }) async {
    final trimmedName = artistName.trim();
    if (trimmedName.isEmpty && itunesArtistId == null) {
      return const <PreviewTrack>[];
    }
    final safeLimit = limit.clamp(1, 20);
    final cacheKey = itunesArtistId != null
        ? 'id:${itunesArtistId}_$safeLimit'
        : 'name:${normalizeName(trimmedName)}_$safeLimit';

    final now = _clock().toUtc();

    final memHit = _memoryCache[cacheKey];
    if (memHit != null && now.isBefore(memHit.expiresAt)) {
      return memHit.tracks;
    }

    final hiveHit = await _readHiveCache(cacheKey, now);
    if (hiveHit != null) {
      _memoryCache[cacheKey] = hiveHit;
      return hiveHit.tracks;
    }

    if (offlineOnly || !_consumeRateLimitToken(now)) {
      return const <PreviewTrack>[];
    }

    final uri = itunesArtistId != null
        ? Uri.https(_baseHost, '/lookup', <String, String>{
            'id': itunesArtistId.toString(),
            'entity': 'song',
            'limit': safeLimit.toString(),
            'country': 'US',
          })
        : Uri.https(_baseHost, '/search', <String, String>{
            'term': trimmedName,
            'media': 'music',
            'entity': 'song',
            'attribute': 'artistTerm',
            'limit': (safeLimit * 2).toString(),
            'country': 'US',
          });

    try {
      final response = await _httpClient.get(uri).timeout(requestTimeout);
      if (response.statusCode != 200) {
        return const <PreviewTrack>[];
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<Object?, Object?>) {
        return const <PreviewTrack>[];
      }
      final rawResults = decoded['results'];
      if (rawResults is! List) {
        return const <PreviewTrack>[];
      }

      final expiresAt = now.add(cacheTtl);
      final tracks = <PreviewTrack>[];
      final seenTrackIds = <String>{};

      for (final item in rawResults) {
        if (item is! Map<Object?, Object?>) continue;
        final map = <String, dynamic>{};
        item.forEach((k, v) {
          if (k != null) map[k.toString()] = v;
        });
        if (map['wrapperType']?.toString() != 'track') continue;
        if (map['kind'] != null && map['kind'].toString() != 'song') continue;

        final returnedArtist = map['artistName']?.toString().trim() ?? '';
        if (itunesArtistId == null &&
            !matchesArtistName(trimmedName, returnedArtist)) {
          continue;
        }

        final trackId = map['trackId']?.toString().trim() ?? '';
        final trackName = map['trackName']?.toString().trim() ?? '';
        final storeUrl = map['trackViewUrl']?.toString().trim() ?? '';
        final previewUrl = map['previewUrl']?.toString().trim() ?? '';
        if (trackId.isEmpty ||
            trackName.isEmpty ||
            storeUrl.isEmpty ||
            previewUrl.isEmpty) {
          continue;
        }
        if (!seenTrackIds.add(trackId)) continue;

        final rawArtwork = map['artworkUrl100']?.toString().trim();
        final artworkUrl = (rawArtwork != null && rawArtwork.isNotEmpty)
            ? rawArtwork.replaceAll('100x100bb', '600x600bb')
            : null;
        final releaseYear = _parseReleaseYear(map['releaseDate']?.toString());

        tracks.add(
          PreviewTrack(
            id: 'itunes_$trackId',
            title: trackName,
            artistName: returnedArtist.isNotEmpty ? returnedArtist : trimmedName,
            albumTitle: _nonEmpty(map['collectionName']?.toString()),
            releaseYear: releaseYear,
            previewUrl: previewUrl,
            storeUrl: storeUrl,
            artworkUrl: artworkUrl,
            provider: 'itunes',
            providerTrackId: trackId,
            isrc: _nonEmpty(map['isrc']?.toString()),
            expiresAt: expiresAt,
          ),
        );

        if (tracks.length >= safeLimit) break;
      }

      final entry = _CachedPreviewList(tracks: tracks, expiresAt: expiresAt);
      _memoryCache[cacheKey] = entry;
      await _writeHiveCache(cacheKey, entry);
      return tracks;
    } catch (_) {
      // Offline, DNS error, timeout, or invalid payload: return empty safely.
      return const <PreviewTrack>[];
    }
  }

  /// Fetches previews directly using a [RootsArtist] node.
  Future<List<PreviewTrack>> fetchForArtist(
    RootsArtist artist, {
    int limit = 5,
  }) {
    return fetchPreviews(
      artistName: artist.name,
      itunesArtistId: artist.itunesArtistId,
      limit: limit,
    );
  }

  /// Clears in-memory cached entries (useful in tests or forced refresh).
  void clearMemoryCache() {
    _memoryCache.clear();
    _requestTimestamps.clear();
  }

  /// Releases the underlying HTTP client.
  void dispose() {
    _httpClient.close();
  }

  /// Normalizes artist names for accent/punctuation-insensitive comparison.
  static String normalizeName(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'\(.*?\)'), '')
        .replaceAll('&', 'and')
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .trim();
  }

  /// Guards `/search` fallback responses against song-title collisions.
  static bool matchesArtistName(String queryArtist, String returnedArtist) {
    final q = normalizeName(queryArtist);
    final r = normalizeName(returnedArtist);
    if (q.isEmpty || r.isEmpty) return false;
    if (r == q) return true;
    // Allow leading "the " differences or featured billing containing artist.
    final qNoThe = q.startsWith('the ') ? q.substring(4) : q;
    final rNoThe = r.startsWith('the ') ? r.substring(4) : r;
    if (rNoThe == qNoThe) return true;
    final primaryReturned = rNoThe
        .split(RegExp(r'\s+(feat|ft|with|x|and)\s+'))
        .first
        .trim();
    return primaryReturned == qNoThe;
  }

  bool _consumeRateLimitToken(DateTime nowUtc) {
    final windowStart = nowUtc.subtract(const Duration(minutes: 1));
    _requestTimestamps.removeWhere((ts) => !ts.isAfter(windowStart));
    if (_requestTimestamps.length >= maxRequestsPerMinute) {
      return false;
    }
    _requestTimestamps.add(nowUtc);
    return true;
  }

  Future<_CachedPreviewList?> _readHiveCache(
    String cacheKey,
    DateTime nowUtc,
  ) async {
    if (!enableHiveCache) return null;
    try {
      final box = await _openBox();
      if (box == null) return null;
      final raw = box.get(cacheKey);
      if (raw is! String || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<Object?, Object?>) return null;
      final expRaw = decoded['expiresAt']?.toString();
      final expiresAt = expRaw == null
          ? null
          : DateTime.tryParse(expRaw)?.toUtc();
      if (expiresAt == null || !nowUtc.isBefore(expiresAt)) {
        await box.delete(cacheKey);
        return null;
      }
      final rawTracks = decoded['tracks'];
      if (rawTracks is! List) return null;
      final tracks = rawTracks
          .whereType<Map<Object?, Object?>>()
          .map((item) {
            final map = <String, dynamic>{};
            item.forEach((k, v) {
              if (k != null) map[k.toString()] = v;
            });
            return PreviewTrack.fromJson(map);
          })
          .toList(growable: false);
      return _CachedPreviewList(tracks: tracks, expiresAt: expiresAt);
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeHiveCache(String cacheKey, _CachedPreviewList entry) async {
    if (!enableHiveCache) return;
    try {
      final box = await _openBox();
      if (box == null) return;
      final payload = jsonEncode(<String, dynamic>{
        'expiresAt': entry.expiresAt.toUtc().toIso8601String(),
        'tracks': entry.tracks.map((t) => t.toJson()).toList(growable: false),
      });
      await box.put(cacheKey, payload);
    } catch (_) {
      // Cache persistence is best-effort.
    }
  }

  Future<Box<dynamic>?> _openBox() async {
    try {
      if (Hive.isBoxOpen(cacheBoxName)) {
        return Hive.box<dynamic>(cacheBoxName);
      }
      return await Hive.openBox<dynamic>(cacheBoxName);
    } catch (_) {
      return null;
    }
  }

  static int? _parseReleaseYear(String? rawDate) {
    if (rawDate == null || rawDate.length < 4) return null;
    return int.tryParse(rawDate.substring(0, 4));
  }

  static String? _nonEmpty(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }
}

class _CachedPreviewList {
  const _CachedPreviewList({
    required this.tracks,
    required this.expiresAt,
  });

  final List<PreviewTrack> tracks;
  final DateTime expiresAt;
}
