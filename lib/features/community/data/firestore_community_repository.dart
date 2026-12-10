import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../../core/config/app_env.dart';
import '../../../core/services/firebase_bootstrap.dart';
import '../domain/community_models.dart';
import '../domain/community_repository.dart';

part 'firestore_community_repository.g.dart';

/// Firestore-backed [CommunityRepository] with realtime `snapshots()` streams
/// and a rich, reactive in-memory mock dataset when `AppEnv.useMockData` is
/// enabled or Firebase is unavailable (offline / widget tests).
class FirestoreCommunityRepository implements CommunityRepository {
  FirestoreCommunityRepository({
    FirebaseFirestore? firestore,
    DateTime Function()? clock,
    bool Function()? liveModeOverride,
    List<LivePin>? initialLivePins,
    Map<String, List<PinComment>>? initialLivePinComments,
    Map<String, List<PinComment>>? initialTargetComments,
    List<CreatorFollow>? initialFollows,
    Map<String, String>? initialBlockedUsers,
    String blockedUsersBoxName = defaultBlockedUsersBoxName,
    bool enableLocalHiveStorage = true,
  })  : _firestoreOverride = firestore,
        _clock = clock ?? _defaultUtcClock,
        _liveModeOverride = liveModeOverride,
        _blockedUsersBoxName = blockedUsersBoxName,
        _enableLocalHiveStorage = enableLocalHiveStorage {
    final anchor = DateTime.utc(2026, 12, 10, 14, 30);
    final seedPins = initialLivePins ?? _buildSeedLivePins(anchor);
    for (final pin in seedPins) {
      _mockLivePins[pin.id] = pin;
    }

    final seedPinComments =
        initialLivePinComments ?? _buildSeedLivePinComments(anchor);
    for (final entry in seedPinComments.entries) {
      _mockLivePinComments[entry.key] = List<PinComment>.of(entry.value);
    }

    final seedTargetComments =
        initialTargetComments ?? _buildSeedTargetComments(anchor);
    for (final entry in seedTargetComments.entries) {
      _mockTargetComments[entry.key] = List<PinComment>.of(entry.value);
    }

    final seedFollows = initialFollows ?? _buildSeedFollows(anchor);
    for (final follow in seedFollows) {
      _mockFollows[_followDocId(follow.followerUid, follow.artistId)] = follow;
    }

    if (initialBlockedUsers != null) {
      _localBlockedUsers.addAll(initialBlockedUsers);
    }
  }

  static DateTime _defaultUtcClock() => DateTime.now().toUtc();

  static const String livePinsCollection = 'live_pins';
  static const String pinCommentsCollection = 'pin_comments';
  static const String commentsSubcollection = 'comments';
  static const String votesSubcollection = 'votes';
  static const String creatorFollowsCollection = 'creator_follows';
  static const String contentReportsCollection = 'content_reports';
  static const String usersCollection = 'users';
  static const String blockedUsersSubcollection = 'blocked_users';
  static const String defaultBlockedUsersBoxName = 'blocked_users';

  static const Set<String> validReportTargetTypes = <String>{
    'live_pin',
    'comment',
  };

  static const int maxTitleLength = 200;
  static const int maxSubtitleLength = 300;
  static const int maxCityKeyLength = 100;
  static const int maxAuthorNameLength = 120;
  static const int maxCommentLength = 500;
  static const int maxPreviewUrlLength = 2000;
  static const int maxReportTargetIdLength = 160;
  static const int maxReportDetailsLength = 500;
  static const int maxUidLength = 128;

  final FirebaseFirestore? _firestoreOverride;
  final DateTime Function() _clock;
  final bool Function()? _liveModeOverride;
  final String _blockedUsersBoxName;
  final bool _enableLocalHiveStorage;
  final Uuid _uuid = const Uuid();

  final Map<String, LivePin> _mockLivePins = <String, LivePin>{};
  final Map<String, List<PinComment>> _mockLivePinComments =
      <String, List<PinComment>>{};
  final Map<String, List<PinComment>> _mockTargetComments =
      <String, List<PinComment>>{};
  final Map<String, int> _mockCommentVotes = <String, int>{};
  final Map<String, CreatorFollow> _mockFollows = <String, CreatorFollow>{};
  final List<ContentReport> _mockContentReports = <ContentReport>[];
  final Map<String, String> _localBlockedUsers = <String, String>{};
  final Set<String> _unblockedLocally = <String>{};
  Future<void>? _localBlockedHydration;

  final StreamController<void> _mockChanges =
      StreamController<void>.broadcast();
  final StreamController<void> _blockedChanges =
      StreamController<void>.broadcast();

  /// Read-only view of reports submitted while running in mock/offline mode.
  List<ContentReport> get mockSubmittedReports =>
      List<ContentReport>.unmodifiable(_mockContentReports);

  bool get _isLive =>
      _liveModeOverride?.call() ??
      (!AppEnv.useMockData && FirebaseBootstrap.isFirebaseReady);

  FirebaseFirestore get _db => _firestoreOverride ?? FirebaseFirestore.instance;

  void _notifyMockListeners() {
    if (!_mockChanges.isClosed) {
      _mockChanges.add(null);
    }
  }

  void _notifyBlockedListeners() {
    if (!_blockedChanges.isClosed) {
      _blockedChanges.add(null);
    }
  }

  void dispose() {
    if (!_mockChanges.isClosed) {
      unawaited(_mockChanges.close());
    }
    if (!_blockedChanges.isClosed) {
      unawaited(_blockedChanges.close());
    }
  }

  static String _followDocId(String followerUid, String artistId) =>
      '${followerUid.trim()}_${artistId.trim()}';

  static String _mockVoteKey(String scope, String commentId, String uid) =>
      '$scope::$commentId::$uid';

  static String _clampRequired(String raw, int maxLen, String fallback) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return fallback;
    if (trimmed.length <= maxLen) return trimmed;
    return trimmed.substring(0, maxLen);
  }

  static String _clampOptional(String raw, int maxLen) {
    final trimmed = raw.trim();
    if (trimmed.length <= maxLen) return trimmed;
    return trimmed.substring(0, maxLen);
  }

  static String? _sanitizePreviewUrl(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty || trimmed.length > maxPreviewUrlLength) {
      return null;
    }
    return trimmed;
  }

  static DateTime _parseDateTime(dynamic raw, DateTime fallback) {
    if (raw is Timestamp) return raw.toDate().toUtc();
    if (raw is DateTime) return raw.toUtc();
    if (raw is String && raw.trim().isNotEmpty) {
      return DateTime.tryParse(raw.trim())?.toUtc() ?? fallback;
    }
    if (raw is int) {
      return DateTime.fromMillisecondsSinceEpoch(raw, isUtc: true);
    }
    return fallback;
  }

  static LivePin? _livePinFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) return null;
    final now = DateTime.now().toUtc();
    final lat = (data['lat'] as num?)?.toDouble();
    final lng = (data['lng'] as num?)?.toDouble();
    if (lat == null || lng == null) return null;

    return LivePin(
      id: (data['id'] as String?)?.trim().isNotEmpty == true
          ? (data['id'] as String).trim()
          : doc.id,
      targetType: LivePinTargetTypeX.fromWireValue(
        data['targetType'] as String?,
      ),
      targetId: (data['targetId'] as String?) ?? '',
      title: (data['title'] as String?) ?? 'Live Community Pin',
      subtitle: (data['subtitle'] as String?) ?? '',
      cityKey: (data['cityKey'] as String?) ?? '',
      lat: lat,
      lng: lng,
      previewImageUrl: data['previewImageUrl'] as String?,
      creatorUid: (data['creatorUid'] as String?) ?? '',
      creatorName: (data['creatorName'] as String?) ?? 'Community Member',
      initialComment: (data['initialComment'] as String?) ?? '',
      commentCount: ((data['commentCount'] as num?)?.toInt() ?? 0).clamp(
        0,
        1 << 30,
      ),
      upvotes: ((data['upvotes'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30),
      downvotes: ((data['downvotes'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30),
      isRedacted: data['isRedacted'] == true,
      createdAt: _parseDateTime(data['createdAt'], now),
      lastActivityAt: _parseDateTime(data['lastActivityAt'], now),
    );
  }

  static PinComment? _commentFromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    if (data == null) return null;
    final text = (data['text'] as String?)?.trim() ?? '';
    if (text.isEmpty) return null;
    final now = DateTime.now().toUtc();
    return PinComment(
      id: (data['id'] as String?)?.trim().isNotEmpty == true
          ? (data['id'] as String).trim()
          : doc.id,
      authorUid: (data['authorUid'] as String?) ?? '',
      authorName: (data['authorName'] as String?) ?? 'Community Member',
      text: text,
      upvotes: ((data['upvotes'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30),
      downvotes: ((data['downvotes'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30),
      createdAt: _parseDateTime(data['createdAt'], now),
    );
  }

  @override
  Stream<List<LivePin>> watchLivePins({LivePinTargetType? targetType}) {
    if (_isLive) {
      Query<Map<String, dynamic>> query = _db
          .collection(livePinsCollection)
          .orderBy('lastActivityAt', descending: true)
          .limit(60);
      if (targetType != null) {
        query = _db
            .collection(livePinsCollection)
            .where('targetType', isEqualTo: targetType.wireValue)
            .orderBy('lastActivityAt', descending: true)
            .limit(60);
      }
      return query.snapshots().map((snapshot) {
        return snapshot.docs
            .map(_livePinFromDoc)
            .whereType<LivePin>()
            .toList(growable: false);
      });
    }

    return _watchMock<List<LivePin>>(() {
      final list = _mockLivePins.values.where((pin) {
        if (targetType != null && pin.targetType != targetType) {
          return false;
        }
        return true;
      }).toList()
        ..sort((a, b) => b.lastActivityAt.compareTo(a.lastActivityAt));
      return list;
    });
  }

  @override
  Stream<LivePin?> watchLivePin(String livePinId) {
    final trimmed = livePinId.trim();
    if (_isLive) {
      return _db
          .collection(livePinsCollection)
          .doc(trimmed)
          .snapshots()
          .map(_livePinFromDoc);
    }
    return _watchMock<LivePin?>(() => _mockLivePins[trimmed]);
  }

  @override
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
  }) async {
    final now = _clock().toUtc();
    final safeUid = creatorUid.trim();
    if (safeUid.isEmpty) {
      throw ArgumentError('Sign in is required to share a Live Pin.');
    }

    final safeTargetId = _clampRequired(targetId, 200, 'pin');
    final safeTitle = _clampRequired(title, maxTitleLength, 'Live Pin');
    final safeSubtitle = _clampOptional(subtitle, maxSubtitleLength);
    final safeCityKey = _clampOptional(cityKey, maxCityKeyLength);
    final safeCreatorName = _clampRequired(
      creatorName,
      maxAuthorNameLength,
      'Community Member',
    );
    final safeComment = _clampOptional(initialComment, maxCommentLength);
    final safePreview = _sanitizePreviewUrl(previewImageUrl);

    final id = _isLive
        ? _db.collection(livePinsCollection).doc().id
        : 'lp-${_uuid.v4().substring(0, 8)}';

    final pin = LivePin(
      id: id,
      targetType: targetType,
      targetId: safeTargetId,
      title: safeTitle,
      subtitle: safeSubtitle,
      cityKey: safeCityKey,
      lat: lat.clamp(-90.0, 90.0),
      lng: lng.clamp(-180.0, 180.0),
      previewImageUrl: safePreview,
      creatorUid: safeUid,
      creatorName: safeCreatorName,
      initialComment: safeComment,
      commentCount: 0,
      upvotes: 0,
      downvotes: 0,
      isRedacted: false,
      createdAt: now,
      lastActivityAt: now,
    );

    if (_isLive) {
      await _db.collection(livePinsCollection).doc(id).set(<String, dynamic>{
        'id': pin.id,
        'targetType': pin.targetType.wireValue,
        'targetId': pin.targetId,
        'title': pin.title,
        'subtitle': pin.subtitle,
        'cityKey': pin.cityKey,
        'lat': pin.lat,
        'lng': pin.lng,
        'previewImageUrl': pin.previewImageUrl,
        'creatorUid': pin.creatorUid,
        'creatorName': pin.creatorName,
        'initialComment': pin.initialComment,
        'commentCount': 0,
        'upvotes': 0,
        'downvotes': 0,
        'isRedacted': false,
        'createdAt': Timestamp.fromDate(now),
        'lastActivityAt': Timestamp.fromDate(now),
      });
      return pin;
    }

    _mockLivePins[pin.id] = pin;
    _mockLivePinComments.putIfAbsent(pin.id, () => <PinComment>[]);
    _notifyMockListeners();
    return pin;
  }

  @override
  Stream<List<PinComment>> watchLivePinComments(String livePinId) {
    final trimmed = livePinId.trim();
    if (_isLive) {
      return _db
          .collection(livePinsCollection)
          .doc(trimmed)
          .collection(commentsSubcollection)
          .orderBy('createdAt', descending: false)
          .limit(200)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map(_commentFromDoc)
            .whereType<PinComment>()
            .toList(growable: false);
      });
    }

    return _watchMock<List<PinComment>>(() {
      final list = List<PinComment>.of(
        _mockLivePinComments[trimmed] ?? const <PinComment>[],
      )..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return list;
    });
  }

  @override
  Stream<List<PinComment>> watchTargetComments({
    required LivePinTargetType targetType,
    required String targetId,
  }) {
    final targetKey = targetType.targetKey(targetId);
    if (_isLive) {
      return _db
          .collection(pinCommentsCollection)
          .doc(targetKey)
          .collection(commentsSubcollection)
          .orderBy('createdAt', descending: false)
          .limit(200)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map(_commentFromDoc)
            .whereType<PinComment>()
            .toList(growable: false);
      });
    }

    return _watchMock<List<PinComment>>(() {
      final list = List<PinComment>.of(
        _mockTargetComments[targetKey] ?? const <PinComment>[],
      )..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return list;
    });
  }

  @override
  Future<PinComment> addLivePinComment({
    required String livePinId,
    required String authorUid,
    required String authorName,
    required String text,
  }) async {
    final trimmedPinId = livePinId.trim();
    final safeUid = authorUid.trim();
    final safeText = _clampOptional(text, maxCommentLength);
    if (safeUid.isEmpty) {
      throw ArgumentError('Sign in is required to post a comment.');
    }
    if (safeText.isEmpty) {
      throw ArgumentError('Comment cannot be empty.');
    }

    final safeAuthorName = _clampRequired(
      authorName,
      maxAuthorNameLength,
      'Community Member',
    );
    final now = _clock().toUtc();

    if (_isLive) {
      final pinRef = _db.collection(livePinsCollection).doc(trimmedPinId);
      final commentRef = pinRef.collection(commentsSubcollection).doc();
      final comment = PinComment(
        id: commentRef.id,
        authorUid: safeUid,
        authorName: safeAuthorName,
        text: safeText,
        upvotes: 0,
        downvotes: 0,
        createdAt: now,
      );

      await commentRef.set(<String, dynamic>{
        'id': comment.id,
        'authorUid': comment.authorUid,
        'authorName': comment.authorName,
        'text': comment.text,
        'upvotes': 0,
        'downvotes': 0,
        'createdAt': Timestamp.fromDate(now),
      });

      await _db.runTransaction<void>((transaction) async {
        final pinSnap = await transaction.get(pinRef);
        if (!pinSnap.exists) return;
        final currentCount =
            ((pinSnap.data()?['commentCount'] as num?)?.toInt() ?? 0)
                .clamp(0, 1 << 30);
        transaction.update(pinRef, <String, dynamic>{
          'commentCount': currentCount + 1,
          'lastActivityAt': Timestamp.fromDate(now),
        });
      });

      return comment;
    }

    final comment = PinComment(
      id: 'cmt-${_uuid.v4().substring(0, 8)}',
      authorUid: safeUid,
      authorName: safeAuthorName,
      text: safeText,
      upvotes: 0,
      downvotes: 0,
      createdAt: now,
    );
    final list = _mockLivePinComments.putIfAbsent(
      trimmedPinId,
      () => <PinComment>[],
    );
    list.add(comment);

    final existingPin = _mockLivePins[trimmedPinId];
    if (existingPin != null) {
      _mockLivePins[trimmedPinId] = existingPin.copyWith(
        commentCount: existingPin.commentCount + 1,
        lastActivityAt: now,
      );
    }
    _notifyMockListeners();
    return comment;
  }

  @override
  Future<PinComment> addTargetComment({
    required LivePinTargetType targetType,
    required String targetId,
    required String authorUid,
    required String authorName,
    required String text,
  }) async {
    final targetKey = targetType.targetKey(targetId);
    final safeUid = authorUid.trim();
    final safeText = _clampOptional(text, maxCommentLength);
    if (safeUid.isEmpty) {
      throw ArgumentError('Sign in is required to post a comment.');
    }
    if (safeText.isEmpty) {
      throw ArgumentError('Comment cannot be empty.');
    }

    final safeAuthorName = _clampRequired(
      authorName,
      maxAuthorNameLength,
      'Community Member',
    );
    final now = _clock().toUtc();

    if (_isLive) {
      final commentRef = _db
          .collection(pinCommentsCollection)
          .doc(targetKey)
          .collection(commentsSubcollection)
          .doc();
      final comment = PinComment(
        id: commentRef.id,
        authorUid: safeUid,
        authorName: safeAuthorName,
        text: safeText,
        upvotes: 0,
        downvotes: 0,
        createdAt: now,
      );
      await commentRef.set(<String, dynamic>{
        'id': comment.id,
        'authorUid': comment.authorUid,
        'authorName': comment.authorName,
        'text': comment.text,
        'upvotes': 0,
        'downvotes': 0,
        'createdAt': Timestamp.fromDate(now),
      });
      return comment;
    }

    final comment = PinComment(
      id: 'tcmt-${_uuid.v4().substring(0, 8)}',
      authorUid: safeUid,
      authorName: safeAuthorName,
      text: safeText,
      upvotes: 0,
      downvotes: 0,
      createdAt: now,
    );
    final list = _mockTargetComments.putIfAbsent(
      targetKey,
      () => <PinComment>[],
    );
    list.add(comment);
    _notifyMockListeners();
    return comment;
  }

  @override
  Future<void> voteLivePinComment({
    required String livePinId,
    required String commentId,
    required String uid,
    required int value,
  }) async {
    if (value != 1 && value != -1) {
      throw ArgumentError('Vote value must be 1 or -1.');
    }
    final safeUid = uid.trim();
    if (safeUid.isEmpty) {
      throw ArgumentError('Sign in is required to vote.');
    }
    final trimmedPinId = livePinId.trim();
    final trimmedCommentId = commentId.trim();

    if (_isLive) {
      final commentRef = _db
          .collection(livePinsCollection)
          .doc(trimmedPinId)
          .collection(commentsSubcollection)
          .doc(trimmedCommentId);
      await _applyFirestoreVoteTransaction(
        commentRef: commentRef,
        uid: safeUid,
        value: value,
      );
      return;
    }

    _applyMockVote(
      comments: _mockLivePinComments[trimmedPinId],
      scope: 'lp:$trimmedPinId',
      commentId: trimmedCommentId,
      uid: safeUid,
      value: value,
    );
  }

  @override
  Future<void> voteTargetComment({
    required LivePinTargetType targetType,
    required String targetId,
    required String commentId,
    required String uid,
    required int value,
  }) async {
    if (value != 1 && value != -1) {
      throw ArgumentError('Vote value must be 1 or -1.');
    }
    final safeUid = uid.trim();
    if (safeUid.isEmpty) {
      throw ArgumentError('Sign in is required to vote.');
    }
    final targetKey = targetType.targetKey(targetId);
    final trimmedCommentId = commentId.trim();

    if (_isLive) {
      final commentRef = _db
          .collection(pinCommentsCollection)
          .doc(targetKey)
          .collection(commentsSubcollection)
          .doc(trimmedCommentId);
      await _applyFirestoreVoteTransaction(
        commentRef: commentRef,
        uid: safeUid,
        value: value,
      );
      return;
    }

    _applyMockVote(
      comments: _mockTargetComments[targetKey],
      scope: 'target:$targetKey',
      commentId: trimmedCommentId,
      uid: safeUid,
      value: value,
    );
  }

  Future<void> _applyFirestoreVoteTransaction({
    required DocumentReference<Map<String, dynamic>> commentRef,
    required String uid,
    required int value,
  }) async {
    final voteRef = commentRef.collection(votesSubcollection).doc(uid);
    await _db.runTransaction<void>((transaction) async {
      final commentSnap = await transaction.get(commentRef);
      if (!commentSnap.exists) return;
      final voteSnap = await transaction.get(voteRef);

      final prevValue =
          voteSnap.exists ? (voteSnap.data()?['value'] as num?)?.toInt() ?? 0 : 0;
      final nextValue = prevValue == value ? 0 : value;

      int upvotes = ((commentSnap.data()?['upvotes'] as num?)?.toInt() ?? 0)
          .clamp(0, 1 << 30);
      int downvotes = ((commentSnap.data()?['downvotes'] as num?)?.toInt() ?? 0)
          .clamp(0, 1 << 30);

      if (prevValue == 1 && upvotes > 0) upvotes -= 1;
      if (prevValue == -1 && downvotes > 0) downvotes -= 1;
      if (nextValue == 1) upvotes += 1;
      if (nextValue == -1) downvotes += 1;

      if (nextValue == 0) {
        transaction.delete(voteRef);
      } else {
        transaction.set(voteRef, <String, dynamic>{'value': nextValue});
      }
      transaction.update(commentRef, <String, dynamic>{
        'upvotes': upvotes,
        'downvotes': downvotes,
      });
    });
  }

  void _applyMockVote({
    required List<PinComment>? comments,
    required String scope,
    required String commentId,
    required String uid,
    required int value,
  }) {
    if (comments == null) return;
    final idx = comments.indexWhere((c) => c.id == commentId);
    if (idx < 0) return;

    final voteKey = _mockVoteKey(scope, commentId, uid);
    final prevValue = _mockCommentVotes[voteKey] ?? 0;
    final nextValue = prevValue == value ? 0 : value;

    var upvotes = comments[idx].upvotes;
    var downvotes = comments[idx].downvotes;
    if (prevValue == 1 && upvotes > 0) upvotes -= 1;
    if (prevValue == -1 && downvotes > 0) downvotes -= 1;
    if (nextValue == 1) upvotes += 1;
    if (nextValue == -1) downvotes += 1;

    if (nextValue == 0) {
      _mockCommentVotes.remove(voteKey);
    } else {
      _mockCommentVotes[voteKey] = nextValue;
    }

    comments[idx] = comments[idx].copyWith(
      upvotes: upvotes,
      downvotes: downvotes,
    );
    _notifyMockListeners();
  }

  @override
  Stream<int> watchLivePinCommentUserVote({
    required String livePinId,
    required String commentId,
    required String uid,
  }) {
    final safeUid = uid.trim();
    if (safeUid.isEmpty) return Stream<int>.value(0);
    final trimmedPinId = livePinId.trim();
    final trimmedCommentId = commentId.trim();

    if (_isLive) {
      return _db
          .collection(livePinsCollection)
          .doc(trimmedPinId)
          .collection(commentsSubcollection)
          .doc(trimmedCommentId)
          .collection(votesSubcollection)
          .doc(safeUid)
          .snapshots()
          .map((snap) {
        if (!snap.exists) return 0;
        return (snap.data()?['value'] as num?)?.toInt() ?? 0;
      });
    }

    final key = _mockVoteKey('lp:$trimmedPinId', trimmedCommentId, safeUid);
    return _watchMock<int>(() => _mockCommentVotes[key] ?? 0);
  }

  @override
  Stream<int> watchTargetCommentUserVote({
    required LivePinTargetType targetType,
    required String targetId,
    required String commentId,
    required String uid,
  }) {
    final safeUid = uid.trim();
    if (safeUid.isEmpty) return Stream<int>.value(0);
    final targetKey = targetType.targetKey(targetId);
    final trimmedCommentId = commentId.trim();

    if (_isLive) {
      return _db
          .collection(pinCommentsCollection)
          .doc(targetKey)
          .collection(commentsSubcollection)
          .doc(trimmedCommentId)
          .collection(votesSubcollection)
          .doc(safeUid)
          .snapshots()
          .map((snap) {
        if (!snap.exists) return 0;
        return (snap.data()?['value'] as num?)?.toInt() ?? 0;
      });
    }

    final key = _mockVoteKey('target:$targetKey', trimmedCommentId, safeUid);
    return _watchMock<int>(() => _mockCommentVotes[key] ?? 0);
  }

  @override
  Stream<int> watchCreatorFollowCount(String artistId) {
    final trimmedArtist = artistId.trim();
    if (trimmedArtist.isEmpty) return Stream<int>.value(0);
    if (_isLive) {
      return _db
          .collection(creatorFollowsCollection)
          .where('artistId', isEqualTo: trimmedArtist)
          .snapshots()
          .map((snapshot) => snapshot.docs.length);
    }

    return _watchMock<int>(() {
      return _mockFollows.values
          .where((f) => f.artistId == trimmedArtist)
          .length;
    });
  }

  @override
  Stream<bool> watchIsFollowingCreator({
    required String followerUid,
    required String artistId,
  }) {
    final safeUid = followerUid.trim();
    final safeArtist = artistId.trim();
    if (safeUid.isEmpty || safeArtist.isEmpty) {
      return Stream<bool>.value(false);
    }
    final docId = _followDocId(safeUid, safeArtist);
    if (_isLive) {
      return _db
          .collection(creatorFollowsCollection)
          .doc(docId)
          .snapshots()
          .map((snap) => snap.exists);
    }
    return _watchMock<bool>(() => _mockFollows.containsKey(docId));
  }

  @override
  Future<bool> toggleFollowCreator({
    required String followerUid,
    required String artistId,
    required String artistName,
  }) async {
    final safeUid = followerUid.trim();
    final safeArtist = _clampRequired(artistId, 200, '');
    if (safeUid.isEmpty || safeArtist.isEmpty) {
      throw ArgumentError('Sign in is required to follow creators.');
    }
    final safeArtistName = _clampRequired(
      artistName,
      maxAuthorNameLength,
      'Indie Creator',
    );
    final docId = _followDocId(safeUid, safeArtist);
    final now = _clock().toUtc();

    if (_isLive) {
      final docRef = _db.collection(creatorFollowsCollection).doc(docId);
      final existing = await docRef.get();
      if (existing.exists) {
        await docRef.delete();
        return false;
      }
      await docRef.set(<String, dynamic>{
        'followerUid': safeUid,
        'artistId': safeArtist,
        'artistName': safeArtistName,
        'createdAt': Timestamp.fromDate(now),
      });
      return true;
    }

    if (_mockFollows.containsKey(docId)) {
      _mockFollows.remove(docId);
      _notifyMockListeners();
      return false;
    }

    _mockFollows[docId] = CreatorFollow(
      followerUid: safeUid,
      artistId: safeArtist,
      artistName: safeArtistName,
      createdAt: now,
    );
    _notifyMockListeners();
    return true;
  }

  Future<Box<dynamic>?> _openBlockedUsersBox() async {
    if (!_enableLocalHiveStorage) return null;
    try {
      return Hive.isBoxOpen(_blockedUsersBoxName)
          ? Hive.box<dynamic>(_blockedUsersBoxName)
          : await Hive.openBox<dynamic>(_blockedUsersBoxName);
    } catch (_) {
      // Hive may not be initialized in headless unit/widget tests; stay in-memory.
      return null;
    }
  }

  Future<void> _ensureLocalBlockedHydrated() {
    return _localBlockedHydration ??= _hydrateLocalBlockedUsers();
  }

  Future<void> _hydrateLocalBlockedUsers() async {
    final box = await _openBlockedUsersBox();
    if (box == null) return;
    var changed = false;
    for (final dynamic rawKey in box.keys) {
      if (rawKey is! String) continue;
      final uid = rawKey.trim();
      if (uid.isEmpty || _unblockedLocally.contains(uid)) continue;
      if (!_localBlockedUsers.containsKey(uid)) {
        final dynamic rawVal = box.get(rawKey);
        final String label = rawVal is String ? rawVal.trim() : '';
        _localBlockedUsers[uid] = label;
        changed = true;
      }
    }
    if (changed) {
      _notifyBlockedListeners();
    }
  }

  @override
  Future<void> submitContentReport({
    required String targetType,
    required String targetId,
    required ContentReportReason reason,
    String? details,
    String? reportedAuthorUid,
  }) async {
    final safeTargetType = targetType.trim().toLowerCase();
    if (!validReportTargetTypes.contains(safeTargetType)) {
      throw ArgumentError(
        "targetType must be 'live_pin' or 'comment'.",
      );
    }
    final trimmedTargetId = targetId.trim();
    if (trimmedTargetId.isEmpty) {
      throw ArgumentError('targetId cannot be empty.');
    }
    final safeTargetId = trimmedTargetId.length <= maxReportTargetIdLength
        ? trimmedTargetId
        : trimmedTargetId.substring(0, maxReportTargetIdLength);

    final trimmedDetails = (details ?? '').trim();
    final String? safeDetails = trimmedDetails.isEmpty
        ? null
        : _clampOptional(trimmedDetails, maxReportDetailsLength);

    final trimmedAuthor = (reportedAuthorUid ?? '').trim();
    final String? safeReportedAuthorUid = trimmedAuthor.isEmpty
        ? null
        : _clampOptional(trimmedAuthor, maxUidLength);

    final now = _clock().toUtc();

    if (_isLive) {
      await _db.collection(contentReportsCollection).add(<String, dynamic>{
        'targetType': safeTargetType,
        'targetId': safeTargetId,
        'reason': reason.wireValue,
        'details': ?safeDetails,
        'reportedAuthorUid': ?safeReportedAuthorUid,
        'status': 'pending_review',
        'createdAt': Timestamp.fromDate(now),
      });
      return;
    }

    _mockContentReports.add(
      ContentReport(
        id: 'rep-${_uuid.v4().substring(0, 8)}',
        targetType: safeTargetType,
        targetId: safeTargetId,
        reason: reason,
        details: safeDetails,
        reportedAuthorUid: safeReportedAuthorUid,
        createdAt: now,
      ),
    );
  }

  @override
  Stream<Set<String>> watchBlockedUserIds(String? currentUid) {
    return watchBlockedUsers(currentUid)
        .map((Map<String, String> entries) => Set<String>.unmodifiable(entries.keys));
  }

  @override
  Stream<Map<String, String>> watchBlockedUsers(String? currentUid) {
    final safeCurrentUid = (currentUid ?? '').trim();
    late final StreamController<Map<String, String>> controller;
    StreamSubscription<void>? localSub;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? remoteSub;
    Map<String, String> remoteBlocked = const <String, String>{};

    void emitMerged() {
      if (controller.isClosed) return;
      final merged = <String, String>{...remoteBlocked};
      for (final entry in _localBlockedUsers.entries) {
        final existingLabel = merged[entry.key] ?? '';
        merged[entry.key] =
            entry.value.isNotEmpty ? entry.value : existingLabel;
      }
      controller.add(Map<String, String>.unmodifiable(merged));
    }

    controller = StreamController<Map<String, String>>(
      onListen: () {
        emitMerged();
        unawaited(_ensureLocalBlockedHydrated().then((_) => emitMerged()));

        localSub = _blockedChanges.stream.listen((_) => emitMerged());

        if (_isLive && safeCurrentUid.isNotEmpty) {
          remoteSub = _db
              .collection(usersCollection)
              .doc(safeCurrentUid)
              .collection(blockedUsersSubcollection)
              .snapshots()
              .listen(
            (QuerySnapshot<Map<String, dynamic>> snapshot) {
              final nextRemote = <String, String>{};
              for (final doc in snapshot.docs) {
                final data = doc.data();
                final uid = ((data['blockedUid'] as String?) ?? doc.id).trim();
                if (uid.isEmpty) continue;
                final name = ((data['blockedName'] as String?) ?? '').trim();
                nextRemote[uid] = name;
              }
              remoteBlocked = nextRemote;
              emitMerged();
            },
            onError: (_) {
              // Keep local blocked list active if Firestore is offline.
            },
          );
        }
      },
      onCancel: () async {
        await localSub?.cancel();
        await remoteSub?.cancel();
      },
    );

    return controller.stream;
  }

  @override
  Future<void> blockUser({
    required String blockedUid,
    String? blockedName,
    String? currentUid,
  }) async {
    final safeBlockedUid = _clampOptional(blockedUid, maxUidLength);
    if (safeBlockedUid.isEmpty) {
      throw ArgumentError('blockedUid cannot be empty.');
    }
    final safeCurrentUid = (currentUid ?? '').trim();
    if (safeCurrentUid.isNotEmpty && safeCurrentUid == safeBlockedUid) {
      throw ArgumentError('You cannot block yourself.');
    }
    final safeBlockedName = _clampOptional(
      blockedName ?? '',
      maxAuthorNameLength,
    );

    _unblockedLocally.remove(safeBlockedUid);
    _localBlockedUsers[safeBlockedUid] = safeBlockedName;
    _notifyBlockedListeners();

    await _ensureLocalBlockedHydrated();
    final box = await _openBlockedUsersBox();
    if (box != null) {
      try {
        await box.put(safeBlockedUid, safeBlockedName);
      } catch (_) {
        // Non-fatal in headless/read-only environments.
      }
    }

    if (_isLive && safeCurrentUid.isNotEmpty) {
      final now = _clock().toUtc();
      final docRef = _db
          .collection(usersCollection)
          .doc(safeCurrentUid)
          .collection(blockedUsersSubcollection)
          .doc(safeBlockedUid);
      final existing = await docRef.get();
      if (!existing.exists) {
        await docRef.set(<String, dynamic>{
          'blockedUid': safeBlockedUid,
          if (safeBlockedName.isNotEmpty) 'blockedName': safeBlockedName,
          'createdAt': Timestamp.fromDate(now),
        });
      }
    }
  }

  @override
  Future<void> unblockUser({
    required String blockedUid,
    String? currentUid,
  }) async {
    final safeBlockedUid = blockedUid.trim();
    if (safeBlockedUid.isEmpty) return;

    _unblockedLocally.add(safeBlockedUid);
    _localBlockedUsers.remove(safeBlockedUid);
    _notifyBlockedListeners();

    await _ensureLocalBlockedHydrated();
    final box = await _openBlockedUsersBox();
    if (box != null) {
      try {
        await box.delete(safeBlockedUid);
      } catch (_) {
        // Non-fatal in headless/read-only environments.
      }
    }

    final safeCurrentUid = (currentUid ?? '').trim();
    if (_isLive && safeCurrentUid.isNotEmpty) {
      await _db
          .collection(usersCollection)
          .doc(safeCurrentUid)
          .collection(blockedUsersSubcollection)
          .doc(safeBlockedUid)
          .delete();
    }
  }

  Stream<T> _watchMock<T>(T Function() compute) async* {
    yield compute();
    await for (final _ in _mockChanges.stream) {
      yield compute();
    }
  }

  static List<LivePin> _buildSeedLivePins(DateTime anchor) {
    return <LivePin>[
      LivePin(
        id: 'lp-atl-arrest-001',
        targetType: LivePinTargetType.incident,
        targetId: 'inc-atl-001',
        title: 'Commercial Armed Robbery (Alleged)',
        subtitle: '1040 Peachtree St NE • Midtown Atlanta, GA',
        cityKey: 'atlanta',
        lat: 33.7834,
        lng: -84.3832,
        creatorUid: 'seed-user-maya',
        creatorName: 'Maya R. (Midtown)',
        initialComment:
            'Heads up near 10th & Peachtree — police had the corner taped off earlier. Anyone nearby see if the block reopened?',
        commentCount: 2,
        upvotes: 14,
        downvotes: 1,
        isRedacted: false,
        createdAt: anchor.subtract(const Duration(minutes: 42)),
        lastActivityAt: anchor.subtract(const Duration(minutes: 8)),
      ),
      LivePin(
        id: 'lp-atl-track-001',
        targetType: LivePinTargetType.track,
        targetId: 'trk-atl-001',
        title: 'Midnight on I-285 (Indie Mix)',
        subtitle: 'Peachtree Noir • Southern Hip-Hop • Atlanta, GA',
        cityKey: 'atlanta',
        lat: 33.7756,
        lng: -84.3963,
        creatorUid: 'artist-peachtree-noir',
        creatorName: 'Peachtree Noir',
        initialComment:
            'Just dropped this 100% indie night-drive cut for Atlanta ZIP 30308. Tap in and drop your honest feedback below!',
        commentCount: 2,
        upvotes: 29,
        downvotes: 0,
        isRedacted: false,
        createdAt: anchor.subtract(const Duration(hours: 1, minutes: 20)),
        lastActivityAt: anchor.subtract(const Duration(minutes: 14)),
      ),
      LivePin(
        id: 'lp-vegas-memorial-001',
        targetType: LivePinTargetType.memorial,
        targetId: 'mem-tupac-vegas',
        title: 'Tupac Shakur (2Pac) Memorial',
        subtitle: 'E Flamingo Rd & Koval Ln • Las Vegas, NV',
        cityKey: 'las_vegas',
        lat: 36.1147,
        lng: -115.1636,
        creatorUid: 'seed-user-dre',
        creatorName: 'Dre Westside',
        initialComment:
            'Stopped by Flamingo & Koval tonight to pay respects. Still one of the most iconic cultural landmarks in hip-hop history.',
        commentCount: 1,
        upvotes: 41,
        downvotes: 0,
        isRedacted: false,
        createdAt: anchor.subtract(const Duration(hours: 3)),
        lastActivityAt: anchor.subtract(const Duration(minutes: 31)),
      ),
    ];
  }

  static Map<String, List<PinComment>> _buildSeedLivePinComments(
    DateTime anchor,
  ) {
    return <String, List<PinComment>>{
      'lp-atl-arrest-001': <PinComment>[
        PinComment(
          id: 'cmt-seed-1',
          authorUid: 'seed-user-devon',
          authorName: 'Devon T.',
          text:
              'Just drove past Peachtree & 11th — lanes are clear now and the market lights are back on.',
          upvotes: 9,
          downvotes: 0,
          createdAt: anchor.subtract(const Duration(minutes: 25)),
        ),
        PinComment(
          id: 'cmt-seed-2',
          authorUid: 'seed-user-elena',
          authorName: 'Elena M.',
          text:
              'Appreciate the live update! Remember this is an alleged public booking record until the courts decide.',
          upvotes: 6,
          downvotes: 1,
          createdAt: anchor.subtract(const Duration(minutes: 8)),
        ),
      ],
      'lp-atl-track-001': <PinComment>[
        PinComment(
          id: 'cmt-seed-3',
          authorUid: 'seed-user-marcus',
          authorName: 'Marcus ATL',
          text:
              'That bassline hits crazy on the I-285 late-night cruise. Instant follow.',
          upvotes: 12,
          downvotes: 0,
          createdAt: anchor.subtract(const Duration(minutes: 45)),
        ),
        PinComment(
          id: 'cmt-seed-4',
          authorUid: 'seed-user-nia',
          authorName: 'Nia Sounds',
          text: 'Mixing is super clean — drop the next tape in Savannah too!',
          upvotes: 7,
          downvotes: 0,
          createdAt: anchor.subtract(const Duration(minutes: 14)),
        ),
      ],
      'lp-vegas-memorial-001': <PinComment>[
        PinComment(
          id: 'cmt-seed-5',
          authorUid: 'seed-user-chris',
          authorName: 'Chris K.',
          text:
              'Respect forever. Love that the 3D flyover lets you see the whole intersection context.',
          upvotes: 18,
          downvotes: 0,
          createdAt: anchor.subtract(const Duration(minutes: 31)),
        ),
      ],
    };
  }

  static Map<String, List<PinComment>> _buildSeedTargetComments(DateTime anchor) {
    return <String, List<PinComment>>{
      'incident_inc-atl-001': <PinComment>[
        PinComment(
          id: 'tcmt-inc-1',
          authorUid: 'seed-user-maya',
          authorName: 'Maya R.',
          text:
              'Neighbors confirmed Zone 5 units responded quickly on Peachtree St NE.',
          upvotes: 5,
          downvotes: 0,
          createdAt: anchor.subtract(const Duration(minutes: 50)),
        ),
      ],
      'track_trk-atl-001': <PinComment>[
        PinComment(
          id: 'tcmt-trk-1',
          authorUid: 'seed-user-marcus',
          authorName: 'Marcus ATL',
          text: 'Heavy rotation on the Westside tonight!',
          upvotes: 8,
          downvotes: 0,
          createdAt: anchor.subtract(const Duration(minutes: 35)),
        ),
      ],
      'memorial_mem-tupac-vegas': <PinComment>[
        PinComment(
          id: 'tcmt-mem-1',
          authorUid: 'seed-user-dre',
          authorName: 'Dre Westside',
          text: 'Rest in power 2Pac. Always visit this corner when in Vegas.',
          upvotes: 22,
          downvotes: 0,
          createdAt: anchor.subtract(const Duration(hours: 2)),
        ),
      ],
    };
  }

  static List<CreatorFollow> _buildSeedFollows(DateTime anchor) {
    return <CreatorFollow>[
      CreatorFollow(
        followerUid: 'seed-fan-1',
        artistId: 'artist-peachtree-noir',
        artistName: 'Peachtree Noir',
        createdAt: anchor.subtract(const Duration(days: 3)),
      ),
      CreatorFollow(
        followerUid: 'seed-fan-2',
        artistId: 'artist-peachtree-noir',
        artistName: 'Peachtree Noir',
        createdAt: anchor.subtract(const Duration(days: 2)),
      ),
      CreatorFollow(
        followerUid: 'seed-fan-3',
        artistId: 'artist-peachtree-noir',
        artistName: 'Peachtree Noir',
        createdAt: anchor.subtract(const Duration(days: 1)),
      ),
      CreatorFollow(
        followerUid: 'seed-fan-1',
        artistId: 'artist-zone6-synth',
        artistName: 'Kora & The BeltLine',
        createdAt: anchor.subtract(const Duration(days: 1)),
      ),
      CreatorFollow(
        followerUid: 'seed-fan-2',
        artistId: 'artist-lakefront-pulse',
        artistName: 'Lakefront Pulse',
        createdAt: anchor.subtract(const Duration(hours: 12)),
      ),
    ];
  }
}

@Riverpod(keepAlive: true)
CommunityRepository communityRepository(Ref ref) {
  final repo = FirestoreCommunityRepository();
  ref.onDispose(repo.dispose);
  return repo;
}
