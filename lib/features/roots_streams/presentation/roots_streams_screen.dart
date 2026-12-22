import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../geo_radio/presentation/widgets/persistent_mini_player.dart';
import '../domain/roots_models.dart';
import 'roots_controller.dart';
import 'widgets/roots_ego_graph_views.dart';
import 'widgets/roots_sheets.dart';
import 'widgets/roots_theme_tokens.dart';

/// Interactive Hip-Hop Legends & Cross-Genre Lineage — the HipHop Family Tree.
///
/// Adapts smoothly between a Mobile 1-Hop Ego-Graph (< 900px) and a Web/Wide
/// 3-Column Interactive Ego-Graph (>= 900px) while keeping 30s Apple iTunes
/// previews strictly isolated from Indie Geo-Radio playback.
class RootsStreamsScreen extends ConsumerStatefulWidget {
  const RootsStreamsScreen({
    super.key,
    this.initialArtistMbid,
    this.initialCitySlug,
    this.onViewCityOnMap,
    this.onClaimLineage,
    this.onOpenMemorial,
  });

  final String? initialArtistMbid;
  final String? initialCitySlug;
  final void Function(
    String citySlug,
    String cityName,
    String stateCode,
    double lat,
    double lng,
  )?
  onViewCityOnMap;
  final void Function(
    String mentorMbid,
    String mentorName,
    String cityName,
    String stateCode,
  )?
  onClaimLineage;
  final void Function(String memorialId)? onOpenMemorial;

  @override
  ConsumerState<RootsStreamsScreen> createState() => _RootsStreamsScreenState();
}

class _RootsStreamsScreenState extends ConsumerState<RootsStreamsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _showSearchResults = false;

  @override
  void initState() {
    super.initState();
    unawaited(
      Future<void>.microtask(() async {
        if (!mounted) return;
        await ref.read(rootsControllerProvider.notifier).initialize(
              initialArtistMbid: widget.initialArtistMbid,
              initialCitySlug: widget.initialCitySlug,
            );
      }),
    );
  }

  @override
  void didUpdateWidget(covariant RootsStreamsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialArtistMbid != widget.initialArtistMbid ||
        oldWidget.initialCitySlug != widget.initialCitySlug) {
      unawaited(
        Future<void>.microtask(() async {
          if (!mounted) return;
          await ref.read(rootsControllerProvider.notifier).initialize(
                initialArtistMbid: widget.initialArtistMbid,
                initialCitySlug: widget.initialCitySlug,
              );
        }),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _handleInspectEvidence(
    RootsArtist centerArtist,
    EgoNeighbor neighbor,
  ) async {
    final evidence = await ref
        .read(rootsControllerProvider.notifier)
        .loadEdgeEvidence(neighbor);
    if (!mounted) return;
    await showEdgeEvidenceSheet(
      context,
      centerArtist: centerArtist,
      neighbor: neighbor,
      evidence: evidence,
      onRecenterOnNeighbor: () {
        unawaited(
          ref
              .read(rootsControllerProvider.notifier)
              .focusArtistByMbid(neighbor.mbid),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(rootsControllerProvider);
    final controller = ref.read(rootsControllerProvider.notifier);
    final trails = ref.read(rootsRepositoryProvider).getMuseumTrails();
    final artist = state.focusedArtist;

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: const Text(
          'HipHop Maps • HipHop Family Tree',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        actions: <Widget>[
          TextButton.icon(
            key: const ValueKey<String>('roots-wristband-button'),
            onPressed: () => unawaited(showBookmarksSheet(context)),
            icon: Icon(
              state.bookmarks.isEmpty
                  ? Icons.bookmark_border
                  : Icons.bookmark,
              color: AppTheme.accentAmber,
              size: 18,
            ),
            label: Text(
              'Bookmarks (${state.bookmarks.length})',
              style: const TextStyle(
                color: AppTheme.accentAmber,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          IconButton(
            key: const ValueKey<String>('roots-music-credits-button'),
            tooltip: 'Music Data Credits',
            onPressed: () => unawaited(showMusicDataCreditsDialog(context)),
            icon: const Icon(Icons.info_outline_rounded),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _ArtistSearchBar(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  onChanged: (String query) {
                    setState(() => _showSearchResults = query.trim().isNotEmpty);
                    unawaited(controller.updateSearchQuery(query));
                  },
                  onClear: () {
                    _searchController.clear();
                    setState(() => _showSearchResults = false);
                    unawaited(controller.updateSearchQuery(''));
                  },
                ),
                if (_showSearchResults)
                  _SearchAutocompleteDropdown(
                    results: state.searchResults,
                    onSelectArtist: (RootsArtist selected) {
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                      setState(() => _showSearchResults = false);
                      unawaited(
                        controller.focusArtist(
                          selected,
                          appendToBreadcrumb: true,
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 10),
                _MuseumTrailsStrip(
                  trails: trails,
                  activeTrailId: state.activeTrailId,
                  onSelectTrail: (MuseumTrail trail) =>
                      unawaited(controller.selectMuseumTrail(trail)),
                ),
                const SizedBox(height: 8),
                _PinnedBreadcrumbBar(
                  breadcrumbs: state.breadcrumbs,
                  activeIndex: state.activeBreadcrumbIndex,
                  onSelectBreadcrumb: (int index) =>
                      unawaited(controller.selectBreadcrumbAt(index)),
                  onSaveTrail: () async {
                    await controller.saveCurrentBreadcrumbTrail();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Trail added to your Bookmarks!'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: artist == null
                ? const Center(child: CircularProgressIndicator())
                : LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints constraints) {
                      final isWide = constraints.maxWidth >= 900;
                      final callbacks = RootsEgoCallbacks(
                        onSelectNeighbor: (EgoNeighbor neighbor) => unawaited(
                          controller.focusArtistByMbid(neighbor.mbid),
                        ),
                        onInspectEvidence: (EgoNeighbor neighbor) => unawaited(
                          _handleInspectEvidence(artist, neighbor),
                        ),
                        onViewCityOnMap: widget.onViewCityOnMap,
                        onClaimLineage: widget.onClaimLineage,
                        onOpenMemorial: widget.onOpenMemorial,
                      );

                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                        child: isWide
                            ? WideEgoGraphView(
                                artist: artist,
                                callbacks: callbacks,
                              )
                            : MobileEgoGraphView(
                                artist: artist,
                                callbacks: callbacks,
                              ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: const PersistentMiniPlayer(hideWhenIdle: true),
    );
  }
}

class _ArtistSearchBar extends StatelessWidget {
  const _ArtistSearchBar({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const ValueKey<String>('roots-search-input'),
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: 'Search 139 legends, pioneers, cities, or genres…',
        prefixIcon: const Icon(Icons.search_rounded, size: 20),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(
                tooltip: 'Clear search',
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded, size: 18),
              )
            : null,
      ),
    );
  }
}

class _SearchAutocompleteDropdown extends StatelessWidget {
  const _SearchAutocompleteDropdown({
    required this.results,
    required this.onSelectArtist,
  });

  final List<RootsArtist> results;
  final ValueChanged<RootsArtist> onSelectArtist;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('roots-search-results'),
      margin: const EdgeInsets.only(top: 6),
      constraints: const BoxConstraints(maxHeight: 230),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.accentCyan.withValues(alpha: 0.45)),
      ),
      child: results.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'No matching artists found in catalog.',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.5),
              ),
            )
          : ListView.separated(
              shrinkWrap: true,
              itemCount: results.length.clamp(0, 12),
              separatorBuilder: (_, _) =>
                  const Divider(height: 1, color: AppTheme.borderSubtle),
              itemBuilder: (BuildContext context, int index) {
                final a = results[index];
                return ListTile(
                  key: ValueKey<String>('roots-search-hit-${a.mbid}'),
                  dense: true,
                  leading: ArtistPortraitAvatar(
                    name: a.name,
                    imageUrl: a.imageUrl,
                    fallbackImageUrl: ArtistPortraitAvatar.firstArtworkUrl(
                      <Iterable<PreviewTrack>>[a.topTracks],
                    ),
                    radius: 17,
                    borderColor: a.isHipHopLegend
                        ? AppTheme.accentCyan
                        : AppTheme.accentAmber,
                  ),
                  title: Text(
                    a.name,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: Text(
                    '${a.originDisplay} · ${a.eraLabel}',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
                  onTap: () => onSelectArtist(a),
                );
              },
            ),
    );
  }
}

class _MuseumTrailsStrip extends StatelessWidget {
  const _MuseumTrailsStrip({
    required this.trails,
    required this.activeTrailId,
    required this.onSelectTrail,
  });

  final List<MuseumTrail> trails;
  final String? activeTrailId;
  final ValueChanged<MuseumTrail> onSelectTrail;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: SingleChildScrollView(
        key: const ValueKey<String>('museum-trails-strip'),
        scrollDirection: Axis.horizontal,
        child: Row(
          children: <Widget>[
            for (var index = 0; index < trails.length; index++) ...<Widget>[
              if (index > 0) const SizedBox(width: 8),
              Builder(
                builder: (BuildContext context) {
                  final trail = trails[index];
                  final selected = trail.id == activeTrailId;
                  final accent = RootsEdgeVisual.colorFromHex(trail.accentHex);

                  return ChoiceChip(
                    key: ValueKey<String>('museum-trail-${trail.id}'),
                    avatar: Icon(Icons.route_rounded, size: 15, color: accent),
                    label: Text(
                      trail.title,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight:
                            selected ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                    selected: selected,
                    selectedColor: accent.withValues(alpha: 0.22),
                    side: BorderSide(
                      color: selected ? accent : AppTheme.borderSubtle,
                    ),
                    onSelected: (_) => onSelectTrail(trail),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PinnedBreadcrumbBar extends StatelessWidget {
  const _PinnedBreadcrumbBar({
    required this.breadcrumbs,
    required this.activeIndex,
    required this.onSelectBreadcrumb,
    required this.onSaveTrail,
  });

  final List<RootsArtist> breadcrumbs;
  final int activeIndex;
  final ValueChanged<int> onSelectBreadcrumb;
  final VoidCallback onSaveTrail;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('roots-breadcrumb-bar'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  for (var i = 0; i < breadcrumbs.length; i++) ...<Widget>[
                    if (i > 0)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          '→',
                          style: TextStyle(
                            color: AppTheme.accentAmber,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    InkWell(
                      key: ValueKey<String>(
                        'breadcrumb-item-${breadcrumbs[i].mbid}',
                      ),
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => onSelectBreadcrumb(i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: i == activeIndex
                              ? AppTheme.accentCyan.withValues(alpha: 0.2)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: i == activeIndex
                              ? Border.all(color: AppTheme.accentCyan)
                              : null,
                        ),
                        child: Text(
                          breadcrumbs[i].name,
                          style: TextStyle(
                            color: i == activeIndex
                                ? AppTheme.accentCyan
                                : AppTheme.textPrimary,
                            fontSize: 12,
                            fontWeight: i == activeIndex
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            key: const ValueKey<String>('roots-save-trail-button'),
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              backgroundColor: AppTheme.accentAmber.withValues(alpha: 0.16),
              foregroundColor: AppTheme.accentAmber,
            ),
            onPressed: breadcrumbs.isEmpty ? null : onSaveTrail,
            icon: const Icon(Icons.bookmark_add_outlined, size: 15),
            label: const Text(
              'Bookmark Trail',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
