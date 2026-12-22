import 'dart:collection';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_ce/hive.dart';

import '../../geo_radio/domain/track_model.dart';
import '../domain/roots_models.dart';
import 'curated_roots_catalog.dart';
import 'itunes_preview_service.dart';

/// Primary repository implementing [RootsGraphSource] over:
/// 1. Offline bundled [CuratedRootsCatalog] (35 U.S. metros + 27 pioneers).
/// 2. Optional live Firestore enrichment (`roots_artists`, `roots_edges`).
/// 3. Official Apple [ItunesPreviewService] 30-second CDN previews.
/// 4. Offline-first Digital Wristband bookmarks in `hive_ce`
///    (`roots_bookmarks_box`), synced to `users/{uid}/roots_bookmarks` when
///    signed in.
class RootsRepository implements RootsGraphSource {
  RootsRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    ItunesPreviewService? previewService,
    this.enableHive = true,
    this.enableFirestoreEnrichment = true,
    DateTime Function()? clock,
  }) : _firestoreOverride = firestore,
       _authOverride = auth,
       _previewService = previewService ?? ItunesPreviewService(),
       _clock = clock ?? DateTime.now;

  static const String bookmarksBoxName = 'roots_bookmarks_box';

  final FirebaseFirestore? _firestoreOverride;
  final FirebaseAuth? _authOverride;
  final ItunesPreviewService _previewService;
  final bool enableHive;
  final bool enableFirestoreEnrichment;
  final DateTime Function() _clock;

  final Map<String, RootsBookmark> _memoryBookmarks = <String, RootsBookmark>{};
  final Map<String, String> _resolvedPhotoCache = <String, String>{};
  bool _loadedBookmarksFromHive = false;

  FirebaseFirestore? get _firestore {
    if (_firestoreOverride != null) return _firestoreOverride;
    if (!enableFirestoreEnrichment) return null;
    try {
      if (Firebase.apps.isEmpty) return null;
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  FirebaseAuth? get _auth {
    if (_authOverride != null) return _authOverride;
    try {
      if (Firebase.apps.isEmpty) return null;
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<RootsArtist?> getArtistByMbid(String mbid) async {
    final normalized = mbid.trim().toLowerCase();
    if (normalized.isEmpty) return null;

    final local = CuratedRootsCatalog.artistsByMbid[normalized];
    final db = _firestore;
    if (db == null) return local;

    try {
      final snap = await db.collection('roots_artists').doc(normalized).get();
      if (!snap.exists || snap.data() == null) return local;
      final remote = RootsArtist.fromJson(snap.data()!);
      if (local == null) return remote;
      return _mergeArtist(local, remote);
    } catch (_) {
      return local;
    }
  }

  @override
  Future<List<RootsArtist>> getArtistsForCity(String citySlug) async {
    final normalized = citySlug.trim().toLowerCase();
    if (normalized.isEmpty) return const <RootsArtist>[];

    final matches = CuratedRootsCatalog.artists
        .where((a) => (a.originCitySlug ?? '').toLowerCase() == normalized)
        .toList(growable: false);

    final sorted = List<RootsArtist>.from(matches)
      ..sort((a, b) {
        if (a.isHipHopLegend != b.isHipHopLegend) {
          return a.isHipHopLegend ? -1 : 1;
        }
        return (a.activeStartYear ?? 9999).compareTo(b.activeStartYear ?? 9999);
      });
    return List<RootsArtist>.unmodifiable(sorted);
  }

  /// Returns the strictly ranked Top 20 rappers (`cityRank` 1..20) for
  /// [citySlug], ordered ascending by `cityRank`.
  List<RootsArtist> getTop20ForCity(String citySlug) {
    final normalized = citySlug.trim().toLowerCase();
    if (normalized.isEmpty) return const <RootsArtist>[];

    final ranked = CuratedRootsCatalog.artists
        .where(
          (a) =>
              (a.originCitySlug ?? '').toLowerCase() == normalized &&
              a.cityRank != null &&
              a.cityRank! >= 1 &&
              a.cityRank! <= 20,
        )
        .toList(growable: true)
      ..sort((a, b) => a.cityRank!.compareTo(b.cityRank!));

    return List<RootsArtist>.unmodifiable(ranked.take(20));
  }

  /// Resolves a crisp portrait/photo URL for [artist].
  ///
  /// Returns [RootsArtist.imageUrl] when present. Otherwise checks the
  /// in-memory cache, bundled [RootsArtist.topTracks] artwork, and finally
  /// fetches the artist's top track `artworkUrl` (upgraded `100x100bb` ->
  /// `300x300bb`) from [ItunesPreviewService] and caches the hit in memory.
  Future<String?> resolveArtistPhotoUrl(RootsArtist artist) async {
    final direct = artist.imageUrl?.trim() ?? '';
    if (direct.isNotEmpty) return direct;

    final cacheKey = artist.mbid.trim().toLowerCase();
    if (cacheKey.isNotEmpty) {
      final cached = _resolvedPhotoCache[cacheKey];
      if (cached != null && cached.isNotEmpty) return cached;
    }

    for (final track in artist.topTracks) {
      final upgraded = _upgradeArtworkUrl(track.artworkUrl);
      if (upgraded != null) {
        if (cacheKey.isNotEmpty) _resolvedPhotoCache[cacheKey] = upgraded;
        return upgraded;
      }
    }

    final tracks = await _previewService.fetchForArtist(artist, limit: 1);
    for (final track in tracks) {
      final upgraded = _upgradeArtworkUrl(track.artworkUrl);
      if (upgraded != null) {
        if (cacheKey.isNotEmpty) _resolvedPhotoCache[cacheKey] = upgraded;
        return upgraded;
      }
    }
    return null;
  }

  static String? _upgradeArtworkUrl(String? rawUrl) {
    final trimmed = rawUrl?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    return trimmed.replaceAll('100x100bb', '300x300bb');
  }

  @override
  Future<List<RootsArtist>> getAllCityLegends() async {
    final legends = CuratedRootsCatalog.artists
        .where((a) => a.isHipHopLegend && a.originCitySlug != null)
        .toList(growable: false);
    return List<RootsArtist>.unmodifiable(legends);
  }

  @override
  Future<List<RootsArtist>> searchArtists(
    String query, {
    int limit = 25,
  }) async {
    final normalized = query.trim().toLowerCase();
    final safeLimit = limit.clamp(1, 200);
    if (normalized.isEmpty) {
      return CuratedRootsCatalog.artists.take(safeLimit).toList(growable: false);
    }

    final exactPrefix = <RootsArtist>[];
    final containsMatches = <RootsArtist>[];

    for (final artist in CuratedRootsCatalog.artists) {
      final nameLower = artist.name.toLowerCase();
      if (nameLower.startsWith(normalized)) {
        exactPrefix.add(artist);
        continue;
      }
      final genreMatch = artist.primaryGenres.any(
        (g) => g.toLowerCase().contains(normalized),
      );
      final cityMatch =
          artist.originCity.toLowerCase().contains(normalized) ||
          (artist.originCitySlug ?? '').toLowerCase().contains(normalized) ||
          (artist.originStateCode ?? '').toLowerCase() == normalized;
      if (nameLower.contains(normalized) ||
          genreMatch ||
          cityMatch ||
          artist.bioSummary.toLowerCase().contains(normalized)) {
        containsMatches.add(artist);
      }
    }

    return <RootsArtist>[...exactPrefix, ...containsMatches]
        .take(safeLimit)
        .toList(growable: false);
  }

  @override
  Future<RootsArtist?> getArtistForMemorial(String memorialId) async {
    final trimmed = memorialId.trim();
    if (trimmed.isEmpty) return null;
    return CuratedRootsCatalog.artistsByMemorialId[trimmed];
  }

  @override
  Future<RootsEdgeEvidence?> getEdgeEvidence(String edgeId) async {
    final trimmed = edgeId.trim();
    if (trimmed.isEmpty) return null;

    final local = CuratedRootsCatalog.evidenceByEdgeId[trimmed];
    if (local != null) return local;

    final db = _firestore;
    if (db == null) return null;
    try {
      final snap = await db.collection('roots_edges').doc(trimmed).get();
      if (!snap.exists || snap.data() == null) return null;
      return RootsEdgeEvidence.fromJson(<String, dynamic>{
        'edgeId': trimmed,
        ...snap.data()!,
      });
    } catch (_) {
      return null;
    }
  }

  @override
  List<MuseumTrail> getMuseumTrails() => CuratedRootsCatalog.museumTrails;

  @override
  Future<List<PreviewTrack>> fetchArtistPreviews(
    RootsArtist artist, {
    int limit = 5,
  }) async {
    if (artist.topTracks.isNotEmpty) {
      final valid = artist.topTracks
          .where((t) => t.hasPlayablePreview)
          .take(limit)
          .toList(growable: false);
      if (valid.isNotEmpty) return valid;
    }
    return _previewService.fetchForArtist(artist, limit: limit);
  }

  /// Finds active local indie tracks linked to [mbid] via explicit mentor tags
  /// ([influenceMbidsByTrackId]), or falls back to active tracks rooted in the
  /// legend's home city when explicit tags are not yet supplied.
  ///
  /// Results are ranked with [preferredCitySlug] matches first, then by
  /// engagement (`playCount` descending).
  List<IndieTrack> fetchLocalIndieDescendants(
    String mbid,
    List<IndieTrack> allTracks, {
    Map<String, List<String>>? influenceMbidsByTrackId,
    String? preferredCitySlug,
  }) {
    final normalizedMbid = mbid.trim().toLowerCase();
    if (normalizedMbid.isEmpty || allTracks.isEmpty) {
      return const <IndieTrack>[];
    }

    final activeTracks = allTracks.where((t) => t.status == TrackStatus.active);
    final preferredCity = preferredCitySlug?.trim().toLowerCase();
    final legendCity = CuratedRootsCatalog
        .artistsByMbid[normalizedMbid]
        ?.originCitySlug
        ?.toLowerCase();

    final matched = <IndieTrack>[];
    if (influenceMbidsByTrackId != null && influenceMbidsByTrackId.isNotEmpty) {
      for (final track in activeTracks) {
        final tags = influenceMbidsByTrackId[track.id];
        if (tags != null &&
            tags.any((id) => id.trim().toLowerCase() == normalizedMbid)) {
          matched.add(track);
        }
      }
    } else if (legendCity != null && legendCity.isNotEmpty) {
      for (final track in activeTracks) {
        if (track.citySlug.trim().toLowerCase() == legendCity) {
          matched.add(track);
        }
      }
    }

    matched.sort((a, b) {
      if (preferredCity != null && preferredCity.isNotEmpty) {
        final aLocal = a.citySlug.trim().toLowerCase() == preferredCity;
        final bLocal = b.citySlug.trim().toLowerCase() == preferredCity;
        if (aLocal != bLocal) return aLocal ? -1 : 1;
      }
      if (legendCity != null && legendCity.isNotEmpty) {
        final aHome = a.citySlug.trim().toLowerCase() == legendCity;
        final bHome = b.citySlug.trim().toLowerCase() == legendCity;
        if (aHome != bHome) return aHome ? -1 : 1;
      }
      return b.playCount.compareTo(a.playCount);
    });

    return List<IndieTrack>.unmodifiable(matched);
  }

  /// Finds the shortest directed lineage path from ancestor [fromMbid] to
  /// descendant [toMbid] using BFS over inverted `followers[]` edges.
  ///
  /// Returns an empty list when no directed path exists within [maxDepth] hops.
  List<RootsArtist> findLineagePath(
    String fromMbid,
    String toMbid, {
    int maxDepth = 8,
  }) {
    final start = fromMbid.trim().toLowerCase();
    final goal = toMbid.trim().toLowerCase();
    final startNode = CuratedRootsCatalog.artistsByMbid[start];
    final goalNode = CuratedRootsCatalog.artistsByMbid[goal];
    if (startNode == null || goalNode == null) return const <RootsArtist>[];
    if (start == goal) return <RootsArtist>[startNode];

    final queue = Queue<List<String>>()..add(<String>[start]);
    final visited = <String>{start};

    while (queue.isNotEmpty) {
      final path = queue.removeFirst();
      if (path.length - 1 >= maxDepth) continue;
      final current = CuratedRootsCatalog.artistsByMbid[path.last];
      if (current == null) continue;

      for (final follower in current.followers) {
        final next = follower.mbid.toLowerCase();
        if (!visited.add(next)) continue;
        final nextPath = <String>[...path, next];
        if (next == goal) {
          return nextPath
              .map((id) => CuratedRootsCatalog.artistsByMbid[id]!)
              .toList(growable: false);
        }
        queue.add(nextPath);
      }
    }

    return const <RootsArtist>[];
  }

  /// Computes a user's Sonic DNA Passport breakdown from Digital Wristband
  /// [bookmarks], walking up to 2 ancestor hops so modern artists reveal their
  /// historical genre/region roots.
  ///
  /// Slice percentages are guaranteed to sum to **exactly 100** whenever at
  /// least one artist is resolved.
  SonicDnaProfile computeSonicDna(List<RootsBookmark> bookmarks) {
    final resolvedArtists = <RootsArtist>[];
    final seenMbids = <String>{};

    for (final bookmark in bookmarks) {
      final mbid = bookmark.mbid?.trim().toLowerCase();
      RootsArtist? artist = (mbid != null && mbid.isNotEmpty)
          ? CuratedRootsCatalog.artistsByMbid[mbid]
          : null;
      if (artist == null && bookmark.type == 'artist') {
        artist = CuratedRootsCatalog.artistsByMbid[bookmark.id.toLowerCase()];
      }
      if (artist == null && bookmark.type == 'trail') {
        final trail = CuratedRootsCatalog.museumTrails
            .where((t) => t.id == bookmark.id)
            .firstOrNull;
        if (trail != null) {
          for (final trailMbid in trail.artistMbids) {
            final stop =
                CuratedRootsCatalog.artistsByMbid[trailMbid.toLowerCase()];
            if (stop != null && seenMbids.add(stop.mbid)) {
              resolvedArtists.add(stop);
            }
          }
        }
        continue;
      }
      if (artist != null && seenMbids.add(artist.mbid)) {
        resolvedArtists.add(artist);
      }
    }

    if (resolvedArtists.isEmpty) {
      return const SonicDnaProfile(
        slices: <SonicDnaSlice>[],
        primaryRegion: 'United States',
        artistCount: 0,
        summaryLine: 'Save artists or tracks to unlock your Sonic DNA Passport.',
      );
    }

    final bucketWeights = <String, int>{};
    final bucketRegion = <String, String>{};
    final regionWeights = <String, int>{};
    RootsArtist earliest = resolvedArtists.first;

    void accumulate(RootsArtist artist, int weight) {
      final region = _regionForState(artist.originStateCode);
      regionWeights[region] = (regionWeights[region] ?? 0) + weight;

      final primaryGenre = artist.primaryGenres.isNotEmpty
          ? artist.primaryGenres.first
          : 'Hip-Hop';
      final bucket = _dnaBucketForGenre(primaryGenre);
      bucketWeights[bucket] = (bucketWeights[bucket] ?? 0) + weight;
      bucketRegion.putIfAbsent(bucket, () => region);

      final year = artist.activeStartYear;
      final earliestYear = earliest.activeStartYear;
      if (year != null && (earliestYear == null || year < earliestYear)) {
        earliest = artist;
      }
    }

    for (final artist in resolvedArtists) {
      accumulate(artist, 3);
      for (final mentor in artist.mentors) {
        final m = CuratedRootsCatalog.artistsByMbid[mentor.mbid.toLowerCase()];
        if (m == null) continue;
        accumulate(m, 2);
        for (final grandMentor in m.mentors) {
          final gm =
              CuratedRootsCatalog.artistsByMbid[grandMentor.mbid.toLowerCase()];
          if (gm == null) continue;
          accumulate(gm, 1);
        }
      }
    }

    final topBuckets = bucketWeights.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final kept = topBuckets.take(5).toList(growable: false);
    final totalWeight = kept.fold<int>(0, (acc, e) => acc + e.value);

    final slices = _allocateExact100(kept, totalWeight, bucketRegion);
    final primaryRegion =
        (regionWeights.entries.toList()
              ..sort((a, b) => b.value.compareTo(a.value)))
            .first
            .key;

    final topThreeText = slices
        .take(3)
        .map((s) => '${s.percent}% ${s.label}')
        .join(' · ');
    final earliestSuffix = earliest.activeStartYear != null
        ? ' · Earliest Root: ${earliest.name} (${earliest.activeStartYear})'
        : '';

    return SonicDnaProfile(
      slices: slices,
      earliestRootName: earliest.name,
      earliestRootYear: earliest.activeStartYear,
      primaryRegion: primaryRegion,
      artistCount: resolvedArtists.length,
      summaryLine: '$topThreeText$earliestSuffix',
    );
  }

  // ────────────────── Digital Wristband Bookmarks ──────────────────

  /// Returns all saved Digital Wristband bookmarks sorted newest-first.
  Future<List<RootsBookmark>> getBookmarks() async {
    await _ensureBookmarksLoaded();
    final list = _memoryBookmarks.values.toList()
      ..sort((a, b) => b.savedAt.compareTo(a.savedAt));
    return List<RootsBookmark>.unmodifiable(list);
  }

  /// Persists [bookmark] locally in Hive (or memory) and syncs to Firestore
  /// `users/{uid}/roots_bookmarks` when the user is signed in.
  Future<void> saveBookmark(RootsBookmark bookmark) async {
    await _ensureBookmarksLoaded();
    final normalized = bookmark.copyWith(savedAt: bookmark.savedAt.toUtc());
    _memoryBookmarks[normalized.id] = normalized;
    await _writeBookmarkToHive(normalized);
    await _pushBookmarkToCloud(normalized);
  }

  /// Deletes a bookmark by [id] from local storage and Firestore if signed in.
  Future<void> removeBookmark(String id) async {
    await _ensureBookmarksLoaded();
    final removed = _memoryBookmarks.remove(id);
    await _deleteBookmarkFromHive(id);
    await _deleteBookmarkFromCloud(removed, id);
  }

  /// Returns whether [id] is currently saved in the Digital Wristband.
  Future<bool> isBookmarked(String id) async {
    await _ensureBookmarksLoaded();
    return _memoryBookmarks.containsKey(id);
  }

  /// Merges offline guest bookmarks into `users/{uid}/roots_bookmarks` and
  /// pulls down any existing remote bookmarks on sign-in.
  Future<void> syncBookmarksWithCloud() async {
    await _ensureBookmarksLoaded();
    final db = _firestore;
    final uid = _currentUid();
    if (db == null || uid == null) return;

    final col = db.collection('users').doc(uid).collection('roots_bookmarks');
    try {
      for (final local in _memoryBookmarks.values) {
        await _pushBookmarkToCloud(local);
      }
      final snap = await col.get();
      for (final doc in snap.docs) {
        final data = doc.data();
        final bookmark = RootsBookmark.fromJson(<String, dynamic>{
          'id': data['itemId'] ?? data['id'] ?? doc.id,
          'type': data['itemType'] ?? data['type'] ?? 'artist',
          ...data,
        });
        final existing = _memoryBookmarks[bookmark.id];
        if (existing == null || bookmark.savedAt.isAfter(existing.savedAt)) {
          _memoryBookmarks[bookmark.id] = bookmark;
          await _writeBookmarkToHive(bookmark);
        }
      }
    } catch (_) {
      // Cloud sync is best-effort; offline Hive data remains intact.
    }
  }

  /// Creates a ready-to-save artist [RootsBookmark] stamped with current UTC time.
  RootsBookmark bookmarkForArtist(RootsArtist artist) {
    return RootsBookmark(
      id: artist.mbid,
      type: 'artist',
      mbid: artist.mbid,
      title: artist.name,
      subtitle: '${artist.originDisplay} · ${artist.eraLabel}',
      imageUrl: artist.imageUrl,
      savedAt: _clock().toUtc(),
    );
  }

  // ──────────────────────── Private Helpers ────────────────────────

  String? _currentUid() {
    try {
      return _auth?.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  Future<void> _ensureBookmarksLoaded() async {
    if (_loadedBookmarksFromHive) return;
    _loadedBookmarksFromHive = true;
    if (!enableHive) return;
    try {
      final box = await _openBookmarksBox();
      if (box == null) return;
      for (final key in box.keys) {
        final raw = box.get(key);
        if (raw is! String || raw.isEmpty) continue;
        final decoded = jsonDecode(raw);
        if (decoded is! Map<Object?, Object?>) continue;
        final map = <String, dynamic>{};
        decoded.forEach((k, v) {
          if (k != null) map[k.toString()] = v;
        });
        final bookmark = RootsBookmark.fromJson(map);
        if (bookmark.id.isNotEmpty) {
          _memoryBookmarks[bookmark.id] = bookmark;
        }
      }
    } catch (_) {
      // Fall back to in-memory storage if Hive is not initialized.
    }
  }

  Future<void> _writeBookmarkToHive(RootsBookmark bookmark) async {
    if (!enableHive) return;
    try {
      final box = await _openBookmarksBox();
      if (box == null) return;
      await box.put(bookmark.id, jsonEncode(bookmark.toJson()));
    } catch (_) {
      // Best-effort offline cache.
    }
  }

  Future<void> _deleteBookmarkFromHive(String id) async {
    if (!enableHive) return;
    try {
      final box = await _openBookmarksBox();
      if (box == null) return;
      await box.delete(id);
    } catch (_) {
      // Best-effort offline cache.
    }
  }

  Future<Box<dynamic>?> _openBookmarksBox() async {
    try {
      if (Hive.isBoxOpen(bookmarksBoxName)) {
        return Hive.box<dynamic>(bookmarksBoxName);
      }
      return await Hive.openBox<dynamic>(bookmarksBoxName);
    } catch (_) {
      return null;
    }
  }

  Future<void> _pushBookmarkToCloud(RootsBookmark bookmark) async {
    final db = _firestore;
    final uid = _currentUid();
    if (db == null || uid == null) return;
    final docId = '${bookmark.type}_${bookmark.id}';
    try {
      await db
          .collection('users')
          .doc(uid)
          .collection('roots_bookmarks')
          .doc(docId)
          .set(<String, dynamic>{
            'itemType': bookmark.type,
            'itemId': bookmark.id,
            'id': bookmark.id,
            'type': bookmark.type,
            if (bookmark.mbid != null) 'mbid': bookmark.mbid,
            'title': bookmark.title,
            if (bookmark.subtitle != null) 'subtitle': bookmark.subtitle,
            if (bookmark.imageUrl != null) 'thumbUrl': bookmark.imageUrl,
            if (bookmark.previewUrl != null) 'previewUrl': bookmark.previewUrl,
            if (bookmark.storeUrl != null) 'storeUrl': bookmark.storeUrl,
            'createdAt': bookmark.savedAt.toUtc().toIso8601String(),
          }, SetOptions(merge: true));
    } catch (_) {
      // Keep local Hive copy intact when offline or denied.
    }
  }

  Future<void> _deleteBookmarkFromCloud(
    RootsBookmark? removed,
    String id,
  ) async {
    final db = _firestore;
    final uid = _currentUid();
    if (db == null || uid == null) return;
    final col = db.collection('users').doc(uid).collection('roots_bookmarks');
    try {
      if (removed != null) {
        await col.doc('${removed.type}_${removed.id}').delete();
      } else {
        for (final t in RootsBookmark.validTypes) {
          await col.doc('${t}_$id').delete();
        }
      }
    } catch (_) {
      // Best-effort cloud sync.
    }
  }

  RootsArtist _mergeArtist(RootsArtist local, RootsArtist remote) {
    return local.copyWith(
      bioSummary: remote.bioSummary.isNotEmpty
          ? remote.bioSummary
          : local.bioSummary,
      imageUrl: remote.imageUrl ?? local.imageUrl,
      imageLicense: remote.imageLicense ?? local.imageLicense,
      imageCredit: remote.imageCredit ?? local.imageCredit,
      itunesArtistId: remote.itunesArtistId ?? local.itunesArtistId,
      cityRank: local.cityRank ?? remote.cityRank,
      neighborhood: local.neighborhood ?? remote.neighborhood,
      topTracks: remote.topTracks.isNotEmpty
          ? remote.topTracks
          : local.topTracks,
      memorialIds: local.memorialIds.isNotEmpty
          ? local.memorialIds
          : remote.memorialIds,
    );
  }

  static List<SonicDnaSlice> _allocateExact100(
    List<MapEntry<String, int>> entries,
    int totalWeight,
    Map<String, String> bucketRegion,
  ) {
    if (entries.isEmpty || totalWeight <= 0) return const <SonicDnaSlice>[];

    final rawShares = entries
        .map((e) => (e.value * 100.0) / totalWeight)
        .toList(growable: false);
    final floors = rawShares.map((s) => s.floor()).toList(growable: true);
    var remainder = 100 - floors.fold<int>(0, (acc, v) => acc + v);

    final order = List<int>.generate(entries.length, (i) => i)
      ..sort((a, b) {
        final fracA = rawShares[a] - floors[a];
        final fracB = rawShares[b] - floors[b];
        return fracB.compareTo(fracA);
      });

    var idx = 0;
    while (remainder > 0 && order.isNotEmpty) {
      floors[order[idx % order.length]] += 1;
      remainder -= 1;
      idx += 1;
    }

    return List<SonicDnaSlice>.generate(entries.length, (i) {
      final label = entries[i].key;
      return SonicDnaSlice(
        label: label,
        percent: floors[i],
        originRegion: bucketRegion[label] ?? 'United States',
      );
    }, growable: false);
  }

  static String _dnaBucketForGenre(String genre) {
    final g = genre.toLowerCase();
    if (g.contains('delta') || g.contains('country blues')) {
      return 'Delta Blues';
    }
    if (g.contains('blues')) return 'Classic Blues';
    if (g.contains('gospel') || g.contains('spiritual')) return 'Gospel';
    if (g.contains('p-funk') || g.contains('funk')) return 'Funk & P-Funk';
    if (g.contains('soul') || g.contains('motown')) return 'Soul';
    if (g.contains('swing') || g.contains('jazz')) return 'Jazz & Swing';
    if (g.contains('rock')) return 'Electric Rock';
    if (g.contains('memphis') || g.contains('phonk') || g.contains('horror')) {
      return 'Memphis & Phonk';
    }
    if (g.contains('g-funk') ||
        g.contains('west coast') ||
        g.contains('bay') ||
        g.contains('hyphy')) {
      return 'West Coast Hip-Hop';
    }
    if (g.contains('east coast') ||
        g.contains('boom-bap') ||
        g.contains('golden age') ||
        g.contains('brooklyn')) {
      return 'East Coast Boom-Bap';
    }
    if (g.contains('midwest') ||
        g.contains('chicago') ||
        g.contains('detroit') ||
        g.contains('chopper')) {
      return 'Midwest Hip-Hop';
    }
    if (g.contains('bounce') || g.contains('orleans')) {
      return 'New Orleans Bounce';
    }
    if (g.contains('miami') || g.contains('orlando') || g.contains('bass')) {
      return 'Florida Bass';
    }
    if (g.contains('screw')) return 'Chopped & Screwed';
    if (g.contains('trap') || g.contains('southern')) {
      return 'Southern Hip-Hop & Trap';
    }
    return 'Hip-Hop';
  }

  static String _regionForState(String? stateCode) {
    return switch ((stateCode ?? '').toUpperCase()) {
      'GA' || 'AL' || 'MS' || 'TN' || 'SC' || 'NC' || 'AR' || 'FL' =>
        'Deep South',
      'TX' || 'LA' => 'Gulf Coast',
      'IL' || 'MI' || 'OH' || 'IN' || 'IA' || 'KS' || 'MO' || 'WI' || 'KY' ||
      'OK' => 'Midwest & Plains',
      'NY' || 'PA' || 'MD' => 'East Coast',
      'CA' || 'NV' || 'AZ' || 'CO' => 'West Coast & Southwest',
      'WA' => 'Pacific Northwest',
      _ => 'United States',
    };
  }
}
