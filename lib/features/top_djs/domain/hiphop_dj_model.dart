/// Pure-Dart domain models and debate share helpers for the 10-City Top 20
/// Hip-Hop DJs catalog.
///
/// Kept completely framework-agnostic and database-agnostic so models,
/// repositories, serializers, and messenger share builders remain portable
/// across mobile, web, headless tests, and external distribution adapters.
library;

/// Base AppDistro receipt URL for HipHop Maps viral Top 20 DJ Debate cards.
const String kTop20DjDebateBaseUrl =
    'https://crimemaps-515702.web.app/d/hiphop-maps';

/// Primary discipline / specialty classification for a Hip-Hop DJ.
enum DjSpecialty {
  mixtape,
  radio,
  club,
  battleTurntablist,
  producerDj,
  choppedScrewed;

  /// Full human-readable specialty label for detail sheets and filters.
  String get label => switch (this) {
    DjSpecialty.mixtape => 'Mixtape Pioneer',
    DjSpecialty.radio => 'Radio Personality',
    DjSpecialty.club => 'Club & Tour DJ',
    DjSpecialty.battleTurntablist => 'Battle / Turntablist',
    DjSpecialty.producerDj => 'Producer / DJ',
    DjSpecialty.choppedScrewed => 'Chopped & Screwed',
  };

  /// Compact badge label for map pins, chips, and compact cards.
  String get shortLabel => switch (this) {
    DjSpecialty.mixtape => 'Mixtape',
    DjSpecialty.radio => 'Radio',
    DjSpecialty.club => 'Club',
    DjSpecialty.battleTurntablist => 'Turntablist',
    DjSpecialty.producerDj => 'Producer-DJ',
    DjSpecialty.choppedScrewed => 'Screwed',
  };

  /// Canonical snake_case wire/JSON identifier.
  String get wireValue => switch (this) {
    DjSpecialty.mixtape => 'mixtape',
    DjSpecialty.radio => 'radio',
    DjSpecialty.club => 'club',
    DjSpecialty.battleTurntablist => 'battle_turntablist',
    DjSpecialty.producerDj => 'producer_dj',
    DjSpecialty.choppedScrewed => 'chopped_screwed',
  };

  /// Vibrant violet/cyan/gold/magenta/emerald ARGB accent (`0xFFRRGGBB`).
  int get accentArgb => switch (this) {
    DjSpecialty.mixtape => 0xFF8B5CF6,
    DjSpecialty.radio => 0xFF06B6D4,
    DjSpecialty.club => 0xFFF59E0B,
    DjSpecialty.battleTurntablist => 0xFFEC4899,
    DjSpecialty.producerDj => 0xFF10B981,
    DjSpecialty.choppedScrewed => 0xFFA855F7,
  };

  /// Hex color string matching [accentArgb].
  String get accentHex => switch (this) {
    DjSpecialty.mixtape => '#8B5CF6',
    DjSpecialty.radio => '#06B6D4',
    DjSpecialty.club => '#F59E0B',
    DjSpecialty.battleTurntablist => '#EC4899',
    DjSpecialty.producerDj => '#10B981',
    DjSpecialty.choppedScrewed => '#A855F7',
  };

  /// Parses a [DjSpecialty] from canonical wire values or enum names.
  static DjSpecialty fromWireValue(String? raw) {
    final normalized = (raw ?? '')
        .trim()
        .toLowerCase()
        .replaceAll('-', '_')
        .replaceAll(' ', '_');
    return switch (normalized) {
      'mixtape' || 'mixtapes' || 'mixtape_dj' => DjSpecialty.mixtape,
      'radio' || 'radio_dj' || 'on_air' => DjSpecialty.radio,
      'club' || 'club_dj' || 'tour' || 'tour_dj' => DjSpecialty.club,
      'battle_turntablist' ||
      'battleturntablist' ||
      'battle' ||
      'turntablist' ||
      'scratch' => DjSpecialty.battleTurntablist,
      'producer_dj' ||
      'producerdj' ||
      'producer' => DjSpecialty.producerDj,
      'chopped_screwed' ||
      'choppedscrewed' ||
      'chopped_and_screwed' ||
      'screwed' => DjSpecialty.choppedScrewed,
      _ => throw ArgumentError.value(
        raw,
        'raw',
        'Unknown DjSpecialty wire value',
      ),
    };
  }

  /// Lenient parser returning `null` for empty or unrecognized specialty values.
  static DjSpecialty? tryParse(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      return fromWireValue(raw);
    } on ArgumentError {
      return null;
    }
  }
}

/// Immutable representation of a ranked Hip-Hop DJ in one of the Top 10 U.S.
/// Hip-Hop Cities.
class HipHopDj {
  HipHopDj({
    required this.id,
    required this.name,
    required this.citySlug,
    required this.cityName,
    required this.stateCode,
    required this.cityRank,
    required this.neighborhood,
    required this.latitude,
    required this.longitude,
    required this.specialty,
    required this.knownFor,
    required List<String> affiliations,
    required this.bioSummary,
    required this.imageUrl,
    required this.eraLabel,
    List<String> relatedArtistMbids = const <String>[],
    this.isLegend = false,
  }) : affiliations = List<String>.unmodifiable(affiliations),
       relatedArtistMbids = List<String>.unmodifiable(relatedArtistMbids);

  /// Stable deterministic identifier (e.g., `dj-atl-01-drama`).
  final String id;

  /// Public stage name (e.g., `DJ Drama`).
  final String name;

  /// Canonical snake_case city slug from the 10 Top Hip-Hop Cities.
  final String citySlug;

  /// Display city name (e.g., `Atlanta`).
  final String cityName;

  /// Two-letter U.S. state abbreviation (e.g., `GA`).
  final String stateCode;

  /// City ranking strictly in `1..20`.
  final int cityRank;

  /// Iconic neighborhood, radio corridor, or venue district.
  final String neighborhood;

  /// Geographic latitude in decimal degrees.
  final double latitude;

  /// Geographic longitude in decimal degrees.
  final double longitude;

  /// Primary DJ specialty driving badge color and filtering.
  final DjSpecialty specialty;

  /// Concise signature credits, series, anthems, or radio shows.
  final String knownFor;

  /// Unmodifiable list of stations, crews, labels, and iconic clubs.
  final List<String> affiliations;

  /// Concise factual biography (`>= 45` characters).
  final String bioSummary;

  /// Verified direct HTTPS portrait or cover image URL.
  final String imageUrl;

  /// Active era label (e.g., `2000s–Present`).
  final String eraLabel;

  /// Optional linked MusicBrainz-style IDs from the curated HipHop Family Tree.
  final List<String> relatedArtistMbids;

  /// True for foundational pioneers and city-defining legends.
  final bool isLegend;

  /// Formatted `"Neighborhood • City, ST"` subtitle helper.
  String get locationSubtitle => '$neighborhood • $cityName, $stateCode';

  /// Formatted `"#<rank> <cityName>"` label helper.
  String get rankLabel => '#$cityRank $cityName';

  HipHopDj copyWith({
    String? id,
    String? name,
    String? citySlug,
    String? cityName,
    String? stateCode,
    int? cityRank,
    String? neighborhood,
    double? latitude,
    double? longitude,
    DjSpecialty? specialty,
    String? knownFor,
    List<String>? affiliations,
    String? bioSummary,
    String? imageUrl,
    String? eraLabel,
    List<String>? relatedArtistMbids,
    bool? isLegend,
  }) {
    return HipHopDj(
      id: id ?? this.id,
      name: name ?? this.name,
      citySlug: citySlug ?? this.citySlug,
      cityName: cityName ?? this.cityName,
      stateCode: stateCode ?? this.stateCode,
      cityRank: cityRank ?? this.cityRank,
      neighborhood: neighborhood ?? this.neighborhood,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      specialty: specialty ?? this.specialty,
      knownFor: knownFor ?? this.knownFor,
      affiliations: affiliations ?? this.affiliations,
      bioSummary: bioSummary ?? this.bioSummary,
      imageUrl: imageUrl ?? this.imageUrl,
      eraLabel: eraLabel ?? this.eraLabel,
      relatedArtistMbids: relatedArtistMbids ?? this.relatedArtistMbids,
      isLegend: isLegend ?? this.isLegend,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'citySlug': citySlug,
      'cityName': cityName,
      'stateCode': stateCode,
      'cityRank': cityRank,
      'neighborhood': neighborhood,
      'latitude': latitude,
      'longitude': longitude,
      'specialty': specialty.wireValue,
      'knownFor': knownFor,
      'affiliations': affiliations,
      'bioSummary': bioSummary,
      'imageUrl': imageUrl,
      'eraLabel': eraLabel,
      'relatedArtistMbids': relatedArtistMbids,
      'isLegend': isLegend,
    };
  }

  factory HipHopDj.fromJson(Map<String, dynamic> json) {
    final rawAffiliations = json['affiliations'];
    final affiliations = rawAffiliations is List
        ? rawAffiliations
              .map((Object? item) => item.toString())
              .toList(growable: false)
        : const <String>[];
    final rawMbids = json['relatedArtistMbids'];
    final relatedMbids = rawMbids is List
        ? rawMbids
              .map((Object? item) => item.toString())
              .toList(growable: false)
        : const <String>[];

    return HipHopDj(
      id: json['id'] as String,
      name: json['name'] as String,
      citySlug: json['citySlug'] as String,
      cityName: json['cityName'] as String,
      stateCode: json['stateCode'] as String,
      cityRank: (json['cityRank'] as num).toInt(),
      neighborhood: json['neighborhood'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      specialty: DjSpecialty.fromWireValue(json['specialty'] as String?),
      knownFor: json['knownFor'] as String,
      affiliations: affiliations,
      bioSummary: json['bioSummary'] as String,
      imageUrl: json['imageUrl'] as String,
      eraLabel: json['eraLabel'] as String,
      relatedArtistMbids: relatedMbids,
      isLegend: json['isLegend'] as bool? ?? false,
    );
  }

  static bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! HipHopDj) return false;
    return id == other.id &&
        name == other.name &&
        citySlug == other.citySlug &&
        cityName == other.cityName &&
        stateCode == other.stateCode &&
        cityRank == other.cityRank &&
        neighborhood == other.neighborhood &&
        latitude == other.latitude &&
        longitude == other.longitude &&
        specialty == other.specialty &&
        knownFor == other.knownFor &&
        _listEquals(affiliations, other.affiliations) &&
        bioSummary == other.bioSummary &&
        imageUrl == other.imageUrl &&
        eraLabel == other.eraLabel &&
        _listEquals(relatedArtistMbids, other.relatedArtistMbids) &&
        isLegend == other.isLegend;
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    citySlug,
    cityName,
    stateCode,
    cityRank,
    neighborhood,
    latitude,
    longitude,
    specialty,
    knownFor,
    Object.hashAll(affiliations),
    bioSummary,
    imageUrl,
    eraLabel,
    Object.hashAll(relatedArtistMbids),
    isLegend,
  );

  @override
  String toString() =>
      'HipHopDj(id: $id, name: $name, citySlug: $citySlug, '
      'cityRank: $cityRank, specialty: ${specialty.wireValue})';
}

/// Shareable payload for a viral city Top 20 DJs debate card.
typedef Top20DjDebateSharePayload = ({String url, String message});

/// Direct messenger and web launch URIs derived from a
/// [Top20DjDebateSharePayload].
typedef DjDebateMessengerLinks = ({
  Uri smsUri,
  Uri whatsappUri,
  Uri telegramUri,
  Uri cardUri,
});

/// Builds a viral "Top 20 DJs Debate" share URL and message for any Top 10
/// Hip-Hop city and DJ.
Top20DjDebateSharePayload buildTop20DjDebateSharePayload({
  required String citySlug,
  required String cityName,
  required String djName,
  int? cityRank,
  String? neighborhood,
}) {
  final normalizedSlug = citySlug
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9_]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  final safeSlug = normalizedSlug.isEmpty ? 'atlanta' : normalizedSlug;
  final cleanCity = cityName.trim().isEmpty ? 'Atlanta' : cityName.trim();
  final cleanDj = djName.trim().isEmpty ? 'Top 20 DJ' : djName.trim();
  final cleanHood = (neighborhood ?? '').trim();

  final url = '$kTop20DjDebateBaseUrl/debate-djs-$safeSlug';
  final rankPrefix = cityRank != null && cityRank > 0 ? '#$cityRank ' : '';
  final hoodSuffix = cleanHood.isNotEmpty ? ' ($cleanHood)' : '';
  final message =
      "🎧 $cleanCity's Top 20 DJs on HipHop Maps — "
      '$rankPrefix$cleanDj$hoodSuffix. '
      'Who runs the turntables? Vote & debate live:\n$url';

  return (url: url, message: message);
}

/// Builds 1-tap SMS, WhatsApp, Telegram, and live card URIs for a DJ debate
/// share payload without requiring any platform-specific share plugin.
DjDebateMessengerLinks buildDjDebateMessengerLinks(
  Top20DjDebateSharePayload payload,
) {
  return (
    smsUri: Uri(
      scheme: 'sms',
      queryParameters: <String, String>{'body': payload.message},
    ),
    whatsappUri: Uri.https(
      'wa.me',
      '/',
      <String, String>{'text': payload.message},
    ),
    telegramUri: Uri.https(
      't.me',
      '/share/url',
      <String, String>{
        'url': payload.url,
        'text': payload.message,
      },
    ),
    cardUri: Uri.parse(payload.url),
  );
}
