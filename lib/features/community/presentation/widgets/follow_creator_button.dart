import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../../auth/presentation/auth_sheet.dart';
import '../community_controller.dart';

/// Live Follow / Following pill button with realtime follower count.
///
/// Guests can view the live follower count and are prompted to sign in via
/// [showAuthSheet] when tapping Follow.
class FollowCreatorButton extends ConsumerWidget {
  const FollowCreatorButton({
    super.key,
    required this.artistId,
    required this.artistName,
    this.compact = false,
  });

  final String artistId;
  final String artistName;
  final bool compact;

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    }
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return '$count';
  }

  Future<void> _handleTap(BuildContext context, WidgetRef ref) async {
    final user = ref.read(authControllerProvider).user;
    if (user == null) {
      await showAuthSheet(context);
      return;
    }

    try {
      final nowFollowing =
          await ref.read(communityActionsProvider.notifier).toggleFollow(
                artistId: artistId,
                artistName: artistName,
              );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            nowFollowing
                ? 'Following $artistName'
                : 'Unfollowed $artistName',
          ),
        ),
      );
    } on CommunityAuthRequiredException {
      if (context.mounted) {
        await showAuthSheet(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to update follow status: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final followCountAsync = ref.watch(creatorFollowCountProvider(artistId));
    final isFollowingAsync = ref.watch(isFollowingCreatorProvider(artistId));

    final int followCount = followCountAsync.when(
      data: (int count) => count,
      loading: () => 0,
      error: (_, _) => 0,
    );
    final bool isFollowing = isFollowingAsync.when(
      data: (bool following) => following,
      loading: () => false,
      error: (_, _) => false,
    );

    final Color accent =
        isFollowing ? AppTheme.accentEmerald : AppTheme.accentPurple;

    return OutlinedButton.icon(
      key: ValueKey<String>('follow-creator-$artistId'),
      onPressed: () => unawaited(_handleTap(context, ref)),
      style: OutlinedButton.styleFrom(
        backgroundColor: isFollowing
            ? AppTheme.accentEmerald.withValues(alpha: 0.16)
            : AppTheme.accentPurple.withValues(alpha: 0.14),
        foregroundColor: isFollowing ? AppTheme.accentEmerald : AppTheme.textPrimary,
        side: BorderSide(color: accent.withValues(alpha: 0.7)),
        padding: compact
            ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6)
            : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        minimumSize: compact ? const Size(0, 32) : const Size(0, 42),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      icon: Icon(
        isFollowing
            ? Icons.person_remove_alt_1_outlined
            : Icons.person_add_alt_1_rounded,
        size: compact ? 14 : 16,
        color: accent,
      ),
      label: Text(
        '${isFollowing ? 'Following' : 'Follow'} • ${_formatCount(followCount)}',
        style: TextStyle(
          fontSize: compact ? 11.5 : 13,
          fontWeight: FontWeight.w700,
          color: isFollowing ? AppTheme.accentEmerald : AppTheme.textPrimary,
        ),
      ),
    );
  }
}
