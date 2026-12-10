// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'community_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LivePin {

 String get id; LivePinTargetType get targetType; String get targetId; String get title; String get subtitle; String get cityKey; double get lat; double get lng; String? get previewImageUrl; String get creatorUid; String get creatorName; String get initialComment; int get commentCount; int get upvotes; int get downvotes; bool get isRedacted; DateTime get createdAt; DateTime get lastActivityAt;
/// Create a copy of LivePin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LivePinCopyWith<LivePin> get copyWith => _$LivePinCopyWithImpl<LivePin>(this as LivePin, _$identity);

  /// Serializes this LivePin to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LivePin&&(identical(other.id, id) || other.id == id)&&(identical(other.targetType, targetType) || other.targetType == targetType)&&(identical(other.targetId, targetId) || other.targetId == targetId)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.cityKey, cityKey) || other.cityKey == cityKey)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.previewImageUrl, previewImageUrl) || other.previewImageUrl == previewImageUrl)&&(identical(other.creatorUid, creatorUid) || other.creatorUid == creatorUid)&&(identical(other.creatorName, creatorName) || other.creatorName == creatorName)&&(identical(other.initialComment, initialComment) || other.initialComment == initialComment)&&(identical(other.commentCount, commentCount) || other.commentCount == commentCount)&&(identical(other.upvotes, upvotes) || other.upvotes == upvotes)&&(identical(other.downvotes, downvotes) || other.downvotes == downvotes)&&(identical(other.isRedacted, isRedacted) || other.isRedacted == isRedacted)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.lastActivityAt, lastActivityAt) || other.lastActivityAt == lastActivityAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,targetType,targetId,title,subtitle,cityKey,lat,lng,previewImageUrl,creatorUid,creatorName,initialComment,commentCount,upvotes,downvotes,isRedacted,createdAt,lastActivityAt);

@override
String toString() {
  return 'LivePin(id: $id, targetType: $targetType, targetId: $targetId, title: $title, subtitle: $subtitle, cityKey: $cityKey, lat: $lat, lng: $lng, previewImageUrl: $previewImageUrl, creatorUid: $creatorUid, creatorName: $creatorName, initialComment: $initialComment, commentCount: $commentCount, upvotes: $upvotes, downvotes: $downvotes, isRedacted: $isRedacted, createdAt: $createdAt, lastActivityAt: $lastActivityAt)';
}


}

/// @nodoc
abstract mixin class $LivePinCopyWith<$Res>  {
  factory $LivePinCopyWith(LivePin value, $Res Function(LivePin) _then) = _$LivePinCopyWithImpl;
@useResult
$Res call({
 String id, LivePinTargetType targetType, String targetId, String title, String subtitle, String cityKey, double lat, double lng, String? previewImageUrl, String creatorUid, String creatorName, String initialComment, int commentCount, int upvotes, int downvotes, bool isRedacted, DateTime createdAt, DateTime lastActivityAt
});




}
/// @nodoc
class _$LivePinCopyWithImpl<$Res>
    implements $LivePinCopyWith<$Res> {
  _$LivePinCopyWithImpl(this._self, this._then);

  final LivePin _self;
  final $Res Function(LivePin) _then;

/// Create a copy of LivePin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? targetType = null,Object? targetId = null,Object? title = null,Object? subtitle = null,Object? cityKey = null,Object? lat = null,Object? lng = null,Object? previewImageUrl = freezed,Object? creatorUid = null,Object? creatorName = null,Object? initialComment = null,Object? commentCount = null,Object? upvotes = null,Object? downvotes = null,Object? isRedacted = null,Object? createdAt = null,Object? lastActivityAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as LivePinTargetType,targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,cityKey: null == cityKey ? _self.cityKey : cityKey // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,previewImageUrl: freezed == previewImageUrl ? _self.previewImageUrl : previewImageUrl // ignore: cast_nullable_to_non_nullable
as String?,creatorUid: null == creatorUid ? _self.creatorUid : creatorUid // ignore: cast_nullable_to_non_nullable
as String,creatorName: null == creatorName ? _self.creatorName : creatorName // ignore: cast_nullable_to_non_nullable
as String,initialComment: null == initialComment ? _self.initialComment : initialComment // ignore: cast_nullable_to_non_nullable
as String,commentCount: null == commentCount ? _self.commentCount : commentCount // ignore: cast_nullable_to_non_nullable
as int,upvotes: null == upvotes ? _self.upvotes : upvotes // ignore: cast_nullable_to_non_nullable
as int,downvotes: null == downvotes ? _self.downvotes : downvotes // ignore: cast_nullable_to_non_nullable
as int,isRedacted: null == isRedacted ? _self.isRedacted : isRedacted // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastActivityAt: null == lastActivityAt ? _self.lastActivityAt : lastActivityAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [LivePin].
extension LivePinPatterns on LivePin {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LivePin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LivePin() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LivePin value)  $default,){
final _that = this;
switch (_that) {
case _LivePin():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LivePin value)?  $default,){
final _that = this;
switch (_that) {
case _LivePin() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  LivePinTargetType targetType,  String targetId,  String title,  String subtitle,  String cityKey,  double lat,  double lng,  String? previewImageUrl,  String creatorUid,  String creatorName,  String initialComment,  int commentCount,  int upvotes,  int downvotes,  bool isRedacted,  DateTime createdAt,  DateTime lastActivityAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LivePin() when $default != null:
return $default(_that.id,_that.targetType,_that.targetId,_that.title,_that.subtitle,_that.cityKey,_that.lat,_that.lng,_that.previewImageUrl,_that.creatorUid,_that.creatorName,_that.initialComment,_that.commentCount,_that.upvotes,_that.downvotes,_that.isRedacted,_that.createdAt,_that.lastActivityAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  LivePinTargetType targetType,  String targetId,  String title,  String subtitle,  String cityKey,  double lat,  double lng,  String? previewImageUrl,  String creatorUid,  String creatorName,  String initialComment,  int commentCount,  int upvotes,  int downvotes,  bool isRedacted,  DateTime createdAt,  DateTime lastActivityAt)  $default,) {final _that = this;
switch (_that) {
case _LivePin():
return $default(_that.id,_that.targetType,_that.targetId,_that.title,_that.subtitle,_that.cityKey,_that.lat,_that.lng,_that.previewImageUrl,_that.creatorUid,_that.creatorName,_that.initialComment,_that.commentCount,_that.upvotes,_that.downvotes,_that.isRedacted,_that.createdAt,_that.lastActivityAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  LivePinTargetType targetType,  String targetId,  String title,  String subtitle,  String cityKey,  double lat,  double lng,  String? previewImageUrl,  String creatorUid,  String creatorName,  String initialComment,  int commentCount,  int upvotes,  int downvotes,  bool isRedacted,  DateTime createdAt,  DateTime lastActivityAt)?  $default,) {final _that = this;
switch (_that) {
case _LivePin() when $default != null:
return $default(_that.id,_that.targetType,_that.targetId,_that.title,_that.subtitle,_that.cityKey,_that.lat,_that.lng,_that.previewImageUrl,_that.creatorUid,_that.creatorName,_that.initialComment,_that.commentCount,_that.upvotes,_that.downvotes,_that.isRedacted,_that.createdAt,_that.lastActivityAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LivePin implements LivePin {
  const _LivePin({required this.id, required this.targetType, required this.targetId, required this.title, required this.subtitle, required this.cityKey, required this.lat, required this.lng, this.previewImageUrl, required this.creatorUid, required this.creatorName, required this.initialComment, this.commentCount = 0, this.upvotes = 0, this.downvotes = 0, this.isRedacted = false, required this.createdAt, required this.lastActivityAt});
  factory _LivePin.fromJson(Map<String, dynamic> json) => _$LivePinFromJson(json);

@override final  String id;
@override final  LivePinTargetType targetType;
@override final  String targetId;
@override final  String title;
@override final  String subtitle;
@override final  String cityKey;
@override final  double lat;
@override final  double lng;
@override final  String? previewImageUrl;
@override final  String creatorUid;
@override final  String creatorName;
@override final  String initialComment;
@override@JsonKey() final  int commentCount;
@override@JsonKey() final  int upvotes;
@override@JsonKey() final  int downvotes;
@override@JsonKey() final  bool isRedacted;
@override final  DateTime createdAt;
@override final  DateTime lastActivityAt;

/// Create a copy of LivePin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LivePinCopyWith<_LivePin> get copyWith => __$LivePinCopyWithImpl<_LivePin>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LivePinToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LivePin&&(identical(other.id, id) || other.id == id)&&(identical(other.targetType, targetType) || other.targetType == targetType)&&(identical(other.targetId, targetId) || other.targetId == targetId)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.cityKey, cityKey) || other.cityKey == cityKey)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.previewImageUrl, previewImageUrl) || other.previewImageUrl == previewImageUrl)&&(identical(other.creatorUid, creatorUid) || other.creatorUid == creatorUid)&&(identical(other.creatorName, creatorName) || other.creatorName == creatorName)&&(identical(other.initialComment, initialComment) || other.initialComment == initialComment)&&(identical(other.commentCount, commentCount) || other.commentCount == commentCount)&&(identical(other.upvotes, upvotes) || other.upvotes == upvotes)&&(identical(other.downvotes, downvotes) || other.downvotes == downvotes)&&(identical(other.isRedacted, isRedacted) || other.isRedacted == isRedacted)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.lastActivityAt, lastActivityAt) || other.lastActivityAt == lastActivityAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,targetType,targetId,title,subtitle,cityKey,lat,lng,previewImageUrl,creatorUid,creatorName,initialComment,commentCount,upvotes,downvotes,isRedacted,createdAt,lastActivityAt);

@override
String toString() {
  return 'LivePin(id: $id, targetType: $targetType, targetId: $targetId, title: $title, subtitle: $subtitle, cityKey: $cityKey, lat: $lat, lng: $lng, previewImageUrl: $previewImageUrl, creatorUid: $creatorUid, creatorName: $creatorName, initialComment: $initialComment, commentCount: $commentCount, upvotes: $upvotes, downvotes: $downvotes, isRedacted: $isRedacted, createdAt: $createdAt, lastActivityAt: $lastActivityAt)';
}


}

/// @nodoc
abstract mixin class _$LivePinCopyWith<$Res> implements $LivePinCopyWith<$Res> {
  factory _$LivePinCopyWith(_LivePin value, $Res Function(_LivePin) _then) = __$LivePinCopyWithImpl;
@override @useResult
$Res call({
 String id, LivePinTargetType targetType, String targetId, String title, String subtitle, String cityKey, double lat, double lng, String? previewImageUrl, String creatorUid, String creatorName, String initialComment, int commentCount, int upvotes, int downvotes, bool isRedacted, DateTime createdAt, DateTime lastActivityAt
});




}
/// @nodoc
class __$LivePinCopyWithImpl<$Res>
    implements _$LivePinCopyWith<$Res> {
  __$LivePinCopyWithImpl(this._self, this._then);

  final _LivePin _self;
  final $Res Function(_LivePin) _then;

/// Create a copy of LivePin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? targetType = null,Object? targetId = null,Object? title = null,Object? subtitle = null,Object? cityKey = null,Object? lat = null,Object? lng = null,Object? previewImageUrl = freezed,Object? creatorUid = null,Object? creatorName = null,Object? initialComment = null,Object? commentCount = null,Object? upvotes = null,Object? downvotes = null,Object? isRedacted = null,Object? createdAt = null,Object? lastActivityAt = null,}) {
  return _then(_LivePin(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as LivePinTargetType,targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,cityKey: null == cityKey ? _self.cityKey : cityKey // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,previewImageUrl: freezed == previewImageUrl ? _self.previewImageUrl : previewImageUrl // ignore: cast_nullable_to_non_nullable
as String?,creatorUid: null == creatorUid ? _self.creatorUid : creatorUid // ignore: cast_nullable_to_non_nullable
as String,creatorName: null == creatorName ? _self.creatorName : creatorName // ignore: cast_nullable_to_non_nullable
as String,initialComment: null == initialComment ? _self.initialComment : initialComment // ignore: cast_nullable_to_non_nullable
as String,commentCount: null == commentCount ? _self.commentCount : commentCount // ignore: cast_nullable_to_non_nullable
as int,upvotes: null == upvotes ? _self.upvotes : upvotes // ignore: cast_nullable_to_non_nullable
as int,downvotes: null == downvotes ? _self.downvotes : downvotes // ignore: cast_nullable_to_non_nullable
as int,isRedacted: null == isRedacted ? _self.isRedacted : isRedacted // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastActivityAt: null == lastActivityAt ? _self.lastActivityAt : lastActivityAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$PinComment {

 String get id; String get authorUid; String get authorName; String get text; int get upvotes; int get downvotes; DateTime get createdAt;
/// Create a copy of PinComment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PinCommentCopyWith<PinComment> get copyWith => _$PinCommentCopyWithImpl<PinComment>(this as PinComment, _$identity);

  /// Serializes this PinComment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PinComment&&(identical(other.id, id) || other.id == id)&&(identical(other.authorUid, authorUid) || other.authorUid == authorUid)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.text, text) || other.text == text)&&(identical(other.upvotes, upvotes) || other.upvotes == upvotes)&&(identical(other.downvotes, downvotes) || other.downvotes == downvotes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,authorUid,authorName,text,upvotes,downvotes,createdAt);

@override
String toString() {
  return 'PinComment(id: $id, authorUid: $authorUid, authorName: $authorName, text: $text, upvotes: $upvotes, downvotes: $downvotes, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $PinCommentCopyWith<$Res>  {
  factory $PinCommentCopyWith(PinComment value, $Res Function(PinComment) _then) = _$PinCommentCopyWithImpl;
@useResult
$Res call({
 String id, String authorUid, String authorName, String text, int upvotes, int downvotes, DateTime createdAt
});




}
/// @nodoc
class _$PinCommentCopyWithImpl<$Res>
    implements $PinCommentCopyWith<$Res> {
  _$PinCommentCopyWithImpl(this._self, this._then);

  final PinComment _self;
  final $Res Function(PinComment) _then;

/// Create a copy of PinComment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? authorUid = null,Object? authorName = null,Object? text = null,Object? upvotes = null,Object? downvotes = null,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,authorUid: null == authorUid ? _self.authorUid : authorUid // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,upvotes: null == upvotes ? _self.upvotes : upvotes // ignore: cast_nullable_to_non_nullable
as int,downvotes: null == downvotes ? _self.downvotes : downvotes // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [PinComment].
extension PinCommentPatterns on PinComment {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PinComment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PinComment() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PinComment value)  $default,){
final _that = this;
switch (_that) {
case _PinComment():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PinComment value)?  $default,){
final _that = this;
switch (_that) {
case _PinComment() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String authorUid,  String authorName,  String text,  int upvotes,  int downvotes,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PinComment() when $default != null:
return $default(_that.id,_that.authorUid,_that.authorName,_that.text,_that.upvotes,_that.downvotes,_that.createdAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String authorUid,  String authorName,  String text,  int upvotes,  int downvotes,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _PinComment():
return $default(_that.id,_that.authorUid,_that.authorName,_that.text,_that.upvotes,_that.downvotes,_that.createdAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String authorUid,  String authorName,  String text,  int upvotes,  int downvotes,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _PinComment() when $default != null:
return $default(_that.id,_that.authorUid,_that.authorName,_that.text,_that.upvotes,_that.downvotes,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PinComment implements PinComment {
  const _PinComment({required this.id, required this.authorUid, required this.authorName, required this.text, this.upvotes = 0, this.downvotes = 0, required this.createdAt});
  factory _PinComment.fromJson(Map<String, dynamic> json) => _$PinCommentFromJson(json);

@override final  String id;
@override final  String authorUid;
@override final  String authorName;
@override final  String text;
@override@JsonKey() final  int upvotes;
@override@JsonKey() final  int downvotes;
@override final  DateTime createdAt;

/// Create a copy of PinComment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PinCommentCopyWith<_PinComment> get copyWith => __$PinCommentCopyWithImpl<_PinComment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PinCommentToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PinComment&&(identical(other.id, id) || other.id == id)&&(identical(other.authorUid, authorUid) || other.authorUid == authorUid)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.text, text) || other.text == text)&&(identical(other.upvotes, upvotes) || other.upvotes == upvotes)&&(identical(other.downvotes, downvotes) || other.downvotes == downvotes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,authorUid,authorName,text,upvotes,downvotes,createdAt);

@override
String toString() {
  return 'PinComment(id: $id, authorUid: $authorUid, authorName: $authorName, text: $text, upvotes: $upvotes, downvotes: $downvotes, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$PinCommentCopyWith<$Res> implements $PinCommentCopyWith<$Res> {
  factory _$PinCommentCopyWith(_PinComment value, $Res Function(_PinComment) _then) = __$PinCommentCopyWithImpl;
@override @useResult
$Res call({
 String id, String authorUid, String authorName, String text, int upvotes, int downvotes, DateTime createdAt
});




}
/// @nodoc
class __$PinCommentCopyWithImpl<$Res>
    implements _$PinCommentCopyWith<$Res> {
  __$PinCommentCopyWithImpl(this._self, this._then);

  final _PinComment _self;
  final $Res Function(_PinComment) _then;

/// Create a copy of PinComment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? authorUid = null,Object? authorName = null,Object? text = null,Object? upvotes = null,Object? downvotes = null,Object? createdAt = null,}) {
  return _then(_PinComment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,authorUid: null == authorUid ? _self.authorUid : authorUid // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,upvotes: null == upvotes ? _self.upvotes : upvotes // ignore: cast_nullable_to_non_nullable
as int,downvotes: null == downvotes ? _self.downvotes : downvotes // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$CreatorFollow {

 String get followerUid; String get artistId; String get artistName; DateTime get createdAt;
/// Create a copy of CreatorFollow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreatorFollowCopyWith<CreatorFollow> get copyWith => _$CreatorFollowCopyWithImpl<CreatorFollow>(this as CreatorFollow, _$identity);

  /// Serializes this CreatorFollow to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreatorFollow&&(identical(other.followerUid, followerUid) || other.followerUid == followerUid)&&(identical(other.artistId, artistId) || other.artistId == artistId)&&(identical(other.artistName, artistName) || other.artistName == artistName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,followerUid,artistId,artistName,createdAt);

@override
String toString() {
  return 'CreatorFollow(followerUid: $followerUid, artistId: $artistId, artistName: $artistName, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $CreatorFollowCopyWith<$Res>  {
  factory $CreatorFollowCopyWith(CreatorFollow value, $Res Function(CreatorFollow) _then) = _$CreatorFollowCopyWithImpl;
@useResult
$Res call({
 String followerUid, String artistId, String artistName, DateTime createdAt
});




}
/// @nodoc
class _$CreatorFollowCopyWithImpl<$Res>
    implements $CreatorFollowCopyWith<$Res> {
  _$CreatorFollowCopyWithImpl(this._self, this._then);

  final CreatorFollow _self;
  final $Res Function(CreatorFollow) _then;

/// Create a copy of CreatorFollow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? followerUid = null,Object? artistId = null,Object? artistName = null,Object? createdAt = null,}) {
  return _then(_self.copyWith(
followerUid: null == followerUid ? _self.followerUid : followerUid // ignore: cast_nullable_to_non_nullable
as String,artistId: null == artistId ? _self.artistId : artistId // ignore: cast_nullable_to_non_nullable
as String,artistName: null == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [CreatorFollow].
extension CreatorFollowPatterns on CreatorFollow {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreatorFollow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreatorFollow() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreatorFollow value)  $default,){
final _that = this;
switch (_that) {
case _CreatorFollow():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreatorFollow value)?  $default,){
final _that = this;
switch (_that) {
case _CreatorFollow() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String followerUid,  String artistId,  String artistName,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreatorFollow() when $default != null:
return $default(_that.followerUid,_that.artistId,_that.artistName,_that.createdAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String followerUid,  String artistId,  String artistName,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _CreatorFollow():
return $default(_that.followerUid,_that.artistId,_that.artistName,_that.createdAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String followerUid,  String artistId,  String artistName,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _CreatorFollow() when $default != null:
return $default(_that.followerUid,_that.artistId,_that.artistName,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreatorFollow implements CreatorFollow {
  const _CreatorFollow({required this.followerUid, required this.artistId, required this.artistName, required this.createdAt});
  factory _CreatorFollow.fromJson(Map<String, dynamic> json) => _$CreatorFollowFromJson(json);

@override final  String followerUid;
@override final  String artistId;
@override final  String artistName;
@override final  DateTime createdAt;

/// Create a copy of CreatorFollow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreatorFollowCopyWith<_CreatorFollow> get copyWith => __$CreatorFollowCopyWithImpl<_CreatorFollow>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreatorFollowToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreatorFollow&&(identical(other.followerUid, followerUid) || other.followerUid == followerUid)&&(identical(other.artistId, artistId) || other.artistId == artistId)&&(identical(other.artistName, artistName) || other.artistName == artistName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,followerUid,artistId,artistName,createdAt);

@override
String toString() {
  return 'CreatorFollow(followerUid: $followerUid, artistId: $artistId, artistName: $artistName, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$CreatorFollowCopyWith<$Res> implements $CreatorFollowCopyWith<$Res> {
  factory _$CreatorFollowCopyWith(_CreatorFollow value, $Res Function(_CreatorFollow) _then) = __$CreatorFollowCopyWithImpl;
@override @useResult
$Res call({
 String followerUid, String artistId, String artistName, DateTime createdAt
});




}
/// @nodoc
class __$CreatorFollowCopyWithImpl<$Res>
    implements _$CreatorFollowCopyWith<$Res> {
  __$CreatorFollowCopyWithImpl(this._self, this._then);

  final _CreatorFollow _self;
  final $Res Function(_CreatorFollow) _then;

/// Create a copy of CreatorFollow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? followerUid = null,Object? artistId = null,Object? artistName = null,Object? createdAt = null,}) {
  return _then(_CreatorFollow(
followerUid: null == followerUid ? _self.followerUid : followerUid // ignore: cast_nullable_to_non_nullable
as String,artistId: null == artistId ? _self.artistId : artistId // ignore: cast_nullable_to_non_nullable
as String,artistName: null == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$ContentReport {

 String get id; String get targetType; String get targetId; ContentReportReason get reason; String? get details; String? get reportedAuthorUid; DateTime get createdAt;
/// Create a copy of ContentReport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContentReportCopyWith<ContentReport> get copyWith => _$ContentReportCopyWithImpl<ContentReport>(this as ContentReport, _$identity);

  /// Serializes this ContentReport to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContentReport&&(identical(other.id, id) || other.id == id)&&(identical(other.targetType, targetType) || other.targetType == targetType)&&(identical(other.targetId, targetId) || other.targetId == targetId)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.details, details) || other.details == details)&&(identical(other.reportedAuthorUid, reportedAuthorUid) || other.reportedAuthorUid == reportedAuthorUid)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,targetType,targetId,reason,details,reportedAuthorUid,createdAt);

@override
String toString() {
  return 'ContentReport(id: $id, targetType: $targetType, targetId: $targetId, reason: $reason, details: $details, reportedAuthorUid: $reportedAuthorUid, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $ContentReportCopyWith<$Res>  {
  factory $ContentReportCopyWith(ContentReport value, $Res Function(ContentReport) _then) = _$ContentReportCopyWithImpl;
@useResult
$Res call({
 String id, String targetType, String targetId, ContentReportReason reason, String? details, String? reportedAuthorUid, DateTime createdAt
});




}
/// @nodoc
class _$ContentReportCopyWithImpl<$Res>
    implements $ContentReportCopyWith<$Res> {
  _$ContentReportCopyWithImpl(this._self, this._then);

  final ContentReport _self;
  final $Res Function(ContentReport) _then;

/// Create a copy of ContentReport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? targetType = null,Object? targetId = null,Object? reason = null,Object? details = freezed,Object? reportedAuthorUid = freezed,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as String,targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as ContentReportReason,details: freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String?,reportedAuthorUid: freezed == reportedAuthorUid ? _self.reportedAuthorUid : reportedAuthorUid // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ContentReport].
extension ContentReportPatterns on ContentReport {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContentReport value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContentReport() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContentReport value)  $default,){
final _that = this;
switch (_that) {
case _ContentReport():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContentReport value)?  $default,){
final _that = this;
switch (_that) {
case _ContentReport() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String targetType,  String targetId,  ContentReportReason reason,  String? details,  String? reportedAuthorUid,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContentReport() when $default != null:
return $default(_that.id,_that.targetType,_that.targetId,_that.reason,_that.details,_that.reportedAuthorUid,_that.createdAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String targetType,  String targetId,  ContentReportReason reason,  String? details,  String? reportedAuthorUid,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _ContentReport():
return $default(_that.id,_that.targetType,_that.targetId,_that.reason,_that.details,_that.reportedAuthorUid,_that.createdAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String targetType,  String targetId,  ContentReportReason reason,  String? details,  String? reportedAuthorUid,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _ContentReport() when $default != null:
return $default(_that.id,_that.targetType,_that.targetId,_that.reason,_that.details,_that.reportedAuthorUid,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ContentReport implements ContentReport {
  const _ContentReport({required this.id, required this.targetType, required this.targetId, required this.reason, this.details, this.reportedAuthorUid, required this.createdAt});
  factory _ContentReport.fromJson(Map<String, dynamic> json) => _$ContentReportFromJson(json);

@override final  String id;
@override final  String targetType;
@override final  String targetId;
@override final  ContentReportReason reason;
@override final  String? details;
@override final  String? reportedAuthorUid;
@override final  DateTime createdAt;

/// Create a copy of ContentReport
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContentReportCopyWith<_ContentReport> get copyWith => __$ContentReportCopyWithImpl<_ContentReport>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContentReportToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContentReport&&(identical(other.id, id) || other.id == id)&&(identical(other.targetType, targetType) || other.targetType == targetType)&&(identical(other.targetId, targetId) || other.targetId == targetId)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.details, details) || other.details == details)&&(identical(other.reportedAuthorUid, reportedAuthorUid) || other.reportedAuthorUid == reportedAuthorUid)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,targetType,targetId,reason,details,reportedAuthorUid,createdAt);

@override
String toString() {
  return 'ContentReport(id: $id, targetType: $targetType, targetId: $targetId, reason: $reason, details: $details, reportedAuthorUid: $reportedAuthorUid, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ContentReportCopyWith<$Res> implements $ContentReportCopyWith<$Res> {
  factory _$ContentReportCopyWith(_ContentReport value, $Res Function(_ContentReport) _then) = __$ContentReportCopyWithImpl;
@override @useResult
$Res call({
 String id, String targetType, String targetId, ContentReportReason reason, String? details, String? reportedAuthorUid, DateTime createdAt
});




}
/// @nodoc
class __$ContentReportCopyWithImpl<$Res>
    implements _$ContentReportCopyWith<$Res> {
  __$ContentReportCopyWithImpl(this._self, this._then);

  final _ContentReport _self;
  final $Res Function(_ContentReport) _then;

/// Create a copy of ContentReport
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? targetType = null,Object? targetId = null,Object? reason = null,Object? details = freezed,Object? reportedAuthorUid = freezed,Object? createdAt = null,}) {
  return _then(_ContentReport(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as String,targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as ContentReportReason,details: freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String?,reportedAuthorUid: freezed == reportedAuthorUid ? _self.reportedAuthorUid : reportedAuthorUid // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
