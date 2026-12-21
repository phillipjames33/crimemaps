import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../geo_radio/data/audio_player_service.dart';
import '../../geo_radio/domain/track_model.dart';
import '../../geo_radio/presentation/geo_radio_controller.dart';
import '../data/curated_roots_catalog.dart';
import '../data/roots_repository.dart';
import '../domain/roots_models.dart';

part 'roots_controller.g.dart';

/// Backend CAP endpoint for creating shareable Musical Trails & Sonic DNA cards.
const String kRootsCreateTrailEndpoint =
    'https://crimemaps-515702.web.app/api/roots/trail';

@Riverpod(keepAlive: true)
RootsRepository rootsRepository(Ref ref) {
  return RootsRepository();
}

/// Optional injectable HTTP client for CAP `/api/roots/trail` sharing calls.
@Riverpod(keepAlive: true)
http.Client? rootsShareHttpClient(Ref ref) => null;

/// Manages 30-second Apple iTunes / Deezer preview playback independently of
/// [GeoRadioController] so finishing a preview NEVER advances Indie Radio.
@Riverpod(keepAlive: true)
class RootsPreviewPlayback extends _$RootsPreviewPlayback {
  bool _disposed = false;

  AudioPlayerService get _audio => ref.read(audioPlayerServiceProvider);

  @override
  PreviewPlaybackState build() {
    _disposed = false;
    final audio = ref.read(audioPlayerServiceProvider);

    final subscriptions = <StreamSubscription<dynamic>>[
      audio.sourceStream.listen((PlaybackSource source) {
        if (_disposed) return;
        if (source == PlaybackSource.indie && state.activeTrack != null) {
          // Indie playback explicitly resumed or started externally.
          state = const PreviewPlaybackState();
        }
      }),
      audio.positionStream.listen((Duration position) {
        if (_disposed || audio.currentSource != PlaybackSource.preview) return;
        state = state.copyWith(position: position);
      }),
      audio.durationStream.listen((Duration? duration) {
        if (_disposed ||
            duration == null ||
            audio.currentSource != PlaybackSource.preview) {
          return;
        }
        state = state.copyWith(duration: duration);
      }),
      audio.playingStream.listen((bool playing) {
        if (_disposed || audio.currentSource != PlaybackSource.preview) return;
        state = state.copyWith(isPlaying: playing);
      }),
      audio.previewCompletedStream.listen((_) {
        if (_disposed || audio.currentSource != PlaybackSource.preview) return;
        unawaited(_handlePreviewCompleted());
      }),
      audio.skipNextStream.listen((_) {
        if (_disposed || audio.currentSource != PlaybackSource.preview) return;
        unawaited(nextPreview());
      }),
      audio.skipPreviousStream.listen((_) {
        if (_disposed || audio.currentSource != PlaybackSource.preview) return;
        unawaited(previousPreview());
      }),
    ];

    ref.onDispose(() {
      _disposed = true;
      for (final sub in subscriptions) {
        unawaited(sub.cancel());
      }
    });

    return const PreviewPlaybackState();
  }

  /// Plays [track], optionally providing an enclosing [queue].
  Future<void> playPreview(
    PreviewTrack track, {
    List<PreviewTrack>? queue,
  }) async {
    final effectiveQueue = (queue != null && queue.isNotEmpty)
        ? List<PreviewTrack>.unmodifiable(queue)
        : <PreviewTrack>[track];
    final idx = effectiveQueue.indexWhere((t) => t.id == track.id);
    await playQueue(
      effectiveQueue,
      startIndex: idx >= 0 ? idx : 0,
    );
  }

  /// Starts streaming a queue of 30s previews directly from CDN URLs.
  Future<void> playQueue(
    List<PreviewTrack> tracks, {
    int startIndex = 0,
  }) async {
    if (_disposed || tracks.isEmpty) return;
    final playable = tracks.where((t) => t.hasPlayablePreview).toList();
    final queue = playable.isNotEmpty
        ? List<PreviewTrack>.unmodifiable(playable)
        : List<PreviewTrack>.unmodifiable(tracks);
    final safeIndex = startIndex.clamp(0, queue.length - 1);
    final selected = queue[safeIndex];

    final alreadyPreviewing =
        _audio.currentSource == PlaybackSource.preview &&
        state.activeTrack != null;

    var canResume = state.canResumeIndie;
    var resumeTrack = state.resumeIndieTrack;
    var resumePos = state.resumeIndiePosition;

    if (!alreadyPreviewing) {
      final snapshot = ref
          .read(geoRadioControllerProvider.notifier)
          .suspendForPreview();
      canResume = snapshot.wasActive && snapshot.track != null;
      resumeTrack = snapshot.track;
      resumePos = snapshot.position;
    }

    state = state.copyWith(
      activeTrack: selected,
      queue: queue,
      queueIndex: safeIndex,
      position: Duration.zero,
      duration: const Duration(seconds: 30),
      isPlaying: true,
      hasFinished: false,
      canResumeIndie: canResume,
      resumeIndieTrack: resumeTrack,
      resumeIndiePosition: resumePos,
    );

    await _audio.playPreview(selected);
  }

  /// Toggles play/pause or restarts a finished 30s preview.
  Future<void> togglePlayPause() async {
    if (_disposed || state.activeTrack == null) return;
    if (state.hasFinished) {
      final idx = state.queueIndex >= 0 ? state.queueIndex : 0;
      await playQueue(state.queue, startIndex: idx);
      return;
    }
    if (state.isPlaying) {
      state = state.copyWith(isPlaying: false);
      await _audio.pause();
    } else {
      state = state.copyWith(isPlaying: true);
      await _audio.resume();
    }
  }

  /// Advances to the next queued preview, or finishes cleanly when at the end.
  Future<void> nextPreview() async {
    if (_disposed) return;
    if (state.hasNext) {
      await playQueue(state.queue, startIndex: state.queueIndex + 1);
    } else {
      await _finishPreviewQueue();
    }
  }

  /// Restarts the active preview or steps back to the previous preview track.
  Future<void> previousPreview() async {
    if (_disposed || state.activeTrack == null) return;
    if (state.position > const Duration(seconds: 3)) {
      state = state.copyWith(position: Duration.zero, hasFinished: false);
      await _audio.seek(Duration.zero);
      return;
    }
    if (state.hasPrevious) {
      await playQueue(state.queue, startIndex: state.queueIndex - 1);
    }
  }

  /// Car-safe explicit user action to return to the paused Indie Radio stream.
  Future<void> resumeIndieStream() async {
    if (_disposed) return;
    final resumeTrack = state.resumeIndieTrack;
    final resumePos = state.resumeIndiePosition;
    state = const PreviewPlaybackState();
    await ref
        .read(geoRadioControllerProvider.notifier)
        .resumeFromPreview(track: resumeTrack, position: resumePos);
  }

  /// Closes preview mode cleanly without auto-resuming Indie playback.
  Future<void> dismissPreview({bool stopAudio = true}) async {
    if (_disposed) return;
    if (stopAudio) {
      await _audio.stop();
      _audio.setPlaybackSource(PlaybackSource.indie);
    }
    state = const PreviewPlaybackState();
  }

  Future<void> _handlePreviewCompleted() async {
    if (_disposed) return;
    if (state.hasNext) {
      await playQueue(state.queue, startIndex: state.queueIndex + 1);
    } else {
      await _finishPreviewQueue();
    }
  }

  Future<void> _finishPreviewQueue() async {
    if (_disposed) return;
    // Car-safe stop: NEVER auto-advance Indie Radio and NEVER auto-resume.
    state = state.copyWith(
      isPlaying: false,
      hasFinished: true,
      position: state.duration,
    );
  }
}

/// Share response payload from `POST /api/roots/trail`.
@immutable
class RootsShareResult {
  const RootsShareResult({
    required this.shareUrl,
    required this.ogImageUrl,
    required this.persistedToServer,
  });

  final String shareUrl;
  final String ogImageUrl;
  final bool persistedToServer;
}

/// Full immutable state for the Roots & Streams Ego-Graph and Digital Wristband.
@immutable
class RootsState {
  const RootsState({
    this.focusedArtist,
    this.breadcrumbs = const <RootsArtist>[],
    this.activeBreadcrumbIndex = 0,
    this.focusedPreviews = const <PreviewTrack>[],
    this.isLoadingPreviews = false,
    this.isLoadingArtist = false,
    this.enabledEdgeTypes = const <RootsEdgeType>{
      RootsEdgeType.studentOf,
      RootsEdgeType.influencedBy,
      RootsEdgeType.sampled,
      RootsEdgeType.covered,
      RootsEdgeType.collaboratedWith,
    },
    this.eraMinYear = 1920,
    this.eraMaxYear = 2026,
    this.searchQuery = '',
    this.searchResults = const <RootsArtist>[],
    this.activeTrailId,
    this.bookmarks = const <RootsBookmark>[],
    this.sonicDna = const SonicDnaProfile(
      slices: <SonicDnaSlice>[],
      primaryRegion: 'United States',
      artistCount: 0,
      summaryLine: 'Save artists or tracks to unlock your Sonic DNA Passport.',
    ),
    this.edgeEvidenceCache = const <String, RootsEdgeEvidence>{},
    this.isCreatingShareCard = false,
    this.lastShareResult,
    this.shareStatusMessage,
  });

  final RootsArtist? focusedArtist;
  final List<RootsArtist> breadcrumbs;
  final int activeBreadcrumbIndex;
  final List<PreviewTrack> focusedPreviews;
  final bool isLoadingPreviews;
  final bool isLoadingArtist;
  final Set<RootsEdgeType> enabledEdgeTypes;
  final int eraMinYear;
  final int eraMaxYear;
  final String searchQuery;
  final List<RootsArtist> searchResults;
  final String? activeTrailId;
  final List<RootsBookmark> bookmarks;
  final SonicDnaProfile sonicDna;
  final Map<String, RootsEdgeEvidence> edgeEvidenceCache;
  final bool isCreatingShareCard;
  final RootsShareResult? lastShareResult;
  final String? shareStatusMessage;

  bool get showAlgorithmicSimilar =>
      enabledEdgeTypes.contains(RootsEdgeType.similarTo);

  bool get showSecondaryRoles =>
      enabledEdgeTypes.contains(RootsEdgeType.memberOf) ||
      enabledEdgeTypes.contains(RootsEdgeType.producedFor);

  bool isArtistBookmarked(String mbid) {
    final normalized = mbid.trim().toLowerCase();
    return bookmarks.any(
      (b) =>
          b.isArtist &&
          ((b.mbid ?? '').toLowerCase() == normalized ||
              b.id.toLowerCase() == normalized),
    );
  }

  bool isTrackBookmarked(String trackId) {
    return bookmarks.any((b) => b.isTrack && b.id == trackId);
  }

  bool isTrailBookmarked(String trailId) {
    return bookmarks.any((b) => b.isTrail && b.id == trailId);
  }

  /// Filters [neighbors] according to active edge-type visibility chips.
  List<EgoNeighbor> filterVisibleNeighbors(List<EgoNeighbor> neighbors) {
    return neighbors
        .where((n) {
          if (n.isAlgorithmic && !showAlgorithmicSimilar) {
            return false;
          }
          return enabledEdgeTypes.contains(n.type);
        })
        .toList(growable: false);
  }

  /// Returns whether [neighbor] falls inside the active era range filter.
  bool isNeighborInEra(EgoNeighbor neighbor) {
    final year = neighbor.activeStartYear;
    if (year == null) return true;
    return year >= eraMinYear && year <= eraMaxYear;
  }

  RootsState copyWith({
    RootsArtist? focusedArtist,
    List<RootsArtist>? breadcrumbs,
    int? activeBreadcrumbIndex,
    List<PreviewTrack>? focusedPreviews,
    bool? isLoadingPreviews,
    bool? isLoadingArtist,
    Set<RootsEdgeType>? enabledEdgeTypes,
    int? eraMinYear,
    int? eraMaxYear,
    String? searchQuery,
    List<RootsArtist>? searchResults,
    String? activeTrailId,
    bool clearActiveTrailId = false,
    List<RootsBookmark>? bookmarks,
    SonicDnaProfile? sonicDna,
    Map<String, RootsEdgeEvidence>? edgeEvidenceCache,
    bool? isCreatingShareCard,
    RootsShareResult? lastShareResult,
    bool clearLastShareResult = false,
    String? shareStatusMessage,
    bool clearShareStatusMessage = false,
  }) {
    return RootsState(
      focusedArtist: focusedArtist ?? this.focusedArtist,
      breadcrumbs: breadcrumbs ?? this.breadcrumbs,
      activeBreadcrumbIndex:
          activeBreadcrumbIndex ?? this.activeBreadcrumbIndex,
      focusedPreviews: focusedPreviews ?? this.focusedPreviews,
      isLoadingPreviews: isLoadingPreviews ?? this.isLoadingPreviews,
      isLoadingArtist: isLoadingArtist ?? this.isLoadingArtist,
      enabledEdgeTypes: enabledEdgeTypes ?? this.enabledEdgeTypes,
      eraMinYear: eraMinYear ?? this.eraMinYear,
      eraMaxYear: eraMaxYear ?? this.eraMaxYear,
      searchQuery: searchQuery ?? this.searchQuery,
      searchResults: searchResults ?? this.searchResults,
      activeTrailId: clearActiveTrailId
          ? null
          : (activeTrailId ?? this.activeTrailId),
      bookmarks: bookmarks ?? this.bookmarks,
      sonicDna: sonicDna ?? this.sonicDna,
      edgeEvidenceCache: edgeEvidenceCache ?? this.edgeEvidenceCache,
      isCreatingShareCard: isCreatingShareCard ?? this.isCreatingShareCard,
      lastShareResult: clearLastShareResult
          ? null
          : (lastShareResult ?? this.lastShareResult),
      shareStatusMessage: clearShareStatusMessage
          ? null
          : (shareStatusMessage ?? this.shareStatusMessage),
    );
  }
}

@Riverpod(keepAlive: true)
class RootsController extends _$RootsController {
  bool _disposed = false;
  int _focusRequestId = 0;
  int _previewRequestId = 0;

  RootsRepository get _repository => ref.read(rootsRepositoryProvider);

  @override
  RootsState build() {
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
    });

    final fallback =
        CuratedRootsCatalog.artistsByMbid[CuratedRootsCatalog.outkast] ??
        CuratedRootsCatalog.artists.first;

    unawaited(
      Future<void>.microtask(() => _bootstrapInitial(fallback)),
    );

    return RootsState(
      focusedArtist: fallback,
      breadcrumbs: <RootsArtist>[fallback],
      activeBreadcrumbIndex: 0,
      searchResults: CuratedRootsCatalog.artists.take(25).toList(
        growable: false,
      ),
    );
  }

  Future<void> _bootstrapInitial(RootsArtist initial) async {
    if (_disposed) return;
    await Future.wait<void>(<Future<void>>[
      reloadBookmarks(),
      _loadPreviewsForArtist(initial),
    ]);
  }

  /// Resolves deep-link initial MBID or city slug when [RootsStreamsScreen]
  /// mounts or receives updated route parameters.
  Future<void> initialize({
    String? initialArtistMbid,
    String? initialCitySlug,
  }) async {
    if (_disposed) return;
    await reloadBookmarks();
    if (_disposed) return;

    final mbid = initialArtistMbid?.trim() ?? '';
    final citySlug = initialCitySlug?.trim() ?? '';

    if (mbid.isNotEmpty) {
      final resolved = await _repository.getArtistByMbid(mbid);
      if (resolved != null && !_disposed) {
        await focusArtist(resolved, appendToBreadcrumb: false);
        return;
      }
    }

    if (citySlug.isNotEmpty) {
      final cityArtists = await _repository.getArtistsForCity(citySlug);
      if (cityArtists.isNotEmpty && !_disposed) {
        await focusArtist(cityArtists.first, appendToBreadcrumb: false);
        return;
      }
    }

    final current = state.focusedArtist;
    if (current != null && state.focusedPreviews.isEmpty) {
      await _loadPreviewsForArtist(current);
    }
  }

  /// Centers the ego-graph on [artist], updating the breadcrumb chain and
  /// loading 30s Apple iTunes previews.
  Future<void> focusArtist(
    RootsArtist artist, {
    bool appendToBreadcrumb = true,
  }) async {
    if (_disposed) return;
    final requestId = ++_focusRequestId;
    state = state.copyWith(isLoadingArtist: true);

    final resolved =
        await _repository.getArtistByMbid(artist.mbid) ?? artist;
    if (_disposed || requestId != _focusRequestId) return;

    var nextBreadcrumbs = List<RootsArtist>.of(state.breadcrumbs);
    var nextIndex = state.activeBreadcrumbIndex;
    var nextTrailId = state.activeTrailId;

    if (!appendToBreadcrumb || nextBreadcrumbs.isEmpty) {
      nextBreadcrumbs = <RootsArtist>[resolved];
      nextIndex = 0;
      nextTrailId = null;
    } else {
      final existingIdx = nextBreadcrumbs.indexWhere(
        (a) => a.mbid.toLowerCase() == resolved.mbid.toLowerCase(),
      );
      if (existingIdx >= 0) {
        nextIndex = existingIdx;
        if (nextTrailId == null) {
          nextBreadcrumbs = nextBreadcrumbs.sublist(0, existingIdx + 1);
        }
      } else {
        final safeSplit =
            (nextIndex >= 0 && nextIndex < nextBreadcrumbs.length)
                ? nextIndex + 1
                : nextBreadcrumbs.length;
        nextBreadcrumbs = <RootsArtist>[
          ...nextBreadcrumbs.take(safeSplit),
          resolved,
        ];
        nextIndex = nextBreadcrumbs.length - 1;
        nextTrailId = null;
      }
    }

    state = state.copyWith(
      focusedArtist: resolved,
      breadcrumbs: List<RootsArtist>.unmodifiable(nextBreadcrumbs),
      activeBreadcrumbIndex: nextIndex,
      activeTrailId: nextTrailId,
      clearActiveTrailId: nextTrailId == null,
      isLoadingArtist: false,
    );

    await _loadPreviewsForArtist(resolved);
  }

  /// Resolves [mbid] from repository/catalog and centers the graph on it.
  Future<void> focusArtistByMbid(
    String mbid, {
    bool appendToBreadcrumb = true,
  }) async {
    final resolved = await _repository.getArtistByMbid(mbid);
    if (resolved == null || _disposed) return;
    await focusArtist(resolved, appendToBreadcrumb: appendToBreadcrumb);
  }

  /// Jumps directly to breadcrumb index [index].
  Future<void> selectBreadcrumbAt(int index) async {
    if (_disposed || index < 0 || index >= state.breadcrumbs.length) return;
    final target = state.breadcrumbs[index];
    final nextBreadcrumbs = state.activeTrailId != null
        ? state.breadcrumbs
        : state.breadcrumbs.sublist(0, index + 1);
    state = state.copyWith(
      focusedArtist: target,
      breadcrumbs: List<RootsArtist>.unmodifiable(nextBreadcrumbs),
      activeBreadcrumbIndex: index,
    );
    await _loadPreviewsForArtist(target);
  }

  /// Loads one of the 4 curated Museum Trails into the pinned breadcrumb bar.
  Future<void> selectMuseumTrail(MuseumTrail trail) async {
    if (_disposed) return;
    final stops = <RootsArtist>[];
    for (final mbid in trail.artistMbids) {
      final resolved = await _repository.getArtistByMbid(mbid);
      if (resolved != null) {
        stops.add(resolved);
      }
    }
    if (_disposed || stops.isEmpty) return;

    state = state.copyWith(
      focusedArtist: stops.first,
      breadcrumbs: List<RootsArtist>.unmodifiable(stops),
      activeBreadcrumbIndex: 0,
      activeTrailId: trail.id,
    );
    await _loadPreviewsForArtist(stops.first);
  }

  /// Instant offline autocomplete over all 139 curated artists.
  Future<void> updateSearchQuery(String query) async {
    if (_disposed) return;
    final matches = await _repository.searchArtists(query, limit: 140);
    if (_disposed) return;
    state = state.copyWith(
      searchQuery: query,
      searchResults: matches,
    );
  }

  void toggleEdgeType(RootsEdgeType type) {
    final updated = Set<RootsEdgeType>.of(state.enabledEdgeTypes);
    if (!updated.add(type)) {
      updated.remove(type);
    }
    state = state.copyWith(enabledEdgeTypes: Set<RootsEdgeType>.unmodifiable(updated));
  }

  void setShowAlgorithmicSimilar(bool show) {
    final updated = Set<RootsEdgeType>.of(state.enabledEdgeTypes);
    if (show) {
      updated.add(RootsEdgeType.similarTo);
    } else {
      updated.remove(RootsEdgeType.similarTo);
    }
    state = state.copyWith(enabledEdgeTypes: Set<RootsEdgeType>.unmodifiable(updated));
  }

  void toggleSecondaryRoleEdges() {
    final updated = Set<RootsEdgeType>.of(state.enabledEdgeTypes);
    if (state.showSecondaryRoles) {
      updated
        ..remove(RootsEdgeType.memberOf)
        ..remove(RootsEdgeType.producedFor);
    } else {
      updated
        ..add(RootsEdgeType.memberOf)
        ..add(RootsEdgeType.producedFor);
    }
    state = state.copyWith(enabledEdgeTypes: Set<RootsEdgeType>.unmodifiable(updated));
  }

  void setEraRange(int minYear, int maxYear) {
    final safeMin = minYear.clamp(1920, 2026);
    final safeMax = maxYear.clamp(safeMin, 2026);
    state = state.copyWith(eraMinYear: safeMin, eraMaxYear: safeMax);
  }

  Future<void> retryPreviews() async {
    final artist = state.focusedArtist;
    if (artist == null) return;
    await _loadPreviewsForArtist(artist);
  }

  Future<void> _loadPreviewsForArtist(RootsArtist artist) async {
    if (_disposed) return;
    final requestId = ++_previewRequestId;
    state = state.copyWith(isLoadingPreviews: true);

    try {
      final previews = await _repository.fetchArtistPreviews(artist, limit: 5);
      if (_disposed || requestId != _previewRequestId) return;
      state = state.copyWith(
        focusedPreviews: previews,
        isLoadingPreviews: false,
      );
    } catch (_) {
      if (_disposed || requestId != _previewRequestId) return;
      state = state.copyWith(
        focusedPreviews: const <PreviewTrack>[],
        isLoadingPreviews: false,
      );
    }
  }

  /// Lazily loads citations for [neighbor]'s edge, falling back gracefully to
  /// inline neighbor metadata when no remote citation doc is stored.
  Future<RootsEdgeEvidence> loadEdgeEvidence(EgoNeighbor neighbor) async {
    final cached = state.edgeEvidenceCache[neighbor.edgeId];
    if (cached != null) return cached;

    final fetched = await _repository.getEdgeEvidence(neighbor.edgeId);
    final focusedMbid = state.focusedArtist?.mbid ?? '';
    final resolved =
        fetched ??
        RootsEdgeEvidence(
          edgeId: neighbor.edgeId,
          srcMbid: focusedMbid,
          dstMbid: neighbor.mbid,
          type: neighbor.type,
          workTitle: neighbor.workTitle,
          citations: <RootsCitation>[
            if ((neighbor.evidenceQuoteShort ?? '').trim().isNotEmpty)
              RootsCitation(
                source: neighbor.source,
                quote: neighbor.evidenceQuoteShort,
                url: 'https://musicbrainz.org/artist/${neighbor.mbid}',
                verifiedByHuman: !neighbor.isAlgorithmic,
              ),
          ],
        );

    if (!_disposed) {
      final nextCache = Map<String, RootsEdgeEvidence>.of(
        state.edgeEvidenceCache,
      )..[neighbor.edgeId] = resolved;
      state = state.copyWith(
        edgeEvidenceCache: Map<String, RootsEdgeEvidence>.unmodifiable(
          nextCache,
        ),
      );
    }
    return resolved;
  }

  /// Resolves active Crime Maps IndieTracks inspired by [artist], using
  /// `track.influenceMbids` when present or city proximity fallback otherwise.
  List<IndieTrack> resolveLocalIndieDescendants(
    RootsArtist artist,
    List<IndieTrack> allTracks, {
    String? preferredCitySlug,
  }) {
    final explicitByTrack = <String, List<String>>{};
    final artistMbid = artist.mbid.toLowerCase();
    var hasDirectTagForFocused = false;

    for (final track in allTracks) {
      if (track.influenceMbids.isNotEmpty) {
        explicitByTrack[track.id] = track.influenceMbids;
        if (track.influenceMbids.any(
          (id) => id.trim().toLowerCase() == artistMbid,
        )) {
          hasDirectTagForFocused = true;
        }
      }
    }

    return _repository.fetchLocalIndieDescendants(
      artist.mbid,
      allTracks,
      influenceMbidsByTrackId: hasDirectTagForFocused ? explicitByTrack : null,
      preferredCitySlug: preferredCitySlug ?? artist.originCitySlug,
    );
  }

  // ────────────────── Digital Wristband & Sonic DNA ──────────────────

  Future<void> reloadBookmarks() async {
    if (_disposed) return;
    final loaded = await _repository.getBookmarks();
    if (_disposed) return;
    final dna = _repository.computeSonicDna(loaded);
    state = state.copyWith(
      bookmarks: loaded,
      sonicDna: dna,
    );
  }

  Future<void> toggleArtistBookmark(RootsArtist artist) async {
    if (state.isArtistBookmarked(artist.mbid)) {
      await _repository.removeBookmark(artist.mbid);
    } else {
      await _repository.saveBookmark(_repository.bookmarkForArtist(artist));
    }
    await reloadBookmarks();
  }

  Future<void> toggleTrackBookmark(
    PreviewTrack track, {
    String? artistMbid,
  }) async {
    if (state.isTrackBookmarked(track.id)) {
      await _repository.removeBookmark(track.id);
    } else {
      final resolvedMbid = artistMbid ?? state.focusedArtist?.mbid;
      await _repository.saveBookmark(
        RootsBookmark(
          id: track.id,
          type: 'track',
          mbid: resolvedMbid,
          title: track.title,
          subtitle: track.artistName,
          imageUrl: track.artworkUrl ?? state.focusedArtist?.imageUrl,
          previewUrl: track.previewUrl,
          storeUrl: track.storeUrl,
          savedAt: DateTime.now().toUtc(),
        ),
      );
    }
    await reloadBookmarks();
  }

  Future<void> toggleMuseumTrailBookmark(MuseumTrail trail) async {
    if (state.isTrailBookmarked(trail.id)) {
      await _repository.removeBookmark(trail.id);
    } else {
      await _repository.saveBookmark(
        RootsBookmark(
          id: trail.id,
          type: 'trail',
          mbid: trail.artistMbids.isNotEmpty ? trail.artistMbids.last : null,
          title: trail.title,
          subtitle: '${trail.artistMbids.length} stops · ${trail.eraSpan}',
          savedAt: DateTime.now().toUtc(),
        ),
      );
    }
    await reloadBookmarks();
  }

  Future<void> saveCurrentBreadcrumbTrail() async {
    final crumbs = state.breadcrumbs;
    if (crumbs.isEmpty) return;

    final activeTrailId = state.activeTrailId;
    if (activeTrailId != null) {
      final trail = _repository
          .getMuseumTrails()
          .where((t) => t.id == activeTrailId)
          .firstOrNull;
      if (trail != null) {
        if (!state.isTrailBookmarked(trail.id)) {
          await toggleMuseumTrailBookmark(trail);
        }
        return;
      }
    }

    final trailId =
        'trail_${crumbs.map((a) => a.mbid.split('-').first).join('_')}';
    final years = crumbs
        .map((a) => a.activeStartYear)
        .whereType<int>()
        .toList();
    final era = years.length >= 2
        ? '${years.reduce((a, b) => a < b ? a : b)}–${years.reduce((a, b) => a > b ? a : b)}'
        : (years.length == 1 ? '${years.first}' : 'Lineage');
    await _repository.saveBookmark(
      RootsBookmark(
        id: trailId,
        type: 'trail',
        mbid: crumbs.last.mbid,
        title: crumbs.map((a) => a.name).join(' → '),
        subtitle: '${crumbs.length} stops · $era',
        imageUrl: crumbs.last.imageUrl,
        savedAt: DateTime.now().toUtc(),
      ),
    );
    await reloadBookmarks();
  }

  Future<void> removeBookmark(String id) async {
    await _repository.removeBookmark(id);
    await reloadBookmarks();
  }

  /// Plays all 30s preview tracks for [state.focusedPreviews].
  Future<void> playFocusedPreviews({int startIndex = 0}) async {
    final playable = state.focusedPreviews
        .where((t) => t.hasPlayablePreview)
        .toList(growable: false);
    if (playable.isEmpty) return;
    await ref
        .read(rootsPreviewPlaybackProvider.notifier)
        .playQueue(playable, startIndex: startIndex);
  }

  /// Builds a chronological/saved soundtrack from Digital Wristband items and
  /// queues playable 30s previews in [RootsPreviewPlayback].
  Future<int> playWristbandSoundtrack() async {
    final tracks = <PreviewTrack>[];
    final seenIds = <String>{};

    for (final b in state.bookmarks) {
      if (b.isTrack && (b.previewUrl ?? '').trim().isNotEmpty) {
        if (seenIds.add(b.id)) {
          tracks.add(
            PreviewTrack(
              id: b.id,
              title: b.title,
              artistName: b.subtitle ?? 'Saved Track',
              previewUrl: b.previewUrl,
              storeUrl:
                  b.storeUrl ??
                  'https://music.apple.com/us/search?term=${Uri.encodeComponent(b.title)}',
              artworkUrl: b.imageUrl,
              providerTrackId: b.id,
            ),
          );
        }
      }
    }

    for (final b in state.bookmarks) {
      if (b.isArtist) {
        final mbid = b.mbid ?? b.id;
        final artist = await _repository.getArtistByMbid(mbid);
        if (artist != null) {
          final artistTracks = await _repository.fetchArtistPreviews(
            artist,
            limit: 1,
          );
          for (final t in artistTracks) {
            if (t.hasPlayablePreview && seenIds.add(t.id)) {
              tracks.add(t);
            }
          }
        }
      }
    }

    if (tracks.isEmpty) {
      for (final t in state.focusedPreviews) {
        if (t.hasPlayablePreview && seenIds.add(t.id)) {
          tracks.add(t);
        }
      }
    }

    if (tracks.isEmpty) return 0;
    await ref.read(rootsPreviewPlaybackProvider.notifier).playQueue(tracks);
    return tracks.length;
  }

  /// Queues playable previews for the focused artist and in-era neighbors.
  Future<int> playEraDocumentary() async {
    final artist = state.focusedArtist;
    if (artist == null) return 0;
    final collected = <PreviewTrack>[
      ...state.focusedPreviews.where((t) => t.hasPlayablePreview),
    ];
    final seen = collected.map((t) => t.id).toSet();

    final neighborMbids = <String>[
      ...artist.mentors.where(state.isNeighborInEra).map((n) => n.mbid),
      ...artist.followers.where(state.isNeighborInEra).map((n) => n.mbid),
    ].take(4);

    for (final mbid in neighborMbids) {
      final neighborArtist = await _repository.getArtistByMbid(mbid);
      if (neighborArtist == null) continue;
      final previews = await _repository.fetchArtistPreviews(
        neighborArtist,
        limit: 1,
      );
      for (final t in previews) {
        if (t.hasPlayablePreview && seen.add(t.id)) {
          collected.add(t);
        }
      }
    }

    if (collected.isEmpty) return 0;
    await ref.read(rootsPreviewPlaybackProvider.notifier).playQueue(collected);
    return collected.length;
  }

  /// Calls `POST https://crimemaps-515702.web.app/api/roots/trail` to create a
  /// zero-PII CAP Sonic DNA Passport (`/r/dna/<id>`) or Trail (`/trail/<id>`),
  /// returning a share URL with clean offline fallback.
  Future<RootsShareResult> createShareableCard({
    required bool isDna,
    http.Client? httpClient,
  }) async {
    if (_disposed) {
      return const RootsShareResult(
        shareUrl: 'https://crimemaps-515702.web.app/app/#/roots',
        ogImageUrl: 'https://crimemaps-515702.web.app/api/og/roots/dna/sample.png',
        persistedToServer: false,
      );
    }

    state = state.copyWith(
      isCreatingShareCard: true,
      clearShareStatusMessage: true,
    );

    final stops = _buildShareStops();
    final payload = isDna
        ? _buildDnaSharePayload(stops)
        : _buildTrailSharePayload(stops);

    final client =
        httpClient ?? ref.read(rootsShareHttpClientProvider) ?? http.Client();
    final ownsClient =
        httpClient == null && ref.read(rootsShareHttpClientProvider) == null;

    try {
      final response = await client
          .post(
            Uri.parse(kRootsCreateTrailEndpoint),
            headers: const <String, String>{
              'Content-Type': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final shareUrl = (decoded['shareUrl'] as String?)?.trim() ?? '';
          final ogImageUrl = (decoded['ogImageUrl'] as String?)?.trim() ?? '';
          if (shareUrl.startsWith('https://')) {
            final result = RootsShareResult(
              shareUrl: shareUrl,
              ogImageUrl: ogImageUrl,
              persistedToServer: true,
            );
            if (!_disposed) {
              state = state.copyWith(
                isCreatingShareCard: false,
                lastShareResult: result,
                shareStatusMessage:
                    isDna
                        ? 'Sonic DNA Passport ready to share!'
                        : 'Musical Trail link ready to share!',
              );
            }
            return result;
          }
        }
      }
    } catch (_) {
      // Offline / network error falls through to deterministic local fallback.
    } finally {
      if (ownsClient) client.close();
    }

    final fallback = RootsShareResult(
      shareUrl: isDna
          ? 'https://crimemaps-515702.web.app/r/dna/sample'
          : 'https://crimemaps-515702.web.app/trail/featured',
      ogImageUrl: isDna
          ? 'https://crimemaps-515702.web.app/api/og/roots/dna/sample.png'
          : 'https://crimemaps-515702.web.app/api/og/roots/trail/featured.png',
      persistedToServer: false,
    );
    if (!_disposed) {
      state = state.copyWith(
        isCreatingShareCard: false,
        lastShareResult: fallback,
        shareStatusMessage:
            'Offline mode — copied preview share link locally.',
      );
    }
    return fallback;
  }

  List<Map<String, dynamic>> _buildShareStops() {
    final artists = <RootsArtist>[];
    final seenMbids = <String>{};

    for (final bookmark in state.bookmarks) {
      final mbid = bookmark.mbid?.trim().toLowerCase();
      if (mbid != null && mbid.isNotEmpty) {
        final artist = CuratedRootsCatalog.artistsByMbid[mbid];
        if (artist != null && seenMbids.add(artist.mbid)) {
          artists.add(artist);
        }
      }
    }

    for (final crumb in state.breadcrumbs) {
      if (seenMbids.add(crumb.mbid)) {
        artists.add(crumb);
      }
    }

    if (artists.isEmpty && state.focusedArtist != null) {
      artists.add(state.focusedArtist!);
    }

    return artists
        .take(30)
        .map((artist) {
          final trackMatch = state.bookmarks
              .where(
                (b) =>
                    b.isTrack &&
                    (b.mbid ?? '').toLowerCase() == artist.mbid.toLowerCase(),
              )
              .firstOrNull;
          return <String, dynamic>{
            'mbid': artist.mbid,
            'name': artist.name,
            if (artist.activeStartYear != null) 'year': artist.activeStartYear,
            if (trackMatch != null) 'trackId': trackMatch.id,
            if (trackMatch != null) 'trackTitle': trackMatch.title,
            if (trackMatch?.previewUrl != null &&
                trackMatch!.previewUrl!.startsWith('https://'))
              'previewUrl': trackMatch.previewUrl,
            if (trackMatch?.storeUrl != null &&
                trackMatch!.storeUrl!.startsWith('https://'))
              'storeUrl': trackMatch.storeUrl,
            if ((artist.imageUrl ?? '').startsWith('https://'))
              'thumbUrl': artist.imageUrl,
            'provider': 'itunes',
          };
        })
        .toList(growable: false);
  }

  Map<String, dynamic> _buildDnaSharePayload(List<Map<String, dynamic>> stops) {
    final dna = state.sonicDna;
    final slices = dna.slices.isNotEmpty
        ? dna.slices
        : const <SonicDnaSlice>[
            SonicDnaSlice(
              label: 'Hip-Hop',
              percent: 100,
              originRegion: 'United States',
            ),
          ];
    final earliestName =
        (dna.earliestRootName ?? '').trim().isNotEmpty
            ? dna.earliestRootName!
            : (state.focusedArtist?.name ?? 'Ma Rainey');
    final earliestYear =
        dna.earliestRootYear ?? state.focusedArtist?.activeStartYear;

    return <String, dynamic>{
      'kind': 'dna',
      'title': 'My HipHop Maps Sonic DNA Passport',
      'slices': slices
          .map(
            (s) => <String, dynamic>{
              'label': s.label,
              'percent': s.percent,
              'originRegion': s.originRegion,
            },
          )
          .toList(growable: false),
      'earliestRootName': earliestName,
      'earliestRootYear': ?earliestYear,
      'primaryRegion': dna.primaryRegion,
      'artistCount': dna.artistCount > 0 ? dna.artistCount : stops.length,
      'summaryLine': dna.summaryLine,
      'stops': stops,
    };
  }

  Map<String, dynamic> _buildTrailSharePayload(
    List<Map<String, dynamic>> stops,
  ) {
    final chainTitle = state.breadcrumbs.isNotEmpty
        ? state.breadcrumbs.map((a) => a.name).join(' -> ')
        : (state.focusedArtist?.name ?? 'Roots & Streams Trail');
    return <String, dynamic>{
      'kind': 'trail',
      'title': chainTitle.length > 155
          ? '${chainTitle.substring(0, 152)}...'
          : chainTitle,
      'description': 'Interactive musical lineage trail created in HipHop Maps.',
      'stops': stops,
    };
  }
}
