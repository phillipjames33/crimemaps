// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'navigation_route_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GeoPoint _$GeoPointFromJson(Map<String, dynamic> json) => _GeoPoint(
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
);

Map<String, dynamic> _$GeoPointToJson(_GeoPoint instance) => <String, dynamic>{
  'latitude': instance.latitude,
  'longitude': instance.longitude,
};

_NavigationStep _$NavigationStepFromJson(Map<String, dynamic> json) =>
    _NavigationStep(
      instruction: json['instruction'] as String,
      distanceMeters: (json['distanceMeters'] as num).toInt(),
      durationSeconds: (json['durationSeconds'] as num).toInt(),
      startLocation: GeoPoint.fromJson(
        json['startLocation'] as Map<String, dynamic>,
      ),
      endLocation: GeoPoint.fromJson(
        json['endLocation'] as Map<String, dynamic>,
      ),
      maneuver: json['maneuver'] as String? ?? 'STRAIGHT',
    );

Map<String, dynamic> _$NavigationStepToJson(_NavigationStep instance) =>
    <String, dynamic>{
      'instruction': instance.instruction,
      'distanceMeters': instance.distanceMeters,
      'durationSeconds': instance.durationSeconds,
      'startLocation': instance.startLocation,
      'endLocation': instance.endLocation,
      'maneuver': instance.maneuver,
    };

_NavigationRoute _$NavigationRouteFromJson(Map<String, dynamic> json) =>
    _NavigationRoute(
      destinationLabel: json['destinationLabel'] as String,
      destinationAddress: json['destinationAddress'] as String,
      origin: GeoPoint.fromJson(json['origin'] as Map<String, dynamic>),
      destination: GeoPoint.fromJson(
        json['destination'] as Map<String, dynamic>,
      ),
      totalDistanceMeters: (json['totalDistanceMeters'] as num).toInt(),
      totalDurationSeconds: (json['totalDurationSeconds'] as num).toInt(),
      polylinePoints: (json['polylinePoints'] as List<dynamic>)
          .map((e) => GeoPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      steps: (json['steps'] as List<dynamic>)
          .map((e) => NavigationStep.fromJson(e as Map<String, dynamic>))
          .toList(),
      summary: json['summary'] as String? ?? '',
      isFallbackEstimate: json['isFallbackEstimate'] as bool? ?? false,
      providerSource: json['providerSource'] as String? ?? 'routes_v2',
    );

Map<String, dynamic> _$NavigationRouteToJson(_NavigationRoute instance) =>
    <String, dynamic>{
      'destinationLabel': instance.destinationLabel,
      'destinationAddress': instance.destinationAddress,
      'origin': instance.origin,
      'destination': instance.destination,
      'totalDistanceMeters': instance.totalDistanceMeters,
      'totalDurationSeconds': instance.totalDurationSeconds,
      'polylinePoints': instance.polylinePoints,
      'steps': instance.steps,
      'summary': instance.summary,
      'isFallbackEstimate': instance.isFallbackEstimate,
      'providerSource': instance.providerSource,
    };

_NavigationState _$NavigationStateFromJson(Map<String, dynamic> json) =>
    _NavigationState(
      status:
          $enumDecodeNullable(_$NavigationStatusEnumMap, json['status']) ??
          NavigationStatus.idle,
      route: json['route'] == null
          ? null
          : NavigationRoute.fromJson(json['route'] as Map<String, dynamic>),
      currentStepIndex: (json['currentStepIndex'] as num?)?.toInt() ?? 0,
      remainingDistanceMeters:
          (json['remainingDistanceMeters'] as num?)?.toInt() ?? 0,
      remainingDurationSeconds:
          (json['remainingDurationSeconds'] as num?)?.toInt() ?? 0,
      errorMessage: json['errorMessage'] as String?,
    );

Map<String, dynamic> _$NavigationStateToJson(_NavigationState instance) =>
    <String, dynamic>{
      'status': _$NavigationStatusEnumMap[instance.status]!,
      'route': instance.route,
      'currentStepIndex': instance.currentStepIndex,
      'remainingDistanceMeters': instance.remainingDistanceMeters,
      'remainingDurationSeconds': instance.remainingDurationSeconds,
      'errorMessage': instance.errorMessage,
    };

const _$NavigationStatusEnumMap = {
  NavigationStatus.idle: 'idle',
  NavigationStatus.loading: 'loading',
  NavigationStatus.preview: 'preview',
  NavigationStatus.navigating: 'navigating',
  NavigationStatus.arrived: 'arrived',
  NavigationStatus.error: 'error',
};
