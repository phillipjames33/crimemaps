import 'dart:math' as math;

import '../../geo_radio/domain/track_model.dart';
import 'map_controller.dart';

/// Resolved map placement for an active [IndieTrack] creator pin.
class CreatorPinLocation {
  const CreatorPinLocation({
    required this.track,
    required this.latitude,
    required this.longitude,
    required this.cityLabel,
  });

  final IndieTrack track;
  final double latitude;
  final double longitude;
  final String cityLabel;
}

/// Pure deterministic placement and floating-bounce calculations for glowing
/// Creator Pins on the live map.
class CreatorPinPlacement {
  const CreatorPinPlacement._();

  /// Deterministic 32-bit FNV-1a hash so micro-offsets and bounce phases remain
  /// identical across runs and platforms.
  static int deterministicHash(String input) {
    var hash = 0x811c9dc5;
    for (final unit in input.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }

  /// Resolves a [CityPreset] for [track] using `citySlug`, `cityName`, or
  /// `zipCode`, falling back to Atlanta (first preset) when unknown.
  static CityPreset resolveCityPreset(IndieTrack track) {
    final slugMatch = MapController.matchCityPreset(track.citySlug);
    if (slugMatch != null) return slugMatch;

    final nameMatch = MapController.matchCityPreset(track.cityName);
    if (nameMatch != null) return nameMatch;

    final zipMatch = MapController.matchCityPreset(track.zipCode);
    if (zipMatch != null) return zipMatch;

    return MapController.cityPresets.first;
  }

  /// Maps [track] to its upload city's downtown anchor with a deterministic
  /// gentle micro-offset based on `track.id` so multiple creators in the same
  /// city spread cleanly around downtown without overlapping.
  static CreatorPinLocation placeTrack(IndieTrack track) {
    final preset = resolveCityPreset(track);
    final hash = deterministicHash(track.id);

    // Angle around downtown [0, 2*pi) and radial distance ~0.0045°..0.0135°
    // (~500m to ~1.5km) so pins stay clearly inside the city core.
    final angle = ((hash & 0xffff) / 65536.0) * 2.0 * math.pi;
    final ringBucket = ((hash >> 16) % 100) / 100.0;
    final radiusDeg = 0.0045 + (ringBucket * 0.0090);

    final latOffset = math.sin(angle) * radiusDeg;
    // Scale longitude offset by cos(lat) so the ring stays circular.
    final cosLat = math.cos(preset.latitude * math.pi / 180.0).clamp(0.25, 1.0);
    final lngOffset = (math.cos(angle) * radiusDeg) / cosLat;

    return CreatorPinLocation(
      track: track,
      latitude: preset.latitude + latOffset,
      longitude: preset.longitude + lngOffset,
      cityLabel: preset.displayLabel,
    );
  }

  /// Computes a smooth staggered sinusoidal vertical marker `anchor.dy` between
  /// `0.92` and `1.08` so Creator Pins gently float/bounce without re-rendering
  /// marker bitmaps.
  static double computeBounceAnchorY({
    required String trackId,
    required int tick,
  }) {
    final phase = (deterministicHash(trackId) % 360) * math.pi / 180.0;
    final wave = math.sin((tick * 0.42) + phase);
    return (1.0 + (wave * 0.08)).clamp(0.92, 1.08);
  }
}
