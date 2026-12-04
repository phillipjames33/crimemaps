# Crime Maps (iOS, Android & Live Web App)

**Crime Maps** is a real-time civic situational awareness, public camera transparency, and hyper-local independent music streaming application built with **Flutter**, **Riverpod (codegen)**, **Google Maps Platform**, **RevenueCat**, and **Firebase Cloud Functions v2 (Node.js 22 / strict TypeScript)**.

- **Live Web App:** https://crimemaps-515702.web.app/app/
- **Civic & Legal Portal:** https://crimemaps-515702.web.app/ ([Privacy Policy](https://crimemaps-515702.web.app/privacy.html) · [Terms & DMCA](https://crimemaps-515702.web.app/terms.html) · [100% Free Record Removal & Account Deletion](https://crimemaps-515702.web.app/removal.html))

---

## Key Features

- **Minimalist Map-First Crime Map & Photo-in-Pin Markers (`lib/features/map/`, `lib/features/incidents/`):** Launches directly to the full-screen dark car-nav Google Map (free unlimited native Android/iOS Maps SDK) with a single sleek frosted search pill (`☰` upper-left menu drawer | search | expandable **Filter Control Panel**), zero bottom navigation bar, and zero sponsor banner. **Hip-Hop Memorials** and public **mugshot incidents** render as circular portrait/mugshot pins right inside the map markers (`MapMarkerIconService`); tapping any pin opens full details (`MemorialDetailSheet` or `IncidentDetailSheet`). Expanding the search bar's Filter Control Panel reveals scope toggles (**My Area 5 mi | City | State**), **11 city quick-jump presets** (**Atlanta, Savannah, Chicago, San Francisco, Dallas, Los Angeles, Houston, New York, Miami, Detroit, Memphis**), **Category / Severity / Mugshots / Saved** filters, and all map layer & view toggles (**Memorials, Incidents, Civic Cameras, Territories, Density, Follow, 3D Tilt**). Backed by live municipal 2026 Socrata & ArcGIS feeds (**Chicago PD, San Francisco PD, Dallas PD, Detroit PD, Memphis PD**), official **Miami-Dade County Jail Daily Bookings** (ArcGIS), official **INTERPOL U.S. Arrest Warrant Red Notices**, Street View links, Pro-gated CesiumJS + Photorealistic 3D Tiles flyover WebView, and mandatory Presumed Innocent disclaimers with 45-day automatic TTL.
- **Coast-to-Coast Hip-Hop Memorials (`lib/features/memorials/`):** Featured directly on the live map as circular artist portrait pins (with gold star badges and interactive `MemorialDetailSheet`) plus a browsable editorial directory accessible from the upper-left `☰` navigation drawer documenting 16 iconic coast-to-coast cultural memorial locations with **16 bundled commercial-safe free-licensed artist/mural/venue photos** (full audit in [assets/memorials/ATTRIBUTION.md](assets/memorials/ATTRIBUTION.md)), verified addresses + 1-tap Copy, factual historical summaries, source citations, and one-tap **View on Map** jump navigation.
- **Historical Neighborhood Context (`lib/features/territories/`):** Toggleable translucent GeoJSON polygon overlays displaying *"Historical / Publicly Documented Neighborhood Context"*, citation dates, source references, and a moderated `territory_submissions` correction queue.
- **Civic Camera Transparency Radar (`lib/features/camera_radar/`):** Live Firestore OSM civic camera map layer (`limit(150)` per city/state, zero GPS polling) paired with a local Hive CE spatial cache for Haversine proximity alerts, animated *"Entering ALPR / Public Camera Zone"* banner with audio chime ducking, anonymized residential density circles, and anti-doxxing validation blocking private residential exact pins.
- **Indie Geo-Radio & Creator Portal (`lib/features/geo_radio/`, `lib/features/creator_portal/`):** Accessible from the upper-left `☰` drawer with a persistent glowing `just_audio` + `audio_service` mini-player (auto-hidden when idle until playback starts), city/ZIP-prioritized queue with Artist Boost support, direct **+ Upload** Creator Portal launch enforcing 100% ownership legal warranty attestation on upload, and one-click DMCA takedown on every track.
- **Authentication, Monetization, App Check & Non-Government Compliance (`lib/features/auth/`, `lib/features/monetization/`, `lib/features/compliance/`):** Firebase Auth (Email/Password, Google, Apple) with Apple Guideline 5.1.1(v) **Delete Account Permanently**, Firebase App Check (`Play Integrity` / `App Attest` / Web `reCAPTCHA v3`), RevenueCat Free vs Pro subscriptions & Artist Boost IAPs with Apple 3.1.2(c) legal disclosures, prominent in-app & web **Non-Government Entity Disclaimer + 8 Official Public Data Source URLs** (`CrimeMapsNavDrawer` → *Data Sources & Disclaimer*), custom geofence & FCM topic alerts (`geo_`, `city_`, `state_`), and 100% free Record Removal / Expungement requests.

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

See [memory.md](memory.md) for live project status, [docs/RESUME_HERE_STEP_3.md](docs/RESUME_HERE_STEP_3.md) for the exact remaining 3 Google Play Console launch actions, [docs/APP_STORE_COMPLIANCE.md](docs/APP_STORE_COMPLIANCE.md) for App Store & Google Play compliance review notes, and [docs/STORE_LISTING_KIT.md](docs/STORE_LISTING_KIT.md) for ready-to-paste store metadata, SKU tables, Data Safety answers, and graphic asset paths.
