# HipHop Maps — `1.0.0+11` Release Report (Brand Upgrade + 35-City Roots & Streams MVP)

> Domain Update (Dec 27, 2026): Production custom domains are now `https://hiphopmaps.com` (HipHop Maps) and `https://411appstore.com` (411 AppStore); Firebase fallback origins `crimemaps-515702.web.app` and `appstore-411.web.app` remain active.

- **Release Version:** `1.0.0+11` (`versionName: 1.0.0`, `versionCode: 11`)
- **Release Date:** 2026-12-20
- **Firebase / GCP Project:** `crimemaps-515702`
- **Preserved App & Billing Identifiers:** Android `com.crimemaps.crime_maps` | iOS `com.crimemaps.crimeMaps` | RevenueCat `CrimeMapsAi` (`proj3c8fa1e5`) | Dart package `crime_maps`
- **Google Play Production Countdown Safety:** Package ID, upload signing key (`26:A4:B0:0A:37:BD:D5:D3:2A:E4:0D:29:79:9A:55:21:F2:49:C9:FD`), and 6 Play Console SKUs remain 100% intact so the active 14-day Closed Testing window (~Dec 23, 2026) continues uninterrupted.

---

## 1. HipHop Maps Brand Upgrade

Display branding was upgraded from **Crime Maps** to **HipHop Maps** across every user-facing surface while keeping all technical package IDs, routes, RevenueCat entitlements, and 24 official public open-data portals untouched:

- **Native & Web Manifests:** `android/app/src/main/AndroidManifest.xml` (`android:label="HipHop Maps"`), `ios/Runner/Info.plist` (`CFBundleDisplayName` & `CFBundleName`), `web/index.html`, `web/manifest.json`, `lib/app.dart` (`MaterialApp.router(title: 'HipHop Maps')`), and `lib/core/routing/crime_maps_nav_drawer.dart`.
- **Hosted Web Portal (`hosting/`):** Rebranded all 7 pages (`/`, `/creators`, `/pin.html`, `/trailer.html`, `/privacy.html`, `/terms.html`, `/removal.html`) plus `functions/assets/pin-shell.html` while keeping Non-Government Entity, Presumed Innocent, 45-day TTL, 100% Free Record Removal, 100% Indie Ownership Warranty, and DMCA Safe Harbor (17 U.S.C. § 512) disclosures 100% intact.
- **CAP OG / SSR & Store Kit:** Updated `renderPinOgImage` & `renderPinPage` brand headers to `HIPHOP MAPS` / `HipHop Maps Live Pin` and refreshed `docs/STORE_LISTING_KIT.md` within all Play/App Store character limits.

---

## 2. 35-City Hip-Hop Legends + 27 Cross-Genre Pioneers — Roots & Streams MVP

### 2.1 Curated Lineage Catalog & Data Spine (`lib/features/roots_streams/`, `functions/src/scripts/wikidataRootsEtl.ts`)
- **139 Artists:** **112 Hip-Hop Legends** spanning all **35 `MapController.cityPresets` U.S. metros** (zero empty cities) + **27 Cross-Genre Pioneers** (1920s Delta Blues, Gospel, Jazz, Funk & Soul — Ma Rainey, Louis Armstrong, Mahalia Jackson, Ray Charles, James Brown, Isaac Hayes, George Clinton / Parliament-Funkadelic, Otis Redding, Aretha Franklin, and more).
- **163 Cited Lineage Edges:** Canonical `srcMbid` (newer/child) -> `dstMbid` (older/mentor) directed edges (`INFLUENCED_BY`, `STUDENT_OF`, `SAMPLED`, `COVERED`, `MEMBER_OF`, `PRODUCED_FOR`) with auto-inverted `followers[]`, canonical symmetric `peers[]` (`COLLABORATED_WITH`, `SIMILAR_TO`), and human-verifiable evidence citations.
- **38 Memorial Bridges (`mem-*`):** Deterministic links connecting curated `HipHopMemorial` detail sheets (`Tupac`, `Notorious B.I.G.`, `Nipsey Hussle`, `Young Dolph`, `Takeoff`, `J Dilla`, etc.) directly to `/roots/a/:mbid` with a dignified, 100% ad-free tribute card.
- **4 Hand-Curated Museum Trails:**
  1. `Gospel-to-Hip-Hop Highway`
  2. `Memphis: Blues to Phonk`
  3. `Queens of the Mic`
  4. `Atlanta's Musical DNA`
- **Wikidata / MusicBrainz / iTunes / Commons ETL (`functions/src/scripts/wikidataRootsEtl.ts`):** Live-verified SPARQL lineage queries (`P737`/`P1066`, `SAMPLE()` on `P434`, musician `P136` filter), MusicBrainz `url-rels`/`artist-rels`/`recording-rels`, Wikimedia Commons `extmetadata` license verification (`CC0`/`PD`/`CC-BY-*`/`CC-BY-SA-*`), and `etlRunId`-tagged Firestore batch writer.

### 2.2 P0 Audio Player Split & Apple iTunes 30-Second Previews
- **Direct CDN 30s Previews (`ItunesPreviewService`):** Official iTunes `/lookup` & `/search` direct CDN audio streaming (zero audio proxying), normalized artist-name guard, 20 req/min rate limiter, and 7-day Hive (`roots_itunes_previews_box`) + in-memory cache.
- **P0 Audio Split (`AudioPlayerService` + `GeoRadioController` + `PersistentMiniPlayer`):** Isolated `enum PlaybackSource { indie, preview }` ensures 30s preview completion emits on `previewCompletedStream` and NEVER hijacks `GeoRadioController.next()` or lock-screen skip controls.
- **Preview Mini-Player Mode:** 44dp `CustomPaint` `PreviewCountdownRing` (cyan -> amber in last 5s), mandatory unhideable `"Preview · Apple Music ↗"` attribution pill, hidden DMCA flag during licensed previews, and car-safe `"↩ Resume Indie Stream"` recovery chip (zero auto-resume).

### 2.3 Mobile + Web Interactive Ego-Graph, Digital Wristband & Map/Creator Bridges
- **Responsive Ego-Graph (`RootsStreamsScreen` — `/roots` & `/roots/a/:mbid`):**
  - **Mobile (`< 900px`):** `MobileEgoGraphView` with `ROOTS ▲` mentors (capped at 8 + `"+N more"` sheet, `"Similar · algorithmic"` OFF by default), `CenterArtistHubCard` (`📍 View <City> on Map`, `🕯️ Memorial Pin`, bio, 30s previews, `Save to Wristband`), `PEERS ◀▶` emerald strip, `STREAMS ▼` followers, and `LocalIndieDescendantsShelf`.
  - **Tablet / Web (`>= 900px`):** `WideEgoGraphView` 3-column canvas with color-coded Beziers (zero crimson), clickable midpoint `EdgeEvidenceSheet` badges (`t = 0.5`), and interactive `RangeSlider` Era Filter.
- **Digital Wristband & Sonic DNA Passport (`showDigitalWristbandSheet`):** Offline-first Hive (`roots_bookmarks_box`) synced to owner-only `users/{uid}/roots_bookmarks/{type}_{id}`, live Sonic DNA breakdown + Earliest Root badge, `"Play My Soundtrack"`, and 1-tap CAP poster generation (`POST /api/roots/trail`) with Clipboard, SMS, and WhatsApp sharing.
- **5th Hero Pin (`HeroPinCategory.cityLegends` / `hero_city_legends`):** Vibrant cyan/gold (`#06B6D4` / `#F59E0B`, NE `45°` layout slot, zero crimson) City Legends Hero Pin across all 35 cities + nationwide fallback, opening `_LegendDetailCard` inside `VerticalPinFeedSheet` with 1-tap bridges to `/roots/a/:mbid` and `/creator?mentorMbid=...`.
- **Creator Portal — "Claim Your Lineage":** Optional `"Musical Mentors / Roots (Optional — up to 3)"` autocomplete tagging (`tracks.influenceMbids`, normalized & capped at 3 in client + `firestore.rules`) with mandatory `"Influence ≠ endorsement or affiliation."` disclaimer, surfacing local creator tracks under `"Local Indie Descendants"`.

### 2.4 Roots & Streams CAP Backend & Firestore Security (16 Live Cloud Functions v2)
- Added 3 new Gen2 Cloud Functions (`us-central1`), bringing the live platform to **16 Cloud Functions v2**:
  - `renderRootsTrailPage` (`/trail/**`, `/r/dna/**`): `< 50 KB` SSR CAP micro-shell with dynamic OG tags, direct Apple iTunes 30s `<audio>` previews + mandatory `"Preview • Apple Music"` pill, Apple Music/Spotify export launchers, 1-tap messenger share links, and Telegram/Discord `frame-ancestors` CSP.
  - `renderRootsCardImage` (`/api/og/roots/dna/:id.png` `1080×1080`, `/api/og/roots/trail/:id.png` `1200×630`): `@resvg/resvg-wasm` + Apache `Roboto` + `qrcode` obsidian & gold PNG poster renderer.
  - `createRootsTrail` (`/api/roots/trail`): Validated, zero-PII CORS `POST` endpoint writing `roots_trails/{id}` / `roots_dna/{id}` (max 30 stops, `https://` URLs only).
- Deployed `firestore.rules` (public-read/admin-write on `roots_*` collections, strict owner-only `users/{uid}/roots_bookmarks` excluded from wildcard rule, validated `tracks.influenceMbids` `<= 3`) and `firestore.indexes.json` (including TTL override on `roots_tracks.expiresAt`).

---

## 3. Verification Gate Results

| Gate | Command / Scope | Result |
| :--- | :--- | :--- |
| **Flutter Codegen** | `dart run build_runner build --delete-conflicting-outputs` | **0 errors** (57 outputs generated) |
| **Flutter Static Analysis** | `flutter analyze --no-pub --fatal-infos` | **0 issues** |
| **Flutter Unit & Widget Tests** | `flutter test --no-pub` | **203 / 203 passed (100%)** |
| **Functions Build & TypeCheck** | `npm run build` + `npx tsc -p tsconfig.test.json --noEmit` | **0 TS errors** |
| **Functions Jest Test Suite** | `npm test` | **10 / 10 suites, 82 / 82 passed (100%)** |
| **Security, Compliance & Layering** | Secret regex, Apple 1.4.4 banned phrases, presentation/domain layering, legacy providers | **0 hardcoded secrets, 0 banned code phrases, 0 layer violations, 0 legacy providers** |

---

## 4. Signed `1.0.0+11` Release Artifacts

| Artifact | Path | Size | Verification |
| :--- | :--- | :--- | :--- |
| **Signed Google Play AAB** | `build/app/outputs/bundle/release/app-release.aab` | **56.81 MB** (`59,566,624` bytes) | `jarsigner -verify` → **`jar verified.`** (`USE_MOCK_DATA=false`) |
| **Android Release APK** | `build/app/outputs/flutter-apk/app-release.apk` | **68.59 MB** (`71,926,454` bytes) | Built cleanly (`USE_MOCK_DATA=false`) |
| **Flutter Web Release (`/app/`)** | `build/web/` → `hosting/app/` (gitignored) | **78 files** (94 total Hosting files) | Deployed live to `https://crimemaps-515702.web.app/app/` |

---

## 5. Live Production Smoke Tests (`https://crimemaps-515702.web.app`)

| Endpoint | HTTP Status | Content-Type | Payload Size | Extra Verification |
| :--- | :--- | :--- | :--- | :--- |
| `/` | `200 OK` | `text/html; charset=utf-8` | `33,595 B` | HipHop Maps portal live |
| `/app/` | `200 OK` | `text/html; charset=utf-8` | `2,050 B` | Live `1.0.0+11` Flutter Web app |
| `/creators` | `200 OK` | `text/html; charset=utf-8` | `26,606 B` | HipHop Maps Creator Portal live |
| `/trail/demo` | `200 OK` | `text/html; charset=utf-8` | `12,337 B` | `< 50 KB` CAP SSR Musical Trail |
| `/r/dna/demo` | `200 OK` | `text/html; charset=utf-8` | `14,045 B` | `< 50 KB` CAP SSR Sonic DNA Passport |
| `/api/og/roots/dna/demo.png` | `200 OK` | `image/png` | `274,790 B` | Valid PNG magic bytes (`89 50 4E 47`) |
| `/api/og/roots/trail/demo.png` | `200 OK` | `image/png` | `214,880 B` | Valid PNG magic bytes (`89 50 4E 47`) |
| `/api/og/pin/PdTG8rbCmjJJWXKbUiTG.png` | `200 OK` | `image/png` | `194,791 B` | Valid PNG magic bytes (`89 50 4E 47`) |

---

## 6. Copy-Paste Google Play Release Notes (`1.0.0 (11)` — 479 / 500 chars)

```text
Welcome to HipHop Maps (v1.0.0+11)!
• NEW Roots & Streams Family Tree: trace 139 artists & 163 cited links across 35 U.S. cities from 1920s Blues/Gospel/Soul to Hip-Hop Legends
• NEW 30s Apple Music previews, 4 Museum Trails, Digital Wristband & shareable Sonic DNA Passport cards
• NEW 5th Hero Pin (City Legends), ad-free Memorial lineage links & Creator Portal "Claim Your Lineage"
• Plus 69 Hip-Hop Memorials, Indie Stream/Podcast, Live Pins & 24 official civic safety feeds
```
