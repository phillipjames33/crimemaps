import 'auth_user.dart';

/// Pure-Dart authentication repository contract.
/// Map browsing and 100% free record removal work without signing in;
/// authentication is used for Creator uploads, community camera/territory
/// submissions, and syncing user geofences/entitlements.
abstract class AuthRepository {
  Stream<AppUser?> watchAuthState();

  AppUser? get currentUser;

  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
    String? phoneNumber,
    bool requirePhoneNumber = false,
  });

  Future<AppUser> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
    bool isArtist = false,
    String? phoneNumber,
    bool requirePhoneNumber = false,
  });

  Future<AppUser> signInWithProvider(AuthProviderType provider);

  /// Updates the signed-in user's private publisher contact details
  /// (`email` and `phoneNumber`) stored on `users/{uid}`.
  Future<AppUser> updatePublisherContact({
    required String email,
    required String phoneNumber,
  });

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();

  /// Permanently deletes the signed-in user's account and `users/{uid}` profile
  /// (mandatory under Apple App Store Guideline 5.1.1(v) and Google Play Data Safety).
  Future<void> deleteAccount();
}
