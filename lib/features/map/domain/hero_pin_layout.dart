import 'dart:math' as math;

import 'decluttered_pin_feed.dart';

/// Resolved map placement for a single Hero Pin.
///
/// [exactLat]/[exactLng] preserve the #1 item's true coordinates for
/// Exact Location Focus, while [displayLat]/[displayLng] carry the separated
/// coordinate when two or more Hero Pins overlap at the active zoom level.
class HeroPinPlacement {
  const HeroPinPlacement({
    required this.category,
    required this.exactLat,
    required this.exactLng,
    required this.displayLat,
    required this.displayLng,
  });

  final HeroPinCategory category;
  final double exactLat;
  final double exactLng;
  final double displayLat;
  final double displayLng;

  bool get isDisplaced => displayLat != exactLat || displayLng != exactLng;
}

/// Minimum hero-pin separation (~64 logical px at [zoom]), in degrees of
/// latitude, floored at `0.0025` degrees.
double heroSeparationDegreesForZoom(double zoom) {
  if (zoom.isNaN) return 0.0025;
  final degrees = 64.0 * 360.0 / (256.0 * math.pow(2.0, zoom));
  return math.max(0.0025, degrees);
}

/// Computes deterministic, order-independent map placements for up to 8
/// [heroes], returned in [HeroPinCategory.displayOrder].
///
/// Any heroes closer than [minSeparationDegrees] (longitude scaled by
/// `cos(lat)`) form an overlap group and are spread around the group centroid
/// on fixed category slots at radius `0.75 * minSeparationDegrees`:
/// - `liveCrime`: N (90°)
/// - `hipHopMemorial`: E (0°)
/// - `indieStream`: S (270°)
/// - `livePins`: W (180°)
/// - `cityLegends`: NE (45°)
/// - `cultureSpots`: SE (315°)
/// - `topDjs`: SW (225°)
/// - `topProducers`: NW (135°)
///
/// Non-overlapping heroes keep `display == exact`.
List<HeroPinPlacement> layoutHeroPins(
  List<HeroFeedItem> heroes, {
  double minSeparationDegrees = 0.0025,
}) {
  if (heroes.isEmpty) return const <HeroPinPlacement>[];

  final effectiveMinSep =
      minSeparationDegrees > 0 ? minSeparationDegrees : 0.0025;

  // Deduplicate by category if ever passed duplicates and normalize into
  // canonical displayOrder so output is strictly order-independent.
  final byCategory = <HeroPinCategory, HeroFeedItem>{};
  for (final hero in heroes) {
    byCategory.putIfAbsent(hero.category, () => hero);
  }
  final ordered = <HeroFeedItem>[
    for (final category in HeroPinCategory.displayOrder)
      if (byCategory.containsKey(category)) byCategory[category]!,
  ];

  final count = ordered.length;
  final visited = List<bool>.filled(count, false);
  final placementsByCategory = <HeroPinCategory, HeroPinPlacement>{};

  for (var i = 0; i < count; i++) {
    if (visited[i]) continue;

    // BFS to gather connected overlap component.
    final groupIndices = <int>[];
    final queue = <int>[i];
    visited[i] = true;

    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      groupIndices.add(current);
      final a = ordered[current];

      for (var j = 0; j < count; j++) {
        if (visited[j]) continue;
        final b = ordered[j];
        if (_scaledDistanceDegrees(a.lat, a.lng, b.lat, b.lng) <
            effectiveMinSep) {
          visited[j] = true;
          queue.add(j);
        }
      }
    }

    if (groupIndices.length == 1) {
      final item = ordered[groupIndices.single];
      placementsByCategory[item.category] = HeroPinPlacement(
        category: item.category,
        exactLat: item.lat,
        exactLng: item.lng,
        displayLat: item.lat,
        displayLng: item.lng,
      );
      continue;
    }

    var sumLat = 0.0;
    var sumLng = 0.0;
    for (final idx in groupIndices) {
      sumLat += ordered[idx].lat;
      sumLng += ordered[idx].lng;
    }
    final centroidLat = sumLat / groupIndices.length;
    final centroidLng = sumLng / groupIndices.length;
    final cosCentroid = _clampedCosLat(centroidLat);
    final radius = 0.75 * effectiveMinSep;

    for (final idx in groupIndices) {
      final item = ordered[idx];
      final (dLat, dLng) = _slotOffset(
        category: item.category,
        radius: radius,
        cosLat: cosCentroid,
      );
      placementsByCategory[item.category] = HeroPinPlacement(
        category: item.category,
        exactLat: item.lat,
        exactLng: item.lng,
        displayLat: (centroidLat + dLat).clamp(-90.0, 90.0),
        displayLng: centroidLng + dLng,
      );
    }
  }

  return List<HeroPinPlacement>.unmodifiable(<HeroPinPlacement>[
    for (final category in HeroPinCategory.displayOrder)
      if (placementsByCategory.containsKey(category))
        placementsByCategory[category]!,
  ]);
}

double _clampedCosLat(double latDegrees) {
  return math.max(0.25, math.cos(latDegrees * math.pi / 180.0).abs());
}

double _scaledDistanceDegrees(
  double lat1,
  double lng1,
  double lat2,
  double lng2,
) {
  final avgLat = (lat1 + lat2) * 0.5;
  final cosLat = _clampedCosLat(avgLat);
  final dLat = lat1 - lat2;
  final dLng = (lng1 - lng2) * cosLat;
  return math.sqrt(dLat * dLat + dLng * dLng);
}

(double dLat, double dLng) _slotOffset({
  required HeroPinCategory category,
  required double radius,
  required double cosLat,
}) {
  return switch (category) {
    HeroPinCategory.liveCrime => (radius, 0.0), // N (90°)
    HeroPinCategory.hipHopMemorial => (0.0, radius / cosLat), // E (0°)
    HeroPinCategory.indieStream => (-radius, 0.0), // S (270°)
    HeroPinCategory.livePins => (0.0, -radius / cosLat), // W (180°)
    HeroPinCategory.cityLegends => (
        radius * math.sqrt1_2,
        (radius * math.sqrt1_2) / cosLat,
      ), // NE (45°)
    HeroPinCategory.cultureSpots => (
        -radius * math.sqrt1_2,
        (radius * math.sqrt1_2) / cosLat,
      ), // SE (315°)
    HeroPinCategory.topDjs => (
        -radius * math.sqrt1_2,
        (-radius * math.sqrt1_2) / cosLat,
      ), // SW (225°)
    HeroPinCategory.topProducers => (
        radius * math.sqrt1_2,
        (-radius * math.sqrt1_2) / cosLat,
      ), // NW (135°)
  };
}
