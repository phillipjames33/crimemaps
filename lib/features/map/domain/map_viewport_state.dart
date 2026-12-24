import 'package:freezed_annotation/freezed_annotation.dart';

import '../../culture_spots/domain/culture_spot_model.dart';
import '../../incidents/domain/incident_model.dart';
import '../../incidents/domain/incident_repository.dart';
import 'decluttered_pin_feed.dart';

part 'map_viewport_state.freezed.dart';
part 'map_viewport_state.g.dart';

@freezed
abstract class MapViewportState with _$MapViewportState {
  const factory MapViewportState({
    @Default(MapScope.city) MapScope scope,
    @Default(33.7756) double centerLat,
    @Default(-84.3963) double centerLng,
    @Default(11.5) double zoom,
    @Default(30.0) double tilt,
    @Default(0.0) double bearing,
    @Default('atlanta') String activeCitySlug,
    @Default('Atlanta') String activeCityName,
    @Default('GA') String activeStateCode,
    @Default('30308') String activeZipCode,
    @Default(false) bool carFollowMode,
    @Default(true) bool showMemorialsLayer,
    @Default(true) bool showIncidentsLayer,
    @Default(true) bool showTerritoriesLayer,
    @Default(true) bool showCamerasLayer,
    @Default(true) bool showCreatorPinsLayer,
    @Default(true) bool showLivePinsLayer,
    @Default(false) bool showResidentialDensityLayer,
    @Default(false) bool camerasAlwaysOn,
    @Default(false) bool memorialsAlwaysOn,
    @Default(true) bool introRevealActive,
    @Default('') String searchQuery,
    IncidentCategory? selectedCategory,
    @Default(false) bool highSeverityOnly,
    @Default(false) bool showMugshotsOnly,
    @Default(false) bool showSavedOnly,
    @Default(MapCategoryMode.hipHop) MapCategoryMode activeCategoryMode,
    CultureSpotCategory? activeCultureSpotFilter,
    @Default(false) bool showTopDjsFocus,
    @Default(false) bool showTopProducersFocus,
    @JsonKey(includeFromJson: false, includeToJson: false)
    ExactLocationFocus? exactLocationFocus,
  }) = _MapViewportState;

  factory MapViewportState.fromJson(Map<String, dynamic> json) =>
      _$MapViewportStateFromJson(json);
}
