/// Pure-Dart domain models for Culture Spot B2B sponsorships and viral
/// Top 20 Rapper debate sharing.
///
/// Kept completely framework-agnostic and database-agnostic so models,
/// validators, serializers, and share-link builders remain portable across
/// mobile, web, headless tests, and external distribution adapters.
library;

/// Base AppDistro receipt URL for HipHop Maps viral Top 20 Debate cards.
const String kTop20DebateBaseUrl =
    'https://crimemaps-515702.web.app/d/hiphop-maps';

/// B2B local business sponsorship tiers for Hip-Hop Culture Spots.
enum SponsorshipTier {
  featuredPin99,
  cityTakeover249,
  top10Sponsor499;

  /// Canonical wire/JSON identifier validated by backend security rules.
  String get wireValue => switch (this) {
    SponsorshipTier.featuredPin99 => 'featured_pin_99',
    SponsorshipTier.cityTakeover249 => 'city_takeover_249',
    SponsorshipTier.top10Sponsor499 => 'top10_sponsor_499',
  };

  /// Human-readable B2B package title.
  String get label => switch (this) {
    SponsorshipTier.featuredPin99 => 'Featured Glowing Pin',
    SponsorshipTier.cityTakeover249 => 'City Takeover Banner',
    SponsorshipTier.top10Sponsor499 => 'Top 10 Cities Sponsor',
  };

  /// Monthly pricing label for B2B sponsorship inquiry cards.
  String get priceMonthlyLabel => switch (this) {
    SponsorshipTier.featuredPin99 => r'$99/mo',
    SponsorshipTier.cityTakeover249 => r'$249/mo',
    SponsorshipTier.top10Sponsor499 => r'$499/mo',
  };

  /// Monthly rate in USD for reporting and sorting.
  int get monthlyPriceUsd => switch (this) {
    SponsorshipTier.featuredPin99 => 99,
    SponsorshipTier.cityTakeover249 => 249,
    SponsorshipTier.top10Sponsor499 => 499,
  };

  /// Clear B2B advertising value proposition shown in the lead funnel.
  String get tagline => switch (this) {
    SponsorshipTier.featuredPin99 =>
      'Glowing verified map pin + priority booking & promo link on your Culture Spot card',
    SponsorshipTier.cityTakeover249 =>
      'Featured glowing pin + city header takeover banner across your local Hip-Hop map',
    SponsorshipTier.top10Sponsor499 =>
      'Nationwide 10-city showcase spotlight across Atlanta, NYC, LA, Chicago, Detroit & more',
  };

  /// Parses a [SponsorshipTier] from canonical wire values or enum names.
  static SponsorshipTier fromWireValue(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    return switch (normalized) {
      'featured_pin_99' || 'featuredpin99' => SponsorshipTier.featuredPin99,
      'city_takeover_249' || 'citytakeover249' => SponsorshipTier.cityTakeover249,
      'top10_sponsor_499' || 'top10sponsor499' => SponsorshipTier.top10Sponsor499,
      _ => throw ArgumentError.value(
        raw,
        'raw',
        'Unknown SponsorshipTier wire value',
      ),
    };
  }

  /// Lenient parser returning `null` for unrecognized or empty tier strings.
  static SponsorshipTier? tryParse(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      return fromWireValue(raw);
    } on ArgumentError {
      return null;
    }
  }
}

/// Immutable B2B sponsorship inquiry lead submitted by a Culture Spot owner,
/// venue manager, studio operator, label, or brand partner.
class SpotSponsorshipLead {
  const SpotSponsorshipLead({
    required this.id,
    required this.spotId,
    required this.spotName,
    required this.spotCategory,
    required this.citySlug,
    required this.cityName,
    required this.businessName,
    required this.contactName,
    required this.contactEmail,
    this.contactPhone = '',
    required this.tier,
    this.promoNote = '',
    this.status = defaultStatus,
    required this.createdAtIso,
  });

  /// Canonical initial workflow status enforced by backend rules.
  static const String defaultStatus = 'new';

  static final RegExp _emailPattern = RegExp(
    r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$',
  );
  static final RegExp _allowedPhoneCharsPattern = RegExp(r'^[0-9+\-().\s]+$');
  static final RegExp _nonDigitPattern = RegExp(r'\D');

  final String id;
  final String spotId;
  final String spotName;
  final String spotCategory;
  final String citySlug;
  final String cityName;
  final String businessName;
  final String contactName;
  final String contactEmail;
  final String contactPhone;
  final SponsorshipTier tier;
  final String promoNote;
  final String status;
  final String createdAtIso;

  /// Validates all required B2B lead fields. Returns `null` when valid, or a
  /// human-readable error message suitable for form feedback.
  String? validate() {
    if (spotId.trim().isEmpty) {
      return 'Culture Spot identifier is required.';
    }
    if (spotName.trim().isEmpty) {
      return 'Culture Spot name is required.';
    }
    if (citySlug.trim().isEmpty) {
      return 'City is required.';
    }
    final trimmedBusiness = businessName.trim();
    if (trimmedBusiness.isEmpty) {
      return 'Please enter your business, venue, or brand name.';
    }
    if (trimmedBusiness.length < 2) {
      return 'Business name must be at least 2 characters.';
    }
    if (contactName.trim().isEmpty) {
      return 'Please enter your name.';
    }
    final trimmedEmail = contactEmail.trim();
    if (trimmedEmail.isEmpty) {
      return 'Please enter your business email address.';
    }
    if (!_emailPattern.hasMatch(trimmedEmail)) {
      return 'Please enter a valid business email address.';
    }
    final trimmedPhone = contactPhone.trim();
    if (trimmedPhone.isNotEmpty) {
      if (!_allowedPhoneCharsPattern.hasMatch(trimmedPhone)) {
        return 'Phone number may only contain digits and standard separators.';
      }
      final digits = trimmedPhone.replaceAll(_nonDigitPattern, '');
      if (digits.length < 10 || digits.length > 15) {
        return 'Phone number must include 10 to 15 digits.';
      }
    }
    return null;
  }

  SpotSponsorshipLead copyWith({
    String? id,
    String? spotId,
    String? spotName,
    String? spotCategory,
    String? citySlug,
    String? cityName,
    String? businessName,
    String? contactName,
    String? contactEmail,
    String? contactPhone,
    SponsorshipTier? tier,
    String? promoNote,
    String? status,
    String? createdAtIso,
  }) {
    return SpotSponsorshipLead(
      id: id ?? this.id,
      spotId: spotId ?? this.spotId,
      spotName: spotName ?? this.spotName,
      spotCategory: spotCategory ?? this.spotCategory,
      citySlug: citySlug ?? this.citySlug,
      cityName: cityName ?? this.cityName,
      businessName: businessName ?? this.businessName,
      contactName: contactName ?? this.contactName,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      tier: tier ?? this.tier,
      promoNote: promoNote ?? this.promoNote,
      status: status ?? this.status,
      createdAtIso: createdAtIso ?? this.createdAtIso,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'spotId': spotId,
      'spotName': spotName,
      'spotCategory': spotCategory,
      'citySlug': citySlug,
      'cityName': cityName,
      'businessName': businessName,
      'contactName': contactName,
      'contactEmail': contactEmail,
      'contactPhone': contactPhone,
      'tier': tier.wireValue,
      'promoNote': promoNote,
      'status': status,
      'createdAtIso': createdAtIso,
    };
  }

  factory SpotSponsorshipLead.fromJson(Map<String, dynamic> json) {
    return SpotSponsorshipLead(
      id: (json['id'] as String?) ?? '',
      spotId: (json['spotId'] as String?) ?? '',
      spotName: (json['spotName'] as String?) ?? '',
      spotCategory: (json['spotCategory'] as String?) ?? '',
      citySlug: (json['citySlug'] as String?) ?? '',
      cityName: (json['cityName'] as String?) ?? '',
      businessName: (json['businessName'] as String?) ?? '',
      contactName: (json['contactName'] as String?) ?? '',
      contactEmail: (json['contactEmail'] as String?) ?? '',
      contactPhone: (json['contactPhone'] as String?) ?? '',
      tier: SponsorshipTier.fromWireValue(json['tier'] as String?),
      promoNote: (json['promoNote'] as String?) ?? '',
      status: (json['status'] as String?) ?? defaultStatus,
      createdAtIso: (json['createdAtIso'] as String?) ?? '',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SpotSponsorshipLead &&
        other.id == id &&
        other.spotId == spotId &&
        other.spotName == spotName &&
        other.spotCategory == spotCategory &&
        other.citySlug == citySlug &&
        other.cityName == cityName &&
        other.businessName == businessName &&
        other.contactName == contactName &&
        other.contactEmail == contactEmail &&
        other.contactPhone == contactPhone &&
        other.tier == tier &&
        other.promoNote == promoNote &&
        other.status == status &&
        other.createdAtIso == createdAtIso;
  }

  @override
  int get hashCode => Object.hash(
    id,
    spotId,
    spotName,
    spotCategory,
    citySlug,
    cityName,
    businessName,
    contactName,
    contactEmail,
    contactPhone,
    tier,
    promoNote,
    status,
    createdAtIso,
  );

  @override
  String toString() =>
      'SpotSponsorshipLead(id: $id, spotId: $spotId, citySlug: $citySlug, '
      'businessName: $businessName, tier: ${tier.wireValue}, status: $status)';
}

/// Shareable payload for a viral city Top 20 Rappers debate card.
typedef Top20DebateSharePayload = ({String url, String message});

/// Direct messenger & web launch URIs derived from a [Top20DebateSharePayload].
typedef DebateMessengerLinks = ({
  Uri smsUri,
  Uri whatsappUri,
  Uri telegramUri,
  Uri cardUri,
});

/// Builds a viral "Top 20 Debate" share URL and message for any Top 10
/// Hip-Hop city and rapper.
Top20DebateSharePayload buildTop20DebateSharePayload({
  required String citySlug,
  required String cityName,
  required String artistName,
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
  final cleanArtist = artistName.trim().isEmpty
      ? 'Top 20 Legend'
      : artistName.trim();
  final cleanHood = (neighborhood ?? '').trim();

  final url = '$kTop20DebateBaseUrl/debate-$safeSlug';
  final rankPrefix = cityRank != null && cityRank > 0 ? '#$cityRank ' : '';
  final hoodSuffix = cleanHood.isNotEmpty ? ' ($cleanHood)' : '';
  final message =
      "🔥 $cleanCity's Top 20 Rappers on HipHop Maps — "
      '$rankPrefix$cleanArtist$hoodSuffix. '
      'Agree or who did we miss? Vote & debate live:\n$url';

  return (url: url, message: message);
}

/// Builds 1-tap SMS, WhatsApp, Telegram, and live card URIs for a debate share
/// payload without requiring any platform-specific share plugin.
DebateMessengerLinks buildDebateMessengerLinks(
  Top20DebateSharePayload payload,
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
