import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../geo_radio/domain/track_model.dart';
import '../data/creator_upload_repository.dart';
import '../domain/track_upload_request.dart';

part 'creator_portal_controller.g.dart';

/// State of the Indie Creator Portal: track uploading, live progress, errors,
/// and published catalog.
class CreatorPortalState {
  final bool isUploading;
  final double uploadProgress;
  final String? uploadStatusMessage;
  final String? uploadError;
  final IndieTrack? lastUploadedTrack;
  final List<IndieTrack> publishedTracks;
  final bool isLiveFirebaseMode;

  const CreatorPortalState({
    this.isUploading = false,
    this.uploadProgress = 0.0,
    this.uploadStatusMessage,
    this.uploadError,
    this.lastUploadedTrack,
    this.publishedTracks = const <IndieTrack>[],
    this.isLiveFirebaseMode = false,
  });

  CreatorPortalState copyWith({
    bool? isUploading,
    double? uploadProgress,
    String? uploadStatusMessage,
    bool clearStatusMessage = false,
    String? uploadError,
    IndieTrack? lastUploadedTrack,
    List<IndieTrack>? publishedTracks,
    bool? isLiveFirebaseMode,
    bool clearError = false,
  }) {
    return CreatorPortalState(
      isUploading: isUploading ?? this.isUploading,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      uploadStatusMessage: clearStatusMessage
          ? null
          : (uploadStatusMessage ?? this.uploadStatusMessage),
      uploadError: clearError ? null : (uploadError ?? this.uploadError),
      lastUploadedTrack: lastUploadedTrack ?? this.lastUploadedTrack,
      publishedTracks: publishedTracks ?? this.publishedTracks,
      isLiveFirebaseMode: isLiveFirebaseMode ?? this.isLiveFirebaseMode,
    );
  }
}

@Riverpod(keepAlive: true)
class CreatorPortalController extends _$CreatorPortalController {
  @override
  FutureOr<CreatorPortalState> build() async {
    final CreatorUploadRepository repository =
        ref.watch(creatorUploadRepositoryProvider);
    final List<IndieTrack> tracks = await repository.fetchArtistTracks('');
    return CreatorPortalState(
      publishedTracks: tracks,
      isLiveFirebaseMode: repository.isLiveFirebaseMode,
    );
  }

  /// Refreshes the published catalog (e.g. after signing in or out).
  Future<void> refreshTracks({String artistId = ''}) async {
    final CreatorUploadRepository repository =
        ref.read(creatorUploadRepositoryProvider);
    final List<IndieTrack> tracks =
        await repository.fetchArtistTracks(artistId);
    final CreatorPortalState current = state.valueOrNull ??
        CreatorPortalState(isLiveFirebaseMode: repository.isLiveFirebaseMode);
    state = AsyncData<CreatorPortalState>(
      current.copyWith(
        publishedTracks: tracks,
        isLiveFirebaseMode: repository.isLiveFirebaseMode,
      ),
    );
  }

  static String _statusLabelForProgress(double progress) {
    if (progress < 0.08) return 'Creating track record...';
    if (progress < 0.80) {
      return 'Uploading audio (${(progress * 100).round()}%)...';
    }
    if (progress < 0.94) {
      return 'Uploading cover art (${(progress * 100).round()}%)...';
    }
    return 'Activating on Indie Stream/Podcast...';
  }

  /// Validates the legal rights warranty and uploads the indie track/podcast.
  Future<IndieTrack?> uploadTrack(
    TrackUploadRequest request, {
    UploadBinaryPayload? binaryPayload,
  }) async {
    final CreatorPortalState current = state.valueOrNull ??
        CreatorPortalState(
          isLiveFirebaseMode:
              ref.read(creatorUploadRepositoryProvider).isLiveFirebaseMode,
        );

    if (!request.owns100Percent) {
      state = AsyncData<CreatorPortalState>(
        current.copyWith(
          uploadError:
              'Mandatory Warranty: You must attest that you own 100% of master '
              'recording and publishing rights.',
        ),
      );
      throw const RightsWarrantyViolationException(
        '100% rights ownership must be attested.',
      );
    }

    if (request.signedName.trim().length < 2) {
      state = AsyncData<CreatorPortalState>(
        current.copyWith(
          uploadError:
              'Digital Signature: Please type your full legal name to execute '
              'the rights warranty.',
        ),
      );
      throw const RightsWarrantyViolationException(
        'Full electronic signature required.',
      );
    }

    state = AsyncData<CreatorPortalState>(
      current.copyWith(
        isUploading: true,
        uploadProgress: 0.02,
        uploadStatusMessage: 'Preparing upload...',
        clearError: true,
      ),
    );

    try {
      final CreatorUploadRepository repository =
          ref.read(creatorUploadRepositoryProvider);
      final IndieTrack track = await repository.uploadTrack(
        request,
        binaryPayload: binaryPayload,
        onProgress: (double progress) {
          final CreatorPortalState? latest = state.valueOrNull;
          if (latest == null) return;
          final double clamped = progress.clamp(0.0, 1.0);
          state = AsyncData<CreatorPortalState>(
            latest.copyWith(
              isUploading: true,
              uploadProgress: clamped,
              uploadStatusMessage: _statusLabelForProgress(clamped),
            ),
          );
        },
      );

      final CreatorPortalState latestAfter = state.valueOrNull ?? current;
      final List<IndieTrack> updatedList = <IndieTrack>[
        track,
        ...latestAfter.publishedTracks
            .where((IndieTrack t) => t.id != track.id),
      ];

      state = AsyncData<CreatorPortalState>(
        latestAfter.copyWith(
          isUploading: false,
          uploadProgress: 0.0,
          clearStatusMessage: true,
          lastUploadedTrack: track,
          publishedTracks: updatedList,
        ),
      );
      return track;
    } catch (e) {
      final String msg = e
          .toString()
          .replaceFirst('CreatorAuthRequiredException: ', '')
          .replaceFirst('RightsWarrantyViolationException: ', '')
          .replaceFirst('TrackUploadException: ', '')
          .replaceFirst('Exception: ', '');
      final CreatorPortalState latestErr = state.valueOrNull ?? current;
      state = AsyncData<CreatorPortalState>(
        latestErr.copyWith(
          isUploading: false,
          uploadProgress: 0.0,
          clearStatusMessage: true,
          uploadError: msg,
        ),
      );
      rethrow;
    }
  }

  /// Updates local boost metadata for an active track.
  Future<void> updateTrackBoost({
    required String trackId,
    required String targetZip,
    required DateTime boostedUntil,
  }) async {
    await ref.read(creatorUploadRepositoryProvider).updateTrackBoost(
          trackId: trackId,
          targetZip: targetZip,
          boostedUntil: boostedUntil,
        );

    final CreatorPortalState? currentState = state.valueOrNull;
    if (currentState != null) {
      final List<IndieTrack> updated =
          currentState.publishedTracks.map((IndieTrack t) {
        if (t.id == trackId) {
          return t.copyWith(
            boostTargetZip: targetZip,
            boostedUntil: boostedUntil,
          );
        }
        return t;
      }).toList();

      state = AsyncData<CreatorPortalState>(
        currentState.copyWith(publishedTracks: updated),
      );
    }
  }
}
