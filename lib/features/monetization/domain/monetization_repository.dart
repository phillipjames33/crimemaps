import 'subscription_tier.dart';

/// Base exception for live monetization and in-app purchase failures.
class MonetizationException implements Exception {
  final String message;

  const MonetizationException(this.message);

  @override
  String toString() => message;
}

/// Thrown when the user explicitly cancels a native App Store / Google Play
/// purchase sheet (never grants an entitlement or boost).
class PurchaseCancelledException implements Exception {
  final String message;

  const PurchaseCancelledException([this.message = 'Purchase cancelled.']);

  @override
  String toString() => message;
}

/// Thrown when a Free-tier user attempts to add more than
/// [MonetizationRepository.freeGeofenceLimit] custom alert geofences.
class FreeGeofenceLimitExceededException implements Exception {
  final int limit;

  const FreeGeofenceLimitExceededException([
    this.limit = MonetizationRepository.freeGeofenceLimit,
  ]);

  @override
  String toString() =>
      'Free tier supports up to $limit custom geofence alert zones. '
      'Upgrade to Crime Maps Pro for unlimited alert zones.';
}

/// Repository contract for RevenueCat entitlements, Artist Boost IAPs,
/// and user geofence / FCM alert preferences.
abstract class MonetizationRepository {
  /// Maximum number of custom geofence alert zones allowed on the Free tier.
  static const int freeGeofenceLimit = 2;

  Future<EntitlementState> fetchEntitlements();

  Future<ProPricingOffer> fetchProPricing();

  Future<EntitlementState> purchaseProPlan(SubscriptionPlan plan);

  Future<EntitlementState> restorePurchases();

  Future<List<ArtistBoostPackage>> fetchBoostPackages();

  Future<DateTime> purchaseArtistBoost({
    required String trackId,
    required String targetZip,
    required ArtistBoostPackage package,
  });

  Future<EntitlementState> saveGeofence(SavedGeofence geofence);

  Future<EntitlementState> removeGeofence(String geofenceId);
}
