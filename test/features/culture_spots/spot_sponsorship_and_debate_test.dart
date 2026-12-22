import 'package:crime_maps/core/theme/app_theme.dart';
import 'package:crime_maps/features/culture_spots/data/curated_culture_spots_repository.dart';
import 'package:crime_maps/features/culture_spots/data/spot_sponsorship_repository.dart';
import 'package:crime_maps/features/culture_spots/domain/culture_spot_model.dart';
import 'package:crime_maps/features/culture_spots/domain/spot_sponsorship_lead.dart';
import 'package:crime_maps/features/culture_spots/presentation/spot_sponsorship_sheet.dart';
import 'package:crime_maps/features/map/domain/decluttered_pin_feed.dart';
import 'package:crime_maps/features/map/presentation/widgets/vertical_pin_feed_sheet.dart';
import 'package:crime_maps/features/roots_streams/domain/roots_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeSpotSponsorshipRepository implements SpotSponsorshipRepository {
  _FakeSpotSponsorshipRepository({
    this.referenceIdToReturn = 'REF-B2B-ATL-249',
    this.shouldThrow = false,
  });

  final String referenceIdToReturn;
  final bool shouldThrow;
  final List<SpotSponsorshipLead> submittedLeads = <SpotSponsorshipLead>[];

  @override
  Future<String> submitLead(SpotSponsorshipLead lead) async {
    if (shouldThrow) {
      throw StateError('Simulated network error');
    }
    submittedLeads.add(lead);
    return referenceIdToReturn;
  }
}

CultureSpot _sampleCultureSpot() {
  return CultureSpot(
    id: 'spot-atl-patchwerk',
    name: 'Patchwerk Recording Studios',
    category: CultureSpotCategory.studio,
    citySlug: 'atlanta',
    cityName: 'Atlanta',
    stateCode: 'GA',
    neighborhood: 'West Midtown',
    address: '1094 Hemphill Ave NW, Atlanta, GA 30318',
    latitude: 33.7845,
    longitude: -84.4061,
    foundedYear: 1995,
    websiteUrl: 'https://patchwerk.com',
    description:
        'Flagship Atlanta recording complex where classic Southern Hip-Hop albums were mixed.',
    notableArtists: const <String>['OutKast', 'T.I.', 'Tupac Shakur'],
  );
}

RootsArtist _sampleTop20Artist({
  String mbid = 'artist-outkast',
  String name = 'OutKast',
  String city = 'Atlanta',
  String citySlug = 'atlanta',
  String stateCode = 'GA',
  int cityRank = 1,
  String neighborhood = 'East Point',
}) {
  return RootsArtist(
    mbid: mbid,
    name: name,
    primaryGenres: const <String>['Southern Hip-Hop', 'Dungeon Family'],
    originCity: city,
    originCitySlug: citySlug,
    originStateCode: stateCode,
    originLat: 33.6796,
    originLng: -84.4394,
    activeStartYear: 1992,
    bioSummary: 'Pioneering Atlanta duo that reshaped Southern Hip-Hop.',
    isHipHopLegend: true,
    cityRank: cityRank,
    neighborhood: neighborhood,
  );
}

SpotSponsorshipLead _validLead({
  String id = 'lead-001',
  String businessName = 'Patchwerk Recording Studios',
  String contactName = 'Curtis Daniels',
  String contactEmail = 'bookings@patchwerk.com',
  String contactPhone = '(404) 555-0199',
  SponsorshipTier tier = SponsorshipTier.featuredPin99,
  String promoNote = 'Grand reopening & mix special',
}) {
  return SpotSponsorshipLead(
    id: id,
    spotId: 'spot-atl-patchwerk',
    spotName: 'Patchwerk Recording Studios',
    spotCategory: 'studio',
    citySlug: 'atlanta',
    cityName: 'Atlanta',
    businessName: businessName,
    contactName: contactName,
    contactEmail: contactEmail,
    contactPhone: contactPhone,
    tier: tier,
    promoNote: promoNote,
    createdAtIso: '2026-12-22T18:00:00.000Z',
  );
}

void _configureTallPhoneSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1290, 2796);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  group('SponsorshipTier pure-Dart contract', () {
    test('exposes exact wire values, labels, monthly pricing, and taglines', () {
      expect(SponsorshipTier.values.length, 3);

      expect(SponsorshipTier.featuredPin99.wireValue, 'featured_pin_99');
      expect(SponsorshipTier.featuredPin99.label, 'Featured Glowing Pin');
      expect(SponsorshipTier.featuredPin99.priceMonthlyLabel, r'$99/mo');
      expect(SponsorshipTier.featuredPin99.tagline, isNotEmpty);

      expect(SponsorshipTier.cityTakeover249.wireValue, 'city_takeover_249');
      expect(SponsorshipTier.cityTakeover249.label, 'City Takeover Banner');
      expect(SponsorshipTier.cityTakeover249.priceMonthlyLabel, r'$249/mo');
      expect(SponsorshipTier.cityTakeover249.tagline, isNotEmpty);

      expect(SponsorshipTier.top10Sponsor499.wireValue, 'top10_sponsor_499');
      expect(SponsorshipTier.top10Sponsor499.label, 'Top 10 Cities Sponsor');
      expect(SponsorshipTier.top10Sponsor499.priceMonthlyLabel, r'$499/mo');
      expect(SponsorshipTier.top10Sponsor499.tagline, isNotEmpty);

      for (final tier in SponsorshipTier.values) {
        expect(SponsorshipTier.fromWireValue(tier.wireValue), tier);
        expect(SponsorshipTier.tryParse(tier.wireValue), tier);
      }
      expect(SponsorshipTier.tryParse('unknown_tier'), isNull);
      expect(
        () => SponsorshipTier.fromWireValue('invalid_tier'),
        throwsArgumentError,
      );
    });
  });

  group('SpotSponsorshipLead validation & JSON round-trip', () {
    test('validates valid leads with optional phone omitted or formatted', () {
      expect(_validLead().validate(), isNull);
      expect(_validLead(contactPhone: '').validate(), isNull);
      expect(_validLead(contactPhone: '+1 404-555-0199').validate(), isNull);
      expect(_validLead(contactPhone: '404555019912345').validate(), isNull);
      expect(_validLead().status, 'new');
    });

    test('rejects invalid business name, contact name, email, and phone', () {
      expect(_validLead(businessName: '').validate(), isNotNull);
      expect(_validLead(businessName: 'A').validate(), isNotNull);
      expect(_validLead(contactName: '   ').validate(), isNotNull);
      expect(_validLead(contactEmail: '').validate(), isNotNull);
      expect(_validLead(contactEmail: 'not-an-email').validate(), isNotNull);
      expect(_validLead(contactEmail: 'owner@localhost').validate(), isNotNull);
      expect(_validLead(contactPhone: '12345').validate(), isNotNull);
      expect(
        _validLead(contactPhone: '1234567890123456').validate(),
        isNotNull,
      );
      expect(_validLead(contactPhone: '404-555-ABCD').validate(), isNotNull);
    });

    test('round-trips cleanly through toJson() and fromJson()', () {
      for (final tier in SponsorshipTier.values) {
        final original = _validLead(
          id: 'lead-${tier.wireValue}',
          tier: tier,
        );
        final json = original.toJson();
        expect(json['tier'], tier.wireValue);
        expect(json['status'], 'new');

        final decoded = SpotSponsorshipLead.fromJson(json);
        expect(decoded, equals(original));
        expect(decoded.hashCode, equals(original.hashCode));
      }
    });
  });

  group('buildTop20DebateSharePayload', () {
    test('builds exact debate URLs and punchy copy across Top 10 cities', () {
      final cases = <({
        String slug,
        String city,
        String artist,
        int rank,
        String hood,
      })>[
        (
          slug: 'atlanta',
          city: 'Atlanta',
          artist: 'OutKast',
          rank: 1,
          hood: 'East Point',
        ),
        (
          slug: 'NEW_YORK',
          city: 'New York',
          artist: 'The Notorious B.I.G.',
          rank: 1,
          hood: 'Bed-Stuy, Brooklyn',
        ),
        (
          slug: 'los_angeles',
          city: 'Los Angeles',
          artist: 'Kendrick Lamar',
          rank: 2,
          hood: 'Compton',
        ),
        (
          slug: 'chicago',
          city: 'Chicago',
          artist: 'Kanye West',
          rank: 1,
          hood: 'South Shore',
        ),
        (
          slug: 'detroit',
          city: 'Detroit',
          artist: 'Eminem',
          rank: 1,
          hood: '8 Mile',
        ),
        (
          slug: 'memphis',
          city: 'Memphis',
          artist: 'Three 6 Mafia',
          rank: 1,
          hood: 'North Memphis',
        ),
      ];

      for (final c in cases) {
        final payload = buildTop20DebateSharePayload(
          citySlug: c.slug,
          cityName: c.city,
          artistName: c.artist,
          cityRank: c.rank,
          neighborhood: c.hood,
        );
        final expectedUrl =
            'https://crimemaps-515702.web.app/d/hiphop-maps/debate-${c.slug.toLowerCase()}';
        expect(payload.url, equals(expectedUrl));
        expect(payload.message, contains(c.city));
        expect(payload.message, contains('#${c.rank}'));
        expect(payload.message, contains(c.artist));
        expect(payload.message, contains('(${c.hood})'));
        expect(payload.message, contains(expectedUrl));
        expect(payload.message, contains('Vote & debate live'));

        final links = buildDebateMessengerLinks(payload);
        expect(links.smsUri.scheme, 'sms');
        expect(links.whatsappUri.host, 'wa.me');
        expect(links.telegramUri.host, 't.me');
        expect(links.cardUri.toString(), expectedUrl);
      }
    });

    test('handles optional rank and neighborhood gracefully without nulls', () {
      final payload = buildTop20DebateSharePayload(
        citySlug: 'philadelphia',
        cityName: 'Philadelphia',
        artistName: 'Beanie Sigel',
      );
      expect(
        payload.url,
        'https://crimemaps-515702.web.app/d/hiphop-maps/debate-philadelphia',
      );
      expect(payload.message, isNot(contains('null')));
      expect(payload.message, isNot(contains('()')));
      expect(payload.message, contains('Beanie Sigel'));
    });
  });

  group('FirestoreSpotSponsorshipRepository fallback', () {
    test('returns generated local receipt ID when Firebase is uninitialized', () async {
      final repo = FirestoreSpotSponsorshipRepository(
        liveModeOverride: () => false,
      );
      final receiptId = await repo.submitLead(_validLead(id: ''));
      expect(receiptId, startsWith('B2B-ATL-'));
      expect(repo.localReceipts, hasLength(1));
      expect(repo.localReceipts.single.status, 'new');
    });

    test('throws ArgumentError when submitting an invalid lead', () async {
      final repo = FirestoreSpotSponsorshipRepository(
        liveModeOverride: () => false,
      );
      expect(
        () => repo.submitLead(_validLead(contactEmail: 'bad-email')),
        throwsArgumentError,
      );
    });
  });

  group('SpotSponsorshipSheet widget tests', () {
    testWidgets(
      'validates form inputs and submits B2B lead with confirmation reference ID',
      (WidgetTester tester) async {
        _configureTallPhoneSurface(tester);
        final fakeRepo = _FakeSpotSponsorshipRepository(
          referenceIdToReturn: 'REF-ATL-249-OK',
        );
        final spot = _sampleCultureSpot();

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              spotSponsorshipRepositoryProvider.overrideWithValue(fakeRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: Scaffold(
                body: SpotSponsorshipSheet(spot: spot),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Spot header, all 3 tiers, and B2B disclosure note are visible.
        expect(find.text('Patchwerk Recording Studios'), findsOneWidget);
        expect(find.text('RECORDING STUDIO'), findsOneWidget);
        expect(find.text(r'$99/mo Featured Glowing Pin'), findsOneWidget);
        expect(find.text(r'$249/mo City Takeover Banner'), findsOneWidget);
        expect(find.text(r'$499/mo Top 10 Cities Sponsor'), findsOneWidget);
        expect(
          find.textContaining('Direct B2B local business sponsorship inquiry'),
          findsOneWidget,
        );

        // 1. Tapping submit with empty form shows validation error & calls repo 0 times.
        final submitBtn = find.byKey(
          const ValueKey<String>('spot-sponsorship-submit-btn'),
        );
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('spot-sponsorship-error')),
          findsOneWidget,
        );
        expect(fakeRepo.submittedLeads, isEmpty);

        // 2. Select City Takeover Banner ($249/mo) & enter invalid email -> still rejected.
        await tester.tap(
          find.byKey(const ValueKey<String>('sponsorship-tier-city_takeover_249')),
        );
        await tester.pump();
        await tester.enterText(
          find.byKey(const ValueKey<String>('sponsorship-business-name-field')),
          'Patchwerk Studios LLC',
        );
        await tester.enterText(
          find.byKey(const ValueKey<String>('sponsorship-contact-name-field')),
          'Bob Whitfield',
        );
        await tester.enterText(
          find.byKey(const ValueKey<String>('sponsorship-contact-email-field')),
          'invalid-email',
        );
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(
          find.text('Please enter a valid business email address.'),
          findsOneWidget,
        );
        expect(fakeRepo.submittedLeads, isEmpty);

        // 3. Fix email, enter valid phone & promo note -> submits cleanly!
        await tester.enterText(
          find.byKey(const ValueKey<String>('sponsorship-contact-email-field')),
          'partners@patchwerk.com',
        );
        await tester.enterText(
          find.byKey(const ValueKey<String>('sponsorship-contact-phone-field')),
          '(404) 555-0199',
        );
        await tester.enterText(
          find.byKey(const ValueKey<String>('sponsorship-promo-note-field')),
          '24-hour studio lockouts & ATL showcase',
        );
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(fakeRepo.submittedLeads, hasLength(1));
        final saved = fakeRepo.submittedLeads.single;
        expect(saved.spotId, 'spot-atl-patchwerk');
        expect(saved.citySlug, 'atlanta');
        expect(saved.tier, SponsorshipTier.cityTakeover249);
        expect(saved.businessName, 'Patchwerk Studios LLC');
        expect(saved.contactName, 'Bob Whitfield');
        expect(saved.contactEmail, 'partners@patchwerk.com');
        expect(saved.contactPhone, '(404) 555-0199');
        expect(saved.status, 'new');

        // Confirmation card + reference ID rendered.
        expect(
          find.byKey(const ValueKey<String>('spot-sponsorship-confirmation')),
          findsOneWidget,
        );
        expect(find.text('REF-ATL-249-OK'), findsOneWidget);
      },
    );

    testWidgets(
      'shows error banner gracefully when repository throws during submission',
      (WidgetTester tester) async {
        _configureTallPhoneSurface(tester);
        final failingRepo = _FakeSpotSponsorshipRepository(shouldThrow: true);
        final spot = _sampleCultureSpot();

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              spotSponsorshipRepositoryProvider.overrideWithValue(failingRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: Scaffold(
                body: SpotSponsorshipSheet(spot: spot),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey<String>('sponsorship-business-name-field')),
          'Patchwerk Studios LLC',
        );
        await tester.enterText(
          find.byKey(const ValueKey<String>('sponsorship-contact-name-field')),
          'Bob Whitfield',
        );
        await tester.enterText(
          find.byKey(const ValueKey<String>('sponsorship-contact-email-field')),
          'partners@patchwerk.com',
        );

        final submitBtn = find.byKey(
          const ValueKey<String>('spot-sponsorship-submit-btn'),
        );
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('spot-sponsorship-error')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('spot-sponsorship-confirmation')),
          findsNothing,
        );
      },
    );
  });

  group('VerticalPinFeedSheet Moves #4 + #5 CTAs', () {
    testWidgets(
      'Top 20 Rapper card renders debate-top20-share-btn, builds viral payload, and opens share sheet with clipboard fallback',
      (WidgetTester tester) async {
        _configureTallPhoneSurface(tester);

        String? copiedClipboardText;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (MethodCall call) async {
            if (call.method == 'Clipboard.setData') {
              final args = call.arguments as Map<Object?, Object?>?;
              copiedClipboardText = args?['text'] as String?;
            }
            return null;
          },
        );
        addTearDown(() {
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          );
        });

        final outkast = _sampleTop20Artist();
        Top20DebateSharePayload? capturedPayload;

        // First verify callback path.
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: VerticalPinFeedSheet(
                category: HeroPinCategory.cityLegends,
                items: <HeroFeedItem>[LegendFeedItem(outkast)],
                onShareTop20Debate: (Top20DebateSharePayload payload) {
                  capturedPayload = payload;
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final debateBtn = find.byKey(
          const ValueKey<String>('debate-top20-share-btn'),
        );
        expect(debateBtn, findsOneWidget);
        expect(find.text('Debate Top 20'), findsOneWidget);

        await tester.tap(debateBtn);
        await tester.pumpAndSettle();

        expect(capturedPayload, isNotNull);
        expect(
          capturedPayload!.url,
          'https://crimemaps-515702.web.app/d/hiphop-maps/debate-atlanta',
        );
        expect(capturedPayload!.message, contains('#1 OutKast (East Point)'));

        // Next verify default built-in share sheet + clipboard copy flow.
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: VerticalPinFeedSheet(
                category: HeroPinCategory.cityLegends,
                items: <HeroFeedItem>[LegendFeedItem(outkast)],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(debateBtn);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('debate-top20-share-sheet')),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('debate-share-copy-btn')),
        );
        await tester.pumpAndSettle();

        expect(
          copiedClipboardText,
          contains(
            'https://crimemaps-515702.web.app/d/hiphop-maps/debate-atlanta',
          ),
        );
      },
    );

    testWidgets(
      'Culture Spot card renders claim-culture-spot-btn and opens SpotSponsorshipSheet',
      (WidgetTester tester) async {
        _configureTallPhoneSurface(tester);
        final fakeRepo = _FakeSpotSponsorshipRepository(
          referenceIdToReturn: 'REF-SPOT-99',
        );
        final curatedSpot =
            CuratedCultureSpotsRepository.getSpotsForCity('atlanta')
                .first
                .copyWith(clearImageUrl: true);

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              spotSponsorshipRepositoryProvider.overrideWithValue(fakeRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: VerticalPinFeedSheet(
                category: HeroPinCategory.cultureSpots,
                items: <HeroFeedItem>[CultureSpotFeedItem(curatedSpot)],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final claimBtn = find.byKey(
          const ValueKey<String>('claim-culture-spot-btn'),
        );
        expect(claimBtn, findsOneWidget);
        expect(find.text('Own this Spot? Claim & Feature It →'), findsOneWidget);

        await tester.ensureVisible(claimBtn);
        await tester.tap(claimBtn);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('spot-sponsorship-sheet')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('spot-sponsorship-submit-btn')),
          findsOneWidget,
        );
      },
    );
  });
}
