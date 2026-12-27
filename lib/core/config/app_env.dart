import 'package:flutter/foundation.dart';

/// Runtime environment configuration supplied via `--dart-define` or
/// `--dart-define-from-file=.env`. Zero secrets are ever hardcoded.
class AppEnv {
  const AppEnv._();

  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
  );

  static const String googleMapsMapId = String.fromEnvironment(
    'GOOGLE_MAPS_MAP_ID',
  );

  static const String spotCrimeApiKey = String.fromEnvironment(
    'SPOTCRIME_API_KEY',
  );

  static const String bookingApiKey = String.fromEnvironment(
    'BOOKING_API_KEY',
  );

  static const String revenueCatIosKey = String.fromEnvironment(
    'REVENUECAT_IOS_KEY',
  );

  static const String revenueCatAndroidKey = String.fromEnvironment(
    'REVENUECAT_ANDROID_KEY',
  );

  /// Shared/legacy AdMob banner unit id used when no platform-specific id is
  /// supplied.
  static const String admobBannerUnitIdFallback = String.fromEnvironment(
    'ADMOB_BANNER_UNIT_ID',
  );

  static const String admobAndroidBannerUnitId = String.fromEnvironment(
    'ADMOB_ANDROID_BANNER_UNIT_ID',
  );

  static const String admobIosBannerUnitId = String.fromEnvironment(
    'ADMOB_IOS_BANNER_UNIT_ID',
  );

  /// Resolves the AdMob banner unit id for the current platform, preferring
  /// `ADMOB_ANDROID_BANNER_UNIT_ID` / `ADMOB_IOS_BANNER_UNIT_ID` and falling
  /// back to `ADMOB_BANNER_UNIT_ID`. Returns an empty string on Web, desktop,
  /// or when no usable id is configured.
  static String get admobBannerUnitId {
    if (kIsWeb) return '';
    final String platformId;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        platformId = admobAndroidBannerUnitId;
      case TargetPlatform.iOS:
        platformId = admobIosBannerUnitId;
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return '';
    }
    final String resolved =
        _isUsableId(platformId) ? platformId : admobBannerUnitIdFallback;
    return _isUsableId(resolved) ? resolved : '';
  }

  static bool get hasAdmobBannerUnitId => admobBannerUnitId.isNotEmpty;

  static const String admobAndroidRewardedUnitId = String.fromEnvironment(
    'ADMOB_ANDROID_REWARDED_UNIT_ID',
  );

  static const String admobIosRewardedUnitId = String.fromEnvironment(
    'ADMOB_IOS_REWARDED_UNIT_ID',
  );

  /// Optional mock-mode preview toggle (`--dart-define=ENABLE_REWARDED_PREVIEW=true`)
  /// to preview the Rewarded 3D Peek choice sheet without live AdMob unit IDs.
  static const bool enableRewardedPreview = bool.fromEnvironment(
    'ENABLE_REWARDED_PREVIEW',
  );

  /// Resolves the AdMob rewarded video unit id for the current mobile platform.
  /// Returns an empty string on Web, desktop, or when no usable id is supplied.
  static String get admobRewardedUnitId {
    if (kIsWeb) return '';
    final String platformId;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        platformId = admobAndroidRewardedUnitId;
      case TargetPlatform.iOS:
        platformId = admobIosRewardedUnitId;
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return '';
    }
    return _isUsableId(platformId) ? platformId : '';
  }

  static bool get hasRewardedAdUnit => admobRewardedUnitId.isNotEmpty;

  static const String admobAndroidInterstitialUnitId = String.fromEnvironment(
    'ADMOB_ANDROID_INTERSTITIAL_UNIT_ID',
  );

  static const String admobIosInterstitialUnitId = String.fromEnvironment(
    'ADMOB_IOS_INTERSTITIAL_UNIT_ID',
  );

  /// Resolves the AdMob interstitial ad unit id for the current mobile platform.
  static String get admobInterstitialUnitId {
    if (kIsWeb) return '';
    final String platformId;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        platformId = admobAndroidInterstitialUnitId;
      case TargetPlatform.iOS:
        platformId = admobIosInterstitialUnitId;
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return '';
    }
    return _isUsableId(platformId) ? platformId : '';
  }

  static bool get hasInterstitialAdUnit => admobInterstitialUnitId.isNotEmpty;

  static const String admobAndroidAppOpenUnitId = String.fromEnvironment(
    'ADMOB_ANDROID_APP_OPEN_UNIT_ID',
  );

  static const String admobIosAppOpenUnitId = String.fromEnvironment(
    'ADMOB_IOS_APP_OPEN_UNIT_ID',
  );

  /// Resolves the AdMob App Open ad unit id for the current mobile platform.
  static String get admobAppOpenUnitId {
    if (kIsWeb) return '';
    final String platformId;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        platformId = admobAndroidAppOpenUnitId;
      case TargetPlatform.iOS:
        platformId = admobIosAppOpenUnitId;
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return '';
    }
    return _isUsableId(platformId) ? platformId : '';
  }

  static bool get hasAppOpenAdUnit => admobAppOpenUnitId.isNotEmpty;

  static const String admobAndroidNativeUnitId = String.fromEnvironment(
    'ADMOB_ANDROID_NATIVE_UNIT_ID',
  );

  static const String admobIosNativeUnitId = String.fromEnvironment(
    'ADMOB_IOS_NATIVE_UNIT_ID',
  );

  /// Resolves the AdMob Native Advanced ad unit id for the current mobile platform.
  static String get admobNativeUnitId {
    if (kIsWeb) return '';
    final String platformId;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        platformId = admobAndroidNativeUnitId;
      case TargetPlatform.iOS:
        platformId = admobIosNativeUnitId;
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return '';
    }
    return _isUsableId(platformId) ? platformId : '';
  }

  static bool get hasNativeAdUnit => admobNativeUnitId.isNotEmpty;

  static bool _isUsableId(String value) =>
      value.isNotEmpty && !value.startsWith('your_');

  static const String firebaseApiKey = String.fromEnvironment(
    'FIREBASE_API_KEY',
  );

  static const String firebaseAppId = String.fromEnvironment(
    'FIREBASE_APP_ID',
  );

  static const String firebaseMessagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );

  static const String firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: 'crimemaps-515702',
  );

  static const String firebaseStorageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
  );

  static const String firebaseAuthDomain = String.fromEnvironment(
    'FIREBASE_AUTH_DOMAIN',
  );

  static const String recaptchaV3SiteKey = String.fromEnvironment(
    'RECAPTCHA_V3_SITE_KEY',
  );

  static bool get hasRecaptchaV3SiteKey =>
      recaptchaV3SiteKey.isNotEmpty &&
      !recaptchaV3SiteKey.startsWith('your_');

  static bool get hasFirebaseWebOptions =>
      firebaseApiKey.isNotEmpty &&
      !firebaseApiKey.startsWith('your_') &&
      firebaseAppId.isNotEmpty &&
      firebaseMessagingSenderId.isNotEmpty &&
      firebaseProjectId.isNotEmpty;

  /// Defaults to true so the app runs out-of-the-box with realistic seeded data
  /// on emulators/simulators without requiring live API keys.
  static const bool useMockData = bool.fromEnvironment(
    'USE_MOCK_DATA',
    defaultValue: true,
  );

  static const bool useFirebaseEmulators = bool.fromEnvironment(
    'USE_FIREBASE_EMULATORS',
  );

  static const String firebaseEmulatorHost = String.fromEnvironment(
    'FIREBASE_EMULATOR_HOST',
    defaultValue: 'localhost',
  );

  static bool get hasGoogleMapsKey =>
      googleMapsApiKey.isNotEmpty &&
      !googleMapsApiKey.startsWith('your_');

  static bool get hasRevenueCatIosKey =>
      revenueCatIosKey.isNotEmpty &&
      !revenueCatIosKey.startsWith('your_');

  static bool get hasRevenueCatAndroidKey =>
      revenueCatAndroidKey.isNotEmpty &&
      !revenueCatAndroidKey.startsWith('your_');

  /// Constructs a Google Street View Static API URL when a key is supplied.
  static String? buildStreetViewUrl({
    required double latitude,
    required double longitude,
    int width = 640,
    int height = 320,
  }) {
    if (!hasGoogleMapsKey) return null;
    return 'https://maps.googleapis.com/maps/api/streetview'
        '?size=${width}x$height'
        '&location=$latitude,$longitude'
        '&fov=85&pitch=5'
        '&key=$googleMapsApiKey';
  }

  /// Canonical production web origins for HipHop Maps and 411 AppStore.
  static const String hipHopMapsOrigin = 'https://hiphopmaps.com';
  static const String appStore411Origin = 'https://411appstore.com';

  static const String _mugshotPhotoProxyUrlOverride = String.fromEnvironment(
    'MUGSHOT_PROXY_URL',
  );

  /// Base URL for the CORS-safe `mugshotPhotoProxy` Cloud Function on native
  /// mobile and local dev harnesses.
  ///
  /// Defaults to the Firebase Hosting CDN (`crimemaps-515702.web.app`), which
  /// serves the exact same Cloud Function rewrite as `hiphopmaps.com`, ensuring
  /// zero-downtime native portrait & mugshot loading while custom domain DNS
  /// propagates. Overridable via `--dart-define=MUGSHOT_PROXY_URL`.
  static String get mugshotPhotoProxyUrl {
    final override = _mugshotPhotoProxyUrlOverride.trim();
    if (override.isNotEmpty && !override.startsWith('your_')) {
      return override.endsWith('/')
          ? override.substring(0, override.length - 1)
          : override;
    }
    return 'https://$firebaseProjectId.web.app/api/mugshot-proxy';
  }

  static bool _isLocalOrTestHost(Uri uri) {
    final scheme = uri.scheme.toLowerCase();
    if (scheme != 'http' && scheme != 'https') return true;
    final host = uri.host.toLowerCase();
    return host.isEmpty ||
        host == 'localhost' ||
        host == '127.0.0.1' ||
        host == '0.0.0.0' ||
        host == '::1';
  }

  /// Returns true when [rawUrl] already points to our own Firebase Hosting /
  /// custom-domain / Cloud Functions `mugshotPhotoProxy` endpoint.
  static bool isMugshotProxyUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return false;
    final path = uri.path.toLowerCase();
    final isProxyPath =
        path == '/api/mugshot-proxy' ||
        path.startsWith('/api/mugshot-proxy/');
    if (!uri.hasScheme && trimmed.startsWith('/') && isProxyPath) {
      return true;
    }
    if (uri.scheme.toLowerCase() != 'https') return false;
    final host = uri.host.toLowerCase();
    final configuredHost =
        Uri.tryParse(mugshotPhotoProxyUrl)?.host.toLowerCase() ?? '';
    final isHostingProxy =
        (host == '$firebaseProjectId.web.app' ||
            host == '$firebaseProjectId.firebaseapp.com' ||
            host == 'hiphopmaps.com' ||
            host == 'www.hiphopmaps.com' ||
            host == '411appstore.com' ||
            host == 'www.411appstore.com' ||
            host == 'appstore-411.web.app' ||
            host == 'appstore-411.firebaseapp.com' ||
            (configuredHost.isNotEmpty && host == configuredHost)) &&
        isProxyPath;
    final isFunctionsProxy =
        host.endsWith('.cloudfunctions.net') &&
        path.contains('mugshotphotoproxy');
    return isHostingProxy || isFunctionsProxy;
  }

  /// Extracts the underlying HTTPS image URL from an already-proxied
  /// `/api/mugshot-proxy?url=...` link, if present.
  static String? unwrapMugshotProxyUrl(String rawUrl) {
    if (!isMugshotProxyUrl(rawUrl)) return null;
    final uri = Uri.tryParse(rawUrl.trim());
    final inner = uri?.queryParameters['url']?.trim();
    if (inner == null || inner.isEmpty) return null;
    final innerUri = Uri.tryParse(inner);
    if (innerUri == null || innerUri.scheme.toLowerCase() != 'https') {
      return null;
    }
    return inner;
  }

  /// Returns true when [rawUrl] is an allowlisted official `.gov`, INTERPOL,
  /// or county sheriff HTTPS image URL that can be served through our
  /// CORS-safe `mugshotPhotoProxy` Cloud Function.
  static bool isProxyableMugshotUrl(String rawUrl) {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || uri.scheme.toLowerCase() != 'https') return false;
    if (isMugshotProxyUrl(rawUrl)) return false;
    final host = uri.host.toLowerCase();
    return host.endsWith('.gov') ||
        host == 'ws-public.interpol.int' ||
        host == 'www.interpol.int' ||
        host == 'jailbase.com' ||
        host.endsWith('.jailbase.com') ||
        host == 'www.sheriffleefl.org' ||
        host == 'sheriffleefl.org' ||
        host == 'www.ccsheriff.net' ||
        host == 'ccsheriff.net' ||
        // CrimeStoppers Memphis & Shelby County active warrants mugshots
        // (mirrors functions/src/handlers/mugshotPhotoProxy.ts).
        host == 'www.memphismostwanted.org' ||
        host == 'memphismostwanted.org' ||
        // Hip-Hop Maps artist / memorial portrait hosts (mirrors the
        // functions/src/handlers/mugshotPhotoProxy.ts SSRF allowlist).
        host == 'upload.wikimedia.org' ||
        host == 'commons.wikimedia.org' ||
        host == 'thumb.wikimedia.org' ||
        host == 'mzstatic.com' ||
        host.endsWith('.mzstatic.com') ||
        (host.startsWith('jailbase') && host.endsWith('.s3.amazonaws.com'));
  }

  /// Wraps an allowlisted mugshot URL with our CORS-safe Firebase Hosting
  /// rewrite (`/api/mugshot-proxy`), preventing Web CORS and upstream CDN 403s.
  /// Returns [rawUrl] unchanged if it already points to our proxy.
  static String buildMugshotProxyUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (isMugshotProxyUrl(trimmed)) return trimmed;
    if (!isProxyableMugshotUrl(trimmed)) return trimmed;
    final encoded = Uri.encodeQueryComponent(trimmed);
    return '$mugshotPhotoProxyUrl?url=$encoded';
  }

  /// Resolves the best image URL for rendering a public mugshot photo:
  /// on Web (or when [forceProxy] is true), routes non-CORS official/sheriff
  /// URLs through our CORS-safe proxy without double-wrapping existing proxy
  /// URLs. On hosted Web origins (e.g. `hiphopmaps.com` or
  /// `crimemaps-515702.web.app`), resolves relative `/api/mugshot-proxy?url=...`
  /// so requests stay same-origin across both domains.
  static String resolveMugshotImageUrl(
    String rawUrl, {
    bool forceProxy = false,
    @visibleForTesting bool? isWebOverride,
    @visibleForTesting Uri? baseUriOverride,
  }) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return trimmed;
    if (isMugshotProxyUrl(trimmed)) return trimmed;
    final runningOnWeb = isWebOverride ?? kIsWeb;
    if ((runningOnWeb || forceProxy) && isProxyableMugshotUrl(trimmed)) {
      if (runningOnWeb) {
        final effectiveBase = baseUriOverride ?? Uri.base;
        if (!_isLocalOrTestHost(effectiveBase)) {
          final encoded = Uri.encodeQueryComponent(trimmed);
          return '/api/mugshot-proxy?url=$encoded';
        }
      }
      return buildMugshotProxyUrl(trimmed);
    }
    return trimmed;
  }
}
