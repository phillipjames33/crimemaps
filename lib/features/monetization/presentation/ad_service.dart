import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../core/config/app_env.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/subscription_tier.dart';
import 'monetization_controller.dart';
import 'paywall_screen.dart';

/// Helper service for initializing and invoking Google Mobile Ads safely.
///
/// The SDK is only ever started on native Android/iOS builds with live data
/// (`USE_MOCK_DATA=false`) and a configured ad unit id. On Web, desktop,
/// mock/emulator runs and Flutter unit tests native platform channels are
/// never touched.
///
/// On iOS, every [AdRequest] sets `nonPersonalizedAds: true` so the app
/// complies cleanly with Apple App Tracking Transparency (ATT) without
/// requiring an intrusive pre-launch tracking prompt.
class AdService {
  const AdService._();

  static Future<bool>? _initFuture;
  static bool _initialized = false;
  static final Set<String> _session3dUnlockedIds = <String>{};

  // High-RPM full-screen ad caches & strict policy/UX guards.
  static AppOpenAd? _cachedAppOpenAd;
  static DateTime? _appOpenLoadedAt;
  static bool _isLoadingAppOpen = false;
  static DateTime? _lastAppOpenShownAt;

  static InterstitialAd? _cachedInterstitialAd;
  static bool _isLoadingInterstitial = false;
  static DateTime? _lastInterstitialShownAt;
  static int _transitionCount = 0;

  static bool _isShowingFullScreenAd = false;
  static bool _isFreeRemovalSheetOpen = false;

  /// Google AdMob policy caps App Open ad cache lifetime at 4 hours.
  static const Duration maxAppOpenCacheAge = Duration(hours: 4);

  /// Minimum cooldown between App Open impressions on foreground resume.
  static const Duration minAppOpenInterval = Duration(minutes: 4);

  /// Matches AdMob Console frequency cap (1 impression per 3 minutes).
  static const Duration minInterstitialInterval = Duration(minutes: 3);

  /// Minimum non-Pro, non-removal tab transitions before the first interstitial.
  static const int minTransitionsBeforeInterstitial = 2;

  /// Optional test/preview override for rewarded 3D peek availability.
  @visibleForTesting
  static bool? debugRewardedPreviewOverride;

  /// Optional test seam for verifying rewarded ad loading/callbacks without
  /// touching native platform channels.
  @visibleForTesting
  static Future<void> Function({
    required String adUnitId,
    required AdRequest request,
    required VoidCallback onRewardEarned,
    VoidCallback? onUnavailable,
  })? debugRewardedLoaderOverride;

  /// Optional test seam for verifying App Open ad gating & ATT-safe requests.
  @visibleForTesting
  static Future<bool> Function({
    required String adUnitId,
    required AdRequest request,
  })? debugAppOpenShowOverride;

  /// Optional test seam for verifying Transition Interstitial gating & caps.
  @visibleForTesting
  static Future<bool> Function({
    required String adUnitId,
    required AdRequest request,
  })? debugInterstitialShowOverride;

  static bool get isInitialized => _initialized;

  static bool get isFreeRemovalSheetOpen => _isFreeRemovalSheetOpen;

  /// Tracks whether the 100% Free Record Removal sheet is currently open so
  /// full-screen ads are strictly suppressed during record removal flows.
  static void setFreeRemovalSheetOpen(bool isOpen) {
    _isFreeRemovalSheetOpen = isOpen;
  }

  /// Builds an AdMob [AdRequest] that enforces `nonPersonalizedAds: true` on
  /// iOS for clean Apple ATT compliance without an upfront tracking prompt.
  static AdRequest buildAdRequest({TargetPlatform? platformOverride}) {
    final TargetPlatform platform = platformOverride ?? defaultTargetPlatform;
    return AdRequest(
      nonPersonalizedAds: platform == TargetPlatform.iOS,
    );
  }

  /// Whether live AdMob banners may be requested on this platform/build.
  static bool get isSupported {
    if (kIsWeb || AppEnv.useMockData) return false;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return false;
    }
    return AppEnv.hasAdmobBannerUnitId;
  }

  /// Whether live AdMob rewarded video ads may be requested on this build.
  static bool get isRewardedSupported {
    if (kIsWeb || AppEnv.useMockData) return false;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return false;
    }
    return AppEnv.hasRewardedAdUnit;
  }

  /// Whether live AdMob Transition Interstitial ads may be requested.
  static bool get isInterstitialSupported {
    if (kIsWeb || AppEnv.useMockData) return false;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return false;
    }
    return AppEnv.hasInterstitialAdUnit;
  }

  /// Whether live AdMob App Open ads may be requested.
  static bool get isAppOpenSupported {
    if (kIsWeb || AppEnv.useMockData) return false;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return false;
    }
    return AppEnv.hasAppOpenAdUnit;
  }

  /// Whether Pro-gated 3D Flyover surfaces should present the Rewarded 3D Peek
  /// choice sheet ("Unlock Pro" OR "Watch 1 Short Ad for a Free 3D Peek").
  ///
  /// Active when a live rewarded ad unit is configured or when mock preview is
  /// explicitly enabled (`ENABLE_REWARDED_PREVIEW=true` or test override).
  static bool get canOfferRewarded3dPeek {
    if (debugRewardedPreviewOverride != null) {
      return debugRewardedPreviewOverride!;
    }
    if (AppEnv.hasRewardedAdUnit) return true;
    return AppEnv.useMockData && AppEnv.enableRewardedPreview;
  }

  /// Returns whether [targetId] has already been unlocked via rewarded video
  /// during the current app session.
  static bool isSession3dUnlocked(String targetId) =>
      _session3dUnlockedIds.contains(targetId);

  /// Records a session-scoped 3D Flyover unlock for [targetId].
  static void markSession3dUnlocked(String targetId) {
    if (targetId.trim().isNotEmpty) {
      _session3dUnlockedIds.add(targetId.trim());
    }
  }

  /// Clears test overrides, timers, and session unlocks between unit tests.
  @visibleForTesting
  static void resetForTest() {
    _session3dUnlockedIds.clear();
    _cachedAppOpenAd = null;
    _appOpenLoadedAt = null;
    _isLoadingAppOpen = false;
    _lastAppOpenShownAt = null;
    _cachedInterstitialAd = null;
    _isLoadingInterstitial = false;
    _lastInterstitialShownAt = null;
    _transitionCount = 0;
    _isShowingFullScreenAd = false;
    _isFreeRemovalSheetOpen = false;
    debugRewardedPreviewOverride = null;
    debugRewardedLoaderOverride = null;
    debugAppOpenShowOverride = null;
    debugInterstitialShowOverride = null;
  }

  /// Starts the SDK exactly once. Safe to call repeatedly (and unawaited);
  /// concurrent callers share the same in-flight future. Never throws.
  static Future<bool> initialize() {
    return _initFuture ??= _initializeOnce();
  }

  static Future<bool> _initializeOnce() async {
    if (!isSupported &&
        !isRewardedSupported &&
        !isInterstitialSupported &&
        !isAppOpenSupported) {
      return false;
    }
    try {
      await MobileAds.instance.initialize();
      _initialized = true;
    } catch (_) {
      _initialized = false;
    }
    return _initialized;
  }

  /// Preloads an App Open ad in the background for Free-tier users.
  /// Never loads on Pro accounts, Web, desktop, or mock builds.
  static Future<void> preloadAppOpenAd({bool isPro = false}) async {
    if (isPro || !isAppOpenSupported || _isLoadingAppOpen) return;
    if (_cachedAppOpenAd != null && _appOpenLoadedAt != null) {
      if (DateTime.now().difference(_appOpenLoadedAt!) < maxAppOpenCacheAge) {
        return;
      }
      unawaited(_cachedAppOpenAd?.dispose());
      _cachedAppOpenAd = null;
      _appOpenLoadedAt = null;
    }

    final bool ready = await initialize();
    if (!ready) return;

    _isLoadingAppOpen = true;
    try {
      await AppOpenAd.load(
        adUnitId: AppEnv.admobAppOpenUnitId,
        request: buildAdRequest(),
        adLoadCallback: AppOpenAdLoadCallback(
          onAdLoaded: (AppOpenAd ad) {
            _isLoadingAppOpen = false;
            _cachedAppOpenAd = ad;
            _appOpenLoadedAt = DateTime.now();
          },
          onAdFailedToLoad: (LoadAdError error) {
            _isLoadingAppOpen = false;
            _cachedAppOpenAd = null;
            _appOpenLoadedAt = null;
          },
        ),
      );
    } catch (_) {
      _isLoadingAppOpen = false;
    }
  }

  /// Displays a preloaded App Open ad when returning to the foreground.
  ///
  /// Strictly skipped for Pro users, during active turn-by-turn navigation,
  /// during 100% Free Record Removal, when another full-screen ad is active,
  /// or within [minAppOpenInterval] of the previous App Open impression.
  static Future<bool> maybeShowAppOpenAd({
    required bool isPro,
    bool isNavigating = false,
    DateTime? nowOverride,
    String? adUnitIdOverride,
    TargetPlatform? platformOverride,
  }) async {
    if (isPro ||
        isNavigating ||
        _isFreeRemovalSheetOpen ||
        _isShowingFullScreenAd) {
      return false;
    }

    final DateTime now = nowOverride ?? DateTime.now();
    if (_lastAppOpenShownAt != null &&
        now.difference(_lastAppOpenShownAt!) < minAppOpenInterval) {
      return false;
    }

    final String unitId = (adUnitIdOverride ?? AppEnv.admobAppOpenUnitId).trim();
    final AdRequest request = buildAdRequest(platformOverride: platformOverride);

    if (debugAppOpenShowOverride != null) {
      if (unitId.isEmpty) return false;
      final bool shown = await debugAppOpenShowOverride!(
        adUnitId: unitId,
        request: request,
      );
      if (shown) {
        _lastAppOpenShownAt = now;
      }
      return shown;
    }

    if (!isAppOpenSupported) return false;

    final AppOpenAd? ad = _cachedAppOpenAd;
    final DateTime? loadedAt = _appOpenLoadedAt;
    if (ad == null ||
        loadedAt == null ||
        now.difference(loadedAt) >= maxAppOpenCacheAge) {
      if (ad != null) {
        unawaited(ad.dispose());
        _cachedAppOpenAd = null;
        _appOpenLoadedAt = null;
      }
      unawaited(preloadAppOpenAd(isPro: false));
      return false;
    }

    _cachedAppOpenAd = null;
    _appOpenLoadedAt = null;
    _isShowingFullScreenAd = true;
    _lastAppOpenShownAt = now;

    ad.fullScreenContentCallback = FullScreenContentCallback<AppOpenAd>(
      onAdDismissedFullScreenContent: (AppOpenAd dismissed) {
        _isShowingFullScreenAd = false;
        unawaited(dismissed.dispose());
        unawaited(preloadAppOpenAd(isPro: false));
      },
      onAdFailedToShowFullScreenContent: (AppOpenAd failed, AdError error) {
        _isShowingFullScreenAd = false;
        unawaited(failed.dispose());
        unawaited(preloadAppOpenAd(isPro: false));
      },
    );

    try {
      await ad.show();
      return true;
    } catch (_) {
      _isShowingFullScreenAd = false;
      unawaited(ad.dispose());
      return false;
    }
  }

  /// Preloads a Transition Interstitial ad in the background for Free-tier users.
  static Future<void> preloadInterstitialAd({bool isPro = false}) async {
    if (isPro ||
        !isInterstitialSupported ||
        _isLoadingInterstitial ||
        _cachedInterstitialAd != null) {
      return;
    }

    final bool ready = await initialize();
    if (!ready) return;

    _isLoadingInterstitial = true;
    try {
      await InterstitialAd.load(
        adUnitId: AppEnv.admobInterstitialUnitId,
        request: buildAdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (InterstitialAd ad) {
            _isLoadingInterstitial = false;
            _cachedInterstitialAd = ad;
          },
          onAdFailedToLoad: (LoadAdError error) {
            _isLoadingInterstitial = false;
            _cachedInterstitialAd = null;
          },
        ),
      );
    } catch (_) {
      _isLoadingInterstitial = false;
    }
  }

  /// Displays a frequency-capped Transition Interstitial on non-HUD, non-Paywall
  /// navigation transitions for Free-tier users (max 1 per 3 minutes).
  static Future<bool> maybeShowTransitionInterstitial({
    required bool isPro,
    bool isNavigating = false,
    bool isPaywallRoute = false,
    DateTime? nowOverride,
    String? adUnitIdOverride,
    TargetPlatform? platformOverride,
  }) async {
    if (isPro ||
        isNavigating ||
        isPaywallRoute ||
        _isFreeRemovalSheetOpen ||
        _isShowingFullScreenAd) {
      return false;
    }

    _transitionCount += 1;
    if (_transitionCount < minTransitionsBeforeInterstitial) {
      unawaited(preloadInterstitialAd(isPro: false));
      return false;
    }

    final DateTime now = nowOverride ?? DateTime.now();
    if (_lastInterstitialShownAt != null &&
        now.difference(_lastInterstitialShownAt!) < minInterstitialInterval) {
      return false;
    }

    final String unitId =
        (adUnitIdOverride ?? AppEnv.admobInterstitialUnitId).trim();
    final AdRequest request = buildAdRequest(platformOverride: platformOverride);

    if (debugInterstitialShowOverride != null) {
      if (unitId.isEmpty) return false;
      final bool shown = await debugInterstitialShowOverride!(
        adUnitId: unitId,
        request: request,
      );
      if (shown) {
        _lastInterstitialShownAt = now;
      }
      return shown;
    }

    if (!isInterstitialSupported) return false;

    final InterstitialAd? ad = _cachedInterstitialAd;
    if (ad == null) {
      unawaited(preloadInterstitialAd(isPro: false));
      return false;
    }

    _cachedInterstitialAd = null;
    _isShowingFullScreenAd = true;
    _lastInterstitialShownAt = now;

    ad.fullScreenContentCallback = FullScreenContentCallback<InterstitialAd>(
      onAdDismissedFullScreenContent: (InterstitialAd dismissed) {
        _isShowingFullScreenAd = false;
        unawaited(dismissed.dispose());
        unawaited(preloadInterstitialAd(isPro: false));
      },
      onAdFailedToShowFullScreenContent:
          (InterstitialAd failed, AdError error) {
        _isShowingFullScreenAd = false;
        unawaited(failed.dispose());
        unawaited(preloadInterstitialAd(isPro: false));
      },
    );

    try {
      await ad.show();
      return true;
    } catch (_) {
      _isShowingFullScreenAd = false;
      unawaited(ad.dispose());
      return false;
    }
  }

  /// Loads and presents a rewarded video ad to unlock a single-session 3D
  /// Flyover peek.
  ///
  /// - Respects iOS ATT-safe `nonPersonalizedAds: true` via [buildAdRequest].
  /// - Auto-skips native SDK calls in mock mode (granting the preview reward
  ///   cleanly) and on Web or when no rewarded unit ID is configured (calling
  ///   [onUnavailable]).
  static Future<void> showRewarded3dUnlock({
    required VoidCallback onRewardEarned,
    VoidCallback? onUnavailable,
    bool? useMockDataOverride,
    bool? isWebOverride,
    String? adUnitIdOverride,
    TargetPlatform? platformOverride,
  }) async {
    final bool isWeb = isWebOverride ?? kIsWeb;
    final bool useMock = useMockDataOverride ?? AppEnv.useMockData;
    final String unitId = (adUnitIdOverride ?? AppEnv.admobRewardedUnitId).trim();
    final AdRequest request = buildAdRequest(platformOverride: platformOverride);

    if (debugRewardedLoaderOverride != null) {
      await debugRewardedLoaderOverride!(
        adUnitId: unitId,
        request: request,
        onRewardEarned: onRewardEarned,
        onUnavailable: onUnavailable,
      );
      return;
    }

    // Auto-skip native SDK in mock preview so developers/testers can preview
    // the rewarded unlock flow without touching native platform channels.
    if (useMock && !isWeb) {
      onRewardEarned();
      return;
    }

    // Auto-skip on Web, unsupported desktop platforms, or empty unit ID.
    final TargetPlatform platform = platformOverride ?? defaultTargetPlatform;
    final bool isMobile = platform == TargetPlatform.android ||
        platform == TargetPlatform.iOS;
    if (isWeb || !isMobile || unitId.isEmpty) {
      onUnavailable?.call();
      return;
    }

    final bool ready = await initialize();
    if (!ready) {
      onUnavailable?.call();
      return;
    }

    final Completer<void> completer = Completer<void>();
    try {
      await RewardedAd.load(
        adUnitId: unitId,
        request: request,
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (RewardedAd ad) {
            bool rewardEarned = false;
            ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
              onAdDismissedFullScreenContent: (RewardedAd dismissedAd) {
                unawaited(dismissedAd.dispose());
                if (rewardEarned) {
                  onRewardEarned();
                }
                if (!completer.isCompleted) completer.complete();
              },
              onAdFailedToShowFullScreenContent:
                  (RewardedAd failedAd, AdError error) {
                unawaited(failedAd.dispose());
                onUnavailable?.call();
                if (!completer.isCompleted) completer.complete();
              },
            );

            unawaited(
              ad
                  .show(
                    onUserEarnedReward:
                        (AdWithoutView adView, RewardItem reward) {
                      rewardEarned = true;
                    },
                  )
                  .catchError((Object _) {
                unawaited(ad.dispose());
                onUnavailable?.call();
                if (!completer.isCompleted) completer.complete();
              }),
            );
          },
          onAdFailedToLoad: (LoadAdError error) {
            onUnavailable?.call();
            if (!completer.isCompleted) completer.complete();
          },
        ),
      );
      await completer.future;
    } catch (_) {
      onUnavailable?.call();
      if (!completer.isCompleted) completer.complete();
    }
  }
}

/// Non-intrusive banner widget for Free-tier users.
///
/// Hides completely when `isPro == true` (and never requests an ad for Pro
/// users). On native Android/iOS with live AdMob config it renders a real
/// `google_mobile_ads` [BannerAd]; otherwise (Web, emulator/mock data, tests,
/// load failures, no fill) it renders a sleek non-blocking sponsor card with
/// an ad-free Pro upgrade CTA.
class FreeTierAdBanner extends ConsumerStatefulWidget {
  final VoidCallback? onUpgradePressed;

  const FreeTierAdBanner({
    super.key,
    this.onUpgradePressed,
  });

  @override
  ConsumerState<FreeTierAdBanner> createState() => _FreeTierAdBannerState();
}

class _FreeTierAdBannerState extends ConsumerState<FreeTierAdBanner> {
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;
  bool _loadRequested = false;

  @override
  void initState() {
    super.initState();
    if (AdService.isSupported) {
      ref.listenManual<AsyncValue<EntitlementState>>(
        monetizationControllerProvider,
        (_, AsyncValue<EntitlementState> next) => _syncWithEntitlement(next),
        fireImmediately: true,
      );
    }
  }

  void _syncWithEntitlement(AsyncValue<EntitlementState> state) {
    final EntitlementState? entitlement = state.valueOrNull;
    if (entitlement == null) return; // Wait until entitlement is known.
    if (entitlement.isPro) {
      _disposeBanner();
      return;
    }
    unawaited(_loadNativeAd());
  }

  Future<void> _loadNativeAd() async {
    if (_loadRequested) return;
    _loadRequested = true;

    final bool ready = await AdService.initialize();
    if (!ready || !mounted) return;

    // Re-check entitlement after the async SDK start: Pro users never see ads.
    final bool isPro =
        ref.read(monetizationControllerProvider).valueOrNull?.isPro ?? false;
    if (isPro) {
      _loadRequested = false;
      return;
    }

    try {
      final BannerAd banner = BannerAd(
        adUnitId: AppEnv.admobBannerUnitId,
        size: AdSize.banner,
        request: AdService.buildAdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (Ad ad) {
            if (!mounted || !identical(ad, _bannerAd)) {
              unawaited(ad.dispose());
              return;
            }
            setState(() => _isAdLoaded = true);
          },
          onAdFailedToLoad: (Ad ad, LoadAdError error) {
            unawaited(ad.dispose());
            if (identical(ad, _bannerAd)) {
              _bannerAd = null;
              if (mounted) setState(() => _isAdLoaded = false);
            }
          },
        ),
      );
      _bannerAd = banner;
      await banner.load();
    } catch (_) {
      _disposeBanner();
    }
  }

  void _disposeBanner() {
    final BannerAd? banner = _bannerAd;
    _bannerAd = null;
    _loadRequested = false;
    if (banner != null) unawaited(banner.dispose());
    if (_isAdLoaded) {
      _isAdLoaded = false;
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    final BannerAd? banner = _bannerAd;
    _bannerAd = null;
    if (banner != null) unawaited(banner.dispose());
    super.dispose();
  }

  void _openPaywall() {
    if (widget.onUpgradePressed != null) {
      widget.onUpgradePressed!();
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => const PaywallScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<EntitlementState> stateAsync =
        ref.watch(monetizationControllerProvider);

    final bool isPro = stateAsync.valueOrNull?.isPro ?? false;
    if (isPro) {
      return const SizedBox.shrink();
    }

    final BannerAd? banner = _bannerAd;
    if (_isAdLoaded && banner != null) {
      return Container(
        key: const Key('free_tier_native_ad_banner'),
        width: double.infinity,
        height: banner.size.height.toDouble(),
        alignment: Alignment.center,
        child: SizedBox(
          width: banner.size.width.toDouble(),
          height: banner.size.height.toDouble(),
          child: AdWidget(ad: banner),
        ),
      );
    }

    // Sleek non-blocking mock sponsor bar for Free-tier users
    return Container(
      key: const Key('free_tier_ad_banner'),
      height: 48,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Row(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppTheme.surfaceElevated,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: const Text(
              'SPONSOR',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: AppTheme.textSecondary,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Free Tier • Support indie artists or upgrade to Pro',
              style: TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            key: const Key('ad_banner_upgrade_button'),
            onTap: _openPaywall,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppTheme.accentCyan.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppTheme.accentCyan.withValues(alpha: 0.5)),
              ),
              child: const Text(
                'GO PRO',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.accentCyan,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
