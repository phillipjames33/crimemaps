import 'dart:typed_data';

import 'package:crime_maps/core/config/compliance_constants.dart';
import 'package:crime_maps/core/theme/app_theme.dart';
import 'package:crime_maps/features/auth/domain/auth_user.dart';
import 'package:crime_maps/features/auth/presentation/auth_controller.dart';
import 'package:crime_maps/features/auth/presentation/auth_sheet.dart';
import 'package:crime_maps/features/creator_portal/data/creator_upload_repository.dart';
import 'package:crime_maps/features/creator_portal/domain/track_upload_request.dart';
import 'package:crime_maps/features/creator_portal/presentation/creator_portal_screen.dart';
import 'package:crime_maps/features/geo_radio/domain/track_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CreatorUploadRepository Unit Tests', () {
    late CreatorUploadRepository repository;

    setUp(() {
      repository = CreatorUploadRepositoryImpl();
    });

    test('blocks upload with RightsWarrantyViolationException when owns100Percent is false', () async {
      final TrackUploadRequest request = TrackUploadRequest(
        artistId: 'artist-test',
        artistName: 'Test Artist',
        title: 'Test Song',
        genre: 'Southern Hip-Hop',
        citySlug: 'atlanta',
        cityName: 'Atlanta',
        stateCode: 'GA',
        zipCode: '30308',
        audioFileName: 'song.mp3',
        audioMimeType: 'audio/mpeg',
        audioSizeBytes: 1024 * 1024,
        owns100Percent: false,
        signedName: 'Valid Signature',
        signedAt: DateTime.now().toUtc(),
        attestationVersion: ComplianceConstants.rightsAttestationVersion,
      );

      expect(
        () => repository.uploadTrack(request),
        throwsA(isA<RightsWarrantyViolationException>()),
      );
    });

    test('blocks upload with RightsWarrantyViolationException when signedName is too short', () async {
      final TrackUploadRequest request = TrackUploadRequest(
        artistId: 'artist-test',
        artistName: 'Test Artist',
        title: 'Test Song',
        genre: 'Southern Hip-Hop',
        citySlug: 'atlanta',
        cityName: 'Atlanta',
        stateCode: 'GA',
        zipCode: '30308',
        audioFileName: 'song.mp3',
        audioMimeType: 'audio/mpeg',
        audioSizeBytes: 1024 * 1024,
        owns100Percent: true,
        signedName: 'A',
        signedAt: DateTime.now().toUtc(),
        attestationVersion: ComplianceConstants.rightsAttestationVersion,
      );

      expect(
        () => repository.uploadTrack(request),
        throwsA(isA<RightsWarrantyViolationException>()),
      );
    });

    test('blocks upload with RightsWarrantyViolationException when audio MIME is invalid', () async {
      final TrackUploadRequest request = TrackUploadRequest(
        artistId: 'artist-test',
        artistName: 'Test Artist',
        title: 'Test Song',
        genre: 'Southern Hip-Hop',
        citySlug: 'atlanta',
        cityName: 'Atlanta',
        stateCode: 'GA',
        zipCode: '30308',
        audioFileName: 'song.ogg',
        audioMimeType: 'audio/ogg',
        audioSizeBytes: 1024 * 1024,
        owns100Percent: true,
        signedName: 'Valid Signature',
        signedAt: DateTime.now().toUtc(),
        attestationVersion: ComplianceConstants.rightsAttestationVersion,
      );

      expect(
        () => repository.uploadTrack(request),
        throwsA(isA<RightsWarrantyViolationException>()),
      );
    });

    test('blocks upload with RightsWarrantyViolationException when file exceeds 25 MB', () async {
      final TrackUploadRequest request = TrackUploadRequest(
        artistId: 'artist-test',
        artistName: 'Test Artist',
        title: 'Test Song',
        genre: 'Southern Hip-Hop',
        citySlug: 'atlanta',
        cityName: 'Atlanta',
        stateCode: 'GA',
        zipCode: '30308',
        audioFileName: 'song.mp3',
        audioMimeType: 'audio/mpeg',
        audioSizeBytes: ComplianceConstants.maxAudioUploadBytes + 1,
        owns100Percent: true,
        signedName: 'Valid Signature',
        signedAt: DateTime.now().toUtc(),
        attestationVersion: ComplianceConstants.rightsAttestationVersion,
      );

      expect(
        () => repository.uploadTrack(request),
        throwsA(isA<RightsWarrantyViolationException>()),
      );
    });

    test('succeeds and creates IndieTrack when warranty, format, and size are valid', () async {
      final TrackUploadRequest request = TrackUploadRequest(
        artistId: 'artist-test',
        artistName: 'Test Artist',
        title: 'Valid Track',
        genre: 'Southern Hip-Hop',
        citySlug: 'atlanta',
        cityName: 'Atlanta',
        stateCode: 'GA',
        zipCode: '30308',
        audioFileName: 'valid.mp3',
        audioMimeType: 'audio/mpeg',
        audioSizeBytes: 3 * 1024 * 1024,
        owns100Percent: true,
        signedName: 'Marcus Vance',
        signedAt: DateTime.now().toUtc(),
        attestationVersion: ComplianceConstants.rightsAttestationVersion,
      );

      final IndieTrack track = await repository.uploadTrack(request);

      expect(track.id, isNotEmpty);
      expect(track.title, equals('Valid Track'));
      expect(track.artistName, equals('Test Artist'));
      expect(track.rightsWarranty.owns100Percent, isTrue);
      expect(track.rightsWarranty.signedName, equals('Marcus Vance'));
      expect(track.status, equals(TrackStatus.active));
    });

    test('supports M4A (audio/mp4) podcast uploads, cover art payload, and progress updates', () async {
      final List<double> progressEvents = <double>[];
      final TrackUploadRequest request = TrackUploadRequest(
        artistId: 'host-test',
        artistName: 'Peachtree Files',
        title: 'True Crime Episode 1',
        genre: 'Podcast / True Crime',
        citySlug: 'atlanta',
        cityName: 'Atlanta',
        stateCode: 'GA',
        zipCode: '30308',
        audioFileName: 'episode_01.m4a',
        audioMimeType: 'audio/x-m4a',
        audioSizeBytes: 512000,
        owns100Percent: true,
        signedName: 'Jordan Blake',
        signedAt: DateTime.now().toUtc(),
        attestationVersion: ComplianceConstants.rightsAttestationVersion,
      );

      final Uint8List wavBytes = generateDemoWavBytes();
      expect(wavBytes.length, greaterThan(44));
      expect(String.fromCharCodes(wavBytes.sublist(0, 4)), equals('RIFF'));
      expect(String.fromCharCodes(wavBytes.sublist(8, 12)), equals('WAVE'));

      final IndieTrack track = await repository.uploadTrack(
        request,
        binaryPayload: UploadBinaryPayload(
          audioBytes: wavBytes,
          coverBytes: Uint8List.fromList(<int>[0x89, 0x50, 0x4E, 0x47]),
          coverFileName: 'cover.png',
          coverMimeType: 'image/png',
        ),
        onProgress: progressEvents.add,
      );

      expect(track.genre, equals('Podcast / True Crime'));
      expect(track.status, equals(TrackStatus.active));
      expect(progressEvents, isNotEmpty);
      expect(progressEvents.last, equals(1.0));
      expect(
        CreatorUploadRepositoryImpl.normalizeAudioMimeType('audio/x-m4a', 'ep.m4a'),
        equals('audio/mp4'),
      );
      expect(
        CreatorUploadRepositoryImpl.sanitizeFileName('../../my track (1).m4a', 'm4a'),
        equals('my_track_1_.m4a'),
      );
    });

    test('blocks live Firebase upload with CreatorAuthRequiredException when signed out', () async {
      final CreatorUploadRepository liveRepo = CreatorUploadRepositoryImpl(
        liveModeOverride: () => true,
        currentUidOverride: () => null,
      );
      final TrackUploadRequest request = TrackUploadRequest(
        artistId: 'artist-anon',
        artistName: 'Unsigned Host',
        title: 'Live Episode',
        genre: 'Podcast / Culture & News',
        citySlug: 'atlanta',
        cityName: 'Atlanta',
        stateCode: 'GA',
        zipCode: '30308',
        audioFileName: 'demo.wav',
        audioMimeType: 'audio/wav',
        audioSizeBytes: 24044,
        owns100Percent: true,
        signedName: 'Jordan Blake',
        signedAt: DateTime.now().toUtc(),
        attestationVersion: ComplianceConstants.rightsAttestationVersion,
      );

      expect(
        () => liveRepo.uploadTrack(
          request,
          binaryPayload: UploadBinaryPayload(audioBytes: generateDemoWavBytes()),
        ),
        throwsA(isA<CreatorAuthRequiredException>()),
      );
    });
  });

  group('CreatorPortalController & Screen Widget Tests', () {
    testWidgets('shows signed-out live auth gate card with 1-tap Sign In to Publish button', (WidgetTester tester) async {
      final CreatorUploadRepository liveRepo = CreatorUploadRepositoryImpl(
        liveModeOverride: () => true,
        currentUidOverride: () => null,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            creatorUploadRepositoryProvider.overrideWithValue(liveRepo),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const CreatorPortalScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('creator_auth_gate_card')), findsOneWidget);
      expect(find.byKey(const Key('creator_sign_in_button')), findsOneWidget);
      expect(
        find.text('Sign in with your email and phone number to publish'),
        findsOneWidget,
      );
      expect(find.text('Sign In to Publish'), findsOneWidget);
      expect(find.text('Indie Stream/Podcast Distribution'), findsOneWidget);

      // Tapping Sign In to Publish opens AuthSheet requiring email & phone.
      await tester.tap(find.byKey(const Key('creator_sign_in_button')));
      await tester.pumpAndSettle();

      expect(find.byType(AuthSheet), findsOneWidget);
      expect(find.byKey(const Key('auth_phone_field')), findsOneWidget);
      expect(
        find.text('Phone Number (Required to Publish)'),
        findsOneWidget,
      );
    });

    testWidgets(
      'already signed-in user missing phone number sees publisher contact gate, saves phone, and unlocks publishing',
      (WidgetTester tester) async {
        final ProviderContainer container = ProviderContainer();
        addTearDown(container.dispose);

        // Sign in without a phone number (e.g. Google/Email without phone).
        await container
            .read(authControllerProvider.notifier)
            .signInWithProvider(AuthProviderType.google);
        expect(container.read(authControllerProvider).user?.phoneNumber, isNull);

        IndieTrack? publishedTrack;

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: CreatorPortalScreen(
                onTrackPublished: (IndieTrack track) {
                  publishedTrack = track;
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Auth Gate banner for missing phone number must appear.
        expect(find.byKey(const Key('creator_auth_gate_card')), findsOneWidget);
        expect(
          find.text('Email & phone number required to publish'),
          findsOneWidget,
        );
        expect(find.byKey(const Key('creator_add_phone_button')), findsOneWidget);
        expect(find.text('Add Phone Number to Publish'), findsOneWidget);

        // Tap Add Phone Number to Publish -> opens AuthSheet with publisher contact form.
        await tester.tap(find.byKey(const Key('creator_add_phone_button')));
        await tester.pumpAndSettle();

        expect(
          find.text('Publisher Contact Required (Email & Phone)'),
          findsOneWidget,
        );
        expect(find.byKey(const Key('auth_phone_field')), findsOneWidget);
        expect(find.byKey(const Key('auth_save_contact_button')), findsOneWidget);

        // Enter valid phone number and save.
        await tester.enterText(
          find.byKey(const Key('auth_phone_field')),
          '(405) 555-0199',
        );
        await tester.ensureVisible(
          find.byKey(const Key('auth_save_contact_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('auth_save_contact_button')));
        await tester.pumpAndSettle();

        // Sheet dismissed, phone saved, and auth gate banner is now gone!
        expect(find.byType(AuthSheet), findsNothing);
        expect(
          container.read(authControllerProvider).user?.phoneNumber,
          equals('+14055550199'),
        );
        expect(find.byKey(const Key('creator_auth_gate_card')), findsNothing);

        // Complete upload form and publish cleanly.
        await tester.tap(find.byKey(const Key('creator_demo_audio_button')));
        await tester.pumpAndSettle();

        final Finder checkboxFinder =
            find.byKey(const Key('creator_warranty_checkbox'));
        await tester.ensureVisible(checkboxFinder);
        await tester.pumpAndSettle();
        await tester.tap(checkboxFinder);
        await tester.pumpAndSettle();

        final Finder signatureField =
            find.byKey(const Key('creator_signature_field'));
        await tester.ensureVisible(signatureField);
        await tester.pumpAndSettle();
        await tester.enterText(signatureField, 'Marcus Vance');
        await tester.pumpAndSettle();

        final Finder uploadButton =
            find.byKey(const Key('creator_upload_submit_button'));
        await tester.ensureVisible(uploadButton);
        await tester.pumpAndSettle();
        await tester.tap(uploadButton);
        await tester.pumpAndSettle();

        expect(publishedTrack, isNotNull);
        expect(publishedTrack!.rightsWarranty.owns100Percent, isTrue);
      },
    );

    testWidgets(
      'tapping upload while signed in without phone opens AuthSheet instead of uploading until phone is saved',
      (WidgetTester tester) async {
        final ProviderContainer container = ProviderContainer();
        addTearDown(container.dispose);

        await container
            .read(authControllerProvider.notifier)
            .signInWithProvider(AuthProviderType.apple);

        IndieTrack? publishedTrack;

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: CreatorPortalScreen(
                onTrackPublished: (IndieTrack track) {
                  publishedTrack = track;
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Fill out audio, warranty, and signature.
        await tester.tap(find.byKey(const Key('creator_demo_audio_button')));
        await tester.pumpAndSettle();

        final Finder checkboxFinder =
            find.byKey(const Key('creator_warranty_checkbox'));
        await tester.ensureVisible(checkboxFinder);
        await tester.pumpAndSettle();
        await tester.tap(checkboxFinder);
        await tester.pumpAndSettle();

        final Finder signatureField =
            find.byKey(const Key('creator_signature_field'));
        await tester.ensureVisible(signatureField);
        await tester.pumpAndSettle();
        await tester.enterText(signatureField, 'Jordan Blake');
        await tester.pumpAndSettle();

        // Tap Upload -> should open AuthSheet for Publisher Contact, NOT upload yet.
        final Finder uploadButton =
            find.byKey(const Key('creator_upload_submit_button'));
        await tester.ensureVisible(uploadButton);
        await tester.pumpAndSettle();
        await tester.tap(uploadButton);
        await tester.pumpAndSettle();

        expect(publishedTrack, isNull);
        expect(find.byType(AuthSheet), findsOneWidget);
        expect(
          find.text('Publisher Contact Required (Email & Phone)'),
          findsOneWidget,
        );

        // Save valid phone number -> sheet dismisses and upload completes!
        await tester.enterText(
          find.byKey(const Key('auth_phone_field')),
          '405-555-0199',
        );
        await tester.ensureVisible(
          find.byKey(const Key('auth_save_contact_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('auth_save_contact_button')));
        await tester.pumpAndSettle();

        expect(find.byType(AuthSheet), findsNothing);
        expect(
          container.read(authControllerProvider).user?.phoneNumber,
          equals('+14055550199'),
        );
        expect(publishedTrack, isNotNull);
        expect(publishedTrack!.rightsWarranty.signedName, equals('Jordan Blake'));
      },
    );
    testWidgets('enforces 100% warranty checkbox and signature before enabling upload', (WidgetTester tester) async {
      IndieTrack? publishedTrack;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: CreatorPortalScreen(
              onTrackPublished: (IndieTrack track) {
                publishedTrack = track;
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify portal elements render
      expect(find.text('Creator Portal'), findsOneWidget);
      expect(find.text('Publish New Track'), findsOneWidget);
      expect(find.byKey(const Key('creator_rights_warranty_card')), findsOneWidget);

      final Finder uploadButton = find.byKey(const Key('creator_upload_submit_button'));
      expect(uploadButton, findsOneWidget);

      // Verify button is disabled initially
      final ElevatedButton initialButtonWidget = tester.widget<ElevatedButton>(uploadButton);
      expect(initialButtonWidget.onPressed, isNull);

      // Tap demo audio to fill in audio file, track title, and artist name
      final Finder demoButton = find.byKey(const Key('creator_demo_audio_button'));
      expect(demoButton, findsOneWidget);
      await tester.tap(demoButton);
      await tester.pumpAndSettle();

      // Button should still be disabled because warranty checkbox and signature are missing
      final ElevatedButton postDemoButtonWidget = tester.widget<ElevatedButton>(uploadButton);
      expect(postDemoButtonWidget.onPressed, isNull);

      // Check the 100% rights warranty box
      final Finder checkboxFinder = find.byKey(const Key('creator_warranty_checkbox'));
      await tester.ensureVisible(checkboxFinder);
      await tester.pumpAndSettle();
      await tester.tap(checkboxFinder);
      await tester.pumpAndSettle();

      // Still disabled because signature is empty
      final ElevatedButton postCheckButtonWidget = tester.widget<ElevatedButton>(uploadButton);
      expect(postCheckButtonWidget.onPressed, isNull);

      // Type the legal signature
      final Finder signatureField = find.byKey(const Key('creator_signature_field'));
      await tester.ensureVisible(signatureField);
      await tester.pumpAndSettle();
      await tester.enterText(signatureField, 'Marcus Vance');
      await tester.pumpAndSettle();

      // Now the button MUST be enabled!
      final ElevatedButton enabledButtonWidget = tester.widget<ElevatedButton>(uploadButton);
      expect(enabledButtonWidget.onPressed, isNotNull);

      // Tap upload button
      await tester.ensureVisible(uploadButton);
      await tester.pumpAndSettle();
      await tester.tap(uploadButton);
      await tester.pumpAndSettle();

      // Verify track was published and callback fired
      expect(publishedTrack, isNotNull);
      expect(publishedTrack!.rightsWarranty.owns100Percent, isTrue);
      expect(publishedTrack!.rightsWarranty.signedName, equals('Marcus Vance'));
    });
  });
}
