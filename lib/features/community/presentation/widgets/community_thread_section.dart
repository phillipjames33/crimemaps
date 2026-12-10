import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../../auth/presentation/auth_sheet.dart';
import '../../domain/community_models.dart';
import '../community_controller.dart';
import 'report_content_dialog.dart';

/// Reusable realtime community comment thread with per-comment upvote/downvote
/// buttons and a live comment composer.
///
/// Provide EITHER [livePinId] (for shared Live Pin threads) OR both
/// [targetType] and [targetId] (for Incident, Memorial, and Creator Pin sheets).
/// Guests can read all comments and vote counts; attempting to post or vote
/// prompts [showAuthSheet].
class CommunityThreadSection extends ConsumerStatefulWidget {
  const CommunityThreadSection({
    super.key,
    this.livePinId,
    this.targetType,
    this.targetId,
    this.title = 'Live Community Thread',
    this.emptyHint = 'No comments yet. Start the live neighborhood thread!',
    this.maxVisibleComments,
  }) : assert(
          livePinId != null || (targetType != null && targetId != null),
          'Provide either livePinId or both targetType and targetId.',
        );

  final String? livePinId;
  final LivePinTargetType? targetType;
  final String? targetId;
  final String title;
  final String emptyHint;
  final int? maxVisibleComments;

  @override
  ConsumerState<CommunityThreadSection> createState() =>
      _CommunityThreadSectionState();
}

class _CommunityThreadSectionState
    extends ConsumerState<CommunityThreadSection> {
  final TextEditingController _composerController = TextEditingController();
  bool _isPosting = false;
  bool _showAll = false;

  bool get _isLivePinThread =>
      widget.livePinId != null && widget.livePinId!.trim().isNotEmpty;

  @override
  void dispose() {
    _composerController.dispose();
    super.dispose();
  }

  Future<void> _submitComment() async {
    final user = ref.read(authControllerProvider).user;
    if (user == null) {
      await showAuthSheet(context);
      return;
    }

    final text = _composerController.text.trim();
    if (text.isEmpty || _isPosting) return;

    setState(() => _isPosting = true);
    try {
      await ref.read(communityActionsProvider.notifier).addComment(
            livePinId: _isLivePinThread ? widget.livePinId : null,
            targetType: _isLivePinThread ? null : widget.targetType,
            targetId: _isLivePinThread ? null : widget.targetId,
            text: text,
          );
      _composerController.clear();
    } on CommunityAuthRequiredException {
      if (mounted) {
        await showAuthSheet(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not post comment: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPosting = false);
      }
    }
  }

  Future<void> _handleVote(String commentId, int value) async {
    final user = ref.read(authControllerProvider).user;
    if (user == null) {
      await showAuthSheet(context);
      return;
    }

    try {
      await ref.read(communityActionsProvider.notifier).voteComment(
            livePinId: _isLivePinThread ? widget.livePinId : null,
            targetType: _isLivePinThread ? null : widget.targetType,
            targetId: _isLivePinThread ? null : widget.targetId,
            commentId: commentId,
            value: value,
          );
    } on CommunityAuthRequiredException {
      if (mounted) {
        await showAuthSheet(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to submit vote: $e')),
        );
      }
    }
  }

  Future<void> _handleReportComment(PinComment comment) async {
    await ReportContentDialog.show(
      context,
      targetType: 'comment',
      targetId: comment.id,
      targetLabel: 'Comment by ${comment.authorName}',
      reportedAuthorUid: comment.authorUid,
      reportedAuthorName: comment.authorName,
    );
  }

  Future<void> _handleBlockAuthor(PinComment comment) async {
    final confirmed = await ReportContentDialog.confirmBlockUser(
      context,
      displayName: comment.authorName,
    );
    if (!confirmed || !mounted) return;
    try {
      await ref.read(communityActionsProvider.notifier).blockUser(
            blockedUid: comment.authorUid,
            blockedName: comment.authorName,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          content: Text(
            'Blocked ${comment.authorName}. Their posts and comments are now hidden.',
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

  @override
  Widget build(BuildContext context) {
    final commentsAsync = _isLivePinThread
        ? ref.watch(livePinCommentsProvider(widget.livePinId!))
        : ref.watch(
            targetCommentsProvider(widget.targetType!, widget.targetId!),
          );
    final blockedIds = ref.watch(blockedUserIdsProvider).when(
          data: (Set<String> ids) => ids,
          loading: () => const <String>{},
          error: (_, _) => const <String>{},
        );
    final user = ref.watch(
      authControllerProvider.select((AuthUiState s) => s.user),
    );
    final isSignedIn = user != null;
    final String? currentUid = user?.uid;

    return Container(
      key: Key(
        _isLivePinThread
            ? 'community_thread_live_${widget.livePinId}'
            : 'community_thread_${widget.targetType!.wireValue}_${widget.targetId}',
      ),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppTheme.accentCrimson,
                  shape: BoxShape.circle,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AppTheme.accentCrimson.withValues(alpha: 0.7),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.title,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              commentsAsync.when(
                data: (List<PinComment> list) {
                  final visibleCount = list
                      .where((PinComment c) => !blockedIds.contains(c.authorUid))
                      .length;
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.accentCyan.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppTheme.accentCyan.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      '$visibleCount ${visibleCount == 1 ? 'comment' : 'comments'}',
                      style: const TextStyle(
                        color: AppTheme.accentCyan,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  );
                },
                loading: () => const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                error: (_, _) => const SizedBox.shrink(),
              ),
            ],
          ),
          const SizedBox(height: 10),
          commentsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
            error: (Object err, StackTrace _) => const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text(
                'Unable to load live comments right now.',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                ),
              ),
            ),
            data: (List<PinComment> rawComments) {
              final List<PinComment> comments = rawComments
                  .where((PinComment c) => !blockedIds.contains(c.authorUid))
                  .toList(growable: false);
              if (comments.isEmpty) {
                final bool allHiddenByBlock = rawComments.isNotEmpty;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    allHiddenByBlock
                        ? 'Comments from blocked users are hidden.'
                        : widget.emptyHint,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12.5,
                      height: 1.35,
                    ),
                  ),
                );
              }

              final int? maxVisible = widget.maxVisibleComments;
              final bool truncated = !_showAll &&
                  maxVisible != null &&
                  comments.length > maxVisible;
              final visible = truncated
                  ? comments.sublist(comments.length - maxVisible)
                  : comments;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (truncated)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: TextButton(
                        onPressed: () => setState(() => _showAll = true),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'View all ${comments.length} comments',
                          style: const TextStyle(
                            color: AppTheme.accentCyan,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  for (final comment in visible) ...<Widget>[
                    _CommentTile(
                      comment: comment,
                      canBlockAuthor: comment.authorUid.trim().isNotEmpty &&
                          comment.authorUid != currentUid,
                      livePinId: _isLivePinThread ? widget.livePinId : null,
                      targetType: _isLivePinThread ? null : widget.targetType,
                      targetId: _isLivePinThread ? null : widget.targetId,
                      onUpvote: () => unawaited(_handleVote(comment.id, 1)),
                      onDownvote: () => unawaited(_handleVote(comment.id, -1)),
                      onReport: () => unawaited(_handleReportComment(comment)),
                      onBlockAuthor: () =>
                          unawaited(_handleBlockAuthor(comment)),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 6),
          if (!isSignedIn)
            InkWell(
              key: const Key('community_guest_signin_to_comment'),
              borderRadius: BorderRadius.circular(12),
              onTap: () => unawaited(showAuthSheet(context)),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceDark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.accentCyan.withValues(alpha: 0.45),
                  ),
                ),
                child: const Row(
                  children: <Widget>[
                    Icon(
                      Icons.login_rounded,
                      size: 16,
                      color: AppTheme.accentCyan,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Sign in to post a comment or vote',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      'Sign In',
                      style: TextStyle(
                        color: AppTheme.accentCyan,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Expanded(
                  child: TextField(
                    key: const Key('community_comment_input'),
                    controller: _composerController,
                    minLines: 1,
                    maxLines: 3,
                    maxLength: 500,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => unawaited(_submitComment()),
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 13,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Add a live update or comment...',
                      counterText: '',
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  key: const Key('community_comment_submit'),
                  onPressed: _isPosting ? null : () => unawaited(_submitComment()),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 42),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  child: _isPosting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF06131F),
                          ),
                        )
                      : const Text('Post'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _CommentTile extends ConsumerWidget {
  const _CommentTile({
    required this.comment,
    required this.canBlockAuthor,
    required this.onUpvote,
    required this.onDownvote,
    required this.onReport,
    required this.onBlockAuthor,
    this.livePinId,
    this.targetType,
    this.targetId,
  });

  final PinComment comment;
  final bool canBlockAuthor;
  final String? livePinId;
  final LivePinTargetType? targetType;
  final String? targetId;
  final VoidCallback onUpvote;
  final VoidCallback onDownvote;
  final VoidCallback onReport;
  final VoidCallback onBlockAuthor;

  static String _relativeTime(DateTime createdAt) {
    final diff = DateTime.now().toUtc().difference(createdAt.toUtc());
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userVoteAsync = livePinId != null
        ? ref.watch(livePinCommentUserVoteProvider(livePinId!, comment.id))
        : ref.watch(
            targetCommentUserVoteProvider(targetType!, targetId!, comment.id),
          );
    final int userVote = userVoteAsync.when(
      data: (int v) => v,
      loading: () => 0,
      error: (_, _) => 0,
    );

    final bool isUpvoted = userVote == 1;
    final bool isDownvoted = userVote == -1;

    return Container(
      key: ValueKey<String>('comment-tile-${comment.id}'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              CircleAvatar(
                radius: 11,
                backgroundColor: AppTheme.accentCyan.withValues(alpha: 0.18),
                child: Text(
                  comment.authorName.isNotEmpty
                      ? comment.authorName[0].toUpperCase()
                      : 'C',
                  style: const TextStyle(
                    color: AppTheme.accentCyan,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  comment.authorName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                _relativeTime(comment.createdAt),
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 10.5,
                ),
              ),
              const SizedBox(width: 2),
              PopupMenuButton<String>(
                key: ValueKey<String>('comment-menu-${comment.id}'),
                tooltip: 'Moderation options',
                padding: EdgeInsets.zero,
                iconSize: 17,
                iconColor: AppTheme.textSecondary,
                color: AppTheme.surfaceElevated,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                onSelected: (String action) {
                  if (action == 'report') {
                    onReport();
                  } else if (action == 'block') {
                    onBlockAuthor();
                  }
                },
                itemBuilder: (BuildContext menuContext) =>
                    <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    key: ValueKey<String>('report-comment-${comment.id}'),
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
                          'Report comment',
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (canBlockAuthor)
                    PopupMenuItem<String>(
                      key: ValueKey<String>('block-comment-author-${comment.id}'),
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
                              'Block ${comment.authorName}',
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
          const SizedBox(height: 6),
          Text(
            comment.text,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 12.5,
              height: 1.38,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              _VoteChip(
                key: ValueKey<String>('upvote-comment-${comment.id}'),
                icon: Icons.thumb_up_alt_rounded,
                count: comment.upvotes,
                active: isUpvoted,
                activeColor: AppTheme.accentEmerald,
                tooltip: 'Upvote comment',
                onTap: onUpvote,
              ),
              const SizedBox(width: 8),
              _VoteChip(
                key: ValueKey<String>('downvote-comment-${comment.id}'),
                icon: Icons.thumb_down_alt_rounded,
                count: comment.downvotes,
                active: isDownvoted,
                activeColor: AppTheme.accentCrimson,
                tooltip: 'Downvote comment',
                onTap: onDownvote,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VoteChip extends StatelessWidget {
  const _VoteChip({
    super.key,
    required this.icon,
    required this.count,
    required this.active,
    required this.activeColor,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final int count;
  final bool active;
  final Color activeColor;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color fg = active ? activeColor : AppTheme.textSecondary;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: active
                ? activeColor.withValues(alpha: 0.16)
                : AppTheme.surfaceElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active
                  ? activeColor.withValues(alpha: 0.7)
                  : AppTheme.borderSubtle,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 13, color: fg),
              const SizedBox(width: 4),
              Text(
                '$count',
                style: TextStyle(
                  color: fg,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
