import 'dart:io';

import 'package:crime_maps/core/services/fcm_service.dart';
import 'package:crime_maps/core/theme/app_theme.dart';
import 'package:crime_maps/features/camera_radar/presentation/camera_radar_screen.dart';
import 'package:crime_maps/features/geo_radio/data/audio_player_service.dart';
import 'package:crime_maps/features/geo_radio/data/firestore_track_repository.dart';
import 'package:crime_maps/features/geo_radio/presentation/geo_radio_screen.dart';
import 'package:crime_maps/features/memorials/domain/memorial_model.dart';
import 'package:crime_maps/features/memorials/presentation/memorials_screen.dart';
import 'package:crime_maps/features/monetization/data/revenuecat_monetization_repository.dart';
import 'package:crime_maps/features/monetization/domain/monetization_repository.dart';
import 'package:crime_maps/features/monetization/domain/subscription_tier.dart';
import 'package:crime_maps/features/monetization/presentation/ad_service.dart';
import 'package:crime_maps/features/monetization/presentation/artist_boost_sheet.dart';
import 'package:crime_maps/features/monetization/presentation/monetization_controller.dart';
import 'package:crime_maps/features/monetization/presentation/paywall_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

CustomerInfo _buildCustomerInfo({
  required bool hasProAccess,
  String productId = 'pro_annual',
  String? expirationDateIso,
}) {
  final Map<String, EntitlementInfo> active = <String, EntitlementInfo>{};
  if (hasProAccess) {
    active['pro_access'] = EntitlementInfo(
      'pro_access',
      true,
      true,
      '2026-12-08T00:00:00Z',
      '2026-12-08T00:00:00Z',
      productId,
      false,
      expirationDate: expirationDateIso,
    );
  }
  return CustomerInfo(
    EntitlementInfos(active, active),
    <String, String?>{},
    hasProAccess ? <String>[productId] : <String>[],
    <String>[],
    <StoreTransaction>[],
    '2026-12-08T00:00:00Z',
    'test-uid-123',
    <String, String?>{},
    '2026-12-08T00:00:00Z',
  );
}

Offerings _buildOfferings({
  String monthlyPrice = '\$6.99',
  double monthlyNumeric = 6.99,
  String annualPrice = '\$49.99',
  double annualNumeric = 49.99,
}) {
  const PresentedOfferingContext ctx =
      PresentedOfferingContext('default', null, null);
  final Package monthlyPkg = Package(
    r'$rc_monthly',
    PackageType.monthly,
    StoreProduct(
      'pro_monthly:monthly-base',
      'Crime Maps Pro Monthly',
      'Pro Monthly',
      monthlyNumeric,
      monthlyPrice,
      'USD',
      productCategory: ProductCategory.subscription,
    ),
    ctx,
  );
  final Package annualPkg = Package(
    r'$rc_annual',
    PackageType.annual,
    StoreProduct(
      'pro_annual:annual-base',
      'Crime Maps Pro Annual',
      'Pro Annual',
      annualNumeric,
      annualPrice,
      'USD',
      productCategory: ProductCategory.subscription,
    ),
    ctx,
  );
  final Offering defaultOffering = Offering(
    'default',
    'Default Offering',
    const <String, Object>{},
    <Package>[monthlyPkg, annualPkg],
    monthly: monthlyPkg,
    annual: annualPkg,
  );
  return Offerings(
    <String, Offering>{'default': defaultOffering},
    current: defaultOffering,
  );
}

class _FakeRevenueCatGateway implements RevenueCatGateway {
  _FakeRevenueCatGateway({
    this.offerings,
    this.products = const <StoreProduct>[],
    this.purchaseResult,
    this.purchaseError,
    this.restoreError,
  });

  Offerings? offerings;
  List<StoreProduct> products;
  PurchaseResult? purchaseResult;
  Object? purchaseError;
  Object? restoreError;

  bool configureCalled = false;
  String? loggedInUserId;
  Map<String, String> lastAttributes = <String, String>{};
  List<String>? lastProductIds;
  ProductCategory? lastProductCategory;
  PurchaseParams? lastPurchaseParams;

  @override
  Future<void> configure(PurchasesConfiguration configuration) async {
    configureCalled = true;
    loggedInUserId = configuration.appUserID;
  }

  @override
  Future<void> logIn(String appUserId) async {
    loggedInUserId = appUserId;
  }

  @override
  Future<CustomerInfo> getCustomerInfo() async {
    return _buildCustomerInfo(hasProAccess: false);
  }

  @override
  Future<Offerings> getOfferings() async {
    return offerings ?? _buildOfferings();
  }

  @override
  Future<List<StoreProduct>> getProducts(
    List<String> productIdentifiers, {
    ProductCategory productCategory = ProductCategory.subscription,
  }) async {
    lastProductIds = productIdentifiers;
    lastProductCategory = productCategory;
    return products
        .where(
          (StoreProduct p) => productIdentifiers.any(
            (String id) => p.identifier == id || p.identifier.startsWith('$id:'),
          ),
        )
        .toList();
  }

  @override
  Future<PurchaseResult> purchase(PurchaseParams purchaseParams) async {
    lastPurchaseParams = purchaseParams;
    if (purchaseError != null) {
      throw purchaseError!;
    }
    return purchaseResult ??
        PurchaseResult(
          _buildCustomerInfo(hasProAccess: true),
          const StoreTransaction(
            'GPA.3311-2222-3333-44444',
            'pro_annual:annual-base',
            '2026-12-08T12:00:00Z',
          ),
        );
  }

  @override
  Future<CustomerInfo> restorePurchases() async {
    if (restoreError != null) {
      throw restoreError!;
    }
    return _buildCustomerInfo(hasProAccess: false);
  }

  @override
  Future<void> setAttributes(Map<String, String> attributes) async {
    lastAttributes = Map<String, String>.from(attributes);
  }
}

void main() {
  group('Monetization Repository Unit Tests (Mock Mode)', () {
    late MonetizationRepository repository;

    setUp(() {
      repository = RevenueCatMonetizationRepository();
    });

    test('initial entitlement state defaults to Free tier', () async {
      final EntitlementState state = await repository.fetchEntitlements();
      expect(state.isPro, isFalse);
      expect(state.activePlan, equals(SubscriptionPlan.free));
      expect(state.savedGeofences.length, equals(2));
    });

    test('purchaseProPlan upgrades to Pro in mock mode and returns future renewal date',
        () async {
      final EntitlementState monthly =
          await repository.purchaseProPlan(SubscriptionPlan.proMonthly);
      expect(monthly.isPro, isTrue);
      expect(monthly.activePlan, equals(SubscriptionPlan.proMonthly));
      expect(monthly.renewalDate, isNotNull);
      expect(monthly.renewalDate!.isAfter(DateTime.now()), isTrue);

      final EntitlementState annual =
          await repository.purchaseProPlan(SubscriptionPlan.proAnnual);
      expect(annual.isPro, isTrue);
      expect(annual.activePlan, equals(SubscriptionPlan.proAnnual));
      expect(annual.renewalDate, isNotNull);
      expect(
        annual.renewalDate!.isAfter(DateTime.now().add(const Duration(days: 300))),
        isTrue,
      );
    });

    test('default fallback boost packages match Play Console pricing (\$4.99 / \$19.99 / \$49.99)',
        () async {
      final List<ArtistBoostPackage> packages =
          await repository.fetchBoostPackages();
      expect(packages.length, equals(3));
      expect(
        packages.firstWhere((ArtistBoostPackage p) => p.productId == 'boost_24h_zip').priceDisplay,
        equals('\$4.99'),
      );
      expect(
        packages.firstWhere((ArtistBoostPackage p) => p.productId == 'boost_7d_city').priceDisplay,
        equals('\$19.99'),
      );
      expect(
        packages.firstWhere((ArtistBoostPackage p) => p.productId == 'boost_30d_metro').priceDisplay,
        equals('\$49.99'),
      );
    });

    test('purchaseArtistBoost returns future boostedUntil timestamp in mock mode',
        () async {
      final List<ArtistBoostPackage> packages =
          await repository.fetchBoostPackages();
      final ArtistBoostPackage zipBoost =
          packages.firstWhere((ArtistBoostPackage p) => p.durationHours == 24);
      final DateTime boostedUntil = await repository.purchaseArtistBoost(
        trackId: 'trk-atl-001',
        targetZip: '30308',
        package: zipBoost,
      );

      expect(
        boostedUntil.isAfter(DateTime.now().add(const Duration(hours: 23))),
        isTrue,
      );
    });
  });

  group('P0-1 Live Mode: Cancel & Error NEVER Unlock Pro', () {
    test('live purchaseProPlan cancellation returns cleanly WITHOUT granting isPro',
        () async {
      final _FakeRevenueCatGateway gateway = _FakeRevenueCatGateway(
        purchaseError: PlatformException(
          code: PurchasesErrorCode.purchaseCancelledError.index.toString(),
          message: 'User cancelled purchase.',
        ),
      );
      final RevenueCatMonetizationRepository repo =
          RevenueCatMonetizationRepository(
        gateway: gateway,
        useMockDataOverride: () => false,
        isWebOverride: () => false,
        apiKeyOverride: () => 'test_rc_key',
        currentUidOverride: () => 'uid-artist-1',
      );

      final EntitlementState result =
          await repo.purchaseProPlan(SubscriptionPlan.proAnnual);

      expect(gateway.configureCalled, isTrue);
      expect(result.isPro, isFalse);
      expect(result.activePlan, equals(SubscriptionPlan.free));
      expect(result.renewalDate, isNull);
    });

    test('live purchaseProPlan billing error throws MonetizationException and NEVER unlocks Pro',
        () async {
      final _FakeRevenueCatGateway gateway = _FakeRevenueCatGateway(
        purchaseError: PlatformException(
          code: PurchasesErrorCode.storeProblemError.index.toString(),
          message: 'Play Store billing unavailable',
        ),
      );
      final RevenueCatMonetizationRepository repo =
          RevenueCatMonetizationRepository(
        gateway: gateway,
        useMockDataOverride: () => false,
        isWebOverride: () => false,
        apiKeyOverride: () => 'test_rc_key',
      );

      await expectLater(
        () => repo.purchaseProPlan(SubscriptionPlan.proMonthly),
        throwsA(isA<MonetizationException>()),
      );

      final EntitlementState stateAfter = await repo.fetchEntitlements();
      expect(stateAfter.isPro, isFalse);
      expect(stateAfter.activePlan, equals(SubscriptionPlan.free));
    });

    test('live purchaseProPlan when unconfigured throws MonetizationException without unlocking Pro',
        () async {
      final _FakeRevenueCatGateway gateway = _FakeRevenueCatGateway();
      final RevenueCatMonetizationRepository repo =
          RevenueCatMonetizationRepository(
        gateway: gateway,
        useMockDataOverride: () => false,
        isWebOverride: () => true,
        apiKeyOverride: () => '',
      );

      await expectLater(
        () => repo.purchaseProPlan(SubscriptionPlan.proAnnual),
        throwsA(isA<MonetizationException>()),
      );

      final EntitlementState stateAfter = await repo.fetchEntitlements();
      expect(stateAfter.isPro, isFalse);
    });

    test('live restorePurchases surfaces errors and handles cancellation without granting Pro',
        () async {
      final _FakeRevenueCatGateway cancelGateway = _FakeRevenueCatGateway(
        restoreError: PlatformException(
          code: PurchasesErrorCode.purchaseCancelledError.index.toString(),
          message: 'Cancelled',
        ),
      );
      final RevenueCatMonetizationRepository cancelRepo =
          RevenueCatMonetizationRepository(
        gateway: cancelGateway,
        useMockDataOverride: () => false,
        isWebOverride: () => false,
        apiKeyOverride: () => 'test_rc_key',
      );
      final EntitlementState cancelledState = await cancelRepo.restorePurchases();
      expect(cancelledState.isPro, isFalse);

      final _FakeRevenueCatGateway errorGateway = _FakeRevenueCatGateway(
        restoreError: PlatformException(
          code: PurchasesErrorCode.networkError.index.toString(),
          message: 'Offline',
        ),
      );
      final RevenueCatMonetizationRepository errorRepo =
          RevenueCatMonetizationRepository(
        gateway: errorGateway,
        useMockDataOverride: () => false,
        isWebOverride: () => false,
        apiKeyOverride: () => 'test_rc_key',
      );
      await expectLater(
        () => errorRepo.restorePurchases(),
        throwsA(isA<MonetizationException>()),
      );
    });

    test('live purchaseProPlan unlocks Pro ONLY when CustomerInfo contains active entitlement',
        () async {
      final _FakeRevenueCatGateway gateway = _FakeRevenueCatGateway(
        purchaseResult: PurchaseResult(
          _buildCustomerInfo(
            hasProAccess: true,
            productId: 'pro_annual:annual-base',
            expirationDateIso: '2027-12-08T00:00:00Z',
          ),
          const StoreTransaction(
            'GPA.1111-2222-3333-44444',
            'pro_annual:annual-base',
            '2026-12-08T12:00:00Z',
          ),
        ),
      );
      final RevenueCatMonetizationRepository repo =
          RevenueCatMonetizationRepository(
        gateway: gateway,
        useMockDataOverride: () => false,
        isWebOverride: () => false,
        apiKeyOverride: () => 'test_rc_key',
      );

      final EntitlementState upgraded =
          await repo.purchaseProPlan(SubscriptionPlan.proAnnual);
      expect(upgraded.isPro, isTrue);
      expect(upgraded.activePlan, equals(SubscriptionPlan.proAnnual));
      expect(upgraded.renewalDate, equals(DateTime.utc(2027, 12, 8)));
    });
  });

  group('P0-2 Live Mode: Consumable Artist Boost IAP & activateTrackBoost Contract', () {
    test('sets attributes, buys nonSubscription StoreProduct, and invokes activateTrackBoost with exact payload',
        () async {
      Map<String, dynamic>? capturedPayload;
      const StoreProduct boostProduct = StoreProduct(
        'boost_24h_zip',
        '24h ZIP Boost',
        '24h ZIP Boost',
        4.99,
        '\$4.99',
        'USD',
        productCategory: ProductCategory.nonSubscription,
      );
      final _FakeRevenueCatGateway gateway = _FakeRevenueCatGateway(
        products: const <StoreProduct>[boostProduct],
        purchaseResult: PurchaseResult(
          _buildCustomerInfo(hasProAccess: false),
          const StoreTransaction(
            'GPA.9999-8888-7777-66666',
            'boost_24h_zip',
            '2026-12-08T12:00:00Z',
          ),
        ),
      );
      final RevenueCatMonetizationRepository repo =
          RevenueCatMonetizationRepository(
        gateway: gateway,
        useMockDataOverride: () => false,
        isWebOverride: () => false,
        apiKeyOverride: () => 'test_rc_key',
        currentUidOverride: () => 'artist-uid-42',
        activateTrackBoostCallable: (Map<String, dynamic> payload) async {
          capturedPayload = payload;
          return <String, dynamic>{
            'ok': true,
            'trackId': payload['trackId'],
            'boostTargetZip': payload['targetZip'],
            'boostedUntil': '2026-12-09T12:00:00.000Z',
            'boostTier': payload['productId'],
          };
        },
      );

      final List<ArtistBoostPackage> packages = await repo.fetchBoostPackages();
      final ArtistBoostPackage zipPkg =
          packages.firstWhere((ArtistBoostPackage p) => p.productId == 'boost_24h_zip');

      final DateTime boostedUntil = await repo.purchaseArtistBoost(
        trackId: 'trk-atl-001',
        targetZip: '30308',
        package: zipPkg,
      );

      expect(gateway.lastAttributes, equals(<String, String>{
        'pending_boost_track_id': 'trk-atl-001',
        'pending_boost_zip': '30308',
      }));
      expect(gateway.lastProductCategory, equals(ProductCategory.nonSubscription));
      expect(gateway.lastPurchaseParams?.product?.identifier, equals('boost_24h_zip'));
      expect(
        capturedPayload,
        equals(<String, dynamic>{
          'trackId': 'trk-atl-001',
          'targetZip': '30308',
          'productId': 'boost_24h_zip',
          'transactionId': 'GPA.9999-8888-7777-66666',
        }),
      );
      expect(boostedUntil, equals(DateTime.utc(2026, 12, 9, 12)));
    });

    test('live purchaseArtistBoost cancellation throws PurchaseCancelledException and never calls backend',
        () async {
      bool callableInvoked = false;
      const StoreProduct boostProduct = StoreProduct(
        'boost_7d_city',
        '7-Day City Spotlight',
        '7-Day City Spotlight',
        19.99,
        '\$19.99',
        'USD',
        productCategory: ProductCategory.nonSubscription,
      );
      final _FakeRevenueCatGateway gateway = _FakeRevenueCatGateway(
        products: const <StoreProduct>[boostProduct],
        purchaseError: PlatformException(
          code: PurchasesErrorCode.purchaseCancelledError.index.toString(),
          message: 'User cancelled',
        ),
      );
      final RevenueCatMonetizationRepository repo =
          RevenueCatMonetizationRepository(
        gateway: gateway,
        useMockDataOverride: () => false,
        isWebOverride: () => false,
        apiKeyOverride: () => 'test_rc_key',
        activateTrackBoostCallable: (Map<String, dynamic> payload) async {
          callableInvoked = true;
          return const <String, dynamic>{'ok': true};
        },
      );

      final ArtistBoostPackage cityPkg = (await repo.fetchBoostPackages())
          .firstWhere((ArtistBoostPackage p) => p.productId == 'boost_7d_city');

      await expectLater(
        () => repo.purchaseArtistBoost(
          trackId: 'trk-atl-001',
          targetZip: '30308',
          package: cityPkg,
        ),
        throwsA(isA<PurchaseCancelledException>()),
      );
      expect(callableInvoked, isFalse);
    });
  });

  group('P0-4 Live Store Price Resolution', () {
    test('resolves live Offerings prices for Pro Monthly/Annual and live StoreProducts for Artist Boosts',
        () async {
      final _FakeRevenueCatGateway gateway = _FakeRevenueCatGateway(
        offerings: _buildOfferings(
          monthlyPrice: '\$7.99',
          monthlyNumeric: 7.99,
          annualPrice: '\$59.99',
          annualNumeric: 59.99,
        ),
        products: const <StoreProduct>[
          StoreProduct(
            'boost_24h_zip',
            '24h ZIP Boost',
            '24h ZIP Boost',
            5.99,
            '\$5.99',
            'USD',
            productCategory: ProductCategory.nonSubscription,
          ),
          StoreProduct(
            'boost_7d_city',
            '7-Day City Spotlight',
            '7-Day City Spotlight',
            24.99,
            '\$24.99',
            'USD',
            productCategory: ProductCategory.nonSubscription,
          ),
          StoreProduct(
            'boost_30d_metro',
            '30-Day Metro Takeover',
            '30-Day Metro Takeover',
            59.99,
            '\$59.99',
            'USD',
            productCategory: ProductCategory.nonSubscription,
          ),
        ],
      );

      final RevenueCatMonetizationRepository repo =
          RevenueCatMonetizationRepository(
        gateway: gateway,
        useMockDataOverride: () => false,
        isWebOverride: () => false,
        apiKeyOverride: () => 'test_rc_key',
      );

      final ProPricingOffer pricing = await repo.fetchProPricing();
      expect(pricing.isLiveStorePrice, isTrue);
      expect(pricing.monthlyPriceString, equals('\$7.99'));
      expect(pricing.annualPriceString, equals('\$59.99'));
      expect(pricing.annualMonthlyEquivalentString, equals('\$5.00/mo'));

      final List<ArtistBoostPackage> boostPkgs = await repo.fetchBoostPackages();
      expect(
        boostPkgs.firstWhere((ArtistBoostPackage p) => p.productId == 'boost_24h_zip').priceDisplay,
        equals('\$5.99'),
      );
      expect(
        boostPkgs.firstWhere((ArtistBoostPackage p) => p.productId == 'boost_7d_city').priceDisplay,
        equals('\$24.99'),
      );
      expect(
        boostPkgs.firstWhere((ArtistBoostPackage p) => p.productId == 'boost_30d_metro').priceDisplay,
        equals('\$59.99'),
      );
    });
  });

  group('Persisted 2-Zone Free Geofence Cap & FCM Topics', () {
    test('enforces strict 2-zone cap for Free users and allows unlimited zones for Pro',
        () async {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);

      final EntitlementState initial =
          await container.read(monetizationControllerProvider.future);
      expect(initial.isPro, isFalse);
      expect(initial.savedGeofences.length, equals(2));

      const SavedGeofence thirdFence = SavedGeofence(
        id: 'geo-custom-03',
        label: 'Inman Park Perimeter',
        latitude: 33.7590,
        longitude: -84.3590,
        radiusMeters: 800,
        geohashPrefix: 'dnh2',
        alertsEnabled: true,
      );

      // Adding a 3rd zone on Free tier MUST throw FreeGeofenceLimitExceededException.
      await expectLater(
        () => container
            .read(monetizationControllerProvider.notifier)
            .addGeofence(thirdFence),
        throwsA(isA<FreeGeofenceLimitExceededException>()),
      );
      expect(
        container.read(monetizationControllerProvider).requireValue.savedGeofences.length,
        equals(2),
      );

      // Removing 1 zone (down to 1) allows Free user to add a 2nd zone + subscribe FCM.
      await container
          .read(monetizationControllerProvider.notifier)
          .removeGeofence('geo-work-02');
      await container
          .read(monetizationControllerProvider.notifier)
          .addGeofence(thirdFence);

      final EntitlementState afterFreeAdd =
          container.read(monetizationControllerProvider).requireValue;
      expect(afterFreeAdd.savedGeofences.length, equals(2));
      expect(
        afterFreeAdd.savedGeofences.any((SavedGeofence g) => g.id == 'geo-custom-03'),
        isTrue,
      );
      expect(afterFreeAdd.subscribedFcmTopics.contains('geo_dnh2'), isTrue);

      final FcmTopicService fcm = container.read(fcmTopicServiceProvider);
      if (fcm is FirebaseFcmTopicService) {
        expect(fcm.subscribedTopics.contains('geo_dnh2'), isTrue);
      }

      // Upgrade to Pro -> unlimited custom alert zones allowed.
      await container
          .read(monetizationControllerProvider.notifier)
          .upgradeToPro(SubscriptionPlan.proAnnual);

      const SavedGeofence proFence3 = SavedGeofence(
        id: 'geo-pro-03',
        label: 'Downtown Atlanta',
        latitude: 33.7490,
        longitude: -84.3880,
        radiusMeters: 1500,
        geohashPrefix: 'dnh0',
        alertsEnabled: true,
      );
      const SavedGeofence proFence4 = SavedGeofence(
        id: 'geo-pro-04',
        label: 'West Midtown',
        latitude: 33.7866,
        longitude: -84.4126,
        radiusMeters: 900,
        geohashPrefix: 'dnh4',
        alertsEnabled: true,
      );

      await container
          .read(monetizationControllerProvider.notifier)
          .addGeofence(proFence3);
      await container
          .read(monetizationControllerProvider.notifier)
          .addGeofence(proFence4);

      final EntitlementState afterProAdd =
          container.read(monetizationControllerProvider).requireValue;
      expect(afterProAdd.isPro, isTrue);
      expect(afterProAdd.savedGeofences.length, equals(4));
      expect(afterProAdd.subscribedFcmTopics.contains('geo_dnh0'), isTrue);
      expect(afterProAdd.subscribedFcmTopics.contains('geo_dnh4'), isTrue);
    });

    test('persists savedGeofences across repository restarts in Hive CE saved_geofences box',
        () async {
      final Directory tempDir =
          await Directory.systemTemp.createTemp('crimemaps_geofence_hive_');
      const String boxName = 'saved_geofences_test_restart';
      final Box<String> box1 =
          await Hive.openBox<String>(boxName, path: tempDir.path);
      addTearDown(() async {
        if (Hive.isBoxOpen(boxName)) {
          await Hive.box<String>(boxName).close();
        }
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      });

      final RevenueCatMonetizationRepository repo1 =
          RevenueCatMonetizationRepository(
        geofencesBoxName: boxName,
        geofenceBox: box1,
      );
      await repo1.fetchEntitlements();
      await repo1.removeGeofence('geo-work-02');
      await repo1.saveGeofence(
        const SavedGeofence(
          id: 'geo-persisted-01',
          label: 'Decatur Square',
          latitude: 33.7748,
          longitude: -84.2963,
          radiusMeters: 1000,
          geohashPrefix: 'dnh8',
          alertsEnabled: true,
        ),
      );
      await box1.close();

      // Simulate app restart: re-open the box from disk into a brand-new repository.
      final Box<String> box2 =
          await Hive.openBox<String>(boxName, path: tempDir.path);
      final RevenueCatMonetizationRepository repo2 =
          RevenueCatMonetizationRepository(
        geofencesBoxName: boxName,
        geofenceBox: box2,
      );
      final EntitlementState restored = await repo2.fetchEntitlements();

      expect(restored.savedGeofences.length, equals(2));
      expect(
        restored.savedGeofences.any((SavedGeofence g) => g.id == 'geo-persisted-01'),
        isTrue,
      );
      expect(
        restored.savedGeofences.any((SavedGeofence g) => g.id == 'geo-work-02'),
        isFalse,
      );
      await box2.close();
    });
  });

  group('PaywallScreen, ArtistBoostSheet & FreeTierAdBanner Widget Tests', () {
    testWidgets(
      'PaywallScreen renders accurate Pro features, live store prices, 2-zone cap prompt, and allows upgrade',
      (WidgetTester tester) async {
        final _FakeRevenueCatGateway liveGateway = _FakeRevenueCatGateway(
          offerings: _buildOfferings(
            monthlyPrice: '\$7.49',
            monthlyNumeric: 7.49,
            annualPrice: '\$54.99',
            annualNumeric: 54.99,
          ),
        );
        // Use a mock repo override for upgrade while verifying live pricing display.
        final RevenueCatMonetizationRepository pricingRepo =
            RevenueCatMonetizationRepository(
          gateway: liveGateway,
          useMockDataOverride: () => false,
          isWebOverride: () => false,
          apiKeyOverride: () => 'test_rc_key',
        );
        final ProPricingOffer liveOffer = await pricingRepo.fetchProPricing();

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              proPricingOfferProvider.overrideWith((Ref ref) async => liveOffer),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const PaywallScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Accurate Pro comparison bullets (NO unbuilt 365d Historical Heatmaps claim).
        expect(find.text('Crime Maps Pro'), findsOneWidget);
        expect(find.text('Feature Comparison'), findsOneWidget);
        expect(find.text('Custom Geofence Alert Zones'), findsOneWidget);
        expect(find.text('Live Traffic Turn-by-Turn & Street View'), findsOneWidget);
        expect(find.text('3D Street Flyover'), findsOneWidget);
        expect(find.text('Ad-Free Experience'), findsOneWidget);
        expect(find.textContaining('Historical Crime Heatmaps'), findsNothing);
        expect(find.textContaining('365d'), findsNothing);

        // Live store prices rendered dynamically.
        expect(find.text('\$54.99 / yr'), findsOneWidget);
        expect(find.text('\$7.49 / mo'), findsOneWidget);
        expect(find.text('Upgrade Now • \$54.99 / Year'), findsOneWidget);

        // Verify Apple Guideline 3.1.2(c) legal & free-removal links.
        expect(find.byKey(const Key('paywall_legal_footer')), findsOneWidget);
        expect(find.byKey(const Key('paywall_privacy_link')), findsOneWidget);
        expect(find.byKey(const Key('paywall_terms_link')), findsOneWidget);
        expect(find.byKey(const Key('paywall_removal_link')), findsOneWidget);

        // Tapping Add Geofence at 2/2 Free cap triggers the upgrade prompt dialog.
        final Finder addFenceBtn = find.byKey(const Key('add_geofence_button'));
        await tester.ensureVisible(addFenceBtn);
        await tester.pumpAndSettle();
        await tester.tap(addFenceBtn);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('geofence_limit_dialog')), findsOneWidget);
        expect(find.text('2-Zone Free Limit Reached'), findsOneWidget);

        await tester.tap(find.byKey(const Key('geofence_limit_upgrade_button')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('geofence_limit_dialog')), findsNothing);

        // Tap Upgrade Button -> unlocks Pro.
        final Finder upgradeButton = find.byKey(const Key('paywall_upgrade_button'));
        await tester.ensureVisible(upgradeButton);
        await tester.pumpAndSettle();
        await tester.tap(upgradeButton);
        await tester.pumpAndSettle();

        expect(find.text('Crime Maps Pro Active'), findsOneWidget);
      },
    );

    testWidgets('ArtistBoostSheet renders live boost prices from boostPackagesProvider',
        (WidgetTester tester) async {
      final track = (await FirestoreTrackRepository(liveModeOverride: () => false)
              .fetchGeoQueue(citySlug: 'atlanta', zipCode: '30308'))
          .first;

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            boostPackagesProvider.overrideWith(
              (Ref ref) async => const <ArtistBoostPackage>[
                ArtistBoostPackage(
                  productId: 'boost_24h_zip',
                  label: '24h ZIP Boost',
                  durationHours: 24,
                  priceDisplay: '\$4.99',
                  description: '24h test boost',
                ),
                ArtistBoostPackage(
                  productId: 'boost_7d_city',
                  label: '7-Day City Spotlight',
                  durationHours: 168,
                  priceDisplay: '\$19.99',
                  description: '7d test boost',
                ),
              ],
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: ArtistBoostSheet(track: track),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('\$4.99'), findsOneWidget);
      expect(find.text('\$19.99'), findsOneWidget);
      expect(find.text('Activate Boost • \$4.99'), findsOneWidget);
    });

    testWidgets('FreeTierAdBanner renders for free users and hides for Pro users',
        (WidgetTester tester) async {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Scaffold(
              body: Column(
                children: <Widget>[
                  Text('Content Area'),
                  FreeTierAdBanner(),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Free tier: sponsor banner must be visible.
      expect(find.byKey(const Key('free_tier_ad_banner')), findsOneWidget);
      expect(find.text('GO PRO'), findsOneWidget);

      // Upgrade to Pro.
      await container
          .read(monetizationControllerProvider.notifier)
          .upgradeToPro(SubscriptionPlan.proMonthly);
      await tester.pumpAndSettle();

      // Pro tier: banner must completely disappear (SizedBox.shrink).
      expect(find.byKey(const Key('free_tier_ad_banner')), findsNothing);
    });

    testWidgets(
      'P0-5: FreeTierAdBanner is mounted on GeoRadioScreen, CameraRadarScreen, and MemorialsScreen',
      (WidgetTester tester) async {
        final audio = AudioPlayerService.headless();
        addTearDown(audio.dispose);
        final trackRepo = FirestoreTrackRepository(liveModeOverride: () => false);

        // 1. GeoRadioScreen
        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey<String>('scope_geo_radio'),
            overrides: <Override>[
              trackRepositoryProvider.overrideWithValue(trackRepo),
              audioPlayerServiceProvider.overrideWithValue(audio),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const GeoRadioScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(FreeTierAdBanner), findsOneWidget);

        // 2. CameraRadarScreen
        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey<String>('scope_camera_radar'),
            overrides: <Override>[
              audioPlayerServiceProvider.overrideWithValue(audio),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const CameraRadarScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(FreeTierAdBanner), findsOneWidget);

        // 3. MemorialsScreen
        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey<String>('scope_memorials'),
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: MemorialsScreen(
                onJumpToMap: (HipHopMemorial _) {},
                onUpgradeToPro: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(FreeTierAdBanner), findsOneWidget);
      },
    );
  });
}
