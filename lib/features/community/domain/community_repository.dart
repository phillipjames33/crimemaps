import 'community_models.dart';

/// Pure domain contract for Crime Maps Live Pins, per-pin comment threads,
/// comment up/down voting, and creator follow relationships.
abstract class CommunityRepository {
  /// Streams active Live Pins ordered by `lastActivityAt` descending.
  Stream<List<LivePin>> watchLivePins({LivePinTargetType? targetType});

  /// Streams a single Live Pin by [livePinId].
  Stream<LivePin?> watchLivePin(String livePinId);

  /// Creates and publishes a new shareable Live Pin to `live_pins/{id}`.
  Future<LivePin> createLivePin({
    required LivePinTargetType targetType,
    required String targetId,
    required String title,
    required String subtitle,
    required String cityKey,
    required double lat,
    required double lng,
    String? previewImageUrl,
    required String creatorUid,
    required String creatorName,
    required String initialComment,
  });

  /// Streams realtime comments for a shared Live Pin (`live_pins/{id}/comments`).
  Stream<List<PinComment>> watchLivePinComments(String livePinId);

  /// Streams realtime comments for an incident, track, or memorial
  /// (`pin_comments/{targetType}_{targetId}/comments`).
  Stream<List<PinComment>> watchTargetComments({
    required LivePinTargetType targetType,
    required String targetId,
  });

  /// Adds a comment to a Live Pin thread and bumps `commentCount` & `lastActivityAt`.
  Future<PinComment> addLivePinComment({
    required String livePinId,
    required String authorUid,
    required String authorName,
    required String text,
  });

  /// Adds a comment to a pin target thread (`pin_comments/{targetType}_{targetId}`).
  Future<PinComment> addTargetComment({
    required LivePinTargetType targetType,
    required String targetId,
    required String authorUid,
    required String authorName,
    required String text,
  });

  /// Casts or toggles an upvote (`1`) or downvote (`-1`) on a Live Pin comment.
  Future<void> voteLivePinComment({
    required String livePinId,
    required String commentId,
    required String uid,
    required int value,
  });

  /// Casts or toggles an upvote (`1`) or downvote (`-1`) on a target comment.
  Future<void> voteTargetComment({
    required LivePinTargetType targetType,
    required String targetId,
    required String commentId,
    required String uid,
    required int value,
  });

  /// Streams the signed-in user's vote (`-1`, `0`, or `1`) on a Live Pin comment.
  Stream<int> watchLivePinCommentUserVote({
    required String livePinId,
    required String commentId,
    required String uid,
  });

  /// Streams the signed-in user's vote (`-1`, `0`, or `1`) on a target comment.
  Stream<int> watchTargetCommentUserVote({
    required LivePinTargetType targetType,
    required String targetId,
    required String commentId,
    required String uid,
  });

  /// Streams the live follower count for [artistId] from `creator_follows`.
  Stream<int> watchCreatorFollowCount(String artistId);

  /// Streams whether [followerUid] is currently following [artistId].
  Stream<bool> watchIsFollowingCreator({
    required String followerUid,
    required String artistId,
  });

  /// Follows or unfollows [artistId] for [followerUid]. Returns `true` if now
  /// following, `false` if unfollowed.
  Future<bool> toggleFollowCreator({
    required String followerUid,
    required String artistId,
    required String artistName,
  });
}
