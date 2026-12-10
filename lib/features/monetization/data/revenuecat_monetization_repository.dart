import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/app_env.dart';
import '../../../core/services/firebase_bootstrap.dart';
import '../domain/monetization_repository.dart';
import '../domain/subscription_tier.dart';

part 'revenuecat_monetization_repository.g.dart';

/// Thin abstraction over the static [Purchases] SDK so live RevenueCat flows
/// (cancellations, billing errors, offerings, consumable boost products) can be
/// unit-tested deterministically without native platform channels.
abstract class RevenueCatGateway {
  Future<void> configure(PurchasesConfiguration configuration);
  Future<void> logIn(String appUserId);
  Future<CustomerInfo> getCustomerInfo();
  Future<Offerings> getOfferings();
  Future<List<StoreProduct>> getProducts(
    List<String> productIdentifiers, {
    ProductCategory productCategory = ProductCategory.subscription,
  });
  Future<PurchaseResult> purchase(PurchaseParams purchaseParams);
  Future<CustomerInfo> restorePurchases();
  Future<void> setAttributes(Map<String, String> attributes);
}

class _LiveRevenueCatGateway implements RevenueCatGateway {
  const _LiveRevenueCatGateway();

  @override
  Future<void> configure(PurchasesConfiguration configuration) =>
      Purchases.configure(configuration);

  @override
  Future<void> logIn(String appUserId) => Purchases.logIn(appUserId);

  @override
  Future<CustomerInfo> getCustomerInfo() => Purchases.getCustomerInfo();

  @override
  Future<Offerings> getOfferings() => Purchases.getOfferings();

  @override
  Future<List<StoreProduct>> getProducts(
    List<String> productIdentifiers, {
    ProductCategory productCategory = ProductCategory.subscription,
  }) =>
      Purchases.getProducts(
        productIdentifiers,
        productCategory: productCategory,
      );

  @override
  Future<PurchaseResult> purchase(PurchaseParams purchaseParams) =>
      Purchases.purchase(purchaseParams);

  @override
  Future<CustomerInfo> restorePurchases() => Purchases.restorePurchases();

  @override
  Future<void> setAttributes(Map<String, String> attributes) =>
      Purchases.setAttributes(attributes);
}

typedef ActivateTrackBoostCallable = Future<Map<String, dynamic>> Function(
  Map<String, dynamic> payload,
);

/// Implementation of [MonetizationRepository] integrating RevenueCat v9 for
/// Pro subscriptions and consumable Artist Boost IAPs, Firebase HTTPS Callable
/// `activateTrackBoost` (`us-central1`) for server-side boost persistence, and
/// Hive CE (`saved_geofences`) for local geofence persistence.
class RevenueCatMonetizationRepository implements MonetizationRepository {
  static const String defaultGeofencesBoxName = 'saved_geofences';
  static const String _geofencesStorageKey = 'zones_v1';

  static const Set<String> _validBoostProductIds = <String>{
    'boost_24h_zip',
    'boost_7d_city',
    'boost_30d_metro',
  };

  static final RegExp _zipRegex = RegExp(r'^\d{5}$');

  RevenueCatMonetizationRepository({
    RevenueCatGateway? gateway,
    ActivateTrackBoostCallable? activateTrackBoostCallable,
    bool Function()? useMockDataOverride,
    bool Function()? isWebOverride,
    String Function()? apiKeyOverride,
    String? Function()? currentUidOverride,
    String geofencesBoxName = defaultGeofencesBoxName,
    Box<String>? geofenceBox,
  })  : _gateway = gateway ?? const _LiveRevenueCatGateway(),
        _activateTrackBoostOverride = activateTrackBoostCallable,
        _useMockDataOverride = useMockDataOverride,
        _isWebOverride = isWebOverride,
        _apiKeyOverride = apiKeyOverride,
        _currentUidOverride = currentUidOverride,
        _geofencesBoxName = geofencesBoxName,
        _geofenceBox = geofenceBox;

  final RevenueCatGateway _gateway;
  final ActivateTrackBoostCallable? _activateTrackBoostOverride;
  final bool Function()? _useMockDataOverride;
  final bool Function()? _isWebOverride;
  final String Function()? _apiKeyOverride;
  final String? Function()? _currentUidOverride;
  final String _geofencesBoxName;

  Box<String>? _geofenceBox;
  bool _geofencesLoaded = false;
  bool _configured = false;
  String? _syncedAppUserId;

  bool get _useMockData => _useMockDataOverride?.call() ?? AppEnv.useMockData;
  bool get _isWeb => _isWebOverride?.call() ?? kIsWeb;

  EntitlementState _currentState = const EntitlementState(
    isPro: false,
    activePlan: SubscriptionPlan.free,
    savedGeofences: <SavedGeofence>[
      SavedGeofence(
        id: 'geo-home-01',
        label: 'Home (Midtown)',
        latitude: 33.7834,
        longitude: -84.3832,
        radiusMeters: 1000,
        geohashPrefix: 'dnh1',
        alertsEnabled: true,
      ),
      SavedGeofence(
        id: 'geo-work-02',
        label: 'Work (Buckhead)',
        latitude: 33.8486,
        longitude: -84.3733,
        radiusMeters: 1500,
        geohashPrefix: 'dnh3',
        alertsEnabled: true,
      ),
    ],
    subscribedFcmTopics: <String>['city_atlanta', 'state_ga', 'geo_dnh1'],
  );

  /// Fallback boost packages matching active Google Play Console pricing when
  /// offline, on Web, or in mock/test mode.
  static const List<ArtistBoostPackage> _defaultBoostPackages =
      <ArtistBoostPackage>[
    ArtistBoostPackage(
      productId: 'boost_24h_zip',
      label: '24h ZIP Boost',
      durationHours: 24,
      priceDisplay: '\$4.99',
      description:
          'Pin your indie stream or podcast at #1 in target ZIP Indie Stream/Podcast queue for 24 hours.',
    ),
    ArtistBoostPackage(
      productId: 'boost_7d_city',
      label: '7-Day City Spotlight',
      durationHours: 168,
      priceDisplay: '\$19.99',
      description:
          'City-wide priority rotation for 7 full days across all neighborhood clusters.',
    ),
    ArtistBoostPackage(
      productId: 'boost_30d_metro',
      label: '30-Day Metro Takeover',
      durationHours: 720,
      priceDisplay: '\$49.99',
      description:
          'Maximum broadcast priority across the entire metropolitan region for 30 days.',
    ),
  ];

  String _resolveApiKey() {
    if (_apiKeyOverride != null) {
      return _apiKeyOverride();
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return AppEnv.hasRevenueCatIosKey ? AppEnv.revenueCatIosKey : '';
    }
    return AppEnv.hasRevenueCatAndroidKey ? AppEnv.revenueCatAndroidKey : '';
  }

  String? _resolveCurrentUid() {
    if (_currentUidOverride != null) {
      return _currentUidOverride();
    }
    if (!FirebaseBootstrap.isFirebaseReady) return null;
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  Future<void> _ensureConfigured() async {
    if (_configured || _isWeb || _useMockData) return;
    final String apiKey = _resolveApiKey();
    if (apiKey.isEmpty) return;
    try {
      final PurchasesConfiguration config = PurchasesConfiguration(apiKey);
      final String? uid = _resolveCurrentUid();
      if (uid != null && uid.isNotEmpty) {
        config.appUserID = uid;
      }
      await _gateway.configure(config);
      _configured = true;
      if (uid != null && uid.isNotEmpty) {
        _syncedAppUserId = uid;
      }
    } catch (_) {
      _configured = false;
    }
  }

  Future<void> _syncRevenueCatIdentity() async {
    if (!_configured || _useMockData) return;
    final String? uid = _resolveCurrentUid();
    if (uid == null || uid.isEmpty || uid == _syncedAppUserId) return;
    try {
      await _gateway.logIn(uid);
      _syncedAppUserId = uid;
    } catch (_) {
      // Non-fatal: continue with existing RevenueCat subscriber identity.
    }
  }

  Future<Box<String>?> _openGeofenceBox() async {
    if (_geofenceBox != null && _geofenceBox!.isOpen) {
      return _geofenceBox;
    }
    try {
      if (Hive.isBoxOpen(_geofencesBoxName)) {
        _geofenceBox = Hive.box<String>(_geofencesBoxName);
      } else {
        _geofenceBox = await Hive.openBox<String>(_geofencesBoxName);
      }
      return _geofenceBox;
    } catch (_) {
      // Graceful fallback to in-memory storage when Hive is uninitialized/closed.
      _geofenceBox = null;
      return null;
    }
  }

  Future<void> _loadPersistedGeofencesIfNeeded() async {
    if (_geofencesLoaded) return;
    _geofencesLoaded = true;
    final Box<String>? box = await _openGeofenceBox();
    if (box == null || !box.isOpen) return;
    try {
      if (!box.containsKey(_geofencesStorageKey)) return;
      final String? raw = box.get(_geofencesStorageKey);
      if (raw == null || raw.isEmpty) return;
      final dynamic decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) return;
      final List<SavedGeofence> restored = decoded
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (Map<dynamic, dynamic> item) => SavedGeofence.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(growable: false);
      _currentState = _currentState.copyWith(savedGeofences: restored);
    } catch (_) {
      // Keep default/in-memory geofences if persisted JSON is unreadable.
    }
  }

  Future<void> _persistGeofences(List<SavedGeofence> geofences) async {
    final Box<String>? box = await _openGeofenceBox();
    if (box == null || !box.isOpen) return;
    try {
      final String encoded = jsonEncode(
        geofences.map((SavedGeofence g) => g.toJson()).toList(growable: false),
      );
      await box.put(_geofencesStorageKey, encoded);
    } catch (_) {
      // Persistence is best-effort; in-memory state remains authoritative.
    }
  }

  static EntitlementInfo? _activeProEntitlement(CustomerInfo customerInfo) {
    return customerInfo.entitlements.active['pro_access'] ??
        customerInfo.entitlements.active['pro'];
  }

  static SubscriptionPlan _resolveActivePlan(
    EntitlementInfo entitlement, {
    SubscriptionPlan fallback = SubscriptionPlan.proMonthly,
  }) {
    final String productId = entitlement.productIdentifier.toLowerCase();
    if (productId.contains('annual') || productId.contains('year')) {
      return SubscriptionPlan.proAnnual;
    }
    if (productId.contains('week')) {
      return SubscriptionPlan.proWeekly;
    }
    if (productId.contains('month')) {
      return SubscriptionPlan.proMonthly;
    }
    return fallback;
  }

  static DateTime? _parseExpirationDate(EntitlementInfo? entitlement) {
    final String? raw = entitlement?.expirationDate;
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toUtc();
  }

  static Package? _findSubscriptionPackage(
    Offering? offering,
    SubscriptionPlan plan,
  ) {
    if (offering == null || plan == SubscriptionPlan.free) return null;

    final Package? direct;
    final String rcPackageId;
    final String skuPrefix;
    switch (plan) {
      case SubscriptionPlan.proAnnual:
        direct = offering.annual;
        rcPackageId = r'$rc_annual';
        skuPrefix = 'pro_annual';
      case SubscriptionPlan.proMonthly:
        direct = offering.monthly;
        rcPackageId = r'$rc_monthly';
        skuPrefix = 'pro_monthly';
      case SubscriptionPlan.proWeekly:
        direct = offering.weekly;
        rcPackageId = r'$rc_weekly';
        skuPrefix = 'pro_weekly';
      case SubscriptionPlan.free:
        return null;
    }

    if (direct != null) return direct;

    final Package? byRcId = offering.getPackage(rcPackageId);
    if (byRcId != null) return byRcId;

    for (final Package pkg in offering.availablePackages) {
      final String pkgId = pkg.identifier.toLowerCase();
      final String prodId = pkg.storeProduct.identifier.toLowerCase();
      if (pkgId == skuPrefix ||
          prodId == skuPrefix ||
          prodId.startsWith('$skuPrefix:')) {
        return pkg;
      }
    }
    return null;
  }

  /// Formats a dynamic introductory offer / free-trial badge strictly from live
  /// RevenueCat [StoreProduct.introductoryPrice] metadata. Returns `null` when
  /// no introductory offer is configured so a trial is never falsely advertised.
  static String? formatIntroductoryOfferLabel(IntroductoryPrice? intro) {
    if (intro == null) return null;
    final int units = intro.periodNumberOfUnits;
    if (intro.price == 0) {
      switch (intro.periodUnit) {
        case PeriodUnit.day:
          if (units > 0) return '$units-Day Free Trial';
          return 'Free Trial';
        case PeriodUnit.week:
          if (units == 1) return '7-Day Free Trial';
          if (units > 1) return '$units-Week Free Trial';
          return 'Free Trial';
        case PeriodUnit.month:
          if (units > 0) return '$units-Month Free Trial';
          return 'Free Trial';
        case PeriodUnit.year:
          if (units > 0) return '$units-Year Free Trial';
          return 'Free Trial';
        case PeriodUnit.unknown:
          return 'Free Trial';
      }
    }
    final String price = intro.priceString.trim();
    if (price.isEmpty) return null;
    return 'Intro Offer • $price';
  }

  static String _formatAnnualMonthlyEquivalent(StoreProduct annualProduct) {
    if (annualProduct.price <= 0) {
      return const ProPricingOffer().annualMonthlyEquivalentString;
    }
    final double perMonth = annualProduct.price / 12.0;
    final Match? prefixMatch =
        RegExp(r'^[^\d\s.,-]+').firstMatch(annualProduct.priceString.trim());
    final String currencyPrefix = prefixMatch?.group(0) ?? '\$';
    return '$currencyPrefix${perMonth.toStringAsFixed(2)}/mo';
  }

  static PurchasesErrorCode _parsePurchasesErrorCode(PlatformException e) {
    try {
      return PurchasesErrorHelper.getErrorCode(e);
    } catch (_) {
      return PurchasesErrorCode.unknownError;
    }
  }

  static String _friendlyPurchaseError(
    PurchasesErrorCode code,
    String? rawMessage,
  ) {
    switch (code) {
      case PurchasesErrorCode.networkError:
      case PurchasesErrorCode.offlineConnectionError:
        return 'Network error while contacting the store. Please check your connection and try again.';
      case PurchasesErrorCode.purchaseNotAllowedError:
        return 'Purchases are not allowed on this device or store account.';
      case PurchasesErrorCode.productNotAvailableForPurchaseError:
        return 'This product is currently unavailable in the store.';
      case PurchasesErrorCode.paymentPendingError:
        return 'Your payment is pending store approval. Access will activate once confirmed.';
      case PurchasesErrorCode.storeProblemError:
        return 'The app store encountered a temporary problem. Please try again shortly.';
      default:
        final String trimmed = (rawMessage ?? '').trim();
        return trimmed.isNotEmpty
            ? trimmed
            : 'Purchase could not be completed (${code.name}).';
    }
  }

  @override
  Future<EntitlementState> fetchEntitlements() async {
    await _loadPersistedGeofencesIfNeeded();
    await _ensureConfigured();
    await _syncRevenueCatIdentity();

    if (!_useMockData && _configured) {
      try {
        final CustomerInfo customerInfo = await _gateway.getCustomerInfo();
        final EntitlementInfo? activePro = _activeProEntitlement(customerInfo);
        final bool isPro = activePro != null;

        _currentState = _currentState.copyWith(
          isPro: isPro,
          activePlan: isPro
              ? _resolveActivePlan(activePro)
              : SubscriptionPlan.free,
          renewalDate: isPro ? _parseExpirationDate(activePro) : null,
        );
      } catch (_) {
        // Preserve existing state when offline or transient SDK error occurs.
      }
    }

    return _currentState;
  }

  @override
  Future<ProPricingOffer> fetchProPricing() async {
    const ProPricingOffer fallback = ProPricingOffer();
    if (_useMockData) {
      return fallback;
    }

    await _ensureConfigured();
    if (!_configured) {
      return fallback;
    }

    try {
      final Offerings offerings = await _gateway.getOfferings();
      final Offering? current = offerings.current;
      final Package? weeklyPkg =
          _findSubscriptionPackage(current, SubscriptionPlan.proWeekly);
      final Package? monthlyPkg =
          _findSubscriptionPackage(current, SubscriptionPlan.proMonthly);
      final Package? annualPkg =
          _findSubscriptionPackage(current, SubscriptionPlan.proAnnual);

      if (weeklyPkg == null && monthlyPkg == null && annualPkg == null) {
        return fallback;
      }

      final String weeklyPrice =
          weeklyPkg != null && weeklyPkg.storeProduct.priceString.trim().isNotEmpty
              ? weeklyPkg.storeProduct.priceString.trim()
              : fallback.weeklyPriceString;
      final String monthlyPrice =
          monthlyPkg != null && monthlyPkg.storeProduct.priceString.trim().isNotEmpty
              ? monthlyPkg.storeProduct.priceString.trim()
              : fallback.monthlyPriceString;
      final String annualPrice =
          annualPkg != null && annualPkg.storeProduct.priceString.trim().isNotEmpty
              ? annualPkg.storeProduct.priceString.trim()
              : fallback.annualPriceString;
      final String annualMonthlyEq = annualPkg != null
          ? _formatAnnualMonthlyEquivalent(annualPkg.storeProduct)
          : fallback.annualMonthlyEquivalentString;
      final String? annualIntroOffer = formatIntroductoryOfferLabel(
        annualPkg?.storeProduct.introductoryPrice,
      );

      return ProPricingOffer(
        weeklyPriceString: weeklyPrice,
        hasWeeklyPlan: weeklyPkg != null,
        monthlyPriceString: monthlyPrice,
        annualPriceString: annualPrice,
        annualMonthlyEquivalentString: annualMonthlyEq,
        annualIntroOfferLabel: annualIntroOffer,
        isLiveStorePrice: true,
      );
    } catch (_) {
      return fallback;
    }
  }

  @override
  Future<EntitlementState> purchaseProPlan(SubscriptionPlan plan) async {
    await _loadPersistedGeofencesIfNeeded();

    // Strict guard: mock upgrade flow is ONLY permitted when USE_MOCK_DATA=true.
    if (_useMockData) {
      final DateTime now = DateTime.now().toUtc();
      final DateTime? renewal;
      switch (plan) {
        case SubscriptionPlan.proAnnual:
          renewal = now.add(const Duration(days: 365));
        case SubscriptionPlan.proMonthly:
          renewal = now.add(const Duration(days: 30));
        case SubscriptionPlan.proWeekly:
          renewal = now.add(const Duration(days: 7));
        case SubscriptionPlan.free:
          renewal = null;
      }

      _currentState = _currentState.copyWith(
        isPro: plan != SubscriptionPlan.free,
        activePlan: plan,
        renewalDate: renewal,
      );
      return _currentState;
    }

    if (plan == SubscriptionPlan.free) {
      return _currentState;
    }

    await _ensureConfigured();
    await _syncRevenueCatIdentity();

    if (!_configured) {
      throw const MonetizationException(
        'In-app subscriptions are unavailable on this device. Please subscribe via Google Play or the App Store.',
      );
    }

    try {
      final Offerings offerings = await _gateway.getOfferings();
      final Package? packageToBuy =
          _findSubscriptionPackage(offerings.current, plan);

      if (packageToBuy == null) {
        throw const MonetizationException(
          'This subscription plan is currently unavailable in the store. Please try again later.',
        );
      }

      final PurchaseResult purchaseResult = await _gateway.purchase(
        PurchaseParams.package(packageToBuy),
      );
      final CustomerInfo customerInfo = purchaseResult.customerInfo;
      final EntitlementInfo? activePro = _activeProEntitlement(customerInfo);
      final bool isPro = activePro != null;

      _currentState = _currentState.copyWith(
        isPro: isPro,
        activePlan: isPro
            ? _resolveActivePlan(activePro, fallback: plan)
            : SubscriptionPlan.free,
        renewalDate: isPro ? _parseExpirationDate(activePro) : null,
      );
      return _currentState;
    } on PlatformException catch (e) {
      final PurchasesErrorCode errorCode = _parsePurchasesErrorCode(e);
      if (errorCode == PurchasesErrorCode.purchaseCancelledError) {
        // User cancelled cleanly: preserve existing state and NEVER grant Pro.
        return _currentState;
      }
      throw MonetizationException(_friendlyPurchaseError(errorCode, e.message));
    } on MonetizationException {
      rethrow;
    } catch (e) {
      throw MonetizationException('Unable to complete purchase: $e');
    }
  }

  @override
  Future<EntitlementState> restorePurchases() async {
    await _loadPersistedGeofencesIfNeeded();

    if (_useMockData) {
      return _currentState;
    }

    await _ensureConfigured();
    await _syncRevenueCatIdentity();

    if (!_configured) {
      throw const MonetizationException(
        'Restoring purchases is unavailable on this device.',
      );
    }

    try {
      final CustomerInfo customerInfo = await _gateway.restorePurchases();
      final EntitlementInfo? activePro = _activeProEntitlement(customerInfo);
      final bool isPro = activePro != null;

      _currentState = _currentState.copyWith(
        isPro: isPro,
        activePlan: isPro
            ? _resolveActivePlan(activePro)
            : SubscriptionPlan.free,
        renewalDate: isPro ? _parseExpirationDate(activePro) : null,
      );
      return _currentState;
    } on PlatformException catch (e) {
      final PurchasesErrorCode errorCode = _parsePurchasesErrorCode(e);
      if (errorCode == PurchasesErrorCode.purchaseCancelledError) {
        return _currentState;
      }
      throw MonetizationException(_friendlyPurchaseError(errorCode, e.message));
    } on MonetizationException {
      rethrow;
    } catch (e) {
      throw MonetizationException('Unable to restore purchases: $e');
    }
  }

  @override
  Future<List<ArtistBoostPackage>> fetchBoostPackages() async {
    if (_useMockData) {
      return _defaultBoostPackages;
    }

    await _ensureConfigured();
    if (!_configured) {
      return _defaultBoostPackages;
    }

    try {
      final List<String> skus = _defaultBoostPackages
          .map((ArtistBoostPackage p) => p.productId)
          .toList(growable: false);
      final List<StoreProduct> products = await _gateway.getProducts(
        skus,
        productCategory: ProductCategory.nonSubscription,
      );
      if (products.isEmpty) {
        return _defaultBoostPackages;
      }

      final Map<String, StoreProduct> byId = <String, StoreProduct>{};
      for (final StoreProduct product in products) {
        byId[product.identifier] = product;
        final String baseId = product.identifier.split(':').first;
        byId.putIfAbsent(baseId, () => product);
      }

      return _defaultBoostPackages.map((ArtistBoostPackage pkg) {
        final StoreProduct? storeProduct = byId[pkg.productId];
        final String livePrice = storeProduct?.priceString.trim() ?? '';
        if (livePrice.isEmpty) return pkg;
        return pkg.copyWith(priceDisplay: livePrice);
      }).toList(growable: false);
    } catch (_) {
      return _defaultBoostPackages;
    }
  }

  Future<Map<String, dynamic>> _invokeActivateTrackBoost(
    Map<String, dynamic> payload,
  ) async {
    if (_activateTrackBoostOverride != null) {
      return _activateTrackBoostOverride(payload);
    }
    final HttpsCallable callable =
        FirebaseFunctions.instanceFor(region: 'us-central1')
            .httpsCallable('activateTrackBoost');
    final HttpsCallableResult<dynamic> result =
        await callable.call<dynamic>(payload);
    final dynamic data = result.data;
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return const <String, dynamic>{};
  }

  @override
  Future<DateTime> purchaseArtistBoost({
    required String trackId,
    required String targetZip,
    required ArtistBoostPackage package,
  }) async {
    final String trimmedTrackId = trackId.trim();
    final String trimmedZip = targetZip.trim();

    if (trimmedTrackId.isEmpty) {
      throw const MonetizationException('A valid track is required to boost.');
    }
    if (!_zipRegex.hasMatch(trimmedZip)) {
      throw const MonetizationException(
        'Please enter a valid 5-digit US ZIP code for your target broadcast zone.',
      );
    }
    if (!_validBoostProductIds.contains(package.productId)) {
      throw MonetizationException(
        'Unsupported boost package: ${package.productId}',
      );
    }

    // Strict guard: mock boost flow is ONLY permitted when USE_MOCK_DATA=true.
    if (_useMockData) {
      return DateTime.now().toUtc().add(Duration(hours: package.durationHours));
    }

    await _ensureConfigured();
    await _syncRevenueCatIdentity();

    if (!_configured) {
      throw const MonetizationException(
        'Artist Boost purchases require Google Play or the App Store.',
      );
    }

    // Tag pending boost metadata as RevenueCat subscriber attributes prior to
    // checkout so the server-side NON_RENEWING_PURCHASE webhook can also match
    // and recover the boost if the client disconnects mid-flight.
    try {
      await _gateway.setAttributes(<String, String>{
        'pending_boost_track_id': trimmedTrackId,
        'pending_boost_zip': trimmedZip,
      });
    } catch (_) {
      // Non-fatal: primary activation runs via activateTrackBoost callable.
    }

    final PurchaseResult purchaseResult;
    try {
      final List<StoreProduct> products = await _gateway.getProducts(
        <String>[package.productId],
        productCategory: ProductCategory.nonSubscription,
      );

      StoreProduct? matchedProduct;
      for (final StoreProduct candidate in products) {
        if (candidate.identifier == package.productId ||
            candidate.identifier.startsWith('${package.productId}:')) {
          matchedProduct = candidate;
          break;
        }
      }
      matchedProduct ??= products.isNotEmpty ? products.first : null;

      if (matchedProduct == null) {
        throw MonetizationException(
          'Boost product "${package.label}" is currently unavailable in the store.',
        );
      }

      purchaseResult = await _gateway.purchase(
        PurchaseParams.storeProduct(matchedProduct),
      );
    } on PlatformException catch (e) {
      final PurchasesErrorCode errorCode = _parsePurchasesErrorCode(e);
      if (errorCode == PurchasesErrorCode.purchaseCancelledError) {
        throw const PurchaseCancelledException();
      }
      throw MonetizationException(_friendlyPurchaseError(errorCode, e.message));
    } on MonetizationException {
      rethrow;
    } catch (e) {
      throw MonetizationException('Unable to complete boost purchase: $e');
    }

    // Extract verified store transaction ID (max 160 chars per backend contract).
    final String rawTxId =
        purchaseResult.storeTransaction.transactionIdentifier.trim();
    final String fallbackTxId =
        '${package.productId}_${trimmedTrackId}_${DateTime.now().toUtc().millisecondsSinceEpoch}';
    final String transactionId = (rawTxId.isNotEmpty ? rawTxId : fallbackTxId)
        .substring(0, (rawTxId.isNotEmpty ? rawTxId : fallbackTxId).length.clamp(0, 160));

    // Persist boost immediately in Firestore via `activateTrackBoost` (us-central1).
    try {
      final Map<String, dynamic> response = await _invokeActivateTrackBoost(
        <String, dynamic>{
          'trackId': trimmedTrackId,
          'targetZip': trimmedZip,
          'productId': package.productId,
          'transactionId': transactionId,
        },
      );

      final String? boostedUntilIso = response['boostedUntil'] as String?;
      final DateTime? parsedBoostedUntil = boostedUntilIso != null
          ? DateTime.tryParse(boostedUntilIso)?.toUtc()
          : null;

      return parsedBoostedUntil ??
          DateTime.now().toUtc().add(Duration(hours: package.durationHours));
    } on FirebaseFunctionsException catch (e) {
      throw MonetizationException(
        e.message ?? 'Payment succeeded, but boost activation failed (${e.code}).',
      );
    } on MonetizationException {
      rethrow;
    } catch (e) {
      throw MonetizationException(
        'Payment succeeded, but boost activation failed: $e',
      );
    }
  }

  @override
  Future<EntitlementState> saveGeofence(SavedGeofence geofence) async {
    await _loadPersistedGeofencesIfNeeded();

    final bool isUpdatingExisting = _currentState.savedGeofences
        .any((SavedGeofence g) => g.id == geofence.id);

    if (!_currentState.isPro &&
        !isUpdatingExisting &&
        _currentState.savedGeofences.length >=
            MonetizationRepository.freeGeofenceLimit) {
      throw const FreeGeofenceLimitExceededException();
    }

    final List<SavedGeofence> updated = <SavedGeofence>[
      ..._currentState.savedGeofences
          .where((SavedGeofence g) => g.id != geofence.id),
      geofence,
    ];

    _currentState = _currentState.copyWith(savedGeofences: updated);
    await _persistGeofences(updated);
    return _currentState;
  }

  @override
  Future<EntitlementState> removeGeofence(String geofenceId) async {
    await _loadPersistedGeofencesIfNeeded();

    final List<SavedGeofence> updated = _currentState.savedGeofences
        .where((SavedGeofence g) => g.id != geofenceId)
        .toList(growable: false);

    _currentState = _currentState.copyWith(savedGeofences: updated);
    await _persistGeofences(updated);
    return _currentState;
  }
}

@Riverpod(keepAlive: true)
MonetizationRepository monetizationRepository(Ref ref) {
  return RevenueCatMonetizationRepository();
}
