import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_user.freezed.dart';
part 'auth_user.g.dart';

enum AuthProviderType {
  email,
  google,
  apple,
  demo,
}

@freezed
abstract class AppUser with _$AppUser {
  const factory AppUser({
    required String uid,
    required String email,
    required String displayName,
    String? phoneNumber,
    @Default(false) bool isArtist,
    @Default(false) bool isPro,
    @Default(AuthProviderType.email) AuthProviderType provider,
    DateTime? createdAt,
  }) = _AppUser;

  factory AppUser.fromJson(Map<String, dynamic> json) =>
      _$AppUserFromJson(json);
}

extension AppUserPublisherContactX on AppUser {
  bool get hasValidEmail {
    final String trimmed = email.trim();
    return trimmed.contains('@') && trimmed.length >= 5;
  }

  bool get hasPhoneNumber =>
      phoneNumber != null && phoneNumber!.trim().isNotEmpty;

  /// Both a valid email address and phone number are required to publish
  /// audio to Indie Stream/Podcast.
  bool get hasPublisherContact => hasValidEmail && hasPhoneNumber;
}
