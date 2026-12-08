# Crime Maps (iOS, Android & Live Web App)

**Crime Maps** is a real-time civic situational awareness, turn-by-turn dark car-navigation, public camera transparency, and hyper-local independent music & podcast streaming application built with **Flutter**, **Riverpod (codegen)**, **Google Maps Platform**, **RevenueCat**, and **Firebase Cloud Functions v2 (Node.js 22 / strict TypeScript)**.

- **Live Web App:** https://crimemaps-515702.web.app/app/
- **Civic & Legal Portal:** https://crimemaps-515702.web.app/ ([Privacy Policy](https://crimemaps-515702.web.app/privacy.html) · [Terms & DMCA](https://crimemaps-515702.web.app/terms.html) · [100% Free Record Removal & Account Deletion](https://crimemaps-515702.web.app/removal.html))

---

## Key Features

- **Closest-City Map-First Crime Map, Photo-in-Pin Markers & Google Navigation (`lib/features/map/`, `lib/features/incidents/`):** Launches directly onto the full-screen dark car-nav Google Map snapped automatically to the user's **closest major U.S. city** (`MapScope.city` default, with secondary `My Area (5 mi)` and `State` views), framed by a single sleek frosted search pill (`☰` upper-left drawer | search & navigate | expandable **Filter Control Panel**), zero bottom navigation bar, and zero sponsor banner.
  - **Oklahoma City + 35 Major U.S. City Presets:** Quick-jump selector with inline filter covering **Oklahoma City, OK** and 34 additional U.S. metros across mugshot-permitting and major open-data states.
  - **Turn-by-Turn Navigation (`GoogleNavigationService`, `NavigationController`, `NavigationHud`):** Powered by **Google Routes API v2** (`routes.googleapis.com/directions/v2:computeRoutes`) + **Geocoding API** with resilient Haversine ETA / interpolated polyline fallback and 1-tap **"Google Maps"** deep link; renders a glowing two-layer cyan route polyline, destination pin, 3D tilted car-follow camera, live maneuver HUD, and **"Navigate"** buttons on `IncidentDetailSheet`, `MemorialDetailSheet`, and search bar queries.
  - **Multi-State Official Open Data (24 Portals — 11,588+ Live Incidents & 785 Live Official Mugshots Across 35/35 Preset Cities):** Aggregates official public municipal, county, state, federal, and international feeds including **Canadian County Sheriff's Office (OKC Metro — 64 daily bookings with JPEG mugshots)**, **Oklahoma Attorney General Most Wanted**, **Oklahoma City PD (`71` live OKC mugshots)**, **Texas DPS Most Wanted (53 records)**, **FBI Wanted Public API (all U.S. field offices — 595 records)**, **Lee County (FL) Public Bookings & Mugshots (28 JPEG mugshots)**, **Fulton County (GA) / King County (WA) / Miami-Dade County (FL) Jail Bookings**, **Chicago PD, San Francisco PD, Dallas PD, Detroit PD, Memphis PD, Charlotte-Mecklenburg PD, Metro Nashville PD, Las Vegas Metro PD, Columbus PD, Kansas City MO PD, Baton Rouge PD, Gainesville PD**, **INTERPOL Public Red Notices**, and **JailBase U.S. County Jail API** (`JailBaseAdapter`, wired via Secret Manager) — every booking/wanted record carries the mandatory Presumed Innocent disclaimer, 45-day automatic TTL, `hasMugshot` indexing, and 100% free removal.
  - **Photo-in-Pin Markers & CORS-Safe Mugshot Proxy (`MapMarkerIconService`, `mugshotPhotoProxy`):** Circular artist portrait pins for all **69 Hip-Hop Memorials** and always-unclustered `58×68` circular mugshot photo pins (`zIndexInt: 3`, up to 60 per viewport) with proxy-first fetching, auto-retry recovery, and tappable `76×92` full-screen zoom portraits in `AllegedOffenderCard`, served through our allowlisted SSRF-safe `/api/mugshot-proxy` Cloud Function (`Access-Control-Allow-Origin: *`), plus free Street View links and Pro-gated CesiumJS + Photorealistic 3D Tiles flyovers.
- **Coast-to-Coast Hip-Hop Memorials (`lib/features/memorials/`):** Featured directly on the live map as circular artist portrait pins (with gold star badges and interactive `MemorialDetailSheet` + 1-tap **Navigate**) plus a browsable editorial directory accessible from the upper-left `☰` drawer documenting **69 iconic coast-to-coast cultural memorial locations across 30 U.S. cities** with **41 bundled commercial-safe free-licensed artist/mural/venue photos** (full audit in [assets/memorials/ATTRIBUTION.md](assets/memorials/ATTRIBUTION.md)) and 28 gold-ring initials pins.
- **Historical Neighborhood Context (`lib/features/territories/`):** Toggleable translucent GeoJSON polygon overlays displaying *"Historical / Publicly Documented Neighborhood Context"*, citation dates, source references, and a moderated `territory_submissions` correction queue.
- **Civic Camera Transparency Radar (`lib/features/camera_radar/`):** Live Firestore OSM civic camera map layer (**3,280+ live civic cameras**, `limit(150)` per city/state, zero GPS polling) paired with a local Hive CE spatial cache for Haversine proximity alerts, animated *"Entering ALPR / Public Camera Zone"* banner with audio chime ducking, anonymized residential density circles, and anti-doxxing validation blocking private residential exact pins.
- **Indie Stream/Podcast & Functional Creator Portal (`lib/features/geo_radio/`, `lib/features/creator_portal/`):** Accessible from the upper-left `☰` drawer with an `All | Music | Podcasts` content filter, podcast categories (`Podcast / True Crime`, `Podcast / Culture & News`, `Podcast / Talk & Comedy`, `Spoken Word / Interview`), persistent glowing `just_audio` + `audio_service` mini-player (auto-hidden when idle), city/ZIP-prioritized queue with Artist Boost support, and one-click DMCA takedown on every stream. The **Creator Portal** supports end-to-end live uploads across Android, iOS, and Web (`MP3`, `WAV`, `M4A` + optional `JPG`/`PNG`/`WEBP` cover art), a live **Auth Gate** (`Sign In to Publish` requiring publisher Email & Phone Number stored privately on `users/{uid}`, never on public `tracks/`), real `FirebaseStorage` progress streaming to `tracks/$uid/$trackId/...`, automatic `onTrackUploaded` activation, playable in-memory Demo WAV generation, and mandatory 100% ownership warranty + electronic signature attestation.
- **Authentication, Monetization, App Check & Non-Government Compliance (`lib/features/auth/`, `lib/features/monetization/`, `lib/features/compliance/`):** Firebase Auth (Email/Password, Google, Apple) with Apple Guideline 5.1.1(v) **Delete Account Permanently**, Firebase App Check (`Play Integrity` / `App Attest` / Web `reCAPTCHA v3`), RevenueCat Free vs Pro subscriptions & Artist Boost IAPs with Apple 3.1.2(c) legal disclosures, prominent in-app & web **Non-Government Entity Disclaimer + all 23 Official Public Data Source URLs** (`CrimeMapsNavDrawer` → *Data Sources & Disclaimer*), custom geofence & FCM topic alerts (`geo_`, `city_`, `state_`), and 100% free Record Removal / Expungement requests.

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

# Deploy to production Firebase project (crimemaps-515702)
firebase deploy --project crimemaps-515702 --only firestore:rules,firestore:indexes,storage,functions,hosting
```

---

## Pre-Commit Verification Gate & CI

Every commit and pull request to `main` is automatically verified by [.github/workflows/ci.yml](.github/workflows/ci.yml) enforcing all 4 steps defined in [.agents/rules/crime-maps-rules.md](.agents/rules/crime-maps-rules.md):
1. `dart run build_runner build --delete-conflicting-outputs && flutter analyze --fatal-infos`
2. `flutter test --reporter expanded`
3. `cd functions && npm run build && npm test`
4. Automated Compliance & Secret Scan (0 hardcoded keys, 0 banned Apple 1.4.4 strings, verified `"Presumed innocent"` offender test assertions, strict domain/presentation layering).

See [memory.md](memory.md) for live project status, [docs/RESUME_HERE_STEP_3.md](docs/RESUME_HERE_STEP_3.md) for the exact remaining Google Play Console launch actions, [docs/APP_STORE_COMPLIANCE.md](docs/APP_STORE_COMPLIANCE.md) for App Store & Google Play compliance review notes, and [docs/STORE_LISTING_KIT.md](docs/STORE_LISTING_KIT.md) for ready-to-paste store metadata, SKU tables, Data Safety answers, and graphic asset paths.
