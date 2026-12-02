import 'package:freezed_annotation/freezed_annotation.dart';

part 'memorial_model.freezed.dart';
part 'memorial_model.g.dart';

/// Broad U.S. cultural region for coast-to-coast memorial filtering.
enum MemorialRegion {
  @JsonValue('west_coast')
  westCoast,
  @JsonValue('south')
  south,
  @JsonValue('east_coast')
  eastCoast,
  @JsonValue('midwest')
  midwest,
}

/// Publicly documented coast-to-coast hip-hop historical memorial location.
/// Framed strictly as neutral documentary / cultural history with verified
/// public intersections, non-graphic landmark imagery, and source citations.
@freezed
abstract class HipHopMemorial with _$HipHopMemorial {
  const factory HipHopMemorial({
    required String id,
    required String artistName,
    required String subtitle,
    required String dateLabel,
    required String cityName,
    required String citySlug,
    required String stateCode,
    required MemorialRegion region,
    required String landmarkName,
    required String address,
    required double latitude,
    required double longitude,
    required String summary,
    required String sourceCitation,
    String? customPhotoUrl,
    String? artistPhotoAsset,
    @Default('') String artistPhotoCredit,
    @Default('Google Street View / Public Landmark') String photoAttribution,
    @Default('Historical / Publicly Documented Cultural Landmark')
    String historicalLabel,
  }) = _HipHopMemorial;

  factory HipHopMemorial.fromJson(Map<String, dynamic> json) =>
      _$HipHopMemorialFromJson(json);
}
