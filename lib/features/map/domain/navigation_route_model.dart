import 'package:freezed_annotation/freezed_annotation.dart';

part 'navigation_route_model.freezed.dart';
part 'navigation_route_model.g.dart';

/// Pure-Dart WGS84 coordinate pair for navigation routes and steps.
/// Keeps domain models 100% free of Flutter or Google Maps SDK imports.
@freezed
abstract class GeoPoint with _$GeoPoint {
  const factory GeoPoint({
    required double latitude,
    required double longitude,
  }) = _GeoPoint;

  factory GeoPoint.fromJson(Map<String, dynamic> json) =>
      _$GeoPointFromJson(json);
}

/// Single turn-by-turn driving maneuver step along a [NavigationRoute].
@freezed
abstract class NavigationStep with _$NavigationStep {
  const factory NavigationStep({
    required String instruction,
    required int distanceMeters,
    required int durationSeconds,
    required GeoPoint startLocation,
    required GeoPoint endLocation,
    @Default('STRAIGHT') String maneuver,
  }) = _NavigationStep;

  factory NavigationStep.fromJson(Map<String, dynamic> json) =>
      _$NavigationStepFromJson(json);
}

/// Complete driving route returned by Google Routes API v2, Google Directions
/// API, or resilient Haversine fallback.
@freezed
abstract class NavigationRoute with _$NavigationRoute {
  const factory NavigationRoute({
    required String destinationLabel,
    required String destinationAddress,
    required GeoPoint origin,
    required GeoPoint destination,
    required int totalDistanceMeters,
    required int totalDurationSeconds,
    required List<GeoPoint> polylinePoints,
    required List<NavigationStep> steps,
    @Default('') String summary,
    @Default(false) bool isFallbackEstimate,
    @Default('routes_v2') String providerSource,
  }) = _NavigationRoute;

  factory NavigationRoute.fromJson(Map<String, dynamic> json) =>
      _$NavigationRouteFromJson(json);
}

/// Lifecycle state of the in-app turn-by-turn navigation HUD.
enum NavigationStatus {
  idle,
  loading,
  preview,
  navigating,
  arrived,
  error,
}

/// Immutable Riverpod state driving route polyline preview and turn-by-turn
/// car navigation.
@freezed
abstract class NavigationState with _$NavigationState {
  const factory NavigationState({
    @Default(NavigationStatus.idle) NavigationStatus status,
    NavigationRoute? route,
    @Default(0) int currentStepIndex,
    @Default(0) int remainingDistanceMeters,
    @Default(0) int remainingDurationSeconds,
    String? errorMessage,
  }) = _NavigationState;

  factory NavigationState.fromJson(Map<String, dynamic> json) =>
      _$NavigationStateFromJson(json);
}
