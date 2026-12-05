# Crime Maps — Resume Here (Step 3: Final Google Play Console Actions)

> **Where We Left Off:** Everything automatable in code, live Cloud Functions, Firebase Hosting, QA-verified screenshots, signed AAB/APK builds, and Google Play Console app/policy/listing/release drafts is **DONE**. Only the 3 manual browser uploads & Google Payments merchant profile setup below require your hands in Play Console.

- **Google Play Account:** `phillip@crimemapsai.com` (Personal Account `CrimeMaps`, Account ID `6782521364678333368`)
- **Play Console App Created:** **Crime Maps** (`com.crimemaps.crime_maps`, **App ID `4972632198261277290`**)
- **Already Completed & Saved in Play Console (`11 of 12` setup tasks complete, `0` policy tasks):**
  - App Created (`Crime Maps`, Free, English US, Play App Signing accepted & Automatic protection enabled)
  - All 11 App Content & Policy Declarations (Privacy Policy, App Access, Ads, IARC Content Rating `Teen`, Target Audience `18+`, Government/Financial/Health = No, Advertising ID, App-level Trader Status, **Data Safety** with Account/Data Deletion URL `https://crimemaps-515702.web.app/removal.html`)
  - Store Settings (`Maps & Navigation`, `phillip@crimemapsai.com`, `https://crimemaps-515702.web.app/`)
  - Main Store Listing Copy Draft (`App name`, `Short description`, `Full description` updated with Detroit PD & Memphis PD)
  - **Internal Testing:** Draft release `1.0.0 (1)` with release notes + **`Crime Maps Internal Testers`** (`phillip@crimemapsai.com`) saved (**2 of 3 complete**)
  - **Closed Testing - Alpha:** All **178 countries/regions** targeted + **`Crime Maps Internal Testers`** + feedback email `phillip@crimemapsai.com` saved
  - **Android Manifest & AAB Hardened:** Unused `ACCESS_BACKGROUND_LOCATION` / `FOREGROUND_SERVICE_LOCATION` removed (`GeolocatorLocationService` kept bound with no FGS type, so only `mediaPlayback` FGS needs declaring in Play Console — zero background-location demo video required!)
  - **All 5 Screenshots Play-Compliant:** Converted to **1080×2100 24-bit RGB PNG** (ratio `1.944 <= 2.0`, zero alpha channel) so Google Play accepts every upload on the first try!

---

## Step 3.1 — Upload the Signed App Bundle (`app-release.aab`)
1. Open Internal Testing Release `1.0.0 (1)`:
   `https://play.google.com/console/u/0/developers/6782521364678333368/app/4972632198261277290/tracks/4699352920812930320/releases/1/prepare`
2. Drag and drop this newly rebuilt, `jarsigner`-verified signed AAB onto **Drop app bundles here to upload**:
   - `c:\Users\phill\Downloads\crimemaps\build\app\outputs\bundle\release\app-release.aab`
3. Click **Next** → **Save** → **Start rollout to Internal testing** (add your test Gmail / `phillip@crimemapsai.com` email list so you can install right from the Play Store opt-in link!).

---

## Step 3.2 — Upload Icon, Feature Graphic & 5 QA-Verified Screenshots
1. Open **Main store listing**:
   `https://play.google.com/console/u/0/developers/6782521364678333368/app/4972632198261277290/main-store-listing`
2. Upload these exact files:
   - **App icon (`512×512`):** `c:\Users\phill\Downloads\crimemaps\assets\store\app_icon_512x512.png`
   - **Feature graphic (`1024×500`):** `c:\Users\phill\Downloads\crimemaps\assets\store\feature_graphic_1024x500.png`
   - **Phone screenshots (`1080×2100`, 24-bit RGB PNG, upload in numbered order 01 → 05):**
     1. `c:\Users\phill\Downloads\crimemaps\assets\store\screenshots\01_hiphop_memorials.png`
     2. `c:\Users\phill\Downloads\crimemaps\assets\store\screenshots\02_crime_map.png`
     3. `c:\Users\phill\Downloads\crimemaps\assets\store\screenshots\03_geo_radio.png`
     4. `c:\Users\phill\Downloads\crimemaps\assets\store\screenshots\04_camera_radar.png`
     5. `c:\Users\phill\Downloads\crimemaps\assets\store\screenshots\05_pro_paywall.png`
3. Click **Save** at the bottom right (this brings *Finish setting up your app* to **12 of 12 complete**!).

> **Before Public Production Rollout (After Internal/Closed Testing):**
> - Replace Google's official test AdMob IDs in local `.env` (and iOS `Secrets.xcconfig`) with your live production AdMob App ID & Banner Unit ID, bump `version:` in `pubspec.yaml` (`1.0.0+2`), and rebuild `app-release.aab` so production ads earn live revenue.
> - Remember Google Play's personal-account rule: **Closed testing - Alpha** requires at least **12 opted-in testers for 14 continuous days** before Production unlocks.

---

## Step 3.3 — Google Payments Merchant Profile & All 5 Play Console SKUs (**COMPLETED**)
- [x] Google Payments merchant profile active.
- [x] All 5 SKUs created, priced across all countries/regions, and **Active** in Google Play Console:
  - Subscription `pro_monthly` → Base plan `monthly-base` (`$6.99/mo`, **Active**)
  - Subscription `pro_annual` → Base plan `annual-base` (`$49.99/yr`, **Active**)
  - One-time product `boost_24h_zip` → Purchase option `buy-default` (`$4.99`, **Active**)
  - One-time product `boost_7d_city` → Purchase option `buy-default` (`$19.99`, **Active**)
  - One-time product `boost_30d_metro` → Purchase option `buy-default` (`$49.99`, **Active**)

## Final Launch Status — Nearly 100% Complete!
- [x] **Internal Testing (`1.0.0 (1)`): LIVE** — Opt-in link: `https://play.google.com/apps/internaltest/4699352920812930320`
- [x] **Closed Testing - Alpha (`1.0.0 (1)`): SUBMITTED & IN REVIEW** (178 countries, **12 of 12** setup complete, zero errors) — Web opt-in link: `https://play.google.com/apps/testing/com.crimemaps.crime_maps`
- [x] **All 5 Google Play SKUs Active & RevenueCat Base Plans Synced:** `pro_monthly:monthly-base`, `pro_annual:annual-base`, `boost_24h_zip`, `boost_7d_city`, `boost_30d_metro` linked to `pro_access` & `default` Offering in RevenueCat (`CrimeMapsAi`).
- [x] **Live Production AdMob (`phillip@crimemapsai.com`) & Signed `1.0.0+2` AAB Ready:** Real Android & iOS AdMob apps + Banner units created, real `google_mobile_ads` `BannerAd` integrated, `https://crimemaps-515702.web.app/app-ads.txt` deployed, local `.env` & `ios/Flutter/Secrets.xcconfig` updated, and signed **`1.0.0 (2)`** `build/app/outputs/bundle/release/app-release.aab` (`54.0 MB`, zero test IDs) built & verified!

- [x] **RevenueCat × Google Play Billing End-to-End LIVE & VERIFIED (`3/3 Valid credentials` + Live RTDN Ping):**
  - Uploaded `plasma-system-516601-n8-*.json` into RevenueCat `Crime Maps Android` (`app4470811710`) → **`Valid credentials`** (all 3 checks passed: subscription purchase validation, in-app product catalog, and subscription catalog & base plans).
  - Connected **Real-Time Developer Notifications** (`projects/plasma-system-516601-n8/topics/Play-Store-Notifications` with `google-play-developer-notifications@system.gserviceaccount.com` granted `Pub/Sub Publisher`) and confirmed live Play Console → Pub/Sub → RevenueCat **Test notification received** (`HTTP 200`).

- [x] **Google Play Misleading Claims Policy Rejection Resolved & Resubmitted (`Submission #2 — In Review`):**
  - Diagnosed rejection (`Policy status` issue `4987447973157656400`: Default store listing Full description needed clear non-government disclaimer + official public data source URLs).
  - Updated Play Console Full description (`3,875` chars) with top `DISCLAIMER:` + all 8 official public data source URLs (`data.cityofchicago.org`, `data.sfgov.org`, `dallasopendata.com`, `data.detroitmi.gov`, `data.memphistn.gov`, `gis-mdc.opendata.arcgis.com`, `interpol.int`, `openstreetmap.org`) and resubmitted all 16 changes (**Submission #2 `In review`**, automated pre-review quick checks passed with zero errors).
  - Mirrored disclaimer & clickable source links in-app (`☰` drawer → *Data Sources & Disclaimer*), `hosting/index.html`, and `docs/STORE_LISTING_KIT.md`.
- [x] **Minimalist Map-First UI, Closest-City Launch, Google Routes Nav, OKC & Multi-State Live Mugshots, Indie Stream/Podcast & Creator Uploads (`1.0.0+2` Ready):**
  - Launches directly to the user's closest major city (`MapScope.city` default, `My Area` secondary) with **Oklahoma City + 35 U.S. metros**, unclustered circular artist portrait & mugshot photo pins (served via live CORS-safe `/api/mugshot-proxy`), upper-left `☰` navigation drawer, unified top search pill + collapsible Filter Control Panel, zero bottom nav, zero sponsor banner, **Google Routes API v2 + Geocoding API** turn-by-turn navigation, **Indie Stream/Podcast** rename (`All | Music | Podcasts`), and end-to-end functional **Creator Portal** audio/cover uploads.
  - **Live Production Data Verified (`crimemaps-515702`):** **5,272 live incidents**, **235 live official mugshots** (`43` live Oklahoma City Metro mugshots via Canadian County Sheriff's Office + Oklahoma AG Most Wanted + `527` live OKC incidents), **23 Official Public Data Sources** (with `JailBaseAdapter` + `JAILBASE_API_KEY` v2 bound in Secret Manager), and **3,280+ live OSM civic cameras**.
  - Rebuilt signed **`1.0.0 (2)`** `build/app/outputs/bundle/release/app-release.aab` (`54.4 MB`, `jarsigner -verify` passed) + `app-release.apk` (`63.9 MB`) + 5 refreshed `1080x2100` 24-bit RGB screenshots (`assets/store/screenshots/01..05_*.png`) + live Web deploy at `https://crimemaps-515702.web.app/app/` (**69/69 Flutter tests, 42/42 Functions Jest tests, 0 lint issues**).

## Only 1 Post-Review Launch Step Remaining
- **Closed Testing (12 Testers × 14 Days) + Upload `1.0.0 (2)` Map-First AAB & Refreshed Screenshots:** Once Google Play approves Closed Testing - Alpha (Submission #2), share `https://play.google.com/apps/testing/com.crimemaps.crime_maps` with 12 testers for 14 continuous days, and drag-and-drop your newly rebuilt **`1.0.0 (2)`** `build/app/outputs/bundle/release/app-release.aab` and the 5 refreshed `1080×2100` screenshots in `assets/store/screenshots/` into Play Console before promoting to public Production!
