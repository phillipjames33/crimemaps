import 'track_model.dart';

/// Repository contract for geo-aware independent music discovery and DMCA hiding.
abstract class TrackRepository {
  /// Returns active indie tracks prioritizing boosted & city-matched tracks first.
  Future<List<IndieTrack>> fetchGeoQueue({
    required String citySlug,
    String? zipCode,
    String? genre,
    int limit = 50,
  });

  Future<void> toggleLike(String trackId);

  Future<void> incrementPlayCount(String trackId);

  /// Immediately marks a track as `flagged_dmca` so it disappears from public queries.
  Future<void> flagTrackDmca(String trackId);

  /// Adds a newly uploaded creator track (requires verified 100% ownership warranty).
  ///
  /// Pass [alreadyPersisted] as `true` when `CreatorUploadRepository` has
  /// already created the Firestore document and uploaded to Cloud Storage so
  /// the track is immediately registered in the local discovery mirror without
  /// overwriting the server document back to `processing`.
  Future<IndieTrack> publishTrack(
    IndieTrack track, {
    bool alreadyPersisted = false,
  });

  /// Applies a geo-targeted boost for a city/ZIP code.
  Future<void> boostTrack({
    required String trackId,
    required String targetZip,
    required DateTime boostedUntil,
  });
}
