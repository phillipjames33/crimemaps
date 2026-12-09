import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/services/fcm_service.dart';
import '../data/revenuecat_monetization_repository.dart';
import '../domain/monetization_repository.dart';
import '../domain/subscription_tier.dart';

part 'monetization_controller.g.dart';

/// Live RevenueCat Pro subscription pricing (falls back to Play Console defaults
/// when offline, on Web, or in mock mode).
@riverpod
Future<ProPricingOffer> proPricingOffer(Ref ref) {
  final MonetizationRepository repo =
      ref.watch(monetizationRepositoryProvider);
  return repo.fetchProPricing();
}

/// Live RevenueCat consumable Artist Boost packages (falls back to Play Console
/// defaults when offline, on Web, or in mock mode).
@riverpod
Future<List<ArtistBoostPackage>> boostPackages(Ref ref) {
  final MonetizationRepository repo =
      ref.watch(monetizationRepositoryProvider);
  return repo.fetchBoostPackages();
}

@Riverpod(keepAlive: true)
class MonetizationController extends _$MonetizationController {
  @override
  FutureOr<EntitlementState> build() async {
    final MonetizationRepository repo =
        ref.watch(monetizationRepositoryProvider);
    return repo.fetchEntitlements();
  }

  /// Upgrades user to Pro Monthly or Pro Annual.
  ///
  /// In live builds, user cancellation returns the existing state unchanged
  /// (never granting Pro), and billing errors rethrow [MonetizationException]
  /// without wiping out the user's current state.
  Future<EntitlementState> upgradeToPro(SubscriptionPlan plan) async {
    final MonetizationRepository repo =
        ref.read(monetizationRepositoryProvider);
    final EntitlementState updated = await repo.purchaseProPlan(plan);
    state = AsyncData<EntitlementState>(updated);
    return updated;
  }

  /// Restores prior App Store / Google Play purchases.
  Future<EntitlementState> restorePurchases() async {
    final MonetizationRepository repo =
        ref.read(monetizationRepositoryProvider);
    final EntitlementState updated = await repo.restorePurchases();
    state = AsyncData<EntitlementState>(updated);
    return updated;
  }

  /// Purchases an Artist Boost package to pin a track to a target ZIP or City queue.
  Future<DateTime> purchaseArtistBoost({
    required String trackId,
    required String targetZip,
    required ArtistBoostPackage package,
  }) async {
    final MonetizationRepository repo =
        ref.read(monetizationRepositoryProvider);
    final DateTime boostedUntil = await repo.purchaseArtistBoost(
      trackId: trackId,
      targetZip: targetZip,
      package: package,
    );
    return boostedUntil;
  }

  /// Adds a custom geofence (enforcing the 2-zone Free tier cap) and subscribes
  /// to its corresponding `geo_{prefix}` FCM topic.
  Future<void> addGeofence(SavedGeofence geofence) async {
    final MonetizationRepository repo =
        ref.read(monetizationRepositoryProvider);
    final List<String> existingTopics =
        state.valueOrNull?.subscribedFcmTopics ?? const <String>[];
    final EntitlementState newState = await repo.saveGeofence(geofence);

    final Set<String> mergedTopics = <String>{
      ...newState.subscribedFcmTopics,
      ...existingTopics,
    };

    if (geofence.alertsEnabled) {
      final FcmTopicService fcm = ref.read(fcmTopicServiceProvider);
      final String geoTopic = fcm.buildGeoTopic(geofence.geohashPrefix);
      await fcm.subscribeToTopic(geoTopic);
      mergedTopics.add(geoTopic);
    }

    state = AsyncData<EntitlementState>(
      newState.copyWith(subscribedFcmTopics: mergedTopics.toList()),
    );
  }

  /// Removes a custom geofence and unsubscribes from its FCM topic.
  Future<void> removeGeofence(String geofenceId) async {
    final MonetizationRepository repo =
        ref.read(monetizationRepositoryProvider);

    final List<SavedGeofence> existing =
        state.valueOrNull?.savedGeofences ?? <SavedGeofence>[];
    final Set<String> mergedTopics = <String>{
      ...(state.valueOrNull?.subscribedFcmTopics ?? const <String>[]),
    };
    final int index =
        existing.indexWhere((SavedGeofence g) => g.id == geofenceId);

    if (index != -1) {
      final SavedGeofence target = existing[index];
      if (target.alertsEnabled) {
        final FcmTopicService fcm = ref.read(fcmTopicServiceProvider);
        final String geoTopic = fcm.buildGeoTopic(target.geohashPrefix);
        await fcm.unsubscribeFromTopic(geoTopic);
        mergedTopics.remove(geoTopic);
      }
    }

    final EntitlementState newState = await repo.removeGeofence(geofenceId);
    state = AsyncData<EntitlementState>(
      newState.copyWith(
        subscribedFcmTopics: mergedTopics.isEmpty
            ? newState.subscribedFcmTopics
            : mergedTopics.toList(),
      ),
    );
  }

  /// Toggles subscription to city, state, or geohash FCM broadcast topics.
  Future<void> toggleFcmTopic(String topic, bool subscribe) async {
    final FcmTopicService fcm = ref.read(fcmTopicServiceProvider);
    if (subscribe) {
      await fcm.subscribeToTopic(topic);
    } else {
      await fcm.unsubscribeFromTopic(topic);
    }

    if (state.hasValue) {
      final Set<String> current =
          Set<String>.from(state.requireValue.subscribedFcmTopics);
      if (subscribe) {
        current.add(topic);
      } else {
        current.remove(topic);
      }
      state = AsyncData<EntitlementState>(
        state.requireValue.copyWith(subscribedFcmTopics: current.toList()),
      );
    }
  }
}
