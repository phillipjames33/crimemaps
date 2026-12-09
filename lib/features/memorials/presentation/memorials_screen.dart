import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/app_env.dart';
import '../../../core/routing/crime_maps_nav_drawer.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/presentation/auth_sheet.dart';
import '../../map/presentation/widgets/street_view_3d_screen.dart';
import '../../monetization/presentation/ad_service.dart';
import '../../monetization/presentation/monetization_controller.dart';
import '../domain/memorial_model.dart';
import 'memorials_controller.dart';

/// Prominent Coast-to-Coast Hip-Hop History & Memorials feed showing verified
/// public locations, non-graphic Street View landmark imagery, dates, factual
/// documentary summaries, and one-tap navigation to the dark car-nav Map.
class MemorialsScreen extends ConsumerStatefulWidget {
  const MemorialsScreen({
    super.key,
    required this.onJumpToMap,
    required this.onUpgradeToPro,
    this.onOpenLiveMap,
  });

  final void Function(HipHopMemorial memorial) onJumpToMap;
  final VoidCallback onUpgradeToPro;
  final VoidCallback? onOpenLiveMap;

  @override
  ConsumerState<MemorialsScreen> createState() => _MemorialsScreenState();
}

class _MemorialsScreenState extends ConsumerState<MemorialsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _regionLabel(MemorialRegion? region) {
    switch (region) {
      case null:
        return 'Coast to Coast';
      case MemorialRegion.westCoast:
        return 'West Coast';
      case MemorialRegion.south:
        return 'South';
      case MemorialRegion.eastCoast:
        return 'East Coast';
      case MemorialRegion.midwest:
        return 'Midwest';
    }
  }

  Color _regionColor(MemorialRegion region) {
    switch (region) {
      case MemorialRegion.westCoast:
        return AppTheme.accentAmber;
      case MemorialRegion.south:
        return AppTheme.accentCrimson;
      case MemorialRegion.eastCoast:
        return AppTheme.accentCyan;
      case MemorialRegion.midwest:
        return AppTheme.accentPurple;
    }
  }

  Future<void> _openFreeStreetView(HipHopMemorial memorial) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/@?api=1&map_action=pano'
      '&viewpoint=${memorial.latitude},${memorial.longitude}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _open3dOrPaywall(HipHopMemorial memorial, bool isPro) {
    if (!isPro) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 2),
          content: Text(
            '3D Photorealistic Flyover is included with Crime Maps Pro.',
          ),
        ),
      );
      widget.onUpgradeToPro();
      return;
    }

    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => StreetView3dScreen(
            latitude: memorial.latitude,
            longitude: memorial.longitude,
            label: '${memorial.artistName} • ${memorial.address}',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(memorialsFilterControllerProvider);
    final memorialsAsync = ref.watch(filteredMemorialsProvider);
    final isPro = ref.watch(
      monetizationControllerProvider.select(
        (asyncState) => asyncState.valueOrNull?.isPro ?? false,
      ),
    );

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      drawer: const CrimeMapsNavDrawer(),
      appBar: AppBar(
        backgroundColor: AppTheme.bgDark,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Hip-Hop Memorials',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            Text(
              'Coast-to-Coast Documented Sites & History',
              style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
            ),
          ],
        ),
        actions: <Widget>[
          if (widget.onOpenLiveMap != null)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: TextButton.icon(
                key: const Key('memorials_open_live_map_btn'),
                onPressed: widget.onOpenLiveMap,
                style: TextButton.styleFrom(
                  backgroundColor: AppTheme.accentCyan.withValues(alpha: 0.14),
                  foregroundColor: AppTheme.accentCyan,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: AppTheme.accentCyan.withValues(alpha: 0.45),
                    ),
                  ),
                ),
                icon: const Icon(Icons.map_rounded, size: 15),
                label: const Text(
                  'Live Map',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          const AccountActionChip(),
        ],
      ),
      body: Column(
        children: <Widget>[
          // Search & Coast-to-Coast Region Filters (centered on desktop Web)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
            decoration: const BoxDecoration(
              color: AppTheme.surfaceDark,
              border: Border(
                bottom: BorderSide(color: AppTheme.borderSubtle),
              ),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: Column(
                  children: <Widget>[
                SizedBox(
                  height: 40,
                  child: TextField(
                    key: const Key('memorials_search_field'),
                    controller: _searchController,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 13.5,
                    ),
                    onChanged: ref
                        .read(memorialsFilterControllerProvider.notifier)
                        .setSearchQuery,
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      hintText: 'Search artist, city, or street address...',
                      hintStyle: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12.5,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: AppTheme.accentAmber,
                      ),
                      suffixIcon: filter.searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 17,
                                color: AppTheme.textSecondary,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                ref
                                    .read(
                                      memorialsFilterControllerProvider
                                          .notifier,
                                    )
                                    .setSearchQuery('');
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 30,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: <MemorialRegion?>[
                      null,
                      MemorialRegion.westCoast,
                      MemorialRegion.south,
                      MemorialRegion.eastCoast,
                      MemorialRegion.midwest,
                    ].map((MemorialRegion? region) {
                      final selected = filter.selectedRegion == region;
                      final accent = region == null
                          ? AppTheme.accentCyan
                          : _regionColor(region);
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InkWell(
                          key: Key('memorial_region_${region?.name ?? 'all'}'),
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => ref
                              .read(memorialsFilterControllerProvider.notifier)
                              .selectRegion(region),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? accent.withValues(alpha: 0.22)
                                  : AppTheme.surfaceElevated,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected
                                    ? accent
                                    : AppTheme.borderSubtle,
                              ),
                            ),
                            child: Text(
                              _regionLabel(region),
                              style: TextStyle(
                                color: selected
                                    ? accent
                                    : AppTheme.textSecondary,
                                fontSize: 11.5,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                  ],
                ),
              ),
            ),
          ),

          // Memorials Responsive Editorial Feed (1 col phone, 2 col tablet, 3 col web)
          Expanded(
            child: memorialsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (Object err, StackTrace st) => Center(
                child: Text(
                  'Unable to load memorials: $err',
                  style: const TextStyle(color: AppTheme.accentCrimson),
                ),
              ),
              data: (List<HipHopMemorial> items) {
                if (items.isEmpty) {
                  return const Center(
                    child: Text(
                      'No documented memorials match your search.',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  );
                }

                return LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final int columns = constraints.maxWidth >= 1120
                        ? 3
                        : constraints.maxWidth >= 760
                            ? 2
                            : 1;

                    if (columns == 1) {
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                        itemCount: items.length,
                        separatorBuilder: (BuildContext context, int index) =>
                            const SizedBox(height: 14),
                        itemBuilder: (BuildContext context, int index) {
                          final memorial = items[index];
                          return _MemorialCard(
                            memorial: memorial,
                            regionLabel: _regionLabel(memorial.region),
                            regionColor: _regionColor(memorial.region),
                            isPro: isPro,
                            onJumpToMap: () => widget.onJumpToMap(memorial),
                            onOpenStreetView: () =>
                                _openFreeStreetView(memorial),
                            onOpen3d: () => _open3dOrPaywall(memorial, isPro),
                          );
                        },
                      );
                    }

                    final int rowCount = (items.length / columns).ceil();
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1268),
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                          itemCount: rowCount,
                          separatorBuilder:
                              (BuildContext context, int index) =>
                                  const SizedBox(height: 16),
                          itemBuilder: (BuildContext context, int rowIndex) {
                            final int start = rowIndex * columns;
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: List<Widget>.generate(columns, (int c) {
                                final int idx = start + c;
                                return Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      left: c == 0 ? 0 : 8,
                                      right: c == columns - 1 ? 0 : 8,
                                    ),
                                    child: idx < items.length
                                        ? _MemorialCard(
                                            memorial: items[idx],
                                            regionLabel: _regionLabel(
                                              items[idx].region,
                                            ),
                                            regionColor: _regionColor(
                                              items[idx].region,
                                            ),
                                            isPro: isPro,
                                            onJumpToMap: () =>
                                                widget.onJumpToMap(items[idx]),
                                            onOpenStreetView: () =>
                                                _openFreeStreetView(items[idx]),
                                            onOpen3d: () => _open3dOrPaywall(
                                              items[idx],
                                              isPro,
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                );
                              }),
                            );
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: FreeTierAdBanner(
              onUpgradePressed: widget.onUpgradeToPro,
            ),
          ),
        ],
      ),
    );
  }
}

class _MemorialCard extends StatelessWidget {
  const _MemorialCard({
    required this.memorial,
    required this.regionLabel,
    required this.regionColor,
    required this.isPro,
    required this.onJumpToMap,
    required this.onOpenStreetView,
    required this.onOpen3d,
  });

  final HipHopMemorial memorial;
  final String regionLabel;
  final Color regionColor;
  final bool isPro;
  final VoidCallback onJumpToMap;
  final VoidCallback onOpenStreetView;
  final VoidCallback onOpen3d;

  void _showArtistPhotoDialog(BuildContext context) {
    final asset = memorial.artistPhotoAsset;
    if (asset == null) return;
    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => Dialog(
        backgroundColor: AppTheme.surfaceDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppTheme.borderSubtle),
        ),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  height: 280,
                  child: Image.asset(asset, fit: BoxFit.cover),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        memorial.artistName,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        memorial.subtitle,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      if (memorial.artistPhotoCredit.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 8),
                        Text(
                          memorial.artistPhotoCredit,
                          style: const TextStyle(
                            color: AppTheme.accentCyan,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('Close'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? photoUrl = memorial.customPhotoUrl ??
        AppEnv.buildStreetViewUrl(
          latitude: memorial.latitude,
          longitude: memorial.longitude,
          width: 720,
          height: 320,
        );

    return Container(
      key: Key('memorial_card_${memorial.id}'),
      decoration: BoxDecoration(
        color: const Color(0xFF111826),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppTheme.borderSubtle.withValues(alpha: 0.9),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.32),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Subtle region accent hairline along top edge
          Container(
            height: 2.5,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  regionColor.withValues(alpha: 0.95),
                  regionColor.withValues(alpha: 0.2),
                ],
              ),
            ),
          ),
          // Non-graphic public street landmark photo header + Artist Portrait
          SizedBox(
            height: 190,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                if (photoUrl != null)
                  kIsWeb
                      ? Image.network(
                          photoUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (
                            BuildContext context,
                            Object error,
                            StackTrace? stackTrace,
                          ) =>
                              _MemorialPhotoFallback(memorial: memorial),
                        )
                      : CachedNetworkImage(
                          imageUrl: photoUrl,
                          fit: BoxFit.cover,
                          placeholder: (BuildContext context, String url) =>
                              _MemorialPhotoFallback(memorial: memorial),
                          errorWidget: (
                            BuildContext context,
                            String url,
                            Object error,
                          ) =>
                              _MemorialPhotoFallback(memorial: memorial),
                        )
                else
                  _MemorialPhotoFallback(memorial: memorial),

                // Scrim for legible typography
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Colors.black.withValues(alpha: 0.22),
                        Colors.black.withValues(alpha: 0.86),
                      ],
                    ),
                  ),
                ),

                // Top Region & Date badges
                Positioned(
                  top: 10,
                  left: 12,
                  right: 12,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: regionColor.withValues(alpha: 0.24),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: regionColor),
                        ),
                        child: Text(
                          regionLabel.toUpperCase(),
                          style: TextStyle(
                            color: regionColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.borderSubtle),
                        ),
                        child: Text(
                          memorial.dateLabel,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Bottom Artist Portrait + Name & City
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      if (memorial.artistPhotoAsset != null) ...<Widget>[
                        GestureDetector(
                          key: Key('memorial_portrait_${memorial.id}'),
                          onTap: () => _showArtistPhotoDialog(context),
                          child: Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: regionColor.withValues(alpha: 0.9),
                                width: 2,
                              ),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.65),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.asset(
                              memorial.artistPhotoAsset!,
                              fit: BoxFit.cover,
                              errorBuilder: (
                                BuildContext context,
                                Object error,
                                StackTrace? stackTrace,
                              ) =>
                                  Container(
                                color: AppTheme.surfaceElevated,
                                child: const Icon(
                                  Icons.person_rounded,
                                  color: AppTheme.textSecondary,
                                  size: 32,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              memorial.artistName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17.5,
                                height: 1.15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${memorial.cityName}, ${memorial.stateCode} • ${memorial.landmarkName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFFD5E1F2),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Body: Exact Address, Brief Factual Summary, Source & Actions
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.borderSubtle),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: AppTheme.accentCyan,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          memorial.address,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      InkWell(
                        key: Key('memorial_copy_addr_${memorial.id}'),
                        borderRadius: BorderRadius.circular(8),
                        onTap: () {
                          unawaited(
                            Clipboard.setData(
                              ClipboardData(
                                text:
                                    '${memorial.artistName} — ${memorial.address}',
                              ),
                            ),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              duration: const Duration(seconds: 2),
                              content: Text(
                                'Copied address: ${memorial.address}',
                              ),
                            ),
                          );
                        },
                        child: const Padding(
                          padding: EdgeInsets.only(left: 6, top: 1),
                          child: Icon(
                            Icons.copy_rounded,
                            size: 15,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  memorial.summary,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12.5,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${memorial.historicalLabel} • Source: ${memorial.sourceCitation}',
                  style: const TextStyle(
                    color: Color(0xFF7B8CA6),
                    fontSize: 10.5,
                  ),
                ),
                if (memorial.artistPhotoCredit.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 3),
                  Text(
                    '${memorial.artistPhotoCredit} • ${memorial.photoAttribution}',
                    style: const TextStyle(
                      color: Color(0xFF64758F),
                      fontSize: 10,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    ElevatedButton.icon(
                      key: Key('memorial_jump_map_${memorial.id}'),
                      onPressed: onJumpToMap,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentCyan,
                        foregroundColor: const Color(0xFF06131F),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      icon: const Icon(Icons.map_outlined, size: 16),
                      label: const Text('View on Map'),
                    ),
                    OutlinedButton.icon(
                      onPressed: onOpenStreetView,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.textPrimary,
                        side: const BorderSide(color: AppTheme.borderSubtle),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 8,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      icon: const Icon(Icons.streetview_rounded, size: 15),
                      label: const Text('Street View'),
                    ),
                    OutlinedButton.icon(
                      key: Key('memorial_3d_btn_${memorial.id}'),
                      onPressed: onOpen3d,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isPro
                            ? AppTheme.accentEmerald
                            : AppTheme.accentAmber,
                        side: BorderSide(
                          color: (isPro
                                  ? AppTheme.accentEmerald
                                  : AppTheme.accentAmber)
                              .withValues(alpha: 0.55),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 8,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      icon: Icon(
                        isPro ? Icons.view_in_ar_rounded : Icons.lock_outline,
                        size: 15,
                      ),
                      label: Text(isPro ? '3D Flyover' : '3D • PRO'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MemorialPhotoFallback extends StatelessWidget {
  const _MemorialPhotoFallback({required this.memorial});

  final HipHopMemorial memorial;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF132238), Color(0xFF0B0F17)],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(
              Icons.location_city_rounded,
              size: 36,
              color: AppTheme.accentCyan,
            ),
            const SizedBox(height: 6),
            Text(
              '${memorial.latitude.toStringAsFixed(4)}, ${memorial.longitude.toStringAsFixed(4)}',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
