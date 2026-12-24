import 'dart:math' as math;

import 'package:crime_maps/features/community/domain/community_models.dart';
import 'package:crime_maps/features/geo_radio/domain/track_model.dart';
import 'package:crime_maps/features/incidents/domain/incident_model.dart';
import 'package:crime_maps/features/incidents/domain/incident_repository.dart';
import 'package:crime_maps/features/map/domain/decluttered_pin_feed.dart';
import 'package:crime_maps/features/map/domain/hero_pin_layout.dart';
import 'package:crime_maps/features/map/domain/map_interest.dart';
import 'package:crime_maps/features/memorials/data/curated_memorial_repository.dart';
import 'package:crime_maps/features/memorials/domain/memorial_model.dart';
import 'package:flutter_test/flutter_test.dart';

Incident _makeIncident({
  required String id,
  required DateTime occurredAt,
  IncidentSeverity severity = IncidentSeverity.medium,
  DateTime? bookingDate,
  String? bookingPhotoUrl,
  bool redacted = false,
  double lat = 33.7490,
  double lng = -84.3880,
}) {
  return Incident(
    id: id,
    title: 'Incident $id',
    category: IncidentCategory.violent,
    severity: severity,
    address: '100 Main St',
    placeName: 'Midtown',
    placeType: 'street',
    geo: GeoCoordinate(latitude: lat, longitude: lng, geohash: 'dn5bp'),
    citySlug: 'atlanta',
    cityName: 'Atlanta',
    stateCode: 'GA',
    occurredAt: occurredAt,
    sourceAgency: 'APD',
    allegedOffender: bookingDate == null
        ? null
        : AllegedOffender(
            name: 'Subject $id',
            bookingPhotoUrl: bookingPhotoUrl,
            charges: const <String>['Charge A'],
            bookingDate: bookingDate,
            sourceAgency: 'Fulton County Sheriff',
            disclaimer: 'Presumed innocent.',
            expiresAt: bookingDate.add(const Duration(days: 30)),
            redacted: redacted,
          ),
  );
}

HipHopMemorial _makeMemorial({
  required String id,
  required String artistName,
  required String dateLabel,
  String citySlug = 'atlanta',
  String stateCode = 'GA',
  double lat = 33.7490,
  double lng = -84.3880,
}) {
  return HipHopMemorial(
    id: id,
    artistName: artistName,
    subtitle: '$artistName Memorial',
    dateLabel: dateLabel,
    cityName: 'Atlanta',
    citySlug: citySlug,
    stateCode: stateCode,
    region: MemorialRegion.south,
    landmarkName: 'Landmark $id',
    address: '100 Memorial Way',
    latitude: lat,
    longitude: lng,
    summary: 'Documentary summary for $artistName.',
    sourceCitation: 'Public Archive',
  );
}

IndieTrack _makeTrack({
  required String id,
  required DateTime signedAt,
  DateTime? boostedUntil,
  String citySlug = 'atlanta',
  String stateCode = 'GA',
}) {
  return IndieTrack(
    id: id,
    artistId: 'artist-$id',
    artistName: 'Artist $id',
    title: 'Track $id',
    genre: 'Hip-Hop',
    audioUrl: 'https://example.com/$id.mp3',
    coverArtUrl: 'https://example.com/$id.jpg',
    durationSec: 180,
    citySlug: citySlug,
    cityName: 'Atlanta',
    stateCode: stateCode,
    zipCode: '30308',
    boostedUntil: boostedUntil,
    rightsWarranty: RightsWarranty(
      owns100Percent: true,
      signedName: 'Artist $id',
      signedAt: signedAt,
      version: '1.0',
    ),
  );
}

LivePin _makeLivePin({
  required String id,
  required DateTime createdAt,
  required DateTime lastActivityAt,
  String creatorUid = 'user-1',
  bool isRedacted = false,
  String cityKey = 'atlanta',
  double lat = 33.7490,
  double lng = -84.3880,
}) {
  return LivePin(
    id: id,
    targetType: LivePinTargetType.incident,
    targetId: 'target-$id',
    title: 'Live Pin $id',
    subtitle: 'Subtitle $id',
    cityKey: cityKey,
    lat: lat,
    lng: lng,
    creatorUid: creatorUid,
    creatorName: 'Creator $creatorUid',
    initialComment: 'Initial comment',
    createdAt: createdAt,
    lastActivityAt: lastActivityAt,
    isRedacted: isRedacted,
  );
}

double _scaledDist(HeroPinPlacement a, HeroPinPlacement b) {
  final avgLat = (a.displayLat + b.displayLat) * 0.5;
  final cosLat = math.max(0.25, math.cos(avgLat * math.pi / 180.0).abs());
  final dLat = a.displayLat - b.displayLat;
  final dLng = (a.displayLng - b.displayLng) * cosLat;
  return math.sqrt(dLat * dLat + dLng * dLng);
}

void main() {
  group('HeroPinCategory & ExactLocationFocus', () {
    test('category metadata and heroMarkerId match contract', () {
      expect(HeroPinCategory.displayOrder, const <HeroPinCategory>[
        HeroPinCategory.liveCrime,
        HeroPinCategory.hipHopMemorial,
        HeroPinCategory.indieStream,
        HeroPinCategory.livePins,
        HeroPinCategory.cityLegends,
        HeroPinCategory.cultureSpots,
        HeroPinCategory.topDjs,
        HeroPinCategory.topProducers,
      ]);

      expect(HeroPinCategory.liveCrime.heroMarkerId, 'hero_live_crime');
      expect(
        HeroPinCategory.liveCrime.interest,
        MapInterest.mugshotsArrests,
      );
      expect(HeroPinCategory.liveCrime.accentArgb, 0xFFEF4444);
      expect(HeroPinCategory.liveCrime.markerZIndex, 13);

      expect(
        HeroPinCategory.hipHopMemorial.heroMarkerId,
        'hero_hip_hop_memorial',
      );
      expect(
        HeroPinCategory.hipHopMemorial.interest,
        MapInterest.hipHopMemorials,
      );
      expect(HeroPinCategory.hipHopMemorial.accentArgb, 0xFFF59E0B);
      expect(HeroPinCategory.hipHopMemorial.markerZIndex, 12);

      expect(HeroPinCategory.indieStream.heroMarkerId, 'hero_indie_stream');
      expect(HeroPinCategory.indieStream.interest, MapInterest.creatorPins);
      expect(HeroPinCategory.indieStream.accentArgb, 0xFF22D3EE);
      expect(HeroPinCategory.indieStream.secondaryArgb, 0xFFEC4899);
      expect(HeroPinCategory.indieStream.markerZIndex, 14);

      expect(HeroPinCategory.livePins.heroMarkerId, 'hero_live_pins');
      expect(
        HeroPinCategory.livePins.interest,
        MapInterest.livePinsCommunity,
      );
      expect(HeroPinCategory.livePins.markerZIndex, 11);

      expect(HeroPinCategory.cityLegends.heroMarkerId, 'hero_city_legends');
      expect(
        HeroPinCategory.cityLegends.interest,
        MapInterest.hipHopMemorials,
      );
      expect(HeroPinCategory.cityLegends.accentArgb, 0xFF06B6D4);
      expect(HeroPinCategory.cityLegends.secondaryArgb, 0xFFF59E0B);
      expect(HeroPinCategory.cityLegends.markerZIndex, 15);
      expect(HeroPinCategory.cityLegends.label, 'Top 20 Rappers');

      expect(HeroPinCategory.cultureSpots.heroMarkerId, 'hero_culture_spots');
      expect(HeroPinCategory.cultureSpots.label, 'Culture Spots');
      expect(HeroPinCategory.cultureSpots.markerZIndex, 10);

      expect(HeroPinCategory.topDjs.heroMarkerId, 'hero_top_djs');
      expect(HeroPinCategory.topDjs.label, 'Top 20 DJs');
      expect(HeroPinCategory.topDjs.accentArgb, 0xFF8B5CF6);
      expect(HeroPinCategory.topDjs.accentHex, '#8B5CF6');
      expect(HeroPinCategory.topDjs.secondaryArgb, 0xFF06B6D4);
      expect(HeroPinCategory.topDjs.markerZIndex, 15);

      expect(HeroPinCategory.topProducers.heroMarkerId, 'hero_top_producers');
      expect(HeroPinCategory.topProducers.label, 'Top 20 Producers');
      expect(HeroPinCategory.topProducers.accentArgb, 0xFFF59E0B);
      expect(HeroPinCategory.topProducers.accentHex, '#F59E0B');
      expect(HeroPinCategory.topProducers.secondaryArgb, 0xFFFB923C);
      expect(HeroPinCategory.topProducers.markerZIndex, 15);
    });

    test('ExactLocationFocus value equality, hashCode, copyWith, toString', () {
      const focusA = ExactLocationFocus(
        category: HeroPinCategory.liveCrime,
        itemId: 'inc-1',
        title: 'Title',
        subtitle: 'Sub',
        lat: 33.75,
        lng: -84.39,
        initialFeedIndex: 1,
      );
      const focusB = ExactLocationFocus(
        category: HeroPinCategory.liveCrime,
        itemId: 'inc-1',
        title: 'Title',
        subtitle: 'Sub',
        lat: 33.75,
        lng: -84.39,
        initialFeedIndex: 1,
      );
      final focusC = focusA.copyWith(initialFeedIndex: 3);

      expect(focusA, equals(focusB));
      expect(focusA.hashCode, equals(focusB.hashCode));
      expect(focusC.initialFeedIndex, 3);
      expect(focusC.itemId, 'inc-1');
      expect(focusA, isNot(equals(focusC)));
      expect(focusA.toString(), contains('inc-1'));
    });

    test('formatStackCount handles <1, 1..99, and 100+', () {
      expect(formatStackCount(-5), '1');
      expect(formatStackCount(0), '1');
      expect(formatStackCount(1), '1');
      expect(formatStackCount(47), '47');
      expect(formatStackCount(99), '99');
      expect(formatStackCount(100), '99+');
      expect(formatStackCount(450), '99+');
    });
  });

  group('Memorial date parsing & chronological sorting', () {
    test('parses all 130 real HipHopMemorial seed dateLabels non-null', () async {
      final memorials = await CuratedMemorialRepository().fetchMemorials();
      expect(memorials.length, 130);

      for (final m in memorials) {
        final parsed = parseMemorialDateLabel(m.dateLabel);
        expect(
          parsed,
          isNotNull,
          reason: 'Failed to parse "${m.dateLabel}" for ${m.id}',
        );
      }

      final sorted = sortMemorialsChronological(memorials);
      expect(sorted.length, memorials.length);
      for (var i = 0; i < sorted.length - 1; i++) {
        final cur = parseMemorialDateLabel(sorted[i].dateLabel)!;
        final next = parseMemorialDateLabel(sorted[i + 1].dateLabel)!;
        expect(
          cur.isBefore(next),
          isFalse,
          reason:
              '${sorted[i].id} (${sorted[i].dateLabel}) should not be older than ${sorted[i + 1].id} (${sorted[i + 1].dateLabel})',
        );
      }
      // Rich Homie Quan (Sep 5, 2024) is the newest in the seed catalog.
      expect(sorted.first.dateLabel, 'Sep 5, 2024');
    });

    test('lenient date parser handles all documented formats and invalid inputs',
        () {
      expect(parseMemorialDateLabel('Sep 13, 1996'), DateTime.utc(1996, 9, 13));
      expect(
        parseMemorialDateLabel('Sept 13, 1996'),
        DateTime.utc(1996, 9, 13),
      );
      expect(
        parseMemorialDateLabel('September 13, 1996'),
        DateTime.utc(1996, 9, 13),
      );
      expect(parseMemorialDateLabel('Sep 13 1996'), DateTime.utc(1996, 9, 13));
      expect(parseMemorialDateLabel('Sep 1996'), DateTime.utc(1996, 9, 1));
      expect(
        parseMemorialDateLabel('September 1996'),
        DateTime.utc(1996, 9, 1),
      );
      expect(parseMemorialDateLabel('1996'), DateTime.utc(1996, 1, 1));
      expect(parseMemorialDateLabel('1996-09-13'), DateTime.utc(1996, 9, 13));
      expect(parseMemorialDateLabel('  jun 18, 2018  '),
          DateTime.utc(2018, 6, 18));

      expect(parseMemorialDateLabel(''), isNull);
      expect(parseMemorialDateLabel('Unknown'), isNull);
      expect(parseMemorialDateLabel('Foo 13, 1996'), isNull);
      expect(parseMemorialDateLabel('Feb 30, 2020'), isNull);
      expect(parseMemorialDateLabel('Sep 32, 1996'), isNull);
    });

    test('memorial sorter places unparseable last and ties by artistName then id',
        () {
      final list = <HipHopMemorial>[
        _makeMemorial(id: 'm-bad', artistName: 'Alpha', dateLabel: 'TBD'),
        _makeMemorial(
          id: 'm-tie-2',
          artistName: 'beta',
          dateLabel: 'Nov 1, 2022',
        ),
        _makeMemorial(
          id: 'm-tie-1',
          artistName: 'Alpha',
          dateLabel: 'Nov 1, 2022',
        ),
        _makeMemorial(
          id: 'm-tie-3',
          artistName: 'Alpha',
          dateLabel: 'Nov 1, 2022',
        ),
        _makeMemorial(
          id: 'm-newest',
          artistName: 'Zed',
          dateLabel: '2024',
        ),
      ];

      final sorted = sortMemorialsChronological(list);
      expect(
        sorted.map((m) => m.id).toList(),
        <String>['m-newest', 'm-tie-1', 'm-tie-3', 'm-tie-2', 'm-bad'],
      );
      expect(() => sorted.add(list.first), throwsUnsupportedError);
    });
  });

  group('Incident, Track, LivePin & Generic chronological sorters', () {
    test('sortIncidentsChronological orders newest bookingDate/occurredAt and tie-breaks',
        () {
      final base = DateTime.utc(2026, 12, 10, 12, 0);
      final input = <Incident>[
        _makeIncident(
          id: 'inc-low-nomug',
          occurredAt: base,
          severity: IncidentSeverity.critical,
        ),
        _makeIncident(
          id: 'inc-mug-low',
          occurredAt: base.subtract(const Duration(days: 5)),
          bookingDate: base,
          bookingPhotoUrl: 'https://example.com/mug.jpg',
          severity: IncidentSeverity.low,
        ),
        _makeIncident(
          id: 'inc-mug-high-b',
          occurredAt: base.subtract(const Duration(days: 5)),
          bookingDate: base,
          bookingPhotoUrl: 'https://example.com/mug2.jpg',
          severity: IncidentSeverity.high,
        ),
        _makeIncident(
          id: 'inc-mug-high-a',
          occurredAt: base.subtract(const Duration(days: 5)),
          bookingDate: base,
          bookingPhotoUrl: 'https://example.com/mug3.jpg',
          severity: IncidentSeverity.high,
        ),
        _makeIncident(
          id: 'inc-redacted',
          occurredAt: base,
          bookingDate: base,
          bookingPhotoUrl: 'https://example.com/mug4.jpg',
          redacted: true,
          severity: IncidentSeverity.critical,
        ),
        _makeIncident(
          id: 'inc-newest',
          occurredAt: base.add(const Duration(hours: 2)),
        ),
      ];

      final sorted = sortIncidentsChronological(input);
      expect(sorted.map((e) => e.id).toList(), <String>[
        'inc-newest',
        'inc-mug-high-a',
        'inc-mug-high-b',
        'inc-mug-low',
        'inc-low-nomug',
        'inc-redacted',
      ]);
      // Input list not mutated.
      expect(input.first.id, 'inc-low-nomug');
    });

    test('sortTracksChronological orders signedAt desc, boostedUntil desc, id asc',
        () {
      final t0 = DateTime.utc(2026, 12, 1, 10);
      final input = <IndieTrack>[
        _makeTrack(id: 'trk-b', signedAt: t0),
        _makeTrack(
          id: 'trk-boost-old',
          signedAt: t0,
          boostedUntil: t0.add(const Duration(days: 1)),
        ),
        _makeTrack(
          id: 'trk-boost-new',
          signedAt: t0,
          boostedUntil: t0.add(const Duration(days: 3)),
        ),
        _makeTrack(id: 'trk-a', signedAt: t0),
        _makeTrack(
          id: 'trk-newest',
          signedAt: t0.add(const Duration(hours: 6)),
        ),
      ];

      final sorted = sortTracksChronological(input);
      expect(sorted.map((e) => e.id).toList(), <String>[
        'trk-newest',
        'trk-boost-new',
        'trk-boost-old',
        'trk-a',
        'trk-b',
      ]);
    });

    test('sortLivePinsChronological orders createdAt desc, lastActivityAt desc, id asc',
        () {
      final t0 = DateTime.utc(2026, 12, 5, 8);
      final input = <LivePin>[
        _makeLivePin(
          id: 'lp-b',
          createdAt: t0,
          lastActivityAt: t0.add(const Duration(minutes: 5)),
        ),
        _makeLivePin(
          id: 'lp-a',
          createdAt: t0,
          lastActivityAt: t0.add(const Duration(minutes: 5)),
        ),
        _makeLivePin(
          id: 'lp-active',
          createdAt: t0,
          lastActivityAt: t0.add(const Duration(minutes: 20)),
        ),
        _makeLivePin(
          id: 'lp-newest',
          createdAt: t0.add(const Duration(hours: 1)),
          lastActivityAt: t0.add(const Duration(hours: 1)),
        ),
      ];

      final sorted = sortLivePinsChronological(input);
      expect(sorted.map((e) => e.id).toList(), <String>[
        'lp-newest',
        'lp-active',
        'lp-a',
        'lp-b',
      ]);
    });

    test('sortFeedItemsChronological & empty/single list handling', () {
      expect(sortIncidentsChronological(const <Incident>[]), isEmpty);
      expect(sortMemorialsChronological(const <HipHopMemorial>[]), isEmpty);
      expect(sortTracksChronological(const <IndieTrack>[]), isEmpty);
      expect(sortLivePinsChronological(const <LivePin>[]), isEmpty);
      expect(sortFeedItemsChronological(const <HeroFeedItem>[]), isEmpty);

      final single = _makeIncident(
        id: 'only',
        occurredAt: DateTime.utc(2026, 12, 1),
      );
      expect(sortIncidentsChronological(<Incident>[single]).single.id, 'only');

      final items = <HeroFeedItem>[
        MemorialFeedItem(
          _makeMemorial(id: 'm-null', artistName: 'X', dateLabel: 'unknown'),
        ),
        LivePinFeedItem(
          _makeLivePin(
            id: 'lp-1',
            createdAt: DateTime.utc(2026, 12, 2),
            lastActivityAt: DateTime.utc(2026, 12, 2),
          ),
        ),
        IncidentFeedItem(single),
      ];
      final sorted = sortFeedItemsChronological(items);
      expect(
        sorted.map((e) => e.id).toList(),
        <String>['lp-1', 'only', 'm-null'],
      );
    });
  });

  group('HeroScope, HeroPinStack, and DeclutteredHeroBundle', () {
    test('HeroScope filters memorial, track, and livePin across city/state/area',
        () {
      const cityScope = HeroScope(
        scope: MapScope.city,
        activeCitySlug: 'atlanta',
        activeStateCode: 'GA',
        centerLat: 33.7490,
        centerLng: -84.3880,
      );
      const stateScope = HeroScope(
        scope: MapScope.state,
        activeCitySlug: 'atlanta',
        activeStateCode: 'ga',
        centerLat: 33.7490,
        centerLng: -84.3880,
      );
      const areaScope = HeroScope(
        scope: MapScope.area,
        activeCitySlug: 'atlanta',
        activeStateCode: 'GA',
        centerLat: 33.7490,
        centerLng: -84.3880,
      );

      final atlMemorial = _makeMemorial(
        id: 'm-atl',
        artistName: 'Atl',
        dateLabel: 'Jan 1, 2020',
        citySlug: 'atlanta',
        stateCode: 'GA',
        lat: 33.7500,
        lng: -84.3890,
      );
      final savMemorial = _makeMemorial(
        id: 'm-sav',
        artistName: 'Sav',
        dateLabel: 'Jan 1, 2020',
        citySlug: 'savannah',
        stateCode: 'GA',
        lat: 32.0809,
        lng: -81.0912,
      );
      final nycMemorial = _makeMemorial(
        id: 'm-nyc',
        artistName: 'NYC',
        dateLabel: 'Jan 1, 2020',
        citySlug: 'new_york',
        stateCode: 'NY',
        lat: 40.7128,
        lng: -74.0060,
      );

      expect(cityScope.includesMemorial(atlMemorial), isTrue);
      expect(cityScope.includesMemorial(savMemorial), isFalse);
      expect(stateScope.includesMemorial(savMemorial), isTrue);
      expect(stateScope.includesMemorial(nycMemorial), isFalse);
      expect(areaScope.includesMemorial(atlMemorial), isTrue);
      expect(areaScope.includesMemorial(savMemorial), isFalse);

      final atlTrack = TrackFeedItem(
        track: _makeTrack(
          id: 't-atl',
          signedAt: DateTime.utc(2026, 1, 1),
          citySlug: 'atlanta',
          stateCode: 'GA',
        ),
        lat: 33.7500,
        lng: -84.3890,
        cityLabel: 'Atlanta, GA',
      );
      final nycTrack = TrackFeedItem(
        track: _makeTrack(
          id: 't-nyc',
          signedAt: DateTime.utc(2026, 1, 1),
          citySlug: 'new_york',
          stateCode: 'NY',
        ),
        lat: 40.7128,
        lng: -74.0060,
        cityLabel: 'New York, NY',
      );
      expect(cityScope.includesTrack(atlTrack), isTrue);
      expect(cityScope.includesTrack(nycTrack), isFalse);
      expect(stateScope.includesTrack(atlTrack), isTrue);
      expect(areaScope.includesTrack(atlTrack), isTrue);

      final cityKeyPin = _makeLivePin(
        id: 'p-key',
        createdAt: DateTime.utc(2026, 1, 1),
        lastActivityAt: DateTime.utc(2026, 1, 1),
        cityKey: 'atlanta_ga',
        lat: 34.5, // outside 40km, matched by normalized cityKey startsWith
        lng: -85.0,
      );
      final nearbyPin = _makeLivePin(
        id: 'p-near',
        createdAt: DateTime.utc(2026, 1, 1),
        lastActivityAt: DateTime.utc(2026, 1, 1),
        cityKey: 'midtown',
        lat: 33.7600,
        lng: -84.3900,
      );
      final farPin = _makeLivePin(
        id: 'p-far',
        createdAt: DateTime.utc(2026, 1, 1),
        lastActivityAt: DateTime.utc(2026, 1, 1),
        cityKey: 'miami',
        lat: 25.7617,
        lng: -80.1918,
      );
      expect(cityScope.includesLivePin(cityKeyPin), isTrue);
      expect(cityScope.includesLivePin(nearbyPin), isTrue);
      expect(cityScope.includesLivePin(farPin), isFalse);
      expect(stateScope.includesLivePin(nearbyPin), isTrue);
      expect(stateScope.includesLivePin(farPin), isFalse);
      expect(areaScope.includesLivePin(nearbyPin), isTrue);
      expect(areaScope.includesLivePin(cityKeyPin), isFalse);
    });

    test(
        'DeclutteredHeroBundle filters blocked/redacted, respects toggles and MapCategoryMode',
        () {
      final t0 = DateTime.utc(2026, 12, 10, 12);
      final crimeBundle = DeclutteredHeroBundle.build(
        incidents: <Incident>[
          _makeIncident(id: 'inc-old', occurredAt: t0),
          _makeIncident(
            id: 'inc-new',
            occurredAt: t0.add(const Duration(hours: 3)),
          ),
        ],
        memorials: <HipHopMemorial>[
          _makeMemorial(
            id: 'mem-1',
            artistName: 'A',
            dateLabel: 'Sep 5, 2024',
          ),
        ],
        tracks: <TrackFeedItem>[
          TrackFeedItem(
            track: _makeTrack(id: 'trk-1', signedAt: t0),
            lat: 33.75,
            lng: -84.39,
            cityLabel: 'Atlanta, GA',
          ),
        ],
        livePins: <LivePin>[
          _makeLivePin(
            id: 'lp-redacted',
            createdAt: t0.add(const Duration(days: 1)),
            lastActivityAt: t0.add(const Duration(days: 1)),
            isRedacted: true,
          ),
          _makeLivePin(
            id: 'lp-blocked',
            createdAt: t0.add(const Duration(days: 1)),
            lastActivityAt: t0.add(const Duration(days: 1)),
            creatorUid: 'bad-actor',
          ),
          _makeLivePin(
            id: 'lp-good',
            createdAt: t0,
            lastActivityAt: t0,
            creatorUid: 'good-user',
          ),
        ],
        blockedUserIds: const <String>{'bad-actor'},
        categoryMode: MapCategoryMode.crime,
        enabledCategories: const <HeroPinCategory>{
          HeroPinCategory.liveCrime,
          HeroPinCategory.hipHopMemorial,
          HeroPinCategory.livePins,
        },
      );

      expect(crimeBundle.stacks.length, 8);
      expect(crimeBundle.heroPinCount, 2);
      expect(
        crimeBundle.visibleStacks.map((s) => s.category).toList(),
        const <HeroPinCategory>[
          HeroPinCategory.liveCrime,
          HeroPinCategory.livePins,
        ],
      );
      expect(crimeBundle.stackFor(HeroPinCategory.hipHopMemorial).isEmpty, isTrue);
      expect(crimeBundle.stackFor(HeroPinCategory.indieStream).isEmpty, isTrue);
      expect(crimeBundle.stackFor(HeroPinCategory.liveCrime).hero?.id, 'inc-new');
      expect(crimeBundle.stackFor(HeroPinCategory.liveCrime).totalCount, 2);
      expect(crimeBundle.stackFor(HeroPinCategory.liveCrime).stackBadgeLabel, '2');
      expect(crimeBundle.stackFor(HeroPinCategory.livePins).totalCount, 1);
      expect(crimeBundle.stackFor(HeroPinCategory.livePins).hero?.id, 'lp-good');

      final stack = crimeBundle.stackFor(HeroPinCategory.liveCrime);
      final focusExisting = stack.items[1].toExactLocationFocus(1);
      expect(stack.resolveFocusIndex(focusExisting), 1);

      const focusRemoved = ExactLocationFocus(
        category: HeroPinCategory.liveCrime,
        itemId: 'deleted-id',
        title: 'Gone',
        subtitle: 'Gone',
        lat: 33.75,
        lng: -84.39,
        initialFeedIndex: 99,
      );
      expect(stack.resolveFocusIndex(focusRemoved), 1);
    });
  });

  group('hero_pin_layout', () {
    test('heroSeparationDegreesForZoom floors at 0.0025 and scales with zoom', () {
      expect(heroSeparationDegreesForZoom(20), 0.0025);
      expect(heroSeparationDegreesForZoom(16), 0.0025);
      expect(heroSeparationDegreesForZoom(12), closeTo(90.0 / 4096.0, 1e-9));
      expect(heroSeparationDegreesForZoom(6), closeTo(90.0 / 64.0, 1e-9));
      expect(heroSeparationDegreesForZoom(double.nan), 0.0025);
    });

    test('empty and non-overlapping heroes keep exact coordinates', () {
      expect(layoutHeroPins(const <HeroFeedItem>[]), isEmpty);

      final items = <HeroFeedItem>[
        IncidentFeedItem(
          _makeIncident(
            id: 'i1',
            occurredAt: DateTime.utc(2026, 1, 1),
            lat: 33.7490,
            lng: -84.3880,
          ),
        ),
        MemorialFeedItem(
          _makeMemorial(
            id: 'm1',
            artistName: 'Tupac',
            dateLabel: 'Sep 13, 1996',
            lat: 36.1147,
            lng: -115.1636,
          ),
        ),
      ];

      final placements = layoutHeroPins(items);
      expect(placements.length, 2);
      for (final p in placements) {
        expect(p.isDisplaced, isFalse);
        expect(p.displayLat, p.exactLat);
        expect(p.displayLng, p.exactLng);
      }
    });

    test('separates 2, 3, and 4 colocated heroes deterministically >= minSep', () {
      const lat = 33.7490;
      const lng = -84.3880;
      final t0 = DateTime.utc(2026, 1, 1);

      final four = <HeroFeedItem>[
        LivePinFeedItem(
          _makeLivePin(
            id: 'lp1',
            createdAt: t0,
            lastActivityAt: t0,
            lat: lat,
            lng: lng,
          ),
        ),
        TrackFeedItem(
          track: _makeTrack(id: 'trk1', signedAt: t0),
          lat: lat,
          lng: lng,
          cityLabel: 'Atlanta, GA',
        ),
        MemorialFeedItem(
          _makeMemorial(
            id: 'mem1',
            artistName: 'Artist',
            dateLabel: '2020',
            lat: lat,
            lng: lng,
          ),
        ),
        IncidentFeedItem(
          _makeIncident(id: 'inc1', occurredAt: t0, lat: lat, lng: lng),
        ),
      ];

      for (final subsetSize in <int>[2, 3, 4]) {
        final subset = four.take(subsetSize).toList();
        final reversed = subset.reversed.toList();
        const minSep = 0.01;

        final a = layoutHeroPins(subset, minSeparationDegrees: minSep);
        final b = layoutHeroPins(reversed, minSeparationDegrees: minSep);

        expect(a.length, subsetSize);
        // Deterministic & order-independent in displayOrder.
        for (var i = 0; i < subsetSize; i++) {
          expect(a[i].category, b[i].category);
          expect(a[i].displayLat, closeTo(b[i].displayLat, 1e-12));
          expect(a[i].displayLng, closeTo(b[i].displayLng, 1e-12));
          expect(a[i].exactLat, lat);
          expect(a[i].exactLng, lng);
          expect(a[i].isDisplaced, isTrue);
        }

        // All pairs separated by at least minSep.
        for (var i = 0; i < subsetSize; i++) {
          for (var j = i + 1; j < subsetSize; j++) {
            expect(
              _scaledDist(a[i], a[j]),
              greaterThanOrEqualTo(minSep - 1e-9),
            );
          }
        }
      }
    });

    test('high-latitude cos(lat) clamp prevents extreme longitude blowup', () {
      final t0 = DateTime.utc(2026, 1, 1);
      final items = <HeroFeedItem>[
        IncidentFeedItem(
          _makeIncident(id: 'i1', occurredAt: t0, lat: 89.0, lng: 10.0),
        ),
        MemorialFeedItem(
          _makeMemorial(
            id: 'm1',
            artistName: 'Pole',
            dateLabel: '2020',
            lat: 89.0,
            lng: 10.0,
          ),
        ),
      ];

      final placements = layoutHeroPins(items, minSeparationDegrees: 0.004);
      final east = placements
          .firstWhere((p) => p.category == HeroPinCategory.hipHopMemorial);
      // 0.75 * 0.004 / 0.25 = 0.012
      expect(east.displayLng - 10.0, closeTo(0.012, 1e-9));
    });
  });
}
