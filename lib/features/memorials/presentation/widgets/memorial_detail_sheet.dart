import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
import '../../../roots_streams/data/curated_roots_catalog.dart';
import '../../../roots_streams/domain/roots_models.dart';
import '../../../roots_streams/presentation/widgets/roots_theme_tokens.dart';
import '../../data/curated_memorial_repository.dart';
import '../../domain/memorial_model.dart';

/// Dark modal bottom sheet displayed when tapping a Hip-Hop Memorial portrait
/// pin on the live map.
///
/// Presents the verified public Street View landmark header, tappable artist
/// portrait with full license attribution dialog, verified public address with
/// one-tap clipboard copy, neutral documentary summary, source citation, and
/// Street View / Pro 3D Flyover launchers.
class MemorialDetailSheet extends ConsumerWidget {
  const MemorialDetailSheet({
    super.key,
    required this.memorial,
    this.onUpgradeToPro,
    this.onNavigate,
    this.onOpenRootsTree,
    this.scrollController,
    this.embeddedInFeed = false,
  });

  final HipHopMemorial memorial;
  final VoidCallback? onUpgradeToPro;
  final void Function(HipHopMemorial memorial)? onNavigate;
  final void Function(RootsArtist artist)? onOpenRootsTree;
  final ScrollController? scrollController;
  final bool embeddedInFeed;

  static Future<void> show(
    BuildContext context, {
    required HipHopMemorial memorial,
    VoidCallback? onUpgradeToPro,
    void Function(HipHopMemorial memorial)? onNavigate,
    void Function(RootsArtist artist)? onOpenRootsTree,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.74,
          minChildSize: 0.44,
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
              child: MemorialDetailSheet(
                memorial: memorial,
                onUpgradeToPro: onUpgradeToPro,
                onNavigate: onNavigate,
                onOpenRootsTree: onOpenRootsTree,
                scrollController: scrollController,
              ),
            );
          },
        );
      },
    );
  }

  String _regionLabel(MemorialRegion region) {
    switch (region) {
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
      onNavigate!(memorial);
      return;
    }
    if (!isPro) {
      await FreeNavigationChoiceSheet.show(
        context,
        destinationLabel: '${memorial.artistName} Memorial',
        destinationAddress: memorial.address,
        destinationLat: memorial.latitude,
        destinationLng: memorial.longitude,
        onUpgradeToPro: () => _openPaywall(context),
      );
      return;
    }
    final uri = GoogleNavigationService.buildExternalGoogleMapsUri(
      destinationLat: memorial.latitude,
      destinationLng: memorial.longitude,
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
      latitude: memorial.latitude,
      longitude: memorial.longitude,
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
            latitude: memorial.latitude,
            longitude: memorial.longitude,
            label: '${memorial.artistName} • ${memorial.address}',
          ),
        ),
      ),
    );
  }

  void _open3dOrPaywall(BuildContext context, bool isPro) {
    if (isPro || AdService.isSession3dUnlocked(memorial.id)) {
      _push3dScreen(context);
      return;
    }

    if (AdService.canOfferRewarded3dPeek) {
      unawaited(
        Rewarded3dChoiceSheet.show(
          context,
          targetId: memorial.id,
          locationLabel: '${memorial.artistName} • ${memorial.landmarkName}',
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

  /// Resolves a bundled local portrait asset path for [memorial], preferring
  /// an explicit [HipHopMemorial.artistPhotoAsset] and falling back to
  /// `memorial.portraitUrl` when it points to a bundled `assets/` file.
  static String? resolvePortraitAssetPath(HipHopMemorial memorial) {
    final explicit = (memorial.artistPhotoAsset ?? '').trim();
    if (explicit.isNotEmpty) return explicit;
    final rawPortrait = memorial.portraitUrl.trim();
    if (rawPortrait.startsWith('assets/')) return rawPortrait;
    return null;
  }

  /// Resolves a crisp network portrait for this memorial's linked HipHop
  /// Family Tree artist (Wikimedia portrait first, then Apple iTunes artwork),
  /// routed through the CORS-safe mugshot proxy on Web when allowlisted.
  static String? resolvePortraitNetworkUrl(RootsArtist? artist) {
    if (artist == null) return null;
    return ArtistPortraitAvatar.resolveDisplayUrl(artist.imageUrl) ??
        ArtistPortraitAvatar.resolveDisplayUrl(
          ArtistPortraitAvatar.firstArtworkUrl(
            <Iterable<PreviewTrack>>[artist.topTracks],
          ),
        );
  }

  /// Resolves ordered, deduplicated free network portrait URLs for [memorial]:
  /// 1. `memorial.portraitUrl` (when `http`/`https` and not a paid Street View URL),
  /// 2. linked `rootsArtist?.imageUrl`,
  /// 3. `ArtistPortraitAvatar.firstArtworkUrl` from the linked artist's tracks.
  ///
  /// Every URL is normalized via [ArtistPortraitAvatar.resolveDisplayUrl].
  static List<String> resolvePortraitNetworkUrls(
    HipHopMemorial memorial,
    RootsArtist? artist,
  ) {
    final candidates = <String>[];

    void addCandidate(String? raw) {
      final trimmed = (raw ?? '').trim();
      if (trimmed.isEmpty) return;
      if (FreeStreetViewLocationCard.isPaidStreetViewUrl(trimmed)) return;
      final resolved = ArtistPortraitAvatar.resolveDisplayUrl(trimmed);
      if (resolved != null && !candidates.contains(resolved)) {
        candidates.add(resolved);
      }
    }

    final rawPortrait = memorial.portraitUrl.trim();
    if (rawPortrait.startsWith('http://') ||
        rawPortrait.startsWith('https://')) {
      addCandidate(rawPortrait);
    }

    if (artist != null) {
      addCandidate(artist.imageUrl);
      addCandidate(
        ArtistPortraitAvatar.firstArtworkUrl(
          <Iterable<PreviewTrack>>[artist.topTracks],
        ),
      );
    }

    return candidates;
  }

  /// Portrait image: bundled licensed asset first, then curated
  /// `memorial.portraitUrl` and linked artist network portraits, then a clean
  /// memorial icon fallback.
  Widget _portraitImage({
    required String? asset,
    required List<String> networkUrls,
    required double iconSize,
    int? memCacheWidth,
  }) {
    Widget iconFallback() => Container(
          color: AppTheme.surfaceElevated,
          child: Center(
            child: Icon(
              Icons.person_rounded,
              size: iconSize,
              color: AppTheme.textSecondary,
            ),
          ),
        );

    Widget buildNetworkChain(List<String> urls, {required bool isPrimary}) {
      if (urls.isEmpty) return iconFallback();
      final url = urls.first;
      final rest = urls.sublist(1);
      return Image.network(
        url,
        key: isPrimary
            ? Key('memorial_portrait_network_${memorial.id}')
            : ValueKey<String>('memorial_portrait_fallback_${memorial.id}_$url'),
        fit: BoxFit.cover,
        cacheWidth: memCacheWidth,
        filterQuality: FilterQuality.medium,
        loadingBuilder: (
          BuildContext context,
          Widget child,
          ImageChunkEvent? loadingProgress,
        ) =>
            loadingProgress == null ? child : iconFallback(),
        errorBuilder: (
          BuildContext context,
          Object error,
          StackTrace? stackTrace,
        ) =>
            buildNetworkChain(rest, isPrimary: false),
      );
    }

    if (asset == null || asset.trim().isEmpty) {
      return buildNetworkChain(networkUrls, isPrimary: true);
    }
    return Image.asset(
      asset,
      fit: BoxFit.cover,
      errorBuilder: (
        BuildContext context,
        Object error,
        StackTrace? stackTrace,
      ) =>
          buildNetworkChain(networkUrls, isPrimary: true),
    );
  }

  void _showArtistPhotoDialog(
    BuildContext context, {
    required String? assetPath,
    required List<String> networkUrls,
  }) {
    final hasAsset = assetPath != null && assetPath.trim().isNotEmpty;
    if (!hasAsset && networkUrls.isEmpty) return;

    unawaited(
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
                    child: _portraitImage(
                      asset: assetPath,
                      networkUrls: networkUrls,
                      iconSize: 56,
                    ),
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
                              fontSize: 11.5,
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
      ),
    );
  }

  static String _normalizeArtistName(String raw) => raw
      .toLowerCase()
      .replaceAll(RegExp(r'\([^)]*\)'), ' ')
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .trim();

  static RootsArtist? resolveRootsArtist(HipHopMemorial memorial) {
    final direct = CuratedRootsCatalog.artistsByMemorialId[memorial.id];
    if (direct != null) return direct;

    final rawNorm = memorial.artistName
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .trim();
    final baseNorm = _normalizeArtistName(memorial.artistName);
    if (rawNorm.isEmpty && baseNorm.isEmpty) return null;

    for (final artist in CuratedRootsCatalog.artists) {
      final candidateRaw = artist.name
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
          .trim();
      final candidateBase = _normalizeArtistName(artist.name);
      if (candidateRaw == rawNorm ||
          (baseNorm.isNotEmpty && candidateBase == baseNorm) ||
          (baseNorm.length >= 5 &&
              candidateBase.length >= 5 &&
              (candidateBase.contains(baseNorm) ||
                  baseNorm.contains(candidateBase)))) {
        return artist;
      }
    }
    return null;
  }

  void _openRootsFamilyTree(BuildContext context, RootsArtist artist) {
    if (onOpenRootsTree != null) {
      onOpenRootsTree!(artist);
      return;
    }
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      unawaited(router.push('/roots/a/${artist.mbid}'));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final regionColor = _regionColor(memorial.region);
    final regionLabel = _regionLabel(memorial.region);
    final rootsArtist = resolveRootsArtist(memorial);
    final portraitAssetPath = resolvePortraitAssetPath(memorial);
    final portraitNetworkUrls = resolvePortraitNetworkUrls(
      memorial,
      rootsArtist,
    );
    final hasPortrait =
        portraitAssetPath != null || portraitNetworkUrls.isNotEmpty;
    final isPro = ref.watch(
      monetizationControllerProvider.select(
        (asyncState) => asyncState.valueOrNull?.isPro ?? false,
      ),
    );

    final String? streetViewUrl =
        FreeStreetViewLocationCard.resolveStreetViewUrl(
      isPro: isPro,
      latitude: memorial.latitude,
      longitude: memorial.longitude,
      explicitUrl: memorial.customPhotoUrl,
      width: 720,
      height: 320,
    );

    final scrollView = SingleChildScrollView(
      controller: scrollController,
      padding: EdgeInsets.fromLTRB(
        16,
        embeddedInFeed ? 14 : 10,
        16,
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
            const SizedBox(height: 12),
          ],

            // Street View landmark header + tappable artist portrait
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                height: 204,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    if (streetViewUrl != null)
                      kIsWeb
                          ? Image.network(
                              streetViewUrl,
                              key: Key('memorial_pro_street_view_${memorial.id}'),
                              fit: BoxFit.cover,
                              errorBuilder: (
                                BuildContext context,
                                Object error,
                                StackTrace? stackTrace,
                              ) =>
                                  _LandmarkFallbackHeader(memorial: memorial),
                            )
                          : CachedNetworkImage(
                              key: Key('memorial_pro_street_view_${memorial.id}'),
                              imageUrl: streetViewUrl,
                              fit: BoxFit.cover,
                              placeholder: (BuildContext context, String url) =>
                                  _LandmarkFallbackHeader(memorial: memorial),
                              errorWidget: (
                                BuildContext context,
                                String url,
                                Object error,
                              ) =>
                                  _LandmarkFallbackHeader(memorial: memorial),
                            )
                    else
                      _LandmarkFallbackHeader(memorial: memorial),

                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            Colors.black.withValues(alpha: 0.25),
                            Colors.black.withValues(alpha: 0.88),
                          ],
                        ),
                      ),
                    ),

                    // Region + date pills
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
                              color: Colors.black.withValues(alpha: 0.68),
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

                    // Bottom large tappable portrait + artist identity
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          if (hasPortrait) ...<Widget>[
                            GestureDetector(
                              key: Key('memorial_sheet_portrait_${memorial.id}'),
                              onTap: () => _showArtistPhotoDialog(
                                context,
                                assetPath: portraitAssetPath,
                                networkUrls: portraitNetworkUrls,
                              ),
                              child: Stack(
                                children: <Widget>[
                                  Container(
                                    width: 84,
                                    height: 84,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: regionColor.withValues(
                                          alpha: 0.95,
                                        ),
                                        width: 2.2,
                                      ),
                                      boxShadow: <BoxShadow>[
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.65,
                                          ),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: _portraitImage(
                                      asset: portraitAssetPath,
                                      networkUrls: portraitNetworkUrls,
                                      iconSize: 34,
                                      memCacheWidth: 252,
                                    ),
                                  ),
                                  Positioned(
                                    right: 4,
                                    bottom: 4,
                                    child: Container(
                                      padding: const EdgeInsets.all(3),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(
                                          alpha: 0.72,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.zoom_in_rounded,
                                        size: 13,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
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
                                    fontSize: 19,
                                    height: 1.15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  memorial.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFFD5E1F2),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${memorial.cityName}, ${memorial.stateCode} • ${memorial.landmarkName}',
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
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Verified public address pill + 1-tap Copy Address
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderSubtle),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  const Icon(
                    Icons.location_on_outlined,
                    size: 17,
                    color: AppTheme.accentCyan,
                  ),
                  const SizedBox(width: 8),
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
                  const SizedBox(width: 8),
                  TextButton.icon(
                    key: Key('memorial_sheet_copy_addr_${memorial.id}'),
                    onPressed: () {
                      unawaited(
                        Clipboard.setData(
                          ClipboardData(
                            text: '${memorial.artistName} — ${memorial.address}',
                          ),
                        ),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          duration: const Duration(seconds: 2),
                          content: Text('Copied address: ${memorial.address}'),
                        ),
                      );
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.accentCyan,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 14),
                    label: const Text(
                      'Copy',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            if (!isPro) ...<Widget>[
              FreeStreetViewLocationCard(
                key: Key('memorial_free_street_view_card_${memorial.id}'),
                compact: true,
                placeName: memorial.landmarkName,
                address:
                    '${memorial.cityName}, ${memorial.stateCode} • Street View',
                latitude: memorial.latitude,
                longitude: memorial.longitude,
                launchButtonKey:
                    Key('memorial_free_street_view_launch_${memorial.id}'),
                proBadgeKey:
                    Key('memorial_street_view_pro_badge_${memorial.id}'),
                onOpenFreeStreetView: () =>
                    unawaited(_openExternalStreetView(context)),
                onUpgradeToPro: () => _openPaywall(context),
              ),
              const SizedBox(height: 12),
            ],

            // Neutral documentary summary
            Text(
              memorial.summary,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 13.5,
                height: 1.48,
              ),
            ),
            const SizedBox(height: 12),

            // Historical label + source citation + visible photo license credit
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: const Color(0xFF101724),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${memorial.historicalLabel} • Source: ${memorial.sourceCitation}',
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    memorial.artistPhotoCredit.isNotEmpty
                        ? '${memorial.artistPhotoCredit} • ${memorial.photoAttribution}'
                        : memorial.photoAttribution,
                    style: const TextStyle(
                      color: AppTheme.accentCyan,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Dignified, 100% ad-free HipHop Family Tree bridge.
            if (rootsArtist != null) ...<Widget>[
              Container(
                key: Key('memorial_roots_bridge_card_${memorial.id}'),
                width: double.infinity,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[
                      Color(0xFF0E1D2E),
                      Color(0xFF141824),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppTheme.accentCyan.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: AppTheme.accentCyan.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.account_tree_rounded,
                            size: 17,
                            color: AppTheme.accentCyan,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Text(
                                'MUSICAL LINEAGE • AD-FREE TRIBUTE',
                                style: TextStyle(
                                  color: AppTheme.accentAmber,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.7,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                '${rootsArtist.name} • ${rootsArtist.eraLabel} • ${rootsArtist.originDisplay}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        key: Key('memorial_sheet_roots_tree_${memorial.id}'),
                        onPressed: () =>
                            _openRootsFamilyTree(context, rootsArtist),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.accentCyan,
                          backgroundColor:
                              AppTheme.accentCyan.withValues(alpha: 0.08),
                          side: BorderSide(
                            color: AppTheme.accentCyan.withValues(alpha: 0.65),
                          ),
                          minimumSize: const Size(0, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        icon: const Icon(Icons.account_tree_rounded, size: 17),
                        label: const Text(
                          'Explore HipHop Family Tree →',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Action buttons: Turn-by-turn Navigate + free Street View + Pro 3D Flyover
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                key: Key('memorial_sheet_navigate_${memorial.id}'),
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
                  child: OutlinedButton.icon(
                    key: Key('memorial_sheet_street_view_${memorial.id}'),
                    onPressed: () => _openExternalStreetView(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.textPrimary,
                      side: const BorderSide(color: AppTheme.borderSubtle),
                      minimumSize: const Size(0, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.streetview_rounded, size: 18),
                    label: const Text(
                      'Street View',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    key: Key('memorial_sheet_3d_${memorial.id}'),
                    onPressed: () => _open3dOrPaywall(context, isPro),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isPro
                          ? AppTheme.accentEmerald
                          : AppTheme.accentAmber,
                      foregroundColor: const Color(0xFF06131F),
                      minimumSize: const Size(0, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: Icon(
                      isPro ? Icons.view_in_ar_rounded : Icons.lock_outline,
                      size: 18,
                    ),
                    label: Text(
                      isPro ? '3D Flyover' : '3D • PRO',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: Key('memorial_sheet_share_live_pin_${memorial.id}'),
                onPressed: () {
                  unawaited(
                    LivePinShareSheet.show(
                      context,
                      targetType: LivePinTargetType.memorial,
                      targetId: memorial.id,
                      title: '${memorial.artistName} Memorial',
                      subtitle:
                          '${memorial.address} • ${memorial.landmarkName}',
                      cityKey: memorial.citySlug,
                      lat: memorial.latitude,
                      lng: memorial.longitude,
                      previewImageUrl: memorial.customPhotoUrl,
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
              targetType: LivePinTargetType.memorial,
              targetId: memorial.id,
              title: 'Memorial Community Thread',
              emptyHint:
                  'Leave a tribute or share cultural memories of ${memorial.artistName}.',
            ),
          ],
        ),
      );

    if (embeddedInFeed) return scrollView;
    return SafeArea(top: false, child: scrollView);
  }
}

class _LandmarkFallbackHeader extends StatelessWidget {
  const _LandmarkFallbackHeader({required this.memorial});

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
