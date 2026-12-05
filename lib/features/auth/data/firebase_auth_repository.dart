import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../../core/config/app_env.dart';
import '../../../core/services/firebase_bootstrap.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';

part 'firebase_auth_repository.g.dart';

class AuthFailureException implements Exception {
  const AuthFailureException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Firebase Auth + `users/{uid}` Firestore profile implementation with
/// seamless local mock fallback for offline/emulator runs.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository() {
    if (_useLiveFirebase) {
      _firebaseSub = fb.FirebaseAuth.instance.authStateChanges().listen(
        (fb.User? user) {
          if (user == null) {
            _emitUser(null);
            return;
          }
          final mapped = _mapFirebaseUser(
            user,
            existingPhone: _currentUser?.uid == user.uid
                ? _currentUser?.phoneNumber
                : null,
          );
          _emitUser(mapped);
          unawaited(_hydratePhoneFromFirestore(mapped));
        },
      );
      final existing = fb.FirebaseAuth.instance.currentUser;
      if (existing != null) {
        final mapped = _mapFirebaseUser(existing);
        _currentUser = mapped;
        unawaited(_hydratePhoneFromFirestore(mapped));
      }
    }
  }

  static const Uuid _uuid = Uuid();

  /// Strips formatting characters and validates a 10–15 digit phone number,
  /// returning a normalized E.164-style string (e.g. `+14055550199`).
  ///
  /// Throws [AuthFailureException] when invalid or when [required] is true and
  /// [rawPhone] is blank.
  static String? normalizePhoneNumber(
    String? rawPhone, {
    bool required = false,
  }) {
    final String trimmed = rawPhone?.trim() ?? '';
    if (trimmed.isEmpty) {
      if (required) {
        throw const AuthFailureException(
          'Enter a valid phone number (at least 10 digits).',
        );
      }
      return null;
    }
    if (!RegExp(r'^[+\d\s\-\(\)\.]+$').hasMatch(trimmed)) {
      throw const AuthFailureException(
        'Enter a valid phone number (at least 10 digits).',
      );
    }
    final String digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10 || digits.length > 15) {
      throw const AuthFailureException(
        'Enter a valid phone number (at least 10 digits).',
      );
    }
    if (digits.length == 10) {
      return '+1$digits';
    }
    return '+$digits';
  }

  static String _validateEmail(String email) {
    final String trimmed = email.trim().toLowerCase();
    if (!trimmed.contains('@') || trimmed.length < 5) {
      throw const AuthFailureException('Enter a valid email address.');
    }
    return trimmed;
  }

  final StreamController<AppUser?> _controller =
      StreamController<AppUser?>.broadcast();
  StreamSubscription<fb.User?>? _firebaseSub;
  AppUser? _currentUser;

  bool get _useLiveFirebase =>
      !AppEnv.useMockData && FirebaseBootstrap.isFirebaseReady;

  void dispose() {
    unawaited(_firebaseSub?.cancel());
    unawaited(_controller.close());
  }

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Stream<AppUser?> watchAuthState() async* {
    yield _currentUser;
    yield* _controller.stream;
  }

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
    String? phoneNumber,
    bool requirePhoneNumber = false,
  }) async {
    final trimmedEmail = _validateEmail(email);
    if (password.length < 6) {
      throw const AuthFailureException(
        'Password must be at least 6 characters.',
      );
    }
    final String? normalizedPhone = normalizePhoneNumber(
      phoneNumber,
      required: requirePhoneNumber,
    );

    if (_useLiveFirebase) {
      try {
        final cred = await fb.FirebaseAuth.instance.signInWithEmailAndPassword(
          email: trimmedEmail,
          password: password,
        );
        final fbUser = cred.user;
        if (fbUser == null) {
          throw const AuthFailureException('Sign-in returned no user profile.');
        }
        AppUser mapped = _mapFirebaseUser(
          fbUser,
          overridePhone: normalizedPhone,
        );
        if (mapped.phoneNumber == null) {
          mapped = await _hydratePhoneFromFirestore(mapped);
        }
        await _syncUserDocument(mapped);
        _emitUser(mapped);
        return mapped;
      } on fb.FirebaseAuthException catch (e) {
        throw AuthFailureException(e.message ?? 'Authentication failed.');
      }
    }

    final fallbackName = trimmedEmail.split('@').first;
    final demoUser = AppUser(
      uid: 'usr-${_uuid.v4().substring(0, 8)}',
      email: trimmedEmail,
      displayName: _titleCase(fallbackName),
      phoneNumber: normalizedPhone,
      provider: AuthProviderType.email,
      createdAt: DateTime.now().toUtc(),
    );
    _emitUser(demoUser);
    return demoUser;
  }

  @override
  Future<AppUser> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
    bool isArtist = false,
    String? phoneNumber,
    bool requirePhoneNumber = false,
  }) async {
    final trimmedName = displayName.trim();
    if (trimmedName.length < 2) {
      throw const AuthFailureException('Enter your display name.');
    }
    final trimmedEmail = _validateEmail(email);
    if (password.length < 6) {
      throw const AuthFailureException(
        'Password must be at least 6 characters.',
      );
    }
    final String? normalizedPhone = normalizePhoneNumber(
      phoneNumber,
      required: requirePhoneNumber,
    );

    if (_useLiveFirebase) {
      try {
        final cred =
            await fb.FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: trimmedEmail,
          password: password,
        );
        final fbUser = cred.user;
        if (fbUser == null) {
          throw const AuthFailureException('Account creation failed.');
        }
        await fbUser.updateDisplayName(trimmedName);
        final mapped = AppUser(
          uid: fbUser.uid,
          email: trimmedEmail,
          displayName: trimmedName,
          phoneNumber: normalizedPhone,
          isArtist: isArtist,
          provider: AuthProviderType.email,
          createdAt: DateTime.now().toUtc(),
        );
        await _syncUserDocument(mapped);
        _emitUser(mapped);
        return mapped;
      } on fb.FirebaseAuthException catch (e) {
        throw AuthFailureException(e.message ?? 'Account creation failed.');
      }
    }

    final created = AppUser(
      uid: 'usr-${_uuid.v4().substring(0, 8)}',
      email: trimmedEmail,
      displayName: trimmedName,
      phoneNumber: normalizedPhone,
      isArtist: isArtist,
      provider: AuthProviderType.email,
      createdAt: DateTime.now().toUtc(),
    );
    _emitUser(created);
    return created;
  }

  @override
  Future<AppUser> signInWithProvider(AuthProviderType provider) async {
    if (_useLiveFirebase) {
      try {
        final fb.AuthProvider authProvider = switch (provider) {
          AuthProviderType.google => fb.GoogleAuthProvider(),
          AuthProviderType.apple => fb.AppleAuthProvider(),
          AuthProviderType.email || AuthProviderType.demo =>
            fb.GoogleAuthProvider(),
        };
        final cred =
            await fb.FirebaseAuth.instance.signInWithProvider(authProvider);
        final fbUser = cred.user;
        if (fbUser == null) {
          throw const AuthFailureException('Provider sign-in cancelled.');
        }
        AppUser mapped = _mapFirebaseUser(fbUser, overrideProvider: provider);
        mapped = await _hydratePhoneFromFirestore(mapped);
        await _syncUserDocument(mapped);
        _emitUser(mapped);
        return mapped;
      } on fb.FirebaseAuthException catch (e) {
        throw AuthFailureException(e.message ?? 'Provider sign-in failed.');
      }
    }

    final label = provider == AuthProviderType.apple ? 'Apple' : 'Google';
    final demoUser = AppUser(
      uid: 'usr-${provider.name}-${_uuid.v4().substring(0, 6)}',
      email: '${provider.name}.user@crimemaps.local',
      displayName: 'Crime Maps $label User',
      isArtist: true,
      provider: provider,
      createdAt: DateTime.now().toUtc(),
    );
    _emitUser(demoUser);
    return demoUser;
  }

  @override
  Future<AppUser> updatePublisherContact({
    required String email,
    required String phoneNumber,
  }) async {
    final AppUser? existing = _currentUser;
    if (existing == null) {
      throw const AuthFailureException(
        'Please sign in before saving publisher contact details.',
      );
    }
    final String trimmedEmail = _validateEmail(email);
    final String normalizedPhone = normalizePhoneNumber(
      phoneNumber,
      required: true,
    )!;

    final AppUser updated = existing.copyWith(
      email: trimmedEmail,
      phoneNumber: normalizedPhone,
    );

    if (_useLiveFirebase) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(updated.uid)
            .set(
          <String, dynamic>{
            'email': updated.email,
            'phoneNumber': updated.phoneNumber,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      } on FirebaseException catch (e) {
        throw AuthFailureException(
          e.message ?? 'Could not save publisher contact details.',
        );
      }
    }

    _emitUser(updated);
    return updated;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    final trimmed = email.trim().toLowerCase();
    if (!trimmed.contains('@')) {
      throw const AuthFailureException('Enter a valid email address first.');
    }
    if (_useLiveFirebase) {
      try {
        await fb.FirebaseAuth.instance.sendPasswordResetEmail(email: trimmed);
      } on fb.FirebaseAuthException catch (e) {
        throw AuthFailureException(e.message ?? 'Password reset failed.');
      }
    }
  }

  @override
  Future<void> signOut() async {
    if (_useLiveFirebase) {
      await fb.FirebaseAuth.instance.signOut();
    }
    _emitUser(null);
  }

  @override
  Future<void> deleteAccount() async {
    final existing = _currentUser;
    if (_useLiveFirebase) {
      final fbUser = fb.FirebaseAuth.instance.currentUser;
      if (fbUser != null) {
        try {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(fbUser.uid)
              .delete();
        } catch (_) {
          // Proceed with Auth deletion even if profile doc did not exist.
        }
        try {
          await fbUser.delete();
        } on fb.FirebaseAuthException catch (e) {
          throw AuthFailureException(
            e.code == 'requires-recent-login'
                ? 'Please sign out and sign back in briefly before deleting your account.'
                : (e.message ?? 'Could not delete account.'),
          );
        }
      }
    } else if (existing == null) {
      throw const AuthFailureException('No signed-in account to delete.');
    }
    _emitUser(null);
  }

  void _emitUser(AppUser? user) {
    _currentUser = user;
    if (!_controller.isClosed) {
      _controller.add(user);
    }
  }

  AppUser _mapFirebaseUser(
    fb.User user, {
    AuthProviderType? overrideProvider,
    String? overridePhone,
    String? existingPhone,
  }) {
    final String? firebasePhone =
        (user.phoneNumber != null && user.phoneNumber!.trim().isNotEmpty)
            ? user.phoneNumber!.trim()
            : null;
    final String? resolvedPhone =
        overridePhone ?? firebasePhone ?? existingPhone;
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: (user.displayName != null && user.displayName!.isNotEmpty)
          ? user.displayName!
          : (user.email?.split('@').first ?? 'Crime Maps User'),
      phoneNumber: resolvedPhone,
      provider: overrideProvider ?? AuthProviderType.email,
      createdAt: user.metadata.creationTime?.toUtc(),
    );
  }

  Future<AppUser> _hydratePhoneFromFirestore(AppUser user) async {
    if (!_useLiveFirebase) return user;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final Map<String, dynamic>? data = doc.data();
      if (data == null) return user;

      AppUser hydrated = user;
      final String? storedPhone = (data['phoneNumber'] as String?)?.trim();
      if (storedPhone != null &&
          storedPhone.isNotEmpty &&
          (hydrated.phoneNumber == null ||
              hydrated.phoneNumber!.trim().isEmpty)) {
        hydrated = hydrated.copyWith(phoneNumber: storedPhone);
      }
      final String? storedEmail = (data['email'] as String?)?.trim();
      if (storedEmail != null &&
          storedEmail.isNotEmpty &&
          hydrated.email.trim().isEmpty) {
        hydrated = hydrated.copyWith(email: storedEmail);
      }
      if (data['isArtist'] == true && !hydrated.isArtist) {
        hydrated = hydrated.copyWith(isArtist: true);
      }
      if (hydrated != user && _currentUser?.uid == user.uid) {
        _emitUser(hydrated);
      }
      return hydrated;
    } catch (_) {
      return user;
    }
  }

  Future<void> _syncUserDocument(AppUser user) async {
    try {
      final Map<String, dynamic> payload = <String, dynamic>{
        'displayName': user.displayName,
        'email': user.email,
        'isArtist': user.isArtist,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      final String? phone = user.phoneNumber?.trim();
      if (phone != null && phone.isNotEmpty) {
        payload['phoneNumber'] = phone;
      }
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set(payload, SetOptions(merge: true));
    } catch (_) {
      // Non-fatal if Firestore offline.
    }
  }

  static String _titleCase(String input) {
    if (input.isEmpty) return 'Crime Maps User';
    return input
        .split(RegExp(r'[._\-\s]+'))
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  final repo = FirebaseAuthRepository();
  ref.onDispose(repo.dispose);
  return repo;
}
