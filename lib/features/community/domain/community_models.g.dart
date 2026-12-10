// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'community_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LivePin _$LivePinFromJson(Map<String, dynamic> json) => _LivePin(
  id: json['id'] as String,
  targetType: $enumDecode(_$LivePinTargetTypeEnumMap, json['targetType']),
  targetId: json['targetId'] as String,
  title: json['title'] as String,
  subtitle: json['subtitle'] as String,
  cityKey: json['cityKey'] as String,
  lat: (json['lat'] as num).toDouble(),
  lng: (json['lng'] as num).toDouble(),
  previewImageUrl: json['previewImageUrl'] as String?,
  creatorUid: json['creatorUid'] as String,
  creatorName: json['creatorName'] as String,
  initialComment: json['initialComment'] as String,
  commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
  upvotes: (json['upvotes'] as num?)?.toInt() ?? 0,
  downvotes: (json['downvotes'] as num?)?.toInt() ?? 0,
  isRedacted: json['isRedacted'] as bool? ?? false,
  createdAt: DateTime.parse(json['createdAt'] as String),
  lastActivityAt: DateTime.parse(json['lastActivityAt'] as String),
);

Map<String, dynamic> _$LivePinToJson(_LivePin instance) => <String, dynamic>{
  'id': instance.id,
  'targetType': _$LivePinTargetTypeEnumMap[instance.targetType]!,
  'targetId': instance.targetId,
  'title': instance.title,
  'subtitle': instance.subtitle,
  'cityKey': instance.cityKey,
  'lat': instance.lat,
  'lng': instance.lng,
  'previewImageUrl': instance.previewImageUrl,
  'creatorUid': instance.creatorUid,
  'creatorName': instance.creatorName,
  'initialComment': instance.initialComment,
  'commentCount': instance.commentCount,
  'upvotes': instance.upvotes,
  'downvotes': instance.downvotes,
  'isRedacted': instance.isRedacted,
  'createdAt': instance.createdAt.toIso8601String(),
  'lastActivityAt': instance.lastActivityAt.toIso8601String(),
};

const _$LivePinTargetTypeEnumMap = {
  LivePinTargetType.incident: 'incident',
  LivePinTargetType.track: 'track',
  LivePinTargetType.memorial: 'memorial',
};

_PinComment _$PinCommentFromJson(Map<String, dynamic> json) => _PinComment(
  id: json['id'] as String,
  authorUid: json['authorUid'] as String,
  authorName: json['authorName'] as String,
  text: json['text'] as String,
  upvotes: (json['upvotes'] as num?)?.toInt() ?? 0,
  downvotes: (json['downvotes'] as num?)?.toInt() ?? 0,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$PinCommentToJson(_PinComment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'authorUid': instance.authorUid,
      'authorName': instance.authorName,
      'text': instance.text,
      'upvotes': instance.upvotes,
      'downvotes': instance.downvotes,
      'createdAt': instance.createdAt.toIso8601String(),
    };

_CreatorFollow _$CreatorFollowFromJson(Map<String, dynamic> json) =>
    _CreatorFollow(
      followerUid: json['followerUid'] as String,
      artistId: json['artistId'] as String,
      artistName: json['artistName'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$CreatorFollowToJson(_CreatorFollow instance) =>
    <String, dynamic>{
      'followerUid': instance.followerUid,
      'artistId': instance.artistId,
      'artistName': instance.artistName,
      'createdAt': instance.createdAt.toIso8601String(),
    };

_ContentReport _$ContentReportFromJson(Map<String, dynamic> json) =>
    _ContentReport(
      id: json['id'] as String,
      targetType: json['targetType'] as String,
      targetId: json['targetId'] as String,
      reason: $enumDecode(_$ContentReportReasonEnumMap, json['reason']),
      details: json['details'] as String?,
      reportedAuthorUid: json['reportedAuthorUid'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$ContentReportToJson(_ContentReport instance) =>
    <String, dynamic>{
      'id': instance.id,
      'targetType': instance.targetType,
      'targetId': instance.targetId,
      'reason': _$ContentReportReasonEnumMap[instance.reason]!,
      'details': instance.details,
      'reportedAuthorUid': instance.reportedAuthorUid,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$ContentReportReasonEnumMap = {
  ContentReportReason.spam: 'spam',
  ContentReportReason.harassment: 'harassment',
  ContentReportReason.hateSpeech: 'hate_speech',
  ContentReportReason.personalInfo: 'personal_info',
  ContentReportReason.illegalContent: 'illegal_content',
  ContentReportReason.other: 'other',
};
