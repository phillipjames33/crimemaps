# HipHop Maps + AppDistro — `1.0.0+12` Release Report

> Domain Update (Dec 27, 2026): Production custom domains are now `https://hiphopmaps.com` (HipHop Maps) and `https://411appstore.com` (411 AppStore); Firebase fallback origins `crimemaps-515702.web.app` and `appstore-411.web.app` remain active.

- **Release Version:** `1.0.0+12` (`versionName: 1.0.0`, `versionCode: 12`)
- **Release Date:** 2026-12-22
- **Firebase / GCP Project:** `crimemaps-515702` (20 live Cloud Functions v2)
- **Preserved App & Billing Identifiers:** Android `com.crimemaps.crime_maps` | iOS `com.crimemaps.crimeMaps` | RevenueCat `CrimeMapsAi` (`proj3c8fa1e5`) | Dart package `crime_maps`
- **Google Play Production Countdown Safety:** Package ID, upload signing key (`26:A4:B0:0A:37:BD:D5:D3:2A:E4:0D:29:79:9A:55:21:F2:49:C9:FD`), and 6 Play Console SKUs remain 100% intact for uninterrupted Closed Testing -> Production graduation.

---

## 1. Release Highlights (`1.0.0+12`)

### 1.1 Top 10 Hip-Hop Cities & 200 Top 20 Rappers
- Focused `MapController.cityPresets` strictly on America's **Top 10 Hip-Hop Cities**:
  1. **Atlanta, GA** (`atlanta`)
  2. **New York, NY** (`new_york`)
  3. **Chicago, IL** (`chicago`)
  4. **Los Angeles, CA** (`los_angeles`)
  5. **Detroit, MI** (`detroit`)
  6. **Memphis, TN** (`memphis`)
  7. **Houston, TX** (`houston`)
  8. **Dallas, TX** (`dallas`)
  9. **Miami, FL** (`miami`)
  10. **Philadelphia, PA** (`philadelphia`)
- Expanded `CuratedRootsCatalog` to **200 ranked Top 20 Rappers** (`#1..#20` per city) anchored to authentic hometown neighborhoods (e.g., OutKast in East Point, GA; Biggie in Bed-Stuy; Chief Keef in O-Block/South Side; Kendrick Lamar in Compton; Eminem in 8 Mile; Three 6 Mafia in Memphis; Bun B / UGK / Travis Scott in Houston; etc.), alongside cross-genre 1920s Blues/Gospel/Jazz/Funk/Soul pioneers.

### 1.2 164 Culture Spots Across 5 Categories (`lib/features/culture_spots/`)
- Launched **164 verified Hip-Hop Culture Spots** distributed across the Top 10 Hip-Hop Cities and filterable via horizontal quick-filter pills on the **HipHop** tab:
  - **Studios** (iconic recording studios)
  - **Venues** (legendary stages & amphitheaters)
  - **Record Shops** (historic vinyl & mixtape shops)
  - **Street Art** (hip-hop murals & graffiti landmarks)
  - **Landmarks** (cultural intersections, radio stations & historic sites)
- Each Culture Spot renders a category-colored custom map pin, detailed sheet with verified address & 1-tap navigation, and participates cleanly in search & Exact Location Focus.

### 1.3 129 Verified Hip-Hop Memorials (110 in Top 10 Cities)
- Expanded `CuratedMemorialRepository` from 69 to **129 verified coast-to-coast Hip-Hop Memorials**, with **110 memorials** anchored directly inside the **Top 10 Hip-Hop Cities**.
- Every memorial features open-licensed portraits or curated initials badges, Street View, 1-tap navigation, and an ad-free **"Explore HipHop Family Tree →"** lineage bridge.

### 1.4 Circular Artist, Memorial & Mugshot Photo Pins
- Upgraded `MapMarkerIconService` and `mugshotPhotoProxy` (now allowlisting verified `upload.wikimedia.org` open-licensed artist portraits alongside official booking/mugshot sources) to render:
  - **Artist Photo Pins** (`#1..#20` rank pill + circular portrait) across the active city on the **HipHop** tab.
  - **Memorial Photo Pins** (gold tribute ring + circular portrait) on the **HipHop** tab.
  - **Mugshot Photo Pins** (severity-colored ring + circular booking photo with Presumed Innocent disclaimer & 100% Free Record Removal) on the **Crime** tab.

### 1.5 Mutually Exclusive Two-Tab Map (`HipHop` | `Crime`)
- Added bold frosted segmented **`HipHop` | `Crime`** two-tab switcher (`MapCategoryMode.hipHop` default) directly beneath the floating search pill with **strict zero-bleed enforcement** across markers, filter chips, Always-On switches, Live Pins, polygons, and density circles:
  - **`HipHop` Tab (Default):** Top 20 Rappers photo pins, 164 Culture Spots + 5 category chips, 129 Memorials, Indie Streams, and Hip-Hop Live Pins — **0 crime/camera/territory/density bleed**.
  - **`Crime` Tab:** Live Crime & Mugshots Hero Pin, Crime Live Pins, Civic Cameras (30s auto-fade + proximity reveal), Historical Neighborhood Zones, and Residential Density — **0 hip-hop bleed**.

### 1.6 "HipHop Family Tree" & "Bookmarks" Rename
- Completed full user-facing copy rename across Flutter UI (`lib/`), hosted web pages (`hosting/`), and CAP SSR/OG cards:
  - `Roots & Streams` → **`HipHop Family Tree`**
  - `Digital Wristband` / `Save to Wristband` → **`Bookmarks`** / **`Save to Bookmarks`**
- Preserved internal routes (`/roots`, `/roots/a/:mbid`), Hive box names, Firestore collections, and widget keys for 100% backward compatibility.

### 1.7 AppDistro Live Platform — Flagship App #1: HipHop Maps
- Launched **AppDistro** — universal messenger app distribution platform powered by 1 Core Service Layer rendered into Preview Cards, WebViews, and OS Layer Receipts across Apple Messages, Google Messages, WhatsApp & Telegram — with **HipHop Maps** live as **App #1 (`hiphop-maps`)**:
  - **4 New Gen2 Cloud Functions (`us-central1`):** `appDistroRegistry`, `appDistroExecute`, `renderAppDistroReceipt`, and `renderAppDistroOg` (bringing live backend to **20 Cloud Functions v2**).
  - **Live Discovery & Manifest:** `https://crimemaps-515702.web.app/appdistro`, `/.well-known/chatapp.json`, `/api/appdistro/apps`, `/api/appdistro/execute`, `/d/:appId/:receiptId`, and `/api/og/appdistro/:appId/:receiptId.png`.

---

## 2. Verification Gate Results

| Gate | Command / Scope | Result |
| :--- | :--- | :--- |
| **User-Facing Copy Sweep** | `lib/` + `hosting/` scan for legacy `Roots & Streams` / `Digital Wristband` / `Save to Wristband` | **0 user-facing hits** (internal keys/symbols/dartdocs intact) |
| **Flutter Static Analysis** | `flutter analyze --no-pub --fatal-infos` | **0 issues** |
| **Flutter Unit & Widget Tests** | `flutter test --no-pub` | **217 / 217 passed (100%)** |
| **Functions Build & TypeCheck** | `npm run build` + `npx tsc -p tsconfig.test.json --noEmit` | **0 TS errors** |
| **Functions Jest Test Suite** | `npm test` | **11 / 11 suites, 88 / 88 tests passed (100%)** |
| **Domain Layering Check** | `lib/features/*/domain/` import scan | **0 `package:flutter` / `package:cloud_firestore` violations** |
| **Security & Apple 1.4.4 Scan** | Secret regex + banned law-enforcement evasion strings across `lib/`, `functions/src/`, `hosting/`, `docs/`, `.agents/` | **0 hardcoded secrets, 0 banned Apple 1.4.4 strings** |

---

## 3. Signed `1.0.0+12` Release Artifacts (`USE_MOCK_DATA=false`)

| Artifact | Path | Size | Verification |
| :--- | :--- | :--- | :--- |
| **Signed Google Play AAB** | `build/app/outputs/bundle/release/app-release.aab` | **57.32 MB** (`60,101,836` bytes) | `jarsigner.exe -verify` → **`jar verified.`** |
| **Android Release APK** | `build/app/outputs/flutter-apk/app-release.apk` | **69.78 MB** (`73,171,970` bytes) | Built cleanly (`USE_MOCK_DATA=false`) |
| **Flutter Web Release (`/app/`)** | `build/web/` → `hosting/app/` (gitignored) | **78 files** (97 total Hosting files) | Deployed live to `https://crimemaps-515702.web.app/app/` |

---

## 4. Live Firebase Deployment & Smoke Tests (`crimemaps-515702`)

- **Firestore Rules & Indexes:** Compiled & deployed cleanly (`firestore.rules`, `firestore.indexes.json`).
- **Cloud Functions v2 Deployed (`us-central1`):**
  - Updated: `mugshotPhotoProxy`, `renderRootsTrailPage`, `renderRootsCardImage`
  - Created: `appDistroRegistry`, `appDistroExecute`, `renderAppDistroReceipt`, `renderAppDistroOg`
- **Firebase Hosting:** Deployed **97 files** to `https://crimemaps-515702.web.app`.

| Endpoint | HTTP Status | Content-Type | Payload Size | Verification |
| :--- | :--- | :--- | :--- | :--- |
| `https://crimemaps-515702.web.app/` | `200 OK` | `text/html; charset=utf-8` | `33,580 B` | HipHop Maps overview portal live |
| `https://crimemaps-515702.web.app/app/` | `200 OK` | `text/html; charset=utf-8` | `2,050 B` | Live `1.0.0+12` Flutter Web app |
| `https://crimemaps-515702.web.app/appdistro` | `200 OK` | `text/html; charset=utf-8` | `19,967 B` | AppDistro platform live (App #1: HipHop Maps) |
| `https://crimemaps-515702.web.app/.well-known/chatapp.json` | `200 OK` | `application/json` | `2,701 B` | Chat-App manifest live |
| `https://crimemaps-515702.web.app/api/appdistro/apps` | `200 OK` | `application/json; charset=utf-8` | `2,616 B` | Live AppDistro app registry JSON |
| `https://crimemaps-515702.web.app/api/og/appdistro/hiphop-maps/demo.png` | `200 OK` | `image/png` | `198,568 B` | Valid dynamic PNG card (`image/png`) |
| `https://crimemaps-515702.web.app/d/hiphop-maps/demo` | `200 OK` | `text/html; charset=utf-8` | `9,662 B` | Live SSR AppDistro receipt micro-shell |
| `https://crimemaps-515702.web.app/api/mugshot-proxy?url=<wikimedia-MaRainey>` | `200 OK` | `image/jpeg` | `43,941 B` | Wikimedia artist portrait proxy verified (`image/jpeg`) |

---

## 5. Copy-Paste Google Play Release Notes (`1.0.0 (12)` — 499 / 500 chars)

```text
HipHop Maps v1.0.0 (12) — Top 10 Cities + AppDistro:
• Two-Tab Map: cleanly switch between HipHop & Crime with zero overlap
• Top 10 Hip-Hop Cities (ATL, NYC, CHI, LA, DET, MEM, HOU, DAL, MIA, PHL) with 200 ranked Top 20 Rappers & circular Artist Photo Pins
• NEW 164 Culture Spots (Studios, Venues, Record Shops, Street Art, Landmarks) & 129 verified Memorials
• Renamed to HipHop Family Tree & Bookmarks + AppDistro messenger sharing
• Presumed Innocent, 45-day TTL & 100% free removal
```
