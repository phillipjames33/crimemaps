import '../../../core/geo/geohash_util.dart';
import '../../camera_radar/domain/camera_model.dart';
import '../../memorials/domain/memorial_model.dart';

/// Pure visibility evaluator for the 30-second intro reveal + GPS proximity
/// auto-fade system for Public Cameras and Hip-Hop Memorials.
class MapVisibilityFilter {
  const MapVisibilityFilter._();

  /// Duration for which all enabled cameras and memorials remain visible
  /// immediately after opening the map so users see where they are located.
  static const Duration introRevealDuration = Duration(seconds: 30);

  /// Live GPS proximity radius (~400m) within which faded public cameras
  /// reappear on the map and trigger civic transparency notices.
  static const double defaultCameraProximityMeters = 400.0;

  /// Live GPS proximity radius (~500m) within which faded Hip-Hop Memorials
  /// reappear on the map and trigger a subtle memorial proximity banner.
  static const double defaultMemorialProximityMeters = 500.0;

  /// Returns the subset of [cameras] that should be rendered on the map.
  ///
  /// - When [showCamerasLayer] is `false`, returns empty.
  /// - While [introRevealActive] is `true` OR [camerasAlwaysOn] is `true`,
  ///   returns all [cameras].
  /// - After the 30s intro reveal ends (with [camerasAlwaysOn] `false`),
  ///   returns only cameras within [proximityMeters] of live GPS
  ///   ([userLat], [userLng]).
  static List<PublicCamera> visibleCameras({
    required List<PublicCamera> cameras,
    required bool showCamerasLayer,
    required bool introRevealActive,
    required bool camerasAlwaysOn,
    double? userLat,
    double? userLng,
    double proximityMeters = defaultCameraProximityMeters,
  }) {
    if (!showCamerasLayer || cameras.isEmpty) {
      return const <PublicCamera>[];
    }
    if (introRevealActive || camerasAlwaysOn) {
      return cameras;
    }
    if (userLat == null || userLng == null) {
      return const <PublicCamera>[];
    }
    return cameras.where((PublicCamera camera) {
      final distance = GeohashUtil.haversineDistanceMeters(
        lat1: userLat,
        lng1: userLng,
        lat2: camera.latitude,
        lng2: camera.longitude,
      );
      return distance <= proximityMeters;
    }).toList(growable: false);
  }

  /// Returns the subset of [memorials] that should be rendered on the map.
  ///
  /// - When [showMemorialsLayer] is `false`, returns empty.
  /// - While [introRevealActive] is `true` OR [memorialsAlwaysOn] is `true`,
  ///   returns all [memorials].
  /// - After the 30s intro reveal ends (with [memorialsAlwaysOn] `false`),
  ///   returns only memorials within [proximityMeters] of live GPS
  ///   ([userLat], [userLng]).
  static List<HipHopMemorial> visibleMemorials({
    required List<HipHopMemorial> memorials,
    required bool showMemorialsLayer,
    required bool introRevealActive,
    required bool memorialsAlwaysOn,
    double? userLat,
    double? userLng,
    double proximityMeters = defaultMemorialProximityMeters,
  }) {
    if (!showMemorialsLayer || memorials.isEmpty) {
      return const <HipHopMemorial>[];
    }
    if (introRevealActive || memorialsAlwaysOn) {
      return memorials;
    }
    if (userLat == null || userLng == null) {
      return const <HipHopMemorial>[];
    }
    return memorials.where((HipHopMemorial memorial) {
      final distance = GeohashUtil.haversineDistanceMeters(
        lat1: userLat,
        lng1: userLng,
        lat2: memorial.latitude,
        lng2: memorial.longitude,
      );
      return distance <= proximityMeters;
    }).toList(growable: false);
  }

  /// Returns the closest memorial within [proximityMeters] of ([userLat], [userLng]),
  /// along with its distance in meters, or `null` if none is nearby.
  static ({HipHopMemorial memorial, double distanceMeters})?
      findNearestMemorialWithinRadius({
    required List<HipHopMemorial> memorials,
    required double userLat,
    required double userLng,
    double proximityMeters = defaultMemorialProximityMeters,
  }) {
    HipHopMemorial? nearest;
    var nearestDistance = double.infinity;
    for (final memorial in memorials) {
      final distance = GeohashUtil.haversineDistanceMeters(
        lat1: userLat,
        lng1: userLng,
        lat2: memorial.latitude,
        lng2: memorial.longitude,
      );
      if (distance <= proximityMeters && distance < nearestDistance) {
        nearest = memorial;
        nearestDistance = distance;
      }
    }
    if (nearest == null) return null;
    return (memorial: nearest, distanceMeters: nearestDistance);
  }
}
