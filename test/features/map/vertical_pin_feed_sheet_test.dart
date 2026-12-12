import 'dart:async';

import 'package:crime_maps/core/config/compliance_constants.dart';
import 'package:crime_maps/core/theme/app_theme.dart';
import 'package:crime_maps/features/community/data/firestore_community_repository.dart';
import 'package:crime_maps/features/community/domain/community_models.dart';
import 'package:crime_maps/features/geo_radio/domain/track_model.dart';
import 'package:crime_maps/features/incidents/domain/incident_model.dart';
import 'package:crime_maps/features/map/domain/decluttered_pin_feed.dart';
import 'package:crime_maps/features/map/presentation/widgets/vertical_pin_feed_sheet.dart';
import 'package:crime_maps/features/memorials/domain/memorial_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Incident _makeIncident({
  required String id,
  required String title,
  required DateTime occurredAt,
  required double lat,
  required double lng,
  DateTime? bookingDate,
  String? offenderName,
}) {
  return Incident(
    id: id,
    title: title,
    category: IncidentCategory.violent,
    severity: IncidentSeverity.high,
    address: '100 Peachtree St NE',
    placeName: 'Midtown Plaza',
    placeType: 'street',
    geo: GeoCoordinate(latitude: lat, longitude: lng, geohash: 'dn5bp'),
    citySlug: 'atlanta',
    cityName: 'Atlanta',
    stateCode: 'GA',
    occurredAt: occurredAt,
    sourceAgency: 'Fulton County Sheriff',
    allegedOffender: bookingDate == null
        ? null
        : AllegedOffender(
            name: offenderName ?? 'Subject $id',
            bookingPhotoUrl: null,
            charges: const <String>['Public Arrest Record'],
            bookingDate: bookingDate,
            sourceAgency: 'Fulton County Sheriff',
            disclaimer: ComplianceConstants.presumedInnocentDisclaimer,
            expiresAt: bookingDate.add(const Duration(days: 45)),
          ),
  );
}

HipHopMemorial _makeMemorial({
  required String id,
  required String artistName,
  required String dateLabel,
  required double lat,
  required double lng,
}) {
  return HipHopMemorial(
    id: id,
    artistName: artistName,
    subtitle: '$artistName Memorial',
    dateLabel: dateLabel,
    cityName: 'Atlanta',
    citySlug: 'atlanta',
    stateCode: 'GA',
    region: MemorialRegion.south,
    landmarkName: 'Landmark $id',
    address: '200 Memorial Dr',
    latitude: lat,
    longitude: lng,
    summary: 'Documentary cultural memorial summary for $artistName.',
    sourceCitation: 'Public Cultural Archive',
  );
}

TrackFeedItem _makeTrackItem({
  required String id,
  required String artistName,
  required String title,
  required DateTime signedAt,
  required double lat,
  required double lng,
}) {
  return TrackFeedItem(
    track: IndieTrack(
      id: id,
      artistId: 'artist-$id',
      artistName: artistName,
      title: title,
      genre: 'Hip-Hop',
      audioUrl: 'https://example.com/$id.mp3',
      coverArtUrl: '',
      durationSec: 185,
      citySlug: 'atlanta',
      cityName: 'Atlanta',
      stateCode: 'GA',
      zipCode: '30308',
      rightsWarranty: RightsWarranty(
        owns100Percent: true,
        signedName: artistName,
        signedAt: signedAt,
        version: '1.0',
      ),
    ),
    lat: lat,
    lng: lng,
    cityLabel: 'Atlanta, GA',
  );
}

LivePin _makeLivePin({
  required String id,
  required String title,
  required String creatorUid,
  required String creatorName,
  required DateTime createdAt,
  required double lat,
  required double lng,
  LivePinTargetType targetType = LivePinTargetType.incident,
}) {
  return LivePin(
    id: id,
    targetType: targetType,
    targetId: 'target-$id',
    title: title,
    subtitle: 'Midtown • Atlanta, GA',
    cityKey: 'atlanta',
    lat: lat,
    lng: lng,
    creatorUid: creatorUid,
    creatorName: creatorName,
    initialComment: 'Live neighborhood update for $title',
    createdAt: createdAt,
    lastActivityAt: createdAt,
  );
}

void _configureTallSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1290, 2796);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  group('VerticalPinFeedSheet — TikTok Vertical Swipe-Up Feed', () {
    testWidgets(
      'liveCrime feed renders Presumed Innocent & 100% Free Removal, swipes up chronologically, and emits ExactLocationFocus for swiped item',
      (WidgetTester tester) async {
        _configureTallSurface(tester);

        final communityRepo = FirestoreCommunityRepository(
          liveModeOverride: () => false,
          enableLocalHiveStorage: false,
        );
        addTearDown(communityRepo.dispose);

        final now = DateTime.utc(2026, 12, 12, 12, 0);
        final incidents = sortIncidentsChronological(<Incident>[
          _makeIncident(
            id: 'inc-oldest',
            title: 'Oldest Arrest Record',
            occurredAt: now.subtract(const Duration(hours: 6)),
            bookingDate: now.subtract(const Duration(hours: 6)),
            offenderName: 'Alex Oldest',
            lat: 33.7411,
            lng: -84.3811,
          ),
          _makeIncident(
            id: 'inc-newest',
            title: 'Newest Arrest Record',
            occurredAt: now.subtract(const Duration(minutes: 10)),
            bookingDate: now.subtract(const Duration(minutes: 10)),
            offenderName: 'Jordan Newest',
            lat: 33.7599,
            lng: -84.3999,
          ),
          _makeIncident(
            id: 'inc-middle',
            title: 'Second Arrest Record',
            occurredAt: now.subtract(const Duration(hours: 2)),
            bookingDate: now.subtract(const Duration(hours: 2)),
            offenderName: 'Casey Middle',
            lat: 33.7522,
            lng: -84.3922,
          ),
        ]);
        final items = incidents.map(IncidentFeedItem.new).toList();

        final List<ExactLocationFocus> focusCallbacks = <ExactLocationFocus>[];
        ExactLocationFocus? returnedFocus;
        Incident? removalRequestedFor;

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              communityRepositoryProvider.overrideWithValue(communityRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: Scaffold(
                body: Builder(
                  builder: (BuildContext context) {
                    return Center(
                      child: ElevatedButton(
                        key: const Key('launch_feed_btn'),
                        onPressed: () {
                          unawaited(
                            VerticalPinFeedSheet.show(
                              context,
                              category: HeroPinCategory.liveCrime,
                              items: items,
                              scopeLabel: 'ATLANTA',
                              onGoToExactLocation: focusCallbacks.add,
                              onRequestRemoval: (Incident inc) {
                                removalRequestedFor = inc;
                              },
                            ).then((ExactLocationFocus? value) {
                              returnedFocus = value;
                            }),
                          );
                        },
                        child: const Text('Open Feed'),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.byKey(const Key('launch_feed_btn')));
        await tester.pumpAndSettle();

        // Page 0: #1 NEWEST item + HUD + Swipe Hint
        expect(find.byKey(const Key('vertical_pin_feed')), findsOneWidget);
        expect(find.text('Newest Arrest Record'), findsOneWidget);
        expect(
          find.textContaining('LIVE CRIME MAPS • 1 of 3 • NEWEST'),
          findsOneWidget,
        );
        expect(find.byKey(const Key('feed_swipe_hint')), findsOneWidget);

        // Scroll inside card 0 to confirm Presumed Innocent & 100% Free Record Removal
        final scrollable0 = find.descendant(
          of: find.byKey(const Key('vertical_pin_feed_page_0')),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          find.text(ComplianceConstants.presumedInnocentDisclaimer),
          250,
          scrollable: scrollable0.first,
        );
        expect(
          find.text(ComplianceConstants.presumedInnocentDisclaimer),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(
          find.text('Request Record Removal / Expungement'),
          250,
          scrollable: scrollable0.first,
        );
        expect(
          find.text('Request Record Removal / Expungement'),
          findsOneWidget,
        );
        expect(find.textContaining('100% Free'), findsOneWidget);
        await tester.tap(
          find.text('Request Record Removal / Expungement'),
        );
        await tester.pump();
        expect(removalRequestedFor?.id, equals('inc-newest'));

        // Swipe up vertically via HUD drag zone -> advances from item 1 -> item 2
        await tester.fling(
          find.byKey(const Key('feed_hud_drag_zone')),
          const Offset(0, -400),
          1200,
        );
        await tester.pumpAndSettle();

        expect(find.text('Second Arrest Record'), findsOneWidget);
        expect(
          find.textContaining('LIVE CRIME MAPS • 2 of 3'),
          findsOneWidget,
        );
        expect(find.byKey(const Key('feed_swipe_hint')), findsNothing);

        // Tap "Exact Location on Map" on item #2 (index 1)
        await tester.tap(find.byKey(const Key('feed_exact_location_button')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('vertical_pin_feed')), findsNothing);
        expect(focusCallbacks, hasLength(1));
        expect(returnedFocus, isNotNull);
        expect(focusCallbacks.single, equals(returnedFocus));
        expect(returnedFocus!.category, equals(HeroPinCategory.liveCrime));
        expect(returnedFocus!.itemId, equals('inc-middle'));
        expect(returnedFocus!.initialFeedIndex, equals(1));
        expect(returnedFocus!.lat, closeTo(33.7522, 1e-6));
        expect(returnedFocus!.lng, closeTo(-84.3922, 1e-6));
      },
    );

    testWidgets(
      'hipHopMemorial feed advances via rail Next and returns ExactLocationFocus for swiped memorial',
      (WidgetTester tester) async {
        _configureTallSurface(tester);

        final communityRepo = FirestoreCommunityRepository(
          liveModeOverride: () => false,
          enableLocalHiveStorage: false,
        );
        addTearDown(communityRepo.dispose);

        final memorials = sortMemorialsChronological(<HipHopMemorial>[
          _makeMemorial(
            id: 'mem-1996',
            artistName: 'Classic Legend',
            dateLabel: 'Sep 13, 1996',
            lat: 36.1147,
            lng: -115.1728,
          ),
          _makeMemorial(
            id: 'mem-2022',
            artistName: 'Recent Legend',
            dateLabel: 'Nov 1, 2022',
            lat: 29.7544,
            lng: -95.3621,
          ),
        ]);
        final items = memorials.map(MemorialFeedItem.new).toList();
        final List<ExactLocationFocus> focusCallbacks = <ExactLocationFocus>[];

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              communityRepositoryProvider.overrideWithValue(communityRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: Scaffold(
                body: Builder(
                  builder: (BuildContext context) {
                    return ElevatedButton(
                      key: const Key('open_memorial_feed'),
                      onPressed: () {
                        unawaited(
                          VerticalPinFeedSheet.show(
                            context,
                            category: HeroPinCategory.hipHopMemorial,
                            items: items,
                            onGoToExactLocation: focusCallbacks.add,
                          ),
                        );
                      },
                      child: const Text('Open'),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.byKey(const Key('open_memorial_feed')));
        await tester.pumpAndSettle();

        expect(find.text('Recent Legend'), findsOneWidget);
        expect(
          find.textContaining('HIP-HOP MEMORIALS • 1 of 2 • NEWEST'),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('feed_rail_next')));
        await tester.pumpAndSettle();

        expect(find.text('Classic Legend'), findsOneWidget);
        expect(
          find.textContaining('HIP-HOP MEMORIALS • 2 of 2 • OLDEST'),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('feed_exact_location_button')));
        await tester.pumpAndSettle();

        expect(focusCallbacks, hasLength(1));
        expect(focusCallbacks.single.itemId, equals('mem-1996'));
        expect(focusCallbacks.single.initialFeedIndex, equals(1));
        expect(focusCallbacks.single.lat, closeTo(36.1147, 1e-6));
        expect(focusCallbacks.single.lng, closeTo(-115.1728, 1e-6));
      },
    );

    testWidgets(
      'indieStream feed preserves DMCA action and caught-up Back to Newest button',
      (WidgetTester tester) async {
        _configureTallSurface(tester);

        final communityRepo = FirestoreCommunityRepository(
          liveModeOverride: () => false,
          enableLocalHiveStorage: false,
        );
        addTearDown(communityRepo.dispose);

        final now = DateTime.utc(2026, 12, 12, 10, 0);
        final items = sortTrackItemsChronological(<TrackFeedItem>[
          _makeTrackItem(
            id: 'trk-old',
            artistName: 'Older Indie Artist',
            title: 'Night Drive',
            signedAt: now.subtract(const Duration(days: 5)),
            lat: 33.748,
            lng: -84.388,
          ),
          _makeTrackItem(
            id: 'trk-new',
            artistName: 'Newest Indie Artist',
            title: 'Peachtree Bounce',
            signedAt: now.subtract(const Duration(minutes: 15)),
            lat: 33.760,
            lng: -84.395,
          ),
        ]);

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              communityRepositoryProvider.overrideWithValue(communityRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: VerticalPinFeedSheet(
                category: HeroPinCategory.indieStream,
                items: items,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Peachtree Bounce'), findsOneWidget);
        expect(
          find.textContaining('INDIE STREAMS & PODCASTS • 1 of 2 • NEWEST'),
          findsOneWidget,
        );
        expect(
          find.text('Report Copyright Infringement (DMCA)'),
          findsOneWidget,
        );

        // Advance to last item
        await tester.tap(find.byKey(const Key('feed_rail_next')));
        await tester.pumpAndSettle();
        expect(find.text('Night Drive'), findsOneWidget);

        // Tapping Next again on last item reveals caught-up footer
        await tester.tap(find.byKey(const Key('feed_rail_next')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('feed_end_caught_up')), findsOneWidget);

        // Tap Back to Newest -> returns to index 0
        await tester.tap(find.byKey(const Key('feed_back_to_newest')));
        await tester.pumpAndSettle();
        expect(find.text('Peachtree Bounce'), findsOneWidget);
        expect(
          find.textContaining('INDIE STREAMS & PODCASTS • 1 of 2 • NEWEST'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'livePins feed renders LivePinDetailCard with Presumed Innocent and hides blocked creator live',
      (WidgetTester tester) async {
        _configureTallSurface(tester);

        final communityRepo = FirestoreCommunityRepository(
          liveModeOverride: () => false,
          enableLocalHiveStorage: false,
        );
        addTearDown(communityRepo.dispose);

        final now = DateTime.utc(2026, 12, 12, 11, 0);
        final pins = sortLivePinsChronological(<LivePin>[
          _makeLivePin(
            id: 'lp-1',
            title: 'Newest Arrest Thread',
            creatorUid: 'uid-alice',
            creatorName: 'Alice',
            createdAt: now.subtract(const Duration(minutes: 5)),
            lat: 33.755,
            lng: -84.391,
          ),
          _makeLivePin(
            id: 'lp-2',
            title: 'Second Community Thread',
            creatorUid: 'uid-bob',
            creatorName: 'Bob',
            createdAt: now.subtract(const Duration(hours: 1)),
            lat: 33.745,
            lng: -84.385,
            targetType: LivePinTargetType.track,
          ),
        ]);
        final items = pins.map(LivePinFeedItem.new).toList();

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              communityRepositoryProvider.overrideWithValue(communityRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: VerticalPinFeedSheet(
                category: HeroPinCategory.livePins,
                items: items,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Newest Arrest Thread'), findsOneWidget);
        expect(
          find.text(ComplianceConstants.presumedInnocentDisclaimer),
          findsOneWidget,
        );
        expect(find.text('Copy URL'), findsOneWidget);
        expect(find.text('Text / SMS'), findsOneWidget);

        // Blocking Alice removes lp-1 live and clamps feed to lp-2
        await communityRepo.blockUser(
          blockedUid: 'uid-alice',
          blockedName: 'Alice',
          currentUid: null,
        );
        await tester.pumpAndSettle();

        expect(find.text('Newest Arrest Thread'), findsNothing);
        expect(find.text('Second Community Thread'), findsOneWidget);
        expect(find.textContaining('LIVE PINS • 1 of 1 • NEWEST'), findsOneWidget);
      },
    );

    testWidgets(
      'direct inner-content drag swipe-up at bottom edge advances page 0 -> 1 and drag-down at top edge returns 1 -> 0',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final communityRepo = FirestoreCommunityRepository(
          liveModeOverride: () => false,
          enableLocalHiveStorage: false,
        );
        addTearDown(communityRepo.dispose);

        final now = DateTime.utc(2026, 12, 12, 12, 0);
        final incidents = sortIncidentsChronological(<Incident>[
          _makeIncident(
            id: 'inc-newest',
            title: 'Newest Arrest Record',
            occurredAt: now.subtract(const Duration(minutes: 5)),
            bookingDate: now.subtract(const Duration(minutes: 5)),
            offenderName: 'Jordan Newest',
            lat: 33.7599,
            lng: -84.3999,
          ),
          _makeIncident(
            id: 'inc-second',
            title: 'Second Arrest Record',
            occurredAt: now.subtract(const Duration(hours: 1)),
            bookingDate: now.subtract(const Duration(hours: 1)),
            offenderName: 'Casey Second',
            lat: 33.7522,
            lng: -84.3922,
          ),
        ]);
        final items = incidents.map(IncidentFeedItem.new).toList();

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              communityRepositoryProvider.overrideWithValue(communityRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: VerticalPinFeedSheet(
                category: HeroPinCategory.liveCrime,
                items: items,
                scopeLabel: 'ATLANTA',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.textContaining('LIVE CRIME MAPS • 1 of 2 • NEWEST'),
          findsOneWidget,
        );

        // Scroll page 0 inner SingleChildScrollView to the bottom edge.
        final page0 = find.byKey(const Key('vertical_pin_feed_page_0'));
        final innerScrollable = find.descendant(
          of: page0,
          matching: find.byType(Scrollable),
        );
        final ScrollableState scrollState =
            tester.state<ScrollableState>(innerScrollable.first);
        scrollState.position.jumpTo(scrollState.position.maxScrollExtent);
        await tester.pump();

        // Now drag UP directly on the inner page body (NOT the HUD!) to flip to page 1.
        await tester.drag(page0, const Offset(0, -320));
        await tester.pumpAndSettle();

        expect(find.text('Second Arrest Record'), findsOneWidget);
        expect(
          find.textContaining('LIVE CRIME MAPS • 2 of 2'),
          findsOneWidget,
        );

        // Now drag DOWN directly on the top of page 1 inner body to return to page 0.
        final page1 = find.byKey(const Key('vertical_pin_feed_page_1'));
        await tester.drag(page1, const Offset(0, 320));
        await tester.pumpAndSettle();

        expect(find.text('Newest Arrest Record'), findsOneWidget);
        expect(
          find.textContaining('LIVE CRIME MAPS • 1 of 2 • NEWEST'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'show() returns null without pushing route for empty list, and Close returns null without firing callback',
      (WidgetTester tester) async {
        _configureTallSurface(tester);

        final communityRepo = FirestoreCommunityRepository(
          liveModeOverride: () => false,
          enableLocalHiveStorage: false,
        );
        addTearDown(communityRepo.dispose);

        final List<ExactLocationFocus> focusCallbacks = <ExactLocationFocus>[];
        ExactLocationFocus? emptyResult;
        ExactLocationFocus? closedResult;

        final item = IncidentFeedItem(
          _makeIncident(
            id: 'inc-single',
            title: 'Single Incident',
            occurredAt: DateTime.utc(2026, 12, 12),
            lat: 33.749,
            lng: -84.388,
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              communityRepositoryProvider.overrideWithValue(communityRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: Scaffold(
                body: Builder(
                  builder: (BuildContext context) {
                    return Column(
                      children: <Widget>[
                        ElevatedButton(
                          key: const Key('open_empty'),
                          onPressed: () {
                            unawaited(
                              VerticalPinFeedSheet.show(
                                context,
                                category: HeroPinCategory.liveCrime,
                                items: const <HeroFeedItem>[],
                                onGoToExactLocation: focusCallbacks.add,
                              ).then((ExactLocationFocus? v) {
                                emptyResult = v;
                              }),
                            );
                          },
                          child: const Text('Empty'),
                        ),
                        ElevatedButton(
                          key: const Key('open_single'),
                          onPressed: () {
                            unawaited(
                              VerticalPinFeedSheet.show(
                                context,
                                category: HeroPinCategory.liveCrime,
                                items: <HeroFeedItem>[item],
                                onGoToExactLocation: focusCallbacks.add,
                              ).then((ExactLocationFocus? v) {
                                closedResult = v;
                              }),
                            );
                          },
                          child: const Text('Single'),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.byKey(const Key('open_empty')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('vertical_pin_feed')), findsNothing);
        expect(emptyResult, isNull);
        expect(focusCallbacks, isEmpty);

        await tester.tap(find.byKey(const Key('open_single')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('vertical_pin_feed')), findsOneWidget);

        await tester.tap(find.byKey(const Key('feed_close_button')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('vertical_pin_feed')), findsNothing);
        expect(closedResult, isNull);
        expect(focusCallbacks, isEmpty);
      },
    );
  });
}
