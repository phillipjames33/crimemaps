import 'package:crime_maps/features/roots_streams/data/curated_roots_catalog.dart';
import 'package:crime_maps/features/top_djs/data/curated_top_djs_repository.dart';
import 'package:crime_maps/features/top_djs/domain/hiphop_dj_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const expectedTop10Cities = <String>[
    'atlanta',
    'new_york',
    'chicago',
    'los_angeles',
    'detroit',
    'memphis',
    'houston',
    'dallas',
    'miami',
    'philadelphia',
  ];

  const cityBounds = <String, ({double minLat, double maxLat, double minLng, double maxLng})>{
    'atlanta': (minLat: 33.63, maxLat: 33.90, minLng: -84.55, maxLng: -84.28),
    'new_york': (minLat: 40.57, maxLat: 40.90, minLng: -74.05, maxLng: -73.73),
    'chicago': (minLat: 41.68, maxLat: 42.02, minLng: -87.80, maxLng: -87.52),
    'los_angeles': (minLat: 33.76, maxLat: 34.26, minLng: -118.52, maxLng: -118.14),
    'detroit': (minLat: 42.26, maxLat: 42.45, minLng: -83.28, maxLng: -82.92),
    'memphis': (minLat: 34.99, maxLat: 35.25, minLng: -90.12, maxLng: -89.78),
    'houston': (minLat: 29.58, maxLat: 29.96, minLng: -95.62, maxLng: -95.18),
    'dallas': (minLat: 32.62, maxLat: 32.98, minLng: -97.00, maxLng: -96.60),
    'miami': (minLat: 25.66, maxLat: 26.05, minLng: -80.35, maxLng: -80.11),
    'philadelphia': (minLat: 39.88, maxLat: 40.10, minLng: -75.28, maxLng: -75.02),
  };

  const expectedTop5Names = <String, List<String>>{
    'atlanta': <String>['DJ Drama', 'DJ Toomp', 'DJ Scream', 'DJ Esco', 'Greg Street'],
    'new_york': <String>['DJ Kool Herc', 'Grandmaster Flash', 'DJ Premier', 'Funkmaster Flex', 'Kid Capri'],
    'chicago': <String>['DJ Timbuck2', 'DJ Pharris', 'DJ Victoriouz', 'DJ Rashad', 'DJ L'],
    'los_angeles': <String>['Dr. Dre', 'DJ Quik', 'DJ Mustard', 'DJ Yella', 'The Alchemist'],
    'detroit': <String>['J Dilla', 'DJ House Shoes', 'DJ Butter', 'DJ Dez', 'DJ Godfather'],
    'memphis': <String>['DJ Paul', 'Juicy J', 'DJ Spanish Fly', 'DJ Squeeky', 'DJ Zirk'],
    'houston': <String>['DJ Screw', 'OG Ron C', 'Michael "5000" Watts', 'DJ Mr. Rogers', 'DJ Chose'],
    'dallas': <String>['DJ Spinderella', 'DJ Bay Bay', 'DJ Drop', 'DJ Kayotik', 'DJ Poizon Ivy'],
    'miami': <String>['DJ Khaled', 'Mr. Mixx', 'DJ Craze', 'DJ Laz', 'DJ Irie'],
    'philadelphia': <String>['DJ Jazzy Jeff', 'DJ Cash Money', 'Questlove', 'DJ Cosmic Kev', 'DJ Diamond Kuts'],
  };

  group('DjSpecialty pure-Dart contract', () {
    test('exposes labels, wire values, accent ARGB colors, and safe parsing', () {
      expect(DjSpecialty.values.length, 6);
      for (final specialty in DjSpecialty.values) {
        expect(specialty.label.trim(), isNotEmpty);
        expect(specialty.shortLabel.trim(), isNotEmpty);
        expect(specialty.wireValue.trim(), isNotEmpty);
        expect(specialty.accentHex, startsWith('#'));
        expect((specialty.accentArgb >> 24) & 0xFF, 0xFF);
        expect(DjSpecialty.fromWireValue(specialty.wireValue), specialty);
        expect(DjSpecialty.tryParse(specialty.name), specialty);
      }

      expect(DjSpecialty.fromWireValue('chopped_and_screwed'), DjSpecialty.choppedScrewed);
      expect(DjSpecialty.fromWireValue('turntablist'), DjSpecialty.battleTurntablist);
      expect(DjSpecialty.tryParse('unknown_specialty'), isNull);
      expect(() => DjSpecialty.fromWireValue('invalid'), throwsArgumentError);
    });
  });

  group('CuratedTopDjsRepository integrity (200 DJs across 10 cities)', () {
    test('contains exactly 200 unique DJs, 20 per city, strictly ranked #1..#20', () {
      expect(CuratedTopDjsRepository.top10CitySlugs, expectedTop10Cities);

      final allDjs = CuratedTopDjsRepository.getAllDjs();
      expect(allDjs.length, 200);

      final seenIds = <String>{};
      final seenNames = <String>{};
      final validMbids = CuratedRootsCatalog.artistsByMbid.keys.toSet();

      for (final dj in allDjs) {
        expect(seenIds.add(dj.id), isTrue, reason: 'Duplicate ID: ${dj.id}');
        expect(
          seenNames.add(dj.name.toLowerCase()),
          isTrue,
          reason: 'Duplicate DJ name: ${dj.name}',
        );
        expect(dj.citySlug, isIn(expectedTop10Cities));
        expect(dj.cityName.trim(), isNotEmpty);
        expect(dj.stateCode.trim(), hasLength(2));
        expect(dj.cityRank, inInclusiveRange(1, 20));
        expect(dj.neighborhood.trim(), isNotEmpty);
        expect(dj.knownFor.trim(), isNotEmpty);
        expect(dj.affiliations, isNotEmpty);
        expect(dj.eraLabel.trim(), isNotEmpty);
        expect(
          dj.bioSummary.trim().length,
          greaterThanOrEqualTo(45),
          reason: 'bioSummary too short for ${dj.id}',
        );

        final bounds = cityBounds[dj.citySlug]!;
        expect(
          dj.latitude,
          inInclusiveRange(bounds.minLat, bounds.maxLat),
          reason: 'Latitude out of ${dj.citySlug} bounds for ${dj.id}',
        );
        expect(
          dj.longitude,
          inInclusiveRange(bounds.minLng, bounds.maxLng),
          reason: 'Longitude out of ${dj.citySlug} bounds for ${dj.id}',
        );

        final url = dj.imageUrl.trim();
        final lowUrl = url.toLowerCase();
        expect(
          url.startsWith('https://'),
          isTrue,
          reason: 'Non-HTTPS imageUrl on ${dj.id}: $url',
        );
        for (final banned in const <String>[
          'special:filepath',
          '.svg',
          'signature',
          'autograph',
          'd41d8cd98f00b204e9800998ecf8427e',
          '/artist//',
          'placeholder',
        ]) {
          expect(
            lowUrl.contains(banned),
            isFalse,
            reason: 'Banned token "$banned" in imageUrl for ${dj.id}: $url',
          );
        }

        for (final mbid in dj.relatedArtistMbids) {
          expect(
            validMbids.contains(mbid),
            isTrue,
            reason: 'Unknown relatedArtistMbid "$mbid" on ${dj.id}',
          );
        }

        // JSON round-trip & value equality
        final roundTripped = HipHopDj.fromJson(dj.toJson());
        expect(roundTripped, equals(dj));
        expect(roundTripped.hashCode, equals(dj.hashCode));
        expect(CuratedTopDjsRepository.getDjById(dj.id), equals(dj));
      }

      for (final citySlug in expectedTop10Cities) {
        final cityDjs = CuratedTopDjsRepository.getTop20ForCity(citySlug);
        expect(cityDjs.length, 20, reason: 'Expected 20 DJs in $citySlug');
        expect(
          cityDjs.map((HipHopDj dj) => dj.cityRank).toList(),
          List<int>.generate(20, (int i) => i + 1),
          reason: 'Ranks must be strictly 1..20 sorted ASC in $citySlug',
        );

        final uniqueCoords = cityDjs
            .map((HipHopDj dj) => '${dj.latitude.toStringAsFixed(4)},${dj.longitude.toStringAsFixed(4)}')
            .toSet();
        expect(
          uniqueCoords.length,
          20,
          reason: 'Expected 20 distinct coordinates in $citySlug',
        );

        expect(
          cityDjs.take(5).map((HipHopDj dj) => dj.name).toList(),
          expectedTop5Names[citySlug],
          reason: 'Top 5 mismatch for $citySlug vs AppDistro backend parity',
        );
      }

      expect(CuratedTopDjsRepository.getTop20ForCity('unknown_city'), isEmpty);
      expect(CuratedTopDjsRepository.getDjById('missing-dj'), isNull);
    });

    test('copyWith updates targeted fields cleanly without mutating original', () {
      final original = CuratedTopDjsRepository.getDjById('dj-atl-01-drama')!;
      final updated = original.copyWith(
        cityRank: 2,
        specialty: DjSpecialty.radio,
        isLegend: false,
      );
      expect(original.cityRank, 1);
      expect(original.specialty, DjSpecialty.mixtape);
      expect(original.isLegend, isTrue);
      expect(updated.cityRank, 2);
      expect(updated.specialty, DjSpecialty.radio);
      expect(updated.isLegend, isFalse);
      expect(updated, isNot(equals(original)));
      expect(updated.locationSubtitle, 'Midtown • Atlanta, GA');
      expect(updated.rankLabel, '#2 Atlanta');
    });

    test('searchDjs filters by name, city, neighborhood, affiliation, and specialty', () {
      expect(CuratedTopDjsRepository.searchDjs('').length, 200);
      expect(
        CuratedTopDjsRepository.searchDjs('Gangsta Grillz').map((HipHopDj d) => d.id),
        contains('dj-atl-01-drama'),
      );
      expect(
        CuratedTopDjsRepository.searchDjs('Sedgwick').map((HipHopDj d) => d.id),
        contains('dj-nyc-01-kool-herc'),
      );
      expect(
        CuratedTopDjsRepository.searchDjs('Screwed').map((HipHopDj d) => d.citySlug),
        contains('houston'),
      );
      expect(
        CuratedTopDjsRepository.searchDjs('Mavericks').map((HipHopDj d) => d.id),
        contains('dj-dal-05-poizon-ivy'),
      );
      expect(
        CuratedTopDjsRepository.searchDjs('Power 99').map((HipHopDj d) => d.citySlug),
        contains('philadelphia'),
      );
      expect(
        CuratedTopDjsRepository.searchDjs('DMC World Champion').map((HipHopDj d) => d.citySlug),
        containsAll(<String>['miami', 'philadelphia']),
      );
    });
  });

  group('Top 20 DJ debate share payload & messenger links', () {
    test('builds canonical AppDistro debate-djs URL and SMS/WhatsApp/Telegram URIs', () {
      final payload = buildTop20DjDebateSharePayload(
        citySlug: 'New_York',
        cityName: 'New York',
        djName: 'DJ Premier',
        cityRank: 3,
        neighborhood: 'Brooklyn',
      );

      expect(
        payload.url,
        'https://crimemaps-515702.web.app/d/hiphop-maps/debate-djs-new_york',
      );
      expect(payload.message, contains("New York's Top 20 DJs on HipHop Maps"));
      expect(payload.message, contains('#3 DJ Premier (Brooklyn)'));
      expect(payload.message, contains(payload.url));

      final links = buildDjDebateMessengerLinks(payload);
      expect(links.smsUri.scheme, 'sms');
      expect(links.smsUri.queryParameters['body'], payload.message);
      expect(links.whatsappUri.host, 'wa.me');
      expect(links.whatsappUri.queryParameters['text'], payload.message);
      expect(links.telegramUri.host, 't.me');
      expect(links.telegramUri.path, '/share/url');
      expect(links.telegramUri.queryParameters['url'], payload.url);
      expect(links.telegramUri.queryParameters['text'], payload.message);
      expect(links.cardUri.toString(), payload.url);
    });

    test('falls back safely when citySlug/cityName/djName are blank', () {
      final payload = buildTop20DjDebateSharePayload(
        citySlug: '   ',
        cityName: '',
        djName: '',
      );
      expect(
        payload.url,
        'https://crimemaps-515702.web.app/d/hiphop-maps/debate-djs-atlanta',
      );
      expect(payload.message, contains("Atlanta's Top 20 DJs"));
      expect(payload.message, contains('Top 20 DJ'));
    });
  });
}
