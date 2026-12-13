import 'package:crime_maps/features/monetization/presentation/ad_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

void main() {
  tearDown(AdService.resetForTest);

  group('AdService App Open & Transition Interstitial Revenue Optimization', () {
    test('App Open ad enforces Free-tier only, iOS ATT nonPersonalizedAds, no-nav, no-removal, and 4-min cooldown', () async {
      final List<({String unitId, bool? nonPersonalized})> calls =
          <({String unitId, bool? nonPersonalized})>[];
      AdService.debugAppOpenShowOverride = ({
        required String adUnitId,
        required AdRequest request,
      }) async {
        calls.add((
          unitId: adUnitId,
          nonPersonalized: request.nonPersonalizedAds,
        ));
        return true;
      };

      final DateTime t0 = DateTime.utc(2026, 12, 13, 18, 0, 0);

      // Pro users never see App Open ads.
      expect(
        await AdService.maybeShowAppOpenAd(
          isPro: true,
          nowOverride: t0,
          adUnitIdOverride: 'ca-app-pub-test/app-open',
        ),
        isFalse,
      );

      // Active driving navigation never shows App Open ads.
      expect(
        await AdService.maybeShowAppOpenAd(
          isPro: false,
          isNavigating: true,
          nowOverride: t0,
          adUnitIdOverride: 'ca-app-pub-test/app-open',
        ),
        isFalse,
      );

      // 100% Free Record Removal flow never shows App Open ads.
      AdService.setFreeRemovalSheetOpen(true);
      expect(
        await AdService.maybeShowAppOpenAd(
          isPro: false,
          nowOverride: t0,
          adUnitIdOverride: 'ca-app-pub-test/app-open',
        ),
        isFalse,
      );
      AdService.setFreeRemovalSheetOpen(false);

      // Free-tier non-navigating resume on iOS shows with ATT-safe nonPersonalizedAds=true.
      expect(
        await AdService.maybeShowAppOpenAd(
          isPro: false,
          nowOverride: t0,
          adUnitIdOverride: 'ca-app-pub-test/ios-app-open',
          platformOverride: TargetPlatform.iOS,
        ),
        isTrue,
      );
      expect(calls.length, equals(1));
      expect(calls.first.nonPersonalized, isTrue);

      // Within 4-minute cooldown -> blocked.
      expect(
        await AdService.maybeShowAppOpenAd(
          isPro: false,
          nowOverride: t0.add(const Duration(minutes: 2)),
          adUnitIdOverride: 'ca-app-pub-test/ios-app-open',
          platformOverride: TargetPlatform.iOS,
        ),
        isFalse,
      );

      // After 4-minute cooldown on Android -> allowed with standard personalized request.
      expect(
        await AdService.maybeShowAppOpenAd(
          isPro: false,
          nowOverride: t0.add(const Duration(minutes: 5)),
          adUnitIdOverride: 'ca-app-pub-test/android-app-open',
          platformOverride: TargetPlatform.android,
        ),
        isTrue,
      );
      expect(calls.length, equals(2));
      expect(calls.last.nonPersonalized, isFalse);
    });

    test('Transition Interstitial enforces 2-transition warm-up, 3-min cap, Pro/Paywall/Nav/Removal exclusions', () async {
      int showCount = 0;
      AdService.debugInterstitialShowOverride = ({
        required String adUnitId,
        required AdRequest request,
      }) async {
        showCount += 1;
        return true;
      };

      final DateTime t0 = DateTime.utc(2026, 12, 13, 19, 0, 0);

      // Blocked on Pro, Paywall, Navigation, and Free Removal.
      expect(
        await AdService.maybeShowTransitionInterstitial(
          isPro: true,
          nowOverride: t0,
          adUnitIdOverride: 'ca-app-pub-test/interstitial',
        ),
        isFalse,
      );
      expect(
        await AdService.maybeShowTransitionInterstitial(
          isPro: false,
          isPaywallRoute: true,
          nowOverride: t0,
          adUnitIdOverride: 'ca-app-pub-test/interstitial',
        ),
        isFalse,
      );
      expect(
        await AdService.maybeShowTransitionInterstitial(
          isPro: false,
          isNavigating: true,
          nowOverride: t0,
          adUnitIdOverride: 'ca-app-pub-test/interstitial',
        ),
        isFalse,
      );
      AdService.setFreeRemovalSheetOpen(true);
      expect(
        await AdService.maybeShowTransitionInterstitial(
          isPro: false,
          nowOverride: t0,
          adUnitIdOverride: 'ca-app-pub-test/interstitial',
        ),
        isFalse,
      );
      AdService.setFreeRemovalSheetOpen(false);

      // First transition warms up without interrupting initial session UX.
      expect(
        await AdService.maybeShowTransitionInterstitial(
          isPro: false,
          nowOverride: t0,
          adUnitIdOverride: 'ca-app-pub-test/interstitial',
        ),
        isFalse,
      );
      expect(showCount, equals(0));

      // Second transition shows interstitial cleanly.
      expect(
        await AdService.maybeShowTransitionInterstitial(
          isPro: false,
          nowOverride: t0,
          adUnitIdOverride: 'ca-app-pub-test/interstitial',
        ),
        isTrue,
      );
      expect(showCount, equals(1));

      // Within 3-minute cap -> suppressed.
      expect(
        await AdService.maybeShowTransitionInterstitial(
          isPro: false,
          nowOverride: t0.add(const Duration(minutes: 2)),
          adUnitIdOverride: 'ca-app-pub-test/interstitial',
        ),
        isFalse,
      );

      // After 3-minute cap -> shows again.
      expect(
        await AdService.maybeShowTransitionInterstitial(
          isPro: false,
          nowOverride: t0.add(const Duration(minutes: 4)),
          adUnitIdOverride: 'ca-app-pub-test/interstitial',
        ),
        isTrue,
      );
      expect(showCount, equals(2));
    });
  });
}
