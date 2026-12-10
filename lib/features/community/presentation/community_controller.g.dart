// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'community_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$livePinsStreamHash() => r'9458e1892ab4a6988e650f1693429320671477c0';

/// Realtime stream of active Live Pins ordered by `lastActivityAt` descending.
///
/// Copied from [livePinsStream].
@ProviderFor(livePinsStream)
final livePinsStreamProvider =
    AutoDisposeStreamProvider<List<LivePin>>.internal(
      livePinsStream,
      name: r'livePinsStreamProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$livePinsStreamHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef LivePinsStreamRef = AutoDisposeStreamProviderRef<List<LivePin>>;
String _$livePinCommentsHash() => r'651ec23352801fb171d5349d3af83ed0075a5aea';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// Realtime stream of comments on a specific shared Live Pin thread.
///
/// Copied from [livePinComments].
@ProviderFor(livePinComments)
const livePinCommentsProvider = LivePinCommentsFamily();

/// Realtime stream of comments on a specific shared Live Pin thread.
///
/// Copied from [livePinComments].
class LivePinCommentsFamily extends Family<AsyncValue<List<PinComment>>> {
  /// Realtime stream of comments on a specific shared Live Pin thread.
  ///
  /// Copied from [livePinComments].
  const LivePinCommentsFamily();

  /// Realtime stream of comments on a specific shared Live Pin thread.
  ///
  /// Copied from [livePinComments].
  LivePinCommentsProvider call(String livePinId) {
    return LivePinCommentsProvider(livePinId);
  }

  @override
  LivePinCommentsProvider getProviderOverride(
    covariant LivePinCommentsProvider provider,
  ) {
    return call(provider.livePinId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'livePinCommentsProvider';
}

/// Realtime stream of comments on a specific shared Live Pin thread.
///
/// Copied from [livePinComments].
class LivePinCommentsProvider
    extends AutoDisposeStreamProvider<List<PinComment>> {
  /// Realtime stream of comments on a specific shared Live Pin thread.
  ///
  /// Copied from [livePinComments].
  LivePinCommentsProvider(String livePinId)
    : this._internal(
        (ref) => livePinComments(ref as LivePinCommentsRef, livePinId),
        from: livePinCommentsProvider,
        name: r'livePinCommentsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$livePinCommentsHash,
        dependencies: LivePinCommentsFamily._dependencies,
        allTransitiveDependencies:
            LivePinCommentsFamily._allTransitiveDependencies,
        livePinId: livePinId,
      );

  LivePinCommentsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.livePinId,
  }) : super.internal();

  final String livePinId;

  @override
  Override overrideWith(
    Stream<List<PinComment>> Function(LivePinCommentsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: LivePinCommentsProvider._internal(
        (ref) => create(ref as LivePinCommentsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        livePinId: livePinId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<PinComment>> createElement() {
    return _LivePinCommentsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is LivePinCommentsProvider && other.livePinId == livePinId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, livePinId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin LivePinCommentsRef on AutoDisposeStreamProviderRef<List<PinComment>> {
  /// The parameter `livePinId` of this provider.
  String get livePinId;
}

class _LivePinCommentsProviderElement
    extends AutoDisposeStreamProviderElement<List<PinComment>>
    with LivePinCommentsRef {
  _LivePinCommentsProviderElement(super.provider);

  @override
  String get livePinId => (origin as LivePinCommentsProvider).livePinId;
}

String _$targetCommentsHash() => r'af53dc33abf0be10a9d9559ad41c7d8c79b10fc9';

/// Realtime stream of comments on an incident, track, or memorial detail card.
///
/// Copied from [targetComments].
@ProviderFor(targetComments)
const targetCommentsProvider = TargetCommentsFamily();

/// Realtime stream of comments on an incident, track, or memorial detail card.
///
/// Copied from [targetComments].
class TargetCommentsFamily extends Family<AsyncValue<List<PinComment>>> {
  /// Realtime stream of comments on an incident, track, or memorial detail card.
  ///
  /// Copied from [targetComments].
  const TargetCommentsFamily();

  /// Realtime stream of comments on an incident, track, or memorial detail card.
  ///
  /// Copied from [targetComments].
  TargetCommentsProvider call(LivePinTargetType targetType, String targetId) {
    return TargetCommentsProvider(targetType, targetId);
  }

  @override
  TargetCommentsProvider getProviderOverride(
    covariant TargetCommentsProvider provider,
  ) {
    return call(provider.targetType, provider.targetId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'targetCommentsProvider';
}

/// Realtime stream of comments on an incident, track, or memorial detail card.
///
/// Copied from [targetComments].
class TargetCommentsProvider
    extends AutoDisposeStreamProvider<List<PinComment>> {
  /// Realtime stream of comments on an incident, track, or memorial detail card.
  ///
  /// Copied from [targetComments].
  TargetCommentsProvider(LivePinTargetType targetType, String targetId)
    : this._internal(
        (ref) => targetComments(ref as TargetCommentsRef, targetType, targetId),
        from: targetCommentsProvider,
        name: r'targetCommentsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$targetCommentsHash,
        dependencies: TargetCommentsFamily._dependencies,
        allTransitiveDependencies:
            TargetCommentsFamily._allTransitiveDependencies,
        targetType: targetType,
        targetId: targetId,
      );

  TargetCommentsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.targetType,
    required this.targetId,
  }) : super.internal();

  final LivePinTargetType targetType;
  final String targetId;

  @override
  Override overrideWith(
    Stream<List<PinComment>> Function(TargetCommentsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TargetCommentsProvider._internal(
        (ref) => create(ref as TargetCommentsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        targetType: targetType,
        targetId: targetId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<PinComment>> createElement() {
    return _TargetCommentsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TargetCommentsProvider &&
        other.targetType == targetType &&
        other.targetId == targetId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, targetType.hashCode);
    hash = _SystemHash.combine(hash, targetId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin TargetCommentsRef on AutoDisposeStreamProviderRef<List<PinComment>> {
  /// The parameter `targetType` of this provider.
  LivePinTargetType get targetType;

  /// The parameter `targetId` of this provider.
  String get targetId;
}

class _TargetCommentsProviderElement
    extends AutoDisposeStreamProviderElement<List<PinComment>>
    with TargetCommentsRef {
  _TargetCommentsProviderElement(super.provider);

  @override
  LivePinTargetType get targetType =>
      (origin as TargetCommentsProvider).targetType;
  @override
  String get targetId => (origin as TargetCommentsProvider).targetId;
}

String _$livePinCommentUserVoteHash() =>
    r'e80f5364c8bf698308fd5c376e46a863ab67612c';

/// Realtime stream of the signed-in user's vote (`-1`, `0`, or `1`) on a Live
/// Pin comment. Returns `0` for guests.
///
/// Copied from [livePinCommentUserVote].
@ProviderFor(livePinCommentUserVote)
const livePinCommentUserVoteProvider = LivePinCommentUserVoteFamily();

/// Realtime stream of the signed-in user's vote (`-1`, `0`, or `1`) on a Live
/// Pin comment. Returns `0` for guests.
///
/// Copied from [livePinCommentUserVote].
class LivePinCommentUserVoteFamily extends Family<AsyncValue<int>> {
  /// Realtime stream of the signed-in user's vote (`-1`, `0`, or `1`) on a Live
  /// Pin comment. Returns `0` for guests.
  ///
  /// Copied from [livePinCommentUserVote].
  const LivePinCommentUserVoteFamily();

  /// Realtime stream of the signed-in user's vote (`-1`, `0`, or `1`) on a Live
  /// Pin comment. Returns `0` for guests.
  ///
  /// Copied from [livePinCommentUserVote].
  LivePinCommentUserVoteProvider call(String livePinId, String commentId) {
    return LivePinCommentUserVoteProvider(livePinId, commentId);
  }

  @override
  LivePinCommentUserVoteProvider getProviderOverride(
    covariant LivePinCommentUserVoteProvider provider,
  ) {
    return call(provider.livePinId, provider.commentId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'livePinCommentUserVoteProvider';
}

/// Realtime stream of the signed-in user's vote (`-1`, `0`, or `1`) on a Live
/// Pin comment. Returns `0` for guests.
///
/// Copied from [livePinCommentUserVote].
class LivePinCommentUserVoteProvider extends AutoDisposeStreamProvider<int> {
  /// Realtime stream of the signed-in user's vote (`-1`, `0`, or `1`) on a Live
  /// Pin comment. Returns `0` for guests.
  ///
  /// Copied from [livePinCommentUserVote].
  LivePinCommentUserVoteProvider(String livePinId, String commentId)
    : this._internal(
        (ref) => livePinCommentUserVote(
          ref as LivePinCommentUserVoteRef,
          livePinId,
          commentId,
        ),
        from: livePinCommentUserVoteProvider,
        name: r'livePinCommentUserVoteProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$livePinCommentUserVoteHash,
        dependencies: LivePinCommentUserVoteFamily._dependencies,
        allTransitiveDependencies:
            LivePinCommentUserVoteFamily._allTransitiveDependencies,
        livePinId: livePinId,
        commentId: commentId,
      );

  LivePinCommentUserVoteProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.livePinId,
    required this.commentId,
  }) : super.internal();

  final String livePinId;
  final String commentId;

  @override
  Override overrideWith(
    Stream<int> Function(LivePinCommentUserVoteRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: LivePinCommentUserVoteProvider._internal(
        (ref) => create(ref as LivePinCommentUserVoteRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        livePinId: livePinId,
        commentId: commentId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<int> createElement() {
    return _LivePinCommentUserVoteProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is LivePinCommentUserVoteProvider &&
        other.livePinId == livePinId &&
        other.commentId == commentId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, livePinId.hashCode);
    hash = _SystemHash.combine(hash, commentId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin LivePinCommentUserVoteRef on AutoDisposeStreamProviderRef<int> {
  /// The parameter `livePinId` of this provider.
  String get livePinId;

  /// The parameter `commentId` of this provider.
  String get commentId;
}

class _LivePinCommentUserVoteProviderElement
    extends AutoDisposeStreamProviderElement<int>
    with LivePinCommentUserVoteRef {
  _LivePinCommentUserVoteProviderElement(super.provider);

  @override
  String get livePinId => (origin as LivePinCommentUserVoteProvider).livePinId;
  @override
  String get commentId => (origin as LivePinCommentUserVoteProvider).commentId;
}

String _$targetCommentUserVoteHash() =>
    r'8333a2bd240a6979b274805de58ef8025bb58706';

/// Realtime stream of the signed-in user's vote (`-1`, `0`, or `1`) on a target
/// pin comment. Returns `0` for guests.
///
/// Copied from [targetCommentUserVote].
@ProviderFor(targetCommentUserVote)
const targetCommentUserVoteProvider = TargetCommentUserVoteFamily();

/// Realtime stream of the signed-in user's vote (`-1`, `0`, or `1`) on a target
/// pin comment. Returns `0` for guests.
///
/// Copied from [targetCommentUserVote].
class TargetCommentUserVoteFamily extends Family<AsyncValue<int>> {
  /// Realtime stream of the signed-in user's vote (`-1`, `0`, or `1`) on a target
  /// pin comment. Returns `0` for guests.
  ///
  /// Copied from [targetCommentUserVote].
  const TargetCommentUserVoteFamily();

  /// Realtime stream of the signed-in user's vote (`-1`, `0`, or `1`) on a target
  /// pin comment. Returns `0` for guests.
  ///
  /// Copied from [targetCommentUserVote].
  TargetCommentUserVoteProvider call(
    LivePinTargetType targetType,
    String targetId,
    String commentId,
  ) {
    return TargetCommentUserVoteProvider(targetType, targetId, commentId);
  }

  @override
  TargetCommentUserVoteProvider getProviderOverride(
    covariant TargetCommentUserVoteProvider provider,
  ) {
    return call(provider.targetType, provider.targetId, provider.commentId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'targetCommentUserVoteProvider';
}

/// Realtime stream of the signed-in user's vote (`-1`, `0`, or `1`) on a target
/// pin comment. Returns `0` for guests.
///
/// Copied from [targetCommentUserVote].
class TargetCommentUserVoteProvider extends AutoDisposeStreamProvider<int> {
  /// Realtime stream of the signed-in user's vote (`-1`, `0`, or `1`) on a target
  /// pin comment. Returns `0` for guests.
  ///
  /// Copied from [targetCommentUserVote].
  TargetCommentUserVoteProvider(
    LivePinTargetType targetType,
    String targetId,
    String commentId,
  ) : this._internal(
        (ref) => targetCommentUserVote(
          ref as TargetCommentUserVoteRef,
          targetType,
          targetId,
          commentId,
        ),
        from: targetCommentUserVoteProvider,
        name: r'targetCommentUserVoteProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$targetCommentUserVoteHash,
        dependencies: TargetCommentUserVoteFamily._dependencies,
        allTransitiveDependencies:
            TargetCommentUserVoteFamily._allTransitiveDependencies,
        targetType: targetType,
        targetId: targetId,
        commentId: commentId,
      );

  TargetCommentUserVoteProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.targetType,
    required this.targetId,
    required this.commentId,
  }) : super.internal();

  final LivePinTargetType targetType;
  final String targetId;
  final String commentId;

  @override
  Override overrideWith(
    Stream<int> Function(TargetCommentUserVoteRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TargetCommentUserVoteProvider._internal(
        (ref) => create(ref as TargetCommentUserVoteRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        targetType: targetType,
        targetId: targetId,
        commentId: commentId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<int> createElement() {
    return _TargetCommentUserVoteProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TargetCommentUserVoteProvider &&
        other.targetType == targetType &&
        other.targetId == targetId &&
        other.commentId == commentId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, targetType.hashCode);
    hash = _SystemHash.combine(hash, targetId.hashCode);
    hash = _SystemHash.combine(hash, commentId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin TargetCommentUserVoteRef on AutoDisposeStreamProviderRef<int> {
  /// The parameter `targetType` of this provider.
  LivePinTargetType get targetType;

  /// The parameter `targetId` of this provider.
  String get targetId;

  /// The parameter `commentId` of this provider.
  String get commentId;
}

class _TargetCommentUserVoteProviderElement
    extends AutoDisposeStreamProviderElement<int>
    with TargetCommentUserVoteRef {
  _TargetCommentUserVoteProviderElement(super.provider);

  @override
  LivePinTargetType get targetType =>
      (origin as TargetCommentUserVoteProvider).targetType;
  @override
  String get targetId => (origin as TargetCommentUserVoteProvider).targetId;
  @override
  String get commentId => (origin as TargetCommentUserVoteProvider).commentId;
}

String _$creatorFollowCountHash() =>
    r'c9d443c9c9d30d41b9bdacb0678dd2e5531d6e54';

/// Realtime follower count for an indie music/podcast creator.
///
/// Copied from [creatorFollowCount].
@ProviderFor(creatorFollowCount)
const creatorFollowCountProvider = CreatorFollowCountFamily();

/// Realtime follower count for an indie music/podcast creator.
///
/// Copied from [creatorFollowCount].
class CreatorFollowCountFamily extends Family<AsyncValue<int>> {
  /// Realtime follower count for an indie music/podcast creator.
  ///
  /// Copied from [creatorFollowCount].
  const CreatorFollowCountFamily();

  /// Realtime follower count for an indie music/podcast creator.
  ///
  /// Copied from [creatorFollowCount].
  CreatorFollowCountProvider call(String artistId) {
    return CreatorFollowCountProvider(artistId);
  }

  @override
  CreatorFollowCountProvider getProviderOverride(
    covariant CreatorFollowCountProvider provider,
  ) {
    return call(provider.artistId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'creatorFollowCountProvider';
}

/// Realtime follower count for an indie music/podcast creator.
///
/// Copied from [creatorFollowCount].
class CreatorFollowCountProvider extends AutoDisposeStreamProvider<int> {
  /// Realtime follower count for an indie music/podcast creator.
  ///
  /// Copied from [creatorFollowCount].
  CreatorFollowCountProvider(String artistId)
    : this._internal(
        (ref) => creatorFollowCount(ref as CreatorFollowCountRef, artistId),
        from: creatorFollowCountProvider,
        name: r'creatorFollowCountProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$creatorFollowCountHash,
        dependencies: CreatorFollowCountFamily._dependencies,
        allTransitiveDependencies:
            CreatorFollowCountFamily._allTransitiveDependencies,
        artistId: artistId,
      );

  CreatorFollowCountProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.artistId,
  }) : super.internal();

  final String artistId;

  @override
  Override overrideWith(
    Stream<int> Function(CreatorFollowCountRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: CreatorFollowCountProvider._internal(
        (ref) => create(ref as CreatorFollowCountRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        artistId: artistId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<int> createElement() {
    return _CreatorFollowCountProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CreatorFollowCountProvider && other.artistId == artistId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, artistId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin CreatorFollowCountRef on AutoDisposeStreamProviderRef<int> {
  /// The parameter `artistId` of this provider.
  String get artistId;
}

class _CreatorFollowCountProviderElement
    extends AutoDisposeStreamProviderElement<int>
    with CreatorFollowCountRef {
  _CreatorFollowCountProviderElement(super.provider);

  @override
  String get artistId => (origin as CreatorFollowCountProvider).artistId;
}

String _$isFollowingCreatorHash() =>
    r'1460e4a90c25e9ccd928590f73b7c52839d927ea';

/// Realtime flag indicating whether the currently signed-in user follows
/// [artistId]. Always emits `false` for guests.
///
/// Copied from [isFollowingCreator].
@ProviderFor(isFollowingCreator)
const isFollowingCreatorProvider = IsFollowingCreatorFamily();

/// Realtime flag indicating whether the currently signed-in user follows
/// [artistId]. Always emits `false` for guests.
///
/// Copied from [isFollowingCreator].
class IsFollowingCreatorFamily extends Family<AsyncValue<bool>> {
  /// Realtime flag indicating whether the currently signed-in user follows
  /// [artistId]. Always emits `false` for guests.
  ///
  /// Copied from [isFollowingCreator].
  const IsFollowingCreatorFamily();

  /// Realtime flag indicating whether the currently signed-in user follows
  /// [artistId]. Always emits `false` for guests.
  ///
  /// Copied from [isFollowingCreator].
  IsFollowingCreatorProvider call(String artistId) {
    return IsFollowingCreatorProvider(artistId);
  }

  @override
  IsFollowingCreatorProvider getProviderOverride(
    covariant IsFollowingCreatorProvider provider,
  ) {
    return call(provider.artistId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'isFollowingCreatorProvider';
}

/// Realtime flag indicating whether the currently signed-in user follows
/// [artistId]. Always emits `false` for guests.
///
/// Copied from [isFollowingCreator].
class IsFollowingCreatorProvider extends AutoDisposeStreamProvider<bool> {
  /// Realtime flag indicating whether the currently signed-in user follows
  /// [artistId]. Always emits `false` for guests.
  ///
  /// Copied from [isFollowingCreator].
  IsFollowingCreatorProvider(String artistId)
    : this._internal(
        (ref) => isFollowingCreator(ref as IsFollowingCreatorRef, artistId),
        from: isFollowingCreatorProvider,
        name: r'isFollowingCreatorProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$isFollowingCreatorHash,
        dependencies: IsFollowingCreatorFamily._dependencies,
        allTransitiveDependencies:
            IsFollowingCreatorFamily._allTransitiveDependencies,
        artistId: artistId,
      );

  IsFollowingCreatorProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.artistId,
  }) : super.internal();

  final String artistId;

  @override
  Override overrideWith(
    Stream<bool> Function(IsFollowingCreatorRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: IsFollowingCreatorProvider._internal(
        (ref) => create(ref as IsFollowingCreatorRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        artistId: artistId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<bool> createElement() {
    return _IsFollowingCreatorProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is IsFollowingCreatorProvider && other.artistId == artistId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, artistId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin IsFollowingCreatorRef on AutoDisposeStreamProviderRef<bool> {
  /// The parameter `artistId` of this provider.
  String get artistId;
}

class _IsFollowingCreatorProviderElement
    extends AutoDisposeStreamProviderElement<bool>
    with IsFollowingCreatorRef {
  _IsFollowingCreatorProviderElement(super.provider);

  @override
  String get artistId => (origin as IsFollowingCreatorProvider).artistId;
}

String _$blockedUserIdsHash() => r'71a4545e22a804dc3859d8d978f9f733956a18f6';

/// Realtime set of blocked user IDs for the current user (guest or signed-in).
///
/// Merges local Hive CE persistence with Firestore `users/{uid}/blocked_users`
/// when signed in so blocked authors stay hidden across app restarts.
///
/// Copied from [blockedUserIds].
@ProviderFor(blockedUserIds)
final blockedUserIdsProvider = AutoDisposeStreamProvider<Set<String>>.internal(
  blockedUserIds,
  name: r'blockedUserIdsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$blockedUserIdsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BlockedUserIdsRef = AutoDisposeStreamProviderRef<Set<String>>;
String _$blockedUsersMapHash() => r'02825b5ef39f5c00576ee74d22cce5ceb47abaf3';

/// Realtime map of blocked user ID -> display name label for Manage/Unblock UI.
///
/// Copied from [blockedUsersMap].
@ProviderFor(blockedUsersMap)
final blockedUsersMapProvider =
    AutoDisposeStreamProvider<Map<String, String>>.internal(
      blockedUsersMap,
      name: r'blockedUsersMapProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$blockedUsersMapHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BlockedUsersMapRef = AutoDisposeStreamProviderRef<Map<String, String>>;
String _$communityActionsHash() => r'27a7ff623ba0b4901b74d7facf480127c4f65bcb';

/// Write actions for Live Pins, realtime comments, up/down voting, and creator
/// follows. Requires a signed-in [AppUser].
///
/// Copied from [CommunityActions].
@ProviderFor(CommunityActions)
final communityActionsProvider =
    AutoDisposeNotifierProvider<CommunityActions, AsyncValue<void>>.internal(
      CommunityActions.new,
      name: r'communityActionsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$communityActionsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$CommunityActions = AutoDisposeNotifier<AsyncValue<void>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
