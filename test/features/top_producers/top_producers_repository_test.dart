import 'package:crime_maps/features/roots_streams/data/curated_roots_catalog.dart';
import 'package:crime_maps/features/top_producers/data/curated_top_producers_repository.dart';
import 'package:crime_maps/features/top_producers/domain/hiphop_producer_model.dart';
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

  const cityBounds =
      <String, ({double minLat, double maxLat, double minLng, double maxLng})>{
        'atlanta': (
          minLat: 33.63,
          maxLat: 33.90,
          minLng: -84.55,
          maxLng: -84.28,
        ),
        'new_york': (
          minLat: 40.50,
          maxLat: 40.91,
          minLng: -74.26,
          maxLng: -73.70,
        ),
        'chicago': (
          minLat: 41.68,
          maxLat: 42.02,
          minLng: -87.80,
          maxLng: -87.52,
        ),
        'los_angeles': (
          minLat: 33.76,
          maxLat: 34.26,
          minLng: -118.52,
          maxLng: -118.14,
        ),
        'detroit': (
          minLat: 42.26,
          maxLat: 42.45,
          minLng: -83.28,
          maxLng: -82.92,
        ),
        'memphis': (
          minLat: 34.99,
          maxLat: 35.25,
          minLng: -90.12,
          maxLng: -89.78,
        ),
        'houston': (
          minLat: 29.58,
          maxLat: 29.96,
          minLng: -95.62,
          maxLng: -95.18,
        ),
        'dallas': (
          minLat: 32.62,
          maxLat: 32.98,
          minLng: -97.00,
          maxLng: -96.60,
        ),
        'miami': (
          minLat: 25.66,
          maxLat: 26.05,
          minLng: -80.35,
          maxLng: -80.11,
        ),
        'philadelphia': (
          minLat: 39.88,
          maxLat: 40.10,
          minLng: -75.28,
          maxLng: -75.02,
        ),
      };

  const expectedTop5Names = <String, List<String>>{
    'atlanta': <String>[
      'Metro Boomin',
      'Organized Noize',
      'Zaytoven',
      'Mike WiLL Made-It',
      'Jermaine Dupri',
    ],
    'new_york': <String>[
      'RZA',
      'DJ Premier',
      'Pete Rock',
      'Havoc',
      'Just Blaze',
    ],
    'chicago': <String>[
      'Kanye West',
      'No I.D.',
      'Young Chop',
      'Traxster',
      'DJ L',
    ],
    'los_angeles': <String>[
      'Dr. Dre',
      'DJ Quik',
      'Mustard',
      'Hit-Boy',
      'Madlib',
    ],
    'detroit': <String>[
      'J Dilla',
      'Eminem',
      'Mr. Porter',
      'Helluva',
      'Black Milk',
    ],
    'memphis': <String>[
      'DJ Paul',
      'Juicy J',
      'Tay Keith',
      'Drumma Boy',
      'Hitkidd',
    ],
    'houston': <String>[
      'Mike Dean',
      'Pimp C',
      'DJ Screw',
      'Mr. Lee',
      'N.O. Joe',
    ],
    'dallas': <String>[
      'S1 (Symbolyc One)',
      'Cardo',
      'Play-N-Skillz',
      'The D.O.C.',
      'Jah Born',
    ],
    'miami': <String>[
      'Scott Storch',
      'Cool & Dre',
      'The Runners',
      'Jim Jonsin',
      'Ronny J',
    ],
    'philadelphia': <String>[
      'Questlove',
      'DJ Jazzy Jeff',
      'Don Cannon',
      'F1LTHY',
      'Jahlil Beats',
    ],
  };

  group('ProducerSpecialty pure-Dart contract', () {
    test(
      'exposes labels, wire values, exact ARGB accents, and safe parsing',
      () {
        expect(ProducerSpecialty.values.length, 7);
        expect(ProducerSpecialty.trap808.accentArgb, 0xFFF59E0B);
        expect(ProducerSpecialty.boomBap.accentArgb, 0xFFFB923C);
        expect(ProducerSpecialty.gFunkWest.accentArgb, 0xFF10B981);
        expect(ProducerSpecialty.choppedScrewed.accentArgb, 0xFFA855F7);
        expect(ProducerSpecialty.soulSample.accentArgb, 0xFF38BDF8);
        expect(ProducerSpecialty.drillDark.accentArgb, 0xFFEF4444);
        expect(ProducerSpecialty.synthCrossover.accentArgb, 0xFFEC4899);

        for (final specialty in ProducerSpecialty.values) {
          expect(specialty.label.trim(), isNotEmpty);
          expect(specialty.shortLabel.trim(), isNotEmpty);
          expect(specialty.wireValue.trim(), isNotEmpty);
          expect(specialty.accentHex, startsWith('#'));
          expect((specialty.accentArgb >> 24) & 0xFF, 0xFF);
          expect(
            ProducerSpecialty.fromWireValue(specialty.wireValue),
            specialty,
          );
          expect(ProducerSpecialty.tryParse(specialty.name), specialty);
        }

        expect(
          ProducerSpecialty.fromWireValue('chopped_and_screwed'),
          ProducerSpecialty.choppedScrewed,
        );
        expect(
          ProducerSpecialty.fromWireValue('west_coast'),
          ProducerSpecialty.gFunkWest,
        );
        expect(
          ProducerSpecialty.fromWireValue('dark_trap'),
          ProducerSpecialty.drillDark,
        );
        expect(ProducerSpecialty.tryParse('unknown_specialty'), isNull);
        expect(
          () => ProducerSpecialty.fromWireValue('invalid'),
          throwsArgumentError,
        );
      },
    );
  });

  group(
    'CuratedTopProducersRepository integrity (200 producers across 10 cities)',
    () {
      test(
        'contains exactly 200 unique producers, 20 per city, strictly ranked #1..#20',
        () {
          expect(
            CuratedTopProducersRepository.top10CitySlugs,
            expectedTop10Cities,
          );

          final allProducers = CuratedTopProducersRepository.getAllProducers();
          expect(allProducers.length, 200);

          final seenIds = <String>{};
          final seenNames = <String>{};
          final seenUrls = <String>{};
          final validMbids = CuratedRootsCatalog.artistsByMbid.keys.toSet();

          for (final producer in allProducers) {
            expect(
              seenIds.add(producer.id),
              isTrue,
              reason: 'Duplicate ID: ${producer.id}',
            );
            expect(
              seenNames.add(producer.name.toLowerCase()),
              isTrue,
              reason: 'Duplicate producer name: ${producer.name}',
            );
            expect(producer.citySlug, isIn(expectedTop10Cities));
            expect(producer.cityName.trim(), isNotEmpty);
            expect(producer.stateCode.trim(), hasLength(2));
            expect(producer.cityRank, inInclusiveRange(1, 20));
            expect(producer.neighborhood.trim(), isNotEmpty);
            expect(
              producer.signatureTracks.length,
              inInclusiveRange(2, 4),
              reason:
                  'Expected 2..4 signature tracks for ${producer.id}, got ${producer.signatureTracks.length}',
            );
            for (final track in producer.signatureTracks) {
              expect(
                track.trim(),
                isNotEmpty,
                reason: 'Empty signature track on ${producer.id}',
              );
            }
            expect(producer.affiliations, isNotEmpty);
            expect(producer.eraLabel.trim(), isNotEmpty);
            expect(
              producer.bioSummary.trim().length,
              greaterThanOrEqualTo(45),
              reason: 'bioSummary too short for ${producer.id}',
            );

            final bounds = cityBounds[producer.citySlug]!;
            expect(
              producer.latitude,
              inInclusiveRange(bounds.minLat, bounds.maxLat),
              reason:
                  'Latitude out of ${producer.citySlug} bounds for ${producer.id}',
            );
            expect(
              producer.longitude,
              inInclusiveRange(bounds.minLng, bounds.maxLng),
              reason:
                  'Longitude out of ${producer.citySlug} bounds for ${producer.id}',
            );

            final url = producer.imageUrl.trim();
            final lowUrl = url.toLowerCase();
            expect(
              url.startsWith('https://'),
              isTrue,
              reason: 'Non-HTTPS imageUrl on ${producer.id}: $url',
            );
            expect(
              seenUrls.add(url),
              isTrue,
              reason: 'Duplicate imageUrl on ${producer.id}: $url',
            );
            for (final banned in const <String>[
              'special:filepath',
              '.svg',
              'signature',
              'autograph',
              'd41d8cd98f00b204e9800998ecf8427e',
              '/artist//',
              'placeholder',
              'no_cover',
            ]) {
              expect(
                lowUrl.contains(banned),
                isFalse,
                reason:
                    'Banned token "$banned" in imageUrl for ${producer.id}: $url',
              );
            }

            expect(
              producer.relatedArtistMbids,
              isNotEmpty,
              reason:
                  'Every producer must link >= 1 HipHop Family Tree MBID: ${producer.id}',
            );
            for (final mbid in producer.relatedArtistMbids) {
              expect(
                validMbids.contains(mbid),
                isTrue,
                reason: 'Unknown relatedArtistMbid "$mbid" on ${producer.id}',
              );
            }

            // JSON round-trip & value equality
            final roundTripped = HipHopProducer.fromJson(producer.toJson());
            expect(roundTripped, equals(producer));
            expect(roundTripped.hashCode, equals(producer.hashCode));
            expect(
              CuratedTopProducersRepository.getProducerById(producer.id),
              equals(producer),
            );
          }

          for (final citySlug in expectedTop10Cities) {
            final cityProducers = CuratedTopProducersRepository.getTop20ForCity(
              citySlug,
            );
            expect(
              cityProducers.length,
              20,
              reason: 'Expected 20 producers in $citySlug',
            );
            expect(
              cityProducers.map((HipHopProducer p) => p.cityRank).toList(),
              List<int>.generate(20, (int i) => i + 1),
              reason: 'Ranks must be strictly 1..20 sorted ASC in $citySlug',
            );

            final uniqueCoords = cityProducers
                .map(
                  (HipHopProducer p) =>
                      '${p.latitude.toStringAsFixed(4)},${p.longitude.toStringAsFixed(4)}',
                )
                .toSet();
            expect(
              uniqueCoords.length,
              20,
              reason: 'Expected 20 distinct coordinates in $citySlug',
            );

            expect(
              cityProducers
                  .take(5)
                  .map((HipHopProducer p) => p.name)
                  .toList(),
              expectedTop5Names[citySlug],
              reason:
                  'Top 5 mismatch for $citySlug vs AppDistro backend parity',
            );
          }

          expect(
            CuratedTopProducersRepository.getTop20ForCity('unknown_city'),
            isEmpty,
          );
          expect(
            CuratedTopProducersRepository.getProducerById('missing-producer'),
            isNull,
          );
        },
      );

      test(
        'copyWith updates targeted fields cleanly without mutating original',
        () {
          final original = CuratedTopProducersRepository.getProducerById(
            'prod-atl-01-metro-boomin',
          )!;
          final updated = original.copyWith(
            cityRank: 2,
            specialty: ProducerSpecialty.soulSample,
            isLegend: false,
          );
          expect(original.cityRank, 1);
          expect(original.specialty, ProducerSpecialty.trap808);
          expect(original.isLegend, isTrue);
          expect(updated.cityRank, 2);
          expect(updated.specialty, ProducerSpecialty.soulSample);
          expect(updated.isLegend, isFalse);
          expect(updated, isNot(equals(original)));
          expect(updated.locationSubtitle, 'Midtown • Atlanta, GA');
          expect(updated.rankLabel, '#2 Atlanta');
        },
      );

      test(
        'searchProducers filters by name, city, neighborhood, track, affiliation, and specialty',
        () {
          expect(CuratedTopProducersRepository.searchProducers('').length, 200);
          expect(
            CuratedTopProducersRepository.searchProducers(
              'Boominati',
            ).map((HipHopProducer p) => p.id),
            contains('prod-atl-01-metro-boomin'),
          );
          expect(
            CuratedTopProducersRepository.searchProducers(
              'Staten Island',
            ).map((HipHopProducer p) => p.id),
            contains('prod-nyc-01-rza'),
          );
          expect(
            CuratedTopProducersRepository.searchProducers(
              'Mask Off',
            ).map((HipHopProducer p) => p.id),
            contains('prod-atl-01-metro-boomin'),
          );
          expect(
            CuratedTopProducersRepository.searchProducers(
              'Screwed',
            ).map((HipHopProducer p) => p.citySlug),
            contains('houston'),
          );
          expect(
            CuratedTopProducersRepository.searchProducers(
              'Soul Kitchen',
            ).map((HipHopProducer p) => p.citySlug),
            contains('dallas'),
          );
          expect(
            CuratedTopProducersRepository.searchProducers(
              'Death Row',
            ).map((HipHopProducer p) => p.citySlug),
            contains('los_angeles'),
          );
        },
      );
    },
  );

  group('Top 20 Producer debate share payload & messenger links', () {
    test(
      'builds canonical AppDistro debate-producers URL and messenger links',
      () {
        final payload = buildTop20ProducerDebateSharePayload(
          citySlug: 'New_York',
          cityName: 'New York',
          producerName: 'DJ Premier',
          cityRank: 2,
          neighborhood: 'Brooklyn',
        );

        expect(
          payload.url,
          'https://crimemaps-515702.web.app/d/hiphop-maps/debate-producers-new_york',
        );
        expect(
          payload.message,
          contains("New York's Top 20 Producers on HipHop Maps"),
        );
        expect(payload.message, contains('#2 DJ Premier (Brooklyn)'));
        expect(payload.message, contains(payload.url));

        final links = buildProducerDebateMessengerLinks(payload);
        expect(links.whatsappUrl, startsWith('https://wa.me/?text='));
        expect(
          links.telegramShareUrl,
          startsWith('https://t.me/share/url?url='),
        );
        expect(links.smsUrl, startsWith('sms:?&body='));
        expect(links.receiptUrl, payload.url);
        expect(
          Uri.decodeComponent(links.whatsappUrl.split('text=').last),
          payload.message,
        );
      },
    );

    test('falls back safely when citySlug/cityName/producerName are blank', () {
      final payload = buildTop20ProducerDebateSharePayload(
        citySlug: '   ',
        cityName: '',
        producerName: '',
      );
      expect(
        payload.url,
        'https://crimemaps-515702.web.app/d/hiphop-maps/debate-producers-atlanta',
      );
      expect(payload.message, contains("Atlanta's Top 20 Producers"));
      expect(payload.message, contains('Top 20 Producer'));
    });
  });
}
