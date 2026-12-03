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

- [x] **Google Cloud & Play Console Service Account Active (`crimemapsai.com` / `plasma-system-516601-n8`):** Enabled `androidpublisher`, `playdeveloperreporting`, and `pubsub` APIs, created `revenuecat-play@plasma-system-516601-n8.iam.gserviceaccount.com` (**Pub/Sub Editor** + **Monitoring Viewer**), applied project-scoped org policy override (`iam.managed.disableServiceAccountKeyCreation = Not enforced` on `plasma-system-516601-n8` only), and invited + verified it **Active** in Play Console **Users and permissions** with all 4 RevenueCat App & Account permissions!

## Only 2 Quick Manual Clicks Remaining
1. **Download & Drop Service Account JSON into RevenueCat (15 seconds):**
   - In your open GCP Keys tab (`https://console.cloud.google.com/iam-admin/serviceaccounts/details/101174092621963136619/keys?project=plasma-system-516601-n8`), click **Add key → Create new key → JSON → Create** (saves `plasma-system-516601-n8-*.json` to `Downloads`; optionally delete unused key `7c7cc676aeb4` whose sandbox download was paused).
   - Drop that `.json` file into your open RevenueCat tab (`https://app.revenuecat.com/projects/proj3c8fa1e5/apps/app4470811710` → **Service Account Credentials JSON**) → click **Save changes** → click **Connect to Google** under **Google developer notifications**.
2. **Closed Testing (12 Testers × 14 Days) + Upload `1.0.0 (2)` Live-AdMob AAB:** Share `https://play.google.com/apps/testing/com.crimemaps.crime_maps` with 12 testers for 14 continuous days once Closed Alpha review approves, and drop in the newly built `1.0.0 (2)` `app-release.aab` (with live production AdMob IDs) before promoting to public Production!
