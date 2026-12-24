import 'dart:math' as math;

import '../../community/domain/community_models.dart';
import '../../culture_spots/domain/culture_spot_model.dart';
import '../../geo_radio/domain/track_model.dart';
import '../../incidents/domain/incident_model.dart';
import '../../incidents/domain/incident_repository.dart';
import '../../memorials/domain/memorial_model.dart';
import '../../roots_streams/domain/roots_models.dart';
import '../../top_djs/domain/hiphop_dj_model.dart';
import '../../top_producers/domain/hiphop_producer_model.dart';
import 'map_interest.dart';

/// Mutually exclusive top-level map tabs. The `hipHop` tab shows ONLY the
/// Hip-Hop ecosystem (Top 20 Rappers, Memorials, Culture Spots, Indie Streams,
/// Hip-Hop Live Pins) while the `crime` tab shows ONLY civic-safety layers
/// (Live Crime & Arrests, Cameras, Historical Context, Crime Live Pins).
enum MapCategoryMode {
  hipHop(label: 'HipHop'),
  crime(label: 'Crime');

  const MapCategoryMode({required this.label});

  /// Bold tab label shown in the two-tab toggle bar.
  final String label;
}

/// Top-level hero pin categories shown on the decluttered Crime Maps map.
///
/// Each enabled category displays at most 1 Hero Pin representing its #1
/// chronologically newest item.
enum HeroPinCategory {
  liveCrime(
    wireValue: 'live_crime',
    displayTitle: 'LIVE CRIME MAPS',
    shortLabel: 'Live Crime',
    interest: MapInterest.mugshotsArrests,
    accentArgb: 0xFFEF4444,
    secondaryArgb: 0xFFFB7185,
    markerZIndex: 13,
  ),
  hipHopMemorial(
    wireValue: 'hip_hop_memorial',
    displayTitle: 'HIP-HOP MEMORIALS',
    shortLabel: 'Memorials',
    interest: MapInterest.hipHopMemorials,
    accentArgb: 0xFFF59E0B,
    secondaryArgb: 0xFFFDE68A,
    markerZIndex: 12,
  ),
  indieStream(
    wireValue: 'indie_stream',
    displayTitle: 'INDIE STREAMS & PODCASTS',
    shortLabel: 'Indie Streams',
    interest: MapInterest.creatorPins,
    accentArgb: 0xFF22D3EE,
    secondaryArgb: 0xFFEC4899,
    markerZIndex: 14,
  ),
  livePins(
    wireValue: 'live_pins',
    displayTitle: 'LIVE PINS',
    shortLabel: 'Live Pins',
    interest: MapInterest.livePinsCommunity,
    accentArgb: 0xFFEF4444,
    secondaryArgb: 0xFFF59E0B,
    markerZIndex: 11,
  ),
  cityLegends(
    wireValue: 'city_legends',
    displayTitle: 'TOP 20 RAPPERS',
    shortLabel: 'Top 20 Rappers',
    interest: MapInterest.hipHopMemorials,
    accentArgb: 0xFF06B6D4,
    secondaryArgb: 0xFFF59E0B,
    markerZIndex: 15,
  ),
  cultureSpots(
    wireValue: 'culture_spots',
    displayTitle: 'HIP-HOP CULTURE SPOTS',
    shortLabel: 'Culture Spots',
    interest: MapInterest.hipHopMemorials,
    accentArgb: 0xFFA855F7,
    secondaryArgb: 0xFF38BDF8,
    markerZIndex: 10,
  ),
  topDjs(
    wireValue: 'top_djs',
    displayTitle: 'TOP 20 DJS',
    shortLabel: 'Top 20 DJs',
    interest: MapInterest.hipHopMemorials,
    accentArgb: 0xFF8B5CF6,
    secondaryArgb: 0xFF06B6D4,
    markerZIndex: 15,
  ),
  topProducers(
    wireValue: 'top_producers',
    displayTitle: 'TOP 20 PRODUCERS',
    shortLabel: 'Top 20 Producers',
    interest: MapInterest.hipHopMemorials,
    accentArgb: 0xFFF59E0B,
    secondaryArgb: 0xFFFB923C,
    markerZIndex: 15,
  );

  const HeroPinCategory({
    required this.wireValue,
    required this.displayTitle,
    required this.shortLabel,
    required this.interest,
    required this.accentArgb,
    required this.secondaryArgb,
    required this.markerZIndex,
  });

  final String wireValue;
  final String displayTitle;
  final String shortLabel;
  final MapInterest interest;
  final int accentArgb;
  final int secondaryArgb;
  final int markerZIndex;

  /// Canonical Google Maps marker ID for this category's Hero Pin:
  /// `hero_live_crime`, `hero_hip_hop_memorial`, `hero_indie_stream`,
  /// `hero_live_pins`, `hero_city_legends`.
  String get heroMarkerId => 'hero_$wireValue';

  /// Human-readable category label (`'Culture Spots'`, `'Top 20 Rappers'`, `'Top 20 DJs'`, ...).
  String get label => shortLabel;

  /// Canonical uppercase hex string matching [accentArgb] (e.g. `'#8B5CF6'`).
  String get accentHex =>
      '#${(accentArgb & 0xFFFFFF).toRadixString(16).toUpperCase().padLeft(6, '0')}';

  /// The tab that exclusively owns this category, or `null` when the category
  /// spans both tabs ([livePins] are split by target type).
  MapCategoryMode? get exclusiveMode => switch (this) {
        liveCrime => MapCategoryMode.crime,
        hipHopMemorial ||
        indieStream ||
        cityLegends ||
        cultureSpots ||
        topDjs ||
        topProducers =>
          MapCategoryMode.hipHop,
        livePins => null,
      };

  /// Whether this category may appear while [mode] is the active tab.
  bool isAllowedIn(MapCategoryMode mode) {
    final exclusive = exclusiveMode;
    return exclusive == null || exclusive == mode;
  }

  /// Categories that may appear in [mode] (canonical display order).
  static List<HeroPinCategory> categoriesFor(MapCategoryMode mode) =>
      displayOrder.where((c) => c.isAllowedIn(mode)).toList(growable: false);

  /// Canonical display order (identical to [values] order).
  static const List<HeroPinCategory> displayOrder = <HeroPinCategory>[
    liveCrime,
    hipHopMemorial,
    indieStream,
    livePins,
    cityLegends,
    cultureSpots,
    topDjs,
    topProducers,
  ];
}

/// Immutable "go to this exact spot" request emitted by the vertical pin feed.
class ExactLocationFocus {
  const ExactLocationFocus({
    required this.category,
    required this.itemId,
    required this.title,
    required this.subtitle,
    required this.lat,
    required this.lng,
    required this.initialFeedIndex,
  });

  final HeroPinCategory category;
  final String itemId;
  final String title;
  final String subtitle;

  /// Exact item latitude (never the displaced hero marker coordinate).
  final double lat;

  /// Exact item longitude (never the displaced hero marker coordinate).
  final double lng;

  /// Index of this item in the sorted stack when emitted.
  final int initialFeedIndex;

  ExactLocationFocus copyWith({
    HeroPinCategory? category,
    String? itemId,
    String? title,
    String? subtitle,
    double? lat,
    double? lng,
    int? initialFeedIndex,
  }) {
    return ExactLocationFocus(
      category: category ?? this.category,
      itemId: itemId ?? this.itemId,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      initialFeedIndex: initialFeedIndex ?? this.initialFeedIndex,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExactLocationFocus &&
        other.runtimeType == runtimeType &&
        other.category == category &&
        other.itemId == itemId &&
        other.title == title &&
        other.subtitle == subtitle &&
        other.lat == lat &&
        other.lng == lng &&
        other.initialFeedIndex == initialFeedIndex;
  }

  @override
  int get hashCode => Object.hash(
        category,
        itemId,
        title,
        subtitle,
        lat,
        lng,
        initialFeedIndex,
      );

  @override
  String toString() {
    return 'ExactLocationFocus('
        'category: $category, '
        'itemId: $itemId, '
        'title: $title, '
        'subtitle: $subtitle, '
        'lat: $lat, '
        'lng: $lng, '
        'initialFeedIndex: $initialFeedIndex)';
  }
}

/// One page of a chronological vertical pin feed.
sealed class HeroFeedItem {
  const HeroFeedItem();

  HeroPinCategory get category;
  String get id;
  String get title;
  String get subtitle;
  double get lat;
  double get lng;

  /// Primary chronological sort key; `null` sorts last (oldest).
  DateTime? get chronoTimestamp;

  ExactLocationFocus toExactLocationFocus(int feedIndex) => ExactLocationFocus(
        category: category,
        itemId: id,
        title: title,
        subtitle: subtitle,
        lat: lat,
        lng: lng,
        initialFeedIndex: feedIndex,
      );
}

/// Feed item wrapping a public [Incident].
final class IncidentFeedItem extends HeroFeedItem {
  const IncidentFeedItem(this.incident);

  final Incident incident;

  @override
  HeroPinCategory get category => HeroPinCategory.liveCrime;

  @override
  String get id => incident.id;

  @override
  String get title => incident.title;

  @override
  String get subtitle =>
      '${incident.placeName} • ${incident.cityName}, ${incident.stateCode}';

  @override
  double get lat => incident.geo.latitude;

  @override
  double get lng => incident.geo.longitude;

  @override
  DateTime get chronoTimestamp =>
      incident.allegedOffender?.bookingDate ?? incident.occurredAt;

  /// Whether this incident carries an active, non-redacted booking photo URL.
  bool get hasMugshot => _incidentHasMugshot(incident);
}

/// Feed item wrapping a documented [HipHopMemorial].
final class MemorialFeedItem extends HeroFeedItem {
  const MemorialFeedItem(this.memorial);

  final HipHopMemorial memorial;

  @override
  HeroPinCategory get category => HeroPinCategory.hipHopMemorial;

  @override
  String get id => memorial.id;

  @override
  String get title => memorial.artistName;

  @override
  String get subtitle =>
      '${memorial.landmarkName} • ${memorial.cityName}, ${memorial.stateCode}';

  @override
  double get lat => memorial.latitude;

  @override
  double get lng => memorial.longitude;

  @override
  DateTime? get chronoTimestamp => parseMemorialDateLabel(memorial.dateLabel);
}

/// Feed item wrapping an [IndieTrack] with resolved map coordinates.
final class TrackFeedItem extends HeroFeedItem {
  const TrackFeedItem({
    required this.track,
    required this.lat,
    required this.lng,
    required this.cityLabel,
  });

  final IndieTrack track;

  @override
  final double lat;

  @override
  final double lng;

  final String cityLabel;

  @override
  HeroPinCategory get category => HeroPinCategory.indieStream;

  @override
  String get id => track.id;

  @override
  String get title => '${track.artistName} — ${track.title}';

  @override
  String get subtitle => '${track.genre} • $cityLabel';

  @override
  DateTime get chronoTimestamp => track.rightsWarranty.signedAt;
}

/// Feed item wrapping a community [LivePin].
final class LivePinFeedItem extends HeroFeedItem {
  const LivePinFeedItem(this.pin);

  final LivePin pin;

  @override
  HeroPinCategory get category => HeroPinCategory.livePins;

  @override
  String get id => pin.id;

  @override
  String get title => pin.title;

  @override
  String get subtitle => pin.subtitle;

  @override
  double get lat => pin.lat;

  @override
  double get lng => pin.lng;

  @override
  DateTime get chronoTimestamp => pin.createdAt;
}

/// Feed item wrapping a curated [RootsArtist] legend for the Roots & Streams
/// City Legends Hero Pin.
final class LegendFeedItem extends HeroFeedItem {
  const LegendFeedItem(this.artist);

  final RootsArtist artist;

  @override
  HeroPinCategory get category => HeroPinCategory.cityLegends;

  @override
  String get id => artist.mbid;

  @override
  String get title => artist.name;

  /// Strict city rank `1..20`, or `null` for unranked catalog artists.
  int? get rank => artist.cityRank;

  /// Real neighborhood anchor (e.g. `Bankhead`), when curated.
  String? get neighborhood => artist.neighborhood;

  @override
  String get subtitle {
    final hood = (artist.neighborhood ?? '').trim();
    final rankPrefix = artist.cityRank != null ? '#${artist.cityRank} • ' : '';
    final place =
        hood.isEmpty ? artist.originDisplay : '$hood • ${artist.originDisplay}';
    return '$rankPrefix$place';
  }

  @override
  double get lat => artist.originLat;

  @override
  double get lng => artist.originLng;

  @override
  DateTime? get chronoTimestamp {
    final start = artist.activeStartYear;
    if (start == null) return null;
    return DateTime.utc(start, 1, 1);
  }
}

/// Alias for [LegendFeedItem]: one Top 20 Rapper (`#rank` + neighborhood).
typedef CityLegendFeedItem = LegendFeedItem;

/// Feed item wrapping a curated Hip-Hop [CultureSpot] (studio, label,
/// media/radio/podcast, venue/club, streetwear).
final class CultureSpotFeedItem extends HeroFeedItem {
  const CultureSpotFeedItem(this.spot);

  final CultureSpot spot;

  @override
  HeroPinCategory get category => HeroPinCategory.cultureSpots;

  @override
  String get id => spot.id;

  @override
  String get title => spot.name;

  @override
  String get subtitle =>
      '${spot.category.shortLabel} • ${spot.neighborhood} • '
      '${spot.cityName}, ${spot.stateCode}';

  @override
  double get lat => spot.latitude;

  @override
  double get lng => spot.longitude;

  @override
  DateTime? get chronoTimestamp {
    final year = spot.foundedYear;
    if (year == null) return null;
    return DateTime.utc(year, 1, 1);
  }
}

/// Feed item wrapping a curated ranked [HipHopDj] for the Top 20 DJs layer.
final class DjFeedItem extends HeroFeedItem {
  const DjFeedItem(this.dj);

  final HipHopDj dj;

  @override
  HeroPinCategory get category => HeroPinCategory.topDjs;

  @override
  String get id => dj.id;

  @override
  String get title => dj.name;

  /// Strict city rank `1..20`.
  int get rank => dj.cityRank;

  String get neighborhood => dj.neighborhood;
  String get cityName => dj.cityName;
  String get stateCode => dj.stateCode;
  double get latitude => dj.latitude;
  double get longitude => dj.longitude;

  @override
  String get subtitle =>
      '#${dj.cityRank} • ${dj.neighborhood} • ${dj.cityName}, ${dj.stateCode}';

  @override
  double get lat => dj.latitude;

  @override
  double get lng => dj.longitude;

  /// Descending rank-preserving epoch milliseconds so `#1` sorts ahead of
  /// `#2`..`#20` in chronological feed helpers.
  int get sortEpochMs =>
      DateTime.utc(2030, 1, 1).millisecondsSinceEpoch - (dj.cityRank * 1000);

  @override
  DateTime get chronoTimestamp =>
      DateTime.fromMillisecondsSinceEpoch(sortEpochMs, isUtc: true);
}

/// Feed item wrapping a curated ranked [HipHopProducer] for the Top 20
/// Producers layer.
final class ProducerFeedItem extends HeroFeedItem {
  const ProducerFeedItem(this.producer);

  final HipHopProducer producer;

  @override
  HeroPinCategory get category => HeroPinCategory.topProducers;

  @override
  String get id => producer.id;

  @override
  String get title => producer.name;

  /// Strict city rank `1..20`.
  int get rank => producer.cityRank;

  String get neighborhood => producer.neighborhood;
  String get cityName => producer.cityName;
  String get stateCode => producer.stateCode;
  double get latitude => producer.latitude;
  double get longitude => producer.longitude;

  @override
  String get subtitle =>
      '#${producer.cityRank} • ${producer.neighborhood} • '
      '${producer.cityName}, ${producer.stateCode}';

  @override
  double get lat => producer.latitude;

  @override
  double get lng => producer.longitude;

  /// Descending rank-preserving epoch milliseconds so `#1` sorts ahead of
  /// `#2`..`#20` in chronological feed helpers.
  int get sortEpochMs =>
      DateTime.utc(2030, 1, 1).millisecondsSinceEpoch -
      (producer.cityRank * 1000);

  @override
  DateTime get chronoTimestamp =>
      DateTime.fromMillisecondsSinceEpoch(sortEpochMs, isUtc: true);
}

/// Whether [pin] is a crime/arrest Live Pin (`targetType == incident`).
bool isCrimeLivePin(LivePin pin) =>
    pin.targetType == LivePinTargetType.incident;

/// Whether [pin] is allowed on the [mode] tab: the Crime tab shows ONLY
/// incident pins; the HipHop tab shows ONLY non-crime (track/memorial) pins.
bool livePinAllowedIn(LivePin pin, MapCategoryMode mode) =>
    mode == MapCategoryMode.crime ? isCrimeLivePin(pin) : !isCrimeLivePin(pin);

bool _incidentHasMugshot(Incident incident) {
  final offender = incident.allegedOffender;
  return offender != null &&
      !offender.redacted &&
      (offender.bookingPhotoUrl?.trim().isNotEmpty ?? false);
}

int _severityRank(IncidentSeverity severity) => switch (severity) {
      IncidentSeverity.critical => 3,
      IncidentSeverity.high => 2,
      IncidentSeverity.medium => 1,
      IncidentSeverity.low => 0,
    };

int _compareNullableDateDesc(DateTime? a, DateTime? b) {
  if (a == null && b == null) return 0;
  if (a == null) return 1;
  if (b == null) return -1;
  return b.toUtc().compareTo(a.toUtc());
}

/// Sorts [incidents] newest-to-oldest by `allegedOffender?.bookingDate ?? occurredAt`,
/// breaking ties by active mugshot first, severity (`critical > high > medium > low`),
/// and `id` ascending.
List<Incident> sortIncidentsChronological(Iterable<Incident> incidents) {
  final sorted = incidents.toList(growable: false)
    ..sort((a, b) {
      final aDate = a.allegedOffender?.bookingDate ?? a.occurredAt;
      final bDate = b.allegedOffender?.bookingDate ?? b.occurredAt;
      final dateCmp = bDate.toUtc().compareTo(aDate.toUtc());
      if (dateCmp != 0) return dateCmp;

      final aMug = _incidentHasMugshot(a);
      final bMug = _incidentHasMugshot(b);
      if (aMug != bMug) return aMug ? -1 : 1;

      final sevCmp = _severityRank(b.severity).compareTo(_severityRank(a.severity));
      if (sevCmp != 0) return sevCmp;

      return a.id.compareTo(b.id);
    });
  return List<Incident>.unmodifiable(sorted);
}

/// Sorts [memorials] newest-to-oldest by parsed `dateLabel` (unparseable last),
/// breaking ties by `artistName` ascending (case-insensitive), then `id` ascending.
List<HipHopMemorial> sortMemorialsChronological(
  Iterable<HipHopMemorial> memorials,
) {
  final sorted = memorials.toList(growable: false)
    ..sort((a, b) {
      final aDate = parseMemorialDateLabel(a.dateLabel);
      final bDate = parseMemorialDateLabel(b.dateLabel);
      final dateCmp = _compareNullableDateDesc(aDate, bDate);
      if (dateCmp != 0) return dateCmp;

      final nameCmp =
          a.artistName.toLowerCase().compareTo(b.artistName.toLowerCase());
      if (nameCmp != 0) return nameCmp;

      return a.id.compareTo(b.id);
    });
  return List<HipHopMemorial>.unmodifiable(sorted);
}

int _compareTracksChronological(IndieTrack a, IndieTrack b) {
  final signedCmp =
      b.rightsWarranty.signedAt.toUtc().compareTo(a.rightsWarranty.signedAt.toUtc());
  if (signedCmp != 0) return signedCmp;

  final boostCmp = _compareNullableDateDesc(a.boostedUntil, b.boostedUntil);
  if (boostCmp != 0) return boostCmp;

  return a.id.compareTo(b.id);
}

/// Sorts [tracks] newest-to-oldest by `rightsWarranty.signedAt`,
/// breaking ties by `boostedUntil` descending (null last), then `id` ascending.
List<IndieTrack> sortTracksChronological(Iterable<IndieTrack> tracks) {
  final sorted = tracks.toList(growable: false)
    ..sort(_compareTracksChronological);
  return List<IndieTrack>.unmodifiable(sorted);
}

/// Sorts [items] newest-to-oldest using the same chronological rules as
/// [sortTracksChronological].
List<TrackFeedItem> sortTrackItemsChronological(
  Iterable<TrackFeedItem> items,
) {
  final sorted = items.toList(growable: false)
    ..sort((a, b) => _compareTracksChronological(a.track, b.track));
  return List<TrackFeedItem>.unmodifiable(sorted);
}

/// Sorts [pins] newest-to-oldest by `createdAt`, breaking ties by
/// `lastActivityAt` descending, then `id` ascending.
List<LivePin> sortLivePinsChronological(Iterable<LivePin> pins) {
  final sorted = pins.toList(growable: false)
    ..sort((a, b) {
      final createdCmp = b.createdAt.toUtc().compareTo(a.createdAt.toUtc());
      if (createdCmp != 0) return createdCmp;

      final activityCmp =
          b.lastActivityAt.toUtc().compareTo(a.lastActivityAt.toUtc());
      if (activityCmp != 0) return activityCmp;

      return a.id.compareTo(b.id);
    });
  return List<LivePin>.unmodifiable(sorted);
}

/// Sorts [artists] with ranked Top 20 Rappers first (`cityRank` ascending),
/// then Hip-Hop Legends, ordered from earliest foundational
/// era to newest, breaking ties by `name` ascending then `mbid` ascending.
List<RootsArtist> sortLegendsChronological(Iterable<RootsArtist> artists) {
  final sorted = artists.toList(growable: false)
    ..sort((a, b) {
      final aRank = a.cityRank;
      final bRank = b.cityRank;
      if (aRank != null || bRank != null) {
        if (aRank == null) return 1;
        if (bRank == null) return -1;
        final rankCmp = aRank.compareTo(bRank);
        if (rankCmp != 0) return rankCmp;
      }
      if (a.isHipHopLegend != b.isHipHopLegend) {
        return a.isHipHopLegend ? -1 : 1;
      }
      final aYear = a.activeStartYear ?? 9999;
      final bYear = b.activeStartYear ?? 9999;
      final yearCmp = aYear.compareTo(bYear);
      if (yearCmp != 0) return yearCmp;

      final nameCmp = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      if (nameCmp != 0) return nameCmp;

      return a.mbid.compareTo(b.mbid);
    });
  return List<RootsArtist>.unmodifiable(sorted);
}

/// Sorts culture [spots] iconic-first, then by category order, then name
/// (case-insensitive), then `id` ascending.
List<CultureSpot> sortCultureSpots(Iterable<CultureSpot> spots) {
  final sorted = spots.toList(growable: false)
    ..sort((a, b) {
      if (a.isIconic != b.isIconic) return a.isIconic ? -1 : 1;
      final catCmp = a.category.index.compareTo(b.category.index);
      if (catCmp != 0) return catCmp;
      final nameCmp = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      if (nameCmp != 0) return nameCmp;
      return a.id.compareTo(b.id);
    });
  return List<CultureSpot>.unmodifiable(sorted);
}

/// Sorts ranked [djs] strictly in `#1..#20` [HipHopDj.cityRank] ascending
/// order, breaking ties by `citySlug`, `name` (case-insensitive), then `id`.
List<HipHopDj> sortTopDjs(Iterable<HipHopDj> djs) {
  final sorted = djs.toList(growable: false)
    ..sort((HipHopDj a, HipHopDj b) {
      final rankCmp = a.cityRank.compareTo(b.cityRank);
      if (rankCmp != 0) return rankCmp;
      final cityCmp = a.citySlug.compareTo(b.citySlug);
      if (cityCmp != 0) return cityCmp;
      final nameCmp = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      if (nameCmp != 0) return nameCmp;
      return a.id.compareTo(b.id);
    });
  return List<HipHopDj>.unmodifiable(sorted);
}

/// Sorts ranked [producers] strictly in `#1..#20` [HipHopProducer.cityRank]
/// ascending order, breaking ties by `citySlug`, `name` (case-insensitive),
/// then `id`.
List<HipHopProducer> sortTopProducers(Iterable<HipHopProducer> producers) {
  final sorted = producers.toList(growable: false)
    ..sort((HipHopProducer a, HipHopProducer b) {
      final rankCmp = a.cityRank.compareTo(b.cityRank);
      if (rankCmp != 0) return rankCmp;
      final cityCmp = a.citySlug.compareTo(b.citySlug);
      if (cityCmp != 0) return cityCmp;
      final nameCmp = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      if (nameCmp != 0) return nameCmp;
      return a.id.compareTo(b.id);
    });
  return List<HipHopProducer>.unmodifiable(sorted);
}

/// Generic chronological sorter for any [HeroFeedItem] list:
/// `chronoTimestamp` descending (null last), then `id` ascending.
List<HeroFeedItem> sortFeedItemsChronological(Iterable<HeroFeedItem> items) {
  final sorted = items.toList(growable: false)
    ..sort((a, b) {
      final dateCmp =
          _compareNullableDateDesc(a.chronoTimestamp, b.chronoTimestamp);
      if (dateCmp != 0) return dateCmp;
      return a.id.compareTo(b.id);
    });
  return List<HeroFeedItem>.unmodifiable(sorted);
}

const Map<String, int> _monthNumbers = <String, int>{
  'jan': 1,
  'january': 1,
  'feb': 2,
  'february': 2,
  'mar': 3,
  'march': 3,
  'apr': 4,
  'april': 4,
  'may': 5,
  'jun': 6,
  'june': 6,
  'jul': 7,
  'july': 7,
  'aug': 8,
  'august': 8,
  'sep': 9,
  'sept': 9,
  'september': 9,
  'oct': 10,
  'october': 10,
  'nov': 11,
  'november': 11,
  'dec': 12,
  'december': 12,
};

final RegExp _isoDatePattern = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$');
final RegExp _isoYearMonthPattern = RegExp(r'^(\d{4})-(\d{1,2})$');
final RegExp _yearOnlyPattern = RegExp(r'^(\d{4})$');
final RegExp _monthDayYearPattern = RegExp(
  r'^([a-zA-Z]+)\.?\s+(\d{1,2})(?:,|\s)+\s*(\d{4})$',
);
final RegExp _monthYearPattern = RegExp(
  r'^([a-zA-Z]+)\.?(?:,|\s)+\s*(\d{4})$',
);

DateTime? _validatedUtcDate(int year, int month, int day) {
  if (year < 1 || month < 1 || month > 12 || day < 1 || day > 31) {
    return null;
  }
  final candidate = DateTime.utc(year, month, day);
  if (candidate.year != year ||
      candidate.month != month ||
      candidate.day != day) {
    return null;
  }
  return candidate;
}

/// Lenient UTC parser for documented memorial date labels:
/// `"Sep 13, 1996"`, `"Sept 13, 1996"`, `"September 13, 1996"`,
/// `"Sep 13 1996"`, `"Sep 1996"`, `"September 1996"`, `"1996"`,
/// and ISO `"1996-09-13"`.
///
/// Month-only defaults to day 1; year-only defaults to Jan 1.
/// Returns `null` when unparseable or calendar-invalid.
DateTime? parseMemorialDateLabel(String raw) {
  final trimmed = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (trimmed.isEmpty) return null;

  final isoMatch = _isoDatePattern.firstMatch(trimmed);
  if (isoMatch != null) {
    final year = int.tryParse(isoMatch.group(1)!);
    final month = int.tryParse(isoMatch.group(2)!);
    final day = int.tryParse(isoMatch.group(3)!);
    if (year == null || month == null || day == null) return null;
    return _validatedUtcDate(year, month, day);
  }

  final isoYmMatch = _isoYearMonthPattern.firstMatch(trimmed);
  if (isoYmMatch != null) {
    final year = int.tryParse(isoYmMatch.group(1)!);
    final month = int.tryParse(isoYmMatch.group(2)!);
    if (year == null || month == null) return null;
    return _validatedUtcDate(year, month, 1);
  }

  final yearMatch = _yearOnlyPattern.firstMatch(trimmed);
  if (yearMatch != null) {
    final year = int.tryParse(yearMatch.group(1)!);
    if (year == null) return null;
    return _validatedUtcDate(year, 1, 1);
  }

  final mdyMatch = _monthDayYearPattern.firstMatch(trimmed);
  if (mdyMatch != null) {
    final month = _monthNumbers[mdyMatch.group(1)!.toLowerCase()];
    final day = int.tryParse(mdyMatch.group(2)!);
    final year = int.tryParse(mdyMatch.group(3)!);
    if (month == null || day == null || year == null) return null;
    return _validatedUtcDate(year, month, day);
  }

  final myMatch = _monthYearPattern.firstMatch(trimmed);
  if (myMatch != null) {
    final month = _monthNumbers[myMatch.group(1)!.toLowerCase()];
    final year = int.tryParse(myMatch.group(2)!);
    if (month == null || year == null) return null;
    return _validatedUtcDate(year, month, 1);
  }

  return null;
}

/// Formats stack badge labels: `"1"`..`"99"`, then `"99+"`.
/// Values `< 1` render as `"1"`.
String formatStackCount(int count) {
  if (count < 1) return '1';
  if (count > 99) return '99+';
  return count.toString();
}

/// Scope gate for categories whose repositories do not filter by [MapScope]
/// upstream.
class HeroScope {
  const HeroScope({
    required this.scope,
    required this.activeCitySlug,
    required this.activeStateCode,
    required this.centerLat,
    required this.centerLng,
    this.areaRadiusMeters = 8046.72, // 5 miles
  });

  final MapScope scope;
  final String activeCitySlug;
  final String activeStateCode;
  final double centerLat;
  final double centerLng;
  final double areaRadiusMeters;

  static const double _cityLivePinRadiusMeters = 40000.0; // 40 km
  static const double _stateLivePinRadiusMeters = 250000.0; // 250 km
  static const double _earthRadiusMeters = 6371000.0;

  bool includesMemorial(HipHopMemorial m) {
    switch (scope) {
      case MapScope.city:
        final target = _normalizeSlug(activeCitySlug);
        return target.isNotEmpty && _normalizeSlug(m.citySlug) == target;
      case MapScope.state:
        final target = activeStateCode.trim().toUpperCase();
        return target.isNotEmpty && m.stateCode.trim().toUpperCase() == target;
      case MapScope.area:
        return _haversineMeters(centerLat, centerLng, m.latitude, m.longitude) <=
            areaRadiusMeters;
    }
  }

  bool includesTrack(TrackFeedItem t) {
    switch (scope) {
      case MapScope.city:
        final target = _normalizeSlug(activeCitySlug);
        return target.isNotEmpty && _normalizeSlug(t.track.citySlug) == target;
      case MapScope.state:
        final target = activeStateCode.trim().toUpperCase();
        return target.isNotEmpty &&
            t.track.stateCode.trim().toUpperCase() == target;
      case MapScope.area:
        return _haversineMeters(centerLat, centerLng, t.lat, t.lng) <=
            areaRadiusMeters;
    }
  }

  bool includesLivePin(LivePin p) {
    switch (scope) {
      case MapScope.city:
        final target = _normalizeSlug(activeCitySlug);
        final key = _normalizeSlug(p.cityKey);
        if (target.isNotEmpty && key.startsWith(target)) {
          return true;
        }
        return _haversineMeters(centerLat, centerLng, p.lat, p.lng) <=
            _cityLivePinRadiusMeters;
      case MapScope.state:
        return _haversineMeters(centerLat, centerLng, p.lat, p.lng) <=
            _stateLivePinRadiusMeters;
      case MapScope.area:
        return _haversineMeters(centerLat, centerLng, p.lat, p.lng) <=
            areaRadiusMeters;
    }
  }

  bool includesLegend(RootsArtist artist) {
    switch (scope) {
      case MapScope.city:
        final target = _normalizeSlug(activeCitySlug);
        final artistSlug = _normalizeSlug(artist.originCitySlug ?? '');
        return target.isNotEmpty && artistSlug == target;
      case MapScope.state:
        final target = activeStateCode.trim().toUpperCase();
        return target.isNotEmpty &&
            (artist.originStateCode ?? '').trim().toUpperCase() == target;
      case MapScope.area:
        return _haversineMeters(
              centerLat,
              centerLng,
              artist.originLat,
              artist.originLng,
            ) <=
            areaRadiusMeters;
    }
  }

  bool includesCultureSpot(CultureSpot spot) {
    switch (scope) {
      case MapScope.city:
        final target = _normalizeSlug(activeCitySlug);
        return target.isNotEmpty && _normalizeSlug(spot.citySlug) == target;
      case MapScope.state:
        final target = activeStateCode.trim().toUpperCase();
        return target.isNotEmpty &&
            spot.stateCode.trim().toUpperCase() == target;
      case MapScope.area:
        return _haversineMeters(
              centerLat,
              centerLng,
              spot.latitude,
              spot.longitude,
            ) <=
            areaRadiusMeters;
    }
  }

  bool includesDj(HipHopDj dj) {
    switch (scope) {
      case MapScope.city:
        final target = _normalizeSlug(activeCitySlug);
        return target.isNotEmpty && _normalizeSlug(dj.citySlug) == target;
      case MapScope.state:
        final target = activeStateCode.trim().toUpperCase();
        return target.isNotEmpty &&
            dj.stateCode.trim().toUpperCase() == target;
      case MapScope.area:
        return _haversineMeters(
              centerLat,
              centerLng,
              dj.latitude,
              dj.longitude,
            ) <=
            areaRadiusMeters;
    }
  }

  bool includesProducer(HipHopProducer producer) {
    switch (scope) {
      case MapScope.city:
        final target = _normalizeSlug(activeCitySlug);
        return target.isNotEmpty &&
            _normalizeSlug(producer.citySlug) == target;
      case MapScope.state:
        final target = activeStateCode.trim().toUpperCase();
        return target.isNotEmpty &&
            producer.stateCode.trim().toUpperCase() == target;
      case MapScope.area:
        return _haversineMeters(
              centerLat,
              centerLng,
              producer.latitude,
              producer.longitude,
            ) <=
            areaRadiusMeters;
    }
  }

  static String _normalizeSlug(String raw) {
    return raw
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  static double _haversineMeters(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    final dLat = _toRadians(lat2 - lat1);
    final dLng = _toRadians(lng2 - lng1);
    final rLat1 = _toRadians(lat1);
    final rLat2 = _toRadians(lat2);
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(rLat1) * math.cos(rLat2) * math.pow(math.sin(dLng / 2), 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusMeters * c;
  }

  static double _toRadians(double degrees) => degrees * math.pi / 180.0;
}

/// Sorted stack of [HeroFeedItem]s for a single [HeroPinCategory].
class HeroPinStack {
  const HeroPinStack({
    required this.category,
    required this.items,
  });

  final HeroPinCategory category;

  /// Chronologically sorted (newest -> oldest), unmodifiable, same category.
  final List<HeroFeedItem> items;

  int get totalCount => items.length;
  bool get isEmpty => items.isEmpty;
  HeroFeedItem? get hero => items.isEmpty ? null : items.first;
  String get stackBadgeLabel => formatStackCount(totalCount);

  /// Index of [itemId] in [items], or `-1` if absent.
  int indexOfItemId(String itemId) {
    for (var i = 0; i < items.length; i++) {
      if (items[i].id == itemId) return i;
    }
    return -1;
  }

  /// Resolves the feed index to reopen for [focus]: exact `itemId` match if
  /// still present, otherwise [focus.initialFeedIndex] clamped to `[0, n - 1]`.
  int resolveFocusIndex(ExactLocationFocus focus) {
    if (items.isEmpty) return 0;
    final found = indexOfItemId(focus.itemId);
    if (found >= 0) return found;
    return focus.initialFeedIndex.clamp(0, items.length - 1);
  }
}

/// Complete 8-category hero bundle powering the decluttered map & feeds.
class DeclutteredHeroBundle {
  const DeclutteredHeroBundle(this.stacks);

  /// Sorts every category (newest-to-oldest for live feeds; `#1..#20` rank
  /// order for Top 20 Rappers, Top 20 DJs, & Top 20 Producers), drops redacted
  /// live pins and blocked creators, and leaves disabled categories as empty
  /// stacks.
  factory DeclutteredHeroBundle.build({
    required Iterable<Incident> incidents,
    required Iterable<HipHopMemorial> memorials,
    required Iterable<TrackFeedItem> tracks,
    required Iterable<LivePin> livePins,
    Iterable<RootsArtist> legends = const <RootsArtist>[],
    Iterable<CultureSpot> cultureSpots = const <CultureSpot>[],
    Iterable<HipHopDj> topDjs = const <HipHopDj>[],
    Iterable<HipHopProducer> topProducers = const <HipHopProducer>[],
    Set<String> blockedUserIds = const <String>{},
    MapCategoryMode categoryMode = MapCategoryMode.hipHop,
    Set<HeroPinCategory> enabledCategories = const <HeroPinCategory>{
      HeroPinCategory.liveCrime,
      HeroPinCategory.hipHopMemorial,
      HeroPinCategory.indieStream,
      HeroPinCategory.livePins,
      HeroPinCategory.cityLegends,
      HeroPinCategory.cultureSpots,
      HeroPinCategory.topDjs,
      HeroPinCategory.topProducers,
    },
  }) {
    // STRICT ZERO-BLEED: only categories owned by the active tab survive.
    final enabled = enabledCategories
        .where((category) => category.isAllowedIn(categoryMode))
        .toSet();

    final incidentItems = enabled.contains(HeroPinCategory.liveCrime)
        ? List<HeroFeedItem>.unmodifiable(
            sortIncidentsChronological(incidents).map(IncidentFeedItem.new),
          )
        : const <HeroFeedItem>[];

    final memorialItems = enabled.contains(HeroPinCategory.hipHopMemorial)
        ? List<HeroFeedItem>.unmodifiable(
            sortMemorialsChronological(memorials).map(MemorialFeedItem.new),
          )
        : const <HeroFeedItem>[];

    final trackItems = enabled.contains(HeroPinCategory.indieStream)
        ? List<HeroFeedItem>.unmodifiable(
            sortTrackItemsChronological(tracks),
          )
        : const <HeroFeedItem>[];

    final livePinItems = enabled.contains(HeroPinCategory.livePins)
        ? List<HeroFeedItem>.unmodifiable(
            sortLivePinsChronological(
              livePins.where(
                (pin) =>
                    !pin.isRedacted &&
                    livePinAllowedIn(pin, categoryMode) &&
                    !blockedUserIds.contains(pin.creatorUid),
              ),
            ).map(LivePinFeedItem.new),
          )
        : const <HeroFeedItem>[];

    final legendItems = enabled.contains(HeroPinCategory.cityLegends)
        ? List<HeroFeedItem>.unmodifiable(
            sortLegendsChronological(legends).map(LegendFeedItem.new),
          )
        : const <HeroFeedItem>[];

    final cultureSpotItems = enabled.contains(HeroPinCategory.cultureSpots)
        ? List<HeroFeedItem>.unmodifiable(
            sortCultureSpots(cultureSpots).map(CultureSpotFeedItem.new),
          )
        : const <HeroFeedItem>[];

    final djItems = enabled.contains(HeroPinCategory.topDjs)
        ? List<HeroFeedItem>.unmodifiable(
            sortTopDjs(topDjs).map(DjFeedItem.new),
          )
        : const <HeroFeedItem>[];

    final producerItems = enabled.contains(HeroPinCategory.topProducers)
        ? List<HeroFeedItem>.unmodifiable(
            sortTopProducers(topProducers).map(ProducerFeedItem.new),
          )
        : const <HeroFeedItem>[];

    return DeclutteredHeroBundle(
      Map<HeroPinCategory, HeroPinStack>.unmodifiable(
        <HeroPinCategory, HeroPinStack>{
          HeroPinCategory.liveCrime: HeroPinStack(
            category: HeroPinCategory.liveCrime,
            items: incidentItems,
          ),
          HeroPinCategory.hipHopMemorial: HeroPinStack(
            category: HeroPinCategory.hipHopMemorial,
            items: memorialItems,
          ),
          HeroPinCategory.indieStream: HeroPinStack(
            category: HeroPinCategory.indieStream,
            items: trackItems,
          ),
          HeroPinCategory.livePins: HeroPinStack(
            category: HeroPinCategory.livePins,
            items: livePinItems,
          ),
          HeroPinCategory.cityLegends: HeroPinStack(
            category: HeroPinCategory.cityLegends,
            items: legendItems,
          ),
          HeroPinCategory.cultureSpots: HeroPinStack(
            category: HeroPinCategory.cultureSpots,
            items: cultureSpotItems,
          ),
          HeroPinCategory.topDjs: HeroPinStack(
            category: HeroPinCategory.topDjs,
            items: djItems,
          ),
          HeroPinCategory.topProducers: HeroPinStack(
            category: HeroPinCategory.topProducers,
            items: producerItems,
          ),
        },
      ),
    );
  }

  /// Always contains all [HeroPinCategory] keys.
  final Map<HeroPinCategory, HeroPinStack> stacks;

  HeroPinStack stackFor(HeroPinCategory category) =>
      stacks[category] ??
      HeroPinStack(category: category, items: const <HeroFeedItem>[]);

  /// Enabled and non-empty stacks in [HeroPinCategory.displayOrder].
  List<HeroPinStack> get visibleStacks => HeroPinCategory.displayOrder
      .map(stackFor)
      .where((stack) => !stack.isEmpty)
      .toList(growable: false);

  int get heroPinCount => visibleStacks.length;
}

/// Top-level convenience builder forwarding to [DeclutteredHeroBundle.build]
/// with strict [MapCategoryMode] zero-bleed isolation (defaults to
/// [MapCategoryMode.hipHop]).
DeclutteredHeroBundle buildDeclutteredHeroBundle({
  Iterable<Incident> incidents = const <Incident>[],
  Iterable<HipHopMemorial> memorials = const <HipHopMemorial>[],
  Iterable<TrackFeedItem> tracks = const <TrackFeedItem>[],
  Iterable<LivePin> livePins = const <LivePin>[],
  Iterable<RootsArtist> legends = const <RootsArtist>[],
  Iterable<CultureSpot> cultureSpots = const <CultureSpot>[],
  Iterable<HipHopDj> topDjs = const <HipHopDj>[],
  Iterable<HipHopProducer> topProducers = const <HipHopProducer>[],
  Set<String> blockedUserIds = const <String>{},
  MapCategoryMode categoryMode = MapCategoryMode.hipHop,
  Set<HeroPinCategory> enabledCategories = const <HeroPinCategory>{
    HeroPinCategory.liveCrime,
    HeroPinCategory.hipHopMemorial,
    HeroPinCategory.indieStream,
    HeroPinCategory.livePins,
    HeroPinCategory.cityLegends,
    HeroPinCategory.cultureSpots,
    HeroPinCategory.topDjs,
    HeroPinCategory.topProducers,
  },
}) {
  return DeclutteredHeroBundle.build(
    incidents: incidents,
    memorials: memorials,
    tracks: tracks,
    livePins: livePins,
    legends: legends,
    cultureSpots: cultureSpots,
    topDjs: topDjs,
    topProducers: topProducers,
    blockedUserIds: blockedUserIds,
    categoryMode: categoryMode,
    enabledCategories: enabledCategories,
  );
}
