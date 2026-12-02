// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memorial_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HipHopMemorial _$HipHopMemorialFromJson(Map<String, dynamic> json) =>
    _HipHopMemorial(
      id: json['id'] as String,
      artistName: json['artistName'] as String,
      subtitle: json['subtitle'] as String,
      dateLabel: json['dateLabel'] as String,
      cityName: json['cityName'] as String,
      citySlug: json['citySlug'] as String,
      stateCode: json['stateCode'] as String,
      region: $enumDecode(_$MemorialRegionEnumMap, json['region']),
      landmarkName: json['landmarkName'] as String,
      address: json['address'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      summary: json['summary'] as String,
      sourceCitation: json['sourceCitation'] as String,
      customPhotoUrl: json['customPhotoUrl'] as String?,
      artistPhotoAsset: json['artistPhotoAsset'] as String?,
      artistPhotoCredit: json['artistPhotoCredit'] as String? ?? '',
      photoAttribution:
          json['photoAttribution'] as String? ??
          'Google Street View / Public Landmark',
      historicalLabel:
          json['historicalLabel'] as String? ??
          'Historical / Publicly Documented Cultural Landmark',
    );

Map<String, dynamic> _$HipHopMemorialToJson(_HipHopMemorial instance) =>
    <String, dynamic>{
      'id': instance.id,
      'artistName': instance.artistName,
      'subtitle': instance.subtitle,
      'dateLabel': instance.dateLabel,
      'cityName': instance.cityName,
      'citySlug': instance.citySlug,
      'stateCode': instance.stateCode,
      'region': _$MemorialRegionEnumMap[instance.region]!,
      'landmarkName': instance.landmarkName,
      'address': instance.address,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'summary': instance.summary,
      'sourceCitation': instance.sourceCitation,
      'customPhotoUrl': instance.customPhotoUrl,
      'artistPhotoAsset': instance.artistPhotoAsset,
      'artistPhotoCredit': instance.artistPhotoCredit,
      'photoAttribution': instance.photoAttribution,
      'historicalLabel': instance.historicalLabel,
    };

const _$MemorialRegionEnumMap = {
  MemorialRegion.westCoast: 'west_coast',
  MemorialRegion.south: 'south',
  MemorialRegion.eastCoast: 'east_coast',
  MemorialRegion.midwest: 'midwest',
};
