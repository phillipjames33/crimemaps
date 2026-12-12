import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../community/domain/community_models.dart';
import '../../../community/presentation/widgets/community_thread_section.dart';
import '../../../community/presentation/widgets/live_pin_share_sheet.dart';
import '../../../map/data/google_navigation_service.dart';
import '../../../map/presentation/widgets/free_navigation_choice_sheet.dart';
import '../../../map/presentation/widgets/free_street_view_location_card.dart';
import '../../../map/presentation/widgets/street_view_3d_screen.dart';
import '../../../monetization/presentation/ad_service.dart';
import '../../../monetization/presentation/monetization_controller.dart';
import '../../../monetization/presentation/paywall_screen.dart';
import '../../../monetization/presentation/rewarded_3d_choice_sheet.dart';
import '../../domain/incident_model.dart';
import '../saved_incidents_controller.dart';
import 'alleged_offender_card.dart';

/// Draggable detail sheet showing an incident's exact street context,
/// Street View static thumbnail, 3D Photorealistic inspection launcher,
/// interactive Street View external link, and optional [AllegedOffenderCard].
class IncidentDetailSheet extends ConsumerWidget {
  const IncidentDetailSheet({
    super.key,
    required this.incident,
    this.onRequestRemoval,
    this.onUpgradeToPro,
    this.onNavigate,
    this.scrollController,
    this.embeddedInFeed = false,
  });

  final Incident incident;
  final void Function(Incident incident)? onRequestRemoval;
  final VoidCallback? onUpgradeToPro;
  final void Function(Incident incident)? onNavigate;
  final ScrollController? scrollController;
  final bool embeddedInFeed;

  static Future<void> show(
    BuildContext context, {
    required Incident incident,
    void Function(Incident incident)? onRequestRemoval,
    VoidCallback? onUpgradeToPro,
    void Function(Incident incident)? onNavigate,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.42,
          maxChildSize: 0.94,
          expand: false,
          builder: (BuildContext context, ScrollController scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: AppTheme.surfaceDark,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                border: Border(
                  top: BorderSide(color: AppTheme.borderSubtle),
                ),
              ),
              child: IncidentDetailSheet(
                incident: incident,
                onRequestRemoval: onRequestRemoval,
                onUpgradeToPro: onUpgradeToPro,
                onNavigate: onNavigate,
                scrollController: scrollController,
              ),
            );
          },
        );
      },
    );
  }

  Color _categoryColor(IncidentCategory category) {
    switch (category) {
      case IncidentCategory.violent:
        return AppTheme.accentCrimson;
      case IncidentCategory.property:
        return AppTheme.accentAmber;
      case IncidentCategory.trafficDui:
        return AppTheme.accentCyan;
      case IncidentCategory.other:
        return AppTheme.accentPurple;
    }
  }

  String _categoryLabel(IncidentCategory category) {
    switch (category) {
      case IncidentCategory.violent:
        return 'Violent Offense';
      case IncidentCategory.property:
        return 'Property Crime';
      case IncidentCategory.trafficDui:
        return 'Traffic / DUI';
      case IncidentCategory.other:
        return 'Public Safety';
    }
  }

  Color _severityColor(IncidentSeverity severity) {
    switch (severity) {
      case IncidentSeverity.critical:
        return AppTheme.accentCrimson;
      case IncidentSeverity.high:
        return const Color(0xFFF97316);
      case IncidentSeverity.medium:
        return AppTheme.accentAmber;
      case IncidentSeverity.low:
        return AppTheme.accentEmerald;
    }
  }

  String _formatPlaceType(String raw) {
    return raw
        .split('_')
        .where((String part) => part.isNotEmpty)
        .map((String part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }

  void _openPaywall(BuildContext context) {
    if (onUpgradeToPro != null) {
      unawaited(Navigator.of(context).maybePop());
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

  Future<void> _handleNavigate(BuildContext context, bool isPro) async {
    if (onNavigate != null) {
      unawaited(Navigator.of(context).maybePop());
      onNavigate!(incident);
      return;
    }
    if (!isPro) {
      await FreeNavigationChoiceSheet.show(
        context,
        destinationLabel:
            incident.placeName.isNotEmpty ? incident.placeName : incident.title,
        destinationAddress: incident.address,
        destinationLat: incident.geo.latitude,
        destinationLng: incident.geo.longitude,
        onUpgradeToPro: () => _openPaywall(context),
      );
      return;
    }
    final uri = GoogleNavigationService.buildExternalGoogleMapsUri(
      destinationLat: incident.geo.latitude,
      destinationLng: incident.geo.longitude,
    );
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to launch turn-by-turn navigation.'),
        ),
      );
    }
  }

  Future<void> _openExternalStreetView(BuildContext context) async {
    final uri = FreeStreetViewLocationCard.buildExternalStreetViewUri(
      latitude: incident.geo.latitude,
      longitude: incident.geo.longitude,
    );
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to launch interactive Street View.'),
        ),
      );
    }
  }

  void _push3dScreen(BuildContext context) {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext routeContext) => StreetView3dScreen(
            latitude: incident.geo.latitude,
            longitude: incident.geo.longitude,
            label: '${incident.placeName} • ${incident.address}',
          ),
        ),
      ),
    );
  }

  void _open3dInspection(BuildContext context, bool isPro) {
    if (isPro || AdService.isSession3dUnlocked(incident.id)) {
      _push3dScreen(context);
      return;
    }

    if (AdService.canOfferRewarded3dPeek) {
      unawaited(
        Rewarded3dChoiceSheet.show(
          context,
          targetId: incident.id,
          locationLabel: incident.placeName.isNotEmpty
              ? incident.placeName
              : incident.title,
          onUpgradeToPro: () => _openPaywall(context),
          onUnlocked3d: () {
            if (!context.mounted) return;
            _push3dScreen(context);
          },
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        duration: Duration(seconds: 2),
        content: Text(
          '3D Photorealistic Flyover is included with Crime Maps Pro.',
        ),
      ),
    );
    _openPaywall(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoryColor = _categoryColor(incident.category);
    final severityColor = _severityColor(incident.severity);
    final timeFormatter = DateFormat('EEE, MMM d, yyyy • h:mm a');
    final isSaved = ref.watch(
      savedIncidentsControllerProvider.select(
        (Set<String> ids) => ids.contains(incident.id),
      ),
    );
    final isPro = ref.watch(
      monetizationControllerProvider.select(
        (asyncState) => asyncState.valueOrNull?.isPro ?? false,
      ),
    );
    final streetViewUrl = FreeStreetViewLocationCard.resolveStreetViewUrl(
      isPro: isPro,
      latitude: incident.geo.latitude,
      longitude: incident.geo.longitude,
      explicitUrl: incident.streetViewUrl,
    );

    final scrollView = SingleChildScrollView(
      controller: scrollController,
      padding: EdgeInsets.fromLTRB(
        18,
        embeddedInFeed ? 14 : 10,
        18,
        embeddedInFeed ? 84 : 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (!embeddedInFeed) ...<Widget>[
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
            const SizedBox(height: 14),
          ],

            // Category & Severity badges
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: <Widget>[
                _BadgePill(
                  label: _categoryLabel(incident.category),
                  color: categoryColor,
                  icon: Icons.shield_outlined,
                ),
                _BadgePill(
                  label: incident.severity.name.toUpperCase(),
                  color: severityColor,
                  icon: Icons.priority_high_rounded,
                ),
                _BadgePill(
                  label: '${incident.cityName}, ${incident.stateCode}',
                  color: AppTheme.textSecondary,
                  icon: Icons.location_city_rounded,
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Text(
                    incident.title,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  key: const Key('incident_bookmark_button'),
                  tooltip: isSaved ? 'Remove bookmark' : 'Save incident',
                  style: IconButton.styleFrom(
                    backgroundColor: isSaved
                        ? AppTheme.accentAmber.withValues(alpha: 0.16)
                        : AppTheme.surfaceElevated,
                    side: BorderSide(
                      color: isSaved
                          ? AppTheme.accentAmber.withValues(alpha: 0.6)
                          : AppTheme.borderSubtle,
                    ),
                  ),
                  icon: Icon(
                    isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color:
                        isSaved ? AppTheme.accentAmber : AppTheme.textSecondary,
                    size: 20,
                  ),
                  onPressed: () {
                    final nowSaved = ref
                        .read(savedIncidentsControllerProvider.notifier)
                        .toggleBookmark(incident.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        duration: const Duration(seconds: 2),
                        content: Text(
                          nowSaved
                              ? 'Incident saved to your local bookmarks.'
                              : 'Removed from saved bookmarks.',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Exact street address & place metadata
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _InfoRow(
                    icon: Icons.place_rounded,
                    label: 'Exact Address',
                    value: incident.address,
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    icon: Icons.storefront_rounded,
                    label: 'Location / Place',
                    value:
                        '${incident.placeName} (${_formatPlaceType(incident.placeType)})',
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    icon: Icons.schedule_rounded,
                    label: 'Reported',
                    value: timeFormatter.format(incident.occurredAt.toLocal()),
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    icon: Icons.local_police_outlined,
                    label: 'Source Agency',
                    value: incident.sourceAgency,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Street View Static Thumbnail (Pro-only) or Zero-COGS Free Location Card
            if (isPro)
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  height: 168,
                  width: double.infinity,
                  child: streetViewUrl != null
                      ? CachedNetworkImage(
                          key: const Key('incident_pro_street_view_image'),
                          imageUrl: streetViewUrl,
                          fit: BoxFit.cover,
                          placeholder: (BuildContext context, String url) =>
                              const _StreetViewFallbackCard(
                            isLoading: true,
                            placeName: 'Loading Street View...',
                            coordinates: '',
                          ),
                          errorWidget: (
                            BuildContext context,
                            String url,
                            Object error,
                          ) =>
                              _StreetViewFallbackCard(
                            isLoading: false,
                            placeName: incident.placeName,
                            coordinates:
                                '${incident.geo.latitude.toStringAsFixed(5)}, ${incident.geo.longitude.toStringAsFixed(5)}',
                          ),
                        )
                      : _StreetViewFallbackCard(
                          isLoading: false,
                          placeName: incident.placeName,
                          coordinates:
                              '${incident.geo.latitude.toStringAsFixed(5)}, ${incident.geo.longitude.toStringAsFixed(5)}',
                        ),
                ),
              )
            else
              FreeStreetViewLocationCard(
                key: const Key('incident_free_street_view_card'),
                placeName: incident.placeName,
                address: incident.address,
                latitude: incident.geo.latitude,
                longitude: incident.geo.longitude,
                launchButtonKey:
                    const Key('incident_free_street_view_launch_button'),
                proBadgeKey: const Key('incident_street_view_pro_badge'),
                onOpenFreeStreetView: () =>
                    unawaited(_openExternalStreetView(context)),
                onUpgradeToPro: () => _openPaywall(context),
              ),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                key: const Key('incident_navigate_button'),
                onPressed: () => unawaited(_handleNavigate(context, isPro)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentCyan,
                  foregroundColor: const Color(0xFF06131F),
                  minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.directions_rounded, size: 19),
                label: const Text(
                  'Navigate',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: ElevatedButton.icon(
                    key: const Key('incident_inspect_3d_button'),
                    onPressed: () => _open3dInspection(context, isPro),
                    icon: Icon(
                      isPro ? Icons.view_in_ar_rounded : Icons.lock_outline,
                      size: 18,
                    ),
                    label: Text(isPro ? 'Inspect in 3D' : '3D Flyover • PRO'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openExternalStreetView(context),
                    icon: const Icon(Icons.streetview_rounded, size: 18),
                    label: const Text('Street View'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.textPrimary,
                      side: const BorderSide(color: AppTheme.borderSubtle),
                      minimumSize: const Size(0, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            if (incident.allegedOffender != null) ...<Widget>[
              const SizedBox(height: 16),
              AllegedOffenderCard(
                offender: incident.allegedOffender!,
                onRequestRemoval: onRequestRemoval != null
                    ? () => onRequestRemoval!(incident)
                    : null,
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: Key('incident_share_live_pin_${incident.id}'),
                onPressed: () {
                  final offender = incident.allegedOffender;
                  final previewUrl =
                      (offender != null && !offender.redacted)
                          ? offender.bookingPhotoUrl
                          : null;
                  unawaited(
                    LivePinShareSheet.show(
                      context,
                      targetType: LivePinTargetType.incident,
                      targetId: incident.id,
                      title: incident.title,
                      subtitle:
                          '${incident.address} • ${incident.cityName}, ${incident.stateCode}',
                      cityKey: incident.citySlug,
                      lat: incident.geo.latitude,
                      lng: incident.geo.longitude,
                      previewImageUrl: previewUrl,
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.textPrimary,
                  side: BorderSide(
                    color: AppTheme.accentCrimson.withValues(alpha: 0.65),
                  ),
                  minimumSize: const Size(0, 46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(
                  Icons.sensors_rounded,
                  size: 18,
                  color: AppTheme.accentCrimson,
                ),
                label: const Text(
                  'Share Live Pin',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 14),
            CommunityThreadSection(
              targetType: LivePinTargetType.incident,
              targetId: incident.id,
              title: 'Live Incident Thread',
              emptyHint:
                  'Share neighborhood updates or safety context — updates live.',
            ),
          ],
        ),
      );

    if (embeddedInFeed) return scrollView;
    return SafeArea(top: false, child: scrollView);
  }
}

class _BadgePill extends StatelessWidget {
  const _BadgePill({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 16, color: AppTheme.accentCyan),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StreetViewFallbackCard extends StatelessWidget {
  const _StreetViewFallbackCard({
    required this.isLoading,
    required this.placeName,
    required this.coordinates,
  });

  final bool isLoading;
  final String placeName;
  final String coordinates;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF132238),
            Color(0xFF0E1726),
          ],
        ),
        border: Border.all(color: AppTheme.borderSubtle),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (isLoading)
            const CircularProgressIndicator(strokeWidth: 2)
          else
            const Icon(
              Icons.streetview_rounded,
              size: 36,
              color: AppTheme.accentCyan,
            ),
          const SizedBox(height: 8),
          Text(
            placeName,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            coordinates.isNotEmpty
                ? 'Street View Preview • $coordinates'
                : 'Configure GOOGLE_MAPS_API_KEY for Street View imagery',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}
