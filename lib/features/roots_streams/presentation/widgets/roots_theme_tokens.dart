import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/roots_models.dart';

/// Colorblind-safe visual styling for Roots & Streams lineage edges.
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

/// Circular artist portrait with monogram fallback for missing/offline images.
class ArtistPortraitAvatar extends StatelessWidget {
  const ArtistPortraitAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.radius = 28,
    this.borderColor = AppTheme.accentCyan,
    this.borderWidth = 2,
  });

  final String name;
  final String? imageUrl;
  final double radius;
  final Color borderColor;
  final double borderWidth;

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
    final url = (imageUrl ?? '').trim();
    final diameter = radius * 2;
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
        child: url.isEmpty
            ? monogram
            : CachedNetworkImage(
                imageUrl: url,
                width: diameter,
                height: diameter,
                fit: BoxFit.cover,
                placeholder: (context, _) => monogram,
                errorWidget: (_, _, _) => monogram,
              ),
      ),
    );
  }
}
