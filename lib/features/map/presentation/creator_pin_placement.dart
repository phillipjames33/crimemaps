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

  static const Map<String, String> _metroAliases = <String, String>{
    // New York Metro & 5 Boroughs
    'brooklyn': 'new_york',
    'queens': 'new_york',
    'bronx': 'new_york',
    'the_bronx': 'new_york',
    'manhattan': 'new_york',
    'harlem': 'new_york',
    'staten_island': 'new_york',
    'nyc': 'new_york',
    'new_york_city': 'new_york',
    'newark': 'new_york',
    'jersey_city': 'new_york',
    'yonkers': 'new_york',
    // Los Angeles Metro
    'compton': 'los_angeles',
    'inglewood': 'los_angeles',
    'long_beach': 'los_angeles',
    'hollywood': 'los_angeles',
    'pasadena': 'los_angeles',
    'watts': 'los_angeles',
    'anaheim': 'los_angeles',
    // San Francisco Bay Area
    'oakland': 'san_francisco',
    'berkeley': 'san_francisco',
    'san_jose': 'san_francisco',
    'richmond': 'san_francisco',
    'vallejo': 'san_francisco',
    // Atlanta Metro
    'decatur': 'atlanta',
    'marietta': 'atlanta',
    'east_point': 'atlanta',
    'college_park': 'atlanta',
    'stone_mountain': 'atlanta',
    // Oklahoma City Metro
    'okc': 'oklahoma_city',
    'edmond': 'oklahoma_city',
    'norman': 'oklahoma_city',
    'moore': 'oklahoma_city',
    'midwest_city': 'oklahoma_city',
    'yukon': 'oklahoma_city',
    // Dallas-Fort Worth Metro
    'fort_worth': 'dallas',
    'arlington': 'dallas',
    'plano': 'dallas',
    'garland': 'dallas',
    'irving': 'dallas',
    // Miami / South Florida
    'miami_beach': 'miami',
    'hialeah': 'miami',
    'fort_lauderdale': 'miami',
    'broward': 'miami',
    // Chicago / Detroit / Houston / DMV
    'evanston': 'chicago',
    'gary': 'chicago',
    'flint': 'detroit',
    'dearborn': 'detroit',
    'sugar_land': 'houston',
    'pasadena_tx': 'houston',
  };

  static String _normalizeKey(String raw) {
    return raw
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  /// Resolves a [CityPreset] for [track] using `citySlug`, `cityName`,
  /// metro/borough aliases (e.g., Brooklyn → New York), `zipCode`, or
  /// `stateCode`, falling back to the first preset only when completely unknown.
  static CityPreset resolveCityPreset(IndieTrack track) {
    final slugMatch = MapController.matchCityPreset(track.citySlug);
    if (slugMatch != null) return slugMatch;

    final nameMatch = MapController.matchCityPreset(track.cityName);
    if (nameMatch != null) return nameMatch;

    final String? aliasFromSlug = _metroAliases[_normalizeKey(track.citySlug)];
    if (aliasFromSlug != null) {
      final aliasMatch = MapController.matchCityPreset(aliasFromSlug);
      if (aliasMatch != null) return aliasMatch;
    }

    final String? aliasFromName = _metroAliases[_normalizeKey(track.cityName)];
    if (aliasFromName != null) {
      final aliasMatch = MapController.matchCityPreset(aliasFromName);
      if (aliasMatch != null) return aliasMatch;
    }

    final zipMatch = MapController.matchCityPreset(track.zipCode);
    if (zipMatch != null) return zipMatch;

    final String stateUpper = track.stateCode.trim().toUpperCase();
    if (stateUpper.length == 2) {
      for (final preset in MapController.cityPresets) {
        if (preset.stateCode.toUpperCase() == stateUpper) {
          return preset;
        }
      }
    }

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
