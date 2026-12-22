import 'package:crime_maps/core/config/compliance_constants.dart';
import 'package:crime_maps/core/mock/seed_data.dart';
import 'package:crime_maps/core/theme/app_theme.dart';
import 'package:crime_maps/features/auth/presentation/auth_controller.dart';
import 'package:crime_maps/features/community/data/firestore_community_repository.dart';
import 'package:crime_maps/features/community/domain/community_models.dart';
import 'package:crime_maps/features/community/presentation/community_controller.dart';
import 'package:crime_maps/features/community/presentation/creator_pin_detail_sheet.dart';
import 'package:crime_maps/features/community/presentation/live_pins_community_screen.dart';
import 'package:crime_maps/features/community/presentation/widgets/community_thread_section.dart';
import 'package:crime_maps/features/community/presentation/widgets/follow_creator_button.dart';
import 'package:crime_maps/features/community/presentation/widgets/live_pin_share_sheet.dart';
import 'package:crime_maps/features/geo_radio/data/audio_player_service.dart';
import 'package:crime_maps/features/geo_radio/data/firestore_track_repository.dart';
import 'package:crime_maps/features/geo_radio/presentation/geo_radio_controller.dart';
import 'package:crime_maps/features/geo_radio/presentation/geo_radio_screen.dart';
import 'package:crime_maps/features/incidents/presentation/widgets/incident_detail_sheet.dart';
import 'package:crime_maps/features/map/presentation/map_controller.dart';
import 'package:crime_maps/features/memorials/domain/memorial_model.dart';
import 'package:crime_maps/features/memorials/presentation/widgets/memorial_detail_sheet.dart';
import 'package:crime_maps/features/monetization/domain/subscription_tier.dart';
import 'package:crime_maps/features/monetization/presentation/monetization_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedMonetizationController extends MonetizationController {
  _FixedMonetizationController({required this.isPro});

  final bool isPro;

  @override
  Future<EntitlementState> build() async => EntitlementState(
        isPro: isPro,
        activePlan: isPro ? SubscriptionPlan.proMonthly : SubscriptionPlan.free,
      );
}

void main() {
  group('CommunityRepository — Live Pins, Comments, Votes & Follows', () {
    test(
      'createLivePin publishes shareable URL, addLivePinComment updates count, and votes toggle cleanly',
      () async {
        final repo = FirestoreCommunityRepository(
          liveModeOverride: () => false,
        );
        addTearDown(repo.dispose);

        final initialPins = await repo.watchLivePins().first;
        expect(initialPins.length, greaterThanOrEqualTo(3));

        final created = await repo.createLivePin(
          targetType: LivePinTargetType.incident,
          targetId: 'inc-atl-002',
          title: 'Motor Vehicle Theft from Parking Deck',
          subtitle: '650 Ponce De Leon Ave NE • Atlanta, GA',
          cityKey: 'atlanta',
          lat: 33.7726,
          lng: -84.3655,
          creatorUid: 'uid-tester-1',
          creatorName: 'Alex ATL',
          initialComment: 'Deck B level 2 is clear now.',
        );

        expect(
          created.shareUrl,
          equals('https://crimemaps-515702.web.app/pin/${created.id}'),
        );
        expect(created.commentCount, equals(0));
        expect(created.isRedacted, isFalse);

        final comment = await repo.addLivePinComment(
          livePinId: created.id,
          authorUid: 'uid-tester-2',
          authorName: 'Jordan P.',
          text: 'Thanks for checking the deck!',
        );

        final updatedPin = await repo.watchLivePin(created.id).first;
        expect(updatedPin?.commentCount, equals(1));

        // Upvote -> 1 upvote, 0 downvotes
        await repo.voteLivePinComment(
          livePinId: created.id,
          commentId: comment.id,
          uid: 'uid-voter-1',
          value: 1,
        );
        var comments = await repo.watchLivePinComments(created.id).first;
        expect(comments.single.upvotes, equals(1));
        expect(comments.single.downvotes, equals(0));
        expect(
          await repo
              .watchLivePinCommentUserVote(
                livePinId: created.id,
                commentId: comment.id,
                uid: 'uid-voter-1',
              )
              .first,
          equals(1),
        );

        // Switch vote from upvote to downvote -> 0 upvotes, 1 downvote
        await repo.voteLivePinComment(
          livePinId: created.id,
          commentId: comment.id,
          uid: 'uid-voter-1',
          value: -1,
        );
        comments = await repo.watchLivePinComments(created.id).first;
        expect(comments.single.upvotes, equals(0));
        expect(comments.single.downvotes, equals(1));

        // Tap downvote again -> removes vote -> 0 upvotes, 0 downvotes
        await repo.voteLivePinComment(
          livePinId: created.id,
          commentId: comment.id,
          uid: 'uid-voter-1',
          value: -1,
        );
        comments = await repo.watchLivePinComments(created.id).first;
        expect(comments.single.upvotes, equals(0));
        expect(comments.single.downvotes, equals(0));
      },
    );

    test('toggleFollowCreator updates count and following status live',
        () async {
      final repo = FirestoreCommunityRepository(
        liveModeOverride: () => false,
      );
      addTearDown(repo.dispose);

      final beforeCount =
          await repo.watchCreatorFollowCount('artist-peachtree-noir').first;
      expect(beforeCount, equals(3));
      expect(
        await repo
            .watchIsFollowingCreator(
              followerUid: 'uid-fan-new',
              artistId: 'artist-peachtree-noir',
            )
            .first,
        isFalse,
      );

      final nowFollowing = await repo.toggleFollowCreator(
        followerUid: 'uid-fan-new',
        artistId: 'artist-peachtree-noir',
        artistName: 'Peachtree Noir',
      );
      expect(nowFollowing, isTrue);
      expect(
        await repo.watchCreatorFollowCount('artist-peachtree-noir').first,
        equals(4),
      );
      expect(
        await repo
            .watchIsFollowingCreator(
              followerUid: 'uid-fan-new',
              artistId: 'artist-peachtree-noir',
            )
            .first,
        isTrue,
      );

      final afterUnfollow = await repo.toggleFollowCreator(
        followerUid: 'uid-fan-new',
        artistId: 'artist-peachtree-noir',
        artistName: 'Peachtree Noir',
      );
      expect(afterUnfollow, isFalse);
      expect(
        await repo.watchCreatorFollowCount('artist-peachtree-noir').first,
        equals(3),
      );
    });

    test('livePinsStreamProvider & communityActionsProvider enforce guest auth',
        () async {
      final repo = FirestoreCommunityRepository(
        liveModeOverride: () => false,
      );
      addTearDown(repo.dispose);

      final container = ProviderContainer(
        overrides: <Override>[
          communityRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      final pins = await container.read(livePinsStreamProvider.future);
      expect(pins, isNotEmpty);

      await expectLater(
        () => container.read(communityActionsProvider.notifier).toggleFollow(
              artistId: 'artist-peachtree-noir',
              artistName: 'Peachtree Noir',
            ),
        throwsA(isA<CommunityAuthRequiredException>()),
      );
    });
  });

  group('Community Widgets — Auth Gating, Live Pins & Creator Pin Sheet', () {
    testWidgets(
      'Guests can view comments & follower counts, and tapping Follow or Comment opens AuthSheet',
      (WidgetTester tester) async {
        final repo = FirestoreCommunityRepository(
          liveModeOverride: () => false,
        );
        addTearDown(repo.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              communityRepositoryProvider.overrideWithValue(repo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const Scaffold(
                body: SingleChildScrollView(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: <Widget>[
                      FollowCreatorButton(
                        artistId: 'artist-peachtree-noir',
                        artistName: 'Peachtree Noir',
                      ),
                      SizedBox(height: 16),
                      CommunityThreadSection(
                        targetType: LivePinTargetType.incident,
                        targetId: 'inc-atl-001',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Guest sees live follower count & existing comment
        expect(find.text('Follow • 3'), findsOneWidget);
        expect(
          find.textContaining('Zone 5 units responded quickly'),
          findsOneWidget,
        );

        // Tapping Follow as guest opens AuthSheet
        await tester.tap(find.byKey(const ValueKey<String>('follow-creator-artist-peachtree-noir')));
        await tester.pumpAndSettle();
        expect(find.text('Sign In to Crime Maps'), findsOneWidget);

        // Dismiss AuthSheet
        Navigator.of(tester.element(find.text('Sign In to Crime Maps'))).pop();
        await tester.pumpAndSettle();

        // Tapping guest comment prompt opens AuthSheet
        await tester.tap(
          find.byKey(const Key('community_guest_signin_to_comment')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Sign In to Crime Maps'), findsOneWidget);
      },
    );

    testWidgets(
      'Signed-in user can post comment, upvote, follow creator, and publish Live Pin with copyable link',
      (WidgetTester tester) async {
        final repo = FirestoreCommunityRepository(
          liveModeOverride: () => false,
        );
        addTearDown(repo.dispose);

        String? copiedClipboardText;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (MethodCall call) async {
            if (call.method == 'Clipboard.setData') {
              final args = call.arguments as Map<dynamic, dynamic>;
              copiedClipboardText = args['text'] as String?;
            }
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger
              .setMockMethodCallHandler(SystemChannels.platform, null),
        );

        final container = ProviderContainer(
          overrides: <Override>[
            communityRepositoryProvider.overrideWithValue(repo),
          ],
        );
        addTearDown(container.dispose);

        final signedUp = await container
            .read(authControllerProvider.notifier)
            .signUpWithEmail(
              email: 'maya@crimemaps.dev',
              password: 'password123',
              displayName: 'Maya Community',
            );
        expect(signedUp, isTrue);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: Scaffold(
                body: Builder(
                  builder: (BuildContext context) => SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: <Widget>[
                        const FollowCreatorButton(
                          artistId: 'artist-peachtree-noir',
                          artistName: 'Peachtree Noir',
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                            LivePinShareSheet.show(
                              context,
                              targetType: LivePinTargetType.incident,
                              targetId: 'inc-atl-001',
                              title: 'Commercial Armed Robbery (Alleged)',
                              subtitle: '1040 Peachtree St NE • Atlanta, GA',
                              cityKey: 'atlanta',
                              lat: 33.7834,
                              lng: -84.3832,
                            );
                          },
                          child: const Text('Open Share Sheet'),
                        ),
                        const SizedBox(height: 12),
                        const CommunityThreadSection(
                          targetType: LivePinTargetType.incident,
                          targetId: 'inc-atl-001',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Toggle follow
        await tester.tap(
          find.byKey(const ValueKey<String>('follow-creator-artist-peachtree-noir')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Following • 4'), findsOneWidget);

        // Post new comment
        await tester.enterText(
          find.byKey(const Key('community_comment_input')),
          'Block reopened cleanly at 3 PM.',
        );
        await tester.tap(find.byKey(const Key('community_comment_submit')));
        await tester.pumpAndSettle();
        expect(find.text('Block reopened cleanly at 3 PM.'), findsOneWidget);

        // Upvote existing seed comment
        await tester.tap(
          find.byKey(const ValueKey<String>('upvote-comment-tcmt-inc-1')),
        );
        await tester.pumpAndSettle();
        expect(find.text('6'), findsWidgets);

        // Open LivePinShareSheet & publish
        await tester.tap(find.text('Open Share Sheet'));
        await tester.pumpAndSettle();
        expect(
          find.text(ComplianceConstants.presumedInnocentDisclaimer),
          findsOneWidget,
        );
        await tester.enterText(
          find.byKey(const Key('live_pin_opening_comment_field')),
          'Sharing live thread with neighbors.',
        );
        await tester.tap(find.byKey(const Key('live_pin_publish_button')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('live_pin_published_card')), findsOneWidget);
        expect(
          find.textContaining('https://crimemaps-515702.web.app/pin/'),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('live_pin_copy_link_button')));
        await tester.pumpAndSettle();
        expect(
          copiedClipboardText,
          startsWith('https://crimemaps-515702.web.app/pin/'),
        );
      },
    );

    testWidgets(
      'LivePinsCommunityScreen filters categories, enforces Presumed Innocent & redaction, expands threads, and jumps to map',
      (WidgetTester tester) async {
        final anchor = DateTime.utc(2026, 12, 10, 14, 0);
        final repo = FirestoreCommunityRepository(
          liveModeOverride: () => false,
          initialLivePins: <LivePin>[
            LivePin(
              id: 'lp-inc-1',
              targetType: LivePinTargetType.incident,
              targetId: 'inc-atl-001',
              title: 'Midtown Arrest Record',
              subtitle: '1040 Peachtree St NE • Atlanta, GA',
              cityKey: 'atlanta',
              lat: 33.7834,
              lng: -84.3832,
              creatorUid: 'u1',
              creatorName: 'Maya',
              initialComment: 'Live arrest pin update.',
              commentCount: 1,
              createdAt: anchor,
              lastActivityAt: anchor,
            ),
            LivePin(
              id: 'lp-redacted-1',
              targetType: LivePinTargetType.incident,
              targetId: 'inc-redacted',
              title: 'Redacted Arrest Pin',
              subtitle: 'Record redacted per free removal request',
              cityKey: 'atlanta',
              lat: 33.78,
              lng: -84.38,
              previewImageUrl: null,
              creatorUid: 'u1',
              creatorName: 'Maya',
              initialComment: '',
              isRedacted: true,
              createdAt: anchor.subtract(const Duration(minutes: 5)),
              lastActivityAt: anchor.subtract(const Duration(minutes: 5)),
            ),
            LivePin(
              id: 'lp-trk-1',
              targetType: LivePinTargetType.track,
              targetId: 'trk-atl-001',
              title: 'Midnight on I-285',
              subtitle: 'Peachtree Noir • Atlanta, GA',
              cityKey: 'atlanta',
              lat: 33.7756,
              lng: -84.3963,
              creatorUid: 'artist-peachtree-noir',
              creatorName: 'Peachtree Noir',
              initialComment: 'Tap in!',
              commentCount: 0,
              createdAt: anchor.subtract(const Duration(minutes: 10)),
              lastActivityAt: anchor.subtract(const Duration(minutes: 10)),
            ),
            LivePin(
              id: 'lp-mem-1',
              targetType: LivePinTargetType.memorial,
              targetId: 'mem-tupac-vegas',
              title: 'Tupac Shakur Memorial',
              subtitle: 'Flamingo & Koval • Las Vegas, NV',
              cityKey: 'las_vegas',
              lat: 36.1147,
              lng: -115.1636,
              creatorUid: 'u2',
              creatorName: 'Dre',
              initialComment: 'Respect forever.',
              commentCount: 0,
              createdAt: anchor.subtract(const Duration(minutes: 20)),
              lastActivityAt: anchor.subtract(const Duration(minutes: 20)),
            ),
          ],
          initialLivePinComments: <String, List<PinComment>>{
            'lp-inc-1': <PinComment>[
              PinComment(
                id: 'c-1',
                authorUid: 'u3',
                authorName: 'Devon',
                text: 'Street is clear now.',
                upvotes: 4,
                downvotes: 0,
                createdAt: anchor,
              ),
            ],
          },
        );
        addTearDown(repo.dispose);

        final container = ProviderContainer(
          overrides: <Override>[
            communityRepositoryProvider.overrideWithValue(repo),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const LivePinsCommunityScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Mandatory Presumed Innocent disclaimer rendered on incident live pins
        expect(
          find.text(ComplianceConstants.presumedInnocentDisclaimer),
          findsWidgets,
        );

        // Redacted notice rendered for redacted pin
        expect(
          find.textContaining('Record redacted per 100% free removal'),
          findsOneWidget,
        );

        // Expand inline thread for lp-inc-1
        await tester.tap(find.byKey(const ValueKey<String>('open-thread-lp-inc-1')));
        await tester.pumpAndSettle();
        expect(find.text('Street is clear now.'), findsOneWidget);

        // Filter to Memorials only
        await tester.tap(
          find.byKey(const ValueKey<String>('live-pins-filter-memorial')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Tupac Shakur Memorial'), findsOneWidget);
        expect(find.text('Midnight on I-285'), findsNothing);

        // Tap View on Map -> centers Las Vegas memorial coords and snaps to nearest Top 10 preset (Los Angeles)
        await tester.tap(
          find.byKey(const ValueKey<String>('view-on-map-lp-mem-1')),
        );
        await tester.pumpAndSettle();
        final mapState = container.read(mapControllerProvider);
        expect(mapState.activeCitySlug, equals('los_angeles'));
        expect(mapState.centerLat, closeTo(36.1147, 0.001));
        expect(mapState.centerLng, closeTo(-115.1636, 0.001));
      },
    );

    testWidgets(
      'CreatorPinDetailSheet plays audio, renders Follow/Share/Thread/DMCA, and Pro-gates 3D Stage',
      (WidgetTester tester) async {
        final track = SeedData.buildSeedTracks().first;
        final trackRepo = FirestoreTrackRepository(
          liveModeOverride: () => false,
        );
        final communityRepo = FirestoreCommunityRepository(
          liveModeOverride: () => false,
        );
        final audio = AudioPlayerService.headless();
        addTearDown(communityRepo.dispose);
        addTearDown(audio.dispose);

        final container = ProviderContainer(
          overrides: <Override>[
            trackRepositoryProvider.overrideWithValue(trackRepo),
            audioPlayerServiceProvider.overrideWithValue(audio),
            communityRepositoryProvider.overrideWithValue(communityRepo),
            monetizationControllerProvider.overrideWith(
              () => _FixedMonetizationController(isPro: false),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: Scaffold(
                body: CreatorPinDetailSheet(
                  track: track,
                  lat: 33.7756,
                  lng: -84.3963,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(track.title), findsOneWidget);
        expect(find.text('Play Now'), findsOneWidget);
        expect(find.text('3D Stage • PRO'), findsOneWidget);
        expect(find.text('Share Live Pin'), findsOneWidget);
        expect(
          find.text('Report Copyright Infringement (DMCA)'),
          findsOneWidget,
        );
        expect(find.text('Live Creator Thread'), findsOneWidget);

        // Tap Play Now -> starts playback via GeoRadioController
        await tester.tap(find.byKey(Key('creator_pin_play_${track.id}')));
        await tester.pumpAndSettle();
        expect(container.read(geoRadioControllerProvider).isPlaying, isTrue);
        expect(
          container.read(geoRadioControllerProvider).currentTrack?.id,
          equals(track.id),
        );

        // Free user tapping 3D Stage -> opens PaywallScreen
        final btn3d = find.byKey(Key('creator_pin_3d_${track.id}'));
        await tester.ensureVisible(btn3d);
        await tester.pumpAndSettle();
        await tester.tap(btn3d);
        await tester.pumpAndSettle();
        expect(find.textContaining('Pro'), findsWidgets);
      },
    );

    testWidgets(
      'IncidentDetailSheet, MemorialDetailSheet, and GeoRadioScreen include Community Thread & Share Live Pin while preserving compliance',
      (WidgetTester tester) async {
        final incident = SeedData.buildSeedIncidents().first;
        final trackRepo = FirestoreTrackRepository(
          liveModeOverride: () => false,
        );
        final communityRepo = FirestoreCommunityRepository(
          liveModeOverride: () => false,
        );
        final audio = AudioPlayerService.headless();
        addTearDown(communityRepo.dispose);
        addTearDown(audio.dispose);

        // 1. IncidentDetailSheet
        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey<String>('scope-incident'),
            overrides: <Override>[
              communityRepositoryProvider.overrideWithValue(communityRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: Scaffold(
                body: IncidentDetailSheet(incident: incident),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text(ComplianceConstants.presumedInnocentDisclaimer),
          findsOneWidget,
        );
        expect(
          find.text('Request Record Removal / Expungement'),
          findsOneWidget,
        );
        expect(
          find.byKey(Key('incident_share_live_pin_${incident.id}')),
          findsOneWidget,
        );
        expect(find.text('Live Incident Thread'), findsOneWidget);

        // 2. MemorialDetailSheet
        const memorial = HipHopMemorial(
          id: 'mem-tupac-vegas',
          artistName: 'Tupac Shakur (2Pac)',
          subtitle: 'Las Vegas Strip Corridor • Sept 13, 1996',
          dateLabel: 'Sep 13, 1996',
          cityName: 'Las Vegas',
          citySlug: 'las_vegas',
          stateCode: 'NV',
          region: MemorialRegion.westCoast,
          landmarkName: 'E Flamingo Rd & Koval Ln Intersection',
          address: 'E Flamingo Rd & Koval Ln, Las Vegas, NV 89109',
          latitude: 36.1147,
          longitude: -115.1636,
          summary: 'Documentary cultural landmark summary.',
          sourceCitation: 'Public archives',
        );
        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey<String>('scope-memorial'),
            overrides: <Override>[
              communityRepositoryProvider.overrideWithValue(communityRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const Scaffold(
                body: MemorialDetailSheet(memorial: memorial),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('memorial_sheet_share_live_pin_mem-tupac-vegas')),
          findsOneWidget,
        );
        expect(find.text('Memorial Community Thread'), findsOneWidget);

        // 3. GeoRadioScreen
        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey<String>('scope-radio'),
            overrides: <Override>[
              trackRepositoryProvider.overrideWithValue(trackRepo),
              audioPlayerServiceProvider.overrideWithValue(audio),
              communityRepositoryProvider.overrideWithValue(communityRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const GeoRadioScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final followBtn = find.byKey(
          const ValueKey<String>('follow-creator-artist-peachtree-noir'),
        );
        await tester.ensureVisible(followBtn);
        await tester.pumpAndSettle();
        expect(followBtn, findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('comments-track-trk-atl-001')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('share-live-pin-track-trk-atl-001')),
          findsOneWidget,
        );
      },
    );
  });
}
