// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'navigation_route_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GeoPoint {

 double get latitude; double get longitude;
/// Create a copy of GeoPoint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GeoPointCopyWith<GeoPoint> get copyWith => _$GeoPointCopyWithImpl<GeoPoint>(this as GeoPoint, _$identity);

  /// Serializes this GeoPoint to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GeoPoint&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,latitude,longitude);

@override
String toString() {
  return 'GeoPoint(latitude: $latitude, longitude: $longitude)';
}


}

/// @nodoc
abstract mixin class $GeoPointCopyWith<$Res>  {
  factory $GeoPointCopyWith(GeoPoint value, $Res Function(GeoPoint) _then) = _$GeoPointCopyWithImpl;
@useResult
$Res call({
 double latitude, double longitude
});




}
/// @nodoc
class _$GeoPointCopyWithImpl<$Res>
    implements $GeoPointCopyWith<$Res> {
  _$GeoPointCopyWithImpl(this._self, this._then);

  final GeoPoint _self;
  final $Res Function(GeoPoint) _then;

/// Create a copy of GeoPoint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? latitude = null,Object? longitude = null,}) {
  return _then(_self.copyWith(
latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [GeoPoint].
extension GeoPointPatterns on GeoPoint {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GeoPoint value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GeoPoint() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GeoPoint value)  $default,){
final _that = this;
switch (_that) {
case _GeoPoint():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GeoPoint value)?  $default,){
final _that = this;
switch (_that) {
case _GeoPoint() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double latitude,  double longitude)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GeoPoint() when $default != null:
return $default(_that.latitude,_that.longitude);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double latitude,  double longitude)  $default,) {final _that = this;
switch (_that) {
case _GeoPoint():
return $default(_that.latitude,_that.longitude);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double latitude,  double longitude)?  $default,) {final _that = this;
switch (_that) {
case _GeoPoint() when $default != null:
return $default(_that.latitude,_that.longitude);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GeoPoint implements GeoPoint {
  const _GeoPoint({required this.latitude, required this.longitude});
  factory _GeoPoint.fromJson(Map<String, dynamic> json) => _$GeoPointFromJson(json);

@override final  double latitude;
@override final  double longitude;

/// Create a copy of GeoPoint
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GeoPointCopyWith<_GeoPoint> get copyWith => __$GeoPointCopyWithImpl<_GeoPoint>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GeoPointToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GeoPoint&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,latitude,longitude);

@override
String toString() {
  return 'GeoPoint(latitude: $latitude, longitude: $longitude)';
}


}

/// @nodoc
abstract mixin class _$GeoPointCopyWith<$Res> implements $GeoPointCopyWith<$Res> {
  factory _$GeoPointCopyWith(_GeoPoint value, $Res Function(_GeoPoint) _then) = __$GeoPointCopyWithImpl;
@override @useResult
$Res call({
 double latitude, double longitude
});




}
/// @nodoc
class __$GeoPointCopyWithImpl<$Res>
    implements _$GeoPointCopyWith<$Res> {
  __$GeoPointCopyWithImpl(this._self, this._then);

  final _GeoPoint _self;
  final $Res Function(_GeoPoint) _then;

/// Create a copy of GeoPoint
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? latitude = null,Object? longitude = null,}) {
  return _then(_GeoPoint(
latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$NavigationStep {

 String get instruction; int get distanceMeters; int get durationSeconds; GeoPoint get startLocation; GeoPoint get endLocation; String get maneuver;
/// Create a copy of NavigationStep
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NavigationStepCopyWith<NavigationStep> get copyWith => _$NavigationStepCopyWithImpl<NavigationStep>(this as NavigationStep, _$identity);

  /// Serializes this NavigationStep to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NavigationStep&&(identical(other.instruction, instruction) || other.instruction == instruction)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.startLocation, startLocation) || other.startLocation == startLocation)&&(identical(other.endLocation, endLocation) || other.endLocation == endLocation)&&(identical(other.maneuver, maneuver) || other.maneuver == maneuver));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,instruction,distanceMeters,durationSeconds,startLocation,endLocation,maneuver);

@override
String toString() {
  return 'NavigationStep(instruction: $instruction, distanceMeters: $distanceMeters, durationSeconds: $durationSeconds, startLocation: $startLocation, endLocation: $endLocation, maneuver: $maneuver)';
}


}

/// @nodoc
abstract mixin class $NavigationStepCopyWith<$Res>  {
  factory $NavigationStepCopyWith(NavigationStep value, $Res Function(NavigationStep) _then) = _$NavigationStepCopyWithImpl;
@useResult
$Res call({
 String instruction, int distanceMeters, int durationSeconds, GeoPoint startLocation, GeoPoint endLocation, String maneuver
});


$GeoPointCopyWith<$Res> get startLocation;$GeoPointCopyWith<$Res> get endLocation;

}
/// @nodoc
class _$NavigationStepCopyWithImpl<$Res>
    implements $NavigationStepCopyWith<$Res> {
  _$NavigationStepCopyWithImpl(this._self, this._then);

  final NavigationStep _self;
  final $Res Function(NavigationStep) _then;

/// Create a copy of NavigationStep
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? instruction = null,Object? distanceMeters = null,Object? durationSeconds = null,Object? startLocation = null,Object? endLocation = null,Object? maneuver = null,}) {
  return _then(_self.copyWith(
instruction: null == instruction ? _self.instruction : instruction // ignore: cast_nullable_to_non_nullable
as String,distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,startLocation: null == startLocation ? _self.startLocation : startLocation // ignore: cast_nullable_to_non_nullable
as GeoPoint,endLocation: null == endLocation ? _self.endLocation : endLocation // ignore: cast_nullable_to_non_nullable
as GeoPoint,maneuver: null == maneuver ? _self.maneuver : maneuver // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of NavigationStep
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get startLocation {
  
  return $GeoPointCopyWith<$Res>(_self.startLocation, (value) {
    return _then(_self.copyWith(startLocation: value));
  });
}/// Create a copy of NavigationStep
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get endLocation {
  
  return $GeoPointCopyWith<$Res>(_self.endLocation, (value) {
    return _then(_self.copyWith(endLocation: value));
  });
}
}


/// Adds pattern-matching-related methods to [NavigationStep].
extension NavigationStepPatterns on NavigationStep {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NavigationStep value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NavigationStep() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NavigationStep value)  $default,){
final _that = this;
switch (_that) {
case _NavigationStep():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NavigationStep value)?  $default,){
final _that = this;
switch (_that) {
case _NavigationStep() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String instruction,  int distanceMeters,  int durationSeconds,  GeoPoint startLocation,  GeoPoint endLocation,  String maneuver)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NavigationStep() when $default != null:
return $default(_that.instruction,_that.distanceMeters,_that.durationSeconds,_that.startLocation,_that.endLocation,_that.maneuver);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String instruction,  int distanceMeters,  int durationSeconds,  GeoPoint startLocation,  GeoPoint endLocation,  String maneuver)  $default,) {final _that = this;
switch (_that) {
case _NavigationStep():
return $default(_that.instruction,_that.distanceMeters,_that.durationSeconds,_that.startLocation,_that.endLocation,_that.maneuver);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String instruction,  int distanceMeters,  int durationSeconds,  GeoPoint startLocation,  GeoPoint endLocation,  String maneuver)?  $default,) {final _that = this;
switch (_that) {
case _NavigationStep() when $default != null:
return $default(_that.instruction,_that.distanceMeters,_that.durationSeconds,_that.startLocation,_that.endLocation,_that.maneuver);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NavigationStep implements NavigationStep {
  const _NavigationStep({required this.instruction, required this.distanceMeters, required this.durationSeconds, required this.startLocation, required this.endLocation, this.maneuver = 'STRAIGHT'});
  factory _NavigationStep.fromJson(Map<String, dynamic> json) => _$NavigationStepFromJson(json);

@override final  String instruction;
@override final  int distanceMeters;
@override final  int durationSeconds;
@override final  GeoPoint startLocation;
@override final  GeoPoint endLocation;
@override@JsonKey() final  String maneuver;

/// Create a copy of NavigationStep
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NavigationStepCopyWith<_NavigationStep> get copyWith => __$NavigationStepCopyWithImpl<_NavigationStep>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NavigationStepToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NavigationStep&&(identical(other.instruction, instruction) || other.instruction == instruction)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.startLocation, startLocation) || other.startLocation == startLocation)&&(identical(other.endLocation, endLocation) || other.endLocation == endLocation)&&(identical(other.maneuver, maneuver) || other.maneuver == maneuver));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,instruction,distanceMeters,durationSeconds,startLocation,endLocation,maneuver);

@override
String toString() {
  return 'NavigationStep(instruction: $instruction, distanceMeters: $distanceMeters, durationSeconds: $durationSeconds, startLocation: $startLocation, endLocation: $endLocation, maneuver: $maneuver)';
}


}

/// @nodoc
abstract mixin class _$NavigationStepCopyWith<$Res> implements $NavigationStepCopyWith<$Res> {
  factory _$NavigationStepCopyWith(_NavigationStep value, $Res Function(_NavigationStep) _then) = __$NavigationStepCopyWithImpl;
@override @useResult
$Res call({
 String instruction, int distanceMeters, int durationSeconds, GeoPoint startLocation, GeoPoint endLocation, String maneuver
});


@override $GeoPointCopyWith<$Res> get startLocation;@override $GeoPointCopyWith<$Res> get endLocation;

}
/// @nodoc
class __$NavigationStepCopyWithImpl<$Res>
    implements _$NavigationStepCopyWith<$Res> {
  __$NavigationStepCopyWithImpl(this._self, this._then);

  final _NavigationStep _self;
  final $Res Function(_NavigationStep) _then;

/// Create a copy of NavigationStep
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? instruction = null,Object? distanceMeters = null,Object? durationSeconds = null,Object? startLocation = null,Object? endLocation = null,Object? maneuver = null,}) {
  return _then(_NavigationStep(
instruction: null == instruction ? _self.instruction : instruction // ignore: cast_nullable_to_non_nullable
as String,distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,startLocation: null == startLocation ? _self.startLocation : startLocation // ignore: cast_nullable_to_non_nullable
as GeoPoint,endLocation: null == endLocation ? _self.endLocation : endLocation // ignore: cast_nullable_to_non_nullable
as GeoPoint,maneuver: null == maneuver ? _self.maneuver : maneuver // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of NavigationStep
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get startLocation {
  
  return $GeoPointCopyWith<$Res>(_self.startLocation, (value) {
    return _then(_self.copyWith(startLocation: value));
  });
}/// Create a copy of NavigationStep
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get endLocation {
  
  return $GeoPointCopyWith<$Res>(_self.endLocation, (value) {
    return _then(_self.copyWith(endLocation: value));
  });
}
}


/// @nodoc
mixin _$NavigationRoute {

 String get destinationLabel; String get destinationAddress; GeoPoint get origin; GeoPoint get destination; int get totalDistanceMeters; int get totalDurationSeconds; List<GeoPoint> get polylinePoints; List<NavigationStep> get steps; String get summary; bool get isFallbackEstimate; String get providerSource;
/// Create a copy of NavigationRoute
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NavigationRouteCopyWith<NavigationRoute> get copyWith => _$NavigationRouteCopyWithImpl<NavigationRoute>(this as NavigationRoute, _$identity);

  /// Serializes this NavigationRoute to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NavigationRoute&&(identical(other.destinationLabel, destinationLabel) || other.destinationLabel == destinationLabel)&&(identical(other.destinationAddress, destinationAddress) || other.destinationAddress == destinationAddress)&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.destination, destination) || other.destination == destination)&&(identical(other.totalDistanceMeters, totalDistanceMeters) || other.totalDistanceMeters == totalDistanceMeters)&&(identical(other.totalDurationSeconds, totalDurationSeconds) || other.totalDurationSeconds == totalDurationSeconds)&&const DeepCollectionEquality().equals(other.polylinePoints, polylinePoints)&&const DeepCollectionEquality().equals(other.steps, steps)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.isFallbackEstimate, isFallbackEstimate) || other.isFallbackEstimate == isFallbackEstimate)&&(identical(other.providerSource, providerSource) || other.providerSource == providerSource));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,destinationLabel,destinationAddress,origin,destination,totalDistanceMeters,totalDurationSeconds,const DeepCollectionEquality().hash(polylinePoints),const DeepCollectionEquality().hash(steps),summary,isFallbackEstimate,providerSource);

@override
String toString() {
  return 'NavigationRoute(destinationLabel: $destinationLabel, destinationAddress: $destinationAddress, origin: $origin, destination: $destination, totalDistanceMeters: $totalDistanceMeters, totalDurationSeconds: $totalDurationSeconds, polylinePoints: $polylinePoints, steps: $steps, summary: $summary, isFallbackEstimate: $isFallbackEstimate, providerSource: $providerSource)';
}


}

/// @nodoc
abstract mixin class $NavigationRouteCopyWith<$Res>  {
  factory $NavigationRouteCopyWith(NavigationRoute value, $Res Function(NavigationRoute) _then) = _$NavigationRouteCopyWithImpl;
@useResult
$Res call({
 String destinationLabel, String destinationAddress, GeoPoint origin, GeoPoint destination, int totalDistanceMeters, int totalDurationSeconds, List<GeoPoint> polylinePoints, List<NavigationStep> steps, String summary, bool isFallbackEstimate, String providerSource
});


$GeoPointCopyWith<$Res> get origin;$GeoPointCopyWith<$Res> get destination;

}
/// @nodoc
class _$NavigationRouteCopyWithImpl<$Res>
    implements $NavigationRouteCopyWith<$Res> {
  _$NavigationRouteCopyWithImpl(this._self, this._then);

  final NavigationRoute _self;
  final $Res Function(NavigationRoute) _then;

/// Create a copy of NavigationRoute
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? destinationLabel = null,Object? destinationAddress = null,Object? origin = null,Object? destination = null,Object? totalDistanceMeters = null,Object? totalDurationSeconds = null,Object? polylinePoints = null,Object? steps = null,Object? summary = null,Object? isFallbackEstimate = null,Object? providerSource = null,}) {
  return _then(_self.copyWith(
destinationLabel: null == destinationLabel ? _self.destinationLabel : destinationLabel // ignore: cast_nullable_to_non_nullable
as String,destinationAddress: null == destinationAddress ? _self.destinationAddress : destinationAddress // ignore: cast_nullable_to_non_nullable
as String,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as GeoPoint,destination: null == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as GeoPoint,totalDistanceMeters: null == totalDistanceMeters ? _self.totalDistanceMeters : totalDistanceMeters // ignore: cast_nullable_to_non_nullable
as int,totalDurationSeconds: null == totalDurationSeconds ? _self.totalDurationSeconds : totalDurationSeconds // ignore: cast_nullable_to_non_nullable
as int,polylinePoints: null == polylinePoints ? _self.polylinePoints : polylinePoints // ignore: cast_nullable_to_non_nullable
as List<GeoPoint>,steps: null == steps ? _self.steps : steps // ignore: cast_nullable_to_non_nullable
as List<NavigationStep>,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,isFallbackEstimate: null == isFallbackEstimate ? _self.isFallbackEstimate : isFallbackEstimate // ignore: cast_nullable_to_non_nullable
as bool,providerSource: null == providerSource ? _self.providerSource : providerSource // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of NavigationRoute
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get origin {
  
  return $GeoPointCopyWith<$Res>(_self.origin, (value) {
    return _then(_self.copyWith(origin: value));
  });
}/// Create a copy of NavigationRoute
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get destination {
  
  return $GeoPointCopyWith<$Res>(_self.destination, (value) {
    return _then(_self.copyWith(destination: value));
  });
}
}


/// Adds pattern-matching-related methods to [NavigationRoute].
extension NavigationRoutePatterns on NavigationRoute {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NavigationRoute value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NavigationRoute() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NavigationRoute value)  $default,){
final _that = this;
switch (_that) {
case _NavigationRoute():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NavigationRoute value)?  $default,){
final _that = this;
switch (_that) {
case _NavigationRoute() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String destinationLabel,  String destinationAddress,  GeoPoint origin,  GeoPoint destination,  int totalDistanceMeters,  int totalDurationSeconds,  List<GeoPoint> polylinePoints,  List<NavigationStep> steps,  String summary,  bool isFallbackEstimate,  String providerSource)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NavigationRoute() when $default != null:
return $default(_that.destinationLabel,_that.destinationAddress,_that.origin,_that.destination,_that.totalDistanceMeters,_that.totalDurationSeconds,_that.polylinePoints,_that.steps,_that.summary,_that.isFallbackEstimate,_that.providerSource);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String destinationLabel,  String destinationAddress,  GeoPoint origin,  GeoPoint destination,  int totalDistanceMeters,  int totalDurationSeconds,  List<GeoPoint> polylinePoints,  List<NavigationStep> steps,  String summary,  bool isFallbackEstimate,  String providerSource)  $default,) {final _that = this;
switch (_that) {
case _NavigationRoute():
return $default(_that.destinationLabel,_that.destinationAddress,_that.origin,_that.destination,_that.totalDistanceMeters,_that.totalDurationSeconds,_that.polylinePoints,_that.steps,_that.summary,_that.isFallbackEstimate,_that.providerSource);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String destinationLabel,  String destinationAddress,  GeoPoint origin,  GeoPoint destination,  int totalDistanceMeters,  int totalDurationSeconds,  List<GeoPoint> polylinePoints,  List<NavigationStep> steps,  String summary,  bool isFallbackEstimate,  String providerSource)?  $default,) {final _that = this;
switch (_that) {
case _NavigationRoute() when $default != null:
return $default(_that.destinationLabel,_that.destinationAddress,_that.origin,_that.destination,_that.totalDistanceMeters,_that.totalDurationSeconds,_that.polylinePoints,_that.steps,_that.summary,_that.isFallbackEstimate,_that.providerSource);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NavigationRoute implements NavigationRoute {
  const _NavigationRoute({required this.destinationLabel, required this.destinationAddress, required this.origin, required this.destination, required this.totalDistanceMeters, required this.totalDurationSeconds, required final  List<GeoPoint> polylinePoints, required final  List<NavigationStep> steps, this.summary = '', this.isFallbackEstimate = false, this.providerSource = 'routes_v2'}): _polylinePoints = polylinePoints,_steps = steps;
  factory _NavigationRoute.fromJson(Map<String, dynamic> json) => _$NavigationRouteFromJson(json);

@override final  String destinationLabel;
@override final  String destinationAddress;
@override final  GeoPoint origin;
@override final  GeoPoint destination;
@override final  int totalDistanceMeters;
@override final  int totalDurationSeconds;
 final  List<GeoPoint> _polylinePoints;
@override List<GeoPoint> get polylinePoints {
  if (_polylinePoints is EqualUnmodifiableListView) return _polylinePoints;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_polylinePoints);
}

 final  List<NavigationStep> _steps;
@override List<NavigationStep> get steps {
  if (_steps is EqualUnmodifiableListView) return _steps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_steps);
}

@override@JsonKey() final  String summary;
@override@JsonKey() final  bool isFallbackEstimate;
@override@JsonKey() final  String providerSource;

/// Create a copy of NavigationRoute
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NavigationRouteCopyWith<_NavigationRoute> get copyWith => __$NavigationRouteCopyWithImpl<_NavigationRoute>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NavigationRouteToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NavigationRoute&&(identical(other.destinationLabel, destinationLabel) || other.destinationLabel == destinationLabel)&&(identical(other.destinationAddress, destinationAddress) || other.destinationAddress == destinationAddress)&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.destination, destination) || other.destination == destination)&&(identical(other.totalDistanceMeters, totalDistanceMeters) || other.totalDistanceMeters == totalDistanceMeters)&&(identical(other.totalDurationSeconds, totalDurationSeconds) || other.totalDurationSeconds == totalDurationSeconds)&&const DeepCollectionEquality().equals(other._polylinePoints, _polylinePoints)&&const DeepCollectionEquality().equals(other._steps, _steps)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.isFallbackEstimate, isFallbackEstimate) || other.isFallbackEstimate == isFallbackEstimate)&&(identical(other.providerSource, providerSource) || other.providerSource == providerSource));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,destinationLabel,destinationAddress,origin,destination,totalDistanceMeters,totalDurationSeconds,const DeepCollectionEquality().hash(_polylinePoints),const DeepCollectionEquality().hash(_steps),summary,isFallbackEstimate,providerSource);

@override
String toString() {
  return 'NavigationRoute(destinationLabel: $destinationLabel, destinationAddress: $destinationAddress, origin: $origin, destination: $destination, totalDistanceMeters: $totalDistanceMeters, totalDurationSeconds: $totalDurationSeconds, polylinePoints: $polylinePoints, steps: $steps, summary: $summary, isFallbackEstimate: $isFallbackEstimate, providerSource: $providerSource)';
}


}

/// @nodoc
abstract mixin class _$NavigationRouteCopyWith<$Res> implements $NavigationRouteCopyWith<$Res> {
  factory _$NavigationRouteCopyWith(_NavigationRoute value, $Res Function(_NavigationRoute) _then) = __$NavigationRouteCopyWithImpl;
@override @useResult
$Res call({
 String destinationLabel, String destinationAddress, GeoPoint origin, GeoPoint destination, int totalDistanceMeters, int totalDurationSeconds, List<GeoPoint> polylinePoints, List<NavigationStep> steps, String summary, bool isFallbackEstimate, String providerSource
});


@override $GeoPointCopyWith<$Res> get origin;@override $GeoPointCopyWith<$Res> get destination;

}
/// @nodoc
class __$NavigationRouteCopyWithImpl<$Res>
    implements _$NavigationRouteCopyWith<$Res> {
  __$NavigationRouteCopyWithImpl(this._self, this._then);

  final _NavigationRoute _self;
  final $Res Function(_NavigationRoute) _then;

/// Create a copy of NavigationRoute
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? destinationLabel = null,Object? destinationAddress = null,Object? origin = null,Object? destination = null,Object? totalDistanceMeters = null,Object? totalDurationSeconds = null,Object? polylinePoints = null,Object? steps = null,Object? summary = null,Object? isFallbackEstimate = null,Object? providerSource = null,}) {
  return _then(_NavigationRoute(
destinationLabel: null == destinationLabel ? _self.destinationLabel : destinationLabel // ignore: cast_nullable_to_non_nullable
as String,destinationAddress: null == destinationAddress ? _self.destinationAddress : destinationAddress // ignore: cast_nullable_to_non_nullable
as String,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as GeoPoint,destination: null == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as GeoPoint,totalDistanceMeters: null == totalDistanceMeters ? _self.totalDistanceMeters : totalDistanceMeters // ignore: cast_nullable_to_non_nullable
as int,totalDurationSeconds: null == totalDurationSeconds ? _self.totalDurationSeconds : totalDurationSeconds // ignore: cast_nullable_to_non_nullable
as int,polylinePoints: null == polylinePoints ? _self._polylinePoints : polylinePoints // ignore: cast_nullable_to_non_nullable
as List<GeoPoint>,steps: null == steps ? _self._steps : steps // ignore: cast_nullable_to_non_nullable
as List<NavigationStep>,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,isFallbackEstimate: null == isFallbackEstimate ? _self.isFallbackEstimate : isFallbackEstimate // ignore: cast_nullable_to_non_nullable
as bool,providerSource: null == providerSource ? _self.providerSource : providerSource // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of NavigationRoute
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get origin {
  
  return $GeoPointCopyWith<$Res>(_self.origin, (value) {
    return _then(_self.copyWith(origin: value));
  });
}/// Create a copy of NavigationRoute
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get destination {
  
  return $GeoPointCopyWith<$Res>(_self.destination, (value) {
    return _then(_self.copyWith(destination: value));
  });
}
}


/// @nodoc
mixin _$NavigationState {

 NavigationStatus get status; NavigationRoute? get route; int get currentStepIndex; int get remainingDistanceMeters; int get remainingDurationSeconds; String? get errorMessage;
/// Create a copy of NavigationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NavigationStateCopyWith<NavigationState> get copyWith => _$NavigationStateCopyWithImpl<NavigationState>(this as NavigationState, _$identity);

  /// Serializes this NavigationState to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NavigationState&&(identical(other.status, status) || other.status == status)&&(identical(other.route, route) || other.route == route)&&(identical(other.currentStepIndex, currentStepIndex) || other.currentStepIndex == currentStepIndex)&&(identical(other.remainingDistanceMeters, remainingDistanceMeters) || other.remainingDistanceMeters == remainingDistanceMeters)&&(identical(other.remainingDurationSeconds, remainingDurationSeconds) || other.remainingDurationSeconds == remainingDurationSeconds)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,route,currentStepIndex,remainingDistanceMeters,remainingDurationSeconds,errorMessage);

@override
String toString() {
  return 'NavigationState(status: $status, route: $route, currentStepIndex: $currentStepIndex, remainingDistanceMeters: $remainingDistanceMeters, remainingDurationSeconds: $remainingDurationSeconds, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class $NavigationStateCopyWith<$Res>  {
  factory $NavigationStateCopyWith(NavigationState value, $Res Function(NavigationState) _then) = _$NavigationStateCopyWithImpl;
@useResult
$Res call({
 NavigationStatus status, NavigationRoute? route, int currentStepIndex, int remainingDistanceMeters, int remainingDurationSeconds, String? errorMessage
});


$NavigationRouteCopyWith<$Res>? get route;

}
/// @nodoc
class _$NavigationStateCopyWithImpl<$Res>
    implements $NavigationStateCopyWith<$Res> {
  _$NavigationStateCopyWithImpl(this._self, this._then);

  final NavigationState _self;
  final $Res Function(NavigationState) _then;

/// Create a copy of NavigationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? route = freezed,Object? currentStepIndex = null,Object? remainingDistanceMeters = null,Object? remainingDurationSeconds = null,Object? errorMessage = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as NavigationStatus,route: freezed == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as NavigationRoute?,currentStepIndex: null == currentStepIndex ? _self.currentStepIndex : currentStepIndex // ignore: cast_nullable_to_non_nullable
as int,remainingDistanceMeters: null == remainingDistanceMeters ? _self.remainingDistanceMeters : remainingDistanceMeters // ignore: cast_nullable_to_non_nullable
as int,remainingDurationSeconds: null == remainingDurationSeconds ? _self.remainingDurationSeconds : remainingDurationSeconds // ignore: cast_nullable_to_non_nullable
as int,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of NavigationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NavigationRouteCopyWith<$Res>? get route {
    if (_self.route == null) {
    return null;
  }

  return $NavigationRouteCopyWith<$Res>(_self.route!, (value) {
    return _then(_self.copyWith(route: value));
  });
}
}


/// Adds pattern-matching-related methods to [NavigationState].
extension NavigationStatePatterns on NavigationState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NavigationState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NavigationState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NavigationState value)  $default,){
final _that = this;
switch (_that) {
case _NavigationState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NavigationState value)?  $default,){
final _that = this;
switch (_that) {
case _NavigationState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NavigationStatus status,  NavigationRoute? route,  int currentStepIndex,  int remainingDistanceMeters,  int remainingDurationSeconds,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NavigationState() when $default != null:
return $default(_that.status,_that.route,_that.currentStepIndex,_that.remainingDistanceMeters,_that.remainingDurationSeconds,_that.errorMessage);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NavigationStatus status,  NavigationRoute? route,  int currentStepIndex,  int remainingDistanceMeters,  int remainingDurationSeconds,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _NavigationState():
return $default(_that.status,_that.route,_that.currentStepIndex,_that.remainingDistanceMeters,_that.remainingDurationSeconds,_that.errorMessage);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NavigationStatus status,  NavigationRoute? route,  int currentStepIndex,  int remainingDistanceMeters,  int remainingDurationSeconds,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _NavigationState() when $default != null:
return $default(_that.status,_that.route,_that.currentStepIndex,_that.remainingDistanceMeters,_that.remainingDurationSeconds,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NavigationState implements NavigationState {
  const _NavigationState({this.status = NavigationStatus.idle, this.route, this.currentStepIndex = 0, this.remainingDistanceMeters = 0, this.remainingDurationSeconds = 0, this.errorMessage});
  factory _NavigationState.fromJson(Map<String, dynamic> json) => _$NavigationStateFromJson(json);

@override@JsonKey() final  NavigationStatus status;
@override final  NavigationRoute? route;
@override@JsonKey() final  int currentStepIndex;
@override@JsonKey() final  int remainingDistanceMeters;
@override@JsonKey() final  int remainingDurationSeconds;
@override final  String? errorMessage;

/// Create a copy of NavigationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NavigationStateCopyWith<_NavigationState> get copyWith => __$NavigationStateCopyWithImpl<_NavigationState>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NavigationStateToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NavigationState&&(identical(other.status, status) || other.status == status)&&(identical(other.route, route) || other.route == route)&&(identical(other.currentStepIndex, currentStepIndex) || other.currentStepIndex == currentStepIndex)&&(identical(other.remainingDistanceMeters, remainingDistanceMeters) || other.remainingDistanceMeters == remainingDistanceMeters)&&(identical(other.remainingDurationSeconds, remainingDurationSeconds) || other.remainingDurationSeconds == remainingDurationSeconds)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,route,currentStepIndex,remainingDistanceMeters,remainingDurationSeconds,errorMessage);

@override
String toString() {
  return 'NavigationState(status: $status, route: $route, currentStepIndex: $currentStepIndex, remainingDistanceMeters: $remainingDistanceMeters, remainingDurationSeconds: $remainingDurationSeconds, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$NavigationStateCopyWith<$Res> implements $NavigationStateCopyWith<$Res> {
  factory _$NavigationStateCopyWith(_NavigationState value, $Res Function(_NavigationState) _then) = __$NavigationStateCopyWithImpl;
@override @useResult
$Res call({
 NavigationStatus status, NavigationRoute? route, int currentStepIndex, int remainingDistanceMeters, int remainingDurationSeconds, String? errorMessage
});


@override $NavigationRouteCopyWith<$Res>? get route;

}
/// @nodoc
class __$NavigationStateCopyWithImpl<$Res>
    implements _$NavigationStateCopyWith<$Res> {
  __$NavigationStateCopyWithImpl(this._self, this._then);

  final _NavigationState _self;
  final $Res Function(_NavigationState) _then;

/// Create a copy of NavigationState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? route = freezed,Object? currentStepIndex = null,Object? remainingDistanceMeters = null,Object? remainingDurationSeconds = null,Object? errorMessage = freezed,}) {
  return _then(_NavigationState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as NavigationStatus,route: freezed == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as NavigationRoute?,currentStepIndex: null == currentStepIndex ? _self.currentStepIndex : currentStepIndex // ignore: cast_nullable_to_non_nullable
as int,remainingDistanceMeters: null == remainingDistanceMeters ? _self.remainingDistanceMeters : remainingDistanceMeters // ignore: cast_nullable_to_non_nullable
as int,remainingDurationSeconds: null == remainingDurationSeconds ? _self.remainingDurationSeconds : remainingDurationSeconds // ignore: cast_nullable_to_non_nullable
as int,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of NavigationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NavigationRouteCopyWith<$Res>? get route {
    if (_self.route == null) {
    return null;
  }

  return $NavigationRouteCopyWith<$Res>(_self.route!, (value) {
    return _then(_self.copyWith(route: value));
  });
}
}

// dart format on
