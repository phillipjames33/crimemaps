import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../../core/config/app_env.dart';
import '../../../core/config/compliance_constants.dart';
import '../../../core/mock/seed_data.dart';
import '../../../core/services/firebase_bootstrap.dart';
import '../../geo_radio/domain/track_model.dart';
import '../domain/track_upload_request.dart';

part 'creator_upload_repository.g.dart';

/// Thrown when an audio upload violates mandatory legal rights warranties,
/// missing electronic signatures, or invalid audio format specifications.
class RightsWarrantyViolationException implements Exception {
  final String message;
  const RightsWarrantyViolationException(this.message);

  @override
  String toString() => 'RightsWarrantyViolationException: $message';
}

/// Thrown when a live Firebase upload is attempted while signed out.
class CreatorAuthRequiredException implements Exception {
  final String message;
  const CreatorAuthRequiredException([
    this.message =
        'Sign in required: Please sign in to publish to Indie Stream/Podcast.',
  ]);

  @override
  String toString() => 'CreatorAuthRequiredException: $message';
}

/// Thrown when an audio or cover art transfer to Firebase Storage fails.
class TrackUploadException implements Exception {
  final String message;
  const TrackUploadException(this.message);

  @override
  String toString() => 'TrackUploadException: $message';
}

/// Generates a compact, valid 16-bit PCM mono RIFF/WAVE audio buffer in memory
/// (~24 KB for 1.5 s at 8 kHz) so emulator/web demo uploads produce a real
/// playable WAV file accepted by Firebase Storage rules and `onTrackUploaded`.
Uint8List generateDemoWavBytes({
  double durationSeconds = 1.5,
  int sampleRate = 8000,
}) {
  final int numSamples = (durationSeconds * sampleRate).round();
  const int channels = 1;
  const int bitsPerSample = 16;
  final int byteRate = sampleRate * channels * (bitsPerSample ~/ 8);
  const int blockAlign = channels * (bitsPerSample ~/ 8);
  final int dataSize = numSamples * blockAlign;
  final int fileSize = 36 + dataSize;

  final ByteData buffer = ByteData(44 + dataSize);
  // "RIFF" chunk descriptor
  buffer.setUint8(0, 0x52); // R
  buffer.setUint8(1, 0x49); // I
  buffer.setUint8(2, 0x46); // F
  buffer.setUint8(3, 0x46); // F
  buffer.setUint32(4, fileSize, Endian.little);
  // "WAVE" format
  buffer.setUint8(8, 0x57); // W
  buffer.setUint8(9, 0x41); // A
  buffer.setUint8(10, 0x56); // V
  buffer.setUint8(11, 0x45); // E
  // "fmt " subchunk
  buffer.setUint8(12, 0x66); // f
  buffer.setUint8(13, 0x6D); // m
  buffer.setUint8(14, 0x74); // t
  buffer.setUint8(15, 0x20); // space
  buffer.setUint32(16, 16, Endian.little); // PCM subchunk size
  buffer.setUint16(20, 1, Endian.little); // PCM audio format
  buffer.setUint16(22, channels, Endian.little);
  buffer.setUint32(24, sampleRate, Endian.little);
  buffer.setUint32(28, byteRate, Endian.little);
  buffer.setUint16(32, blockAlign, Endian.little);
  buffer.setUint16(34, bitsPerSample, Endian.little);
  // "data" subchunk
  buffer.setUint8(36, 0x64); // d
  buffer.setUint8(37, 0x61); // a
  buffer.setUint8(38, 0x74); // t
  buffer.setUint8(39, 0x61); // a
  buffer.setUint32(40, dataSize, Endian.little);

  // Soft warm synth triad (A3 + C#4 + E4) with fade-in/fade-out envelope.
  for (int i = 0; i < numSamples; i++) {
    final double t = i / sampleRate;
    final double env = math.min(1.0, i / (sampleRate * 0.08)) *
        math.min(1.0, (numSamples - i) / (sampleRate * 0.15));
    final double sample = (math.sin(2 * math.pi * 220.0 * t) * 0.45 +
            math.sin(2 * math.pi * 277.18 * t) * 0.30 +
            math.sin(2 * math.pi * 329.63 * t) * 0.25) *
        env *
        0.5;
    final int pcm = (sample * 32767).round().clamp(-32768, 32767);
    buffer.setInt16(44 + i * 2, pcm, Endian.little);
  }

  return buffer.buffer.asUint8List();
}

/// Result of automated no-nudity / SafeSearch screening for a Creator Portal cover photo.
class CoverPhotoSafetyResult {
  final bool allowed;
  final String? reason;
  final String fallbackCoverUrl;

  const CoverPhotoSafetyResult({
    required this.allowed,
    this.reason,
    this.fallbackCoverUrl = ComplianceConstants.genericTrackCoverUrl,
  });
}

/// Contract for indie creator audio uploads, rights validation, and published tracks.
abstract class CreatorUploadRepository {
  /// Whether live Firebase Auth + Storage + Firestore uploads are active.
  bool get isLiveFirebaseMode;

  /// Screens a candidate cover photo against Crime Maps' No-Nudity Policy
  /// before upload (Cloud Vision SafeSearch in live mode + format/size checks).
  Future<CoverPhotoSafetyResult> screenCoverPhoto({
    required Uint8List imageBytes,
    required String mimeType,
  });

  Future<IndieTrack> uploadTrack(
    TrackUploadRequest request, {
    UploadBinaryPayload? binaryPayload,
    void Function(double progress)? onProgress,
  });

  Future<List<IndieTrack>> fetchArtistTracks(String artistId);

  Future<void> updateTrackBoost({
    required String trackId,
    required String targetZip,
    required DateTime boostedUntil,
  });
}

class CreatorUploadRepositoryImpl implements CreatorUploadRepository {
  static const Uuid _uuid = Uuid();
  final List<IndieTrack> _mockTracks = <IndieTrack>[];
  final List<IndieTrack> _sessionLiveTracks = <IndieTrack>[];
  final bool Function()? _liveModeOverride;
  final String? Function()? _currentUidOverride;

  CreatorUploadRepositoryImpl({
    bool Function()? liveModeOverride,
    String? Function()? currentUidOverride,
  })  : _liveModeOverride = liveModeOverride,
        _currentUidOverride = currentUidOverride {
    _mockTracks.addAll(SeedData.buildSeedTracks());
  }

  @override
  bool get isLiveFirebaseMode =>
      _liveModeOverride?.call() ??
      (!AppEnv.useMockData && FirebaseBootstrap.isFirebaseReady);

  String? get _currentLiveUid {
    if (_currentUidOverride != null) {
      return _currentUidOverride();
    }
    if (!FirebaseBootstrap.isFirebaseReady) return null;
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  /// Normalizes any supported audio MIME type / extension to a canonical
  /// MIME type accepted by `storage.rules` & `onTrackUploaded`:
  /// `audio/mpeg`, `audio/wav`, `audio/mp4`, or `audio/aac`.
  ///
  /// `.m4a` files are always normalized to `audio/mp4` regardless of platform
  /// MIME variants (`audio/x-m4a`, `audio/m4a`, `audio/aac`, `audio/mp4a-latm`,
  /// `video/mp4`, `application/octet-stream`, or empty). Returns `null` if
  /// unsupported.
  static String? normalizeAudioMimeType(String mimeType, String fileName) {
    final String mime = mimeType.split(';').first.toLowerCase().trim();
    final String lowerName = fileName.toLowerCase().trim();

    if (lowerName.endsWith('.m4a')) {
      return 'audio/mp4';
    }
    if (mime == 'audio/mpeg' ||
        mime == 'audio/mp3' ||
        lowerName.endsWith('.mp3')) {
      return 'audio/mpeg';
    }
    if (mime == 'audio/wav' ||
        mime == 'audio/x-wav' ||
        mime == 'audio/wave' ||
        lowerName.endsWith('.wav')) {
      return 'audio/wav';
    }
    if (lowerName.endsWith('.aac') ||
        mime == 'audio/aac' ||
        mime == 'audio/x-aac') {
      return 'audio/aac';
    }
    if (mime == 'audio/mp4' ||
        mime == 'audio/x-m4a' ||
        mime == 'audio/m4a' ||
        mime == 'audio/mp4a-latm' ||
        lowerName.endsWith('.mp4')) {
      return 'audio/mp4';
    }
    return null;
  }

  /// Builds Firebase Storage [SettableMetadata] for an audio upload with
  /// canonical `contentType` and mandatory 100% indie rights warranty fields.
  static SettableMetadata buildAudioUploadMetadata({
    required String normalizedAudioMime,
    required String signedName,
    required DateTime signedAtUtc,
    required String attestationVersion,
  }) {
    return SettableMetadata(
      contentType: normalizedAudioMime,
      customMetadata: <String, String>{
        'owns100Percent': 'true',
        'signedName': signedName.trim(),
        'signedAt': signedAtUtc.toUtc().toIso8601String(),
        'attestationVersion': attestationVersion,
      },
    );
  }

  /// Builds Firebase Storage [SettableMetadata] for a cover photo upload with
  /// mandatory `cleanArtworkCertified` metadata matching `storage.rules`.
  static SettableMetadata buildCoverUploadMetadata({
    required String normalizedCoverMime,
  }) {
    return SettableMetadata(
      contentType: normalizedCoverMime,
      customMetadata: const <String, String>{
        'cleanArtworkCertified': 'true',
        'noNudityPolicyVersion': ComplianceConstants.noNudityPolicyVersion,
      },
    );
  }

  @override
  Future<CoverPhotoSafetyResult> screenCoverPhoto({
    required Uint8List imageBytes,
    required String mimeType,
  }) async {
    final ({String ext, String mime})? fmt =
        normalizeCoverFormat(mimeType, null);
    if (fmt == null) {
      return const CoverPhotoSafetyResult(
        allowed: false,
        reason: 'Cover art must be JPG, PNG, or WEBP.',
      );
    }
    if (imageBytes.isEmpty ||
        imageBytes.length > ComplianceConstants.maxCoverImageUploadBytes) {
      return const CoverPhotoSafetyResult(
        allowed: false,
        reason: 'Cover photo must be under 5 MB.',
      );
    }

    if (!isLiveFirebaseMode || _currentLiveUid == null) {
      // Offline / mock / pre-sign-in mode: local checks pass now; live Storage
      // upload still enforces server-side SafeSearch inside `onTrackUploaded`.
      return const CoverPhotoSafetyResult(allowed: true);
    }

    try {
      final HttpsCallable callable =
          FirebaseFunctions.instanceFor(region: 'us-central1')
              .httpsCallable('screenCoverImage');
      final HttpsCallableResult<dynamic> response =
          await callable.call<dynamic>(<String, dynamic>{
        'imageBase64': base64Encode(imageBytes),
        'mimeType': fmt.mime,
      });
      final Object? raw = response.data;
      if (raw is Map) {
        final bool allowed = raw['allowed'] == true;
        final String? reason = raw['reason'] is String
            ? (raw['reason'] as String).trim()
            : null;
        final String fallback = raw['fallbackCoverUrl'] is String &&
                (raw['fallbackCoverUrl'] as String).trim().isNotEmpty
            ? (raw['fallbackCoverUrl'] as String).trim()
            : ComplianceConstants.genericTrackCoverUrl;
        return CoverPhotoSafetyResult(
          allowed: allowed,
          reason: allowed
              ? null
              : (reason?.isNotEmpty == true
                  ? reason
                  : 'Photo blocked by Crime Maps No-Nudity Policy. Clean generic artwork will be used instead.'),
          fallbackCoverUrl: fallback,
        );
      }
      return const CoverPhotoSafetyResult(
        allowed: false,
        reason:
            'Automated photo safety screening returned an unexpected response. Please retry or use Generic Crime Maps Artwork.',
      );
    } on FirebaseFunctionsException catch (e) {
      final String msg = (e.message ?? '').trim();
      return CoverPhotoSafetyResult(
        allowed: false,
        reason: msg.isNotEmpty
            ? msg
            : 'Automated photo safety screening failed (${e.code}). Please retry or use Generic Crime Maps Artwork.',
      );
    } catch (_) {
      return const CoverPhotoSafetyResult(
        allowed: false,
        reason:
            'Could not verify photo safety right now. Please retry or use Generic Crime Maps Artwork.',
      );
    }
  }

  /// Maps Firebase Storage and file I/O upload failures into clear,
  /// user-actionable messages.
  static String describeUploadFailure(
    Object error, {
    required String fileName,
    required String normalizedMime,
  }) {
    if (error is TrackUploadException) return error.message;
    if (error is RightsWarrantyViolationException) return error.message;
    if (error is CreatorAuthRequiredException) return error.message;

    if (error is FileSystemException) {
      return 'Could not read "$fileName" from device storage. '
          'Please re-select the audio file and try again.';
    }

    if (error is FirebaseException) {
      switch (error.code) {
        case 'unauthorized':
        case 'permission-denied':
          return 'Upload rejected by storage security rules for "$fileName" '
              '($normalizedMime). Confirm you are signed in, the file is under '
              '25 MB, and your 100% rights warranty signature is filled in.';
        case 'unauthenticated':
          return 'Your sign-in session expired before uploading "$fileName". '
              'Please sign in again and retry.';
        case 'canceled':
          return 'Audio upload was canceled before finishing.';
        case 'retry-limit-exceeded':
          return 'Network timeout while uploading "$fileName". '
              'Check your connection and try again.';
        case 'quota-exceeded':
          return 'Storage quota temporarily reached. Please try again shortly.';
        case 'object-not-found':
          return 'Uploaded file "$fileName" could not be verified on storage. '
              'Please retry the upload.';
        default:
          final String detail = (error.message ?? '').trim();
          return detail.isNotEmpty
              ? 'Failed to upload "$fileName": $detail'
              : 'Failed to upload "$fileName" (${error.code}). Please retry.';
      }
    }

    return 'Failed to upload "$fileName": $error';
  }

  /// Normalizes cover art MIME type / filename to an image MIME accepted by
  /// `storage.rules` (`image/jpeg`, `image/png`, `image/webp`) and returns
  /// `(mimeType, ext)` or `null` if unsupported.
  static ({String mime, String ext})? normalizeCoverFormat(
    String? mimeType,
    String? fileName,
  ) {
    final String mime = (mimeType ?? '').toLowerCase().trim();
    final String name = (fileName ?? '').toLowerCase().trim();

    if (mime == 'image/png' || name.endsWith('.png')) {
      return (mime: 'image/png', ext: 'png');
    }
    if (mime == 'image/webp' || name.endsWith('.webp')) {
      return (mime: 'image/webp', ext: 'webp');
    }
    if (mime == 'image/jpeg' ||
        mime == 'image/jpg' ||
        name.endsWith('.jpg') ||
        name.endsWith('.jpeg')) {
      return (mime: 'image/jpeg', ext: 'jpg');
    }
    return null;
  }

  /// Produces a single-segment filename safe for `tracks/{uid}/{trackId}/{fileName}`.
  static String sanitizeFileName(String rawName, String fallbackExt) {
    final String trimmed = rawName.trim();
    final String base = trimmed.split(RegExp(r'[/\\]')).last;
    final String cleaned =
        base.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_').replaceAll(RegExp(r'_+'), '_');
    if (cleaned.isEmpty || cleaned == '.' || cleaned == '..') {
      return 'audio.$fallbackExt';
    }
    if (!cleaned.contains('.')) {
      return '$cleaned.$fallbackExt';
    }
    return cleaned;
  }

  String _validateWarrantyAndFormat(
    TrackUploadRequest request,
    UploadBinaryPayload? binaryPayload,
  ) {
    if (!request.owns100Percent) {
      throw const RightsWarrantyViolationException(
        'Upload blocked: You must warrant and attest that you own 100% of '
        'the master recording and publishing rights to this audio.',
      );
    }

    if (request.signedName.trim().length < 2) {
      throw const RightsWarrantyViolationException(
        'Upload blocked: A valid full legal electronic signature (at least 2 '
        'characters) is required to certify copyright ownership.',
      );
    }

    final String trimmedTitle = request.title.trim();
    if (trimmedTitle.isEmpty || trimmedTitle.length > 200) {
      throw const RightsWarrantyViolationException(
        'Upload blocked: Title must be between 1 and 200 characters.',
      );
    }

    final String? normalizedMime = normalizeAudioMimeType(
      request.audioMimeType,
      request.audioFileName,
    );
    if (normalizedMime == null) {
      throw const RightsWarrantyViolationException(
        'Upload blocked: Only MP3, WAV, M4A, AAC, and MP4 audio files are '
        'supported for Indie Stream/Podcast broadcasting.',
      );
    }

    final int effectiveSize = binaryPayload?.audioBytes?.length ?? request.audioSizeBytes;
    if (effectiveSize <= 0 ||
        effectiveSize > ComplianceConstants.maxAudioUploadBytes) {
      throw const RightsWarrantyViolationException(
        'Upload blocked: Audio file size must be between 1 byte and 25 MB.',
      );
    }

    if (binaryPayload?.hasCoverBytes == true) {
      if (binaryPayload!.coverBytes!.length >
          ComplianceConstants.maxCoverImageUploadBytes) {
        throw const RightsWarrantyViolationException(
          'Upload blocked: Cover art image exceeds the maximum allowed 5 MB limit.',
        );
      }
      final coverFmt = normalizeCoverFormat(
        binaryPayload.coverMimeType,
        binaryPayload.coverFileName ?? request.localCoverPath,
      );
      if (coverFmt == null) {
        throw const RightsWarrantyViolationException(
          'Upload blocked: Cover art must be JPG, PNG, or WEBP.',
        );
      }
    }

    return normalizedMime;
  }

  /// Maximum number of musical influence MBIDs accepted per uploaded track.
  static const int maxInfluenceMbids = 3;

  /// Normalizes, deduplicates, and caps musical influence MBIDs at
  /// [maxInfluenceMbids] (3).
  static List<String> normalizeInfluenceMbids(Iterable<String> raw) {
    final seen = <String>{};
    final out = <String>[];
    for (final entry in raw) {
      final normalized = entry.trim().toLowerCase();
      if (normalized.isEmpty || !seen.add(normalized)) continue;
      out.add(normalized);
      if (out.length >= maxInfluenceMbids) break;
    }
    return List<String>.unmodifiable(out);
  }

  @override
  Future<IndieTrack> uploadTrack(
    TrackUploadRequest request, {
    UploadBinaryPayload? binaryPayload,
    void Function(double progress)? onProgress,
  }) async {
    final String normalizedAudioMime =
        _validateWarrantyAndFormat(request, binaryPayload);
    final List<String> normalizedInfluenceMbids =
        normalizeInfluenceMbids(request.influenceMbids);

    final String trackId = 'trk-${_uuid.v4().substring(0, 8)}';
    final String fallbackExt = switch (normalizedAudioMime) {
      'audio/wav' => 'wav',
      'audio/mp4' => 'm4a',
      'audio/aac' => 'aac',
      _ => 'mp3',
    };
    final String safeAudioFileName =
        sanitizeFileName(request.audioFileName, fallbackExt);

    if (isLiveFirebaseMode) {
      final String? uid = _currentLiveUid;
      if (uid == null || uid.isEmpty) {
        throw const CreatorAuthRequiredException();
      }

      final bool hasBytes = binaryPayload?.hasAudioBytes == true;
      final bool hasLocalFile = !kIsWeb &&
          request.localAudioPath != null &&
          request.localAudioPath!.isNotEmpty &&
          !request.localAudioPath!.startsWith('mock://');

      if (!hasBytes && !hasLocalFile) {
        throw const RightsWarrantyViolationException(
          'No audio file data found. Pick an MP3, WAV, or M4A file or tap '
          '"Use Demo WAV Audio" to upload.',
        );
      }

      final bool hasCoverBytes = binaryPayload?.hasCoverBytes == true;
      final bool hasLocalCover = !kIsWeb &&
          request.localCoverPath != null &&
          request.localCoverPath!.isNotEmpty &&
          !request.localCoverPath!.startsWith('mock://');
      final bool hasCover = hasCoverBytes || hasLocalCover;

      onProgress?.call(0.03);

      final DateTime signedAtUtc = request.signedAt.toUtc();
      final IndieTrack initialTrack = IndieTrack(
        id: trackId,
        artistId: uid,
        artistName: request.artistName.trim(),
        title: request.title.trim(),
        genre: request.genre,
        audioUrl: '',
        coverArtUrl: ComplianceConstants.genericTrackCoverUrl,
        durationSec: 180,
        citySlug: request.citySlug,
        cityName: request.cityName.trim(),
        stateCode: request.stateCode.trim().toUpperCase(),
        zipCode: request.zipCode.trim(),
        rightsWarranty: RightsWarranty(
          owns100Percent: true,
          signedName: request.signedName.trim(),
          signedAt: signedAtUtc,
          version: request.attestationVersion,
        ),
        status: TrackStatus.processing,
        playCount: 0,
        likeCount: 0,
        influenceMbids: normalizedInfluenceMbids,
      );

      // 1. Create Firestore document matching `firestore.rules` `isValidTrackCreate`.
      final DocumentReference<Map<String, dynamic>> trackDocRef =
          FirebaseFirestore.instance.collection('tracks').doc(trackId);
      await trackDocRef.set(<String, dynamic>{
        'id': trackId,
        'artistId': uid,
        'artistName': initialTrack.artistName,
        'title': initialTrack.title,
        'genre': initialTrack.genre,
        'audioUrl': '',
        'coverArtUrl': ComplianceConstants.genericTrackCoverUrl,
        'durationSec': initialTrack.durationSec,
        'citySlug': initialTrack.citySlug,
        'cityName': initialTrack.cityName,
        'stateCode': initialTrack.stateCode,
        'zipCode': initialTrack.zipCode,
        'boostedUntil': null,
        'boostTargetZip': null,
        'rightsWarranty': <String, dynamic>{
          'owns100Percent': true,
          'signedName': initialTrack.rightsWarranty.signedName,
          'signedAt': Timestamp.fromDate(signedAtUtc),
          'version': initialTrack.rightsWarranty.version,
        },
        'status': 'processing',
        'playCount': 0,
        'likeCount': 0,
        'influenceMbids': normalizedInfluenceMbids,
        'createdAt': FieldValue.serverTimestamp(),
      });

      onProgress?.call(0.08);

      // 2. Upload audio to `tracks/$uid/$trackId/$safeAudioFileName`.
      final Reference audioRef = FirebaseStorage.instance
          .ref()
          .child('tracks/$uid/$trackId/$safeAudioFileName');
      final SettableMetadata audioMetadata = buildAudioUploadMetadata(
        normalizedAudioMime: normalizedAudioMime,
        signedName: request.signedName,
        signedAtUtc: signedAtUtc,
        attestationVersion: request.attestationVersion,
      );

      final UploadTask audioTask;
      if (hasBytes) {
        audioTask = audioRef.putData(binaryPayload!.audioBytes!, audioMetadata);
      } else {
        final File localAudioFile = File(request.localAudioPath!);
        if (!localAudioFile.existsSync()) {
          throw TrackUploadException(
            'Could not access "$safeAudioFileName" on this device. '
            'Please re-select the audio file from Downloads or Device Storage.',
          );
        }
        final int diskLength = localAudioFile.lengthSync();
        if (diskLength <= 0 ||
            diskLength > ComplianceConstants.maxAudioUploadBytes) {
          throw const RightsWarrantyViolationException(
            'Upload blocked: Audio file size must be between 1 byte and 25 MB.',
          );
        }
        audioTask = audioRef.putFile(localAudioFile, audioMetadata);
      }

      final double audioWeight = hasCover ? 0.72 : 0.84;
      final StreamSubscription<TaskSnapshot> audioSub =
          audioTask.snapshotEvents.listen(
        (TaskSnapshot snap) {
          if (snap.totalBytes > 0) {
            final double fraction =
                (snap.bytesTransferred / snap.totalBytes).clamp(0.0, 1.0);
            onProgress?.call(0.08 + fraction * audioWeight);
          }
        },
        onError: (Object _) {},
      );

      final String audioUrl;
      try {
        final TaskSnapshot audioSnap = await audioTask;
        audioUrl = await audioSnap.ref.getDownloadURL();
      } on FirebaseException catch (err) {
        throw TrackUploadException(
          describeUploadFailure(
            err,
            fileName: safeAudioFileName,
            normalizedMime: normalizedAudioMime,
          ),
        );
      } on FileSystemException catch (err) {
        throw TrackUploadException(
          describeUploadFailure(
            err,
            fileName: safeAudioFileName,
            normalizedMime: normalizedAudioMime,
          ),
        );
      } finally {
        await audioSub.cancel();
      }

      // 3. Optional cover art upload to `tracks/$uid/$trackId/cover.$ext`
      //    (matches `storage.rules` and `onTrackUploaded` SafeSearch handler).
      String coverUrl = ComplianceConstants.genericTrackCoverUrl;
      if (hasCover) {
        final coverFmt = normalizeCoverFormat(
              binaryPayload?.coverMimeType,
              binaryPayload?.coverFileName ?? request.localCoverPath,
            ) ??
            (mime: 'image/jpeg', ext: 'jpg');

        if (!hasCoverBytes) {
          final File localCoverFile = File(request.localCoverPath!);
          if (!localCoverFile.existsSync()) {
            throw const TrackUploadException(
              'Could not access the selected cover photo. Please re-select it or use Generic Crime Maps Artwork.',
            );
          }
          final int coverDiskLen = localCoverFile.lengthSync();
          if (coverDiskLen <= 0 ||
              coverDiskLen > ComplianceConstants.maxCoverImageUploadBytes) {
            throw const RightsWarrantyViolationException(
              'Upload blocked: Cover art image must be between 1 byte and 5 MB.',
            );
          }
        }

        final Reference coverRef = FirebaseStorage.instance
            .ref()
            .child('tracks/$uid/$trackId/cover.${coverFmt.ext}');
        final SettableMetadata coverMetadata = buildCoverUploadMetadata(
          normalizedCoverMime: coverFmt.mime,
        );

        final UploadTask coverTask = hasCoverBytes
            ? coverRef.putData(binaryPayload!.coverBytes!, coverMetadata)
            : coverRef.putFile(File(request.localCoverPath!), coverMetadata);

        final StreamSubscription<TaskSnapshot> coverSub =
            coverTask.snapshotEvents.listen(
          (TaskSnapshot snap) {
            if (snap.totalBytes > 0) {
              final double fraction =
                  (snap.bytesTransferred / snap.totalBytes).clamp(0.0, 1.0);
              onProgress?.call(0.80 + fraction * 0.12);
            }
          },
          onError: (Object _) {},
        );

        try {
          final TaskSnapshot coverSnap = await coverTask;
          coverUrl = await coverSnap.ref.getDownloadURL();
        } on FirebaseException catch (err) {
          throw TrackUploadException(
            describeUploadFailure(
              err,
              fileName: 'cover.${coverFmt.ext}',
              normalizedMime: coverFmt.mime,
            ),
          );
        } finally {
          await coverSub.cancel();
        }
      }

      onProgress?.call(0.95);

      // 4. Wait briefly for `onTrackUploaded` Cloud Function to flip status to
      //    `active` (or `rejected`), with a clean timeout fallback.
      final IndieTrack finalTrack = await _awaitBackendActivation(
        trackDocRef: trackDocRef,
        fallbackTrack: initialTrack.copyWith(
          audioUrl: audioUrl,
          coverArtUrl: coverUrl,
          status: TrackStatus.active,
        ),
      );

      onProgress?.call(1.0);

      _sessionLiveTracks.removeWhere((IndieTrack t) => t.id == finalTrack.id);
      _sessionLiveTracks.insert(0, finalTrack);
      return finalTrack;
    }

    // Local / Mock Mode
    onProgress?.call(0.35);
    onProgress?.call(0.85);

    final IndieTrack mockTrack = IndieTrack(
      id: trackId,
      artistId: request.artistId,
      artistName: request.artistName.trim(),
      title: request.title.trim(),
      genre: request.genre,
      audioUrl: request.localAudioPath ??
          'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
      coverArtUrl: request.localCoverPath ??
          ComplianceConstants.genericTrackCoverUrl,
      durationSec: 195,
      citySlug: request.citySlug,
      cityName: request.cityName.trim(),
      stateCode: request.stateCode.trim().toUpperCase(),
      zipCode: request.zipCode.trim(),
      rightsWarranty: RightsWarranty(
        owns100Percent: request.owns100Percent,
        signedName: request.signedName.trim(),
        signedAt: request.signedAt,
        version: request.attestationVersion,
      ),
      status: TrackStatus.active,
      playCount: 0,
      likeCount: 0,
      influenceMbids: normalizedInfluenceMbids,
    );

    _mockTracks.insert(0, mockTrack);
    onProgress?.call(1.0);
    return mockTrack;
  }

  Future<IndieTrack> _awaitBackendActivation({
    required DocumentReference<Map<String, dynamic>> trackDocRef,
    required IndieTrack fallbackTrack,
  }) async {
    try {
      await for (final DocumentSnapshot<Map<String, dynamic>> snap
          in trackDocRef.snapshots().timeout(const Duration(seconds: 6))) {
        final Map<String, dynamic>? data = snap.data();
        if (data == null) continue;
        final String status = (data['status'] as String?) ?? '';
        if (status == 'rejected') {
          final String reason = (data['rejectionReason'] as String?) ??
              'Track upload was rejected by rights compliance verification.';
          throw RightsWarrantyViolationException(reason);
        }
        if (status == 'active') {
          final IndieTrack? parsed = _trackFromFirestore(snap.id, data);
          if (parsed != null) {
            final String coverModerationStatus =
                (data['coverModerationStatus'] as String?) ?? '';
            final bool coverRejected =
                coverModerationStatus.startsWith('rejected_');
            final String resolvedCoverUrl = coverRejected
                ? ComplianceConstants.genericTrackCoverUrl
                : (parsed.coverArtUrl.isNotEmpty
                    ? parsed.coverArtUrl
                    : fallbackTrack.coverArtUrl);
            return parsed.copyWith(
              audioUrl: parsed.audioUrl.isNotEmpty
                  ? parsed.audioUrl
                  : fallbackTrack.audioUrl,
              coverArtUrl: resolvedCoverUrl,
            );
          }
          return fallbackTrack;
        }
      }
    } on TimeoutException {
      // Cloud Function activation may still be finishing cold start; return
      // the verified download URL so the track is playable immediately.
    } on RightsWarrantyViolationException {
      rethrow;
    } catch (_) {
      // Snapshot listener failure falls back cleanly to verified Storage URLs.
    }
    return fallbackTrack;
  }

  @override
  Future<List<IndieTrack>> fetchArtistTracks(String artistId) async {
    if (isLiveFirebaseMode) {
      final String effectiveUid = artistId.trim().isNotEmpty
          ? artistId.trim()
          : (_currentLiveUid ?? '');

      final Map<String, IndieTrack> byId = <String, IndieTrack>{};

      if (effectiveUid.isNotEmpty) {
        for (final IndieTrack localTrack in _sessionLiveTracks) {
          if (localTrack.artistId == effectiveUid) {
            byId[localTrack.id] = localTrack;
          }
        }
        try {
          final QuerySnapshot<Map<String, dynamic>> snapshot =
              await FirebaseFirestore.instance
                  .collection('tracks')
                  .where('artistId', isEqualTo: effectiveUid)
                  .limit(50)
                  .get();
          for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
              in snapshot.docs) {
            final IndieTrack? parsed = _trackFromFirestore(doc.id, doc.data());
            if (parsed != null) {
              byId[parsed.id] = parsed;
            }
          }
        } catch (_) {
          // Preserve any session-uploaded tracks on transient network errors.
        }
        return byId.values.toList(growable: false);
      }

      // Signed out on live Firebase: cleanly show active community streams
      // without triggering permission-denied on private processing docs.
      try {
        final QuerySnapshot<Map<String, dynamic>> snapshot =
            await FirebaseFirestore.instance
                .collection('tracks')
                .where('status', isEqualTo: 'active')
                .limit(20)
                .get();
        for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
            in snapshot.docs) {
          final IndieTrack? parsed = _trackFromFirestore(doc.id, doc.data());
          if (parsed != null) {
            byId[parsed.id] = parsed;
          }
        }
      } catch (_) {
        // Ignore and fall back to empty list if offline.
      }
      return byId.values.toList(growable: false);
    }

    if (artistId.isEmpty) {
      return List<IndieTrack>.unmodifiable(_mockTracks);
    }
    return _mockTracks
        .where((IndieTrack track) =>
            track.artistId == artistId || track.artistId.contains('artist-'))
        .toList();
  }

  @override
  Future<void> updateTrackBoost({
    required String trackId,
    required String targetZip,
    required DateTime boostedUntil,
  }) async {
    if (isLiveFirebaseMode) {
      // Note: `firestore.rules` restricts client `update` on `tracks` to
      // `flagged_dmca`, `playCount`, and `likeCount` (server/RevenueCat webhook
      // persists verified boosts). Handle permission-denied gracefully so
      // boosting never crashes the Creator Portal screen.
      try {
        await FirebaseFirestore.instance
            .collection('tracks')
            .doc(trackId)
            .update(<String, dynamic>{
          'boostTargetZip': targetZip,
          'boostedUntil': Timestamp.fromDate(boostedUntil.toUtc()),
        });
      } on FirebaseException catch (_) {
        // Expected under production rules until backend webhook writes boost.
      } catch (_) {
        // Keep local UI optimistic update intact.
      }

      final int liveIndex =
          _sessionLiveTracks.indexWhere((IndieTrack t) => t.id == trackId);
      if (liveIndex != -1) {
        _sessionLiveTracks[liveIndex] = _sessionLiveTracks[liveIndex].copyWith(
          boostTargetZip: targetZip,
          boostedUntil: boostedUntil,
        );
      }
    }

    final int index = _mockTracks.indexWhere((IndieTrack t) => t.id == trackId);
    if (index != -1) {
      final IndieTrack current = _mockTracks[index];
      _mockTracks[index] = current.copyWith(
        boostTargetZip: targetZip,
        boostedUntil: boostedUntil,
      );
    }
  }

  IndieTrack? _trackFromFirestore(String id, Map<String, dynamic> data) {
    try {
      final Map<String, dynamic> json =
          _normalizeFirestoreValue(data) as Map<String, dynamic>;
      json['id'] = (json['id'] as String?)?.isNotEmpty == true ? json['id'] : id;
      json['audioUrl'] = (json['audioUrl'] as String?) ?? '';
      json['coverArtUrl'] = (json['coverArtUrl'] as String?) ?? '';
      json['durationSec'] = (json['durationSec'] as num?)?.toInt() ?? 180;
      json['citySlug'] = (json['citySlug'] as String?) ?? 'atlanta';
      json['cityName'] = (json['cityName'] as String?) ?? 'Atlanta';
      json['stateCode'] = (json['stateCode'] as String?) ?? 'GA';
      json['zipCode'] = (json['zipCode'] as String?) ?? '30308';
      json['playCount'] = (json['playCount'] as num?)?.toInt() ?? 0;
      json['likeCount'] = (json['likeCount'] as num?)?.toInt() ?? 0;
      final rawInfluences = json['influenceMbids'];
      json['influenceMbids'] = rawInfluences is List
          ? normalizeInfluenceMbids(
              rawInfluences.whereType<String>(),
            )
          : const <String>[];
      return IndieTrack.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  dynamic _normalizeFirestoreValue(dynamic value) {
    if (value is Timestamp) {
      return value.toDate().toUtc().toIso8601String();
    }
    if (value is Map) {
      return <String, dynamic>{
        for (final MapEntry<dynamic, dynamic> entry in value.entries)
          entry.key.toString(): _normalizeFirestoreValue(entry.value),
      };
    }
    if (value is List) {
      return value.map<dynamic>(_normalizeFirestoreValue).toList();
    }
    return value;
  }
}

@Riverpod(keepAlive: true)
CreatorUploadRepository creatorUploadRepository(Ref ref) {
  return CreatorUploadRepositoryImpl();
}
