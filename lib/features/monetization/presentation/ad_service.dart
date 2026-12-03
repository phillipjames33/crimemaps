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

/// Helper service for initializing the Google Mobile Ads SDK safely.
///
/// The SDK is only ever started on native Android/iOS builds with live data
/// (`USE_MOCK_DATA=false`) and a configured banner unit id. On Web, desktop,
/// mock/emulator runs and Flutter unit tests this is a no-op, so no native
/// platform channel is ever touched.
class AdService {
  const AdService._();

  static Future<bool>? _initFuture;
  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  /// Whether live AdMob banners may be requested on this platform/build.
  static bool get isSupported {
    if (kIsWeb || AppEnv.useMockData) return false;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return false;
    }
    return AppEnv.hasAdmobBannerUnitId;
  }

  /// Starts the SDK exactly once. Safe to call repeatedly (and unawaited);
  /// concurrent callers share the same in-flight future. Never throws.
  static Future<bool> initialize() {
    return _initFuture ??= _initializeOnce();
  }

  static Future<bool> _initializeOnce() async {
    if (!isSupported) return false;
    try {
      await MobileAds.instance.initialize();
      _initialized = true;
    } catch (_) {
      _initialized = false;
    }
    return _initialized;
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
        request: const AdRequest(),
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
