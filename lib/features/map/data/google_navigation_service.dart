import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../../../core/config/app_env.dart';
import '../../../core/geo/geohash_util.dart';
import '../domain/navigation_route_model.dart';

/// Geocoded address or landmark returned by Google Geocoding API (or direct
/// coordinate parsing).
class GeocodedPlace {
  const GeocodedPlace({
    required this.label,
    required this.formattedAddress,
    required this.location,
  });

  final String label;
  final String formattedAddress;
  final GeoPoint location;
}

/// Pure-Dart HTTP adapter for Google Routes API v2, Google Directions API,
/// and Google Geocoding API with automatic resilient Haversine fallback and
/// 1-tap external Google Maps deep-link construction.
///
/// Zero hardcoded API keys: reads [AppEnv.googleMapsApiKey] unless overridden
/// in unit tests.
class GoogleNavigationService {
  GoogleNavigationService({
    http.Client? httpClient,
    String? apiKeyOverride,
    this.preferDirectionsApi = false,
    this.requestTimeout = const Duration(seconds: 8),
  })  : _httpClient = httpClient ?? http.Client(),
        _ownsClient = httpClient == null,
        _apiKeyOverride = apiKeyOverride;

  final http.Client _httpClient;
  final bool _ownsClient;
  final String? _apiKeyOverride;
  final bool preferDirectionsApi;
  final Duration requestTimeout;

  static final Uri _routesV2Uri = Uri.parse(
    'https://routes.googleapis.com/directions/v2:computeRoutes',
  );

  static const String _routesFieldMask =
      'routes.duration,'
      'routes.distanceMeters,'
      'routes.polyline.encodedPolyline,'
      'routes.description,'
      'routes.legs.distanceMeters,'
      'routes.legs.duration,'
      'routes.legs.steps.navigationInstruction,'
      'routes.legs.steps.distanceMeters,'
      'routes.legs.steps.staticDuration,'
      'routes.legs.steps.startLocation,'
      'routes.legs.steps.endLocation';

  String get _apiKey => (_apiKeyOverride ?? AppEnv.googleMapsApiKey).trim();

  bool get hasUsableApiKey =>
      _apiKey.isNotEmpty && !_apiKey.startsWith('your_');

  void dispose() {
    if (_ownsClient) {
      _httpClient.close();
    }
  }

  /// Builds a 1-tap Google Maps external turn-by-turn directions deep link.
  static Uri buildExternalGoogleMapsUri({
    required double destinationLat,
    required double destinationLng,
    double? originLat,
    double? originLng,
  }) {
    final params = <String, String>{
      'api': '1',
      'destination': '$destinationLat,$destinationLng',
      'travelmode': 'driving',
    };
    if (originLat != null && originLng != null) {
      params['origin'] = '$originLat,$originLng';
    }
    return Uri.https('www.google.com', '/maps/dir/', params);
  }

  /// Decodes a Google Encoded Polyline string (1e5 precision) into WGS84
  /// [GeoPoint] coordinates using pure Dart.
  static List<GeoPoint> decodePolyline(String encoded) {
    if (encoded.isEmpty) return const <GeoPoint>[];

    final points = <GeoPoint>[];
    var index = 0;
    var lat = 0;
    var lng = 0;
    final length = encoded.length;

    while (index < length) {
      var shift = 0;
      var result = 0;
      int byte;
      do {
        if (index >= length) return points;
        byte = encoded.codeUnitAt(index++) - 63;
        result |= (byte & 0x1F) << shift;
        shift += 5;
      } while (byte >= 0x20);
      final deltaLat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lat += deltaLat;

      shift = 0;
      result = 0;
      do {
        if (index >= length) return points;
        byte = encoded.codeUnitAt(index++) - 63;
        result |= (byte & 0x1F) << shift;
        shift += 5;
      } while (byte >= 0x20);
      final deltaLng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lng += deltaLng;

      points.add(GeoPoint(latitude: lat / 1e5, longitude: lng / 1e5));
    }
    return points;
  }

  /// Computes a driving route from [origin] to [destination].
  ///
  /// When [allowPaidRouting] is `true` and an API key is configured, attempts
  /// Google Routes API v2 (`TRAFFIC_AWARE`) and Google Directions API (order
  /// controlled by [preferDirectionsApi]), falling back gracefully to a
  /// Haversine road-ETA estimate and straight-line polyline whenever offline,
  /// Web-CORS blocked, or the API key is missing/restricted.
  ///
  /// When [allowPaidRouting] is `false` (free-tier COGS guard), NEVER dispatches
  /// any paid `routes.googleapis.com` or `maps.googleapis.com/maps/api/directions`
  /// network call and returns the zero-cost local estimate immediately.
  Future<NavigationRoute> computeRoute({
    required GeoPoint origin,
    required GeoPoint destination,
    required String destinationLabel,
    String? destinationAddress,
    bool allowPaidRouting = true,
  }) async {
    final resolvedAddress = (destinationAddress ?? '').trim().isNotEmpty
        ? destinationAddress!.trim()
        : destinationLabel;

    if (allowPaidRouting && hasUsableApiKey) {
      if (preferDirectionsApi) {
        final directionsRoute = await _tryDirectionsApi(
          origin: origin,
          destination: destination,
          destinationLabel: destinationLabel,
          destinationAddress: resolvedAddress,
        );
        if (directionsRoute != null) return directionsRoute;

        final routesV2 = await _tryRoutesApiV2(
          origin: origin,
          destination: destination,
          destinationLabel: destinationLabel,
          destinationAddress: resolvedAddress,
        );
        if (routesV2 != null) return routesV2;
      } else {
        final routesV2 = await _tryRoutesApiV2(
          origin: origin,
          destination: destination,
          destinationLabel: destinationLabel,
          destinationAddress: resolvedAddress,
        );
        if (routesV2 != null) return routesV2;

        final directionsRoute = await _tryDirectionsApi(
          origin: origin,
          destination: destination,
          destinationLabel: destinationLabel,
          destinationAddress: resolvedAddress,
        );
        if (directionsRoute != null) return directionsRoute;
      }
    }

    return buildFallbackRoute(
      origin: origin,
      destination: destination,
      destinationLabel: destinationLabel,
      destinationAddress: resolvedAddress,
    );
  }

  /// Geocodes a user-entered street address, landmark, or `"lat, lng"` string
  /// using the Google Geocoding API.
  Future<GeocodedPlace?> geocodeAddress(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return null;

    // Support direct coordinate queries like "35.4676, -97.5164".
    final coordMatch = RegExp(
      r'^\s*(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)\s*$',
    ).firstMatch(trimmed);
    if (coordMatch != null) {
      final lat = double.tryParse(coordMatch.group(1)!);
      final lng = double.tryParse(coordMatch.group(2)!);
      if (lat != null &&
          lng != null &&
          lat >= -90 &&
          lat <= 90 &&
          lng >= -180 &&
          lng <= 180) {
        return GeocodedPlace(
          label: '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}',
          formattedAddress:
              '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}',
          location: GeoPoint(latitude: lat, longitude: lng),
        );
      }
    }

    if (!hasUsableApiKey) return null;

    try {
      final uri = Uri.https(
        'maps.googleapis.com',
        '/maps/api/geocode/json',
        <String, String>{
          'address': trimmed,
          'key': _apiKey,
        },
      );
      final response = await _httpClient.get(uri).timeout(requestTimeout);
      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;
      if (decoded['status'] != 'OK') return null;

      final results = decoded['results'];
      if (results is! List || results.isEmpty) return null;

      final first = results.first;
      if (first is! Map<String, dynamic>) return null;

      final geometry = first['geometry'];
      if (geometry is! Map<String, dynamic>) return null;
      final location = geometry['location'];
      if (location is! Map<String, dynamic>) return null;

      final lat = (location['lat'] as num?)?.toDouble();
      final lng = (location['lng'] as num?)?.toDouble();
      if (lat == null || lng == null) return null;

      final formattedAddress =
          (first['formatted_address'] as String?)?.trim() ?? trimmed;

      return GeocodedPlace(
        label: trimmed,
        formattedAddress: formattedAddress,
        location: GeoPoint(latitude: lat, longitude: lng),
      );
    } catch (_) {
      return null;
    }
  }

  /// Builds a clean Haversine-based fallback route with estimated driving ETA
  /// and interpolated straight-line preview polyline.
  static NavigationRoute buildFallbackRoute({
    required GeoPoint origin,
    required GeoPoint destination,
    required String destinationLabel,
    String? destinationAddress,
  }) {
    final straightMeters = GeohashUtil.haversineDistanceMeters(
      lat1: origin.latitude,
      lng1: origin.longitude,
      lat2: destination.latitude,
      lng2: destination.longitude,
    );
    // Apply ~1.22 urban road-factor multiplier and ~35 mph (15.65 m/s) avg speed.
    final estimatedMeters = math.max(50, (straightMeters * 1.22).round());
    final estimatedSeconds = math.max(60, (estimatedMeters / 15.65).round());
    final direction = _cardinalDirection(origin, destination);

    final polyline = _interpolateLine(origin, destination, segments: 12);
    final resolvedAddress = (destinationAddress ?? '').trim().isNotEmpty
        ? destinationAddress!.trim()
        : destinationLabel;

    final steps = <NavigationStep>[
      NavigationStep(
        instruction: 'Head $direction toward $destinationLabel',
        distanceMeters: estimatedMeters,
        durationSeconds: estimatedSeconds,
        startLocation: origin,
        endLocation: destination,
        maneuver: 'DEPART',
      ),
      NavigationStep(
        instruction: 'Arrive at $destinationLabel',
        distanceMeters: 0,
        durationSeconds: 0,
        startLocation: destination,
        endLocation: destination,
        maneuver: 'ARRIVE',
      ),
    ];

    return NavigationRoute(
      destinationLabel: destinationLabel,
      destinationAddress: resolvedAddress,
      origin: origin,
      destination: destination,
      totalDistanceMeters: estimatedMeters,
      totalDurationSeconds: estimatedSeconds,
      polylinePoints: polyline,
      steps: steps,
      summary: 'Direct route estimate',
      isFallbackEstimate: true,
      providerSource: 'haversine_fallback',
    );
  }

  Future<NavigationRoute?> _tryRoutesApiV2({
    required GeoPoint origin,
    required GeoPoint destination,
    required String destinationLabel,
    required String destinationAddress,
  }) async {
    try {
      final body = jsonEncode(<String, Object?>{
        'origin': <String, Object?>{
          'location': <String, Object?>{
            'latLng': <String, double>{
              'latitude': origin.latitude,
              'longitude': origin.longitude,
            },
          },
        },
        'destination': <String, Object?>{
          'location': <String, Object?>{
            'latLng': <String, double>{
              'latitude': destination.latitude,
              'longitude': destination.longitude,
            },
          },
        },
        'travelMode': 'DRIVE',
        'routingPreference': 'TRAFFIC_AWARE',
        'computeAlternativeRoutes': false,
        'languageCode': 'en-US',
        'units': 'IMPERIAL',
      });

      final response = await _httpClient
          .post(
            _routesV2Uri,
            headers: <String, String>{
              'Content-Type': 'application/json',
              'X-Goog-Api-Key': _apiKey,
              'X-Goog-FieldMask': _routesFieldMask,
            },
            body: body,
          )
          .timeout(requestTimeout);

      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;
      final routes = decoded['routes'];
      if (routes is! List || routes.isEmpty) return null;

      final firstRoute = routes.first;
      if (firstRoute is! Map<String, dynamic>) return null;

      final encodedPolyline =
          (firstRoute['polyline'] as Map<String, dynamic>?)?['encodedPolyline']
              as String?;
      final polylinePoints = encodedPolyline != null && encodedPolyline.isNotEmpty
          ? decodePolyline(encodedPolyline)
          : _interpolateLine(origin, destination, segments: 8);

      final distanceMeters =
          (firstRoute['distanceMeters'] as num?)?.round() ?? 0;
      final durationSeconds = _parseGoogleDurationSeconds(
        firstRoute['duration'] as String?,
      );
      final summary = (firstRoute['description'] as String?)?.trim() ?? '';

      final parsedSteps = <NavigationStep>[];
      final legs = firstRoute['legs'];
      if (legs is List && legs.isNotEmpty && legs.first is Map<String, dynamic>) {
        final leg = legs.first as Map<String, dynamic>;
        final rawSteps = leg['steps'];
        if (rawSteps is List) {
          for (final rawStep in rawSteps) {
            if (rawStep is! Map<String, dynamic>) continue;
            final navInstruction =
                rawStep['navigationInstruction'] as Map<String, dynamic>?;
            final instruction =
                (navInstruction?['instructions'] as String?)?.trim();
            final maneuver =
                (navInstruction?['maneuver'] as String?)?.trim() ?? 'STRAIGHT';

            final stepStart = _parseRoutesV2LatLng(rawStep['startLocation']) ??
                origin;
            final stepEnd =
                _parseRoutesV2LatLng(rawStep['endLocation']) ?? destination;
            final stepDistance =
                (rawStep['distanceMeters'] as num?)?.round() ?? 0;
            final stepDuration = _parseGoogleDurationSeconds(
              rawStep['staticDuration'] as String?,
            );

            parsedSteps.add(
              NavigationStep(
                instruction: (instruction != null && instruction.isNotEmpty)
                    ? instruction
                    : 'Continue toward $destinationLabel',
                distanceMeters: stepDistance,
                durationSeconds: stepDuration,
                startLocation: stepStart,
                endLocation: stepEnd,
                maneuver: _normalizeManeuver(maneuver),
              ),
            );
          }
        }
      }

      if (parsedSteps.isEmpty) {
        parsedSteps.add(
          NavigationStep(
            instruction: 'Drive toward $destinationLabel',
            distanceMeters: distanceMeters,
            durationSeconds: durationSeconds,
            startLocation: origin,
            endLocation: destination,
            maneuver: 'DEPART',
          ),
        );
      }

      return NavigationRoute(
        destinationLabel: destinationLabel,
        destinationAddress: destinationAddress,
        origin: origin,
        destination: destination,
        totalDistanceMeters: distanceMeters,
        totalDurationSeconds: durationSeconds,
        polylinePoints: polylinePoints,
        steps: parsedSteps,
        summary: summary,
        isFallbackEstimate: false,
        providerSource: 'routes_v2',
      );
    } catch (_) {
      return null;
    }
  }

  Future<NavigationRoute?> _tryDirectionsApi({
    required GeoPoint origin,
    required GeoPoint destination,
    required String destinationLabel,
    required String destinationAddress,
  }) async {
    try {
      final uri = Uri.https(
        'maps.googleapis.com',
        '/maps/api/directions/json',
        <String, String>{
          'origin': '${origin.latitude},${origin.longitude}',
          'destination': '${destination.latitude},${destination.longitude}',
          'mode': 'driving',
          'units': 'imperial',
          'key': _apiKey,
        },
      );

      final response = await _httpClient.get(uri).timeout(requestTimeout);
      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;
      if (decoded['status'] != 'OK') return null;

      final routes = decoded['routes'];
      if (routes is! List || routes.isEmpty) return null;

      final firstRoute = routes.first;
      if (firstRoute is! Map<String, dynamic>) return null;

      final legs = firstRoute['legs'];
      if (legs is! List || legs.isEmpty) return null;
      final leg = legs.first;
      if (leg is! Map<String, dynamic>) return null;

      final overviewPolyline =
          (firstRoute['overview_polyline'] as Map<String, dynamic>?)?['points']
              as String?;
      final polylinePoints =
          overviewPolyline != null && overviewPolyline.isNotEmpty
              ? decodePolyline(overviewPolyline)
              : _interpolateLine(origin, destination, segments: 8);

      final distanceMeters =
          ((leg['distance'] as Map<String, dynamic>?)?['value'] as num?)
                  ?.round() ??
              0;
      final durationSeconds =
          ((leg['duration'] as Map<String, dynamic>?)?['value'] as num?)
                  ?.round() ??
              0;
      final summary = (firstRoute['summary'] as String?)?.trim() ?? '';
      final resolvedAddress =
          (leg['end_address'] as String?)?.trim().isNotEmpty == true
              ? (leg['end_address'] as String).trim()
              : destinationAddress;

      final parsedSteps = <NavigationStep>[];
      final rawSteps = leg['steps'];
      if (rawSteps is List) {
        for (final rawStep in rawSteps) {
          if (rawStep is! Map<String, dynamic>) continue;
          final rawHtml = (rawStep['html_instructions'] as String?) ?? '';
          final instruction = stripHtmlInstructions(rawHtml);
          final maneuver = _normalizeManeuver(
            (rawStep['maneuver'] as String?) ?? 'STRAIGHT',
          );
          final stepStart = _parseDirectionsLatLng(rawStep['start_location']) ??
              origin;
          final stepEnd =
              _parseDirectionsLatLng(rawStep['end_location']) ?? destination;
          final stepDistance =
              ((rawStep['distance'] as Map<String, dynamic>?)?['value'] as num?)
                      ?.round() ??
                  0;
          final stepDuration =
              ((rawStep['duration'] as Map<String, dynamic>?)?['value'] as num?)
                      ?.round() ??
                  0;

          parsedSteps.add(
            NavigationStep(
              instruction: instruction.isNotEmpty
                  ? instruction
                  : 'Continue toward $destinationLabel',
              distanceMeters: stepDistance,
              durationSeconds: stepDuration,
              startLocation: stepStart,
              endLocation: stepEnd,
              maneuver: maneuver,
            ),
          );
        }
      }

      if (parsedSteps.isEmpty) {
        parsedSteps.add(
          NavigationStep(
            instruction: 'Drive toward $destinationLabel',
            distanceMeters: distanceMeters,
            durationSeconds: durationSeconds,
            startLocation: origin,
            endLocation: destination,
            maneuver: 'DEPART',
          ),
        );
      }

      return NavigationRoute(
        destinationLabel: destinationLabel,
        destinationAddress: resolvedAddress,
        origin: origin,
        destination: destination,
        totalDistanceMeters: distanceMeters,
        totalDurationSeconds: durationSeconds,
        polylinePoints: polylinePoints,
        steps: parsedSteps,
        summary: summary,
        isFallbackEstimate: false,
        providerSource: 'directions_v1',
      );
    } catch (_) {
      return null;
    }
  }

  /// Strips HTML formatting tags from Directions API `html_instructions`.
  static String stripHtmlInstructions(String rawHtml) {
    if (rawHtml.isEmpty) return '';
    return rawHtml
        .replaceAll(RegExp(r'<div[^>]*>', caseSensitive: false), ' • ')
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static int _parseGoogleDurationSeconds(String? raw) {
    if (raw == null || raw.isEmpty) return 0;
    final clean = raw.trim().replaceAll('s', '');
    final parsed = double.tryParse(clean);
    return parsed != null ? parsed.round() : 0;
  }

  static GeoPoint? _parseRoutesV2LatLng(Object? rawLocation) {
    if (rawLocation is! Map<String, dynamic>) return null;
    final latLng = rawLocation['latLng'];
    if (latLng is! Map<String, dynamic>) return null;
    final lat = (latLng['latitude'] as num?)?.toDouble();
    final lng = (latLng['longitude'] as num?)?.toDouble();
    if (lat == null || lng == null) return null;
    return GeoPoint(latitude: lat, longitude: lng);
  }

  static GeoPoint? _parseDirectionsLatLng(Object? rawLocation) {
    if (rawLocation is! Map<String, dynamic>) return null;
    final lat = (rawLocation['lat'] as num?)?.toDouble();
    final lng = (rawLocation['lng'] as num?)?.toDouble();
    if (lat == null || lng == null) return null;
    return GeoPoint(latitude: lat, longitude: lng);
  }

  static String _normalizeManeuver(String raw) {
    final normalized =
        raw.trim().toUpperCase().replaceAll('-', '_').replaceAll(' ', '_');
    if (normalized.isEmpty || normalized == 'MANEUVER_UNSPECIFIED') {
      return 'STRAIGHT';
    }
    return normalized;
  }

  static List<GeoPoint> _interpolateLine(
    GeoPoint origin,
    GeoPoint destination, {
    int segments = 10,
  }) {
    final points = <GeoPoint>[];
    for (var i = 0; i <= segments; i++) {
      final t = i / segments;
      points.add(
        GeoPoint(
          latitude:
              origin.latitude + (destination.latitude - origin.latitude) * t,
          longitude:
              origin.longitude + (destination.longitude - origin.longitude) * t,
        ),
      );
    }
    return points;
  }

  static String _cardinalDirection(GeoPoint from, GeoPoint to) {
    final dLng = (to.longitude - from.longitude) * math.pi / 180.0;
    final lat1 = from.latitude * math.pi / 180.0;
    final lat2 = to.latitude * math.pi / 180.0;
    final y = math.sin(dLng) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLng);
    final bearing = (math.atan2(y, x) * 180.0 / math.pi + 360.0) % 360.0;
    const directions = <String>[
      'north',
      'northeast',
      'east',
      'southeast',
      'south',
      'southwest',
      'west',
      'northwest',
    ];
    final idx = ((bearing + 22.5) / 45.0).floor() % 8;
    return directions[idx];
  }
}
