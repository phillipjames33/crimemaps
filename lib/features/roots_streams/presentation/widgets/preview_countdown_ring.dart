import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// 44dp (configurable) circular countdown ring for 30-second audio previews.
///
/// Transitions cleanly from [AppTheme.accentCyan] to [AppTheme.accentAmber]
/// during the final 5 seconds of playback.
class PreviewCountdownRing extends StatelessWidget {
  const PreviewCountdownRing({
    super.key,
    required this.position,
    required this.duration,
    required this.isPlaying,
    this.size = 44.0,
    this.artworkUrl,
    this.showRemainingSeconds = true,
    this.onTap,
  });

  final Duration position;
  final Duration duration;
  final bool isPlaying;
  final double size;
  final String? artworkUrl;
  final bool showRemainingSeconds;
  final VoidCallback? onTap;

  /// Returns [AppTheme.accentAmber] in the final 5 seconds and
  /// [AppTheme.accentCyan] otherwise.
  static Color ringColorFor({
    required Duration position,
    required Duration duration,
  }) {
    final remaining = remainingDuration(position: position, duration: duration);
    if (duration > Duration.zero && remaining <= const Duration(seconds: 5)) {
      return AppTheme.accentAmber;
    }
    return AppTheme.accentCyan;
  }

  /// Remaining duration clamped to non-negative values.
  static Duration remainingDuration({
    required Duration position,
    required Duration duration,
  }) {
    final diff = duration - position;
    return diff.isNegative ? Duration.zero : diff;
  }

  /// Ratio of preview remaining (`1.0` at start, `0.0` when finished).
  static double remainingFraction({
    required Duration position,
    required Duration duration,
  }) {
    final totalMs = duration.inMilliseconds;
    if (totalMs <= 0) return 0.0;
    final remMs = remainingDuration(
      position: position,
      duration: duration,
    ).inMilliseconds;
    return (remMs / totalMs).clamp(0.0, 1.0);
  }

  static String formatCountdown(Duration remaining) {
    final totalSec = remaining.inSeconds.clamp(0, 999);
    final mins = totalSec ~/ 60;
    final secs = (totalSec % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final remaining = remainingDuration(position: position, duration: duration);
    final fraction = remainingFraction(position: position, duration: duration);
    final ringColor = ringColorFor(position: position, duration: duration);
    final hasArtwork = (artworkUrl ?? '').trim().isNotEmpty;

    Widget content = RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: PreviewCountdownRingPainter(
            progress: fraction,
            ringColor: ringColor,
            trackColor: AppTheme.borderSubtle,
            strokeWidth: 3.0,
          ),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: ClipOval(
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  if (hasArtwork)
                    CachedNetworkImage(
                      imageUrl: artworkUrl!.trim(),
                      fit: BoxFit.cover,
                      placeholder: (context, url) => _fallbackCenter(),
                      errorWidget: (context, url, error) => _fallbackCenter(),
                    )
                  else
                    _fallbackCenter(),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppTheme.bgDark.withValues(
                        alpha: hasArtwork ? 0.56 : 0.72,
                      ),
                    ),
                    child: Center(
                      child: showRemainingSeconds
                          ? Text(
                              formatCountdown(remaining),
                              style: TextStyle(
                                color: ringColor,
                                fontSize: size >= 44 ? 10.5 : 9.5,
                                fontWeight: FontWeight.w800,
                                height: 1.0,
                              ),
                            )
                          : Icon(
                              isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: size * 0.45,
                              color: ringColor,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (onTap != null) {
      content = InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: content,
      );
    }

    return content;
  }

  Widget _fallbackCenter() {
    return Container(
      color: AppTheme.surfaceElevated,
      child: const Icon(
        Icons.music_note_rounded,
        size: 16,
        color: AppTheme.textSecondary,
      ),
    );
  }
}

/// Custom painter rendering the circular preview countdown arc.
class PreviewCountdownRingPainter extends CustomPainter {
  const PreviewCountdownRingPainter({
    required this.progress,
    required this.ringColor,
    required this.trackColor,
    this.strokeWidth = 3.0,
  });

  final double progress;
  final Color ringColor;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    if (radius <= 0) return;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final arcPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    final clamped = progress.clamp(0.0, 1.0);
    if (clamped > 0) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * clamped,
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant PreviewCountdownRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.ringColor != ringColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
