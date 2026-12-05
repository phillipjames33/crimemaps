import 'package:crime_maps/core/theme/app_theme.dart';
import 'package:crime_maps/features/auth/data/firebase_auth_repository.dart';
import 'package:crime_maps/features/auth/domain/auth_user.dart';
import 'package:crime_maps/features/auth/presentation/auth_controller.dart';
import 'package:crime_maps/features/auth/presentation/auth_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthController & AuthSheet Tests', () {
    test('signUpWithEmail, signOut, and signInWithProvider update state', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(authControllerProvider).isAuthenticated, isFalse);

      final created = await container
          .read(authControllerProvider.notifier)
          .signUpWithEmail(
            email: 'artist@crimemaps.dev',
            password: 'securePassword1',
            displayName: 'Zone Six Indie',
            isArtist: true,
          );
      expect(created, isTrue);

      final signedInState = container.read(authControllerProvider);
      expect(signedInState.isAuthenticated, isTrue);
      expect(signedInState.user?.displayName, equals('Zone Six Indie'));
      expect(signedInState.user?.isArtist, isTrue);

      await container.read(authControllerProvider.notifier).signOut();
      expect(container.read(authControllerProvider).isAuthenticated, isFalse);

      final googleOk = await container
          .read(authControllerProvider.notifier)
          .signInWithProvider(AuthProviderType.google);
      expect(googleOk, isTrue);
      expect(
        container.read(authControllerProvider).user?.provider,
        equals(AuthProviderType.google),
      );
    });

    test('signInWithEmail rejects short passwords cleanly', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final ok = await container
          .read(authControllerProvider.notifier)
          .signInWithEmail(email: 'user@example.com', password: '123');
      expect(ok, isFalse);
      expect(
        container.read(authControllerProvider).errorMessage,
        contains('at least 6 characters'),
      );
    });

    testWidgets('AuthSheet renders guest notice and completes email sign-in', (
      WidgetTester tester,
    ) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Scaffold(
              body: AuthSheet(),
            ),
          ),
        ),
      );

      expect(find.text('Sign In to Crime Maps'), findsOneWidget);
      expect(
        find.textContaining('100% free record removal requests never require an account'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('auth_email_field')),
        'phillip@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('auth_password_field')),
        'password123',
      );
      await tester.ensureVisible(find.byKey(const Key('auth_submit_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('auth_submit_button')));
      await tester.pumpAndSettle();

      expect(container.read(authControllerProvider).isAuthenticated, isTrue);
      expect(
        container.read(authControllerProvider).user?.email,
        equals('phillip@example.com'),
      );
    });

    test('deleteAccount permanently clears signed-in user state', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(authControllerProvider.notifier).signUpWithEmail(
            email: 'delete-me@crimemaps.dev',
            password: 'password123',
            displayName: 'Temp User',
          );
      expect(container.read(authControllerProvider).isAuthenticated, isTrue);

      final deleted =
          await container.read(authControllerProvider.notifier).deleteAccount();
      expect(deleted, isTrue);
      expect(container.read(authControllerProvider).isAuthenticated, isFalse);
      expect(container.read(authControllerProvider).user, isNull);
    });

    test('normalizePhoneNumber validates 10-15 digits and normalizes cleanly', () {
      expect(
        FirebaseAuthRepository.normalizePhoneNumber('(405) 555-0199', required: true),
        equals('+14055550199'),
      );
      expect(
        FirebaseAuthRepository.normalizePhoneNumber('+44 20 7946 0958', required: true),
        equals('+442079460958'),
      );
      expect(
        FirebaseAuthRepository.normalizePhoneNumber('   '),
        isNull,
      );
      expect(
        () => FirebaseAuthRepository.normalizePhoneNumber('', required: true),
        throwsA(
          isA<AuthFailureException>().having(
            (AuthFailureException e) => e.message,
            'message',
            equals('Enter a valid phone number (at least 10 digits).'),
          ),
        ),
      );
      expect(
        () => FirebaseAuthRepository.normalizePhoneNumber('555-0199', required: true),
        throwsA(isA<AuthFailureException>()),
      );
      expect(
        () => FirebaseAuthRepository.normalizePhoneNumber('1234567890123456', required: true),
        throwsA(isA<AuthFailureException>()),
      );
    });

    test('signInWithEmail and signUpWithEmail enforce phone when requirePhoneNumber is true', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final missingPhoneOk = await container
          .read(authControllerProvider.notifier)
          .signInWithEmail(
            email: 'creator@crimemaps.dev',
            password: 'password123',
            phoneNumber: '555-0199',
            requirePhoneNumber: true,
          );
      expect(missingPhoneOk, isFalse);
      expect(
        container.read(authControllerProvider).errorMessage,
        contains('Enter a valid phone number (at least 10 digits).'),
      );

      final validSignInOk = await container
          .read(authControllerProvider.notifier)
          .signInWithEmail(
            email: 'creator@crimemaps.dev',
            password: 'password123',
            phoneNumber: '(405) 555-0199',
            requirePhoneNumber: true,
          );
      expect(validSignInOk, isTrue);
      expect(
        container.read(authControllerProvider).user?.phoneNumber,
        equals('+14055550199'),
      );
      expect(container.read(authControllerProvider).hasPublisherContact, isTrue);

      await container.read(authControllerProvider.notifier).signOut();

      final badSignUp = await container
          .read(authControllerProvider.notifier)
          .signUpWithEmail(
            email: 'newartist@crimemaps.dev',
            password: 'password123',
            displayName: 'New Artist',
            requirePhoneNumber: true,
          );
      expect(badSignUp, isFalse);

      final goodSignUp = await container
          .read(authControllerProvider.notifier)
          .signUpWithEmail(
            email: 'newartist@crimemaps.dev',
            password: 'password123',
            displayName: 'New Artist',
            phoneNumber: '405-555-0199',
            requirePhoneNumber: true,
          );
      expect(goodSignUp, isTrue);
      expect(
        container.read(authControllerProvider).user?.phoneNumber,
        equals('+14055550199'),
      );
    });

    test('updatePublisherContact validates and updates email and phoneNumber', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container
          .read(authControllerProvider.notifier)
          .signInWithProvider(AuthProviderType.google);
      expect(container.read(authControllerProvider).user?.phoneNumber, isNull);
      expect(container.read(authControllerProvider).hasPublisherContact, isFalse);

      final badUpdate = await container
          .read(authControllerProvider.notifier)
          .updatePublisherContact(
            email: 'artist@crimemaps.dev',
            phoneNumber: '12345',
          );
      expect(badUpdate, isFalse);
      expect(
        container.read(authControllerProvider).errorMessage,
        contains('Enter a valid phone number (at least 10 digits).'),
      );

      final goodUpdate = await container
          .read(authControllerProvider.notifier)
          .updatePublisherContact(
            email: 'artist@crimemaps.dev',
            phoneNumber: '(405) 555-0199',
          );
      expect(goodUpdate, isTrue);
      expect(
        container.read(authControllerProvider).user?.email,
        equals('artist@crimemaps.dev'),
      );
      expect(
        container.read(authControllerProvider).user?.phoneNumber,
        equals('+14055550199'),
      );
      expect(container.read(authControllerProvider).hasPublisherContact, isTrue);
    });

    testWidgets(
      'AuthSheet(requirePublisherContact: true) rejects missing phone and succeeds with valid email + phone',
      (WidgetTester tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: Scaffold(
                body: Builder(
                  builder: (BuildContext context) {
                    return ElevatedButton(
                      onPressed: () {
                        showAuthSheet(context, requirePublisherContact: true);
                      },
                      child: const Text('Open Publish Auth'),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Publish Auth'));
        await tester.pumpAndSettle();

        expect(find.text('Sign In to Publish'), findsOneWidget);
        expect(find.byKey(const Key('auth_phone_field')), findsOneWidget);

        // Attempt sign-in with email + password but missing phone number.
        await tester.enterText(
          find.byKey(const Key('auth_email_field')),
          'indie@crimemaps.dev',
        );
        await tester.enterText(
          find.byKey(const Key('auth_password_field')),
          'password123',
        );
        await tester.ensureVisible(find.byKey(const Key('auth_submit_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('auth_submit_button')));
        await tester.pumpAndSettle();

        expect(container.read(authControllerProvider).isAuthenticated, isFalse);
        expect(
          find.textContaining('Enter a valid phone number (at least 10 digits).'),
          findsOneWidget,
        );

        // Now provide a valid phone number and submit.
        await tester.enterText(
          find.byKey(const Key('auth_phone_field')),
          '(405) 555-0199',
        );
        await tester.ensureVisible(find.byKey(const Key('auth_submit_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('auth_submit_button')));
        await tester.pumpAndSettle();

        expect(container.read(authControllerProvider).isAuthenticated, isTrue);
        expect(
          container.read(authControllerProvider).user?.phoneNumber,
          equals('+14055550199'),
        );
        // Modal sheet dismissed cleanly after valid email + phone sign-in.
        expect(find.byType(AuthSheet), findsNothing);
      },
    );

    testWidgets(
      'AuthSheet(requirePublisherContact: true) keeps sheet open after provider sign-in without phone until saved',
      (WidgetTester tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: Scaffold(
                body: Builder(
                  builder: (BuildContext context) {
                    return ElevatedButton(
                      onPressed: () {
                        showAuthSheet(context, requirePublisherContact: true);
                      },
                      child: const Text('Open Publish Auth'),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Publish Auth'));
        await tester.pumpAndSettle();

        // Sign in with Google (no phone number yet).
        await tester.ensureVisible(find.byKey(const Key('auth_google_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('auth_google_button')));
        await tester.pumpAndSettle();

        // Sheet MUST remain open with the Publisher Contact Required form.
        expect(find.byType(AuthSheet), findsOneWidget);
        expect(
          find.text('Publisher Contact Required (Email & Phone)'),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('auth_save_contact_button')),
          findsOneWidget,
        );

        // Save valid phone number.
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

        expect(
          container.read(authControllerProvider).user?.phoneNumber,
          equals('+14055550199'),
        );
        // Sheet dismisses once contact is saved.
        expect(find.byType(AuthSheet), findsNothing);
      },
    );

    testWidgets(
      'AuthSheet profile view displays phone number and allows editing it',
      (WidgetTester tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        await container.read(authControllerProvider.notifier).signInWithEmail(
              email: 'artist@crimemaps.dev',
              password: 'password123',
              phoneNumber: '(405) 555-0199',
            );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const Scaffold(
                body: AuthSheet(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('+14055550199'), findsOneWidget);
        expect(find.byKey(const Key('auth_edit_contact_button')), findsOneWidget);

        await tester.tap(find.byKey(const Key('auth_edit_contact_button')));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('auth_phone_field')),
          '(404) 555-0142',
        );
        await tester.ensureVisible(
          find.byKey(const Key('auth_save_contact_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('auth_save_contact_button')));
        await tester.pumpAndSettle();

        expect(
          container.read(authControllerProvider).user?.phoneNumber,
          equals('+14045550142'),
        );
        expect(find.text('+14045550142'), findsOneWidget);
      },
    );
  });
}
