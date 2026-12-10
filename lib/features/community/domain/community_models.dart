import 'package:freezed_annotation/freezed_annotation.dart';

part 'community_models.freezed.dart';
part 'community_models.g.dart';

/// Public hosting base URL for live-updating shareable Live Pin threads.
const String kLivePinShareBaseUrl = 'https://crimemaps-515702.web.app/pin';

/// Supported target categories for Live Pins and per-pin community threads.
enum LivePinTargetType {
  @JsonValue('incident')
  incident,
  @JsonValue('track')
  track,
  @JsonValue('memorial')
  memorial,
}

extension LivePinTargetTypeX on LivePinTargetType {
  /// Exact wire string stored in Firestore `live_pins.targetType` and
  /// `pin_comments/{targetType}_{targetId}`.
  String get wireValue => switch (this) {
        LivePinTargetType.incident => 'incident',
        LivePinTargetType.track => 'track',
        LivePinTargetType.memorial => 'memorial',
      };

  /// User-facing category badge label.
  String get displayLabel => switch (this) {
        LivePinTargetType.incident => 'Mugshot / Arrest',
        LivePinTargetType.track => 'Music & Podcast',
        LivePinTargetType.memorial => 'Hip-Hop Memorial',
      };

  /// Canonical Firestore `pin_comments` document key (`${targetType}_${targetId}`).
  String targetKey(String targetId) => '${wireValue}_${targetId.trim()}';

  static LivePinTargetType fromWireValue(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'track' => LivePinTargetType.track,
      'memorial' => LivePinTargetType.memorial,
      _ => LivePinTargetType.incident,
    };
  }
}

/// Shareable, live-updating community pin backed by `live_pins/{livePinId}`.
@freezed
abstract class LivePin with _$LivePin {
  const factory LivePin({
    required String id,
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
    @Default(0) int commentCount,
    @Default(0) int upvotes,
    @Default(0) int downvotes,
    @Default(false) bool isRedacted,
    required DateTime createdAt,
    required DateTime lastActivityAt,
  }) = _LivePin;

  factory LivePin.fromJson(Map<String, dynamic> json) =>
      _$LivePinFromJson(json);

  static String buildShareUrl(String livePinId) =>
      '$kLivePinShareBaseUrl/${Uri.encodeComponent(livePinId.trim())}';
}

extension LivePinX on LivePin {
  /// Public web URL (`https://crimemaps-515702.web.app/pin/<id>`) that updates
  /// live when shared via SMS or social apps.
  String get shareUrl => LivePin.buildShareUrl(id);

  int get netScore => upvotes - downvotes;
}

/// Realtime comment in `live_pins/{id}/comments/{commentId}` or
/// `pin_comments/{targetType}_{targetId}/comments/{commentId}`.
@freezed
abstract class PinComment with _$PinComment {
  const factory PinComment({
    required String id,
    required String authorUid,
    required String authorName,
    required String text,
    @Default(0) int upvotes,
    @Default(0) int downvotes,
    required DateTime createdAt,
  }) = _PinComment;

  factory PinComment.fromJson(Map<String, dynamic> json) =>
      _$PinCommentFromJson(json);
}

extension PinCommentX on PinComment {
  int get netScore => upvotes - downvotes;
}

/// Creator follow record stored in `creator_follows/{followerUid}_{artistId}`.
@freezed
abstract class CreatorFollow with _$CreatorFollow {
  const factory CreatorFollow({
    required String followerUid,
    required String artistId,
    required String artistName,
    required DateTime createdAt,
  }) = _CreatorFollow;

  factory CreatorFollow.fromJson(Map<String, dynamic> json) =>
      _$CreatorFollowFromJson(json);
}

/// Apple Guideline 1.2 moderation reasons for flagging abusive UGC.
enum ContentReportReason {
  @JsonValue('spam')
  spam,
  @JsonValue('harassment')
  harassment,
  @JsonValue('hate_speech')
  hateSpeech,
  @JsonValue('personal_info')
  personalInfo,
  @JsonValue('illegal_content')
  illegalContent,
  @JsonValue('other')
  other,
}

extension ContentReportReasonX on ContentReportReason {
  /// Exact wire value stored in Firestore `content_reports.reason`.
  String get wireValue => switch (this) {
        ContentReportReason.spam => 'spam',
        ContentReportReason.harassment => 'harassment',
        ContentReportReason.hateSpeech => 'hate_speech',
        ContentReportReason.personalInfo => 'personal_info',
        ContentReportReason.illegalContent => 'illegal_content',
        ContentReportReason.other => 'other',
      };

  /// User-facing label shown in the moderation report selector.
  String get displayLabel => switch (this) {
        ContentReportReason.spam => 'Spam or Scam',
        ContentReportReason.harassment => 'Harassment or Threats',
        ContentReportReason.hateSpeech => 'Hate Speech',
        ContentReportReason.personalInfo => 'Private Personal Info',
        ContentReportReason.illegalContent => 'Illegal or Dangerous Content',
        ContentReportReason.other => 'Other Policy Violation',
      };

  /// Brief explanation displayed beneath each reason in the report dialog.
  String get description => switch (this) {
        ContentReportReason.spam =>
          'Repetitive promotions, fake links, or bot activity.',
        ContentReportReason.harassment =>
          'Targeted abuse, bullying, or threats of harm.',
        ContentReportReason.hateSpeech =>
          'Slurs or attacks targeting a protected group.',
        ContentReportReason.personalInfo =>
          'Private home address, phone number, or doxxing.',
        ContentReportReason.illegalContent =>
          'Unlawful activity or imminent public safety risk.',
        ContentReportReason.other =>
          'Violates Crime Maps community safety standards.',
      };

  static ContentReportReason? tryFromWireValue(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'spam' => ContentReportReason.spam,
      'harassment' => ContentReportReason.harassment,
      'hate_speech' => ContentReportReason.hateSpeech,
      'personal_info' => ContentReportReason.personalInfo,
      'illegal_content' => ContentReportReason.illegalContent,
      'other' => ContentReportReason.other,
      _ => null,
    };
  }
}

/// Immutable UGC moderation report stored in `content_reports/{reportId}`.
@freezed
abstract class ContentReport with _$ContentReport {
  const factory ContentReport({
    required String id,
    required String targetType,
    required String targetId,
    required ContentReportReason reason,
    String? details,
    String? reportedAuthorUid,
    required DateTime createdAt,
  }) = _ContentReport;

  factory ContentReport.fromJson(Map<String, dynamic> json) =>
      _$ContentReportFromJson(json);
}
