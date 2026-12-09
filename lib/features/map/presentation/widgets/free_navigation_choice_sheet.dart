import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../monetization/presentation/paywall_screen.dart';
import '../../data/google_navigation_service.dart';

/// Dark car-nav navigation choice sheet presented to free-tier users when they
/// tap **Navigate** on an incident, memorial, or map search destination.
///
/// Prevents paid `Routes API v2` (`TRAFFIC_AWARE`, `$10/1k` calls) invocation
/// for free users while offering:
/// - **Primary Free CTA:** 1-tap external Google Maps turn-by-turn handoff (`$0`)
/// - **Pro Upgrade CTA:** direct upgrade path to Crime Maps Pro in-app 3D
///   Car-Nav & real-time traffic routing
class FreeNavigationChoiceSheet extends StatelessWidget {
  const FreeNavigationChoiceSheet({
    super.key,
    required this.destinationLabel,
    required this.destinationAddress,
    required this.destinationLat,
    required this.destinationLng,
    this.originLat,
    this.originLng,
    this.onUpgradeToPro,
    this.onLaunchExternalMaps,
  });

  final String destinationLabel;
  final String destinationAddress;
  final double destinationLat;
  final double destinationLng;
  final double? originLat;
  final double? originLng;
  final VoidCallback? onUpgradeToPro;
  final Future<bool> Function(Uri uri)? onLaunchExternalMaps;

  static Future<void> show(
    BuildContext context, {
    required String destinationLabel,
    required String destinationAddress,
    required double destinationLat,
    required double destinationLng,
    double? originLat,
    double? originLng,
    VoidCallback? onUpgradeToPro,
    Future<bool> Function(Uri uri)? onLaunchExternalMaps,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return Container(
          decoration: const BoxDecoration(
            color: AppTheme.surfaceDark,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(
              top: BorderSide(color: AppTheme.borderSubtle),
            ),
          ),
          child: FreeNavigationChoiceSheet(
            destinationLabel: destinationLabel,
            destinationAddress: destinationAddress,
            destinationLat: destinationLat,
            destinationLng: destinationLng,
            originLat: originLat,
            originLng: originLng,
            onUpgradeToPro: onUpgradeToPro,
            onLaunchExternalMaps: onLaunchExternalMaps,
          ),
        );
      },
    );
  }

  Future<void> _launchFreeExternalNavigation(BuildContext context) async {
    final uri = GoogleNavigationService.buildExternalGoogleMapsUri(
      destinationLat: destinationLat,
      destinationLng: destinationLng,
      originLat: originLat,
      originLng: originLng,
    );

    final launched = onLaunchExternalMaps != null
        ? await onLaunchExternalMaps!(uri)
        : await launchUrl(
            uri,
            mode: LaunchMode.externalApplication,
          );

    if (!context.mounted) return;
    if (launched) {
      unawaited(Navigator.of(context).maybePop());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to launch external Google Maps navigation.'),
        ),
      );
    }
  }

  void _handleProUpgrade(BuildContext context) {
    unawaited(Navigator.of(context).maybePop());
    if (onUpgradeToPro != null) {
      onUpgradeToPro!();
      return;
    }
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext routeContext) => const PaywallScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolvedAddress = destinationAddress.trim().isNotEmpty
        ? destinationAddress.trim()
        : '${destinationLat.toStringAsFixed(5)}, ${destinationLng.toStringAsFixed(5)}';

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
        child: Column(
          key: const Key('free_navigation_choice_sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.borderSubtle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Destination header
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.accentCyan.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: AppTheme.accentCyan.withValues(alpha: 0.55),
                    ),
                  ),
                  child: const Icon(
                    Icons.navigation_rounded,
                    color: AppTheme.accentCyan,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'TURN-BY-TURN NAVIGATION',
                        style: TextStyle(
                          color: AppTheme.accentCyan,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        destinationLabel,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        resolvedAddress,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Primary Free CTA: External Google Maps ($0)
            ElevatedButton.icon(
              key: const Key('free_nav_google_maps_button'),
              onPressed: () =>
                  unawaited(_launchFreeExternalNavigation(context)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentCyan,
                foregroundColor: const Color(0xFF06131F),
                minimumSize: const Size(0, 50),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              icon: const Icon(Icons.directions_rounded, size: 20),
              label: const Text(
                'Open Free Turn-by-Turn in Google Maps (\$0)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Pro Upgrade CTA: In-App 3D Car-Nav & Traffic Routing
            Material(
              color: AppTheme.accentAmber.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                key: const Key('free_nav_pro_upgrade_button'),
                borderRadius: BorderRadius.circular(14),
                onTap: () => _handleProUpgrade(context),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppTheme.accentAmber.withValues(alpha: 0.6),
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppTheme.accentAmber.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.auto_awesome_rounded,
                          color: AppTheme.accentAmber,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Unlock In-App 3D Car-Nav & Traffic Routing (Crime Maps Pro)',
                              style: TextStyle(
                                color: AppTheme.accentAmber,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                height: 1.25,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Live 3D HUD, traffic-aware ETAs, in-app Street View & 3D Flyover',
                              style: TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 11.5,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppTheme.accentAmber,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
