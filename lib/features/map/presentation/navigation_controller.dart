import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/geo/geohash_util.dart';
import '../../monetization/presentation/monetization_controller.dart';
import '../data/google_navigation_service.dart';
import '../domain/navigation_route_model.dart';
import 'map_controller.dart';

part 'navigation_controller.g.dart';

/// Provides the shared [GoogleNavigationService] with automatic HTTP client
/// disposal.
@Riverpod(keepAlive: true)
GoogleNavigationService googleNavigationService(Ref ref) {
  final service = GoogleNavigationService();
  ref.onDispose(service.dispose);
  return service;
}

/// Manages active turn-by-turn route preview, live car-navigation step
/// progression, proximity-based auto-advancing, and external Google Maps
/// handoff URIs.
@Riverpod(keepAlive: true)
class NavigationController extends _$NavigationController {
  /// Proximity threshold (meters) to auto-advance to the next maneuver step.
  static const double stepAdvanceThresholdMeters = 40.0;

  /// Proximity threshold (meters) to mark arrival at the final destination.
  static const double arrivalThresholdMeters = 35.0;

  @override
  NavigationState build() {
    return const NavigationState();
  }

  Future<bool> _resolveIsPro() async {
    final current = ref.read(monetizationControllerProvider);
    final cached = current.valueOrNull;
    if (cached != null) return cached.isPro;
    try {
      final resolved = await ref.read(monetizationControllerProvider.future);
      return resolved.isPro;
    } catch (_) {
      // Fail closed so free-tier or error states never trigger paid Routes API.
      return false;
    }
  }

  /// Fetches and previews a driving route from [origin] to [destination].
  ///
  /// Enforces Pro-tier COGS gating: paid Google Routes API v2 (`TRAFFIC_AWARE`)
  /// is ONLY invoked when `monetizationControllerProvider` confirms `isPro`.
  Future<NavigationRoute?> previewRoute({
    required GeoPoint origin,
    required GeoPoint destination,
    required String destinationLabel,
    String? destinationAddress,
  }) async {
    state = state.copyWith(
      status: NavigationStatus.loading,
      errorMessage: null,
    );

    try {
      final isPro = await _resolveIsPro();
      final service = ref.read(googleNavigationServiceProvider);
      final route = await service.computeRoute(
        origin: origin,
        destination: destination,
        destinationLabel: destinationLabel,
        destinationAddress: destinationAddress,
        allowPaidRouting: isPro,
      );

      state = NavigationState(
        status: NavigationStatus.preview,
        route: route,
        currentStepIndex: 0,
        remainingDistanceMeters: route.totalDistanceMeters,
        remainingDurationSeconds: route.totalDurationSeconds,
      );
      return route;
    } catch (_) {
      final fallback = GoogleNavigationService.buildFallbackRoute(
        origin: origin,
        destination: destination,
        destinationLabel: destinationLabel,
        destinationAddress: destinationAddress,
      );
      state = NavigationState(
        status: NavigationStatus.preview,
        route: fallback,
        currentStepIndex: 0,
        remainingDistanceMeters: fallback.totalDistanceMeters,
        remainingDurationSeconds: fallback.totalDurationSeconds,
      );
      return fallback;
    }
  }

  /// Geocodes a freeform [query] (address, landmark, ZIP, city, or coordinates)
  /// and computes a preview route from [origin].
  Future<NavigationRoute?> previewRouteToQuery({
    required GeoPoint origin,
    required String query,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return null;

    state = state.copyWith(
      status: NavigationStatus.loading,
      errorMessage: null,
    );

    // 1. Check built-in 35 U.S. city presets first for instant offline resolution.
    final preset = MapController.matchCityPreset(trimmed);
    if (preset != null) {
      return previewRoute(
        origin: origin,
        destination: GeoPoint(
          latitude: preset.latitude,
          longitude: preset.longitude,
        ),
        destinationLabel: preset.displayLabel,
        destinationAddress: '${preset.displayLabel} ${preset.zipCode}',
      );
    }

    // 2. Fall back to Google Geocoding API / coordinate parsing.
    final service = ref.read(googleNavigationServiceProvider);
    final place = await service.geocodeAddress(trimmed);
    if (place == null) {
      state = NavigationState(
        status: NavigationStatus.error,
        errorMessage:
            'Could not resolve "$trimmed". Try a street address, city, or ZIP.',
      );
      return null;
    }

    return previewRoute(
      origin: origin,
      destination: place.location,
      destinationLabel: place.label,
      destinationAddress: place.formattedAddress,
    );
  }

  /// Engages active turn-by-turn navigation on the currently previewed route.
  void startNavigation() {
    final route = state.route;
    if (route == null) return;
    state = state.copyWith(
      status: NavigationStatus.navigating,
      currentStepIndex: 0,
      remainingDistanceMeters: route.totalDistanceMeters,
      remainingDurationSeconds: route.totalDurationSeconds,
      errorMessage: null,
    );
  }

  /// Stops navigation and clears the route polyline & HUD cleanly.
  void stopNavigation() {
    state = const NavigationState();
  }

  /// Manually advances to the next maneuver step (or marks arrival at the end).
  void advanceStep() {
    final route = state.route;
    if (route == null || route.steps.isEmpty) return;

    final nextIndex = state.currentStepIndex + 1;
    if (nextIndex >= route.steps.length) {
      state = state.copyWith(
        status: NavigationStatus.arrived,
        currentStepIndex: route.steps.length - 1,
        remainingDistanceMeters: 0,
        remainingDurationSeconds: 0,
      );
      return;
    }

    final remaining = _sumRemainingFromStep(route.steps, nextIndex);
    state = state.copyWith(
      currentStepIndex: nextIndex,
      remainingDistanceMeters: remaining.distanceMeters,
      remainingDurationSeconds: remaining.durationSeconds,
    );
  }

  /// Updates live GPS progress during active navigation, automatically
  /// advancing maneuvers when the driver approaches a step's end coordinate
  /// and marking arrival within [arrivalThresholdMeters] of the destination.
  void updateUserPosition({
    required double latitude,
    required double longitude,
  }) {
    if (state.status != NavigationStatus.navigating) return;
    final route = state.route;
    if (route == null || route.steps.isEmpty) return;

    final distanceToDestination = GeohashUtil.haversineDistanceMeters(
      lat1: latitude,
      lng1: longitude,
      lat2: route.destination.latitude,
      lng2: route.destination.longitude,
    );
    if (distanceToDestination <= arrivalThresholdMeters) {
      state = state.copyWith(
        status: NavigationStatus.arrived,
        currentStepIndex: route.steps.length - 1,
        remainingDistanceMeters: 0,
        remainingDurationSeconds: 0,
      );
      return;
    }

    var stepIndex = state.currentStepIndex.clamp(0, route.steps.length - 1);
    while (stepIndex < route.steps.length - 1) {
      final stepEnd = route.steps[stepIndex].endLocation;
      final distToStepEnd = GeohashUtil.haversineDistanceMeters(
        lat1: latitude,
        lng1: longitude,
        lat2: stepEnd.latitude,
        lng2: stepEnd.longitude,
      );
      if (distToStepEnd <= stepAdvanceThresholdMeters) {
        stepIndex++;
      } else {
        break;
      }
    }

    final activeStep = route.steps[stepIndex];
    final distToCurrentEnd = GeohashUtil.haversineDistanceMeters(
      lat1: latitude,
      lng1: longitude,
      lat2: activeStep.endLocation.latitude,
      lng2: activeStep.endLocation.longitude,
    );

    final tail = _sumRemainingFromStep(route.steps, stepIndex + 1);
    final updatedDistance = distToCurrentEnd.round() + tail.distanceMeters;

    final double currentFraction = activeStep.distanceMeters > 0
        ? (distToCurrentEnd / activeStep.distanceMeters).clamp(0.0, 1.5)
        : 0.0;
    final currentDuration =
        (activeStep.durationSeconds * currentFraction).round();
    final updatedDuration = math.max(0, currentDuration + tail.durationSeconds);

    state = state.copyWith(
      currentStepIndex: stepIndex,
      remainingDistanceMeters: updatedDistance,
      remainingDurationSeconds: updatedDuration,
    );
  }

  /// Returns the currently active [NavigationStep], if any.
  NavigationStep? get currentStep {
    final route = state.route;
    if (route == null || route.steps.isEmpty) return null;
    final idx = state.currentStepIndex.clamp(0, route.steps.length - 1);
    return route.steps[idx];
  }

  /// Returns the 1-tap Google Maps external navigation URI for the active route.
  Uri? get externalGoogleMapsUri {
    final route = state.route;
    if (route == null) return null;
    return GoogleNavigationService.buildExternalGoogleMapsUri(
      destinationLat: route.destination.latitude,
      destinationLng: route.destination.longitude,
      originLat: route.origin.latitude,
      originLng: route.origin.longitude,
    );
  }

  ({int distanceMeters, int durationSeconds}) _sumRemainingFromStep(
    List<NavigationStep> steps,
    int startIndex,
  ) {
    var meters = 0;
    var seconds = 0;
    for (var i = startIndex; i < steps.length; i++) {
      meters += steps[i].distanceMeters;
      seconds += steps[i].durationSeconds;
    }
    return (distanceMeters: meters, durationSeconds: seconds);
  }
}
