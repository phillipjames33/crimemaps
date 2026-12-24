/// Pure-Dart domain models and debate share helpers for the 10-City Top 20
/// Hip-Hop Producers catalog.
///
/// Kept completely framework-agnostic and database-agnostic so models,
/// repositories, serializers, and messenger share builders remain portable
/// across mobile, web, headless tests, and external distribution adapters.
library;

/// Base AppDistro receipt URL for HipHop Maps viral Top 20 Producer Debate
/// cards.
const String kTop20ProducerDebateBaseUrl =
    'https://crimemaps-515702.web.app/d/hiphop-maps';

/// Primary sonic lane / specialty classification for a Hip-Hop producer.
enum ProducerSpecialty {
  trap808,
  boomBap,
  gFunkWest,
  choppedScrewed,
  soulSample,
  drillDark,
  synthCrossover;

  /// Full human-readable specialty label for detail sheets and filters.
  String get label => switch (this) {
    ProducerSpecialty.trap808 => 'Trap & 808 Architect',
    ProducerSpecialty.boomBap => 'Boom-Bap Craft',
    ProducerSpecialty.gFunkWest => 'G-Funk / West Coast',
    ProducerSpecialty.choppedScrewed => 'Chopped & Screwed',
    ProducerSpecialty.soulSample => 'Soul & Sample Flip',
    ProducerSpecialty.drillDark => 'Drill / Dark Trap',
    ProducerSpecialty.synthCrossover => 'Synth & Crossover',
  };

  /// Compact badge label for map pins, chips, and compact cards.
  String get shortLabel => switch (this) {
    ProducerSpecialty.trap808 => 'Trap 808',
    ProducerSpecialty.boomBap => 'Boom-Bap',
    ProducerSpecialty.gFunkWest => 'G-Funk',
    ProducerSpecialty.choppedScrewed => 'Screwed',
    ProducerSpecialty.soulSample => 'Soul Sample',
    ProducerSpecialty.drillDark => 'Drill',
    ProducerSpecialty.synthCrossover => 'Synth',
  };

  /// Canonical snake_case wire/JSON identifier.
  String get wireValue => switch (this) {
    ProducerSpecialty.trap808 => 'trap_808',
    ProducerSpecialty.boomBap => 'boom_bap',
    ProducerSpecialty.gFunkWest => 'g_funk_west',
    ProducerSpecialty.choppedScrewed => 'chopped_screwed',
    ProducerSpecialty.soulSample => 'soul_sample',
    ProducerSpecialty.drillDark => 'drill_dark',
    ProducerSpecialty.synthCrossover => 'synth_crossover',
  };

  /// Rich studio-gold, amber, orange, emerald, violet, sky, crimson, and
  /// magenta ARGB accent (`0xFFRRGGBB`).
  int get accentArgb => switch (this) {
    ProducerSpecialty.trap808 => 0xFFF59E0B,
    ProducerSpecialty.boomBap => 0xFFFB923C,
    ProducerSpecialty.gFunkWest => 0xFF10B981,
    ProducerSpecialty.choppedScrewed => 0xFFA855F7,
    ProducerSpecialty.soulSample => 0xFF38BDF8,
    ProducerSpecialty.drillDark => 0xFFEF4444,
    ProducerSpecialty.synthCrossover => 0xFFEC4899,
  };

  /// Hex color string matching [accentArgb].
  String get accentHex => switch (this) {
    ProducerSpecialty.trap808 => '#F59E0B',
    ProducerSpecialty.boomBap => '#FB923C',
    ProducerSpecialty.gFunkWest => '#10B981',
    ProducerSpecialty.choppedScrewed => '#A855F7',
    ProducerSpecialty.soulSample => '#38BDF8',
    ProducerSpecialty.drillDark => '#EF4444',
    ProducerSpecialty.synthCrossover => '#EC4899',
  };

  /// Parses a [ProducerSpecialty] from canonical wire values or enum names.
  static ProducerSpecialty fromWireValue(String? raw) {
    final normalized = (raw ?? '')
        .trim()
        .toLowerCase()
        .replaceAll('-', '_')
        .replaceAll(' ', '_');
    return switch (normalized) {
      'trap_808' ||
      'trap808' ||
      'trap' ||
      '808' => ProducerSpecialty.trap808,
      'boom_bap' ||
      'boombap' ||
      'east_coast' => ProducerSpecialty.boomBap,
      'g_funk_west' ||
      'gfunkwest' ||
      'g_funk' ||
      'gfunk' ||
      'west_coast' => ProducerSpecialty.gFunkWest,
      'chopped_screwed' ||
      'choppedscrewed' ||
      'chopped_and_screwed' ||
      'screwed' => ProducerSpecialty.choppedScrewed,
      'soul_sample' ||
      'soulsample' ||
      'soul' ||
      'sample' => ProducerSpecialty.soulSample,
      'drill_dark' ||
      'drilldark' ||
      'drill' ||
      'dark_trap' => ProducerSpecialty.drillDark,
      'synth_crossover' ||
      'synthcrossover' ||
      'synth' ||
      'crossover' => ProducerSpecialty.synthCrossover,
      _ => throw ArgumentError.value(
        raw,
        'raw',
        'Unknown ProducerSpecialty wire value',
      ),
    };
  }

  /// Lenient parser returning `null` for empty or unrecognized specialty values.
  static ProducerSpecialty? tryParse(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      return fromWireValue(raw);
    } on ArgumentError {
      return null;
    }
  }
}

/// Immutable representation of a ranked Hip-Hop producer in one of the Top 10
/// U.S. Hip-Hop Cities.
class HipHopProducer {
  HipHopProducer({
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
    required List<String> signatureTracks,
    required List<String> affiliations,
    required this.bioSummary,
    required this.imageUrl,
    required this.eraLabel,
    required List<String> relatedArtistMbids,
    this.isLegend = false,
  }) : signatureTracks = List<String>.unmodifiable(signatureTracks),
       affiliations = List<String>.unmodifiable(affiliations),
       relatedArtistMbids = List<String>.unmodifiable(relatedArtistMbids);

  /// Stable deterministic identifier (e.g., `prod-atl-01-metro-boomin`).
  final String id;

  /// Public producer / duo / crew name (e.g., `Metro Boomin`).
  final String name;

  /// Canonical snake_case city slug from the 10 Top Hip-Hop Cities.
  final String citySlug;

  /// Display city name (e.g., `Atlanta`).
  final String cityName;

  /// Two-letter U.S. state abbreviation (e.g., `GA`).
  final String stateCode;

  /// City ranking strictly in `1..20`.
  final int cityRank;

  /// Iconic neighborhood, studio corridor, or district.
  final String neighborhood;

  /// Geographic latitude in decimal degrees.
  final double latitude;

  /// Geographic longitude in decimal degrees.
  final double longitude;

  /// Primary production specialty driving badge color and filtering.
  final ProducerSpecialty specialty;

  /// Unmodifiable list of 2–4 iconic signature hits or instrumentals.
  final List<String> signatureTracks;

  /// Unmodifiable list of labels, studios, and production collectives.
  final List<String> affiliations;

  /// Concise factual biography (`>= 45` characters).
  final String bioSummary;

  /// Verified direct HTTPS portrait or release cover image URL.
  final String imageUrl;

  /// Active era label (e.g., `2010s–Present`).
  final String eraLabel;

  /// Linked MusicBrainz-style IDs from the curated HipHop Family Tree.
  final List<String> relatedArtistMbids;

  /// True for foundational architects and city-defining legends.
  final bool isLegend;

  /// Formatted `"Neighborhood • City, ST"` subtitle helper.
  String get locationSubtitle => '$neighborhood • $cityName, $stateCode';

  /// Formatted `"#<rank> <cityName>"` label helper.
  String get rankLabel => '#$cityRank $cityName';

  HipHopProducer copyWith({
    String? id,
    String? name,
    String? citySlug,
    String? cityName,
    String? stateCode,
    int? cityRank,
    String? neighborhood,
    double? latitude,
    double? longitude,
    ProducerSpecialty? specialty,
    List<String>? signatureTracks,
    List<String>? affiliations,
    String? bioSummary,
    String? imageUrl,
    String? eraLabel,
    List<String>? relatedArtistMbids,
    bool? isLegend,
  }) {
    return HipHopProducer(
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
      signatureTracks: signatureTracks ?? this.signatureTracks,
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
      'signatureTracks': signatureTracks,
      'affiliations': affiliations,
      'bioSummary': bioSummary,
      'imageUrl': imageUrl,
      'eraLabel': eraLabel,
      'relatedArtistMbids': relatedArtistMbids,
      'isLegend': isLegend,
    };
  }

  factory HipHopProducer.fromJson(Map<String, dynamic> json) {
    List<String> toStringList(Object? raw) {
      if (raw is! List) return const <String>[];
      return raw
          .map((Object? item) => item.toString())
          .toList(growable: false);
    }

    return HipHopProducer(
      id: json['id'] as String,
      name: json['name'] as String,
      citySlug: json['citySlug'] as String,
      cityName: json['cityName'] as String,
      stateCode: json['stateCode'] as String,
      cityRank: (json['cityRank'] as num).toInt(),
      neighborhood: json['neighborhood'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      specialty: ProducerSpecialty.fromWireValue(json['specialty'] as String?),
      signatureTracks: toStringList(json['signatureTracks']),
      affiliations: toStringList(json['affiliations']),
      bioSummary: json['bioSummary'] as String,
      imageUrl: json['imageUrl'] as String,
      eraLabel: json['eraLabel'] as String,
      relatedArtistMbids: toStringList(json['relatedArtistMbids']),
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
    if (other is! HipHopProducer) return false;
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
        _listEquals(signatureTracks, other.signatureTracks) &&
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
    Object.hashAll(signatureTracks),
    Object.hashAll(affiliations),
    bioSummary,
    imageUrl,
    eraLabel,
    Object.hashAll(relatedArtistMbids),
    isLegend,
  );

  @override
  String toString() =>
      'HipHopProducer(id: $id, name: $name, citySlug: $citySlug, '
      'cityRank: $cityRank, specialty: ${specialty.wireValue})';
}

/// Shareable payload for a viral city Top 20 Producers debate card.
typedef Top20ProducerDebateSharePayload = ({String url, String message});

/// Direct messenger and receipt URLs derived from a
/// [Top20ProducerDebateSharePayload].
typedef ProducerDebateMessengerLinks = ({
  String whatsappUrl,
  String telegramShareUrl,
  String smsUrl,
  String receiptUrl,
});

/// Builds a viral "Top 20 Producers Debate" share URL and message for any Top
/// 10 Hip-Hop city and producer.
Top20ProducerDebateSharePayload buildTop20ProducerDebateSharePayload({
  required String citySlug,
  required String cityName,
  required String producerName,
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
  final cleanProducer = producerName.trim().isEmpty
      ? 'Top 20 Producer'
      : producerName.trim();
  final cleanHood = (neighborhood ?? '').trim();

  final url = '$kTop20ProducerDebateBaseUrl/debate-producers-$safeSlug';
  final rankPrefix = cityRank != null && cityRank > 0 ? '#$cityRank ' : '';
  final hoodSuffix = cleanHood.isNotEmpty ? ' ($cleanHood)' : '';
  final message =
      "🎹 $cleanCity's Top 20 Producers on HipHop Maps — "
      '$rankPrefix$cleanProducer$hoodSuffix. '
      'Who made the hardest beats? Vote & debate live:\n$url';

  return (url: url, message: message);
}

/// Builds 1-tap WhatsApp, Telegram, SMS, and live receipt URLs for a producer
/// debate share payload without requiring any platform-specific share plugin.
ProducerDebateMessengerLinks buildProducerDebateMessengerLinks(
  Top20ProducerDebateSharePayload payload,
) {
  final encodedMsg = Uri.encodeComponent(payload.message);
  final encodedUrl = Uri.encodeComponent(payload.url);
  return (
    whatsappUrl: 'https://wa.me/?text=$encodedMsg',
    telegramShareUrl: 'https://t.me/share/url?url=$encodedUrl&text=$encodedMsg',
    smsUrl: 'sms:?&body=$encodedMsg',
    receiptUrl: payload.url,
  );
}
