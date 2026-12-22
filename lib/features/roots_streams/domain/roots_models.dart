/// Pure-Dart domain models and provider contract for Roots & Streams.
///
/// Pure Dart with zero Flutter UI or Firestore/Firebase SDK imports so
/// domain logic, catalogs, ETL serializers, and future enterprise adapters
/// (e.g., TiVo / Xperi) remain completely portable and testable.
library;

/// Canonical edge types connecting artists in the Roots & Streams graph.
///
/// For directed lineage types ([influencedBy], [studentOf], [sampled],
/// [covered], [memberOf], [producedFor]):
/// - `srcMbid` is ALWAYS the newer / child / derivative artist.
/// - `dstMbid` is ALWAYS the older / mentor / source artist.
///
/// For symmetric types ([similarTo], [collaboratedWith]):
/// - `srcMbid` and `dstMbid` are lexicographically canonicalized
///   (`srcMbid.compareTo(dstMbid) < 0`).
enum RootsEdgeType {
  influencedBy,
  studentOf,
  sampled,
  covered,
  similarTo,
  memberOf,
  collaboratedWith,
  producedFor;

  /// Canonical wire/Firestore uppercase identifier.
  String get wireValue => switch (this) {
    RootsEdgeType.influencedBy => 'INFLUENCED_BY',
    RootsEdgeType.studentOf => 'STUDENT_OF',
    RootsEdgeType.sampled => 'SAMPLED',
    RootsEdgeType.covered => 'COVERED',
    RootsEdgeType.similarTo => 'SIMILAR_TO',
    RootsEdgeType.memberOf => 'MEMBER_OF',
    RootsEdgeType.collaboratedWith => 'COLLABORATED_WITH',
    RootsEdgeType.producedFor => 'PRODUCED_FOR',
  };

  /// Human-readable UI label for edge badges and evidence sheets.
  String get label => switch (this) {
    RootsEdgeType.influencedBy => 'Influenced By',
    RootsEdgeType.studentOf => 'Mentor',
    RootsEdgeType.sampled => 'Sampled',
    RootsEdgeType.covered => 'Covered',
    RootsEdgeType.similarTo => 'Similar · algorithmic',
    RootsEdgeType.memberOf => 'Member Of',
    RootsEdgeType.collaboratedWith => 'Peer',
    RootsEdgeType.producedFor => 'Produced For',
  };

  /// True for directed ancestor -> descendant lineage relationships.
  bool get isDirected => !isSymmetric;

  /// True for symmetric peer / similarity relationships.
  bool get isSymmetric =>
      this == RootsEdgeType.similarTo ||
      this == RootsEdgeType.collaboratedWith;

  /// Default visibility in the ego-graph UI (keeps graph uncluttered).
  bool get isDefaultVisible => switch (this) {
    RootsEdgeType.studentOf ||
    RootsEdgeType.influencedBy ||
    RootsEdgeType.sampled ||
    RootsEdgeType.covered ||
    RootsEdgeType.collaboratedWith => true,
    RootsEdgeType.memberOf ||
    RootsEdgeType.producedFor ||
    RootsEdgeType.similarTo => false,
  };

  /// Parses wire strings (`INFLUENCED_BY`, `influencedBy`, etc.) safely.
  static RootsEdgeType fromWire(String? raw) {
    final normalized = (raw ?? '')
        .trim()
        .toUpperCase()
        .replaceAll('-', '_')
        .replaceAll(' ', '_');
    return switch (normalized) {
      'INFLUENCED_BY' || 'INFLUENCEDBY' => RootsEdgeType.influencedBy,
      'STUDENT_OF' || 'STUDENTOF' => RootsEdgeType.studentOf,
      'SAMPLED' => RootsEdgeType.sampled,
      'COVERED' => RootsEdgeType.covered,
      'SIMILAR_TO' || 'SIMILARTO' => RootsEdgeType.similarTo,
      'MEMBER_OF' || 'MEMBEROF' => RootsEdgeType.memberOf,
      'COLLABORATED_WITH' ||
      'COLLABORATEDWITH' => RootsEdgeType.collaboratedWith,
      'PRODUCED_FOR' || 'PRODUCEDFOR' => RootsEdgeType.producedFor,
      _ => RootsEdgeType.influencedBy,
    };
  }
}

/// Official 30-second audio preview metadata streamed directly from provider CDN.
///
/// Audio bytes are NEVER proxied, transcoded, or persisted on Crime Maps servers.
class PreviewTrack {
  const PreviewTrack({
    required this.id,
    required this.title,
    required this.artistName,
    this.albumTitle,
    this.releaseYear,
    this.previewUrl,
    required this.storeUrl,
    this.artworkUrl,
    this.provider = 'itunes',
    required this.providerTrackId,
    this.isrc,
    this.expiresAt,
  });

  final String id;
  final String title;
  final String artistName;
  final String? albumTitle;
  final int? releaseYear;
  final String? previewUrl;
  final String storeUrl;
  final String? artworkUrl;
  final String provider;
  final String providerTrackId;
  final String? isrc;
  final DateTime? expiresAt;

  /// True when a direct CDN preview URL is present and not expired.
  bool get hasPlayablePreview {
    final url = previewUrl?.trim() ?? '';
    if (url.isEmpty) return false;
    final exp = expiresAt;
    if (exp != null && !DateTime.now().toUtc().isBefore(exp.toUtc())) {
      return false;
    }
    return true;
  }

  /// Mandatory UI attribution pill label matching provider terms.
  String get attributionLabel => switch (provider.toLowerCase()) {
    'deezer' => 'Preview · Deezer',
    'indie_track' => 'Indie Stream',
    _ => 'Preview · Apple Music',
  };

  PreviewTrack copyWith({
    String? id,
    String? title,
    String? artistName,
    String? albumTitle,
    bool clearAlbumTitle = false,
    int? releaseYear,
    bool clearReleaseYear = false,
    String? previewUrl,
    bool clearPreviewUrl = false,
    String? storeUrl,
    String? artworkUrl,
    bool clearArtworkUrl = false,
    String? provider,
    String? providerTrackId,
    String? isrc,
    bool clearIsrc = false,
    DateTime? expiresAt,
    bool clearExpiresAt = false,
  }) {
    return PreviewTrack(
      id: id ?? this.id,
      title: title ?? this.title,
      artistName: artistName ?? this.artistName,
      albumTitle: clearAlbumTitle ? null : (albumTitle ?? this.albumTitle),
      releaseYear: clearReleaseYear ? null : (releaseYear ?? this.releaseYear),
      previewUrl: clearPreviewUrl ? null : (previewUrl ?? this.previewUrl),
      storeUrl: storeUrl ?? this.storeUrl,
      artworkUrl: clearArtworkUrl ? null : (artworkUrl ?? this.artworkUrl),
      provider: provider ?? this.provider,
      providerTrackId: providerTrackId ?? this.providerTrackId,
      isrc: clearIsrc ? null : (isrc ?? this.isrc),
      expiresAt: clearExpiresAt ? null : (expiresAt ?? this.expiresAt),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'title': title,
    'artistName': artistName,
    if (albumTitle != null) 'albumTitle': albumTitle,
    if (releaseYear != null) 'releaseYear': releaseYear,
    if (previewUrl != null) 'previewUrl': previewUrl,
    'storeUrl': storeUrl,
    if (artworkUrl != null) 'artworkUrl': artworkUrl,
    'provider': provider,
    'providerTrackId': providerTrackId,
    if (isrc != null) 'isrc': isrc,
    if (expiresAt != null) 'expiresAt': expiresAt!.toUtc().toIso8601String(),
  };

  factory PreviewTrack.fromJson(Map<String, dynamic> json) {
    return PreviewTrack(
      id: _asString(json['id']),
      title: _asString(json['title']),
      artistName: _asString(json['artistName']),
      albumTitle: _asNullableString(json['albumTitle']),
      releaseYear: _asNullableInt(json['releaseYear']),
      previewUrl: _asNullableString(json['previewUrl']),
      storeUrl: _asString(json['storeUrl']),
      artworkUrl: _asNullableString(json['artworkUrl']),
      provider: _asNullableString(json['provider']) ?? 'itunes',
      providerTrackId: _asString(json['providerTrackId']),
      isrc: _asNullableString(json['isrc']),
      expiresAt: _asNullableDateTime(json['expiresAt']),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PreviewTrack &&
        other.id == id &&
        other.title == title &&
        other.artistName == artistName &&
        other.albumTitle == albumTitle &&
        other.releaseYear == releaseYear &&
        other.previewUrl == previewUrl &&
        other.storeUrl == storeUrl &&
        other.artworkUrl == artworkUrl &&
        other.provider == provider &&
        other.providerTrackId == providerTrackId &&
        other.isrc == isrc &&
        other.expiresAt == expiresAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    artistName,
    albumTitle,
    releaseYear,
    previewUrl,
    storeUrl,
    artworkUrl,
    provider,
    providerTrackId,
    isrc,
    expiresAt,
  );
}

/// Documentary citation backing an influence, sample, or mentorship edge.
class RootsCitation {
  const RootsCitation({
    required this.source,
    this.quote,
    required this.url,
    this.verifiedByHuman = false,
  });

  final String source;
  final String? quote;
  final String url;
  final bool verifiedByHuman;

  RootsCitation copyWith({
    String? source,
    String? quote,
    bool clearQuote = false,
    String? url,
    bool? verifiedByHuman,
  }) {
    return RootsCitation(
      source: source ?? this.source,
      quote: clearQuote ? null : (quote ?? this.quote),
      url: url ?? this.url,
      verifiedByHuman: verifiedByHuman ?? this.verifiedByHuman,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'source': source,
    if (quote != null) 'quote': quote,
    'url': url,
    'verifiedByHuman': verifiedByHuman,
  };

  factory RootsCitation.fromJson(Map<String, dynamic> json) {
    return RootsCitation(
      source: _asString(json['source']),
      quote: _asNullableString(json['quote']),
      url: _asString(json['url']),
      verifiedByHuman: _asBool(json['verifiedByHuman']),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RootsCitation &&
        other.source == source &&
        other.quote == quote &&
        other.url == url &&
        other.verifiedByHuman == verifiedByHuman;
  }

  @override
  int get hashCode => Object.hash(source, quote, url, verifiedByHuman);
}

/// Lazy provenance ledger loaded when a user taps/hovers an edge badge.
class RootsEdgeEvidence {
  const RootsEdgeEvidence({
    required this.edgeId,
    required this.srcMbid,
    required this.dstMbid,
    required this.type,
    this.workTitle,
    this.citations = const <RootsCitation>[],
    this.srcIsrc,
    this.dstIsrc,
    this.sampleOffsetSec,
  });

  final String edgeId;
  final String srcMbid;
  final String dstMbid;
  final RootsEdgeType type;
  final String? workTitle;
  final List<RootsCitation> citations;
  final String? srcIsrc;
  final String? dstIsrc;
  final int? sampleOffsetSec;

  RootsEdgeEvidence copyWith({
    String? edgeId,
    String? srcMbid,
    String? dstMbid,
    RootsEdgeType? type,
    String? workTitle,
    bool clearWorkTitle = false,
    List<RootsCitation>? citations,
    String? srcIsrc,
    bool clearSrcIsrc = false,
    String? dstIsrc,
    bool clearDstIsrc = false,
    int? sampleOffsetSec,
    bool clearSampleOffsetSec = false,
  }) {
    return RootsEdgeEvidence(
      edgeId: edgeId ?? this.edgeId,
      srcMbid: srcMbid ?? this.srcMbid,
      dstMbid: dstMbid ?? this.dstMbid,
      type: type ?? this.type,
      workTitle: clearWorkTitle ? null : (workTitle ?? this.workTitle),
      citations: citations ?? this.citations,
      srcIsrc: clearSrcIsrc ? null : (srcIsrc ?? this.srcIsrc),
      dstIsrc: clearDstIsrc ? null : (dstIsrc ?? this.dstIsrc),
      sampleOffsetSec: clearSampleOffsetSec
          ? null
          : (sampleOffsetSec ?? this.sampleOffsetSec),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'edgeId': edgeId,
    'srcMbid': srcMbid,
    'dstMbid': dstMbid,
    'type': type.wireValue,
    if (workTitle != null) 'workTitle': workTitle,
    'citations': citations.map((c) => c.toJson()).toList(growable: false),
    if (srcIsrc != null) 'srcIsrc': srcIsrc,
    if (dstIsrc != null) 'dstIsrc': dstIsrc,
    if (sampleOffsetSec != null) 'sampleOffsetSec': sampleOffsetSec,
  };

  factory RootsEdgeEvidence.fromJson(Map<String, dynamic> json) {
    final rawCitations = json['citations'];
    final citations = rawCitations is List
        ? rawCitations
              .whereType<Map<Object?, Object?>>()
              .map((m) => RootsCitation.fromJson(_stringKeyMap(m)))
              .toList(growable: false)
        : const <RootsCitation>[];
    return RootsEdgeEvidence(
      edgeId: _asString(json['edgeId']),
      srcMbid: _asString(json['srcMbid']),
      dstMbid: _asString(json['dstMbid']),
      type: RootsEdgeType.fromWire(_asNullableString(json['type'])),
      workTitle: _asNullableString(json['workTitle']),
      citations: citations,
      srcIsrc: _asNullableString(json['srcIsrc']),
      dstIsrc: _asNullableString(json['dstIsrc']),
      sampleOffsetSec: _asNullableInt(json['sampleOffsetSec']),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RootsEdgeEvidence &&
        other.edgeId == edgeId &&
        other.srcMbid == srcMbid &&
        other.dstMbid == dstMbid &&
        other.type == type &&
        other.workTitle == workTitle &&
        _listEquals(other.citations, citations) &&
        other.srcIsrc == srcIsrc &&
        other.dstIsrc == dstIsrc &&
        other.sampleOffsetSec == sampleOffsetSec;
  }

  @override
  int get hashCode => Object.hash(
    edgeId,
    srcMbid,
    dstMbid,
    type,
    workTitle,
    Object.hashAll(citations),
    srcIsrc,
    dstIsrc,
    sampleOffsetSec,
  );
}

/// Embedded 1-hop neighbor node inside a [RootsArtist] ego-graph bucket.
class EgoNeighbor {
  const EgoNeighbor({
    required this.mbid,
    required this.name,
    this.thumbUrl,
    this.activeStartYear,
    this.eraLabel,
    required this.edgeId,
    required this.type,
    this.confidence = 0.9,
    this.source = 'editorial',
    this.isAlgorithmic = false,
    this.evidenceCount = 1,
    this.workTitle,
    this.evidenceQuoteShort,
  });

  final String mbid;
  final String name;
  final String? thumbUrl;
  final int? activeStartYear;
  final String? eraLabel;
  final String edgeId;
  final RootsEdgeType type;
  final double confidence;
  final String source;
  final bool isAlgorithmic;
  final int evidenceCount;
  final String? workTitle;
  final String? evidenceQuoteShort;

  EgoNeighbor copyWith({
    String? mbid,
    String? name,
    String? thumbUrl,
    bool clearThumbUrl = false,
    int? activeStartYear,
    bool clearActiveStartYear = false,
    String? eraLabel,
    bool clearEraLabel = false,
    String? edgeId,
    RootsEdgeType? type,
    double? confidence,
    String? source,
    bool? isAlgorithmic,
    int? evidenceCount,
    String? workTitle,
    bool clearWorkTitle = false,
    String? evidenceQuoteShort,
    bool clearEvidenceQuoteShort = false,
  }) {
    return EgoNeighbor(
      mbid: mbid ?? this.mbid,
      name: name ?? this.name,
      thumbUrl: clearThumbUrl ? null : (thumbUrl ?? this.thumbUrl),
      activeStartYear: clearActiveStartYear
          ? null
          : (activeStartYear ?? this.activeStartYear),
      eraLabel: clearEraLabel ? null : (eraLabel ?? this.eraLabel),
      edgeId: edgeId ?? this.edgeId,
      type: type ?? this.type,
      confidence: confidence ?? this.confidence,
      source: source ?? this.source,
      isAlgorithmic: isAlgorithmic ?? this.isAlgorithmic,
      evidenceCount: evidenceCount ?? this.evidenceCount,
      workTitle: clearWorkTitle ? null : (workTitle ?? this.workTitle),
      evidenceQuoteShort: clearEvidenceQuoteShort
          ? null
          : (evidenceQuoteShort ?? this.evidenceQuoteShort),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'mbid': mbid,
    'name': name,
    if (thumbUrl != null) 'thumbUrl': thumbUrl,
    if (activeStartYear != null) 'activeStartYear': activeStartYear,
    if (eraLabel != null) 'eraLabel': eraLabel,
    'edgeId': edgeId,
    'type': type.wireValue,
    'confidence': confidence,
    'source': source,
    'isAlgorithmic': isAlgorithmic,
    'evidenceCount': evidenceCount,
    if (workTitle != null) 'workTitle': workTitle,
    if (evidenceQuoteShort != null) 'evidenceQuoteShort': evidenceQuoteShort,
  };

  factory EgoNeighbor.fromJson(Map<String, dynamic> json) {
    return EgoNeighbor(
      mbid: _asString(json['mbid']),
      name: _asString(json['name']),
      thumbUrl: _asNullableString(json['thumbUrl']),
      activeStartYear: _asNullableInt(json['activeStartYear']),
      eraLabel: _asNullableString(json['eraLabel']),
      edgeId: _asString(json['edgeId']),
      type: RootsEdgeType.fromWire(_asNullableString(json['type'])),
      confidence: _asDouble(json['confidence'], fallback: 0.9),
      source: _asNullableString(json['source']) ?? 'editorial',
      isAlgorithmic: _asBool(json['isAlgorithmic']),
      evidenceCount: _asInt(json['evidenceCount'], fallback: 1),
      workTitle: _asNullableString(json['workTitle']),
      evidenceQuoteShort: _asNullableString(json['evidenceQuoteShort']),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is EgoNeighbor &&
        other.mbid == mbid &&
        other.name == name &&
        other.thumbUrl == thumbUrl &&
        other.activeStartYear == activeStartYear &&
        other.eraLabel == eraLabel &&
        other.edgeId == edgeId &&
        other.type == type &&
        other.confidence == confidence &&
        other.source == source &&
        other.isAlgorithmic == isAlgorithmic &&
        other.evidenceCount == evidenceCount &&
        other.workTitle == workTitle &&
        other.evidenceQuoteShort == evidenceQuoteShort;
  }

  @override
  int get hashCode => Object.hash(
    mbid,
    name,
    thumbUrl,
    activeStartYear,
    eraLabel,
    edgeId,
    type,
    confidence,
    source,
    isAlgorithmic,
    evidenceCount,
    workTitle,
    evidenceQuoteShort,
  );
}

/// Complete pre-materialized 1-hop artist node (`roots_artists/{mbid}`).
class RootsArtist {
  const RootsArtist({
    required this.mbid,
    this.wikidataQid,
    required this.name,
    this.primaryGenres = const <String>[],
    required this.originCity,
    this.originCitySlug,
    this.originStateCode,
    required this.originLat,
    required this.originLng,
    this.activeStartYear,
    this.deathYear,
    required this.bioSummary,
    this.wikipediaUrl,
    this.imageUrl,
    this.imageLicense,
    this.imageCredit,
    this.memorialIds = const <String>[],
    this.itunesArtistId,
    this.isHipHopLegend = false,
    this.cityRank,
    this.neighborhood,
    this.mentors = const <EgoNeighbor>[],
    this.peers = const <EgoNeighbor>[],
    this.followers = const <EgoNeighbor>[],
    this.mentorTotal = 0,
    this.peerTotal = 0,
    this.followerTotal = 0,
    this.topTracks = const <PreviewTrack>[],
  });

  final String mbid;
  final String? wikidataQid;
  final String name;
  final List<String> primaryGenres;
  final String originCity;
  final String? originCitySlug;
  final String? originStateCode;
  final double originLat;
  final double originLng;
  final int? activeStartYear;
  final int? deathYear;
  final String bioSummary;
  final String? wikipediaUrl;
  final String? imageUrl;
  final String? imageLicense;
  final String? imageCredit;
  final List<String> memorialIds;
  final int? itunesArtistId;
  final bool isHipHopLegend;
  final int? cityRank;
  final String? neighborhood;
  final List<EgoNeighbor> mentors;
  final List<EgoNeighbor> peers;
  final List<EgoNeighbor> followers;
  final int mentorTotal;
  final int peerTotal;
  final int followerTotal;
  final List<PreviewTrack> topTracks;

  /// Display span such as `1992–present` or `1923–1939`.
  String get eraLabel {
    final start = activeStartYear;
    if (start == null) return 'Archive';
    if (deathYear != null) return '$start–$deathYear';
    return '$start–present';
  }

  /// True when this artist links deterministically to a Crime Maps memorial pin.
  bool get hasMemorial => memorialIds.isNotEmpty;

  /// Friendly city/state header such as `Atlanta, GA`.
  String get originDisplay {
    final st = originStateCode;
    if (st != null && st.isNotEmpty) return '$originCity, $st';
    return originCity;
  }

  RootsArtist copyWith({
    String? mbid,
    String? wikidataQid,
    bool clearWikidataQid = false,
    String? name,
    List<String>? primaryGenres,
    String? originCity,
    String? originCitySlug,
    bool clearOriginCitySlug = false,
    String? originStateCode,
    bool clearOriginStateCode = false,
    double? originLat,
    double? originLng,
    int? activeStartYear,
    bool clearActiveStartYear = false,
    int? deathYear,
    bool clearDeathYear = false,
    String? bioSummary,
    String? wikipediaUrl,
    bool clearWikipediaUrl = false,
    String? imageUrl,
    bool clearImageUrl = false,
    String? imageLicense,
    bool clearImageLicense = false,
    String? imageCredit,
    bool clearImageCredit = false,
    List<String>? memorialIds,
    int? itunesArtistId,
    bool clearItunesArtistId = false,
    bool? isHipHopLegend,
    int? cityRank,
    bool clearCityRank = false,
    String? neighborhood,
    bool clearNeighborhood = false,
    List<EgoNeighbor>? mentors,
    List<EgoNeighbor>? peers,
    List<EgoNeighbor>? followers,
    int? mentorTotal,
    int? peerTotal,
    int? followerTotal,
    List<PreviewTrack>? topTracks,
  }) {
    return RootsArtist(
      mbid: mbid ?? this.mbid,
      wikidataQid: clearWikidataQid ? null : (wikidataQid ?? this.wikidataQid),
      name: name ?? this.name,
      primaryGenres: primaryGenres ?? this.primaryGenres,
      originCity: originCity ?? this.originCity,
      originCitySlug: clearOriginCitySlug
          ? null
          : (originCitySlug ?? this.originCitySlug),
      originStateCode: clearOriginStateCode
          ? null
          : (originStateCode ?? this.originStateCode),
      originLat: originLat ?? this.originLat,
      originLng: originLng ?? this.originLng,
      activeStartYear: clearActiveStartYear
          ? null
          : (activeStartYear ?? this.activeStartYear),
      deathYear: clearDeathYear ? null : (deathYear ?? this.deathYear),
      bioSummary: bioSummary ?? this.bioSummary,
      wikipediaUrl: clearWikipediaUrl
          ? null
          : (wikipediaUrl ?? this.wikipediaUrl),
      imageUrl: clearImageUrl ? null : (imageUrl ?? this.imageUrl),
      imageLicense: clearImageLicense
          ? null
          : (imageLicense ?? this.imageLicense),
      imageCredit: clearImageCredit ? null : (imageCredit ?? this.imageCredit),
      memorialIds: memorialIds ?? this.memorialIds,
      itunesArtistId: clearItunesArtistId
          ? null
          : (itunesArtistId ?? this.itunesArtistId),
      isHipHopLegend: isHipHopLegend ?? this.isHipHopLegend,
      cityRank: clearCityRank ? null : (cityRank ?? this.cityRank),
      neighborhood: clearNeighborhood
          ? null
          : (neighborhood ?? this.neighborhood),
      mentors: mentors ?? this.mentors,
      peers: peers ?? this.peers,
      followers: followers ?? this.followers,
      mentorTotal: mentorTotal ?? this.mentorTotal,
      peerTotal: peerTotal ?? this.peerTotal,
      followerTotal: followerTotal ?? this.followerTotal,
      topTracks: topTracks ?? this.topTracks,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'mbid': mbid,
    if (wikidataQid != null) 'wikidataQid': wikidataQid,
    'name': name,
    'primaryGenres': primaryGenres,
    'originCity': originCity,
    if (originCitySlug != null) 'originCitySlug': originCitySlug,
    if (originStateCode != null) 'originStateCode': originStateCode,
    'originLat': originLat,
    'originLng': originLng,
    if (activeStartYear != null) 'activeStartYear': activeStartYear,
    if (deathYear != null) 'deathYear': deathYear,
    'bioSummary': bioSummary,
    if (wikipediaUrl != null) 'wikipediaUrl': wikipediaUrl,
    if (imageUrl != null) 'imageUrl': imageUrl,
    if (imageLicense != null) 'imageLicense': imageLicense,
    if (imageCredit != null) 'imageCredit': imageCredit,
    'memorialIds': memorialIds,
    if (itunesArtistId != null) 'itunesArtistId': itunesArtistId,
    'isHipHopLegend': isHipHopLegend,
    if (cityRank != null) 'cityRank': cityRank,
    if (neighborhood != null) 'neighborhood': neighborhood,
    'mentors': mentors.map((n) => n.toJson()).toList(growable: false),
    'peers': peers.map((n) => n.toJson()).toList(growable: false),
    'followers': followers.map((n) => n.toJson()).toList(growable: false),
    'mentorTotal': mentorTotal,
    'peerTotal': peerTotal,
    'followerTotal': followerTotal,
    'topTracks': topTracks.map((t) => t.toJson()).toList(growable: false),
  };

  /// Accepts both canonical domain keys (`originCitySlug`, `originLat`, ...)
  /// and Firestore Schema B aliases (`citySlug`, `stateCode`, `lat`, `lng`).
  factory RootsArtist.fromJson(Map<String, dynamic> json) {
    final mentors = _parseNeighborList(json['mentors']);
    final peers = _parseNeighborList(json['peers']);
    final followers = _parseNeighborList(json['followers']);
    final rawTracks = json['topTracks'];
    final topTracks = rawTracks is List
        ? rawTracks
              .whereType<Map<Object?, Object?>>()
              .map((m) => PreviewTrack.fromJson(_stringKeyMap(m)))
              .toList(growable: false)
        : const <PreviewTrack>[];

    return RootsArtist(
      mbid: _asString(json['mbid']),
      wikidataQid: _asNullableString(json['wikidataQid']),
      name: _asString(json['name']),
      primaryGenres: _parseStringList(json['primaryGenres']),
      originCity: _asString(json['originCity']),
      originCitySlug: _asNullableString(
        json['originCitySlug'] ?? json['citySlug'],
      ),
      originStateCode: _asNullableString(
        json['originStateCode'] ?? json['stateCode'],
      ),
      originLat: _asDouble(json['originLat'] ?? json['lat']),
      originLng: _asDouble(json['originLng'] ?? json['lng']),
      activeStartYear: _asNullableInt(json['activeStartYear']),
      deathYear: _asNullableInt(json['deathYear']),
      bioSummary: _asString(json['bioSummary']),
      wikipediaUrl: _asNullableString(json['wikipediaUrl']),
      imageUrl: _asNullableString(json['imageUrl'] ?? json['thumbUrl']),
      imageLicense: _asNullableString(json['imageLicense']),
      imageCredit: _asNullableString(json['imageCredit']),
      memorialIds: _parseStringList(json['memorialIds']),
      itunesArtistId: _asNullableInt(json['itunesArtistId']),
      isHipHopLegend: _asBool(json['isHipHopLegend']),
      cityRank: _asNullableInt(json['cityRank']),
      neighborhood: _asNullableString(json['neighborhood']),
      mentors: mentors,
      peers: peers,
      followers: followers,
      mentorTotal: _asInt(json['mentorTotal'], fallback: mentors.length),
      peerTotal: _asInt(json['peerTotal'], fallback: peers.length),
      followerTotal: _asInt(json['followerTotal'], fallback: followers.length),
      topTracks: topTracks,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RootsArtist &&
        other.mbid == mbid &&
        other.wikidataQid == wikidataQid &&
        other.name == name &&
        _listEquals(other.primaryGenres, primaryGenres) &&
        other.originCity == originCity &&
        other.originCitySlug == originCitySlug &&
        other.originStateCode == originStateCode &&
        other.originLat == originLat &&
        other.originLng == originLng &&
        other.activeStartYear == activeStartYear &&
        other.deathYear == deathYear &&
        other.bioSummary == bioSummary &&
        other.wikipediaUrl == wikipediaUrl &&
        other.imageUrl == imageUrl &&
        other.imageLicense == imageLicense &&
        other.imageCredit == imageCredit &&
        _listEquals(other.memorialIds, memorialIds) &&
        other.itunesArtistId == itunesArtistId &&
        other.isHipHopLegend == isHipHopLegend &&
        other.cityRank == cityRank &&
        other.neighborhood == neighborhood &&
        _listEquals(other.mentors, mentors) &&
        _listEquals(other.peers, peers) &&
        _listEquals(other.followers, followers) &&
        other.mentorTotal == mentorTotal &&
        other.peerTotal == peerTotal &&
        other.followerTotal == followerTotal &&
        _listEquals(other.topTracks, topTracks);
  }

  @override
  int get hashCode => Object.hash(
    mbid,
    wikidataQid,
    name,
    Object.hashAll(primaryGenres),
    originCity,
    originCitySlug,
    originStateCode,
    originLat,
    originLng,
    activeStartYear,
    deathYear,
    bioSummary,
    wikipediaUrl,
    imageUrl,
    imageLicense,
    imageCredit,
    Object.hashAll(memorialIds),
    itunesArtistId,
    isHipHopLegend,
    Object.hash(
      cityRank,
      neighborhood,
      Object.hashAll(mentors),
      Object.hashAll(peers),
      Object.hashAll(followers),
      mentorTotal,
      peerTotal,
      followerTotal,
      Object.hashAll(topTracks),
    ),
  );
}

/// Saved entry inside a user's Digital Wristband (`roots_bookmarks_box`).
class RootsBookmark {
  const RootsBookmark({
    required this.id,
    required this.type,
    this.mbid,
    required this.title,
    this.subtitle,
    this.imageUrl,
    this.previewUrl,
    this.storeUrl,
    required this.savedAt,
  });

  static const Set<String> validTypes = <String>{'artist', 'track', 'trail'};

  final String id;

  /// One of `'artist'`, `'track'`, or `'trail'`.
  final String type;
  final String? mbid;
  final String title;
  final String? subtitle;
  final String? imageUrl;
  final String? previewUrl;
  final String? storeUrl;
  final DateTime savedAt;

  bool get isArtist => type == 'artist';
  bool get isTrack => type == 'track';
  bool get isTrail => type == 'trail';

  RootsBookmark copyWith({
    String? id,
    String? type,
    String? mbid,
    bool clearMbid = false,
    String? title,
    String? subtitle,
    bool clearSubtitle = false,
    String? imageUrl,
    bool clearImageUrl = false,
    String? previewUrl,
    bool clearPreviewUrl = false,
    String? storeUrl,
    bool clearStoreUrl = false,
    DateTime? savedAt,
  }) {
    return RootsBookmark(
      id: id ?? this.id,
      type: type ?? this.type,
      mbid: clearMbid ? null : (mbid ?? this.mbid),
      title: title ?? this.title,
      subtitle: clearSubtitle ? null : (subtitle ?? this.subtitle),
      imageUrl: clearImageUrl ? null : (imageUrl ?? this.imageUrl),
      previewUrl: clearPreviewUrl ? null : (previewUrl ?? this.previewUrl),
      storeUrl: clearStoreUrl ? null : (storeUrl ?? this.storeUrl),
      savedAt: savedAt ?? this.savedAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'type': type,
    if (mbid != null) 'mbid': mbid,
    'title': title,
    if (subtitle != null) 'subtitle': subtitle,
    if (imageUrl != null) 'imageUrl': imageUrl,
    if (previewUrl != null) 'previewUrl': previewUrl,
    if (storeUrl != null) 'storeUrl': storeUrl,
    'savedAt': savedAt.toUtc().toIso8601String(),
  };

  factory RootsBookmark.fromJson(Map<String, dynamic> json) {
    final rawType = _asNullableString(json['type'] ?? json['itemType']) ?? 'artist';
    return RootsBookmark(
      id: _asString(json['id'].toString().isNotEmpty ? json['id'] : json['itemId']),
      type: validTypes.contains(rawType) ? rawType : 'artist',
      mbid: _asNullableString(json['mbid']),
      title: _asString(json['title']),
      subtitle: _asNullableString(json['subtitle']),
      imageUrl: _asNullableString(json['imageUrl'] ?? json['thumbUrl']),
      previewUrl: _asNullableString(json['previewUrl']),
      storeUrl: _asNullableString(json['storeUrl']),
      savedAt:
          _asNullableDateTime(json['savedAt'] ?? json['createdAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RootsBookmark &&
        other.id == id &&
        other.type == type &&
        other.mbid == mbid &&
        other.title == title &&
        other.subtitle == subtitle &&
        other.imageUrl == imageUrl &&
        other.previewUrl == previewUrl &&
        other.storeUrl == storeUrl &&
        other.savedAt == savedAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    mbid,
    title,
    subtitle,
    imageUrl,
    previewUrl,
    storeUrl,
    savedAt,
  );
}

/// Editorial cultural tour connecting cross-era artists into an audio trail.
class MuseumTrail {
  const MuseumTrail({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.eraSpan,
    required this.artistMbids,
    required this.accentHex,
  });

  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String eraSpan;
  final List<String> artistMbids;
  final String accentHex;

  MuseumTrail copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? description,
    String? eraSpan,
    List<String>? artistMbids,
    String? accentHex,
  }) {
    return MuseumTrail(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      description: description ?? this.description,
      eraSpan: eraSpan ?? this.eraSpan,
      artistMbids: artistMbids ?? this.artistMbids,
      accentHex: accentHex ?? this.accentHex,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'description': description,
    'eraSpan': eraSpan,
    'artistMbids': artistMbids,
    'accentHex': accentHex,
  };

  factory MuseumTrail.fromJson(Map<String, dynamic> json) {
    return MuseumTrail(
      id: _asString(json['id']),
      title: _asString(json['title']),
      subtitle: _asString(json['subtitle']),
      description: _asString(json['description']),
      eraSpan: _asString(json['eraSpan']),
      artistMbids: _parseStringList(json['artistMbids']),
      accentHex: _asNullableString(json['accentHex']) ?? '#38BDF8',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MuseumTrail &&
        other.id == id &&
        other.title == title &&
        other.subtitle == subtitle &&
        other.description == description &&
        other.eraSpan == eraSpan &&
        _listEquals(other.artistMbids, artistMbids) &&
        other.accentHex == accentHex;
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    subtitle,
    description,
    eraSpan,
    Object.hashAll(artistMbids),
    accentHex,
  );
}

/// One genre/region ancestry segment of a [SonicDnaProfile].
class SonicDnaSlice {
  const SonicDnaSlice({
    required this.label,
    required this.percent,
    required this.originRegion,
  });

  final String label;
  final int percent;
  final String originRegion;

  SonicDnaSlice copyWith({
    String? label,
    int? percent,
    String? originRegion,
  }) {
    return SonicDnaSlice(
      label: label ?? this.label,
      percent: percent ?? this.percent,
      originRegion: originRegion ?? this.originRegion,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'label': label,
    'percent': percent,
    'originRegion': originRegion,
  };

  factory SonicDnaSlice.fromJson(Map<String, dynamic> json) {
    return SonicDnaSlice(
      label: _asString(json['label']),
      percent: _asInt(json['percent']),
      originRegion: _asString(json['originRegion']),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SonicDnaSlice &&
        other.label == label &&
        other.percent == percent &&
        other.originRegion == originRegion;
  }

  @override
  int get hashCode => Object.hash(label, percent, originRegion);
}

/// Computed musical ancestry breakdown for the Sonic DNA Passport poster.
class SonicDnaProfile {
  const SonicDnaProfile({
    required this.slices,
    this.earliestRootName,
    this.earliestRootYear,
    required this.primaryRegion,
    required this.artistCount,
    required this.summaryLine,
  });

  final List<SonicDnaSlice> slices;
  final String? earliestRootName;
  final int? earliestRootYear;
  final String primaryRegion;
  final int artistCount;
  final String summaryLine;

  SonicDnaProfile copyWith({
    List<SonicDnaSlice>? slices,
    String? earliestRootName,
    bool clearEarliestRootName = false,
    int? earliestRootYear,
    bool clearEarliestRootYear = false,
    String? primaryRegion,
    int? artistCount,
    String? summaryLine,
  }) {
    return SonicDnaProfile(
      slices: slices ?? this.slices,
      earliestRootName: clearEarliestRootName
          ? null
          : (earliestRootName ?? this.earliestRootName),
      earliestRootYear: clearEarliestRootYear
          ? null
          : (earliestRootYear ?? this.earliestRootYear),
      primaryRegion: primaryRegion ?? this.primaryRegion,
      artistCount: artistCount ?? this.artistCount,
      summaryLine: summaryLine ?? this.summaryLine,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'slices': slices.map((s) => s.toJson()).toList(growable: false),
    if (earliestRootName != null) 'earliestRootName': earliestRootName,
    if (earliestRootYear != null) 'earliestRootYear': earliestRootYear,
    'primaryRegion': primaryRegion,
    'artistCount': artistCount,
    'summaryLine': summaryLine,
  };

  factory SonicDnaProfile.fromJson(Map<String, dynamic> json) {
    final rawSlices = json['slices'];
    final slices = rawSlices is List
        ? rawSlices
              .whereType<Map<Object?, Object?>>()
              .map((m) => SonicDnaSlice.fromJson(_stringKeyMap(m)))
              .toList(growable: false)
        : const <SonicDnaSlice>[];
    return SonicDnaProfile(
      slices: slices,
      earliestRootName: _asNullableString(json['earliestRootName']),
      earliestRootYear: _asNullableInt(json['earliestRootYear']),
      primaryRegion: _asString(json['primaryRegion']),
      artistCount: _asInt(json['artistCount']),
      summaryLine: _asString(json['summaryLine']),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SonicDnaProfile &&
        _listEquals(other.slices, slices) &&
        other.earliestRootName == earliestRootName &&
        other.earliestRootYear == earliestRootYear &&
        other.primaryRegion == primaryRegion &&
        other.artistCount == artistCount &&
        other.summaryLine == summaryLine;
  }

  @override
  int get hashCode => Object.hash(
    Object.hashAll(slices),
    earliestRootName,
    earliestRootYear,
    primaryRegion,
    artistCount,
    summaryLine,
  );
}

/// Abstract graph provider interface enabling clean swap to licensed enterprise
/// backends (e.g., TiVo / Xperi) without changing presentation widgets.
abstract class RootsGraphSource {
  Future<RootsArtist?> getArtistByMbid(String mbid);

  Future<List<RootsArtist>> getArtistsForCity(String citySlug);

  Future<List<RootsArtist>> getAllCityLegends();

  Future<List<RootsArtist>> searchArtists(String query, {int limit = 25});

  Future<RootsArtist?> getArtistForMemorial(String memorialId);

  Future<RootsEdgeEvidence?> getEdgeEvidence(String edgeId);

  List<MuseumTrail> getMuseumTrails();

  Future<List<PreviewTrack>> fetchArtistPreviews(
    RootsArtist artist, {
    int limit = 5,
  });
}

// ───────────────────── Internal JSON Helpers ─────────────────────

Map<String, dynamic> _stringKeyMap(Map<Object?, Object?> raw) {
  final out = <String, dynamic>{};
  raw.forEach((Object? key, Object? value) {
    if (key != null) out[key.toString()] = value;
  });
  return out;
}

String _asString(Object? value) => value?.toString() ?? '';

String? _asNullableString(Object? value) {
  if (value == null) return null;
  final s = value.toString().trim();
  return s.isEmpty ? null : s;
}

int _asInt(Object? value, {int fallback = 0}) =>
    _asNullableInt(value) ?? fallback;

int? _asNullableInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

double _asDouble(Object? value, {double fallback = 0.0}) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim()) ?? fallback;
  return fallback;
}

bool _asBool(Object? value, {bool fallback = false}) {
  if (value is bool) return value;
  if (value is String) {
    final lower = value.trim().toLowerCase();
    if (lower == 'true') return true;
    if (lower == 'false') return false;
  }
  return fallback;
}

DateTime? _asNullableDateTime(Object? value) {
  if (value is DateTime) return value.toUtc();
  if (value is String) return DateTime.tryParse(value)?.toUtc();
  if (value is int) {
    return DateTime.fromMillisecondsSinceEpoch(value, isUtc: true);
  }
  return null;
}

List<String> _parseStringList(Object? value) {
  if (value is! List) return const <String>[];
  return value
      .map((e) => e?.toString().trim() ?? '')
      .where((s) => s.isNotEmpty)
      .toList(growable: false);
}

List<EgoNeighbor> _parseNeighborList(Object? value) {
  if (value is! List) return const <EgoNeighbor>[];
  return value
      .whereType<Map<Object?, Object?>>()
      .map((m) => EgoNeighbor.fromJson(_stringKeyMap(m)))
      .toList(growable: false);
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
