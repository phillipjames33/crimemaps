import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/routing/crime_maps_nav_drawer.dart';
import '../../../core/theme/app_theme.dart';
import '../../community/domain/community_models.dart';
import '../../community/presentation/widgets/community_thread_section.dart';
import '../../community/presentation/widgets/follow_creator_button.dart';
import '../../community/presentation/widgets/live_pin_share_sheet.dart';
import '../../map/presentation/map_controller.dart';
import '../../monetization/presentation/ad_service.dart';
import '../domain/track_model.dart';
import 'geo_radio_controller.dart';

/// Indie Stream/Podcast discovery screen.
///
/// Prioritizes boosted ZIP tracks first, then tracks matching the active city,
/// followed by other cities sorted by play count. Supports both indie music
/// streams and independent podcasts via the `All | Music | Podcasts` filter.
/// Every card exposes a visible one-click "Report Copyright Infringement
/// (DMCA)" action for DMCA Safe Harbor compliance.
class GeoRadioScreen extends ConsumerWidget {
  const GeoRadioScreen({
    super.key,
    this.onReportDmca,
    this.onOpenCreatorPortal,
  });

  final void Function(IndieTrack track)? onReportDmca;
  final VoidCallback? onOpenCreatorPortal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(
      geoRadioControllerProvider.select((s) => s.queue),
    );
    final activeCitySlug = ref.watch(
      geoRadioControllerProvider.select((s) => s.activeCitySlug),
    );
    final activeGenre = ref.watch(
      geoRadioControllerProvider.select((s) => s.genre),
    );
    final contentFilter = ref.watch(
      geoRadioControllerProvider.select((s) => s.contentFilter),
    );
    final currentTrackId = ref.watch(
      geoRadioControllerProvider.select((s) => s.currentTrack?.id),
    );
    final isPlaying = ref.watch(
      geoRadioControllerProvider.select((s) => s.isPlaying),
    );
    final likedIds = ref.watch(
      geoRadioControllerProvider.select((s) => s.likedTrackIds),
    );
    final controller = ref.read(geoRadioControllerProvider.notifier);

    return Scaffold(
      drawer: const CrimeMapsNavDrawer(),
      appBar: AppBar(
        title: const Text('Indie Stream/Podcast'),
        actions: <Widget>[
          if (onOpenCreatorPortal != null)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: TextButton.icon(
                key: const Key('geo_radio_open_creator_btn'),
                onPressed: onOpenCreatorPortal,
                style: TextButton.styleFrom(
                  backgroundColor: AppTheme.accentPurple.withValues(alpha: 0.18),
                  foregroundColor: AppTheme.accentPurple,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: AppTheme.accentPurple.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                icon: const Icon(Icons.cloud_upload_rounded, size: 15),
                label: const Text(
                  'Upload',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          IconButton(
            tooltip: 'Refresh Indie Stream/Podcast queue',
            onPressed: () => unawaited(controller.refreshQueue()),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: <Widget>[
                    _StreamHeaderCard(
                      onOpenCreatorPortal: onOpenCreatorPortal,
                    ),
                    const SizedBox(height: 12),
                    _ContentTypeFilterBar(
                      activeFilter: contentFilter,
                      onSelectFilter: (filter) =>
                          unawaited(controller.setContentFilter(filter)),
                    ),
                    const SizedBox(height: 10),
                    _CitySelectorBar(
                      activeCitySlug: activeCitySlug,
                      onSelectCity: (city) =>
                          unawaited(controller.setCity(city)),
                    ),
                    const SizedBox(height: 10),
                    _GenreSelectorBar(
                      activeGenre: activeGenre,
                      genres: genresForContentFilter(contentFilter),
                      onSelectGenre: (genre) =>
                          unawaited(controller.setGenre(genre)),
                    ),
                    const SizedBox(height: 16),
                    if (queue.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text(
                            'No active indie streams or podcasts match the selected filters.',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ),
                      )
                    else
                      for (final track in queue)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _IndieTrackCard(
                            track: track,
                            isCurrent: currentTrackId == track.id,
                            isPlaying: currentTrackId == track.id && isPlaying,
                            isLiked: likedIds.contains(track.id),
                            onPlayOrToggle: () {
                              if (currentTrackId == track.id) {
                                unawaited(controller.togglePlayPause());
                              } else {
                                unawaited(controller.playTrack(track));
                              }
                            },
                            onToggleLike: () =>
                                unawaited(controller.toggleLike(track.id)),
                            onOpenArtistProfile: () =>
                                _showArtistProfileModal(context, track),
                            onOpenComments: () =>
                                _showTrackCommentsModal(context, track),
                            onShareLivePin: () =>
                                _showShareTrackLivePin(context, track),
                            onReportDmca: () {
                              final callback = onReportDmca;
                              if (callback != null) {
                                callback(track);
                              } else {
                                unawaited(controller.flagTrackDmca(track.id));
                              }
                            },
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
          const SafeArea(
            top: false,
            child: FreeTierAdBanner(),
          ),
        ],
      ),
    );
  }

  void _showArtistProfileModal(BuildContext context, IndieTrack track) {
    final bool isPodcast = isPodcastGenre(track.genre);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppTheme.accentPurple.withValues(
                      alpha: 0.2,
                    ),
                    child: Icon(
                      isPodcast
                          ? Icons.podcasts_rounded
                          : Icons.person_pin_circle_rounded,
                      color: AppTheme.accentPurple,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          track.artistName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          '${track.cityName}, ${track.stateCode} • '
                          'ZIP ${track.zipCode} • ${track.genre}',
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Row(
                      children: <Widget>[
                        Icon(
                          Icons.verified_user_outlined,
                          color: AppTheme.accentEmerald,
                          size: 18,
                        ),
                        SizedBox(width: 6),
                        Text(
                          '100% Independent Master & Publishing Warranty',
                          style: TextStyle(
                            color: AppTheme.accentEmerald,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Signed by ${track.rightsWarranty.signedName} '
                      '(Attestation ${track.rightsWarranty.version})',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      '${isPodcast ? 'Featured Episode' : 'Featured Track'}: ${track.title}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${track.playCount} plays • ${track.likeCount} likes',
                    style: const TextStyle(
                      color: AppTheme.accentCyan,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              FollowCreatorButton(
                artistId: track.artistId,
                artistName: track.artistName,
              ),
            ],
          ),
        );
      },
    );
  }

  void _showTrackCommentsModal(BuildContext context, IndieTrack track) {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppTheme.surfaceDark,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (BuildContext sheetContext) {
          return DraggableScrollableSheet(
            initialChildSize: 0.65,
            minChildSize: 0.4,
            maxChildSize: 0.9,
            expand: false,
            builder: (BuildContext context, ScrollController scrollController) {
              return SafeArea(
                top: false,
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: EdgeInsets.fromLTRB(
                    16,
                    12,
                    16,
                    MediaQuery.of(context).viewInsets.bottom + 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppTheme.borderSubtle,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        track.title,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${track.artistName} • ${track.cityName}, ${track.stateCode}',
                        style: const TextStyle(
                          color: AppTheme.accentCyan,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      CommunityThreadSection(
                        targetType: LivePinTargetType.track,
                        targetId: track.id,
                        title: 'Live Creator Comments',
                        emptyHint:
                            'Be the first to comment on ${track.title}!',
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showShareTrackLivePin(BuildContext context, IndieTrack track) {
    final preset = MapController.matchCityPreset(track.citySlug) ??
        MapController.matchCityPreset(track.cityName) ??
        MapController.cityPresets.first;
    unawaited(
      LivePinShareSheet.show(
        context,
        targetType: LivePinTargetType.track,
        targetId: track.id,
        title: track.title,
        subtitle:
            '${track.artistName} • ${track.genre} • ${track.cityName}, ${track.stateCode}',
        cityKey: track.citySlug,
        lat: preset.latitude,
        lng: preset.longitude,
        previewImageUrl:
            track.coverArtUrl.trim().isNotEmpty ? track.coverArtUrl : null,
      ),
    );
  }
}

class _StreamHeaderCard extends StatelessWidget {
  const _StreamHeaderCard({this.onOpenCreatorPortal});

  final VoidCallback? onOpenCreatorPortal;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            AppTheme.accentPurple.withValues(alpha: 0.16),
            AppTheme.surfaceDark,
            AppTheme.accentCyan.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppTheme.accentPurple.withValues(alpha: 0.35),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Row(
              children: <Widget>[
                Icon(Icons.podcasts_rounded, color: AppTheme.accentPurple),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Hyper-Local Indie Stream & Podcasts',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Streaming 100% creator-owned independent music and local '
              'podcasts prioritized by your current ZIP code and city. Every '
              'upload includes a signed 100% ownership warranty and instant '
              'DMCA Safe Harbor reporting.',
              style: TextStyle(color: AppTheme.textSecondary, height: 1.35),
            ),
            if (onOpenCreatorPortal != null) ...<Widget>[
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: onOpenCreatorPortal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentPurple,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                ),
                icon: const Icon(Icons.cloud_upload_rounded, size: 17),
                label: const Text('Submit Music or Podcast (Creator Portal)'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ContentTypeFilterBar extends StatelessWidget {
  const _ContentTypeFilterBar({
    required this.activeFilter,
    required this.onSelectFilter,
  });

  final StreamContentFilter activeFilter;
  final void Function(StreamContentFilter filter) onSelectFilter;

  @override
  Widget build(BuildContext context) {
    return Row(
      key: const Key('stream_content_filter_bar'),
      children: <Widget>[
        ChoiceChip(
          key: const ValueKey<String>('stream-filter-all'),
          avatar: const Icon(Icons.graphic_eq_rounded, size: 16),
          label: const Text('All'),
          selected: activeFilter == StreamContentFilter.all,
          onSelected: (_) => onSelectFilter(StreamContentFilter.all),
        ),
        const SizedBox(width: 8),
        ChoiceChip(
          key: const ValueKey<String>('stream-filter-music'),
          avatar: const Icon(Icons.music_note_rounded, size: 16),
          label: const Text('Music'),
          selected: activeFilter == StreamContentFilter.music,
          onSelected: (_) => onSelectFilter(StreamContentFilter.music),
        ),
        const SizedBox(width: 8),
        ChoiceChip(
          key: const ValueKey<String>('stream-filter-podcasts'),
          avatar: const Icon(Icons.podcasts_rounded, size: 16),
          label: const Text('Podcasts'),
          selected: activeFilter == StreamContentFilter.podcasts,
          onSelected: (_) => onSelectFilter(StreamContentFilter.podcasts),
        ),
      ],
    );
  }
}

class _CitySelectorBar extends StatelessWidget {
  const _CitySelectorBar({
    required this.activeCitySlug,
    required this.onSelectCity,
  });

  final String? activeCitySlug;
  final void Function(GeoRadioCity city) onSelectCity;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (final city in GeoRadioCity.options)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                key: ValueKey<String>('city-pill-${city.slug ?? 'all'}'),
                label: Text(city.label),
                selected: activeCitySlug == city.slug,
                onSelected: (_) => onSelectCity(city),
              ),
            ),
        ],
      ),
    );
  }
}

class _GenreSelectorBar extends StatelessWidget {
  const _GenreSelectorBar({
    required this.activeGenre,
    required this.genres,
    required this.onSelectGenre,
  });

  final String? activeGenre;
  final List<String> genres;
  final void Function(String? genre) onSelectGenre;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: const Text('All Categories'),
              selected: activeGenre == null,
              onSelected: (_) => onSelectGenre(null),
            ),
          ),
          for (final genre in genres)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(genre),
                selected: activeGenre == genre,
                onSelected: (_) =>
                    onSelectGenre(activeGenre == genre ? null : genre),
              ),
            ),
        ],
      ),
    );
  }
}

class _IndieTrackCard extends StatelessWidget {
  const _IndieTrackCard({
    required this.track,
    required this.isCurrent,
    required this.isPlaying,
    required this.isLiked,
    required this.onPlayOrToggle,
    required this.onToggleLike,
    required this.onOpenArtistProfile,
    required this.onOpenComments,
    required this.onShareLivePin,
    required this.onReportDmca,
  });

  final IndieTrack track;
  final bool isCurrent;
  final bool isPlaying;
  final bool isLiked;
  final VoidCallback onPlayOrToggle;
  final VoidCallback onToggleLike;
  final VoidCallback onOpenArtistProfile;
  final VoidCallback onOpenComments;
  final VoidCallback onShareLivePin;
  final VoidCallback onReportDmca;

  static String _formatDuration(int durationSec) {
    final minutes = durationSec ~/ 60;
    final seconds = (durationSec % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final boosted = isTrackBoosted(track);
    final isPodcast = isPodcastGenre(track.genre);

    return Card(
      key: ValueKey<String>('track-card-${track.id}'),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isCurrent ? AppTheme.accentCyan : AppTheme.borderSubtle,
          width: isCurrent ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (boosted || isPodcast)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: <Widget>[
                    if (boosted)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.accentAmber.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.accentAmber),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.rocket_launch_rounded,
                              size: 14,
                              color: AppTheme.accentAmber,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'BOOSTED • ZIP ${track.boostTargetZip ?? track.zipCode}',
                              style: const TextStyle(
                                color: AppTheme.accentAmber,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (isPodcast)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.accentPurple.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppTheme.accentPurple.withValues(alpha: 0.6),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.podcasts_rounded,
                              size: 13,
                              color: AppTheme.accentPurple,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'PODCAST',
                              style: TextStyle(
                                color: AppTheme.accentPurple,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            Row(
              children: <Widget>[
                if (track.coverArtUrl.trim().isNotEmpty) ...<Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: CachedNetworkImage(
                      imageUrl: track.coverArtUrl,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorWidget: (context, url, error) => Container(
                        width: 48,
                        height: 48,
                        color: AppTheme.surfaceElevated,
                        child: Icon(
                          isPodcast
                              ? Icons.podcasts_rounded
                              : Icons.music_note_rounded,
                          color: AppTheme.accentPurple,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                IconButton(
                  key: ValueKey<String>('play-track-${track.id}'),
                  onPressed: onPlayOrToggle,
                  icon: Icon(
                    isPlaying
                        ? Icons.pause_circle_filled_rounded
                        : Icons.play_circle_fill_rounded,
                    color: AppTheme.accentCyan,
                    size: 38,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        track.title,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      InkWell(
                        onTap: onOpenArtistProfile,
                        child: Text(
                          '${track.artistName} • ${track.cityName}, '
                          '${track.stateCode} (${track.zipCode})',
                          style: const TextStyle(
                            color: AppTheme.accentCyan,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${track.genre} • '
                        '${_formatDuration(track.durationSec)} • '
                        '${track.playCount} plays',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: <Widget>[
                    IconButton(
                      key: ValueKey<String>('like-track-${track.id}'),
                      tooltip: 'Like stream',
                      onPressed: onToggleLike,
                      icon: Icon(
                        isLiked
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isLiked
                            ? AppTheme.accentCrimson
                            : AppTheme.textSecondary,
                      ),
                    ),
                    Text(
                      '${track.likeCount}',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 16),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                FollowCreatorButton(
                  artistId: track.artistId,
                  artistName: track.artistName,
                  compact: true,
                ),
                TextButton.icon(
                  key: ValueKey<String>('comments-track-${track.id}'),
                  onPressed: onOpenComments,
                  icon: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 16,
                    color: AppTheme.accentCyan,
                  ),
                  label: const Text('Comments'),
                ),
                TextButton.icon(
                  key: ValueKey<String>('share-live-pin-track-${track.id}'),
                  onPressed: onShareLivePin,
                  icon: const Icon(
                    Icons.sensors_rounded,
                    size: 16,
                    color: AppTheme.accentCrimson,
                  ),
                  label: const Text('Share Live Pin'),
                ),
                TextButton.icon(
                  onPressed: onOpenArtistProfile,
                  icon: const Icon(Icons.person_outline_rounded, size: 16),
                  label: Text(isPodcast ? 'Host Profile' : 'Artist Profile'),
                ),
                TextButton.icon(
                  key: ValueKey<String>('dmca-track-${track.id}'),
                  onPressed: onReportDmca,
                  icon: const Icon(
                    Icons.gavel_rounded,
                    size: 16,
                    color: AppTheme.accentAmber,
                  ),
                  label: const Text(
                    'Report Copyright Infringement (DMCA)',
                    style: TextStyle(
                      color: AppTheme.accentAmber,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
