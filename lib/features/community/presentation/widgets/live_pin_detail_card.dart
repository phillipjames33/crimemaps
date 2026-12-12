import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_env.dart';
import '../../../../core/config/compliance_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../domain/community_models.dart';
import '../community_controller.dart';
import 'community_thread_section.dart';
import 'live_pin_share_sheet.dart';
import 'report_content_dialog.dart';

/// Full-featured dark obsidian Live Pin detail card for both standalone sheets
/// and embedded pages inside [VerticalPinFeedSheet].
///
/// Preserves:
/// - CORS-proxied preview imagery (for official `.gov`/sheriff mugshot URLs),
/// - Redaction guard ("Content removed") when [LivePin.isRedacted] is true,
/// - Mandatory Presumed Innocent disclaimer for incident-type Live Pins,
/// - Live link Copy / SMS sharing (`pin.shareUrl`),
/// - Apple Guideline 1.2 Report Live Pin & Block Creator moderation menu,
/// - Always-expanded realtime [CommunityThreadSection] with up/down voting.
class LivePinDetailCard extends ConsumerWidget {
  const LivePinDetailCard({
    super.key,
    required this.pin,
    this.scrollController,
    this.embeddedInFeed = false,
  });

  final LivePin pin;
  final ScrollController? scrollController;
  final bool embeddedInFeed;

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

  Future<void> _handleReportLivePin(BuildContext context) async {
    await ReportContentDialog.show(
      context,
      targetType: 'live_pin',
      targetId: pin.id,
      targetLabel: pin.title,
      reportedAuthorUid: pin.creatorUid,
      reportedAuthorName: pin.creatorName,
    );
  }

  Future<void> _handleBlockCreator(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await ReportContentDialog.confirmBlockUser(
      context,
      displayName: pin.creatorName,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(communityActionsProvider.notifier).blockUser(
            blockedUid: pin.creatorUid,
            blockedName: pin.creatorName,
          );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          content: Text(
            'Blocked ${pin.creatorName}. Their posts and comments are now hidden.',
          ),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not block user: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = _accentColor();
    final String? currentUid = ref.watch(
      authControllerProvider.select((AuthUiState s) => s.user?.uid),
    );
    final bool canBlockCreator =
        pin.creatorUid.trim().isNotEmpty && pin.creatorUid != currentUid;

    final rawPreview = (pin.previewImageUrl ?? '').trim();
    final String? resolvedPreview = (!pin.isRedacted && rawPreview.isNotEmpty)
        ? AppEnv.resolveMugshotImageUrl(rawPreview, forceProxy: true)
        : null;

    final scrollView = SingleChildScrollView(
      controller: scrollController,
      padding: EdgeInsets.fromLTRB(
        16,
        embeddedInFeed ? 14 : 10,
        16,
        embeddedInFeed ? 84 : 24,
      ),
      child: Column(
        key: ValueKey<String>('live-pin-detail-${pin.id}'),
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

          // Top category + LIVE badge + relative activity + moderation overflow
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
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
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
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _relativeActivity(pin.lastActivityAt),
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              PopupMenuButton<String>(
                key: ValueKey<String>('live-pin-detail-menu-${pin.id}'),
                tooltip: 'Moderation options',
                padding: EdgeInsets.zero,
                iconSize: 20,
                iconColor: AppTheme.textSecondary,
                color: AppTheme.surfaceElevated,
                constraints: const BoxConstraints(
                  minWidth: 32,
                  minHeight: 32,
                ),
                onSelected: (String action) {
                  if (action == 'report') {
                    unawaited(_handleReportLivePin(context));
                  } else if (action == 'block') {
                    unawaited(_handleBlockCreator(context, ref));
                  }
                },
                itemBuilder: (BuildContext menuContext) =>
                    <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    key: ValueKey<String>('report-live-pin-detail-${pin.id}'),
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
                      key: ValueKey<String>(
                        'block-live-pin-detail-creator-${pin.id}',
                      ),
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

          // Redaction guard or preview image / placeholder header
          if (pin.isRedacted)
            Container(
              key: ValueKey<String>('live-pin-redacted-${pin.id}'),
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.accentEmerald.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppTheme.accentEmerald.withValues(alpha: 0.45),
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    Icons.verified_user_outlined,
                    color: AppTheme.accentEmerald,
                    size: 22,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Content removed',
                          style: TextStyle(
                            color: AppTheme.accentEmerald,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Record redacted per 100% free removal / expungement request.',
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 11.5,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else if (resolvedPreview != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 184,
                width: double.infinity,
                child: kIsWeb
                    ? Image.network(
                        resolvedPreview,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _LivePinPreviewPlaceholder(
                          icon: _categoryIcon(),
                          color: accent,
                        ),
                      )
                    : CachedNetworkImage(
                        imageUrl: resolvedPreview,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => _LivePinPreviewPlaceholder(
                          icon: _categoryIcon(),
                          color: accent,
                        ),
                        errorWidget: (_, _, _) => _LivePinPreviewPlaceholder(
                          icon: _categoryIcon(),
                          color: accent,
                        ),
                      ),
              ),
            )
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 112,
                width: double.infinity,
                child: _LivePinPreviewPlaceholder(
                  icon: _categoryIcon(),
                  color: accent,
                ),
              ),
            ),

          // Mandatory Presumed Innocent disclaimer for incident-type Live Pins
          if (pin.targetType == LivePinTargetType.incident) ...<Widget>[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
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
                    size: 15,
                    color: AppTheme.accentAmber,
                  ),
                  SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      ComplianceConstants.presumedInnocentDisclaimer,
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),
          Text(
            pin.title,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          if (pin.subtitle.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              pin.subtitle,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Icon(
                Icons.person_pin_circle_outlined,
                size: 15,
                color: accent,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Shared by ${pin.creatorName} • ${pin.commentCount} ${pin.commentCount == 1 ? 'reply' : 'replies'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.accentCyan,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          if (pin.initialComment.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderSubtle),
              ),
              child: Text(
                '“${pin.initialComment}”',
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 13.5,
                  height: 1.4,
                ),
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Live Shareable Web Link box + Copy / SMS buttons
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
                const Row(
                  children: <Widget>[
                    Icon(
                      Icons.sensors_rounded,
                      size: 15,
                      color: AppTheme.accentCrimson,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Live Updating Web Link',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SelectableText(
                  pin.shareUrl,
                  style: const TextStyle(
                    color: AppTheme.accentCyan,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: ElevatedButton.icon(
                        key: ValueKey<String>(
                          'live-pin-detail-copy-${pin.id}',
                        ),
                        onPressed: () => unawaited(
                          LivePinShareHelper.copyLiveLink(
                            context,
                            shareUrl: pin.shareUrl,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 42),
                        ),
                        icon: const Icon(Icons.copy_rounded, size: 16),
                        label: const Text(
                          'Copy URL',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        key: ValueKey<String>('live-pin-detail-sms-${pin.id}'),
                        onPressed: () => unawaited(
                          LivePinShareHelper.shareViaSms(
                            context,
                            title: pin.title,
                            shareUrl: pin.shareUrl,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.textPrimary,
                          side: const BorderSide(color: AppTheme.borderSubtle),
                          minimumSize: const Size(0, 42),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.sms_rounded, size: 16),
                        label: const Text(
                          'Text / SMS',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),
          CommunityThreadSection(
            livePinId: pin.id,
            title: 'Live Pin Thread',
            emptyHint: 'Be the first to reply to ${pin.creatorName}!',
          ),
        ],
      ),
    );

    if (embeddedInFeed) return scrollView;
    return SafeArea(top: false, child: scrollView);
  }
}

class _LivePinPreviewPlaceholder extends StatelessWidget {
  const _LivePinPreviewPlaceholder({
    required this.icon,
    required this.color,
  });

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            color.withValues(alpha: 0.24),
            AppTheme.surfaceElevated,
            AppTheme.bgDark,
          ],
        ),
        border: Border.all(color: AppTheme.borderSubtle),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Icon(icon, color: color, size: 36),
      ),
    );
  }
}
