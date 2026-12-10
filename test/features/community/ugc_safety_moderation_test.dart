import 'dart:io';

import 'package:crime_maps/core/theme/app_theme.dart';
import 'package:crime_maps/features/auth/presentation/auth_controller.dart';
import 'package:crime_maps/features/community/data/firestore_community_repository.dart';
import 'package:crime_maps/features/community/domain/community_models.dart';
import 'package:crime_maps/features/community/presentation/community_controller.dart';
import 'package:crime_maps/features/community/presentation/live_pins_community_screen.dart';
import 'package:crime_maps/features/community/presentation/widgets/community_thread_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  group('UGC Safety Repository — Content Reports & Block/Unblock', () {
    test(
      'submitContentReport succeeds for live_pin & comment and validates inputs',
      () async {
        final repo = FirestoreCommunityRepository(
          liveModeOverride: () => false,
          enableLocalHiveStorage: false,
        );
        addTearDown(repo.dispose);

        await repo.submitContentReport(
          targetType: 'live_pin',
          targetId: 'lp-atl-arrest-001',
          reason: ContentReportReason.harassment,
          details: '  Repeated personal threats in thread.  ',
          reportedAuthorUid: 'seed-user-maya',
        );

        await repo.submitContentReport(
          targetType: 'comment',
          targetId: 'cmt-seed-1',
          reason: ContentReportReason.personalInfo,
          details: 'Posted private residential street address.',
          reportedAuthorUid: 'seed-user-devon',
        );

        expect(repo.mockSubmittedReports, hasLength(2));
        final first = repo.mockSubmittedReports[0];
        expect(first.targetType, equals('live_pin'));
        expect(first.targetId, equals('lp-atl-arrest-001'));
        expect(first.reason, equals(ContentReportReason.harassment));
        expect(first.reason.wireValue, equals('harassment'));
        expect(first.details, equals('Repeated personal threats in thread.'));
        expect(first.reportedAuthorUid, equals('seed-user-maya'));

        final second = repo.mockSubmittedReports[1];
        expect(second.targetType, equals('comment'));
        expect(second.reason, equals(ContentReportReason.personalInfo));
        expect(second.reason.wireValue, equals('personal_info'));

        // Rejects invalid targetType
        await expectLater(
          () => repo.submitContentReport(
            targetType: 'invalid_type',
            targetId: 'id-1',
            reason: ContentReportReason.spam,
          ),
          throwsArgumentError,
        );

        // Rejects empty targetId
        await expectLater(
          () => repo.submitContentReport(
            targetType: 'comment',
            targetId: '   ',
            reason: ContentReportReason.spam,
          ),
          throwsArgumentError,
        );
      },
    );

    test(
      'blockUser & unblockUser update watchBlockedUserIds immediately and persist via Hive CE across restarts',
      () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'crimemaps_ugc_hive_test_',
        );
        Hive.init(tempDir.path);
        const boxName = 'blocked_users_restart_test';
        addTearDown(() async {
          if (Hive.isBoxOpen(boxName)) {
            await Hive.box<dynamic>(boxName).close();
          }
          await Hive.deleteBoxFromDisk(boxName);
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        });

        final repoSession1 = FirestoreCommunityRepository(
          liveModeOverride: () => false,
          blockedUsersBoxName: boxName,
        );

        expect(await repoSession1.watchBlockedUserIds(null).first, isEmpty);

        // Self-block is rejected
        await expectLater(
          () => repoSession1.blockUser(
            blockedUid: 'uid-self',
            blockedName: 'Me',
            currentUid: 'uid-self',
          ),
          throwsArgumentError,
        );

        // Block an abusive user as guest
        await repoSession1.blockUser(
          blockedUid: 'uid-bad-actor',
          blockedName: 'Bad Actor',
          currentUid: null,
        );
        expect(
          await repoSession1.watchBlockedUserIds(null).first,
          contains('uid-bad-actor'),
        );
        repoSession1.dispose();

        // Simulate app restart with a brand-new repository instance
        final repoSession2 = FirestoreCommunityRepository(
          liveModeOverride: () => false,
          blockedUsersBoxName: boxName,
        );
        addTearDown(repoSession2.dispose);

        final restoredIds = await repoSession2
            .watchBlockedUserIds(null)
            .firstWhere((Set<String> ids) => ids.contains('uid-bad-actor'));
        expect(restoredIds, contains('uid-bad-actor'));

        final restoredLabels = await repoSession2
            .watchBlockedUsers(null)
            .firstWhere((Map<String, String> m) => m.containsKey('uid-bad-actor'));
        expect(restoredLabels['uid-bad-actor'], equals('Bad Actor'));

        // Unblock restores cleanly
        await repoSession2.unblockUser(
          blockedUid: 'uid-bad-actor',
          currentUid: null,
        );
        expect(
          await repoSession2.watchBlockedUserIds(null).first,
          isNot(contains('uid-bad-actor')),
        );
      },
    );
  });

  group('UGC Safety Widgets — Report Dialog, Live Pin & Comment Blocking', () {
    testWidgets(
      'Reporting a Live Pin validates reason selection, submits report, and shows confirmation',
      (WidgetTester tester) async {
        final anchor = DateTime.utc(2026, 12, 10, 14, 0);
        final repo = FirestoreCommunityRepository(
          liveModeOverride: () => false,
          enableLocalHiveStorage: false,
          initialLivePins: <LivePin>[
            LivePin(
              id: 'lp-report-1',
              targetType: LivePinTargetType.incident,
              targetId: 'inc-atl-001',
              title: 'Midtown Arrest Record',
              subtitle: '1040 Peachtree St NE • Atlanta, GA',
              cityKey: 'atlanta',
              lat: 33.7834,
              lng: -84.3832,
              creatorUid: 'uid-creator-a',
              creatorName: 'Maya R.',
              initialComment: 'Initial update.',
              commentCount: 1,
              createdAt: anchor,
              lastActivityAt: anchor,
            ),
          ],
        );
        addTearDown(repo.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              communityRepositoryProvider.overrideWithValue(repo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const LivePinsCommunityScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Open card overflow menu and tap "Report Live Pin"
        await tester.tap(
          find.byKey(const ValueKey<String>('live-pin-menu-lp-report-1')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('report-live-pin-lp-report-1')),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('report_content_dialog')), findsOneWidget);

        // Submitting before picking a reason shows inline validation
        final submitBtn = find.byKey(const Key('report_content_submit_button'));
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();
        expect(
          find.text('Please select a reason for this report.'),
          findsOneWidget,
        );
        expect(repo.mockSubmittedReports, isEmpty);

        // Select Hate Speech reason & enter optional details
        final reasonTile = find.byKey(
          const ValueKey<String>('report-reason-hate_speech'),
        );
        await tester.ensureVisible(reasonTile);
        await tester.tap(reasonTile);
        await tester.pumpAndSettle();

        final detailsField =
            find.byKey(const Key('report_content_details_field'));
        await tester.ensureVisible(detailsField);
        await tester.enterText(detailsField, 'Abusive slurs in pin title.');

        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        // Confirmation message is immediately shown
        expect(
          find.text('Report submitted for moderation review'),
          findsOneWidget,
        );
        expect(repo.mockSubmittedReports, hasLength(1));
        expect(repo.mockSubmittedReports.single.targetType, equals('live_pin'));
        expect(
          repo.mockSubmittedReports.single.targetId,
          equals('lp-report-1'),
        );
        expect(
          repo.mockSubmittedReports.single.reason,
          equals(ContentReportReason.hateSpeech),
        );
        expect(
          repo.mockSubmittedReports.single.details,
          equals('Abusive slurs in pin title.'),
        );
        expect(
          repo.mockSubmittedReports.single.reportedAuthorUid,
          equals('uid-creator-a'),
        );

        await tester.tap(find.byKey(const Key('report_content_done_button')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('report_content_dialog')), findsNothing);
      },
    );

    testWidgets(
      'Blocking a user immediately hides their Live Pins & comments, and unblocking restores visibility',
      (WidgetTester tester) async {
        final anchor = DateTime.utc(2026, 12, 10, 14, 0);
        final repo = FirestoreCommunityRepository(
          liveModeOverride: () => false,
          enableLocalHiveStorage: false,
          initialLivePins: <LivePin>[
            LivePin(
              id: 'lp-keep-1',
              targetType: LivePinTargetType.incident,
              targetId: 'inc-atl-001',
              title: 'Midtown Traffic Update',
              subtitle: 'Atlanta, GA',
              cityKey: 'atlanta',
              lat: 33.7834,
              lng: -84.3832,
              creatorUid: 'uid-good-user',
              creatorName: 'Good Neighbor',
              initialComment: 'Lanes are moving.',
              commentCount: 2,
              createdAt: anchor,
              lastActivityAt: anchor,
            ),
            LivePin(
              id: 'lp-troll-1',
              targetType: LivePinTargetType.track,
              targetId: 'trk-troll-1',
              title: 'Spam Drop From Troll',
              subtitle: 'Atlanta, GA',
              cityKey: 'atlanta',
              lat: 33.77,
              lng: -84.39,
              creatorUid: 'uid-troll',
              creatorName: 'Spam Troll',
              initialComment: 'Buy fake followers here!',
              commentCount: 0,
              createdAt: anchor.subtract(const Duration(minutes: 5)),
              lastActivityAt: anchor.subtract(const Duration(minutes: 5)),
            ),
          ],
          initialLivePinComments: <String, List<PinComment>>{
            'lp-keep-1': <PinComment>[
              PinComment(
                id: 'cmt-good-1',
                authorUid: 'uid-good-user',
                authorName: 'Good Neighbor',
                text: 'Verified clear at 2pm.',
                upvotes: 3,
                downvotes: 0,
                createdAt: anchor.subtract(const Duration(minutes: 4)),
              ),
              PinComment(
                id: 'cmt-troll-1',
                authorUid: 'uid-troll',
                authorName: 'Spam Troll',
                text: 'Spammy harassment reply.',
                upvotes: 0,
                downvotes: 2,
                createdAt: anchor.subtract(const Duration(minutes: 2)),
              ),
            ],
          },
        );
        addTearDown(repo.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              communityRepositoryProvider.overrideWithValue(repo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const LivePinsCommunityScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Both Live Pins are initially visible; no blocked chip yet
        expect(find.text('Midtown Traffic Update'), findsOneWidget);
        expect(find.text('Spam Drop From Troll'), findsOneWidget);
        expect(
          find.byKey(const Key('blocked_users_hidden_chip')),
          findsNothing,
        );

        // Expand lp-keep-1 thread: both comments visible
        await tester.tap(
          find.byKey(const ValueKey<String>('open-thread-lp-keep-1')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Verified clear at 2pm.'), findsOneWidget);
        expect(find.text('Spammy harassment reply.'), findsOneWidget);
        expect(find.text('2 comments'), findsOneWidget);

        // Block Spam Troll from their comment's ⋮ menu
        final trollCommentMenu = find.byKey(
          const ValueKey<String>('comment-menu-cmt-troll-1'),
        );
        await tester.ensureVisible(trollCommentMenu);
        await tester.pumpAndSettle();
        await tester.tap(trollCommentMenu);
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('block-comment-author-cmt-troll-1')),
        );
        await tester.pumpAndSettle();

        // Confirm block dialog
        await tester.tap(find.byKey(const Key('confirm_block_user_button')));
        await tester.pumpAndSettle();

        // Immediately hidden: BOTH the troll's Live Pin AND their comment disappear!
        expect(find.text('Spam Drop From Troll'), findsNothing);
        expect(find.text('Spammy harassment reply.'), findsNothing);
        expect(find.text('Midtown Traffic Update'), findsOneWidget);
        expect(find.text('Verified clear at 2pm.'), findsOneWidget);
        expect(find.text('1 comment'), findsOneWidget);

        // "Blocked users hidden (1)" chip appears
        expect(
          find.byKey(const Key('blocked_users_hidden_chip')),
          findsOneWidget,
        );
        expect(
          find.textContaining('Blocked users hidden (1)'),
          findsOneWidget,
        );

        // Tap chip to open Manage Blocked Users sheet and Unblock
        await tester.tap(find.byKey(const Key('blocked_users_hidden_chip')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('manage_blocked_users_sheet')),
          findsOneWidget,
        );
        expect(find.text('Spam Troll'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey<String>('unblock-user-uid-troll')),
        );
        await tester.pumpAndSettle();

        // Dismiss sheet -> Live Pin and comment are immediately restored!
        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('blocked_users_hidden_chip')),
          findsNothing,
        );
        expect(find.text('Spammy harassment reply.'), findsOneWidget);
        expect(find.text('2 comments'), findsOneWidget);

        // Scroll down the vertical Live Pins ListView to verify the unblocked user's card is restored
        await tester.scrollUntilVisible(
          find.text('Spam Drop From Troll'),
          250,
          scrollable: find.descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          ),
        );
        expect(find.text('Spam Drop From Troll'), findsOneWidget);
      },
    );

    testWidgets(
      'Comment ⋮ menu supports reporting comments and hides Block option on own comments',
      (WidgetTester tester) async {
        final anchor = DateTime.utc(2026, 12, 10, 14, 0);
        final repo = FirestoreCommunityRepository(
          liveModeOverride: () => false,
          enableLocalHiveStorage: false,
          initialTargetComments: <String, List<PinComment>>{
            'incident_inc-self-check': <PinComment>[
              PinComment(
                id: 'cmt-other-1',
                authorUid: 'uid-other-person',
                authorName: 'Other User',
                text: 'Comment from another member.',
                upvotes: 0,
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

        final signedUp = await container
            .read(authControllerProvider.notifier)
            .signUpWithEmail(
              email: 'alex@crimemaps.dev',
              password: 'password123',
              displayName: 'Alex Author',
            );
        expect(signedUp, isTrue);

        final ownComment = await container
            .read(communityActionsProvider.notifier)
            .addComment(
              targetType: LivePinTargetType.incident,
              targetId: 'inc-self-check',
              text: 'My own verified comment.',
            );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const Scaffold(
                body: SingleChildScrollView(
                  padding: EdgeInsets.all(16),
                  child: CommunityThreadSection(
                    targetType: LivePinTargetType.incident,
                    targetId: 'inc-self-check',
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Own comment menu: shows Report comment, does NOT show Block Alex Author
        await tester.tap(
          find.byKey(ValueKey<String>('comment-menu-${ownComment.id}')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Report comment'), findsOneWidget);
        expect(
          find.byKey(ValueKey<String>('block-comment-author-${ownComment.id}')),
          findsNothing,
        );

        // Dismiss popup menu
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();

        // Other user's comment menu: shows Report comment AND Block Other User
        await tester.tap(
          find.byKey(const ValueKey<String>('comment-menu-cmt-other-1')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Report comment'), findsOneWidget);
        expect(find.text('Block Other User'), findsOneWidget);

        // Report other user's comment
        await tester.tap(
          find.byKey(const ValueKey<String>('report-comment-cmt-other-1')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('report-reason-spam')),
        );
        await tester.pumpAndSettle();
        final submitBtn = find.byKey(const Key('report_content_submit_button'));
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(
          find.text('Report submitted for moderation review'),
          findsOneWidget,
        );
        expect(repo.mockSubmittedReports, hasLength(1));
        expect(repo.mockSubmittedReports.single.targetType, 'comment');
        expect(
          repo.mockSubmittedReports.single.targetId,
          'cmt-other-1',
        );
      },
    );
  });
}
