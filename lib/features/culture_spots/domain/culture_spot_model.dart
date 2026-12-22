/// Pure-Dart domain models for the 10-City Hip-Hop Culture Ecosystem Layer.
///
/// Contains zero UI framework or cloud database SDK imports so models,
/// repositories, and serializers remain completely portable across mobile,
/// web, headless tests, and external distribution adapters.
library;

/// Canonical category for a Hip-Hop Culture Ecosystem location.
enum CultureSpotCategory {
  studio,
  label,
  mediaRadioPodcast,
  venueClub,
  streetwear;

  /// Full human-readable category title (also exposed via `.label` extension).
  String get displayLabel => switch (this) {
    CultureSpotCategory.studio => 'Recording Studio',
    CultureSpotCategory.label => 'Record Label',
    CultureSpotCategory.mediaRadioPodcast => 'Media, Radio & Podcast',
    CultureSpotCategory.venueClub => 'Venue & Club',
    CultureSpotCategory.streetwear => 'Streetwear & Culture',
  };

  /// Compact pill/chip label for map filters and badges.
  String get shortLabel => switch (this) {
    CultureSpotCategory.studio => 'Studio',
    CultureSpotCategory.label => 'Label',
    CultureSpotCategory.mediaRadioPodcast => 'Media / Radio',
    CultureSpotCategory.venueClub => 'Venue / Club',
    CultureSpotCategory.streetwear => 'Streetwear',
  };

  /// Canonical wire/JSON identifier.
  String get wireValue => switch (this) {
    CultureSpotCategory.studio => 'studio',
    CultureSpotCategory.label => 'label',
    CultureSpotCategory.mediaRadioPodcast => 'media_radio_podcast',
    CultureSpotCategory.venueClub => 'venue_club',
    CultureSpotCategory.streetwear => 'streetwear',
  };

  /// Non-crimson vibrant Hip-Hop accent color hex string.
  String get accentHex => switch (this) {
    CultureSpotCategory.studio => '#38BDF8',
    CultureSpotCategory.label => '#F59E0B',
    CultureSpotCategory.mediaRadioPodcast => '#A855F7',
    CultureSpotCategory.venueClub => '#EC4899',
    CultureSpotCategory.streetwear => '#10B981',
  };

  /// ARGB 32-bit integer value matching [accentHex] (`0xFFRRGGBB`).
  int get accentArgb => switch (this) {
    CultureSpotCategory.studio => 0xFF38BDF8,
    CultureSpotCategory.label => 0xFFF59E0B,
    CultureSpotCategory.mediaRadioPodcast => 0xFFA855F7,
    CultureSpotCategory.venueClub => 0xFFEC4899,
    CultureSpotCategory.streetwear => 0xFF10B981,
  };

  /// Parses a [CultureSpotCategory] from wire/JSON or enum name strings.
  static CultureSpotCategory fromWireValue(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    return switch (normalized) {
      'studio' || 'studios' || 'recording_studio' => CultureSpotCategory.studio,
      'label' || 'labels' || 'record_label' => CultureSpotCategory.label,
      'media_radio_podcast' ||
      'mediaradiopodcast' ||
      'media' ||
      'radio' ||
      'podcast' =>
        CultureSpotCategory.mediaRadioPodcast,
      'venue_club' ||
      'venueclub' ||
      'venue' ||
      'club' =>
        CultureSpotCategory.venueClub,
      'streetwear' || 'fashion' || 'sneakers' => CultureSpotCategory.streetwear,
      _ => throw ArgumentError.value(
        raw,
        'raw',
        'Unknown CultureSpotCategory wire value',
      ),
    };
  }

  /// Lenient parser returning `null` for unknown or empty category strings.
  static CultureSpotCategory? tryParse(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      return fromWireValue(raw);
    } on ArgumentError {
      return null;
    }
  }
}

/// Exposes `.label` on [CultureSpotCategory] instances without colliding with
/// the static enum constant [CultureSpotCategory.label].
extension CultureSpotCategoryLabelX on CultureSpotCategory {
  /// Full human-readable category title.
  String get label => displayLabel;
}

/// Immutable representation of a verified real-world Hip-Hop Culture Spot
/// (recording studio, record label HQ, radio/podcast hub, venue/club, or
/// streetwear landmark) in one of the Top 10 U.S. Hip-Hop Cities.
class CultureSpot {
  CultureSpot({
    required this.id,
    required this.name,
    required this.category,
    required this.citySlug,
    required this.cityName,
    required this.stateCode,
    required this.neighborhood,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.description,
    required List<String> notableArtists,
    this.websiteUrl,
    this.imageUrl,
    this.foundedYear,
    this.isIconic = true,
  }) : notableArtists = List<String>.unmodifiable(notableArtists);

  /// Stable deterministic identifier (e.g. `spot-atl-patchwerk`).
  final String id;

  /// Public display name of the studio, label, station, venue, or shop.
  final String name;

  /// Ecosystem category determining accent color and icon badge.
  final CultureSpotCategory category;

  /// Canonical snake_case city slug (e.g. `atlanta`, `new_york`, `los_angeles`).
  final String citySlug;

  /// Human-readable city name (e.g. `Atlanta`, `New York`, `Los Angeles`).
  final String cityName;

  /// Two-letter U.S. state abbreviation (e.g. `GA`, `NY`, `CA`).
  final String stateCode;

  /// Neighborhood, borough, or cultural district (e.g. `West Midtown`, `Harlem`).
  final String neighborhood;

  /// Verified public street address or landmark corridor.
  final String address;

  /// Geographic latitude in decimal degrees.
  final double latitude;

  /// Geographic longitude in decimal degrees.
  final double longitude;

  /// Concise factual summary of the spot's role in Hip-Hop history and culture.
  final String description;

  /// Unmodifiable list of notable artists, producers, or hosts tied to the spot.
  final List<String> notableArtists;

  /// Optional official website or public archive URL.
  final String? websiteUrl;

  /// Optional open-licensed Wikimedia Commons or official landmark photo URL.
  final String? imageUrl;

  /// Optional year the studio, label, station, venue, or shop was founded.
  final int? foundedYear;

  /// Whether this spot is a flagship cultural landmark for city highlights.
  final bool isIconic;

  /// Formatted `"Neighborhood • City, ST"` subtitle helper.
  String get locationSubtitle => '$neighborhood • $cityName, $stateCode';

  CultureSpot copyWith({
    String? id,
    String? name,
    CultureSpotCategory? category,
    String? citySlug,
    String? cityName,
    String? stateCode,
    String? neighborhood,
    String? address,
    double? latitude,
    double? longitude,
    String? description,
    List<String>? notableArtists,
    String? websiteUrl,
    bool clearWebsiteUrl = false,
    String? imageUrl,
    bool clearImageUrl = false,
    int? foundedYear,
    bool clearFoundedYear = false,
    bool? isIconic,
  }) {
    return CultureSpot(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      citySlug: citySlug ?? this.citySlug,
      cityName: cityName ?? this.cityName,
      stateCode: stateCode ?? this.stateCode,
      neighborhood: neighborhood ?? this.neighborhood,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      description: description ?? this.description,
      notableArtists: notableArtists ?? this.notableArtists,
      websiteUrl: clearWebsiteUrl ? null : (websiteUrl ?? this.websiteUrl),
      imageUrl: clearImageUrl ? null : (imageUrl ?? this.imageUrl),
      foundedYear: clearFoundedYear ? null : (foundedYear ?? this.foundedYear),
      isIconic: isIconic ?? this.isIconic,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'category': category.wireValue,
      'citySlug': citySlug,
      'cityName': cityName,
      'stateCode': stateCode,
      'neighborhood': neighborhood,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'description': description,
      'notableArtists': notableArtists,
      'websiteUrl': websiteUrl,
      'imageUrl': imageUrl,
      'foundedYear': foundedYear,
      'isIconic': isIconic,
    };
  }

  factory CultureSpot.fromJson(Map<String, dynamic> json) {
    final rawArtists = json['notableArtists'];
    final artists = rawArtists is List
        ? rawArtists.map((Object? e) => e.toString()).toList(growable: false)
        : const <String>[];

    return CultureSpot(
      id: json['id'] as String,
      name: json['name'] as String,
      category: CultureSpotCategory.fromWireValue(json['category'] as String?),
      citySlug: json['citySlug'] as String,
      cityName: json['cityName'] as String,
      stateCode: json['stateCode'] as String,
      neighborhood: json['neighborhood'] as String,
      address: json['address'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      description: json['description'] as String,
      notableArtists: artists,
      websiteUrl: json['websiteUrl'] as String?,
      imageUrl: json['imageUrl'] as String?,
      foundedYear: (json['foundedYear'] as num?)?.toInt(),
      isIconic: json['isIconic'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CultureSpot) return false;
    if (notableArtists.length != other.notableArtists.length) return false;
    for (var i = 0; i < notableArtists.length; i++) {
      if (notableArtists[i] != other.notableArtists[i]) return false;
    }
    return id == other.id &&
        name == other.name &&
        category == other.category &&
        citySlug == other.citySlug &&
        cityName == other.cityName &&
        stateCode == other.stateCode &&
        neighborhood == other.neighborhood &&
        address == other.address &&
        latitude == other.latitude &&
        longitude == other.longitude &&
        description == other.description &&
        websiteUrl == other.websiteUrl &&
        imageUrl == other.imageUrl &&
        foundedYear == other.foundedYear &&
        isIconic == other.isIconic;
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    category,
    citySlug,
    cityName,
    stateCode,
    neighborhood,
    address,
    latitude,
    longitude,
    description,
    Object.hashAll(notableArtists),
    websiteUrl,
    imageUrl,
    foundedYear,
    isIconic,
  );

  @override
  String toString() =>
      'CultureSpot(id: $id, name: $name, category: ${category.wireValue}, '
      'citySlug: $citySlug)';
}
