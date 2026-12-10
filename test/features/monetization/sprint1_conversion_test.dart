import 'package:crime_maps/core/mock/seed_data.dart';
import 'package:crime_maps/core/theme/app_theme.dart';
import 'package:crime_maps/features/incidents/presentation/widgets/incident_detail_sheet.dart';
import 'package:crime_maps/features/map/domain/map_interest.dart';
import 'package:crime_maps/features/map/presentation/interest_preferences_controller.dart';
import 'package:crime_maps/features/map/presentation/widgets/interest_onboarding_sheet.dart';
import 'package:crime_maps/features/map/presentation/widgets/street_view_3d_screen.dart';
import 'package:crime_maps/features/memorials/domain/memorial_model.dart';
import 'package:crime_maps/features/memorials/presentation/widgets/memorial_detail_sheet.dart';
import 'package:crime_maps/features/monetization/data/revenuecat_monetization_repository.dart';
import 'package:crime_maps/features/monetization/domain/monetization_repository.dart';
import 'package:crime_maps/features/monetization/domain/subscription_tier.dart';
import 'package:crime_maps/features/monetization/presentation/ad_service.dart';
import 'package:crime_maps/features/monetization/presentation/monetization_controller.dart';
import 'package:crime_maps/features/monetization/presentation/paywall_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

CustomerInfo _buildCustomerInfo({
  required bool hasProAccess,
  String productId = 'pro_weekly',
  String? expirationDateIso,
}) {
  final Map<String, EntitlementInfo> active = <String, EntitlementInfo>{};
  if (hasProAccess) {
    active['pro_access'] = EntitlementInfo(
      'pro_access',
      true,
      true,
      '2026-12-10T00:00:00Z',
      '2026-12-10T00:00:00Z',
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
    '2026-12-10T00:00:00Z',
    'test-uid-sprint1',
    <String, String?>{},
    '2026-12-10T00:00:00Z',
  );
}

Offerings _buildSprint1Offerings({
  bool includeWeekly = true,
  String weeklyPrice = '\$3.49',
  double weeklyNumeric = 3.49,
  String monthlyPrice = '\$6.99',
  double monthlyNumeric = 6.99,
  String annualPrice = '\$49.99',
  double annualNumeric = 49.99,
  IntroductoryPrice? annualIntroPrice,
}) {
  const PresentedOfferingContext ctx =
      PresentedOfferingContext('default', null, null);
  final Package? weeklyPkg = includeWeekly
      ? Package(
          r'$rc_weekly',
          PackageType.weekly,
          StoreProduct(
            'pro_weekly:weekly-base',
            'Crime Maps Pro Weekly',
            'Pro Weekly',
            weeklyNumeric,
            weeklyPrice,
            'USD',
            productCategory: ProductCategory.subscription,
          ),
          ctx,
        )
      : null;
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
      introductoryPrice: annualIntroPrice,
      productCategory: ProductCategory.subscription,
    ),
    ctx,
  );
  final List<Package> packages = <Package>[
    ?weeklyPkg,
    monthlyPkg,
    annualPkg,
  ];
  final Offering defaultOffering = Offering(
    'default',
    'Default Offering',
    const <String, Object>{},
    packages,
    weekly: weeklyPkg,
    monthly: monthlyPkg,
    annual: annualPkg,
  );
  return Offerings(
    <String, Offering>{'default': defaultOffering},
    current: defaultOffering,
  );
}

class _FakeGateway implements RevenueCatGateway {
  _FakeGateway({
    this.offerings,
    this.purchaseResult,
    this.purchaseError,
  });

  final Offerings? offerings;
  final PurchaseResult? purchaseResult;
  final Object? purchaseError;

  @override
  Future<void> configure(PurchasesConfiguration configuration) async {}

  @override
  Future<void> logIn(String appUserId) async {}

  @override
  Future<CustomerInfo> getCustomerInfo() async =>
      _buildCustomerInfo(hasProAccess: false);

  @override
  Future<Offerings> getOfferings() async =>
      offerings ?? _buildSprint1Offerings();

  @override
  Future<List<StoreProduct>> getProducts(
    List<String> productIdentifiers, {
    ProductCategory productCategory = ProductCategory.subscription,
  }) async =>
      const <StoreProduct>[];

  @override
  Future<PurchaseResult> purchase(PurchaseParams purchaseParams) async {
    if (purchaseError != null) throw purchaseError!;
    return purchaseResult ??
        PurchaseResult(
          _buildCustomerInfo(hasProAccess: true, productId: 'pro_weekly'),
          const StoreTransaction(
            'GPA.5555-6666-7777-88888',
            'pro_weekly:weekly-base',
            '2026-12-10T12:00:00Z',
          ),
        );
  }

  @override
  Future<CustomerInfo> restorePurchases() async =>
      _buildCustomerInfo(hasProAccess: false);

  @override
  Future<void> setAttributes(Map<String, String> attributes) async {}
}

class _MemoryInterestStorage implements InterestStorage {
  _MemoryInterestStorage({this.stored});

  MapInterestPreferences? stored;
  int saveCount = 0;

  @override
  Future<MapInterestPreferences?> load() async => stored;

  @override
  Future<void> save(MapInterestPreferences preferences) async {
    saveCount += 1;
    stored = preferences;
  }
}

void main() {
  tearDown(() {
    AdService.resetForTest();
    InterestOnboardingSheet.dismissDay0ProIntro();
    debugDefaultTargetPlatformOverride = null;
  });

  group('iOS ATT-Safe Non-Personalized AdMob', () {
    test('AdService.buildAdRequest enforces nonPersonalizedAds: true on iOS', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final AdRequest iosRequest = AdService.buildAdRequest();
      expect(iosRequest.nonPersonalizedAds, isTrue);

      final AdRequest iosExplicit =
          AdService.buildAdRequest(platformOverride: TargetPlatform.iOS);
      expect(iosExplicit.nonPersonalizedAds, isTrue);

      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final AdRequest androidRequest = AdService.buildAdRequest();
      expect(androidRequest.nonPersonalizedAds, isFalse);
    });
  });

  group('Rewarded Video 3D Unlock Helper & Choice Sheets', () {
    test('showRewarded3dUnlock grants preview reward in mock mode and skips native SDK when unavailable',
        () async {
      bool mockEarned = false;
      bool mockUnavailable = false;
      await AdService.showRewarded3dUnlock(
        useMockDataOverride: true,
        isWebOverride: false,
        onRewardEarned: () => mockEarned = true,
        onUnavailable: () => mockUnavailable = true,
      );
      expect(mockEarned, isTrue);
      expect(mockUnavailable, isFalse);

      // Live mode with empty unit ID -> cleanly calls onUnavailable, never earns reward.
      bool liveEarned = false;
      bool liveUnavailable = false;
      await AdService.showRewarded3dUnlock(
        useMockDataOverride: false,
        isWebOverride: false,
        adUnitIdOverride: '',
        platformOverride: TargetPlatform.android,
        onRewardEarned: () => liveEarned = true,
        onUnavailable: () => liveUnavailable = true,
      );
      expect(liveEarned, isFalse);
      expect(liveUnavailable, isTrue);

      // Web -> cleanly calls onUnavailable.
      bool webEarned = false;
      bool webUnavailable = false;
      await AdService.showRewarded3dUnlock(
        useMockDataOverride: false,
        isWebOverride: true,
        adUnitIdOverride: 'ca-app-pub-test/rewarded',
        onRewardEarned: () => webEarned = true,
        onUnavailable: () => webUnavailable = true,
      );
      expect(webEarned, isFalse);
      expect(webUnavailable, isTrue);
    });

    test('showRewarded3dUnlock passes ATT-safe nonPersonalizedAds: true on iOS',
        () async {
      AdRequest? capturedRequest;
      String? capturedUnitId;
      bool earned = false;

      AdService.debugRewardedLoaderOverride = ({
        required String adUnitId,
        required AdRequest request,
        required VoidCallback onRewardEarned,
        VoidCallback? onUnavailable,
      }) async {
        capturedUnitId = adUnitId;
        capturedRequest = request;
        onRewardEarned();
      };

      await AdService.showRewarded3dUnlock(
        useMockDataOverride: false,
        isWebOverride: false,
        adUnitIdOverride: 'ca-app-pub-ios/rewarded',
        platformOverride: TargetPlatform.iOS,
        onRewardEarned: () => earned = true,
      );

      expect(capturedUnitId, equals('ca-app-pub-ios/rewarded'));
      expect(capturedRequest?.nonPersonalizedAds, isTrue);
      expect(earned, isTrue);
    });

    testWidgets(
      'IncidentDetailSheet offers Pro + Rewarded 3D Peek choice when available and unlocks StreetView3dScreen on reward',
      (WidgetTester tester) async {
        AdService.debugRewardedPreviewOverride = true;
        final incident = SeedData.buildSeedIncidents().first;

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: Scaffold(
                body: IncidentDetailSheet(incident: incident),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final Finder btn3d = find.byKey(const Key('incident_inspect_3d_button'));
        await tester.ensureVisible(btn3d);
        await tester.pumpAndSettle();
        await tester.tap(btn3d);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('rewarded_3d_choice_sheet')), findsOneWidget);
        expect(
          find.text('Unlock Crime Maps Pro (Unlimited 3D & Ad-Free)'),
          findsOneWidget,
        );
        expect(
          find.text('Watch 1 Short Ad for a Free 3D Peek'),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('rewarded_3d_watch_ad_button')));
        await tester.pumpAndSettle();

        expect(AdService.isSession3dUnlocked(incident.id), isTrue);
        expect(find.byType(StreetView3dScreen), findsOneWidget);
      },
    );

    testWidgets(
      'MemorialDetailSheet offers Pro + Rewarded 3D Peek choice when available and routes Pro CTA cleanly',
      (WidgetTester tester) async {
        AdService.debugRewardedPreviewOverride = true;
        bool upgradeCalled = false;
        const sampleMemorial = HipHopMemorial(
          id: 'mem-sprint1-test',
          artistName: 'Tupac Shakur (2Pac)',
          subtitle: 'Las Vegas Strip Corridor • Sept 7 / Sept 13, 1996',
          dateLabel: 'Sep 13, 1996',
          cityName: 'Las Vegas',
          citySlug: 'las_vegas',
          stateCode: 'NV',
          region: MemorialRegion.westCoast,
          landmarkName: 'E Flamingo Rd & Koval Ln Intersection',
          address: 'E Flamingo Rd & Koval Ln, Las Vegas, NV 89109',
          latitude: 36.1147,
          longitude: -115.1636,
          summary: 'Historical documentary landmark summary.',
          sourceCitation: 'Public Archives',
        );

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: Scaffold(
                body: MemorialDetailSheet(
                  memorial: sampleMemorial,
                  onUpgradeToPro: () => upgradeCalled = true,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final Finder btn3d =
            find.byKey(const Key('memorial_sheet_3d_mem-sprint1-test'));
        await tester.ensureVisible(btn3d);
        await tester.pumpAndSettle();
        await tester.tap(btn3d);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('rewarded_3d_choice_sheet')), findsOneWidget);
        await tester.tap(find.byKey(const Key('rewarded_3d_upgrade_pro_button')));
        await tester.pumpAndSettle();

        expect(upgradeCalled, isTrue);
      },
    );
  });

  group('pro_weekly SKU, 7-Day Trial Display & Zero Free-Pro Leak', () {
    test('parses live pro_weekly + 7-Day Free Trial introductoryPrice and falls back cleanly when absent',
        () async {
      final _FakeGateway withWeeklyGateway = _FakeGateway(
        offerings: _buildSprint1Offerings(
          includeWeekly: true,
          weeklyPrice: '\$3.99',
          weeklyNumeric: 3.99,
          annualIntroPrice: const IntroductoryPrice(
            0.0,
            '\$0.00',
            'P7D',
            1,
            PeriodUnit.day,
            7,
          ),
        ),
      );
      final RevenueCatMonetizationRepository repoWithWeekly =
          RevenueCatMonetizationRepository(
        gateway: withWeeklyGateway,
        useMockDataOverride: () => false,
        isWebOverride: () => false,
        apiKeyOverride: () => 'test_rc_key',
      );

      final ProPricingOffer liveOffer = await repoWithWeekly.fetchProPricing();
      expect(liveOffer.isLiveStorePrice, isTrue);
      expect(liveOffer.hasWeeklyPlan, isTrue);
      expect(liveOffer.weeklyPriceString, equals('\$3.99'));
      expect(liveOffer.annualIntroOfferLabel, equals('7-Day Free Trial'));

      // 1-week free trial also formats as 7-Day Free Trial.
      expect(
        RevenueCatMonetizationRepository.formatIntroductoryOfferLabel(
          const IntroductoryPrice(0.0, '\$0.00', 'P1W', 1, PeriodUnit.week, 1),
        ),
        equals('7-Day Free Trial'),
      );

      // Absent pro_weekly & no introductoryPrice -> graceful fallback without false trial.
      final _FakeGateway withoutWeeklyGateway = _FakeGateway(
        offerings: _buildSprint1Offerings(
          includeWeekly: false,
          annualIntroPrice: null,
        ),
      );
      final RevenueCatMonetizationRepository repoWithoutWeekly =
          RevenueCatMonetizationRepository(
        gateway: withoutWeeklyGateway,
        useMockDataOverride: () => false,
        isWebOverride: () => false,
        apiKeyOverride: () => 'test_rc_key',
      );

      final ProPricingOffer fallbackOffer =
          await repoWithoutWeekly.fetchProPricing();
      expect(fallbackOffer.isLiveStorePrice, isTrue);
      expect(fallbackOffer.hasWeeklyPlan, isFalse);
      expect(fallbackOffer.weeklyPriceString, equals('\$3.49'));
      expect(fallbackOffer.annualIntroOfferLabel, isNull);
    });

    test('zero Free-Pro leak across weekly, monthly, and annual cancel/error in live mode',
        () async {
      for (final SubscriptionPlan plan in const <SubscriptionPlan>[
        SubscriptionPlan.proWeekly,
        SubscriptionPlan.proMonthly,
        SubscriptionPlan.proAnnual,
      ]) {
        final RevenueCatMonetizationRepository cancelRepo =
            RevenueCatMonetizationRepository(
          gateway: _FakeGateway(
            purchaseError: PlatformException(
              code: PurchasesErrorCode.purchaseCancelledError.index.toString(),
              message: 'User cancelled',
            ),
          ),
          useMockDataOverride: () => false,
          isWebOverride: () => false,
          apiKeyOverride: () => 'test_rc_key',
        );
        final EntitlementState cancelled =
            await cancelRepo.purchaseProPlan(plan);
        expect(cancelled.isPro, isFalse, reason: 'Cancel leaked Pro for $plan');
        expect(cancelled.activePlan, equals(SubscriptionPlan.free));

        final RevenueCatMonetizationRepository errorRepo =
            RevenueCatMonetizationRepository(
          gateway: _FakeGateway(
            purchaseError: PlatformException(
              code: PurchasesErrorCode.storeProblemError.index.toString(),
              message: 'Store error',
            ),
          ),
          useMockDataOverride: () => false,
          isWebOverride: () => false,
          apiKeyOverride: () => 'test_rc_key',
        );
        await expectLater(
          () => errorRepo.purchaseProPlan(plan),
          throwsA(isA<MonetizationException>()),
        );
        final EntitlementState afterError = await errorRepo.fetchEntitlements();
        expect(afterError.isPro, isFalse, reason: 'Error leaked Pro for $plan');
        expect(afterError.activePlan, equals(SubscriptionPlan.free));
      }

      // Live weekly purchase when pro_weekly is absent from Offerings throws without unlocking.
      final RevenueCatMonetizationRepository missingWeeklyRepo =
          RevenueCatMonetizationRepository(
        gateway: _FakeGateway(
          offerings: _buildSprint1Offerings(includeWeekly: false),
        ),
        useMockDataOverride: () => false,
        isWebOverride: () => false,
        apiKeyOverride: () => 'test_rc_key',
      );
      await expectLater(
        () => missingWeeklyRepo.purchaseProPlan(SubscriptionPlan.proWeekly),
        throwsA(isA<MonetizationException>()),
      );
      expect((await missingWeeklyRepo.fetchEntitlements()).isPro, isFalse);

      // Live weekly purchase succeeds ONLY when CustomerInfo returns active entitlement.
      final RevenueCatMonetizationRepository successRepo =
          RevenueCatMonetizationRepository(
        gateway: _FakeGateway(
          purchaseResult: PurchaseResult(
            _buildCustomerInfo(
              hasProAccess: true,
              productId: 'pro_weekly:weekly-base',
              expirationDateIso: '2026-12-17T00:00:00Z',
            ),
            const StoreTransaction(
              'GPA.1234-5678-9012-34567',
              'pro_weekly:weekly-base',
              '2026-12-10T12:00:00Z',
            ),
          ),
        ),
        useMockDataOverride: () => false,
        isWebOverride: () => false,
        apiKeyOverride: () => 'test_rc_key',
      );
      final EntitlementState weeklyActive =
          await successRepo.purchaseProPlan(SubscriptionPlan.proWeekly);
      expect(weeklyActive.isPro, isTrue);
      expect(weeklyActive.activePlan, equals(SubscriptionPlan.proWeekly));
    });

    testWidgets(
      'PaywallScreen renders Pro Weekly card & dynamic 7-Day Free Trial badge only when provided by store metadata',
      (WidgetTester tester) async {
        const ProPricingOffer offerWithTrialAndWeekly = ProPricingOffer(
          weeklyPriceString: '\$3.49',
          hasWeeklyPlan: true,
          monthlyPriceString: '\$6.99',
          annualPriceString: '\$49.99',
          annualMonthlyEquivalentString: '\$4.17/mo',
          annualIntroOfferLabel: '7-Day Free Trial',
          isLiveStorePrice: true,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              proPricingOfferProvider
                  .overrideWith((Ref ref) async => offerWithTrialAndWeekly),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const PaywallScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('plan_weekly_card')), findsOneWidget);
        expect(find.text('\$3.49 / wk'), findsOneWidget);
        expect(
          find.byKey(const Key('annual_intro_offer_badge')),
          findsOneWidget,
        );
        expect(find.text('7-Day Free Trial'), findsOneWidget);
        expect(
          find.text('Start 7-Day Free Trial • \$49.99 / Year'),
          findsOneWidget,
        );

        // Select Pro Weekly -> CTA updates cleanly.
        final Finder weeklyCard = find.byKey(const Key('plan_weekly_card'));
        await tester.ensureVisible(weeklyCard);
        await tester.pumpAndSettle();
        await tester.tap(weeklyCard);
        await tester.pumpAndSettle();
        expect(find.text('Upgrade Now • \$3.49 / Week'), findsOneWidget);
      },
    );
  });

  group('Day-0 Soft Onboarding Pro Intro', () {
    testWidgets(
      'shows non-blocking Day-0 Pro card on initial first-launch onboarding for Free users and never on repeat Customize My Map visits',
      (WidgetTester tester) async {
        final _MemoryInterestStorage storage = _MemoryInterestStorage(
          stored: MapInterestPreferences.allEnabled(
            hasCompletedOnboarding: false,
          ),
        );
        final ProviderContainer container = ProviderContainer(
          overrides: <Override>[
            interestStorageProvider.overrideWithValue(storage),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: Scaffold(
                body: Builder(
                  builder: (BuildContext context) => Center(
                    child: ElevatedButton(
                      key: const Key('open_onboarding_btn'),
                      onPressed: () => InterestOnboardingSheet.show(context),
                      child: const Text('Open'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        // Hydrate controller so hasCompletedOnboarding == false.
        container.read(interestPreferencesControllerProvider);
        await tester.pumpAndSettle();

        // 1. First-launch onboarding opens -> CTA says "Launch My Curated Map".
        await tester.tap(find.byKey(const Key('open_onboarding_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Launch My Curated Map'), findsOneWidget);

        await tester.tap(find.byKey(const Key('interest_onboarding_save_button')));
        await tester.pumpAndSettle();

        // Sheet closed AND non-blocking Day-0 Pro card appears.
        expect(find.byKey(const Key('interest_onboarding_sheet')), findsNothing);
        expect(find.byKey(const Key('day0_pro_intro_card')), findsOneWidget);
        expect(find.text('Upgrade to Crime Maps Pro'), findsOneWidget);
        expect(find.text('Explore Pro Plans'), findsOneWidget);
        expect(find.text('Continue Free'), findsOneWidget);

        // Tap "Continue Free" -> zero-friction dismissal.
        await tester.tap(find.byKey(const Key('day0_pro_continue_free_button')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('day0_pro_intro_card')), findsNothing);

        // 2. Repeat visit via "Customize My Map" (hasCompletedOnboarding == true):
        // CTA says "Save My Map" and does NOT spam the Day-0 Pro card.
        await tester.tap(find.byKey(const Key('open_onboarding_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Save My Map'), findsOneWidget);

        await tester.tap(find.byKey(const Key('interest_onboarding_save_button')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('day0_pro_intro_card')), findsNothing);
      },
    );
  });
}
