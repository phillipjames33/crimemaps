import 'package:flutter/material.dart';

import '../../../../core/config/app_env.dart';
import '../../../../core/theme/app_theme.dart';

/// Sleek dark car-nav location header card rendered for free-tier users in
/// place of the paid Google Street View Static API (`$7/1k` calls).
///
/// Guarantees ZERO network calls to `maps.googleapis.com/maps/api/streetview`
/// for non-Pro users while providing:
/// - Exact street address / place name & WGS84 coordinates
/// - 1-tap free external launch into Google Street View (`$0`)
/// - Compact gold Pro upgrade badge routing to the paywall
class FreeStreetViewLocationCard extends StatelessWidget {
  const FreeStreetViewLocationCard({
    super.key,
    required this.placeName,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.onOpenFreeStreetView,
    required this.onUpgradeToPro,
    this.launchButtonKey,
    this.proBadgeKey,
    this.compact = false,
  });

  final String placeName;
  final String address;
  final double latitude;
  final double longitude;
  final VoidCallback onOpenFreeStreetView;
  final VoidCallback onUpgradeToPro;
  final Key? launchButtonKey;
  final Key? proBadgeKey;
  final bool compact;

  /// Returns `true` when [rawUrl] targets the paid Google Street View Static
  /// API endpoint (`maps.googleapis.com/maps/api/streetview`).
  static bool isPaidStreetViewUrl(String? rawUrl) {
    final trimmed = rawUrl?.trim() ?? '';
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return false;
    final host = uri.host.toLowerCase();
    final path = uri.path.toLowerCase();
    return host == 'maps.googleapis.com' &&
        path.contains('/maps/api/streetview');
  }

  /// Resolves the Street View image URL with strict Pro-tier COGS gating.
  ///
  /// - When [isPro] is `false`, NEVER invokes [AppEnv.buildStreetViewUrl] and
  ///   strips any pre-populated paid `maps.googleapis.com/maps/api/streetview`
  ///   URL so zero paid image requests are ever dispatched.
  /// - When [isPro] is `true`, preserves [explicitUrl] or builds a Street View
  ///   Static API URL when a Google Maps API key is configured.
  static String? resolveStreetViewUrl({
    required bool isPro,
    required double latitude,
    required double longitude,
    String? explicitUrl,
    int width = 640,
    int height = 320,
  }) {
    final trimmedExplicit = explicitUrl?.trim();
    if (!isPro) {
      if (trimmedExplicit != null &&
          trimmedExplicit.isNotEmpty &&
          !isPaidStreetViewUrl(trimmedExplicit)) {
        return trimmedExplicit;
      }
      return null;
    }

    if (trimmedExplicit != null && trimmedExplicit.isNotEmpty) {
      return trimmedExplicit;
    }
    return AppEnv.buildStreetViewUrl(
      latitude: latitude,
      longitude: longitude,
      width: width,
      height: height,
    );
  }

  /// Builds the free (`$0`) interactive Google Street View panorama deep link.
  static Uri buildExternalStreetViewUri({
    required double latitude,
    required double longitude,
  }) {
    return Uri.parse(
      'https://www.google.com/maps/@?api=1&map_action=pano'
      '&viewpoint=$latitude,$longitude',
    );
  }

  @override
  Widget build(BuildContext context) {
    final coordinates =
        '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
    final displayLocation = address.trim().isNotEmpty ? address : placeName;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 12 : 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF132238),
            Color(0xFF0C1422),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppTheme.accentCyan.withValues(alpha: 0.28),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: compact ? 36 : 40,
                height: compact ? 36 : 40,
                decoration: BoxDecoration(
                  color: AppTheme.accentCyan.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: AppTheme.accentCyan.withValues(alpha: 0.45),
                  ),
                ),
                child: Icon(
                  Icons.streetview_rounded,
                  size: compact ? 20 : 22,
                  color: AppTheme.accentCyan,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      placeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      displayLocation,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFCBD5E1),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'GPS • $coordinates',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.accentCyan,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 10 : 12),

          // Free 1-tap external Google Street View launcher ($0)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: launchButtonKey,
              onPressed: onOpenFreeStreetView,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.textPrimary,
                backgroundColor: AppTheme.surfaceElevated,
                side: BorderSide(
                  color: AppTheme.accentCyan.withValues(alpha: 0.5),
                ),
                minimumSize: Size(0, compact ? 40 : 42),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              icon: const Icon(
                Icons.streetview_rounded,
                size: 17,
                color: AppTheme.accentCyan,
              ),
              label: const Text(
                'Open in Google Street View (Free)',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Compact gold Pro badge routing to paywall
          Material(
            color: AppTheme.accentAmber.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              key: proBadgeKey,
              borderRadius: BorderRadius.circular(10),
              onTap: onUpgradeToPro,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppTheme.accentAmber.withValues(alpha: 0.55),
                  ),
                ),
                child: const Row(
                  children: <Widget>[
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 15,
                      color: AppTheme.accentAmber,
                    ),
                    SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'Pro: In-App Street View & 3D Flyover',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppTheme.accentAmber,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: AppTheme.accentAmber,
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
