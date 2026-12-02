// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'memorial_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HipHopMemorial {

 String get id; String get artistName; String get subtitle; String get dateLabel; String get cityName; String get citySlug; String get stateCode; MemorialRegion get region; String get landmarkName; String get address; double get latitude; double get longitude; String get summary; String get sourceCitation; String? get customPhotoUrl; String? get artistPhotoAsset; String get artistPhotoCredit; String get photoAttribution; String get historicalLabel;
/// Create a copy of HipHopMemorial
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HipHopMemorialCopyWith<HipHopMemorial> get copyWith => _$HipHopMemorialCopyWithImpl<HipHopMemorial>(this as HipHopMemorial, _$identity);

  /// Serializes this HipHopMemorial to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HipHopMemorial&&(identical(other.id, id) || other.id == id)&&(identical(other.artistName, artistName) || other.artistName == artistName)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.dateLabel, dateLabel) || other.dateLabel == dateLabel)&&(identical(other.cityName, cityName) || other.cityName == cityName)&&(identical(other.citySlug, citySlug) || other.citySlug == citySlug)&&(identical(other.stateCode, stateCode) || other.stateCode == stateCode)&&(identical(other.region, region) || other.region == region)&&(identical(other.landmarkName, landmarkName) || other.landmarkName == landmarkName)&&(identical(other.address, address) || other.address == address)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.sourceCitation, sourceCitation) || other.sourceCitation == sourceCitation)&&(identical(other.customPhotoUrl, customPhotoUrl) || other.customPhotoUrl == customPhotoUrl)&&(identical(other.artistPhotoAsset, artistPhotoAsset) || other.artistPhotoAsset == artistPhotoAsset)&&(identical(other.artistPhotoCredit, artistPhotoCredit) || other.artistPhotoCredit == artistPhotoCredit)&&(identical(other.photoAttribution, photoAttribution) || other.photoAttribution == photoAttribution)&&(identical(other.historicalLabel, historicalLabel) || other.historicalLabel == historicalLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,artistName,subtitle,dateLabel,cityName,citySlug,stateCode,region,landmarkName,address,latitude,longitude,summary,sourceCitation,customPhotoUrl,artistPhotoAsset,artistPhotoCredit,photoAttribution,historicalLabel]);

@override
String toString() {
  return 'HipHopMemorial(id: $id, artistName: $artistName, subtitle: $subtitle, dateLabel: $dateLabel, cityName: $cityName, citySlug: $citySlug, stateCode: $stateCode, region: $region, landmarkName: $landmarkName, address: $address, latitude: $latitude, longitude: $longitude, summary: $summary, sourceCitation: $sourceCitation, customPhotoUrl: $customPhotoUrl, artistPhotoAsset: $artistPhotoAsset, artistPhotoCredit: $artistPhotoCredit, photoAttribution: $photoAttribution, historicalLabel: $historicalLabel)';
}


}

/// @nodoc
abstract mixin class $HipHopMemorialCopyWith<$Res>  {
  factory $HipHopMemorialCopyWith(HipHopMemorial value, $Res Function(HipHopMemorial) _then) = _$HipHopMemorialCopyWithImpl;
@useResult
$Res call({
 String id, String artistName, String subtitle, String dateLabel, String cityName, String citySlug, String stateCode, MemorialRegion region, String landmarkName, String address, double latitude, double longitude, String summary, String sourceCitation, String? customPhotoUrl, String? artistPhotoAsset, String artistPhotoCredit, String photoAttribution, String historicalLabel
});




}
/// @nodoc
class _$HipHopMemorialCopyWithImpl<$Res>
    implements $HipHopMemorialCopyWith<$Res> {
  _$HipHopMemorialCopyWithImpl(this._self, this._then);

  final HipHopMemorial _self;
  final $Res Function(HipHopMemorial) _then;

/// Create a copy of HipHopMemorial
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? artistName = null,Object? subtitle = null,Object? dateLabel = null,Object? cityName = null,Object? citySlug = null,Object? stateCode = null,Object? region = null,Object? landmarkName = null,Object? address = null,Object? latitude = null,Object? longitude = null,Object? summary = null,Object? sourceCitation = null,Object? customPhotoUrl = freezed,Object? artistPhotoAsset = freezed,Object? artistPhotoCredit = null,Object? photoAttribution = null,Object? historicalLabel = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,artistName: null == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,dateLabel: null == dateLabel ? _self.dateLabel : dateLabel // ignore: cast_nullable_to_non_nullable
as String,cityName: null == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String,citySlug: null == citySlug ? _self.citySlug : citySlug // ignore: cast_nullable_to_non_nullable
as String,stateCode: null == stateCode ? _self.stateCode : stateCode // ignore: cast_nullable_to_non_nullable
as String,region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as MemorialRegion,landmarkName: null == landmarkName ? _self.landmarkName : landmarkName // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,sourceCitation: null == sourceCitation ? _self.sourceCitation : sourceCitation // ignore: cast_nullable_to_non_nullable
as String,customPhotoUrl: freezed == customPhotoUrl ? _self.customPhotoUrl : customPhotoUrl // ignore: cast_nullable_to_non_nullable
as String?,artistPhotoAsset: freezed == artistPhotoAsset ? _self.artistPhotoAsset : artistPhotoAsset // ignore: cast_nullable_to_non_nullable
as String?,artistPhotoCredit: null == artistPhotoCredit ? _self.artistPhotoCredit : artistPhotoCredit // ignore: cast_nullable_to_non_nullable
as String,photoAttribution: null == photoAttribution ? _self.photoAttribution : photoAttribution // ignore: cast_nullable_to_non_nullable
as String,historicalLabel: null == historicalLabel ? _self.historicalLabel : historicalLabel // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [HipHopMemorial].
extension HipHopMemorialPatterns on HipHopMemorial {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HipHopMemorial value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HipHopMemorial() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HipHopMemorial value)  $default,){
final _that = this;
switch (_that) {
case _HipHopMemorial():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HipHopMemorial value)?  $default,){
final _that = this;
switch (_that) {
case _HipHopMemorial() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String artistName,  String subtitle,  String dateLabel,  String cityName,  String citySlug,  String stateCode,  MemorialRegion region,  String landmarkName,  String address,  double latitude,  double longitude,  String summary,  String sourceCitation,  String? customPhotoUrl,  String? artistPhotoAsset,  String artistPhotoCredit,  String photoAttribution,  String historicalLabel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HipHopMemorial() when $default != null:
return $default(_that.id,_that.artistName,_that.subtitle,_that.dateLabel,_that.cityName,_that.citySlug,_that.stateCode,_that.region,_that.landmarkName,_that.address,_that.latitude,_that.longitude,_that.summary,_that.sourceCitation,_that.customPhotoUrl,_that.artistPhotoAsset,_that.artistPhotoCredit,_that.photoAttribution,_that.historicalLabel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String artistName,  String subtitle,  String dateLabel,  String cityName,  String citySlug,  String stateCode,  MemorialRegion region,  String landmarkName,  String address,  double latitude,  double longitude,  String summary,  String sourceCitation,  String? customPhotoUrl,  String? artistPhotoAsset,  String artistPhotoCredit,  String photoAttribution,  String historicalLabel)  $default,) {final _that = this;
switch (_that) {
case _HipHopMemorial():
return $default(_that.id,_that.artistName,_that.subtitle,_that.dateLabel,_that.cityName,_that.citySlug,_that.stateCode,_that.region,_that.landmarkName,_that.address,_that.latitude,_that.longitude,_that.summary,_that.sourceCitation,_that.customPhotoUrl,_that.artistPhotoAsset,_that.artistPhotoCredit,_that.photoAttribution,_that.historicalLabel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String artistName,  String subtitle,  String dateLabel,  String cityName,  String citySlug,  String stateCode,  MemorialRegion region,  String landmarkName,  String address,  double latitude,  double longitude,  String summary,  String sourceCitation,  String? customPhotoUrl,  String? artistPhotoAsset,  String artistPhotoCredit,  String photoAttribution,  String historicalLabel)?  $default,) {final _that = this;
switch (_that) {
case _HipHopMemorial() when $default != null:
return $default(_that.id,_that.artistName,_that.subtitle,_that.dateLabel,_that.cityName,_that.citySlug,_that.stateCode,_that.region,_that.landmarkName,_that.address,_that.latitude,_that.longitude,_that.summary,_that.sourceCitation,_that.customPhotoUrl,_that.artistPhotoAsset,_that.artistPhotoCredit,_that.photoAttribution,_that.historicalLabel);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HipHopMemorial implements HipHopMemorial {
  const _HipHopMemorial({required this.id, required this.artistName, required this.subtitle, required this.dateLabel, required this.cityName, required this.citySlug, required this.stateCode, required this.region, required this.landmarkName, required this.address, required this.latitude, required this.longitude, required this.summary, required this.sourceCitation, this.customPhotoUrl, this.artistPhotoAsset, this.artistPhotoCredit = '', this.photoAttribution = 'Google Street View / Public Landmark', this.historicalLabel = 'Historical / Publicly Documented Cultural Landmark'});
  factory _HipHopMemorial.fromJson(Map<String, dynamic> json) => _$HipHopMemorialFromJson(json);

@override final  String id;
@override final  String artistName;
@override final  String subtitle;
@override final  String dateLabel;
@override final  String cityName;
@override final  String citySlug;
@override final  String stateCode;
@override final  MemorialRegion region;
@override final  String landmarkName;
@override final  String address;
@override final  double latitude;
@override final  double longitude;
@override final  String summary;
@override final  String sourceCitation;
@override final  String? customPhotoUrl;
@override final  String? artistPhotoAsset;
@override@JsonKey() final  String artistPhotoCredit;
@override@JsonKey() final  String photoAttribution;
@override@JsonKey() final  String historicalLabel;

/// Create a copy of HipHopMemorial
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HipHopMemorialCopyWith<_HipHopMemorial> get copyWith => __$HipHopMemorialCopyWithImpl<_HipHopMemorial>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HipHopMemorialToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HipHopMemorial&&(identical(other.id, id) || other.id == id)&&(identical(other.artistName, artistName) || other.artistName == artistName)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.dateLabel, dateLabel) || other.dateLabel == dateLabel)&&(identical(other.cityName, cityName) || other.cityName == cityName)&&(identical(other.citySlug, citySlug) || other.citySlug == citySlug)&&(identical(other.stateCode, stateCode) || other.stateCode == stateCode)&&(identical(other.region, region) || other.region == region)&&(identical(other.landmarkName, landmarkName) || other.landmarkName == landmarkName)&&(identical(other.address, address) || other.address == address)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.sourceCitation, sourceCitation) || other.sourceCitation == sourceCitation)&&(identical(other.customPhotoUrl, customPhotoUrl) || other.customPhotoUrl == customPhotoUrl)&&(identical(other.artistPhotoAsset, artistPhotoAsset) || other.artistPhotoAsset == artistPhotoAsset)&&(identical(other.artistPhotoCredit, artistPhotoCredit) || other.artistPhotoCredit == artistPhotoCredit)&&(identical(other.photoAttribution, photoAttribution) || other.photoAttribution == photoAttribution)&&(identical(other.historicalLabel, historicalLabel) || other.historicalLabel == historicalLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,artistName,subtitle,dateLabel,cityName,citySlug,stateCode,region,landmarkName,address,latitude,longitude,summary,sourceCitation,customPhotoUrl,artistPhotoAsset,artistPhotoCredit,photoAttribution,historicalLabel]);

@override
String toString() {
  return 'HipHopMemorial(id: $id, artistName: $artistName, subtitle: $subtitle, dateLabel: $dateLabel, cityName: $cityName, citySlug: $citySlug, stateCode: $stateCode, region: $region, landmarkName: $landmarkName, address: $address, latitude: $latitude, longitude: $longitude, summary: $summary, sourceCitation: $sourceCitation, customPhotoUrl: $customPhotoUrl, artistPhotoAsset: $artistPhotoAsset, artistPhotoCredit: $artistPhotoCredit, photoAttribution: $photoAttribution, historicalLabel: $historicalLabel)';
}


}

/// @nodoc
abstract mixin class _$HipHopMemorialCopyWith<$Res> implements $HipHopMemorialCopyWith<$Res> {
  factory _$HipHopMemorialCopyWith(_HipHopMemorial value, $Res Function(_HipHopMemorial) _then) = __$HipHopMemorialCopyWithImpl;
@override @useResult
$Res call({
 String id, String artistName, String subtitle, String dateLabel, String cityName, String citySlug, String stateCode, MemorialRegion region, String landmarkName, String address, double latitude, double longitude, String summary, String sourceCitation, String? customPhotoUrl, String? artistPhotoAsset, String artistPhotoCredit, String photoAttribution, String historicalLabel
});




}
/// @nodoc
class __$HipHopMemorialCopyWithImpl<$Res>
    implements _$HipHopMemorialCopyWith<$Res> {
  __$HipHopMemorialCopyWithImpl(this._self, this._then);

  final _HipHopMemorial _self;
  final $Res Function(_HipHopMemorial) _then;

/// Create a copy of HipHopMemorial
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? artistName = null,Object? subtitle = null,Object? dateLabel = null,Object? cityName = null,Object? citySlug = null,Object? stateCode = null,Object? region = null,Object? landmarkName = null,Object? address = null,Object? latitude = null,Object? longitude = null,Object? summary = null,Object? sourceCitation = null,Object? customPhotoUrl = freezed,Object? artistPhotoAsset = freezed,Object? artistPhotoCredit = null,Object? photoAttribution = null,Object? historicalLabel = null,}) {
  return _then(_HipHopMemorial(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,artistName: null == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,dateLabel: null == dateLabel ? _self.dateLabel : dateLabel // ignore: cast_nullable_to_non_nullable
as String,cityName: null == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String,citySlug: null == citySlug ? _self.citySlug : citySlug // ignore: cast_nullable_to_non_nullable
as String,stateCode: null == stateCode ? _self.stateCode : stateCode // ignore: cast_nullable_to_non_nullable
as String,region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as MemorialRegion,landmarkName: null == landmarkName ? _self.landmarkName : landmarkName // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,sourceCitation: null == sourceCitation ? _self.sourceCitation : sourceCitation // ignore: cast_nullable_to_non_nullable
as String,customPhotoUrl: freezed == customPhotoUrl ? _self.customPhotoUrl : customPhotoUrl // ignore: cast_nullable_to_non_nullable
as String?,artistPhotoAsset: freezed == artistPhotoAsset ? _self.artistPhotoAsset : artistPhotoAsset // ignore: cast_nullable_to_non_nullable
as String?,artistPhotoCredit: null == artistPhotoCredit ? _self.artistPhotoCredit : artistPhotoCredit // ignore: cast_nullable_to_non_nullable
as String,photoAttribution: null == photoAttribution ? _self.photoAttribution : photoAttribution // ignore: cast_nullable_to_non_nullable
as String,historicalLabel: null == historicalLabel ? _self.historicalLabel : historicalLabel // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
