import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_env.dart';
import '../../../core/config/compliance_constants.dart';
import '../../../core/routing/crime_maps_nav_drawer.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/auth_sheet.dart';
import '../../map/presentation/map_controller.dart';
import '../domain/community_models.dart';
import 'community_controller.dart';
import 'widgets/community_thread_section.dart';
import 'widgets/live_pin_share_sheet.dart';
import 'widgets/report_content_dialog.dart';

/// Dark car-nav Live Pins Community Space.
///
/// Displays realtime shared Live Pins across Mugshots, Music & Podcasts, and
/// Hip-Hop Memorials with category filter chips, live activity badges,
/// Presumed Innocent compliance notices, inline expandable realtime comment
/// threads with up/down voting, live shareable URL/SMS tools, and 1-tap map
/// navigation.
class LivePinsCommunityScreen extends ConsumerWidget {
  const LivePinsCommunityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const _LivePinsCommunityBody();
  }
}

class _LivePinsCommunityBody extends ConsumerStatefulWidget {
  const _LivePinsCommunityBody();

  @override
  ConsumerState<_LivePinsCommunityBody> createState() =>
      _LivePinsCommunityBodyState();
}

class _LivePinsCommunityBodyState
    extends ConsumerState<_LivePinsCommunityBody> {
  LivePinTargetType? _selectedFilter;
  final Set<String> _expandedPinIds = <String>{};

  void _toggleExpanded(String pinId) {
    setState(() {
      if (!_expandedPinIds.add(pinId)) {
        _expandedPinIds.remove(pinId);
      }
    });
  }

  void _jumpToPinOnMap(LivePin pin) {
    final preset = MapController.matchCityPreset(pin.cityKey) ??
        MapController.findClosestCityPreset(pin.lat, pin.lng);
    ref.read(mapControllerProvider.notifier).jumpToLocation(
          latitude: pin.lat,
          longitude: pin.lng,
          citySlug: preset.citySlug,
          cityName: preset.cityName,
          stateCode: preset.stateCode,
        );
    GoRouter.maybeOf(context)?.go('/map');
  }

  void _showShareActionsSheet(LivePin pin) {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: AppTheme.surfaceDark,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (BuildContext sheetContext) {
          return SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.borderSubtle,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Share Live Updating Link',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    pin.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceElevated,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.borderSubtle),
                    ),
                    child: SelectableText(
                      pin.shareUrl,
                      style: const TextStyle(
                        color: AppTheme.accentCyan,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: ElevatedButton.icon(
                          key: ValueKey<String>('copy-live-pin-${pin.id}'),
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            unawaited(
                              LivePinShareHelper.copyLiveLink(
                                context,
                                shareUrl: pin.shareUrl,
                              ),
                            );
                          },
                          icon: const Icon(Icons.copy_rounded, size: 17),
                          label: const Text('Copy URL'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: ValueKey<String>('sms-live-pin-${pin.id}'),
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            unawaited(
                              LivePinShareHelper.shareViaSms(
                                context,
                                title: pin.title,
                                shareUrl: pin.shareUrl,
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.textPrimary,
                            side: const BorderSide(
                              color: AppTheme.borderSubtle,
                            ),
                            minimumSize: const Size(0, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.sms_rounded, size: 17),
                          label: const Text('Text / SMS'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleReportLivePin(LivePin pin) async {
    await ReportContentDialog.show(
      context,
      targetType: 'live_pin',
      targetId: pin.id,
      targetLabel: pin.title,
      reportedAuthorUid: pin.creatorUid,
      reportedAuthorName: pin.creatorName,
    );
  }

  Future<void> _handleBlockCreator(LivePin pin) async {
    final confirmed = await ReportContentDialog.confirmBlockUser(
      context,
      displayName: pin.creatorName,
    );
    if (!confirmed || !mounted) return;
    try {
      await ref.read(communityActionsProvider.notifier).blockUser(
            blockedUid: pin.creatorUid,
            blockedName: pin.creatorName,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          content: Text(
            'Blocked ${pin.creatorName}. Their posts and comments are now hidden.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not block user: $e')),
      );
    }
  }

  void _showManageBlockedUsersSheet() {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: AppTheme.surfaceDark,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (BuildContext sheetContext) {
          return SafeArea(
            top: false,
            child: Consumer(
              builder: (BuildContext context, WidgetRef ref, Widget? _) {
                final blockedMap = ref.watch(blockedUsersMapProvider).when(
                      data: (Map<String, String> m) => m,
                      loading: () => const <String, String>{},
                      error: (_, _) => const <String, String>{},
                    );
                final entries = blockedMap.entries.toList(growable: false);

                return Padding(
                  key: const Key('manage_blocked_users_sheet'),
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Center(
                        child: Container(
                          width: 38,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppTheme.borderSubtle,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: <Widget>[
                          const Icon(
                            Icons.visibility_off_outlined,
                            color: AppTheme.accentCyan,
                            size: 19,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Blocked Users',
                              style: TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(sheetContext).pop(),
                            child: const Text('Done'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Live Pins and comments from these accounts are hidden. Tap Unblock to restore their posts immediately.',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (entries.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            'No blocked users.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        )
                      else
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 280),
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: entries.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (BuildContext context, int idx) {
                              final entry = entries[idx];
                              final uid = entry.key;
                              final label = entry.value.trim().isNotEmpty
                                  ? entry.value.trim()
                                  : 'Blocked User';
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.surfaceElevated,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppTheme.borderSubtle,
                                  ),
                                ),
                                child: Row(
                                  children: <Widget>[
                                    const Icon(
                                      Icons.person_off_outlined,
                                      size: 18,
                                      color: AppTheme.textSecondary,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: AppTheme.textPrimary,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    OutlinedButton(
                                      key: ValueKey<String>(
                                        'unblock-user-$uid',
                                      ),
                                      onPressed: () {
                                        unawaited(
                                          ref
                                              .read(
                                                communityActionsProvider
                                                    .notifier,
                                              )
                                              .unblockUser(blockedUid: uid),
                                        );
                                      },
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppTheme.accentCyan,
                                        side: BorderSide(
                                          color: AppTheme.accentCyan
                                              .withValues(alpha: 0.6),
                                        ),
                                        minimumSize: const Size(0, 34),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                      ),
                                      child: const Text(
                                        'Unblock',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final livePinsAsync = ref.watch(livePinsStreamProvider);
    final blockedIds = ref.watch(blockedUserIdsProvider).when(
          data: (Set<String> ids) => ids,
          loading: () => const <String>{},
          error: (_, _) => const <String>{},
        );
    final String? currentUid = ref.watch(
      authControllerProvider.select((AuthUiState s) => s.user?.uid),
    );

    return Scaffold(
      drawer: const CrimeMapsNavDrawer(),
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: AppTheme.accentCrimson,
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppTheme.accentCrimson.withValues(alpha: 0.75),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 9),
            const Text(
              'Live Pins',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: const <Widget>[
          AccountActionChip(),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const _CommunityBannerHeader(),
                    const SizedBox(height: 12),
                    _CategoryFilterBar(
                      selectedFilter: _selectedFilter,
                      onSelect: (LivePinTargetType? filter) {
                        setState(() => _selectedFilter = filter);
                      },
                    ),
                    if (blockedIds.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 8),
                      ActionChip(
                        key: const Key('blocked_users_hidden_chip'),
                        onPressed: _showManageBlockedUsersSheet,
                        avatar: const Icon(
                          Icons.visibility_off_outlined,
                          size: 15,
                          color: AppTheme.accentCyan,
                        ),
                        label: Text(
                          'Blocked users hidden (${blockedIds.length}) • Manage',
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        backgroundColor: AppTheme.surfaceElevated,
                        side: BorderSide(
                          color: AppTheme.accentCyan.withValues(alpha: 0.35),
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: livePinsAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  error: (Object error, StackTrace _) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Unable to load Live Pins right now.\n$error',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppTheme.textSecondary),
                      ),
                    ),
                  ),
                  data: (List<LivePin> allPins) {
                    final unblockedPins = allPins
                        .where(
                          (LivePin pin) =>
                              !blockedIds.contains(pin.creatorUid),
                        )
                        .toList(growable: false);
                    final filtered = _selectedFilter == null
                        ? unblockedPins
                        : unblockedPins
                            .where((pin) => pin.targetType == _selectedFilter)
                            .toList(growable: false);

                    if (filtered.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Icon(
                                Icons.sensors_off_rounded,
                                size: 42,
                                color: AppTheme.textSecondary,
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'No Live Pins in this category yet.',
                                style: TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Tap "Share Live Pin" on any arrest record, creator drop, or memorial to launch a live thread.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12.5,
                                ),
                              ),
                              const SizedBox(height: 14),
                              ElevatedButton.icon(
                                onPressed: () =>
                                    GoRouter.maybeOf(context)?.go('/map'),
                                icon: const Icon(Icons.map_rounded, size: 18),
                                label: const Text('Explore Crime Map'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (BuildContext context, int index) {
                        final pin = filtered[index];
                        return _LivePinCard(
                          pin: pin,
                          canBlockCreator: pin.creatorUid.trim().isNotEmpty &&
                              pin.creatorUid != currentUid,
                          isExpanded: _expandedPinIds.contains(pin.id),
                          onToggleThread: () => _toggleExpanded(pin.id),
                          onShareLink: () => _showShareActionsSheet(pin),
                          onViewOnMap: () => _jumpToPinOnMap(pin),
                          onReportPin: () =>
                              unawaited(_handleReportLivePin(pin)),
                          onBlockCreator: () =>
                              unawaited(_handleBlockCreator(pin)),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CommunityBannerHeader extends StatelessWidget {
  const _CommunityBannerHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            AppTheme.accentCrimson.withValues(alpha: 0.16),
            AppTheme.surfaceDark,
            AppTheme.accentCyan.withValues(alpha: 0.12),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.accentCrimson.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: AppTheme.accentCrimson.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.forum_rounded,
              color: AppTheme.accentCrimson,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Live Pins Community Space',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Realtime neighborhood threads for public arrests, indie music & podcasts, and hip-hop memorials. Share any Live Pin link via SMS and watch replies update live.',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryFilterBar extends StatelessWidget {
  const _CategoryFilterBar({
    required this.selectedFilter,
    required this.onSelect,
  });

  final LivePinTargetType? selectedFilter;
  final void Function(LivePinTargetType? filter) onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        key: const Key('live_pins_filter_bar'),
        children: <Widget>[
          ChoiceChip(
            key: const ValueKey<String>('live-pins-filter-all'),
            avatar: const Icon(Icons.sensors_rounded, size: 16),
            label: const Text('All'),
            selected: selectedFilter == null,
            onSelected: (_) => onSelect(null),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            key: const ValueKey<String>('live-pins-filter-incident'),
            avatar: const Icon(Icons.gavel_rounded, size: 16),
            label: const Text('Mugshots'),
            selected: selectedFilter == LivePinTargetType.incident,
            onSelected: (_) => onSelect(LivePinTargetType.incident),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            key: const ValueKey<String>('live-pins-filter-track'),
            avatar: const Icon(Icons.podcasts_rounded, size: 16),
            label: const Text('Music & Podcasts'),
            selected: selectedFilter == LivePinTargetType.track,
            onSelected: (_) => onSelect(LivePinTargetType.track),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            key: const ValueKey<String>('live-pins-filter-memorial'),
            avatar: const Icon(Icons.auto_stories_rounded, size: 16),
            label: const Text('Memorials'),
            selected: selectedFilter == LivePinTargetType.memorial,
            onSelected: (_) => onSelect(LivePinTargetType.memorial),
          ),
        ],
      ),
    );
  }
}

class _LivePinCard extends StatelessWidget {
  const _LivePinCard({
    required this.pin,
    required this.canBlockCreator,
    required this.isExpanded,
    required this.onToggleThread,
    required this.onShareLink,
    required this.onViewOnMap,
    required this.onReportPin,
    required this.onBlockCreator,
  });

  final LivePin pin;
  final bool canBlockCreator;
  final bool isExpanded;
  final VoidCallback onToggleThread;
  final VoidCallback onShareLink;
  final VoidCallback onViewOnMap;
  final VoidCallback onReportPin;
  final VoidCallback onBlockCreator;

  Color _accentColor() {
    return switch (pin.targetType) {
      LivePinTargetType.incident => AppTheme.accentCrimson,
      LivePinTargetType.track => AppTheme.accentPurple,
      LivePinTargetType.memorial => AppTheme.accentAmber,
    };
  }

  IconData _categoryIcon() {
    return switch (pin.targetType) {
      LivePinTargetType.incident => Icons.gavel_rounded,
      LivePinTargetType.track => Icons.podcasts_rounded,
      LivePinTargetType.memorial => Icons.auto_stories_rounded,
    };
  }

  static String _relativeActivity(DateTime dt) {
    final diff = DateTime.now().toUtc().difference(dt.toUtc());
    if (diff.inSeconds < 60) return 'Active now';
    if (diff.inMinutes < 60) return 'Active ${diff.inMinutes}m ago';
    if (diff.inHours < 24) return 'Active ${diff.inHours}h ago';
    return 'Active ${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accentColor();
    final rawPreview = (pin.previewImageUrl ?? '').trim();
    final String? resolvedPreview = (!pin.isRedacted && rawPreview.isNotEmpty)
        ? (pin.targetType == LivePinTargetType.incident
            ? AppEnv.resolveMugshotImageUrl(rawPreview, forceProxy: true)
            : rawPreview)
        : null;

    return Card(
      key: ValueKey<String>('live-pin-card-${pin.id}'),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isExpanded
              ? accent.withValues(alpha: 0.7)
              : AppTheme.borderSubtle,
          width: isExpanded ? 1.4 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Top category + LIVE badge + activity time
            Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: accent.withValues(alpha: 0.55)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(_categoryIcon(), size: 13, color: accent),
                      const SizedBox(width: 5),
                      Text(
                        pin.targetType.displayLabel.toUpperCase(),
                        style: TextStyle(
                          color: accent,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.accentCrimson.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.accentCrimson.withValues(alpha: 0.45),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.circle,
                        size: 7,
                        color: AppTheme.accentCrimson,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'LIVE',
                        style: TextStyle(
                          color: AppTheme.accentCrimson,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  _relativeActivity(pin.lastActivityAt),
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 2),
                PopupMenuButton<String>(
                  key: ValueKey<String>('live-pin-menu-${pin.id}'),
                  tooltip: 'Moderation options',
                  padding: EdgeInsets.zero,
                  iconSize: 18,
                  iconColor: AppTheme.textSecondary,
                  color: AppTheme.surfaceElevated,
                  constraints: const BoxConstraints(
                    minWidth: 28,
                    minHeight: 28,
                  ),
                  onSelected: (String action) {
                    if (action == 'report') {
                      onReportPin();
                    } else if (action == 'block') {
                      onBlockCreator();
                    }
                  },
                  itemBuilder: (BuildContext menuContext) =>
                      <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      key: ValueKey<String>('report-live-pin-${pin.id}'),
                      value: 'report',
                      child: const Row(
                        children: <Widget>[
                          Icon(
                            Icons.flag_outlined,
                            size: 16,
                            color: AppTheme.accentAmber,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Report Live Pin',
                            style: TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (canBlockCreator)
                      PopupMenuItem<String>(
                        key: ValueKey<String>('block-live-pin-creator-${pin.id}'),
                        value: 'block',
                        child: Row(
                          children: <Widget>[
                            const Icon(
                              Icons.block_rounded,
                              size: 16,
                              color: AppTheme.accentCrimson,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Block ${pin.creatorName}',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.accentCrimson,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Preview image + title / subtitle
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (pin.isRedacted) ...<Widget>[
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppTheme.accentEmerald.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.accentEmerald.withValues(alpha: 0.5),
                      ),
                    ),
                    child: const Icon(
                      Icons.verified_user_outlined,
                      color: AppTheme.accentEmerald,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                ] else if (resolvedPreview != null) ...<Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 64,
                      height: 64,
                      child: kIsWeb
                          ? Image.network(
                              resolvedPreview,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  _PreviewFallback(icon: _categoryIcon(), color: accent),
                            )
                          : CachedNetworkImage(
                              imageUrl: resolvedPreview,
                              fit: BoxFit.cover,
                              placeholder: (_, _) =>
                                  _PreviewFallback(icon: _categoryIcon(), color: accent),
                              errorWidget: (_, _, _) =>
                                  _PreviewFallback(icon: _categoryIcon(), color: accent),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        pin.title,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      if (pin.subtitle.trim().isNotEmpty) ...<Widget>[
                        const SizedBox(height: 3),
                        Text(
                          pin.subtitle,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),

            // Mandatory Presumed Innocent badge for arrest/mugshot live pins
            if (pin.targetType == LivePinTargetType.incident) ...<Widget>[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.accentAmber.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppTheme.accentAmber.withValues(alpha: 0.45),
                  ),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.info_outline_rounded,
                      size: 14,
                      color: AppTheme.accentAmber,
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        ComplianceConstants.presumedInnocentDisclaimer,
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if (pin.isRedacted) ...<Widget>[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.accentEmerald.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppTheme.accentEmerald.withValues(alpha: 0.45),
                  ),
                ),
                child: const Text(
                  'Record redacted per 100% free removal / expungement request.',
                  style: TextStyle(
                    color: AppTheme.accentEmerald,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],

            // Creator opening comment
            if (pin.initialComment.trim().isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Shared by ${pin.creatorName}',
                      style: const TextStyle(
                        color: AppTheme.accentCyan,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pin.initialComment,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 13,
                        height: 1.38,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 12),

            // Action row: Thread toggle (with live comment count), Share Live Link, View on Map
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                ElevatedButton.icon(
                  key: ValueKey<String>('open-thread-${pin.id}'),
                  onPressed: onToggleThread,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isExpanded
                        ? AppTheme.accentCyan
                        : AppTheme.surfaceElevated,
                    foregroundColor: isExpanded
                        ? const Color(0xFF06131F)
                        : AppTheme.textPrimary,
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  icon: Icon(
                    isExpanded
                        ? Icons.expand_less_rounded
                        : Icons.chat_bubble_outline_rounded,
                    size: 16,
                  ),
                  label: Text(
                    isExpanded
                        ? 'Hide Thread (${pin.commentCount})'
                        : 'Thread (${pin.commentCount})',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  key: ValueKey<String>('share-live-link-${pin.id}'),
                  onPressed: onShareLink,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.textPrimary,
                    side: const BorderSide(color: AppTheme.borderSubtle),
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(
                    Icons.share_rounded,
                    size: 16,
                    color: AppTheme.accentCyan,
                  ),
                  label: const Text(
                    'Share Live Link',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
                OutlinedButton.icon(
                  key: ValueKey<String>('view-on-map-${pin.id}'),
                  onPressed: onViewOnMap,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.textPrimary,
                    side: const BorderSide(color: AppTheme.borderSubtle),
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(
                    Icons.map_outlined,
                    size: 16,
                    color: AppTheme.accentEmerald,
                  ),
                  label: const Text(
                    'View on Map',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),

            if (isExpanded) ...<Widget>[
              const SizedBox(height: 12),
              CommunityThreadSection(
                livePinId: pin.id,
                title: 'Live Pin Thread',
                emptyHint: 'Be the first to reply to ${pin.creatorName}!',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PreviewFallback extends StatelessWidget {
  const _PreviewFallback({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.surfaceElevated,
      child: Center(
        child: Icon(icon, color: color, size: 28),
      ),
    );
  }
}
