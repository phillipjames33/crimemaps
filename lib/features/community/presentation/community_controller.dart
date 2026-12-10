import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../auth/domain/auth_user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/firestore_community_repository.dart';
import '../domain/community_models.dart';
import '../domain/community_repository.dart';

part 'community_controller.g.dart';

/// Thrown when a guest attempts a signed-in-only community action
/// (create Live Pin, comment, vote, or follow creator).
class CommunityAuthRequiredException implements Exception {
  const CommunityAuthRequiredException([
    this.message = 'Please sign in to interact with the Crime Maps community.',
  ]);

  final String message;

  @override
  String toString() => message;
}

/// Realtime stream of active Live Pins ordered by `lastActivityAt` descending.
@riverpod
Stream<List<LivePin>> livePinsStream(Ref ref) {
  final repo = ref.watch(communityRepositoryProvider);
  return repo.watchLivePins();
}

/// Realtime stream of comments on a specific shared Live Pin thread.
@riverpod
Stream<List<PinComment>> livePinComments(Ref ref, String livePinId) {
  final repo = ref.watch(communityRepositoryProvider);
  return repo.watchLivePinComments(livePinId);
}

/// Realtime stream of comments on an incident, track, or memorial detail card.
@riverpod
Stream<List<PinComment>> targetComments(
  Ref ref,
  LivePinTargetType targetType,
  String targetId,
) {
  final repo = ref.watch(communityRepositoryProvider);
  return repo.watchTargetComments(targetType: targetType, targetId: targetId);
}

/// Realtime stream of the signed-in user's vote (`-1`, `0`, or `1`) on a Live
/// Pin comment. Returns `0` for guests.
@riverpod
Stream<int> livePinCommentUserVote(
  Ref ref,
  String livePinId,
  String commentId,
) {
  final uid = ref.watch(
    authControllerProvider.select((AuthUiState s) => s.user?.uid),
  );
  if (uid == null || uid.trim().isEmpty) {
    return Stream<int>.value(0);
  }
  final repo = ref.watch(communityRepositoryProvider);
  return repo.watchLivePinCommentUserVote(
    livePinId: livePinId,
    commentId: commentId,
    uid: uid,
  );
}

/// Realtime stream of the signed-in user's vote (`-1`, `0`, or `1`) on a target
/// pin comment. Returns `0` for guests.
@riverpod
Stream<int> targetCommentUserVote(
  Ref ref,
  LivePinTargetType targetType,
  String targetId,
  String commentId,
) {
  final uid = ref.watch(
    authControllerProvider.select((AuthUiState s) => s.user?.uid),
  );
  if (uid == null || uid.trim().isEmpty) {
    return Stream<int>.value(0);
  }
  final repo = ref.watch(communityRepositoryProvider);
  return repo.watchTargetCommentUserVote(
    targetType: targetType,
    targetId: targetId,
    commentId: commentId,
    uid: uid,
  );
}

/// Realtime follower count for an indie music/podcast creator.
@riverpod
Stream<int> creatorFollowCount(Ref ref, String artistId) {
  final repo = ref.watch(communityRepositoryProvider);
  return repo.watchCreatorFollowCount(artistId);
}

/// Realtime flag indicating whether the currently signed-in user follows
/// [artistId]. Always emits `false` for guests.
@riverpod
Stream<bool> isFollowingCreator(Ref ref, String artistId) {
  final uid = ref.watch(
    authControllerProvider.select((AuthUiState s) => s.user?.uid),
  );
  if (uid == null || uid.trim().isEmpty) {
    return Stream<bool>.value(false);
  }
  final repo = ref.watch(communityRepositoryProvider);
  return repo.watchIsFollowingCreator(followerUid: uid, artistId: artistId);
}

/// Realtime set of blocked user IDs for the current user (guest or signed-in).
///
/// Merges local Hive CE persistence with Firestore `users/{uid}/blocked_users`
/// when signed in so blocked authors stay hidden across app restarts.
@riverpod
Stream<Set<String>> blockedUserIds(Ref ref) {
  final uid = ref.watch(
    authControllerProvider.select((AuthUiState s) => s.user?.uid),
  );
  final repo = ref.watch(communityRepositoryProvider);
  return repo.watchBlockedUserIds(uid);
}

/// Realtime map of blocked user ID -> display name label for Manage/Unblock UI.
@riverpod
Stream<Map<String, String>> blockedUsersMap(Ref ref) {
  final uid = ref.watch(
    authControllerProvider.select((AuthUiState s) => s.user?.uid),
  );
  final repo = ref.watch(communityRepositoryProvider);
  return repo.watchBlockedUsers(uid);
}

/// Write actions for Live Pins, realtime comments, up/down voting, and creator
/// follows. Requires a signed-in [AppUser].
@riverpod
class CommunityActions extends _$CommunityActions {
  CommunityRepository get _repository => ref.read(communityRepositoryProvider);

  @override
  AsyncValue<void> build() => const AsyncData<void>(null);

  AppUser _requireUser() {
    final user = ref.read(authControllerProvider).user;
    if (user == null || user.uid.trim().isEmpty) {
      throw const CommunityAuthRequiredException();
    }
    return user;
  }

  /// Publishes a new shareable Live Pin to `live_pins/{livePinId}`.
  Future<LivePin> createLivePin({
    required LivePinTargetType targetType,
    required String targetId,
    required String title,
    required String subtitle,
    required String cityKey,
    required double lat,
    required double lng,
    String? previewImageUrl,
    required String initialComment,
  }) async {
    final user = _requireUser();
    state = const AsyncLoading<void>();
    try {
      final created = await _repository.createLivePin(
        targetType: targetType,
        targetId: targetId,
        title: title,
        subtitle: subtitle,
        cityKey: cityKey,
        lat: lat,
        lng: lng,
        previewImageUrl: previewImageUrl,
        creatorUid: user.uid,
        creatorName: user.displayName,
        initialComment: initialComment,
      );
      state = const AsyncData<void>(null);
      return created;
    } catch (error, stackTrace) {
      state = AsyncError<void>(error, stackTrace);
      rethrow;
    }
  }

  /// Adds a comment to either a shared Live Pin (`livePinId`) or a pin target
  /// (`targetType` + `targetId`).
  Future<PinComment> addComment({
    String? livePinId,
    LivePinTargetType? targetType,
    String? targetId,
    required String text,
  }) async {
    final user = _requireUser();
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Please enter a comment before posting.');
    }
    state = const AsyncLoading<void>();
    try {
      final PinComment comment;
      if (livePinId != null && livePinId.trim().isNotEmpty) {
        comment = await _repository.addLivePinComment(
          livePinId: livePinId,
          authorUid: user.uid,
          authorName: user.displayName,
          text: trimmed,
        );
      } else if (targetType != null &&
          targetId != null &&
          targetId.trim().isNotEmpty) {
        comment = await _repository.addTargetComment(
          targetType: targetType,
          targetId: targetId,
          authorUid: user.uid,
          authorName: user.displayName,
          text: trimmed,
        );
      } else {
        throw ArgumentError(
          'Either livePinId or (targetType + targetId) must be provided.',
        );
      }
      state = const AsyncData<void>(null);
      return comment;
    } catch (error, stackTrace) {
      state = AsyncError<void>(error, stackTrace);
      rethrow;
    }
  }

  /// Casts or toggles an upvote (`1`) or downvote (`-1`) on a comment.
  Future<void> voteComment({
    String? livePinId,
    LivePinTargetType? targetType,
    String? targetId,
    required String commentId,
    required int value,
  }) async {
    final user = _requireUser();
    if (livePinId != null && livePinId.trim().isNotEmpty) {
      await _repository.voteLivePinComment(
        livePinId: livePinId,
        commentId: commentId,
        uid: user.uid,
        value: value,
      );
      return;
    }
    if (targetType != null &&
        targetId != null &&
        targetId.trim().isNotEmpty) {
      await _repository.voteTargetComment(
        targetType: targetType,
        targetId: targetId,
        commentId: commentId,
        uid: user.uid,
        value: value,
      );
      return;
    }
    throw ArgumentError(
      'Either livePinId or (targetType + targetId) must be provided.',
    );
  }

  /// Follows or unfollows an indie creator. Returns `true` if now following.
  Future<bool> toggleFollow({
    required String artistId,
    required String artistName,
  }) async {
    final user = _requireUser();
    return _repository.toggleFollowCreator(
      followerUid: user.uid,
      artistId: artistId,
      artistName: artistName,
    );
  }

  /// Submits an Apple Guideline 1.2 UGC moderation report for a Live Pin or
  /// comment. Available to both guests and signed-in users.
  Future<void> reportContent({
    required String targetType,
    required String targetId,
    required ContentReportReason reason,
    String? details,
    String? reportedAuthorUid,
  }) async {
    state = const AsyncLoading<void>();
    try {
      await _repository.submitContentReport(
        targetType: targetType,
        targetId: targetId,
        reason: reason,
        details: details,
        reportedAuthorUid: reportedAuthorUid,
      );
      state = const AsyncData<void>(null);
    } catch (error, stackTrace) {
      state = AsyncError<void>(error, stackTrace);
      rethrow;
    }
  }

  /// Blocks [blockedUid] immediately (local Hive CE + Firestore when signed in)
  /// so all Live Pins and comments by that author disappear immediately.
  Future<void> blockUser({
    required String blockedUid,
    String? blockedName,
  }) async {
    final currentUid = ref.read(authControllerProvider).user?.uid;
    state = const AsyncLoading<void>();
    try {
      await _repository.blockUser(
        blockedUid: blockedUid,
        blockedName: blockedName,
        currentUid: currentUid,
      );
      state = const AsyncData<void>(null);
    } catch (error, stackTrace) {
      state = AsyncError<void>(error, stackTrace);
      rethrow;
    }
  }

  /// Unblocks [blockedUid] (local Hive CE + Firestore when signed in) and
  /// immediately restores their Live Pins and comments.
  Future<void> unblockUser({required String blockedUid}) async {
    final currentUid = ref.read(authControllerProvider).user?.uid;
    state = const AsyncLoading<void>();
    try {
      await _repository.unblockUser(
        blockedUid: blockedUid,
        currentUid: currentUid,
      );
      state = const AsyncData<void>(null);
    } catch (error, stackTrace) {
      state = AsyncError<void>(error, stackTrace);
      rethrow;
    }
  }
}
