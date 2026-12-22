import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/mock/seed_data.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../geo_radio/data/audio_player_service.dart';
import '../../../geo_radio/domain/track_model.dart';
import '../../../geo_radio/presentation/geo_radio_controller.dart';
import '../../domain/roots_models.dart';
import '../roots_controller.dart';
import 'preview_countdown_ring.dart';
import 'roots_sheets.dart';
import 'roots_theme_tokens.dart';

const int _kMaxBucketVisible = 8;

Future<void> _launchExternalLink(String rawUrl) async {
  final uri = Uri.tryParse(rawUrl.trim());
  if (uri == null) return;
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
}

/// Callback bundle shared by both Mobile (< 900px) and Wide (>= 900px)
/// Ego-Graph views.
class RootsEgoCallbacks {
  const RootsEgoCallbacks({
    required this.onSelectNeighbor,
    required this.onInspectEvidence,
    required this.onViewCityOnMap,
    required this.onClaimLineage,
    required this.onOpenMemorial,
  });

  final void Function(EgoNeighbor neighbor) onSelectNeighbor;
  final void Function(EgoNeighbor neighbor) onInspectEvidence;
  final void Function(
    String citySlug,
    String cityName,
    String stateCode,
    double lat,
    double lng,
  )?
  onViewCityOnMap;
  final void Function(
    String mentorMbid,
    String mentorName,
    String cityName,
    String stateCode,
  )?
  onClaimLineage;
  final void Function(String memorialId)? onOpenMemorial;
}

/// Mobile 1-Hop Ego-Graph (< 900px):
/// ROOTS (Mentors) -> Center Artist Hub -> PEERS -> STREAMS (Followers) ->
/// Next-Gen Local Indie Descendants.
class MobileEgoGraphView extends ConsumerWidget {
  const MobileEgoGraphView({
    super.key,
    required this.artist,
    required this.callbacks,
  });

  final RootsArtist artist;
  final RootsEgoCallbacks callbacks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(rootsControllerProvider);
    final controller = ref.read(rootsControllerProvider.notifier);

    final visibleMentors = state.filterVisibleNeighbors(artist.mentors);
    final visiblePeers = state.filterVisibleNeighbors(artist.peers);
    final visibleFollowers = state.filterVisibleNeighbors(artist.followers);

    final cappedMentors = visibleMentors
        .take(_kMaxBucketVisible)
        .toList(growable: false);
    final cappedPeers = visiblePeers
        .take(_kMaxBucketVisible)
        .toList(growable: false);
    final cappedFollowers = visibleFollowers
        .take(_kMaxBucketVisible)
        .toList(growable: false);

    return Column(
      key: const ValueKey<String>('roots-mobile-ego-graph'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _EdgeFilterStrip(
          state: state,
          controller: controller,
          compact: true,
        ),
        const SizedBox(height: 10),
        _BucketHeader(
          title: 'ROOTS ▲ · Mentors & Influences',
          totalCount: visibleMentors.length,
          accentColor: AppTheme.accentAmber,
          overflowCount: visibleMentors.length > _kMaxBucketVisible
              ? visibleMentors.length - _kMaxBucketVisible
              : 0,
          overflowKey: const ValueKey<String>('roots-mentors-overflow'),
          onOpenOverflow: () => unawaited(
            showNeighborsOverflowSheet(
              context,
              title: 'Roots & Mentors',
              neighbors: visibleMentors,
              onSelectNeighbor: callbacks.onSelectNeighbor,
              onInspectEvidence: callbacks.onInspectEvidence,
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (cappedMentors.isEmpty)
          const _EmptyNeighborHint(
            text: 'Earliest curated anchor in this branch (enable filters to see more).',
          )
        else
          SizedBox(
            height: 136,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: cappedMentors.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (BuildContext context, int index) {
                final neighbor = cappedMentors[index];
                return _NeighborHorizontalCard(
                  key: ValueKey<String>('mentor-node-${neighbor.mbid}'),
                  neighbor: neighbor,
                  inEra: state.isNeighborInEra(neighbor),
                  onTap: () => callbacks.onSelectNeighbor(neighbor),
                  onTapBadge: () => callbacks.onInspectEvidence(neighbor),
                );
              },
            ),
          ),
        if (cappedMentors.isNotEmpty)
          SizedBox(
            height: 22,
            child: CustomPaint(
              painter: _MobileConvergencePainter(
                colors: cappedMentors
                    .take(4)
                    .map((n) => RootsEdgeVisual.colorFor(n.type))
                    .toList(growable: false),
                pointingDown: true,
              ),
            ),
          )
        else
          const SizedBox(height: 8),
        CenterArtistHubCard(
          artist: artist,
          callbacks: callbacks,
        ),
        const SizedBox(height: 12),
        _BucketHeader(
          title: 'PEERS ◀▶ · Contemporaries',
          totalCount: visiblePeers.length,
          accentColor: AppTheme.accentEmerald,
          overflowCount: visiblePeers.length > _kMaxBucketVisible
              ? visiblePeers.length - _kMaxBucketVisible
              : 0,
          overflowKey: const ValueKey<String>('roots-peers-overflow'),
          onOpenOverflow: () => unawaited(
            showNeighborsOverflowSheet(
              context,
              title: 'Contemporaries & Peers',
              neighbors: visiblePeers,
              onSelectNeighbor: callbacks.onSelectNeighbor,
              onInspectEvidence: callbacks.onInspectEvidence,
            ),
          ),
        ),
        const SizedBox(height: 6),
        if (cappedPeers.isEmpty)
          const _EmptyNeighborHint(text: 'No peer edges enabled for this era.')
        else
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: cappedPeers.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (BuildContext context, int index) {
                final peer = cappedPeers[index];
                return _PeerStripChip(
                  neighbor: peer,
                  inEra: state.isNeighborInEra(peer),
                  onTap: () => callbacks.onSelectNeighbor(peer),
                  onInspect: () => callbacks.onInspectEvidence(peer),
                );
              },
            ),
          ),
        if (cappedFollowers.isNotEmpty)
          SizedBox(
            height: 22,
            child: CustomPaint(
              painter: _MobileConvergencePainter(
                colors: cappedFollowers
                    .take(4)
                    .map((n) => RootsEdgeVisual.colorFor(n.type))
                    .toList(growable: false),
                pointingDown: false,
              ),
            ),
          )
        else
          const SizedBox(height: 10),
        _BucketHeader(
          title: 'STREAMS ▼ · Followers & Descendants',
          totalCount: visibleFollowers.length,
          accentColor: AppTheme.accentCyan,
          overflowCount: visibleFollowers.length > _kMaxBucketVisible
              ? visibleFollowers.length - _kMaxBucketVisible
              : 0,
          overflowKey: const ValueKey<String>('roots-followers-overflow'),
          onOpenOverflow: () => unawaited(
            showNeighborsOverflowSheet(
              context,
              title: 'Followers & Descendants',
              neighbors: visibleFollowers,
              onSelectNeighbor: callbacks.onSelectNeighbor,
              onInspectEvidence: callbacks.onInspectEvidence,
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (cappedFollowers.isEmpty)
          const _EmptyNeighborHint(
            text: 'No downstream followers under the active filters.',
          )
        else
          SizedBox(
            height: 136,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: cappedFollowers.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (BuildContext context, int index) {
                final neighbor = cappedFollowers[index];
                return _NeighborHorizontalCard(
                  key: ValueKey<String>('follower-node-${neighbor.mbid}'),
                  neighbor: neighbor,
                  inEra: state.isNeighborInEra(neighbor),
                  onTap: () => callbacks.onSelectNeighbor(neighbor),
                  onTapBadge: () => callbacks.onInspectEvidence(neighbor),
                );
              },
            ),
          ),
        const SizedBox(height: 18),
        LocalIndieDescendantsShelf(
          artist: artist,
          onClaimLineage: callbacks.onClaimLineage,
        ),
      ],
    );
  }
}

/// Web / Wide 3-Column Interactive Ego-Graph (>= 900px):
/// Mentors left -> Center Hub -> Followers right, Peers arc below, clickable
/// midpoint edge evidence badges, Bezier painter, and Era Range scrubber.
class WideEgoGraphView extends ConsumerWidget {
  const WideEgoGraphView({
    super.key,
    required this.artist,
    required this.callbacks,
  });

  final RootsArtist artist;
  final RootsEgoCallbacks callbacks;

  static const double _slotHeight = 84.0;
  static const double _cardHeight = 72.0;
  static const double _topOffset = 42.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(rootsControllerProvider);
    final controller = ref.read(rootsControllerProvider.notifier);

    final visibleMentors = state.filterVisibleNeighbors(artist.mentors);
    final visiblePeers = state.filterVisibleNeighbors(artist.peers);
    final visibleFollowers = state.filterVisibleNeighbors(artist.followers);

    final cappedMentors = visibleMentors
        .take(_kMaxBucketVisible)
        .toList(growable: false);
    final cappedPeers = visiblePeers
        .take(_kMaxBucketVisible)
        .toList(growable: false);
    final cappedFollowers = visibleFollowers
        .take(_kMaxBucketVisible)
        .toList(growable: false);

    final maxSlots = math.max(
      3,
      math.max(cappedMentors.length, cappedFollowers.length),
    );
    final canvasHeight = math.max(660.0, maxSlots * _slotHeight + 130.0);

    return Column(
      key: const ValueKey<String>('roots-wide-ego-graph'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _EdgeFilterStrip(
          state: state,
          controller: controller,
          compact: false,
        ),
        const SizedBox(height: 10),
        _EraRangeControlBar(state: state, controller: controller),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceDark.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.borderSubtle),
          ),
          padding: const EdgeInsets.all(14),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final totalW = constraints.maxWidth;
              final sideColW = (totalW * 0.24).clamp(210.0, 290.0);
              final centerW = (totalW * 0.36).clamp(320.0, 440.0);
              final centerLeft = (totalW - centerW) / 2;
              final centerRight = centerLeft + centerW;
              final hubCenterY = canvasHeight * 0.38;

              final bezierSpecs = <_WideBezierSpec>[];

              for (var i = 0; i < cappedMentors.length; i++) {
                final m = cappedMentors[i];
                final y = _topOffset + i * _slotHeight + (_cardHeight / 2);
                bezierSpecs.add(
                  _WideBezierSpec(
                    neighbor: m,
                    start: Offset(sideColW, y),
                    end: Offset(centerLeft, hubCenterY),
                    inEra: state.isNeighborInEra(m),
                  ),
                );
              }

              for (var i = 0; i < cappedFollowers.length; i++) {
                final f = cappedFollowers[i];
                final y = _topOffset + i * _slotHeight + (_cardHeight / 2);
                bezierSpecs.add(
                  _WideBezierSpec(
                    neighbor: f,
                    start: Offset(centerRight, hubCenterY),
                    end: Offset(totalW - sideColW, y),
                    inEra: state.isNeighborInEra(f),
                  ),
                );
              }

              return SizedBox(
                height: canvasHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    // Flowing color-coded Bezier connectors
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          key: const ValueKey<String>('wide-ego-bezier-canvas'),
                          painter: _WideEgoBezierPainter(
                            edges: bezierSpecs,
                            peerCount: cappedPeers.length,
                            centerX: totalW / 2,
                            centerBottomY: canvasHeight - 102,
                            peersRowY: canvasHeight - 52,
                          ),
                        ),
                      ),
                    ),
                    // Left column: ROOTS (Mentors)
                    Positioned(
                      left: 0,
                      top: 0,
                      width: sideColW,
                      bottom: 0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _BucketHeader(
                            title: 'ROOTS ▲',
                            totalCount: visibleMentors.length,
                            accentColor: AppTheme.accentAmber,
                            overflowCount:
                                visibleMentors.length > _kMaxBucketVisible
                                ? visibleMentors.length - _kMaxBucketVisible
                                : 0,
                            overflowKey: const ValueKey<String>(
                              'wide-mentors-overflow',
                            ),
                            onOpenOverflow: () => unawaited(
                              showNeighborsOverflowSheet(
                                context,
                                title: 'Roots & Mentors',
                                neighbors: visibleMentors,
                                onSelectNeighbor: callbacks.onSelectNeighbor,
                                onInspectEvidence: callbacks.onInspectEvidence,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          for (final m in cappedMentors)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: SizedBox(
                                height: _cardHeight,
                                child: _WideColumnNodeCard(
                                  key: ValueKey<String>(
                                    'wide-mentor-node-${m.mbid}',
                                  ),
                                  neighbor: m,
                                  inEra: state.isNeighborInEra(m),
                                  onTap: () => callbacks.onSelectNeighbor(m),
                                  onTapBadge: () =>
                                      callbacks.onInspectEvidence(m),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Right column: STREAMS (Followers)
                    Positioned(
                      right: 0,
                      top: 0,
                      width: sideColW,
                      bottom: 0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _BucketHeader(
                            title: 'STREAMS ▼',
                            totalCount: visibleFollowers.length,
                            accentColor: AppTheme.accentCyan,
                            overflowCount:
                                visibleFollowers.length > _kMaxBucketVisible
                                ? visibleFollowers.length - _kMaxBucketVisible
                                : 0,
                            overflowKey: const ValueKey<String>(
                              'wide-followers-overflow',
                            ),
                            onOpenOverflow: () => unawaited(
                              showNeighborsOverflowSheet(
                                context,
                                title: 'Followers & Descendants',
                                neighbors: visibleFollowers,
                                onSelectNeighbor: callbacks.onSelectNeighbor,
                                onInspectEvidence: callbacks.onInspectEvidence,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          for (final f in cappedFollowers)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: SizedBox(
                                height: _cardHeight,
                                child: _WideColumnNodeCard(
                                  key: ValueKey<String>(
                                    'wide-follower-node-${f.mbid}',
                                  ),
                                  neighbor: f,
                                  inEra: state.isNeighborInEra(f),
                                  onTap: () => callbacks.onSelectNeighbor(f),
                                  onTapBadge: () =>
                                      callbacks.onInspectEvidence(f),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Center Hub
                    Positioned(
                      left: centerLeft,
                      top: 8,
                      width: centerW,
                      height: canvasHeight - 106,
                      child: SingleChildScrollView(
                        child: CenterArtistHubCard(
                          artist: artist,
                          callbacks: callbacks,
                        ),
                      ),
                    ),
                    // Peers emerald arc at bottom center
                    Positioned(
                      left: sideColW + 12,
                      right: sideColW + 12,
                      bottom: 4,
                      height: 76,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(
                            'PEERS ◀▶ (${visiblePeers.length})',
                            style: const TextStyle(
                              color: AppTheme.accentEmerald,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (cappedPeers.isEmpty)
                            const Text(
                              'No peers active under current filters',
                              style: TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 11,
                              ),
                            )
                          else
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  for (final peer in cappedPeers)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      child: _PeerStripChip(
                                        neighbor: peer,
                                        inEra: state.isNeighborInEra(peer),
                                        onTap: () =>
                                            callbacks.onSelectNeighbor(peer),
                                        onInspect: () =>
                                            callbacks.onInspectEvidence(peer),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Clickable midpoint evidence badges positioned on Bezier t = 0.5
                    for (final spec in bezierSpecs)
                      Positioned(
                        left: spec.midpoint.dx - 13,
                        top: spec.midpoint.dy - 13,
                        child: _MidpointEvidenceBadge(
                          key: ValueKey<String>(
                            'wide-edge-badge-${spec.neighbor.edgeId}',
                          ),
                          neighbor: spec.neighbor,
                          inEra: spec.inEra,
                          onTap: () =>
                              callbacks.onInspectEvidence(spec.neighbor),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 18),
        LocalIndieDescendantsShelf(
          artist: artist,
          onClaimLineage: callbacks.onClaimLineage,
        ),
      ],
    );
  }
}

/// Focused Center Artist Hub card shared by Mobile & Wide Ego-Graphs.
class CenterArtistHubCard extends ConsumerWidget {
  const CenterArtistHubCard({
    super.key,
    required this.artist,
    required this.callbacks,
  });

  final RootsArtist artist;
  final RootsEgoCallbacks callbacks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(rootsControllerProvider);
    final controller = ref.read(rootsControllerProvider.notifier);
    final previewState = ref.watch(rootsPreviewPlaybackProvider);

    final isSaved = state.isArtistBookmarked(artist.mbid);
    final previews = state.focusedPreviews;
    final playablePreviews = previews
        .where((p) => p.hasPlayablePreview)
        .toList(growable: false);

    return Container(
      key: ValueKey<String>('center-artist-hub-${artist.mbid}'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF101829), Color(0xFF172338)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.accentCyan.withValues(alpha: 0.55),
          width: 1.4,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppTheme.accentCyan.withValues(alpha: 0.12),
            blurRadius: 18,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ArtistPortraitAvatar(
                name: artist.name,
                imageUrl: artist.imageUrl,
                fallbackImageUrl: ArtistPortraitAvatar.firstArtworkUrl(
                  <Iterable<PreviewTrack>>[previews, artist.topTracks],
                ),
                radius: 36,
                borderColor: artist.isHipHopLegend
                    ? AppTheme.accentCyan
                    : AppTheme.accentAmber,
                borderWidth: 2.5,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            artist.name,
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                            ),
                          ),
                        ),
                        IconButton(
                          key: const ValueKey<String>(
                            'roots-save-to-wristband-icon',
                          ),
                          tooltip: isSaved ? 'Bookmarked' : 'Bookmark',
                          onPressed: () =>
                              unawaited(controller.toggleArtistBookmark(artist)),
                          icon: Icon(
                            isSaved
                                ? Icons.bookmark
                                : Icons.bookmark_border,
                            color: isSaved
                                ? AppTheme.accentAmber
                                : AppTheme.accentCyan,
                          ),
                        ),
                      ],
                    ),
                    if ((artist.neighborhood ?? '').trim().isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        '${artist.originDisplay} • ${artist.neighborhood!.trim()}',
                        key: ValueKey<String>(
                          'roots-artist-neighborhood-${artist.mbid}',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        if (artist.cityRank != null)
                          Container(
                            key: ValueKey<String>(
                              'roots-city-rank-badge-${artist.mbid}',
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3.5,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: <Color>[
                                  Color(0xFFF59E0B),
                                  Color(0xFFFBBF24),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: const Color(0xFFFDE68A),
                                width: 0.9,
                              ),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: AppTheme.accentAmber.withValues(
                                    alpha: 0.28,
                                  ),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              '#${artist.cityRank} in ${artist.originCity}',
                              style: const TextStyle(
                                color: Color(0xFF0A0F1A),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.25,
                              ),
                            ),
                          ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.accentAmber.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppTheme.accentAmber.withValues(
                                alpha: 0.55,
                              ),
                            ),
                          ),
                          child: Text(
                            'ACTIVE ${artist.eraLabel}',
                            style: const TextStyle(
                              color: AppTheme.accentAmber,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (artist.hasMemorial)
                          ActionChip(
                            key: const ValueKey<String>(
                              'roots-memorial-pin-chip',
                            ),
                            visualDensity: VisualDensity.compact,
                            backgroundColor: AppTheme.accentPurple.withValues(
                              alpha: 0.18,
                            ),
                            side: BorderSide(
                              color: AppTheme.accentPurple.withValues(
                                alpha: 0.6,
                              ),
                            ),
                            label: const Text(
                              '🕯️ Memorial Pin',
                              style: TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            onPressed: () => callbacks.onOpenMemorial?.call(
                              artist.memorialIds.first,
                            ),
                          ),
                      ],
                    ),
                    if (artist.primaryGenres.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: <Widget>[
                          for (final genre in artist.primaryGenres.take(4))
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceElevated,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppTheme.borderSubtle),
                              ),
                              child: Text(
                                genre,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if ((artist.imageCredit ?? '').trim().isNotEmpty ||
              (artist.imageLicense ?? '').trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              'Portrait: ${artist.imageCredit ?? 'Wikimedia Commons'}'
              '${artist.imageLicense != null ? ' (${artist.imageLicense})' : ''}',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 10.5,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              OutlinedButton.icon(
                key: const ValueKey<String>('roots-view-city-on-map'),
                onPressed: () {
                  final slug =
                      (artist.originCitySlug ?? '').trim().isNotEmpty
                          ? artist.originCitySlug!.trim()
                          : artist.originCity
                                .trim()
                                .toLowerCase()
                                .replaceAll(' ', '_');
                  callbacks.onViewCityOnMap?.call(
                    slug,
                    artist.originCity,
                    artist.originStateCode ?? '',
                    artist.originLat,
                    artist.originLng,
                  );
                },
                icon: const Icon(Icons.location_on_rounded, size: 16),
                label: Text('📍 View ${artist.originCity} on Map'),
              ),
              ElevatedButton.icon(
                key: const ValueKey<String>('roots-save-to-wristband'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  backgroundColor: isSaved
                      ? AppTheme.accentAmber
                      : AppTheme.accentCyan,
                  foregroundColor: const Color(0xFF06131F),
                ),
                onPressed: () =>
                    unawaited(controller.toggleArtistBookmark(artist)),
                icon: Icon(
                  isSaved ? Icons.bookmark : Icons.bookmark_border,
                  size: 16,
                ),
                label: Text(isSaved ? 'Bookmarked' : 'Bookmark'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            artist.bioSummary,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          if ((artist.wikipediaUrl ?? '').trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            InkWell(
              onTap: () => unawaited(_launchExternalLink(artist.wikipediaUrl!)),
              child: const Text(
                'Biography excerpt · Wikipedia (CC BY-SA 4.0) ↗',
                style: TextStyle(
                  color: AppTheme.accentCyan,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppTheme.borderSubtle),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  'TOP 30s PREVIEWS',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              InkWell(
                onTap: () => unawaited(
                  _launchExternalLink(
                    'https://music.apple.com/us/search?term=${Uri.encodeComponent(artist.name)}',
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                  child: const Text(
                    'Apple Music ↗',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (state.isLoadingPreviews)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: LinearProgressIndicator(minHeight: 2.5),
            )
          else if (previews.isEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderSubtle),
              ),
              child: Row(
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      '30s previews unavailable offline. Tap Apple Music ↗ or retry when connected.',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => unawaited(controller.retryPreviews()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          else ...<Widget>[
            for (var i = 0; i < previews.length; i++)
              _ArtistPreviewRow(
                track: previews[i],
                isActive: previewState.activeTrack?.id == previews[i].id,
                previewState: previewState,
                isBookmarked: state.isTrackBookmarked(previews[i].id),
                onPlayOrToggle: () {
                  if (previewState.activeTrack?.id == previews[i].id) {
                    unawaited(
                      ref
                          .read(rootsPreviewPlaybackProvider.notifier)
                          .togglePlayPause(),
                    );
                  } else {
                    unawaited(
                      ref
                          .read(rootsPreviewPlaybackProvider.notifier)
                          .playPreview(previews[i], queue: previews),
                    );
                  }
                },
                onToggleBookmark: () => unawaited(
                  controller.toggleTrackBookmark(
                    previews[i],
                    artistMbid: artist.mbid,
                  ),
                ),
              ),
            if (playablePreviews.isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: ElevatedButton.icon(
                  key: const ValueKey<String>('roots-play-all-previews'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    backgroundColor: AppTheme.accentPurple,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => unawaited(controller.playFocusedPreviews()),
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: Text(
                    'Play all ${playablePreviews.length} previews (30s)',
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _ArtistPreviewRow extends StatelessWidget {
  const _ArtistPreviewRow({
    required this.track,
    required this.isActive,
    required this.previewState,
    required this.isBookmarked,
    required this.onPlayOrToggle,
    required this.onToggleBookmark,
  });

  final PreviewTrack track;
  final bool isActive;
  final PreviewPlaybackState previewState;
  final bool isBookmarked;
  final VoidCallback onPlayOrToggle;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final canPlay = track.hasPlayablePreview;

    return Container(
      key: ValueKey<String>('preview-row-${track.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isActive
            ? AppTheme.accentPurple.withValues(alpha: 0.14)
            : AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? AppTheme.accentPurple : AppTheme.borderSubtle,
        ),
      ),
      child: Row(
        children: <Widget>[
          if (isActive)
            PreviewCountdownRing(
              size: 44,
              position: previewState.position,
              duration: previewState.duration,
              isPlaying: previewState.isPlaying,
              artworkUrl: track.artworkUrl,
              onTap: onPlayOrToggle,
            )
          else
            IconButton(
              key: ValueKey<String>('preview-play-${track.id}'),
              onPressed: canPlay ? onPlayOrToggle : null,
              icon: Icon(
                Icons.play_circle_fill_rounded,
                size: 32,
                color: canPlay ? AppTheme.accentCyan : AppTheme.textSecondary,
              ),
            ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                if (track.albumTitle != null || track.releaseYear != null)
                  Text(
                    <String>[
                      if (track.albumTitle != null) track.albumTitle!,
                      if (track.releaseYear != null) '${track.releaseYear}',
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            key: ValueKey<String>('preview-apple-link-${track.id}'),
            borderRadius: BorderRadius.circular(999),
            onTap: () => unawaited(_launchExternalLink(track.storeUrl)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.22),
                ),
              ),
              child: const Text(
                'Apple Music ↗',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          IconButton(
            key: ValueKey<String>('preview-bookmark-${track.id}'),
            tooltip: isBookmarked ? 'Remove Bookmark' : 'Bookmark track',
            visualDensity: VisualDensity.compact,
            onPressed: onToggleBookmark,
            icon: Icon(
              isBookmarked ? Icons.bookmark : Icons.bookmark_border,
              size: 19,
              color: isBookmarked
                  ? RootsEdgeVisual.roseAccent
                  : AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Next-Gen Local Indie Descendants shelf bridging iconic lineage to live
/// Crime Maps Indie Creators with explicit compliance framing.
class LocalIndieDescendantsShelf extends ConsumerWidget {
  const LocalIndieDescendantsShelf({
    super.key,
    required this.artist,
    required this.onClaimLineage,
  });

  final RootsArtist artist;
  final void Function(
    String mentorMbid,
    String mentorName,
    String cityName,
    String stateCode,
  )?
  onClaimLineage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final geoState = ref.watch(geoRadioControllerProvider);
    final controller = ref.read(rootsControllerProvider.notifier);

    // Merge live queue tracks + seed tracks so newly uploaded creator drops
    // with `influenceMbids` appear right away while DMCA-hidden tracks stay off.
    final mergedById = <String, IndieTrack>{
      for (final seed in SeedData.buildSeedTracks()) seed.id: seed,
      for (final live in geoState.queue) live.id: live,
    };
    final descendants = controller.resolveLocalIndieDescendants(
      artist,
      mergedById.values.toList(growable: false),
      preferredCitySlug: geoState.activeCitySlug,
    );

    return Container(
      key: const ValueKey<String>('next-gen-indie-descendants-shelf'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppTheme.accentPurple.withValues(alpha: 0.42),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.mic_external_on_rounded,
                color: AppTheme.accentPurple,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Next-Gen Local Indie Descendants · ${artist.originCity}',
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Independent local artists inspired by this sound. Influence ≠ endorsement or affiliation.',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: 10),
          if (descendants.isEmpty)
            Text(
              'No indie drops tagged in ${artist.originCity} yet — be the first to claim your lineage.',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12.5,
              ),
            )
          else
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: descendants.length.clamp(0, 6),
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (BuildContext context, int index) {
                  final track = descendants[index];
                  final isCurrent =
                      geoState.currentTrack?.id == track.id &&
                      geoState.isPlaying;
                  return InkWell(
                    key: ValueKey<String>('indie-descendant-${track.id}'),
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      final geoCtrl = ref.read(
                        geoRadioControllerProvider.notifier,
                      );
                      if (isCurrent) {
                        unawaited(geoCtrl.togglePlayPause());
                      } else {
                        unawaited(geoCtrl.playTrack(track));
                      }
                    },
                    child: Container(
                      width: 220,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceElevated,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isCurrent
                              ? AppTheme.accentCyan
                              : AppTheme.borderSubtle,
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            isCurrent
                                ? Icons.pause_circle_filled_rounded
                                : Icons.play_circle_fill_rounded,
                            color: AppTheme.accentCyan,
                            size: 34,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Text(
                                  track.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${track.artistName} · ${track.cityName}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  track.genre,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppTheme.accentPurple,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  AppTheme.accentCyan.withValues(alpha: 0.22),
                  AppTheme.accentPurple.withValues(alpha: 0.22),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppTheme.accentCyan.withValues(alpha: 0.7),
              ),
            ),
            child: InkWell(
              key: const ValueKey<String>('roots-claim-lineage-cta'),
              borderRadius: BorderRadius.circular(14),
              onTap: () => onClaimLineage?.call(
                artist.mbid,
                artist.name,
                artist.originCity,
                artist.originStateCode ?? '',
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        "🎤 Inspired by ${artist.name}? Claim Your Spot on ${artist.originCity}'s Family Tree →",
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EdgeFilterStrip extends StatelessWidget {
  const _EdgeFilterStrip({
    required this.state,
    required this.controller,
    required this.compact,
  });

  final RootsState state;
  final RootsController controller;
  final bool compact;

  static const List<RootsEdgeType> _primaryTypes = <RootsEdgeType>[
    RootsEdgeType.studentOf,
    RootsEdgeType.influencedBy,
    RootsEdgeType.sampled,
    RootsEdgeType.collaboratedWith,
    RootsEdgeType.covered,
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          if (!compact)
            for (final type in _primaryTypes)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: FilterChip(
                  key: ValueKey<String>('edge-filter-${type.wireValue}'),
                  avatar: Icon(
                    RootsEdgeVisual.iconFor(type),
                    size: 14,
                    color: RootsEdgeVisual.colorFor(type),
                  ),
                  label: Text(
                    type.label,
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  selected: state.enabledEdgeTypes.contains(type),
                  onSelected: (_) => controller.toggleEdgeType(type),
                ),
              ),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: FilterChip(
              key: const ValueKey<String>('edge-filter-group-prod'),
              avatar: const Icon(Icons.album_outlined, size: 14),
              label: const Text(
                'Group / Prod.',
                style: TextStyle(fontSize: 11.5),
              ),
              selected: state.showSecondaryRoles,
              onSelected: (_) => controller.toggleSecondaryRoleEdges(),
            ),
          ),
          FilterChip(
            key: const ValueKey<String>('edge-filter-similar-algorithmic'),
            avatar: const Icon(Icons.blur_on_rounded, size: 14),
            label: const Text(
              'Similar · algorithmic',
              style: TextStyle(fontSize: 11.5),
            ),
            selected: state.showAlgorithmicSimilar,
            onSelected: controller.setShowAlgorithmicSimilar,
          ),
        ],
      ),
    );
  }
}

class _EraRangeControlBar extends StatelessWidget {
  const _EraRangeControlBar({
    required this.state,
    required this.controller,
  });

  final RootsState state;
  final RootsController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('roots-era-range-bar'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Row(
        children: <Widget>[
          Text(
            'ERA ${state.eraMinYear}–${state.eraMaxYear}',
            style: const TextStyle(
              color: AppTheme.accentAmber,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: RangeSlider(
              key: const ValueKey<String>('roots-era-range-slider'),
              min: 1920,
              max: 2026,
              divisions: 106,
              values: RangeValues(
                state.eraMinYear.toDouble(),
                state.eraMaxYear.toDouble(),
              ),
              labels: RangeLabels('${state.eraMinYear}', '${state.eraMaxYear}'),
              onChanged: (RangeValues values) {
                controller.setEraRange(
                  values.start.round(),
                  values.end.round(),
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: () => unawaited(controller.playEraDocumentary()),
            icon: const Icon(Icons.play_arrow_rounded, size: 16),
            label: const Text('Play this era'),
          ),
        ],
      ),
    );
  }
}

class _BucketHeader extends StatelessWidget {
  const _BucketHeader({
    required this.title,
    required this.totalCount,
    required this.accentColor,
    required this.overflowCount,
    required this.overflowKey,
    required this.onOpenOverflow,
  });

  final String title;
  final int totalCount;
  final Color accentColor;
  final int overflowCount;
  final Key overflowKey;
  final VoidCallback onOpenOverflow;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            '$title ($totalCount)',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: accentColor,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
        ),
        if (overflowCount > 0)
          TextButton(
            key: overflowKey,
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            ),
            onPressed: onOpenOverflow,
            child: Text(
              '+$overflowCount more',
              style: const TextStyle(
                color: AppTheme.accentCyan,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}

class _NeighborHorizontalCard extends StatelessWidget {
  const _NeighborHorizontalCard({
    super.key,
    required this.neighbor,
    required this.inEra,
    required this.onTap,
    required this.onTapBadge,
  });

  final EgoNeighbor neighbor;
  final bool inEra;
  final VoidCallback onTap;
  final VoidCallback onTapBadge;

  @override
  Widget build(BuildContext context) {
    final edgeColor = RootsEdgeVisual.colorFor(neighbor.type);
    final edgeIcon = RootsEdgeVisual.iconFor(neighbor.type);

    return Opacity(
      opacity: inEra ? 1.0 : 0.35,
      child: Material(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            width: 116,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: edgeColor.withValues(alpha: 0.45),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                ArtistPortraitAvatar(
                  name: neighbor.name,
                  imageUrl: neighbor.thumbUrl,
                  radius: 22,
                  borderColor: edgeColor,
                ),
                Text(
                  neighbor.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (neighbor.activeStartYear != null)
                  Text(
                    '${neighbor.activeStartYear}s',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                InkWell(
                  key: ValueKey<String>('edge-badge-${neighbor.edgeId}'),
                  borderRadius: BorderRadius.circular(999),
                  onTap: onTapBadge,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: edgeColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: edgeColor.withValues(alpha: 0.65),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(edgeIcon, size: 11, color: edgeColor),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            RootsEdgeVisual.shortLabelFor(neighbor.type),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: edgeColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WideColumnNodeCard extends StatelessWidget {
  const _WideColumnNodeCard({
    super.key,
    required this.neighbor,
    required this.inEra,
    required this.onTap,
    required this.onTapBadge,
  });

  final EgoNeighbor neighbor;
  final bool inEra;
  final VoidCallback onTap;
  final VoidCallback onTapBadge;

  @override
  Widget build(BuildContext context) {
    final color = RootsEdgeVisual.colorFor(neighbor.type);
    return Opacity(
      opacity: inEra ? 1.0 : 0.35,
      child: Material(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withValues(alpha: 0.5)),
            ),
            child: Row(
              children: <Widget>[
                ArtistPortraitAvatar(
                  name: neighbor.name,
                  imageUrl: neighbor.thumbUrl,
                  radius: 20,
                  borderColor: color,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        neighbor.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${neighbor.type.label}${neighbor.activeStartYear != null ? ' · ${neighbor.activeStartYear}' : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: color,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'View edge citations',
                  visualDensity: VisualDensity.compact,
                  onPressed: onTapBadge,
                  icon: Icon(
                    RootsEdgeVisual.iconFor(neighbor.type),
                    size: 16,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PeerStripChip extends StatelessWidget {
  const _PeerStripChip({
    required this.neighbor,
    required this.inEra,
    required this.onTap,
    required this.onInspect,
  });

  final EgoNeighbor neighbor;
  final bool inEra;
  final VoidCallback onTap;
  final VoidCallback onInspect;

  @override
  Widget build(BuildContext context) {
    final color = RootsEdgeVisual.colorFor(neighbor.type);
    return Opacity(
      opacity: inEra ? 1.0 : 0.35,
      child: InputChip(
        key: ValueKey<String>('peer-node-${neighbor.mbid}'),
        avatar: ArtistPortraitAvatar(
          name: neighbor.name,
          imageUrl: neighbor.thumbUrl,
          radius: 12,
          borderColor: color,
          borderWidth: 1.5,
        ),
        label: Text(
          neighbor.name,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: color.withValues(alpha: 0.12),
        side: BorderSide(color: color.withValues(alpha: 0.55)),
        deleteIcon: Icon(Icons.info_outline_rounded, size: 15, color: color),
        deleteButtonTooltipMessage: 'View peer citation',
        onPressed: onTap,
        onDeleted: onInspect,
      ),
    );
  }
}

class _MidpointEvidenceBadge extends StatelessWidget {
  const _MidpointEvidenceBadge({
    super.key,
    required this.neighbor,
    required this.inEra,
    required this.onTap,
  });

  final EgoNeighbor neighbor;
  final bool inEra;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = RootsEdgeVisual.colorFor(neighbor.type);
    return Opacity(
      opacity: inEra ? 1.0 : 0.35,
      child: Tooltip(
        message: '${neighbor.type.label}: ${neighbor.name} (tap for citations)',
        child: Material(
          color: AppTheme.bgDark,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.22),
                border: Border.all(color: color, width: 1.6),
              ),
              child: Icon(
                RootsEdgeVisual.iconFor(neighbor.type),
                size: 13,
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyNeighborHint extends StatelessWidget {
  const _EmptyNeighborHint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        text,
        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
      ),
    );
  }
}

class _MobileConvergencePainter extends CustomPainter {
  const _MobileConvergencePainter({
    required this.colors,
    required this.pointingDown,
  });

  final List<Color> colors;
  final bool pointingDown;

  @override
  void paint(Canvas canvas, Size size) {
    if (colors.isEmpty) return;
    final centerX = size.width / 2;
    final step = size.width / (colors.length + 1);

    for (var i = 0; i < colors.length; i++) {
      final startX = step * (i + 1);
      final paint = Paint()
        ..color = colors[i].withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8;

      final p0 = Offset(startX, pointingDown ? 0 : size.height);
      final p3 = Offset(centerX, pointingDown ? size.height : 0);
      final c1 = Offset(startX, size.height * 0.55);
      final c2 = Offset(centerX, size.height * 0.45);
      final path = Path()
        ..moveTo(p0.dx, p0.dy)
        ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p3.dx, p3.dy);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MobileConvergencePainter oldDelegate) {
    return oldDelegate.pointingDown != pointingDown ||
        oldDelegate.colors.length != colors.length;
  }
}

class _WideBezierSpec {
  const _WideBezierSpec({
    required this.neighbor,
    required this.start,
    required this.end,
    required this.inEra,
  });

  final EgoNeighbor neighbor;
  final Offset start;
  final Offset end;
  final bool inEra;

  /// Exact cubic midpoint `P(0.5)` when control points use horizontal midpoint.
  Offset get midpoint => Offset(
    (start.dx + end.dx) / 2,
    (start.dy + end.dy) / 2,
  );
}

class _WideEgoBezierPainter extends CustomPainter {
  const _WideEgoBezierPainter({
    required this.edges,
    required this.peerCount,
    required this.centerX,
    required this.centerBottomY,
    required this.peersRowY,
  });

  final List<_WideBezierSpec> edges;
  final int peerCount;
  final double centerX;
  final double centerBottomY;
  final double peersRowY;

  @override
  void paint(Canvas canvas, Size size) {
    for (final spec in edges) {
      final color = RootsEdgeVisual.colorFor(spec.neighbor.type).withValues(
        alpha: spec.inEra ? 0.68 : 0.2,
      );
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = spec.neighbor.type == RootsEdgeType.studentOf ? 2.6 : 2.0;

      final midX = (spec.start.dx + spec.end.dx) / 2;
      final path = Path()
        ..moveTo(spec.start.dx, spec.start.dy)
        ..cubicTo(
          midX,
          spec.start.dy,
          midX,
          spec.end.dy,
          spec.end.dx,
          spec.end.dy,
        );
      canvas.drawPath(path, paint);
    }

    if (peerCount > 0) {
      final peerPaint = Paint()
        ..color = AppTheme.accentEmerald.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8;
      canvas.drawLine(
        Offset(centerX, centerBottomY),
        Offset(centerX, peersRowY),
        peerPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WideEgoBezierPainter oldDelegate) {
    return oldDelegate.edges.length != edges.length ||
        oldDelegate.peerCount != peerCount ||
        oldDelegate.centerX != centerX;
  }
}
