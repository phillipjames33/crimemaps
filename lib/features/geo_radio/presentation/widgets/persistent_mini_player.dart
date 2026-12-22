import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../roots_streams/domain/roots_models.dart';
import '../../../roots_streams/presentation/roots_controller.dart';
import '../../../roots_streams/presentation/widgets/preview_countdown_ring.dart';
import '../../data/audio_player_service.dart';
import '../../domain/track_model.dart';
import '../geo_radio_controller.dart';

/// Persistent mini-player docked at the bottom of the shell / Roots screen.
///
/// Cleanly switches between full-length Indie Radio / Podcast streams and
/// HipHop Family Tree 30-second CDN previews without letting previews hijack the
/// Indie Radio queue.
class PersistentMiniPlayer extends ConsumerWidget {
  const PersistentMiniPlayer({
    super.key,
    this.onReportDmca,
    this.hideWhenIdle = false,
  });

  final void Function(IndieTrack track)? onReportDmca;

  /// When true, renders nothing until the user explicitly selects or plays a
  /// track (`currentTrack != null`), keeping the initial map screen clean.
  final bool hideWhenIdle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final previewTrack = ref.watch(
      rootsPreviewPlaybackProvider.select((s) => s.activeTrack),
    );
    if (previewTrack != null) {
      return _PreviewMiniPlayerBody(track: previewTrack);
    }

    final track = ref.watch(
      geoRadioControllerProvider.select((s) {
        if (hideWhenIdle && !s.hasUserStartedPlayback && !s.isPlaying) {
          return null;
        }
        return s.currentTrack ?? (s.queue.isNotEmpty ? s.queue.first : null);
      }),
    );
    final isPlaying = ref.watch(
      geoRadioControllerProvider.select((s) => s.isPlaying),
    );

    if (track == null) {
      return const SizedBox.shrink();
    }

    final controller = ref.read(geoRadioControllerProvider.notifier);

    return Material(
      color: const Color(0xFF101828),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: isPlaying
                ? <Color>[
                    AppTheme.accentCyan.withValues(alpha: 0.14),
                    const Color(0xFF121C2E),
                    AppTheme.accentPurple.withValues(alpha: 0.12),
                  ]
                : const <Color>[
                    Color(0xFF121A2A),
                    Color(0xFF162033),
                  ],
          ),
          border: Border(
            top: BorderSide(
              color: isPlaying
                  ? AppTheme.accentCyan.withValues(alpha: 0.55)
                  : AppTheme.borderSubtle,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const _MiniPlayerProgressScrubber(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: <Widget>[
                  _CoverArtThumbnail(
                    coverArtUrl: track.coverArtUrl,
                    isPodcast: isPodcastGenre(track.genre),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Flexible(
                              child: Text(
                                track.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.accentCyan.withValues(
                                  alpha: 0.14,
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${track.cityName}, ${track.stateCode}',
                                style: const TextStyle(
                                  color: AppTheme.accentCyan,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          track.artistName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: const ValueKey<String>('mini-player-play-pause'),
                    tooltip: isPlaying ? 'Pause' : 'Play',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => unawaited(controller.togglePlayPause()),
                    icon: Icon(
                      isPlaying
                          ? Icons.pause_circle_filled_rounded
                          : Icons.play_circle_fill_rounded,
                      color: AppTheme.accentCyan,
                      size: 30,
                    ),
                  ),
                  IconButton(
                    key: const ValueKey<String>('mini-player-skip-next'),
                    tooltip: 'Next stream',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => unawaited(controller.next()),
                    icon: const Icon(
                      Icons.skip_next_rounded,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  IconButton(
                    key: const ValueKey<String>('mini-player-report-dmca'),
                    tooltip: 'Report DMCA',
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      final callback = onReportDmca;
                      if (callback != null) {
                        callback(track);
                      } else {
                        unawaited(controller.flagTrackDmca(track.id));
                      }
                    },
                    icon: const Icon(
                      Icons.flag_outlined,
                      color: AppTheme.accentAmber,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewMiniPlayerBody extends ConsumerWidget {
  const _PreviewMiniPlayerBody({required this.track});

  final PreviewTrack track;

  Future<void> _openStoreUrl(String storeUrl) async {
    final uri = Uri.tryParse(storeUrl.trim());
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final previewState = ref.watch(
      rootsPreviewPlaybackProvider.select(
        (PreviewPlaybackState s) => (
          isPlaying: s.isPlaying,
          hasFinished: s.hasFinished,
          canResumeIndie: s.canResumeIndie,
          hasNext: s.hasNext,
          queueCount: s.queue.length,
          queueIndex: s.queueIndex,
        ),
      ),
    );
    final controller = ref.read(rootsPreviewPlaybackProvider.notifier);

    return Material(
      key: const ValueKey<String>('mini-player-preview-mode'),
      color: const Color(0xFF101828),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: <Color>[
              AppTheme.accentPurple.withValues(alpha: 0.16),
              const Color(0xFF121C2E),
              AppTheme.accentCyan.withValues(alpha: 0.12),
            ],
          ),
          border: Border(
            top: BorderSide(
              color: previewState.hasFinished
                  ? AppTheme.accentAmber.withValues(alpha: 0.65)
                  : AppTheme.accentPurple.withValues(alpha: 0.6),
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const _PreviewProgressScrubber(),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 4),
              child: Row(
                children: <Widget>[
                  const _PreviewMiniPlayerRing(),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Flexible(
                              child: Text(
                                track.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              key: const ValueKey<String>(
                                'mini-player-preview-chip',
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.accentPurple.withValues(
                                  alpha: 0.22,
                                ),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: AppTheme.accentPurple.withValues(
                                    alpha: 0.55,
                                  ),
                                ),
                              ),
                              child: Text(
                                previewState.queueCount > 1
                                    ? 'PREVIEW ${previewState.queueIndex + 1}/${previewState.queueCount}'
                                    : 'PREVIEW',
                                style: const TextStyle(
                                  color: AppTheme.accentPurple,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${track.artistName} · HipHop Family Tree',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: const ValueKey<String>(
                      'mini-player-preview-play-pause',
                    ),
                    tooltip: previewState.hasFinished
                        ? 'Replay preview'
                        : (previewState.isPlaying ? 'Pause' : 'Play'),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => unawaited(controller.togglePlayPause()),
                    icon: Icon(
                      previewState.hasFinished
                          ? Icons.replay_circle_filled_rounded
                          : (previewState.isPlaying
                                ? Icons.pause_circle_filled_rounded
                                : Icons.play_circle_fill_rounded),
                      color: AppTheme.accentCyan,
                      size: 30,
                    ),
                  ),
                  if (previewState.hasNext)
                    IconButton(
                      key: const ValueKey<String>('mini-player-preview-next'),
                      tooltip: 'Next preview',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => unawaited(controller.nextPreview()),
                      icon: const Icon(
                        Icons.skip_next_rounded,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  IconButton(
                    key: const ValueKey<String>('mini-player-preview-close'),
                    tooltip: 'Close preview',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => unawaited(controller.dismissPreview()),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppTheme.textSecondary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  InkWell(
                    key: const ValueKey<String>(
                      'mini-player-preview-attribution',
                    ),
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => unawaited(_openStoreUrl(track.storeUrl)),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.24),
                        ),
                      ),
                      child: Text(
                        '${track.attributionLabel} ↗',
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  if (previewState.hasFinished || previewState.canResumeIndie)
                    ActionChip(
                      key: const ValueKey<String>('mini-player-resume-indie'),
                      visualDensity: VisualDensity.compact,
                      side: BorderSide(
                        color: previewState.hasFinished
                            ? AppTheme.accentAmber
                            : AppTheme.accentCyan.withValues(alpha: 0.6),
                      ),
                      backgroundColor: (previewState.hasFinished
                              ? AppTheme.accentAmber
                              : AppTheme.accentCyan)
                          .withValues(alpha: 0.16),
                      label: Text(
                        '↩ Resume Indie Stream',
                        style: TextStyle(
                          color: previewState.hasFinished
                              ? AppTheme.accentAmber
                              : AppTheme.accentCyan,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      onPressed: () =>
                          unawaited(controller.resumeIndieStream()),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewMiniPlayerRing extends ConsumerWidget {
  const _PreviewMiniPlayerRing();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timing = ref.watch(
      rootsPreviewPlaybackProvider.select(
        (PreviewPlaybackState s) => (
          position: s.position,
          duration: s.duration,
          isPlaying: s.isPlaying,
          artworkUrl: s.activeTrack?.artworkUrl,
        ),
      ),
    );

    return PreviewCountdownRing(
      key: const ValueKey<String>('mini-player-countdown-ring'),
      size: 44,
      position: timing.position,
      duration: timing.duration,
      isPlaying: timing.isPlaying,
      artworkUrl: timing.artworkUrl,
      onTap: () => unawaited(
        ref.read(rootsPreviewPlaybackProvider.notifier).togglePlayPause(),
      ),
    );
  }
}

class _PreviewProgressScrubber extends ConsumerWidget {
  const _PreviewProgressScrubber();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(
      rootsPreviewPlaybackProvider.select((PreviewPlaybackState s) {
        final totalMs = s.duration.inMilliseconds;
        if (totalMs <= 0) return 0.0;
        return (s.position.inMilliseconds / totalMs).clamp(0.0, 1.0);
      }),
    );

    return LinearProgressIndicator(
      value: progress,
      minHeight: 2.5,
      backgroundColor: AppTheme.surfaceDark,
      color: AppTheme.accentPurple,
    );
  }
}

/// Scoped progress scrubber that watches only playback `position` and
/// `duration` via `.select(...)` to avoid rebuilding the entire mini-player
/// on every audio position tick.
class _MiniPlayerProgressScrubber extends ConsumerWidget {
  const _MiniPlayerProgressScrubber();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(
      geoRadioControllerProvider.select((s) {
        final totalMs = s.duration.inMilliseconds;
        if (totalMs <= 0) return 0.0;
        final ratio = s.position.inMilliseconds / totalMs;
        return ratio.clamp(0.0, 1.0);
      }),
    );

    return LinearProgressIndicator(
      value: progress,
      minHeight: 2.5,
      backgroundColor: AppTheme.surfaceDark,
      color: AppTheme.accentCyan,
    );
  }
}

class _CoverArtThumbnail extends StatelessWidget {
  const _CoverArtThumbnail({
    required this.coverArtUrl,
    this.isPodcast = false,
  });

  final String coverArtUrl;
  final bool isPodcast;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Icon(
        isPodcast ? Icons.podcasts_rounded : Icons.album_rounded,
        color: AppTheme.accentPurple,
        size: 22,
      ),
    );

    if (coverArtUrl.trim().isEmpty) {
      return placeholder;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: CachedNetworkImage(
        imageUrl: coverArtUrl,
        width: 42,
        height: 42,
        fit: BoxFit.cover,
        placeholder: (context, url) => placeholder,
        errorWidget: (context, url, error) => placeholder,
      ),
    );
  }
}
