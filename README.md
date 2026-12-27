# HipHop Maps & 411 AppStore (iOS, Android & Live Web App)

**HipHop Maps** *(package IDs `com.crimemaps.crime_maps` / `com.crimemaps.crimeMaps`)* is a Two-Tab (`HipHop | Crime`) dark car-navigation map uniting America's **Top 10 Hip-Hop Cities** — **600 ranked city icons (200 Top 20 Rappers + 200 Top 20 DJs + 200 Top 20 Producers)**, **164 Culture Spots**, **130 Memorials**, the **HipHop Family Tree**, 100%-owned **Indie Stream/Podcast & Creator Portal**, live **10-city official public-safety & mugshot feeds**, and **Civic Camera Transparency** — paired with **411 AppStore** (powered by the **AppDistro** protocol / `appDistro*` Cloud Functions v2) for universal zero-install messenger distribution across Apple Messages, Google Messages, WhatsApp, Telegram, and Discord. Built with **Flutter**, **Riverpod (codegen)**, **Google Maps Platform**, **RevenueCat**, and **Firebase Cloud Functions v2 (Node.js 22 / strict TypeScript)**.

- **HipHop Maps Web App:** https://hiphopmaps.com/app/ ([Landing](https://hiphopmaps.com/) · [Creator Portal](https://hiphopmaps.com/creators) · [30s Trailer](https://hiphopmaps.com/trailer.html) · [Privacy Policy](https://hiphopmaps.com/privacy.html) · [Terms & DMCA](https://hiphopmaps.com/terms.html) · [100% Free Record Removal & Account Deletion](https://hiphopmaps.com/removal.html) · [app-ads.txt](https://hiphopmaps.com/app-ads.txt))
- **411 AppStore (Universal Messenger App Distribution — AppDistro Protocol):** https://411appstore.com/ ([Discovery Manifest](https://411appstore.com/.well-known/chatapp.json) · [Sample Atlanta Debate Card](https://411appstore.com/d/hiphop-maps/debate-atlanta))
- **Live Firebase Staging / Fallback Origins:** `https://crimemaps-515702.web.app` (Hosting site `crimemaps-515702`, target `hiphopmaps`) · `https://appstore-411.web.app` (Hosting site `appstore-411`, target `appstore411`). See [docs/CUSTOM_DOMAINS_SETUP.md](docs/CUSTOM_DOMAINS_SETUP.md) for the 5-minute DNS/SSL setup runbook.

---

## Key Features

- **Two-Tab (`HipHop | Crime`) Dark Car-Nav Map (`lib/features/map/`, `lib/features/roots_streams/`, `lib/features/top_djs/`, `lib/features/top_producers/`, `lib/features/culture_spots/`):** Launches directly onto the full-screen dark car-nav Google Map snapped automatically to the closest **Top 10 U.S. Hip-Hop City** (`Atlanta`, `New York`, `Chicago`, `Los Angeles`, `Detroit`, `Memphis`, `Houston`, `Dallas`, `Miami`, `Philadelphia`) with strict zero-bleed isolation between the **HipHop** tab (default) and the **Crime** tab.
  - **600 Ranked City Icons (100% Verified Portraits):** **200 Top 20 Rappers**, **200 Top 20 DJs**, and **200 Top 20 Producers** (`#1–#20` per city) pinned to authentic neighborhoods with circular photo pins, TikTok-style vertical swipe-up feeds, **HipHop Family Tree** lineage graphs back to 1920s Blues/Gospel/Jazz/Funk/Soul, 30s Apple Music previews, **Bookmarks**, **164 Culture Spots** (with B2B local spot sponsorship leads), and **130 Verified Hip-Hop Memorials** (110 in Top 10 cities; full photo audit in [assets/memorials/ATTRIBUTION.md](assets/memorials/ATTRIBUTION.md)).
  - **411 AppStore Universal Messenger Sharing (`https://411appstore.com`, powered by AppDistro protocol / `appDistro*` Gen2 functions):** 1-tap **3-Way Top 20 Debate Cards** (`Rappers | DJs | Producers`) generating dynamic `1200x630` PNG OG previews (`/api/og/appdistro/hiphop-maps/...`) and `< 50 KB` interactive Receipt Micro-Shells (`/d/hiphop-maps/debate-<city>`, `/d/hiphop-maps/debate-djs-<city>`, `/d/hiphop-maps/debate-producers-<city>`) that open natively in iMessage, Google Messages, WhatsApp, Telegram, and Discord with zero install.
  - **10-City Official Open-Data Arrests, Verified Mugshots & Turn-by-Turn Navigation (`lib/features/incidents/`, `functions/src/adapters/`):** Aggregates **30 official public open-data portals** across all 10 Top Hip-Hop Cities (`NYPD Arrests YTD uip8-fykc`, `LAPD NIBRS k7nn-b2ep`, `Philadelphia PD Carto`, `Atlanta PD ArcGIS + Fulton County Jail`, `Houston PD NIBRS + Texas DPS`, `Dallas PD Arrests sdr7-6v3j + Texas DPS`, `Chicago PD ijzp-q8t2`, `Detroit PD RMS`, `Memphis PD + CrimeStoppers Memphis & Shelby County Warrants`, `Miami-Dade Corrections`, **FBI Wanted** across all 10 field offices, **INTERPOL Red Notices**, **Lee County FL**, **Canadian County OK**, and more) with a **Mugshots-Only** quick filter, **Live • 15m Sync** freshness indicator, SSRF-safe `/api/mugshot-proxy` (`Access-Control-Allow-Origin: *`), mandatory Presumed Innocent disclaimer, 45-day automatic TTL, permanent redaction tombstone shield, 100% free removal, Google Routes API v2 turn-by-turn navigation (Pro-gated with `$0` external Google Maps handoff), and Pro-gated Photorealistic 3D Tiles flyovers.
- **Historical Neighborhood Context (`lib/features/territories/`):** Toggleable translucent GeoJSON polygon overlays displaying *"Historical / Publicly Documented Neighborhood Context"*, citation dates, source references, and a moderated `territory_submissions` correction queue.
- **Civic Camera Transparency Radar (`lib/features/camera_radar/`):** Live Firestore OSM civic camera map layer (**3,280+ live civic cameras**, `limit(150)` per city/state, zero GPS polling) paired with a local Hive CE spatial cache for Haversine proximity alerts, animated *"Entering ALPR / Public Camera Zone"* banner with audio chime ducking, anonymized residential density circles, and anti-doxxing validation blocking private residential exact pins.
- **Indie Stream/Podcast & Functional Creator Portal (`lib/features/geo_radio/`, `lib/features/creator_portal/`):** Accessible from the upper-left `☰` drawer (and web at `https://hiphopmaps.com/creators`) with `All | Music | Podcasts` filters, DJ/Producer **Claim Your Glowing Pin** flows, persistent glowing `just_audio` + `audio_service` mini-player, city/ZIP-prioritized Artist Boosts, one-click DMCA takedown, `.mp3/.wav/.m4a` + cover art uploads screened by **Google Cloud Vision SafeSearch** (`NO-NUDITY FILTER ON`), private publisher Email & Phone on `users/{uid}`, and mandatory 100% ownership warranty + electronic signature.
- **Authentication, Monetization, App Check & Non-Government Compliance (`lib/features/auth/`, `lib/features/monetization/`, `lib/features/compliance/`):** Firebase Auth (Email/Password, Google, Apple) with Apple Guideline 5.1.1(v) **Delete Account Permanently**, Apple Guideline 1.2 UGC **Report & Block**, Firebase App Check (`Play Integrity` / `App Attest` / Web `reCAPTCHA v3`), RevenueCat Free vs Pro subscriptions & Artist Boost IAPs with Apple 3.1.2(c) legal disclosures, prominent in-app & web **Non-Government Entity Disclaimer + all 30 Official Public Data Source URLs**, custom geofence & FCM topic alerts, and 100% free Record Removal / Expungement requests.

---

## Local Setup & Run

### 1. Configure Environment Variables (Gitignored)
Copy [.env.example](.env.example) to `.env` and fill in your keys:
```bash
cp .env.example .env
```
- **Android:** `android/app/build.gradle.kts` automatically reads `GOOGLE_MAPS_API_KEY` and `ADMOB_ANDROID_APP_ID` from `.env` (or Gradle properties / env vars) and conditionally enables `com.google.gms.google-services` when local `android/app/google-services.json` is present.
- **iOS:** Copy `ios/Flutter/Secrets.xcconfig.example` to `ios/Flutter/Secrets.xcconfig` (gitignored) and place `GoogleService-Info.plist` in `ios/Runner/`.
- **Web Preview:** Generate gitignored `web/env_config.js` containing `window.__CRIME_MAPS_GOOGLE_API_KEY__ = '<your-key>';`.

### 2. Install Flutter Dependencies & Codegen
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

### 3. Run the App
```bash
# Android / iOS
flutter run --dart-define-from-file=.env

# Local Browser Preview
flutter run -d web-server --web-port 8088 --web-hostname 127.0.0.1 --dart-define-from-file=.env
```

### 4. Firebase Backend, Emulator Suite & Deployment
```bash
cd functions
npm install
npm run build
npm test

# Run local Emulator Suite & seed Firestore
cd ..
firebase emulators:start
# In a second terminal:
cd functions && FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run seed

# Deploy to production Firebase project (crimemaps-515702 — multi-site hosting: hiphopmaps + appstore411)
firebase deploy --project crimemaps-515702 --only firestore:rules,firestore:indexes,storage,functions,hosting:hiphopmaps,hosting:appstore411
```

---

## Pre-Commit Verification Gate & CI

Every commit and pull request to `main` is automatically verified by [.github/workflows/ci.yml](.github/workflows/ci.yml) enforcing all 4 steps defined in [.agents/rules/crime-maps-rules.md](.agents/rules/crime-maps-rules.md):
1. `dart run build_runner build --delete-conflicting-outputs && flutter analyze --fatal-infos`
2. `flutter test --reporter expanded`
3. `cd functions && npm run build && npm test`
4. Automated Compliance & Secret Scan (0 hardcoded keys, 0 banned Apple 1.4.4 strings, verified `"Presumed innocent"` offender test assertions, strict domain/presentation layering).

See [memory.md](memory.md) for live project status, [docs/CUSTOM_DOMAINS_SETUP.md](docs/CUSTOM_DOMAINS_SETUP.md) for the 5-minute `hiphopmaps.com` & `411appstore.com` DNS/SSL setup runbook, [docs/PLAY_PRODUCTION_APPLICATION_KIT.md](docs/PLAY_PRODUCTION_APPLICATION_KIT.md) for Google Play Production graduation, [docs/APP_STORE_COMPLIANCE.md](docs/APP_STORE_COMPLIANCE.md) for App Store & Google Play compliance review notes, and [docs/STORE_LISTING_KIT.md](docs/STORE_LISTING_KIT.md) for ready-to-paste store metadata, SKU tables, Data Safety answers, and graphic asset paths.
