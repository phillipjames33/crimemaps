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

  static bool get isInitialized => _initialized;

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

  /// Clears test overrides and session unlocks between unit tests.
  @visibleForTesting
  static void resetForTest() {
    _session3dUnlockedIds.clear();
    debugRewardedPreviewOverride = null;
    debugRewardedLoaderOverride = null;
  }

  /// Starts the SDK exactly once. Safe to call repeatedly (and unawaited);
  /// concurrent callers share the same in-flight future. Never throws.
  static Future<bool> initialize() {
    return _initFuture ??= _initializeOnce();
  }

  static Future<bool> _initializeOnce() async {
    if (!isSupported && !isRewardedSupported) return false;
    try {
      await MobileAds.instance.initialize();
      _initialized = true;
    } catch (_) {
      _initialized = false;
    }
    return _initialized;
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
