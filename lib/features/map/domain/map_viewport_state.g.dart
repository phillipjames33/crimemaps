// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'map_viewport_state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MapViewportState _$MapViewportStateFromJson(
  Map<String, dynamic> json,
) => _MapViewportState(
  scope: $enumDecodeNullable(_$MapScopeEnumMap, json['scope']) ?? MapScope.city,
  centerLat: (json['centerLat'] as num?)?.toDouble() ?? 33.7756,
  centerLng: (json['centerLng'] as num?)?.toDouble() ?? -84.3963,
  zoom: (json['zoom'] as num?)?.toDouble() ?? 11.5,
  tilt: (json['tilt'] as num?)?.toDouble() ?? 30.0,
  bearing: (json['bearing'] as num?)?.toDouble() ?? 0.0,
  activeCitySlug: json['activeCitySlug'] as String? ?? 'atlanta',
  activeCityName: json['activeCityName'] as String? ?? 'Atlanta',
  activeStateCode: json['activeStateCode'] as String? ?? 'GA',
  activeZipCode: json['activeZipCode'] as String? ?? '30308',
  carFollowMode: json['carFollowMode'] as bool? ?? false,
  showMemorialsLayer: json['showMemorialsLayer'] as bool? ?? true,
  showIncidentsLayer: json['showIncidentsLayer'] as bool? ?? true,
  showTerritoriesLayer: json['showTerritoriesLayer'] as bool? ?? true,
  showCamerasLayer: json['showCamerasLayer'] as bool? ?? true,
  showCreatorPinsLayer: json['showCreatorPinsLayer'] as bool? ?? true,
  showLivePinsLayer: json['showLivePinsLayer'] as bool? ?? true,
  showResidentialDensityLayer:
      json['showResidentialDensityLayer'] as bool? ?? false,
  camerasAlwaysOn: json['camerasAlwaysOn'] as bool? ?? false,
  memorialsAlwaysOn: json['memorialsAlwaysOn'] as bool? ?? false,
  introRevealActive: json['introRevealActive'] as bool? ?? true,
  searchQuery: json['searchQuery'] as String? ?? '',
  selectedCategory: $enumDecodeNullable(
    _$IncidentCategoryEnumMap,
    json['selectedCategory'],
  ),
  highSeverityOnly: json['highSeverityOnly'] as bool? ?? false,
  showMugshotsOnly: json['showMugshotsOnly'] as bool? ?? false,
  showSavedOnly: json['showSavedOnly'] as bool? ?? false,
  activeCategoryMode:
      $enumDecodeNullable(
        _$MapCategoryModeEnumMap,
        json['activeCategoryMode'],
      ) ??
      MapCategoryMode.hipHop,
  activeCultureSpotFilter: $enumDecodeNullable(
    _$CultureSpotCategoryEnumMap,
    json['activeCultureSpotFilter'],
  ),
  showTopDjsFocus: json['showTopDjsFocus'] as bool? ?? false,
  showTopProducersFocus: json['showTopProducersFocus'] as bool? ?? false,
);

Map<String, dynamic> _$MapViewportStateToJson(
  _MapViewportState instance,
) => <String, dynamic>{
  'scope': _$MapScopeEnumMap[instance.scope]!,
  'centerLat': instance.centerLat,
  'centerLng': instance.centerLng,
  'zoom': instance.zoom,
  'tilt': instance.tilt,
  'bearing': instance.bearing,
  'activeCitySlug': instance.activeCitySlug,
  'activeCityName': instance.activeCityName,
  'activeStateCode': instance.activeStateCode,
  'activeZipCode': instance.activeZipCode,
  'carFollowMode': instance.carFollowMode,
  'showMemorialsLayer': instance.showMemorialsLayer,
  'showIncidentsLayer': instance.showIncidentsLayer,
  'showTerritoriesLayer': instance.showTerritoriesLayer,
  'showCamerasLayer': instance.showCamerasLayer,
  'showCreatorPinsLayer': instance.showCreatorPinsLayer,
  'showLivePinsLayer': instance.showLivePinsLayer,
  'showResidentialDensityLayer': instance.showResidentialDensityLayer,
  'camerasAlwaysOn': instance.camerasAlwaysOn,
  'memorialsAlwaysOn': instance.memorialsAlwaysOn,
  'introRevealActive': instance.introRevealActive,
  'searchQuery': instance.searchQuery,
  'selectedCategory': _$IncidentCategoryEnumMap[instance.selectedCategory],
  'highSeverityOnly': instance.highSeverityOnly,
  'showMugshotsOnly': instance.showMugshotsOnly,
  'showSavedOnly': instance.showSavedOnly,
  'activeCategoryMode': _$MapCategoryModeEnumMap[instance.activeCategoryMode]!,
  'activeCultureSpotFilter':
      _$CultureSpotCategoryEnumMap[instance.activeCultureSpotFilter],
  'showTopDjsFocus': instance.showTopDjsFocus,
  'showTopProducersFocus': instance.showTopProducersFocus,
};

const _$MapScopeEnumMap = {
  MapScope.area: 'area',
  MapScope.city: 'city',
  MapScope.state: 'state',
};

const _$IncidentCategoryEnumMap = {
  IncidentCategory.violent: 'violent',
  IncidentCategory.property: 'property',
  IncidentCategory.trafficDui: 'trafficDui',
  IncidentCategory.other: 'other',
};

const _$MapCategoryModeEnumMap = {
  MapCategoryMode.hipHop: 'hipHop',
  MapCategoryMode.crime: 'crime',
};

const _$CultureSpotCategoryEnumMap = {
  CultureSpotCategory.studio: 'studio',
  CultureSpotCategory.label: 'label',
  CultureSpotCategory.mediaRadioPodcast: 'mediaRadioPodcast',
  CultureSpotCategory.venueClub: 'venueClub',
  CultureSpotCategory.streetwear: 'streetwear',
};
