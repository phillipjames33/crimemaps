import 'package:crime_maps/features/culture_spots/data/curated_culture_spots_repository.dart';
import 'package:crime_maps/features/culture_spots/domain/culture_spot_model.dart';
import 'package:crime_maps/features/map/domain/decluttered_pin_feed.dart';
import 'package:crime_maps/features/memorials/data/curated_memorial_repository.dart';
import 'package:crime_maps/features/memorials/domain/memorial_model.dart';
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

  group('10-City Hip-Hop Culture Ecosystem (CultureSpot & Repository)', () {
    test('CultureSpotCategory exposes vibrant non-crimson Hip-Hop accents and wire round-trips', () {
      expect(CultureSpotCategory.studio.accentHex, '#38BDF8');
      expect(CultureSpotCategory.label.accentHex, '#F59E0B');
      expect(CultureSpotCategory.mediaRadioPodcast.accentHex, '#A855F7');
      expect(CultureSpotCategory.venueClub.accentHex, '#EC4899');
      expect(CultureSpotCategory.streetwear.accentHex, '#10B981');

      for (final category in CultureSpotCategory.values) {
        expect(category.label.trim(), isNotEmpty);
        expect(category.shortLabel.trim(), isNotEmpty);
        expect(category.wireValue.trim(), isNotEmpty);
        expect(
          CultureSpotCategory.fromWireValue(category.wireValue),
          equals(category),
        );
        expect(
          CultureSpotCategory.fromWireValue(category.name),
          equals(category),
        );
      }
    });

    test('CuratedCultureSpotsRepository provides 125+ real spots with >=12 per city and >=2 per category in every city', () {
      expect(CuratedCultureSpotsRepository.top10CitySlugs, expectedTop10Cities);

      final allSpots = CuratedCultureSpotsRepository.getAllSpots();
      expect(allSpots.length, greaterThanOrEqualTo(150));

      final seenIds = <String>{};
      for (final spot in allSpots) {
        expect(seenIds.add(spot.id), isTrue, reason: 'Duplicate ID ${spot.id}');
        expect(spot.name.trim(), isNotEmpty);
        expect(spot.citySlug, isIn(expectedTop10Cities));
        expect(spot.cityName.trim(), isNotEmpty);
        expect(spot.stateCode.trim(), hasLength(2));
        expect(spot.neighborhood.trim(), isNotEmpty);
        expect(spot.address.trim(), isNotEmpty);
        expect(spot.description.trim(), isNotEmpty);
        expect(spot.notableArtists, isNotEmpty);
        expect(
          spot.latitude,
          inInclusiveRange(24.0, 50.0),
          reason: 'Invalid latitude for ${spot.id}',
        );
        expect(
          spot.longitude,
          inInclusiveRange(-125.0, -66.0),
          reason: 'Invalid longitude for ${spot.id}',
        );

        // Verify JSON round-trip integrity on every curated spot.
        final roundTripped = CultureSpot.fromJson(spot.toJson());
        expect(roundTripped, equals(spot));
      }

      for (final citySlug in expectedTop10Cities) {
        final citySpots = CuratedCultureSpotsRepository.getSpotsForCity(citySlug);
        expect(
          citySpots.length,
          greaterThanOrEqualTo(15),
          reason: 'Expected >=15 Culture Spots for $citySlug',
        );

        final counts =
            CuratedCultureSpotsRepository.categoryCountsForCity(citySlug);
        for (final category in CultureSpotCategory.values) {
          final byCat = CuratedCultureSpotsRepository.getSpotsForCity(
            citySlug,
            category: category,
          );
          expect(
            byCat.length,
            greaterThanOrEqualTo(2),
            reason:
                'Expected >=2 spots in category ${category.wireValue} for $citySlug, got ${byCat.length}',
          );
          expect(counts[category], equals(byCat.length));
        }
      }
    });

    test('searchSpots finds iconic studios, labels, radio/podcasts, venues, and streetwear across cities', () {
      expect(
        CuratedCultureSpotsRepository.searchSpots('Patchwerk')
            .map((CultureSpot s) => s.citySlug),
        contains('atlanta'),
      );
      expect(
        CuratedCultureSpotsRepository.searchSpots('Electric Lady')
            .map((CultureSpot s) => s.citySlug),
        contains('new_york'),
      );
      expect(
        CuratedCultureSpotsRepository.searchSpots('RSVP Gallery')
            .map((CultureSpot s) => s.citySlug),
        contains('chicago'),
      );
      expect(
        CuratedCultureSpotsRepository.searchSpots('Top Dawg')
            .map((CultureSpot s) => s.citySlug),
        contains('los_angeles'),
      );
      expect(
        CuratedCultureSpotsRepository.searchSpots('Burn Rubber')
            .map((CultureSpot s) => s.citySlug),
        contains('detroit'),
      );
      expect(
        CuratedCultureSpotsRepository.searchSpots('Paper Route Empire')
            .map((CultureSpot s) => s.citySlug),
        contains('memphis'),
      );
      expect(
        CuratedCultureSpotsRepository.searchSpots('Screwed Up Records')
            .map((CultureSpot s) => s.citySlug),
        contains('houston'),
      );
      expect(
        CuratedCultureSpotsRepository.searchSpots('Trees Dallas')
            .map((CultureSpot s) => s.citySlug),
        contains('dallas'),
      );
      expect(
        CuratedCultureSpotsRepository.searchSpots('Criteria')
            .map((CultureSpot s) => s.citySlug),
        contains('miami'),
      );
      expect(
        CuratedCultureSpotsRepository.searchSpots('Million Dollaz Worth of Game')
            .map((CultureSpot s) => s.citySlug),
        contains('philadelphia'),
      );
    });
  });

  group('10-City Extensive Hip-Hop Memorials & Non-Empty portraitUrl', () {
    test('Every memorial across all 10 target cities has valid geo coordinates and non-empty portraitUrl', () async {
      final repo = CuratedMemorialRepository();
      final all = await repo.fetchMemorials();
      expect(all.length, greaterThanOrEqualTo(120));

      for (final memorial in all) {
        final portrait = memorial.portraitUrl.trim();
        expect(
          portrait,
          isNotEmpty,
          reason: 'Empty portraitUrl on memorial ${memorial.id}',
        );
        expect(
          portrait.startsWith('https://cdn-images.dzcdn.net/') ||
              portrait.startsWith('https://upload.wikimedia.org/') ||
              portrait.startsWith('assets/memorials/') ||
              (portrait.startsWith('https://') &&
                  portrait.contains('.mzstatic.com/')),
          isTrue,
          reason:
              'Unexpected portraitUrl source "$portrait" on ${memorial.id}',
        );
        expect(
          portrait.contains('Special:FilePath'),
          isFalse,
          reason:
              'Direct verified URL required (no Special:FilePath redirect) on ${memorial.id}',
        );
        expect(memorial.address.trim(), isNotEmpty);
        expect(memorial.latitude, inInclusiveRange(24.0, 50.0));
        expect(memorial.longitude, inInclusiveRange(-125.0, -66.0));
        expect(
          parseMemorialDateLabel(memorial.dateLabel),
          isNotNull,
          reason:
              'Unparseable memorial dateLabel "${memorial.dateLabel}" on ${memorial.id}',
        );
      }

      final sorted = sortMemorialsChronological(all);
      expect(sorted.first.dateLabel, 'Sep 5, 2024');

      const minimumExpectedPerCity = <String, int>{
        'atlanta': 10,
        'new_york': 18,
        'chicago': 10,
        'los_angeles': 12,
        'detroit': 8,
        'memphis': 8,
        'houston': 10,
        'dallas': 5,
        'miami': 6,
        'philadelphia': 6,
      };

      for (final citySlug in expectedTop10Cities) {
        final cityMemorials =
            CuratedMemorialRepository.getMemorialsForCity(citySlug);
        final asyncCityMemorials =
            await repo.fetchMemorials(citySlug: citySlug);
        expect(asyncCityMemorials.length, equals(cityMemorials.length));
        expect(
          cityMemorials.length,
          greaterThanOrEqualTo(minimumExpectedPerCity[citySlug]!),
          reason:
              'Expected >=${minimumExpectedPerCity[citySlug]} memorials for $citySlug, got ${cityMemorials.length}',
        );
        for (final HipHopMemorial m in cityMemorials) {
          expect(m.portraitUrl.trim(), isNotEmpty);
        }
      }
    });
  });
}
