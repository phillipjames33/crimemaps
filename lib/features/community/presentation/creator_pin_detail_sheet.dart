import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../compliance/presentation/dmca_report_dialog.dart';
import '../../geo_radio/domain/track_model.dart';
import '../../geo_radio/presentation/geo_radio_controller.dart';
import '../../map/presentation/widgets/street_view_3d_screen.dart';
import '../../monetization/presentation/monetization_controller.dart';
import '../../monetization/presentation/paywall_screen.dart';
import '../domain/community_models.dart';
import 'widgets/community_thread_section.dart';
import 'widgets/follow_creator_button.dart';
import 'widgets/live_pin_share_sheet.dart';

/// Glowing dark car-nav detail sheet displayed when tapping a bouncing
/// Creator Pin on the live map or inspecting a creator upload.
///
/// Includes instant playback via [geoRadioControllerProvider],
/// [FollowCreatorButton], Pro-gated 3D Creator Stage / 3D Flyover,
/// [LivePinShareSheet] launcher, DMCA Safe Harbor reporting, and an embedded
/// realtime [CommunityThreadSection].
class CreatorPinDetailSheet extends ConsumerWidget {
  const CreatorPinDetailSheet({
    super.key,
    required this.track,
    required this.lat,
    required this.lng,
    this.scrollController,
    this.embeddedInFeed = false,
  });

  final IndieTrack track;
  final double lat;
  final double lng;
  final ScrollController? scrollController;
  final bool embeddedInFeed;

  static Future<void> show(
    BuildContext context, {
    required IndieTrack track,
    required double lat,
    required double lng,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.76,
          minChildSize: 0.45,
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
              child: CreatorPinDetailSheet(
                track: track,
                lat: lat,
                lng: lng,
                scrollController: scrollController,
              ),
            );
          },
        );
      },
    );
  }

  void _open3dOrPaywall(BuildContext context, bool isPro) {
    if (!isPro) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 2),
          content: Text(
            '3D Creator Stage Flyover is included with Crime Maps Pro.',
          ),
        ),
      );
      final router = GoRouter.maybeOf(context);
      if (router != null) {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
        router.go('/pro');
      } else {
        unawaited(
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (BuildContext routeContext) => const PaywallScreen(),
            ),
          ),
        );
      }
      return;
    }

    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext routeContext) => StreetView3dScreen(
            latitude: lat,
            longitude: lng,
            label: '${track.artistName} • ${track.title}',
          ),
        ),
      ),
    );
  }

  Future<void> _openDmcaDialog(BuildContext context, WidgetRef ref) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return DmcaReportDialog(
          trackId: track.id,
          trackTitle: track.title,
          onFlagged: () {
            unawaited(
              ref.read(geoRadioControllerProvider.notifier).flagDmca(track.id),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPodcast = isPodcastGenre(track.genre);
    final isCurrent = ref.watch(
      geoRadioControllerProvider.select((s) => s.currentTrack?.id == track.id),
    );
    final isPlaying = ref.watch(
      geoRadioControllerProvider.select((s) => s.isPlaying),
    );
    final isTrackPlaying = isCurrent && isPlaying;
    final isPro = ref.watch(
      monetizationControllerProvider.select(
        (asyncState) => asyncState.valueOrNull?.isPro ?? false,
      ),
    );

    final scrollView = SingleChildScrollView(
      controller: scrollController,
      padding: EdgeInsets.fromLTRB(
        18,
        embeddedInFeed ? 14 : 12,
        18,
        embeddedInFeed ? 84 : 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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

              // Glowing creator header card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[
                      AppTheme.accentPurple.withValues(alpha: 0.24),
                      AppTheme.surfaceElevated,
                      AppTheme.accentCyan.withValues(alpha: 0.14),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppTheme.accentCyan.withValues(alpha: 0.55),
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AppTheme.accentPurple.withValues(alpha: 0.22),
                      blurRadius: 18,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _CreatorCoverBadge(
                          coverArtUrl: track.coverArtUrl,
                          isPodcast: isPodcast,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: <Widget>[
                                  _HeaderPill(
                                    label: isPodcast ? 'PODCAST' : 'INDIE DROP',
                                    color: AppTheme.accentPurple,
                                    icon: isPodcast
                                        ? Icons.podcasts_rounded
                                        : Icons.graphic_eq_rounded,
                                  ),
                                  _HeaderPill(
                                    label: track.genre,
                                    color: AppTheme.accentCyan,
                                    icon: Icons.music_note_rounded,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                track.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${track.artistName} • ${track.cityName}, ${track.stateCode} (${track.zipCode})',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.accentCyan,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: ElevatedButton.icon(
                            key: Key('creator_pin_play_${track.id}'),
                            onPressed: () {
                              final controller = ref.read(
                                geoRadioControllerProvider.notifier,
                              );
                              if (isCurrent) {
                                unawaited(controller.togglePlayPause());
                              } else {
                                unawaited(controller.playTrack(track));
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.accentCyan,
                              foregroundColor: const Color(0xFF06131F),
                              minimumSize: const Size(0, 44),
                            ),
                            icon: Icon(
                              isTrackPlaying
                                  ? Icons.pause_circle_filled_rounded
                                  : Icons.play_circle_fill_rounded,
                              size: 20,
                            ),
                            label: Text(
                              isTrackPlaying ? 'Pause Stream' : 'Play Now',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        FollowCreatorButton(
                          artistId: track.artistId,
                          artistName: track.artistName,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 3D Creator Stage (Pro) + Share Live Pin actions
              Row(
                children: <Widget>[
                  Expanded(
                    child: ElevatedButton.icon(
                      key: Key('creator_pin_3d_${track.id}'),
                      onPressed: () => _open3dOrPaywall(context, isPro),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isPro
                            ? AppTheme.accentEmerald
                            : AppTheme.accentAmber,
                        foregroundColor: const Color(0xFF06131F),
                        minimumSize: const Size(0, 46),
                      ),
                      icon: Icon(
                        isPro ? Icons.view_in_ar_rounded : Icons.lock_outline,
                        size: 18,
                      ),
                      label: Text(
                        isPro ? '3D Creator Stage' : '3D Stage • PRO',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: Key('creator_pin_share_${track.id}'),
                      onPressed: () {
                        unawaited(
                          LivePinShareSheet.show(
                            context,
                            targetType: LivePinTargetType.track,
                            targetId: track.id,
                            title: track.title,
                            subtitle:
                                '${track.artistName} • ${track.genre} • ${track.cityName}, ${track.stateCode}',
                            cityKey: track.citySlug,
                            lat: lat,
                            lng: lng,
                            previewImageUrl: track.coverArtUrl.trim().isNotEmpty
                                ? track.coverArtUrl
                                : null,
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.textPrimary,
                        side: const BorderSide(color: AppTheme.borderSubtle),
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
                ],
              ),
              const SizedBox(height: 14),

              // Embedded realtime community thread for this creator upload
              CommunityThreadSection(
                targetType: LivePinTargetType.track,
                targetId: track.id,
                title: 'Live Creator Thread',
                emptyHint:
                    'Drop a comment or shout out ${track.artistName} — updates live!',
              ),
              const SizedBox(height: 8),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  key: Key('creator_pin_dmca_${track.id}'),
                  onPressed: () => unawaited(_openDmcaDialog(context, ref)),
                  icon: const Icon(
                    Icons.gavel_rounded,
                    size: 15,
                    color: AppTheme.accentAmber,
                  ),
                  label: const Text(
                    'Report Copyright Infringement (DMCA)',
                    style: TextStyle(
                      color: AppTheme.accentAmber,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );

    if (embeddedInFeed) return scrollView;
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(top: false, child: scrollView),
    );
  }
}

class _CreatorCoverBadge extends StatelessWidget {
  const _CreatorCoverBadge({
    required this.coverArtUrl,
    required this.isPodcast,
  });

  final String coverArtUrl;
  final bool isPodcast;

  @override
  Widget build(BuildContext context) {
    final trimmed = coverArtUrl.trim();
    Widget fallback() {
      return Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              AppTheme.accentPurple.withValues(alpha: 0.4),
              AppTheme.accentCyan.withValues(alpha: 0.25),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.accentCyan.withValues(alpha: 0.7),
            width: 1.5,
          ),
        ),
        child: Icon(
          isPodcast ? Icons.podcasts_rounded : Icons.music_note_rounded,
          size: 32,
          color: Colors.white,
        ),
      );
    }

    if (trimmed.isEmpty) return fallback();

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 72,
        height: 72,
        child: kIsWeb
            ? Image.network(
                trimmed,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback(),
              )
            : CachedNetworkImage(
                imageUrl: trimmed,
                fit: BoxFit.cover,
                placeholder: (_, _) => fallback(),
                errorWidget: (_, _, _) => fallback(),
              ),
      ),
    );
  }
}

class _HeaderPill extends StatelessWidget {
  const _HeaderPill({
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
