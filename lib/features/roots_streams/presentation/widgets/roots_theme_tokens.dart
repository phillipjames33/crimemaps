import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/config/app_env.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/roots_models.dart';

/// Colorblind-safe visual styling for HipHop Family Tree lineage edges.
///
/// Strictly avoids [AppTheme.accentCrimson], which is reserved for violent crime
/// map alerts.
class RootsEdgeVisual {
  const RootsEdgeVisual._();

  static const Color roseAccent = Color(0xFFF472B6);

  static Color colorFor(RootsEdgeType type) {
    return switch (type) {
      RootsEdgeType.studentOf => AppTheme.accentAmber,
      RootsEdgeType.influencedBy => AppTheme.accentCyan,
      RootsEdgeType.sampled => AppTheme.accentPurple,
      RootsEdgeType.collaboratedWith => AppTheme.accentEmerald,
      RootsEdgeType.covered => roseAccent,
      RootsEdgeType.memberOf ||
      RootsEdgeType.producedFor => const Color(0xB838BDF8),
      RootsEdgeType.similarTo => AppTheme.textSecondary,
    };
  }

  static IconData iconFor(RootsEdgeType type) {
    return switch (type) {
      RootsEdgeType.studentOf => Icons.school_rounded,
      RootsEdgeType.influencedBy => Icons.auto_awesome_rounded,
      RootsEdgeType.sampled => Icons.graphic_eq_rounded,
      RootsEdgeType.collaboratedWith => Icons.people_alt_rounded,
      RootsEdgeType.covered => Icons.queue_music_rounded,
      RootsEdgeType.memberOf ||
      RootsEdgeType.producedFor => Icons.album_outlined,
      RootsEdgeType.similarTo => Icons.blur_on_rounded,
    };
  }

  static String shortLabelFor(RootsEdgeType type) {
    return switch (type) {
      RootsEdgeType.studentOf => 'Mentor',
      RootsEdgeType.influencedBy => 'Infl.',
      RootsEdgeType.sampled => 'Sampled',
      RootsEdgeType.collaboratedWith => 'Peer',
      RootsEdgeType.covered => 'Covered',
      RootsEdgeType.memberOf => 'Group',
      RootsEdgeType.producedFor => 'Prod.',
      RootsEdgeType.similarTo => 'Similar',
    };
  }

  static Color colorFromHex(String hex, {Color fallback = AppTheme.accentCyan}) {
    final cleaned = hex.trim().replaceFirst('#', '');
    if (cleaned.length == 6) {
      final parsed = int.tryParse('FF$cleaned', radix: 16);
      if (parsed != null) return Color(parsed);
    }
    return fallback;
  }
}

/// Crisp circular artist portrait.
///
/// Resolution order:
/// 1. [imageUrl] (e.g. Wikimedia Commons portrait),
/// 2. [fallbackImageUrl] (e.g. Apple iTunes artwork from `topTracks`),
/// 3. a stylized monogram — only when both are missing or fail to load
///    (offline, 404, CORS).
///
/// External URLs are normalized (HTTPS upgrade, hi-res iTunes artwork) and, on
/// Web, routed through [AppEnv.resolveMugshotImageUrl] so allowlisted non-CORS
/// hosts go through the `/api/mugshot-proxy` rewrite.
class ArtistPortraitAvatar extends StatelessWidget {
  const ArtistPortraitAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.fallbackImageUrl,
    this.radius = 28,
    this.borderColor = AppTheme.accentCyan,
    this.borderWidth = 2,
  });

  final String name;
  final String? imageUrl;
  final String? fallbackImageUrl;
  final double radius;
  final Color borderColor;
  final double borderWidth;

  static final RegExp _itunesArtworkSize = RegExp(
    r'/(\d{2,4})x(\d{2,4})(bb|cc|sr)?\.(jpg|jpeg|png|webp)$',
    caseSensitive: false,
  );

  static const Set<String> _httpsUpgradeHostSuffixes = <String>{
    'wikimedia.org',
    'wikipedia.org',
    'mzstatic.com',
    'apple.com',
  };

  /// Normalizes a raw portrait/artwork URL into a crisp, render-safe URL.
  ///
  /// Returns `null` for empty or non-http(s) values.
  static String? resolveDisplayUrl(String? raw) {
    var url = (raw ?? '').trim();
    if (url.isEmpty) return null;
    if (url.startsWith('//')) url = 'https:$url';
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasAuthority) return null;
    final scheme = uri.scheme.toLowerCase();
    if (scheme != 'https' && scheme != 'http') return null;
    final host = uri.host.toLowerCase();
    if (scheme == 'http' &&
        _httpsUpgradeHostSuffixes.any(
          (s) => host == s || host.endsWith('.$s'),
        )) {
      url = url.replaceFirst(RegExp('^http:', caseSensitive: false), 'https:');
    }
    // Apple iTunes artwork: upgrade tiny 60x60/100x100 thumbs to 600x600.
    if (host.endsWith('mzstatic.com')) {
      final match = _itunesArtworkSize.firstMatch(url);
      final width = int.tryParse(match?.group(1) ?? '');
      if (match != null && width != null && width < 600) {
        url = url.replaceRange(
          match.start,
          match.end,
          '/600x600${match.group(3) ?? 'bb'}.${match.group(4)}',
        );
      }
    }
    return AppEnv.resolveMugshotImageUrl(url);
  }

  /// First non-empty artwork URL across the given preview track lists.
  static String? firstArtworkUrl(Iterable<Iterable<PreviewTrack>> sources) {
    for (final tracks in sources) {
      for (final track in tracks) {
        final art = (track.artworkUrl ?? '').trim();
        if (art.isNotEmpty) return art;
      }
    }
    return null;
  }

  static String initialsFor(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) return '♪';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length.clamp(1, 2)).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final primary = resolveDisplayUrl(imageUrl);
    final fallbackResolved = resolveDisplayUrl(fallbackImageUrl);
    final fallback = fallbackResolved == primary ? null : fallbackResolved;
    final diameter = radius * 2;
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2.0;
    final cacheSize = (diameter * dpr).ceil().clamp(48, 1200);
    final monogram = Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            borderColor.withValues(alpha: 0.28),
            AppTheme.surfaceElevated,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initialsFor(name),
        style: TextStyle(
          color: AppTheme.textPrimary,
          fontWeight: FontWeight.w800,
          fontSize: radius * 0.62,
        ),
      ),
    );

    return Container(
      width: diameter + borderWidth * 2,
      height: diameter + borderWidth * 2,
      padding: EdgeInsets.all(borderWidth),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: ClipOval(
        child: _buildNetworkChain(
          urls: <String>[?primary, ?fallback],
          diameter: diameter,
          cacheSize: cacheSize,
          monogram: monogram,
        ),
      ),
    );
  }

  Widget _buildNetworkChain({
    required List<String> urls,
    required double diameter,
    required int cacheSize,
    required Widget monogram,
  }) {
    if (urls.isEmpty) return monogram;
    final url = urls.first;
    final rest = urls.sublist(1);
    return CachedNetworkImage(
      key: ValueKey<String>('artist-portrait-$url'),
      imageUrl: url,
      width: diameter,
      height: diameter,
      memCacheWidth: cacheSize,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
      fadeInDuration: const Duration(milliseconds: 180),
      // Non-blocking loading state: the monogram stays visible with a
      // determinate progress ring only while real bytes are streaming.
      progressIndicatorBuilder: (context, _, progress) {
        final value = progress.progress;
        if (value == null) return monogram;
        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            monogram,
            Padding(
              padding: EdgeInsets.all(diameter * 0.12),
              child: CircularProgressIndicator(
                value: value,
                strokeWidth: diameter >= 48 ? 2.2 : 1.4,
                color: borderColor,
                backgroundColor: Colors.black26,
              ),
            ),
          ],
        );
      },
      errorWidget: (_, _, _) => _buildNetworkChain(
        urls: rest,
        diameter: diameter,
        cacheSize: cacheSize,
        monogram: monogram,
      ),
    );
  }
}
