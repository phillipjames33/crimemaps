# HipHop Maps (Crime Maps) — Resume Here (Step 3: Google Play Closed Testing & Production Launch Status)

> **Domain Update (Dec 27, 2026):** Production custom domains are now **`https://hiphopmaps.com`** (**HipHop Maps** — `/`, `/app/`, `/creators`, `/privacy.html`, `/terms.html`, `/removal.html`, `/app-ads.txt`) and **`https://411appstore.com`** (**411 AppStore** — universal messenger app distribution platform); Firebase fallback origins `https://crimemaps-515702.web.app` and `https://appstore-411.web.app` remain active.

> **Current Status (Updated 2026-12-07):** **Submission #2 (`Closed testing - Alpha`) is APPROVED & PUBLISHED** (`Policy status: No issues found`, `0` policy tasks). **`1.0.0 (2)` (`versionCode 2`)** is live on Closed Testing - Alpha across 178 countries/regions, **16 tester emails** are configured, **Data safety** (Phone number) and **Main store listing** (23 official data sources + Indie Stream/Podcast) are updated, and **Submission #4 (`Dec 7, 2026, 8:13 PM`)** is **`Changes in review`** with zero errors.

- **Google Play Account:** `phillip@crimemapsai.com` (Personal Account `CrimeMaps`, Account ID `6782521364678333368`)
- **Play Console App:** **Crime Maps** (`com.crimemaps.crime_maps`, **App ID `4972632198261277290`**)
- **Internal Testing Opt-In Link:** `https://play.google.com/apps/internaltest/4699352920812930320`
- **Closed Testing - Alpha Opt-In Link:** `https://play.google.com/apps/testing/com.crimemaps.crime_maps`
- **Main Store Listing Console URL:** `https://play.google.com/console/u/0/developers/6782521364678333368/app/4972632198261277290/main-store-listing`

---

## 1. Completed Google Play Console & Store Launch Milestones

- [x] **App Setup & Policy Compliance (`12 of 12` Complete, `0` Policy Tasks):**
  - App created (`Crime Maps` / display brand `HipHop Maps`, Free, English US, Play App Signing & Automatic protection enabled), Store Settings (`Maps & Navigation`, `phillip@crimemapsai.com`, `https://hiphopmaps.com/` — fallback `https://crimemaps-515702.web.app/`), and all 11 App Content declarations completed (Privacy Policy `https://hiphopmaps.com/privacy.html`, App Access, Ads, IARC `Teen`, Target Audience `18+`, Government/Financial/Health = No, Advertising ID, App-level Trader Status, Data Safety with Account/Data Deletion URL `https://hiphopmaps.com/removal.html`).
  - **Submission #2 APPROVED & PUBLISHED (Dec 6, 2026):** Misleading Claims policy issue (`4987447973157656400`) fully resolved; Play Console **Policy status** shows **`No issues found`** (`0` policy tasks).
- [x] **Closed Testing - Alpha Active Release (`1.0.0 (2)` — Live Dec 7, 2026, 11:19 AM):**
  - Signed **`1.0.0 (2)`** (`versionCode 2`, `54.4 MB`, zero test AdMob IDs, `jarsigner -verify` passed) uploaded and released to selected testers across **178 countries/regions**.
  - **Tester Lists Configured (`16` total emails):** `Crime Maps Internal Testers` (`1` user) + `Phils App Test Group` (`15` users). Dashboard currently shows **`0 / 12` opted in** (the 14-day countdown starts once 12+ testers opt in).
- [x] **Data Safety Updated (Dec 7, 2026):**
  - Added **Phone number** under *Personal info*: **Collected only**, **NOT shared**, **Not ephemeral**, **Optional** (required only for creators publishing audio/podcasts in Indie Stream/Podcast), Purposes: **Account management** + **Fraud prevention, security, and compliance**. Stored privately on `users/{uid}` — never exposed on public `tracks/` documents.
- [x] **Main Store Listing Updated (Dec 7, 2026):**
  - **Short description** updated (`73/80` chars) and **Full description** updated (`3,929/4,000` chars) with prominent top Non-Government Entity Disclaimer, Indie Stream/Podcast copy, and all **23 official public data source URLs** mirrored 1-to-1 with the app (`☰` drawer -> *Data Sources & Disclaimer*) and `https://hiphopmaps.com/` (fallback `https://crimemaps-515702.web.app/`).
  - Existing 5 phone screenshots remain live and intact (Play Console blocks automated browser file uploads; see Optional Step below to manually drag-and-drop the 5 refreshed Map-First PNGs).
- [x] **Submission #4 Sent for Review (`Dec 7, 2026, 8:13 PM` -> `Changes in review`):**
  - All 4 ready changes (`Phils App Test Group`, Short description, Full description, Data safety) submitted cleanly with **zero errors**.
- [x] **Google Payments Merchant Profile, All 5 SKUs & RevenueCat Billing End-to-End LIVE:**
  - Subscriptions: `pro_monthly` (`monthly-base`, `$6.99/mo`, **Active**) & `pro_annual` (`annual-base`, `$49.99/yr`, **Active**).
  - One-time products: `boost_24h_zip` (`$4.99`), `boost_7d_city` (`$19.99`), `boost_30d_metro` (`$49.99`) — all **Active** across countries/regions.
  - **RevenueCat `Crime Maps Android` (`app4470811710`):** **`3/3 Valid credentials`** + live Play Console -> Pub/Sub (`projects/plasma-system-516601-n8/topics/Play-Store-Notifications`) -> RevenueCat **Test notification received (`HTTP 200`)**.
- [x] **Live Production Backend, AdMob, Hosting & QA Health Verified (Dec 7, 2026 — `1.0.0+3` Built):**
  - **Production HTTP Health (`https://hiphopmaps.com` / fallback `https://crimemaps-515702.web.app`):** `/` (`HTTP 200`, `18,159` B), `/app/` (`HTTP 200`, `1,863` B), `/app-ads.txt` (`HTTP 200`, `59` B), and `/api/mugshot-proxy` (`10/10` multi-city `HTTP 200`, `Access-Control-Allow-Origin: *`; bare request `HTTP 400` SSRF guard).
  - **Live Firestore (`crimemaps-515702`):** **11,588+ live incidents**, **785 live official mugshots across ALL 35/35 U.S. preset cities (`0` empty cities; `71` live OKC mugshots)**, **24 Official Public Data Sources** (adding Texas DPS Most Wanted + Lee County FL live JPEG mugshots), **69 Coast-to-Coast Hip-Hop Memorials** across **30 U.S. cities** (41 bundled commercial-safe free-licensed photos), and **3,280+ live OSM civic cameras**.
  - **Signed `1.0.0 (3)` Ready (`pubspec.yaml` `1.0.0+3`):** Built & verified `build/app/outputs/bundle/release/app-release.aab` (`55.31 MB`, `jarsigner -verify` passed) + `app-release.apk` (`65.09 MB`) with non-poisoning mugshot pin retry, proxy-first fetching, bold `58×68` photo pins, tappable `76×92` zoom booking portraits, and all 69 Hip-Hop Memorials.
  - **QA Gate (Flutter 3.38.5 / Dart 3.10.4):** `flutter analyze --no-pub --fatal-infos` (**0 issues**), `flutter test --no-pub` (**80/80 passed**), `functions` build & Jest (**5/5 suites, 48/48 passed**).

---

## 2. Google Play Non-Blocking Advisories Audit ("For your next release")

Audited on Dec 7, 2026 with **0 files changed** (preserving 100% parity with the live signed `1.0.0 (2)` AAB):

1. **`com.google.android.gms:play-services-safetynet:18.0.0` (Keep as-is for `1.0.0`):**
   - Pulled transitively by `:firebase_app_check` (`0.3.2+10`) -> `com.google.firebase:firebase-appcheck-safetynet:16.1.2` -> `play-services-safetynet:18.0.0`.
   - `FlutterFirebaseAppCheckPlugin.java` imports and invokes `SafetyNetAppCheckProviderFactory.getInstance()`, so force-excluding it in Gradle risks `NoClassDefFoundError`.
   - **Safe at runtime:** `lib/core/services/firebase_bootstrap.dart` uses `AndroidProvider.playIntegrity` in release builds (SafetyNet is never called). Clean removal is deferred to a future FlutterFire v4 major upgrade (`firebase_core: ^4.x` + `firebase_app_check: ^0.4.x`).
2. **Android 15 Edge-to-Edge (No native edits needed for `1.0.0`):**
   - `compileSdk = 36`, `targetSdk = 36`, `minSdk = 24`. `values/styles.xml` and `values-night/styles.xml` contain **zero** deprecated `statusBarColor`, `navigationBarColor`, `navigationBarDividerColor`, `windowOptOutEdgeToEdgeEnforcement`, or cutout XML attributes.
   - Merged release `AndroidManifest.xml` has **zero** `screenOrientation` locks or `resizeableActivity="false"` restrictions, and Dart has **zero** deprecated `SystemChrome` bar-color calls (`SafeArea` used across map HUD, drawer, and detail sheets).
   - Advisory originates from Flutter 3.38.5's Android embedding (`io.flutter:flutter_embedding_release`) guarded API `< 35` backward-compatibility calls; launcher `com.ryanheise.audioservice.AudioServiceActivity` was intentionally left unchanged so installed tester shortcuts and `audio_service` engine lifecycle remain intact.

---

## 3. Remaining Owner Actions Before Public Production Rollout

1. **Upload Fresh `1.0.0 (3)` to Closed Testing - Alpha (Recommended First Thing in the AM):**
   - Drag and drop your freshly rebuilt, `jarsigner`-verified **`1.0.0 (3)`** AAB into Play Console → **Closed testing - Alpha → Create new release** so all 15 testers immediately get the **pin retry/proxy-first mugshot fix, tappable full-size booking portraits, and all 69 Coast-to-Coast Hip-Hop Memorials**:
     - `c:\Users\phill\Downloads\crimemaps\build\app\outputs\bundle\release\app-release.aab` (`55.31 MB`)
2. **Opt In 12+ Testers for 14 Continuous Days (Required by Google Play Personal Account Policy):**
   - Share the Closed Testing opt-in link with the **16 invited emails** (`Crime Maps Internal Testers` + `Phils App Test Group`):
     - `https://play.google.com/apps/testing/com.crimemaps.crime_maps`
   - Once **12 or more** testers opt in (currently `0 / 12` on Dashboard) and remain opted in for **14 continuous days**, Google Play unlocks **Apply for Production access**.
3. **Optional — Refresh Store Listing Screenshots Manually (Map-First UI):**
   - Because Play Console blocks automated browser file uploads, the 5 earlier phone screenshots remain live. Whenever convenient, open **Main store listing** (`https://play.google.com/console/u/0/developers/6782521364678333368/app/4972632198261277290/main-store-listing`) and drag-and-drop the 5 refreshed `1080×2100` 24-bit RGB Map-First PNGs in numbered order (`01` -> `05`), then click **Save**:
     1. `c:\Users\phill\Downloads\crimemaps\assets\store\screenshots\01_hiphop_memorials.png`
     2. `c:\Users\phill\Downloads\crimemaps\assets\store\screenshots\02_crime_map.png`
     3. `c:\Users\phill\Downloads\crimemaps\assets\store\screenshots\03_geo_radio.png`
     4. `c:\Users\phill\Downloads\crimemaps\assets\store\screenshots\04_camera_radar.png`
     5. `c:\Users\phill\Downloads\crimemaps\assets\store\screenshots\05_pro_paywall.png`
4. **Keystore Backup & iOS Archive (When Ready for App Store):**
   - Back up local gitignored `android/upload-keystore.jks` and `android/key.properties` safely outside the repository.
   - On macOS/Xcode: create local `ios/Flutter/Secrets.xcconfig`, run `cd ios && pod install`, archive, and attach review notes from `docs/APP_STORE_COMPLIANCE.md`.
