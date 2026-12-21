import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crime_maps/core/config/compliance_constants.dart';
import 'package:crime_maps/core/theme/app_theme.dart';
import 'package:crime_maps/features/auth/domain/auth_user.dart';
import 'package:crime_maps/features/auth/presentation/auth_controller.dart';
import 'package:crime_maps/features/auth/presentation/auth_sheet.dart';
import 'package:crime_maps/features/creator_portal/data/creator_upload_repository.dart';
import 'package:crime_maps/features/creator_portal/domain/track_upload_request.dart';
import 'package:crime_maps/features/creator_portal/presentation/audio_file_picker_helper.dart';
import 'package:crime_maps/features/creator_portal/presentation/creator_portal_screen.dart';
import 'package:crime_maps/features/geo_radio/domain/track_model.dart';
import 'package:crime_maps/features/map/presentation/creator_pin_placement.dart';
import 'package:file_picker/file_picker.dart';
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

    test('normalizes all M4A, AAC, MP4, MP3, and WAV MIME variants cleanly', () {
      const List<String> m4aMimes = <String>[
        'audio/mp4',
        'audio/x-m4a',
        'audio/m4a',
        'audio/aac',
        'audio/mp4a-latm',
        'audio/mp4; codecs="mp4a.40.2"',
        'video/mp4',
        'application/octet-stream',
        '',
      ];
      for (final String mime in m4aMimes) {
        expect(
          CreatorUploadRepositoryImpl.normalizeAudioMimeType(mime, 'voice_memo.m4a'),
          equals('audio/mp4'),
          reason: 'Expected $mime + .m4a to normalize to audio/mp4',
        );
      }

      // Uppercase extension & bare M4A MIME variants
      expect(
        CreatorUploadRepositoryImpl.normalizeAudioMimeType('', 'TRACK.M4A'),
        equals('audio/mp4'),
      );
      expect(
        CreatorUploadRepositoryImpl.normalizeAudioMimeType('audio/x-m4a', ''),
        equals('audio/mp4'),
      );
      expect(
        CreatorUploadRepositoryImpl.normalizeAudioMimeType('audio/m4a', ''),
        equals('audio/mp4'),
      );
      expect(
        CreatorUploadRepositoryImpl.normalizeAudioMimeType('audio/mp4a-latm', ''),
        equals('audio/mp4'),
      );

      // AAC, MP4 audio, MP3, WAV variants
      expect(
        CreatorUploadRepositoryImpl.normalizeAudioMimeType('audio/aac', 'clip.aac'),
        equals('audio/aac'),
      );
      expect(
        CreatorUploadRepositoryImpl.normalizeAudioMimeType('', 'session.mp4'),
        equals('audio/mp4'),
      );
      expect(
        CreatorUploadRepositoryImpl.normalizeAudioMimeType('audio/mp3', 'beat.mp3'),
        equals('audio/mpeg'),
      );
      expect(
        CreatorUploadRepositoryImpl.normalizeAudioMimeType('audio/wave', 'master.wav'),
        equals('audio/wav'),
      );

      // Unsupported formats must remain blocked
      expect(
        CreatorUploadRepositoryImpl.normalizeAudioMimeType('audio/ogg', 'clip.ogg'),
        isNull,
      );
      expect(
        CreatorUploadRepositoryImpl.normalizeAudioMimeType(
          'application/octet-stream',
          'payload.exe',
        ),
        isNull,
      );
      expect(
        CreatorUploadRepositoryImpl.normalizeAudioMimeType('video/quicktime', 'clip.mov'),
        isNull,
      );
    });

    test('builds SettableMetadata with canonical audio/mp4 contentType and rights warranty for M4A', () {
      final DateTime signedAt = DateTime.utc(2026, 6, 1, 14, 30);
      final metadata = CreatorUploadRepositoryImpl.buildAudioUploadMetadata(
        normalizedAudioMime: 'audio/mp4',
        signedName: '  Jordan Blake  ',
        signedAtUtc: signedAt,
        attestationVersion: ComplianceConstants.rightsAttestationVersion,
      );

      expect(metadata.contentType, equals('audio/mp4'));
      expect(metadata.customMetadata?['owns100Percent'], equals('true'));
      expect(metadata.customMetadata?['signedName'], equals('Jordan Blake'));
      expect(metadata.customMetadata?['signedAt'], equals('2026-06-01T14:30:00.000Z'));
      expect(
        metadata.customMetadata?['attestationVersion'],
        equals(ComplianceConstants.rightsAttestationVersion),
      );
    });

    test('describes Firebase Storage and filesystem upload failures clearly', () {
      final String unauthorizedMsg = CreatorUploadRepositoryImpl.describeUploadFailure(
        FirebaseException(plugin: 'firebase_storage', code: 'unauthorized'),
        fileName: 'track.m4a',
        normalizedMime: 'audio/mp4',
      );
      expect(unauthorizedMsg, contains('track.m4a'));
      expect(unauthorizedMsg, contains('audio/mp4'));
      expect(unauthorizedMsg, contains('25 MB'));

      final String fsMsg = CreatorUploadRepositoryImpl.describeUploadFailure(
        const FileSystemException('Cannot open file', '/tmp/track.m4a'),
        fileName: 'track.m4a',
        normalizedMime: 'audio/mp4',
      );
      expect(fsMsg, contains('Could not read "track.m4a"'));
    });

    test('accepts M4A uploads across all MIME variants in CreatorUploadRepository.uploadTrack', () async {
      for (final String mime in const <String>[
        'audio/mp4',
        'audio/x-m4a',
        'audio/m4a',
        'audio/aac',
        'audio/mp4a-latm',
      ]) {
        final TrackUploadRequest req = TrackUploadRequest(
          artistId: 'artist-m4a',
          artistName: 'Atlanta Indie',
          title: 'M4A Test ($mime)',
          genre: 'Southern Hip-Hop',
          citySlug: 'atlanta',
          cityName: 'Atlanta',
          stateCode: 'GA',
          zipCode: '30308',
          audioFileName: 'master_take.m4a',
          audioMimeType: mime,
          audioSizeBytes: 128000,
          owns100Percent: true,
          signedName: 'Jordan Blake',
          signedAt: DateTime.now().toUtc(),
          attestationVersion: ComplianceConstants.rightsAttestationVersion,
        );

        final IndieTrack published = await repository.uploadTrack(
          req,
          binaryPayload: UploadBinaryPayload(
            audioBytes: Uint8List.fromList(<int>[0x00, 0x00, 0x00, 0x20, 0x66, 0x74, 0x79, 0x70]),
          ),
        );
        expect(published.status, equals(TrackStatus.active));
        expect(published.title, equals('M4A Test ($mime)'));
      }
    });
  });

  group('AudioFilePickerHelper Platform & M4A Validation Tests', () {
    test('uses FileType.audio without allowedExtensions on Android and iOS so M4A is never greyed out', () {
      final AudioPickerRequestConfig androidConfig = resolveAudioPickerConfig(
        isWeb: false,
        platform: TargetPlatform.android,
      );
      expect(androidConfig.type, equals(FileType.audio));
      expect(androidConfig.allowedExtensions, isNull);
      expect(androidConfig.withData, isFalse);
      expect(androidConfig.withReadStream, isTrue);

      final AudioPickerRequestConfig iosConfig = resolveAudioPickerConfig(
        isWeb: false,
        platform: TargetPlatform.iOS,
      );
      expect(iosConfig.type, equals(FileType.audio));
      expect(iosConfig.allowedExtensions, isNull);
      expect(iosConfig.withReadStream, isTrue);
    });

    test('uses FileType.custom with mp3/wav/m4a/aac/mp4 on Web and Desktop', () {
      final AudioPickerRequestConfig webConfig = resolveAudioPickerConfig(
        isWeb: true,
        platform: TargetPlatform.android,
      );
      expect(webConfig.type, equals(FileType.custom));
      expect(
        webConfig.allowedExtensions,
        containsAll(<String>['mp3', 'wav', 'm4a', 'aac', 'mp4']),
      );
      expect(webConfig.withData, isTrue);
      expect(webConfig.withReadStream, isFalse);

      final AudioPickerRequestConfig desktopConfig = resolveAudioPickerConfig(
        isWeb: false,
        platform: TargetPlatform.windows,
      );
      expect(desktopConfig.type, equals(FileType.custom));
      expect(
        desktopConfig.allowedExtensions,
        containsAll(<String>['mp3', 'wav', 'm4a', 'aac', 'mp4']),
      );
      expect(desktopConfig.withData, isFalse);
      expect(desktopConfig.withReadStream, isTrue);
    });

    test('validates Android content:// M4A via readStream fallback and normalizes to audio/mp4', () async {
      final Uint8List fakeM4a = Uint8List.fromList(<int>[0, 0, 0, 32, 102, 116, 121, 112, 77, 52, 65, 32]);
      final PlatformFile androidContentFile = PlatformFile(
        name: 'Voice_Recording_001.M4A',
        size: fakeM4a.length,
        path: 'content://com.android.providers.media.documents/document/audio%3A1042',
        readStream: Stream<List<int>>.value(fakeM4a),
      );

      final ValidatedPickedAudio validated = await validateAndReadPickedAudio(
        androidContentFile,
        isWeb: false,
      );

      expect(validated.fileName, equals('Voice_Recording_001.M4A'));
      expect(validated.normalizedMimeType, equals('audio/mp4'));
      expect(validated.localPath, isNull);
      expect(validated.bytes, equals(fakeM4a));
      expect(validated.sizeBytes, equals(fakeM4a.length));
    });

    test('recovers M4A extension from path when OS omits extension in PlatformFile.name', () async {
      final Uint8List fakeM4a = Uint8List.fromList(<int>[1, 2, 3, 4, 5, 6, 7, 8]);
      final PlatformFile noExtFile = PlatformFile(
        name: '1000012345',
        size: fakeM4a.length,
        path: '/data/user/0/app/cache/file_picker/studio_mix.m4a',
        bytes: fakeM4a,
      );

      final ValidatedPickedAudio validated = await validateAndReadPickedAudio(
        noExtFile,
        isWeb: false,
      );

      expect(validated.fileName, equals('studio_mix.m4a'));
      expect(validated.normalizedMimeType, equals('audio/mp4'));
      expect(validated.localPath, equals('/data/user/0/app/cache/file_picker/studio_mix.m4a'));
    });

    test('rejects unsupported formats, empty files, and oversized M4A files cleanly', () async {
      final PlatformFile unsupported = PlatformFile(
        name: 'recording.ogg',
        size: 1024,
        bytes: Uint8List.fromList(<int>[1, 2, 3]),
      );
      await expectLater(
        () => validateAndReadPickedAudio(unsupported, isWeb: true),
        throwsA(isA<AudioPickValidationException>()),
      );

      final PlatformFile emptyM4a = PlatformFile(
        name: 'empty.m4a',
        size: 0,
        bytes: Uint8List(0),
      );
      await expectLater(
        () => validateAndReadPickedAudio(emptyM4a, isWeb: true),
        throwsA(isA<AudioPickValidationException>()),
      );

      final PlatformFile hugeM4a = PlatformFile(
        name: 'huge.m4a',
        size: ComplianceConstants.maxAudioUploadBytes + 1024,
        path: '/tmp/huge.m4a',
      );
      await expectLater(
        () => validateAndReadPickedAudio(hugeM4a, isWeb: false),
        throwsA(isA<AudioPickValidationException>()),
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

    testWidgets('picks an M4A file, displays normalized audio/mp4 MIME, and publishes cleanly', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      IndieTrack? publishedTrack;
      final Uint8List m4aBytes = Uint8List.fromList(
        <int>[0x00, 0x00, 0x00, 0x20, 0x66, 0x74, 0x79, 0x70, 0x4D, 0x34, 0x41, 0x20],
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: CreatorPortalScreen(
              pickAudioOverride: () async => PlatformFile(
                name: 'atl_freestyle.m4a',
                size: m4aBytes.length,
                bytes: m4aBytes,
              ),
              onTrackPublished: (IndieTrack track) {
                publishedTrack = track;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('creator_pick_file_button')));
      await tester.pumpAndSettle();

      expect(find.text('atl_freestyle.m4a'), findsOneWidget);
      expect(find.textContaining('audio/mp4'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('creator_track_title_field')),
        'Westside M4A Freestyle',
      );
      await tester.enterText(
        find.byKey(const Key('creator_artist_name_field')),
        'Zone 6 Collective',
      );

      final Finder checkboxFinder = find.byKey(const Key('creator_warranty_checkbox'));
      await tester.ensureVisible(checkboxFinder);
      await tester.pumpAndSettle();
      await tester.tap(checkboxFinder);
      await tester.pumpAndSettle();

      final Finder signatureField = find.byKey(const Key('creator_signature_field'));
      await tester.ensureVisible(signatureField);
      await tester.pumpAndSettle();
      await tester.enterText(signatureField, 'Jordan Blake');
      await tester.pumpAndSettle();

      final Finder uploadButton = find.byKey(const Key('creator_upload_submit_button'));
      await tester.ensureVisible(uploadButton);
      await tester.pumpAndSettle();
      await tester.tap(uploadButton);
      await tester.pumpAndSettle();

      expect(publishedTrack, isNotNull);
      expect(publishedTrack!.title, equals('Westside M4A Freestyle'));
      expect(publishedTrack!.status, equals(TrackStatus.active));
      expect(publishedTrack!.rightsWarranty.owns100Percent, isTrue);
    });

    test('buildCoverUploadMetadata sets cleanArtworkCertified and rejects >5 MB cover images', () async {
      final metadata = CreatorUploadRepositoryImpl.buildCoverUploadMetadata(
        normalizedCoverMime: 'image/jpeg',
      );
      expect(metadata.contentType, equals('image/jpeg'));
      expect(metadata.customMetadata?['cleanArtworkCertified'], equals('true'));
      expect(
        metadata.customMetadata?['noNudityPolicyVersion'],
        equals(ComplianceConstants.noNudityPolicyVersion),
      );

      final CreatorUploadRepositoryImpl repo = CreatorUploadRepositoryImpl();
      final CoverPhotoSafetyResult oversizedRes = await repo.screenCoverPhoto(
        imageBytes: Uint8List(ComplianceConstants.maxCoverImageUploadBytes + 1),
        mimeType: 'image/jpeg',
      );
      expect(oversizedRes.allowed, isFalse);
      expect(oversizedRes.reason, contains('5 MB'));

      final TrackUploadRequest req = TrackUploadRequest(
        artistId: 'artist-cover',
        artistName: 'Clean Artist',
        title: 'Clean Cover Track',
        genre: 'Southern Hip-Hop',
        citySlug: 'atlanta',
        cityName: 'Atlanta',
        stateCode: 'GA',
        zipCode: '30308',
        audioFileName: 'track.mp3',
        audioMimeType: 'audio/mpeg',
        audioSizeBytes: 1024,
        owns100Percent: true,
        signedName: 'Jordan Blake',
        signedAt: DateTime.now().toUtc(),
        attestationVersion: ComplianceConstants.rightsAttestationVersion,
      );
      expect(
        () => repo.uploadTrack(
          req,
          binaryPayload: UploadBinaryPayload(
            audioBytes: generateDemoWavBytes(),
            coverBytes:
                Uint8List(ComplianceConstants.maxCoverImageUploadBytes + 1),
            coverFileName: 'huge.jpg',
            coverMimeType: 'image/jpeg',
          ),
        ),
        throwsA(isA<RightsWarrantyViolationException>()),
      );
    });

    testWidgets(
      'displays Photo Safety & No-Nudity Settings, blocks flagged photos with generic fallback, and requires clean-artwork certification for custom photos',
      (WidgetTester tester) async {
        // 1x1 transparent PNG bytes so Image.memory renders cleanly in test.
        final Uint8List validTinyPng = Uint8List.fromList(<int>[
          0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
          0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
          0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
          0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
          0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
          0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
          0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
          0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
          0x42, 0x60, 0x82,
        ]);

        bool shouldBlockCover = true;
        final _ScreeningStubRepository screeningRepo = _ScreeningStubRepository(
          onScreen: () => shouldBlockCover
              ? const CoverPhotoSafetyResult(
                  allowed: false,
                  reason:
                      'Photo blocked by Crime Maps No-Nudity Policy: nude or explicit images are not allowed.',
                )
              : const CoverPhotoSafetyResult(allowed: true),
        );

        IndieTrack? publishedTrack;

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              creatorUploadRepositoryProvider.overrideWithValue(screeningRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: CreatorPortalScreen(
                pickCoverOverride: () async => PlatformFile(
                  name: 'candidate_cover.png',
                  size: validTinyPng.length,
                  bytes: validTinyPng,
                ),
                onTrackPublished: (IndieTrack track) {
                  publishedTrack = track;
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('creator_photo_safety_card')), findsOneWidget);
        expect(find.byKey(const Key('creator_no_nudity_badge')), findsOneWidget);
        expect(find.byKey(const Key('creator_generic_cover_switch')), findsOneWidget);

        // 1. Flagged photo is blocked immediately -> red banner + switches to Generic Artwork.
        await tester.ensureVisible(find.byKey(const Key('creator_pick_cover_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('creator_pick_cover_button')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('creator_cover_blocked_banner')), findsOneWidget);
        expect(find.textContaining('No-Nudity Policy'), findsWidgets);
        expect(
          find.text('Official Generic Crime Maps Cover Art'),
          findsOneWidget,
        );

        // 2. Turn off Generic Artwork switch and pick a clean photo -> requires clean artwork checkbox.
        shouldBlockCover = false;
        final Finder genericSwitch =
            find.byKey(const Key('creator_generic_cover_switch'));
        await tester.ensureVisible(genericSwitch);
        await tester.pumpAndSettle();
        await tester.tap(genericSwitch);
        await tester.pumpAndSettle();

        final Finder pickCoverBtn =
            find.byKey(const Key('creator_pick_cover_button'));
        await tester.ensureVisible(pickCoverBtn);
        await tester.pumpAndSettle();
        await tester.tap(pickCoverBtn);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('creator_cover_blocked_banner')), findsNothing);
        expect(
          find.byKey(const Key('creator_clean_artwork_checkbox')),
          findsOneWidget,
        );

        // Fill audio, rights warranty, and signature -> button MUST remain disabled until clean-artwork box is checked!
        final Finder demoAudioBtn =
            find.byKey(const Key('creator_demo_audio_button'));
        await tester.ensureVisible(demoAudioBtn);
        await tester.pumpAndSettle();
        await tester.tap(demoAudioBtn);
        await tester.pumpAndSettle();

        final Finder warrantyBox = find.byKey(const Key('creator_warranty_checkbox'));
        await tester.ensureVisible(warrantyBox);
        await tester.pumpAndSettle();
        await tester.tap(warrantyBox);
        await tester.pumpAndSettle();

        final Finder sigField = find.byKey(const Key('creator_signature_field'));
        await tester.ensureVisible(sigField);
        await tester.pumpAndSettle();
        await tester.enterText(sigField, 'Jordan Blake');
        await tester.pumpAndSettle();

        final Finder uploadBtn = find.byKey(const Key('creator_upload_submit_button'));
        expect(tester.widget<ElevatedButton>(uploadBtn).onPressed, isNull);

        // Check clean-artwork no-nudity box -> upload unlocks and publishes!
        final Finder cleanBox = find.byKey(const Key('creator_clean_artwork_checkbox'));
        await tester.ensureVisible(cleanBox);
        await tester.pumpAndSettle();
        await tester.tap(cleanBox);
        await tester.pumpAndSettle();

        expect(tester.widget<ElevatedButton>(uploadBtn).onPressed, isNotNull);

        await tester.ensureVisible(uploadBtn);
        await tester.pumpAndSettle();
        await tester.tap(uploadBtn);
        await tester.pumpAndSettle();

        expect(publishedTrack, isNotNull);
        expect(publishedTrack!.status, equals(TrackStatus.active));
      },
    );

    test('CreatorPinPlacement maps Brooklyn & NYC boroughs to New York instead of Oklahoma City', () {
      final IndieTrack brooklynTrack = IndieTrack(
        id: 'trk-brooklyn-test',
        artistId: 'artist-ny',
        artistName: 'Big Fame',
        title: 'Brooklyn Nights',
        genre: 'Southern Hip-Hop',
        audioUrl: 'https://example.com/audio.mp3',
        coverArtUrl: ComplianceConstants.genericTrackCoverUrl,
        durationSec: 180,
        citySlug: 'brooklyn',
        cityName: 'Brooklyn',
        stateCode: 'NY',
        zipCode: '11226',
        rightsWarranty: RightsWarranty(
          owns100Percent: true,
          signedName: 'Test Artist',
          signedAt: DateTime.utc(2026, 12, 1),
          version: ComplianceConstants.rightsAttestationVersion,
        ),
        status: TrackStatus.active,
        playCount: 0,
        likeCount: 0,
      );

      final preset = CreatorPinPlacement.resolveCityPreset(brooklynTrack);
      expect(preset.citySlug, equals('new_york'));
      expect(preset.stateCode, equals('NY'));
    });
  });
}

class _ScreeningStubRepository extends CreatorUploadRepositoryImpl {
  final CoverPhotoSafetyResult Function() onScreen;

  _ScreeningStubRepository({required this.onScreen});

  @override
  Future<CoverPhotoSafetyResult> screenCoverPhoto({
    required Uint8List imageBytes,
    required String mimeType,
  }) async {
    return onScreen();
  }
}
