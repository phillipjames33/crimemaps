import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'track_upload_request.freezed.dart';
part 'track_upload_request.g.dart';

/// Pure-Dart binary payload carried alongside [TrackUploadRequest] for
/// cross-platform (Android, iOS, and Web) Firebase Storage uploads.
///
/// Kept outside the Freezed JSON schema so `TrackUploadRequest` remains 100%
/// JSON-serializable without binary blobs.
class UploadBinaryPayload {
  final Uint8List? audioBytes;
  final Uint8List? coverBytes;
  final String? coverFileName;
  final String? coverMimeType;

  const UploadBinaryPayload({
    this.audioBytes,
    this.coverBytes,
    this.coverFileName,
    this.coverMimeType,
  });

  bool get hasAudioBytes => audioBytes != null && audioBytes!.isNotEmpty;
  bool get hasCoverBytes => coverBytes != null && coverBytes!.isNotEmpty;
}

@freezed
abstract class TrackUploadRequest with _$TrackUploadRequest {
  const factory TrackUploadRequest({
    required String artistId,
    required String artistName,
    required String title,
    required String genre,
    required String citySlug,
    required String cityName,
    required String stateCode,
    required String zipCode,
    required String audioFileName,
    required String audioMimeType,
    required int audioSizeBytes,
    String? localAudioPath,
    String? localCoverPath,
    required bool owns100Percent,
    required String signedName,
    required DateTime signedAt,
    required String attestationVersion,
    @Default(<String>[]) List<String> influenceMbids,
  }) = _TrackUploadRequest;

  factory TrackUploadRequest.fromJson(Map<String, dynamic> json) =>
      _$TrackUploadRequestFromJson(json);
}
