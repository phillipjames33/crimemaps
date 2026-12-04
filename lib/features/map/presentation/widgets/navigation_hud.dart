import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/google_navigation_service.dart';
import '../../domain/navigation_route_model.dart';
import '../navigation_controller.dart';

/// Sleek dark car-navigation maneuver HUD shown ONLY when a route is loading,
/// previewed, actively navigating, arrived, or reporting a lookup error.
///
/// Renders zero pixels when [NavigationStatus.idle] so the default map canvas
/// stays 100% unobstructed on launch.
class NavigationHud extends ConsumerWidget {
  const NavigationHud({super.key});

  Future<void> _openInGoogleMaps(
    BuildContext context,
    NavigationRoute route,
  ) async {
    final uri = GoogleNavigationService.buildExternalGoogleMapsUri(
      destinationLat: route.destination.latitude,
      destinationLng: route.destination.longitude,
      originLat: route.origin.latitude,
      originLng: route.origin.longitude,
    );
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to open external Google Maps navigation.'),
        ),
      );
    }
  }

  static IconData maneuverIcon(String maneuver) {
    switch (maneuver.toUpperCase()) {
      case 'TURN_LEFT':
        return Icons.turn_left_rounded;
      case 'TURN_RIGHT':
        return Icons.turn_right_rounded;
      case 'TURN_SLIGHT_LEFT':
      case 'FORK_LEFT':
      case 'KEEP_LEFT':
        return Icons.turn_slight_left_rounded;
      case 'TURN_SLIGHT_RIGHT':
      case 'FORK_RIGHT':
      case 'KEEP_RIGHT':
        return Icons.turn_slight_right_rounded;
      case 'TURN_SHARP_LEFT':
        return Icons.turn_sharp_left_rounded;
      case 'TURN_SHARP_RIGHT':
        return Icons.turn_sharp_right_rounded;
      case 'UTURN_LEFT':
        return Icons.u_turn_left_rounded;
      case 'UTURN_RIGHT':
        return Icons.u_turn_right_rounded;
      case 'RAMP_LEFT':
        return Icons.ramp_left_rounded;
      case 'RAMP_RIGHT':
        return Icons.ramp_right_rounded;
      case 'MERGE':
        return Icons.merge_rounded;
      case 'ROUNDABOUT_LEFT':
        return Icons.roundabout_left_rounded;
      case 'ROUNDABOUT_RIGHT':
        return Icons.roundabout_right_rounded;
      case 'ARRIVE':
      case 'DESTINATION':
        return Icons.flag_rounded;
      default:
        return Icons.straight_rounded;
    }
  }

  static String formatDistance(int meters) {
    if (meters <= 0) return '0 ft';
    final feet = meters * 3.28084;
    if (feet < 1000) {
      final roundedFeet = ((feet / 50).round() * 50).clamp(50, 950);
      return '$roundedFeet ft';
    }
    final miles = meters / 1609.344;
    if (miles < 10) {
      return '${miles.toStringAsFixed(1)} mi';
    }
    return '${miles.round()} mi';
  }

  static String formatDuration(int seconds) {
    if (seconds <= 0) return '0 min';
    final totalMinutes = (seconds / 60).ceil();
    if (totalMinutes < 60) {
      return '$totalMinutes min';
    }
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    if (mins == 0) return '$hours hr';
    return '$hours hr $mins min';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navState = ref.watch(navigationControllerProvider);
    if (navState.status == NavigationStatus.idle) {
      return const SizedBox.shrink();
    }

    final controller = ref.read(navigationControllerProvider.notifier);

    if (navState.status == NavigationStatus.loading) {
      return _HudShell(
        key: const Key('navigation_hud_loading'),
        borderColor: AppTheme.accentCyan.withValues(alpha: 0.45),
        child: Row(
          children: <Widget>[
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: AppTheme.accentCyan,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Calculating turn-by-turn route...',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              key: const Key('nav_hud_cancel_loading_button'),
              tooltip: 'Cancel route',
              visualDensity: VisualDensity.compact,
              onPressed: controller.stopNavigation,
              icon: const Icon(
                Icons.close_rounded,
                size: 18,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    if (navState.status == NavigationStatus.error) {
      return _HudShell(
        key: const Key('navigation_hud_error'),
        borderColor: AppTheme.accentCrimson.withValues(alpha: 0.55),
        child: Row(
          children: <Widget>[
            const Icon(
              Icons.error_outline_rounded,
              size: 20,
              color: AppTheme.accentCrimson,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                navState.errorMessage ?? 'Unable to calculate route.',
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              key: const Key('nav_hud_dismiss_error_button'),
              tooltip: 'Dismiss',
              visualDensity: VisualDensity.compact,
              onPressed: controller.stopNavigation,
              icon: const Icon(
                Icons.close_rounded,
                size: 18,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    final route = navState.route;
    if (route == null) return const SizedBox.shrink();

    final isNavigating = navState.status == NavigationStatus.navigating;
    final isArrived = navState.status == NavigationStatus.arrived;
    final step = route.steps.isNotEmpty
        ? route.steps[navState.currentStepIndex.clamp(0, route.steps.length - 1)]
        : null;

    final accentColor = isArrived
        ? AppTheme.accentEmerald
        : (isNavigating ? AppTheme.accentEmerald : AppTheme.accentCyan);

    final primaryInstruction = isArrived
        ? 'Arrived at ${route.destinationLabel}'
        : (isNavigating && step != null
            ? step.instruction
            : route.destinationLabel);

    final secondaryLine = isArrived
        ? route.destinationAddress
        : (isNavigating
            ? 'Step ${navState.currentStepIndex + 1} of ${route.steps.length} • ${route.destinationLabel}'
            : (step != null
                ? 'Next: ${step.instruction}'
                : route.destinationAddress));

    return _HudShell(
      key: const Key('navigation_hud_card'),
      borderColor: accentColor.withValues(alpha: 0.55),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.65),
                  ),
                ),
                child: Icon(
                  isArrived
                      ? Icons.flag_rounded
                      : maneuverIcon(step?.maneuver ?? 'STRAIGHT'),
                  color: accentColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      primaryInstruction,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      secondaryLine,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('nav_hud_close_button'),
                tooltip: 'Close navigation',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                onPressed: controller.stopNavigation,
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Telemetry bar: ETA + Remaining Distance + Source/Fallback pill
          Row(
            children: <Widget>[
              _TelemetryBadge(
                icon: Icons.schedule_rounded,
                label: isArrived
                    ? 'Arrived'
                    : formatDuration(navState.remainingDurationSeconds),
                color: accentColor,
              ),
              const SizedBox(width: 8),
              _TelemetryBadge(
                icon: Icons.route_rounded,
                label: isArrived
                    ? '0 ft'
                    : formatDistance(navState.remainingDistanceMeters),
                color: AppTheme.textPrimary,
              ),
              if (route.isFallbackEstimate) ...<Widget>[
                const SizedBox(width: 8),
                const _TelemetryBadge(
                  icon: Icons.explore_outlined,
                  label: 'Direct ETA',
                  color: AppTheme.accentAmber,
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),

          // Action row: Start/End Nav + optional Next Step + Open in Google Maps
          Row(
            children: <Widget>[
              if (!isNavigating && !isArrived)
                Expanded(
                  child: ElevatedButton.icon(
                    key: const Key('nav_hud_start_button'),
                    onPressed: controller.startNavigation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentEmerald,
                      foregroundColor: const Color(0xFF06131F),
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.navigation_rounded, size: 16),
                    label: const Text(
                      'Start Nav',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                )
              else if (isNavigating) ...<Widget>[
                Expanded(
                  child: ElevatedButton.icon(
                    key: const Key('nav_hud_stop_button'),
                    onPressed: controller.stopNavigation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentCrimson,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.stop_circle_outlined, size: 16),
                    label: const Text(
                      'End Nav',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                OutlinedButton(
                  key: const Key('nav_hud_next_step_button'),
                  onPressed: controller.advanceStep,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.accentCyan,
                    side: BorderSide(
                      color: AppTheme.accentCyan.withValues(alpha: 0.45),
                    ),
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Next',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ] else
                Expanded(
                  child: ElevatedButton.icon(
                    key: const Key('nav_hud_done_button'),
                    onPressed: controller.stopNavigation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentEmerald,
                      foregroundColor: const Color(0xFF06131F),
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: const Text(
                      'Done',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                key: const Key('nav_hud_external_maps_button'),
                onPressed: () => unawaited(_openInGoogleMaps(context, route)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.textPrimary,
                  side: const BorderSide(color: AppTheme.borderSubtle),
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(
                  Icons.open_in_new_rounded,
                  size: 15,
                  color: AppTheme.accentCyan,
                ),
                label: const Text(
                  'Google Maps',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HudShell extends StatelessWidget {
  const _HudShell({
    super.key,
    required this.borderColor,
    required this.child,
  });

  final Color borderColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.fromLTRB(13, 11, 12, 11),
              decoration: BoxDecoration(
                color: const Color(0xEB0B1220),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderColor, width: 1.2),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.52),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _TelemetryBadge extends StatelessWidget {
  const _TelemetryBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
