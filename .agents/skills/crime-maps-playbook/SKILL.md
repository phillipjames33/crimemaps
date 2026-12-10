---
name: crime-maps-playbook
description: >-
  End-to-end engineering, monetization, compliance, Firebase/Google Play release,
  and troubleshooting playbook for Crime Maps (Flutter Android/iOS/Web + Firebase
  Cloud Functions v2 + Google Maps Platform + RevenueCat + AdMob). Use this skill
  whenever building new Crime Maps features, debugging CI/upload/map/billing bugs,
  deploying Firebase rules/functions/hosting, shipping signed Google Play releases,
  executing monetization sprints, or orchestrating a multi-agent /swarm on this repo.
---

# Crime Maps Engineering, Monetization & Release Playbook

Distilled from the full Crime Maps build (`1.0.0+1` through `1.0.0+5`), competitive monetization research, live Firebase/Play/RevenueCat/AdMob integrations, and production troubleshooting.

> **Never duplicate workspace rules:** Always obey [crime-maps-rules.md](../../rules/crime-maps-rules.md) (feature-first layering, `@riverpod` codegen, Freezed v3, 4-step verification gate, and mandatory compliance guardrails). Never write API keys, tokens, or keystore passwords into Git or docs.

---

## 1. Windows PowerShell 5.1 Toolchain Rules

Every shell call on this workspace runs **Windows PowerShell 5.1** (not bash, not pwsh 7):

1. **No `&&` or `||`:** Chain commands with `;` and check `if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }`.
2. **Flutter SDK & Proxy Flags:**
   ```powershell
   $env:PATH = "C:\Users\phill\Documents\Tag\flutter_sdk\bin;$env:PATH"
   $env:NO_PROXY = "127.0.0.1,localhost"
   flutter analyze --no-pub --fatal-infos
   flutter test --no-pub
   ```
   Always pass `--no-pub` for local analyze/test/build commands to avoid offline/proxy stalls; do **not** add new pub packages unless explicitly requested.
3. **Git Push Behind Windows TLS Proxy:**
   ```powershell
   git -c http.sslBackend=openssl push origin main
   ```
4. **Private `.env` Injection:** Read local gitignored `.env` inside PowerShell variables to build `--dart-define` arrays without ever printing values to stdout or logs.

---

## 2. Hard-Won Engineering & Bug Playbook

Apply these proven fixes automatically whenever touching the corresponding subsystem:

### A. Android / iOS / Web `.m4a` Audio Uploads (Creator Portal)
- **Root Cause:** `FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['m4a'])` greys out `.m4a` on Android because DocumentsProvider maps `.m4a` to `audio/mp4`, `audio/x-m4a`, `audio/m4a`, `audio/aac`, or `audio/mp4a-latm`.
- **Standard Fix:**
  1. Use `FileType.audio` on mobile (with `FileType.any` fallback + `content://` `readStream` recovery) and `FileType.custom` on Web/Desktop (`audio_file_picker_helper.dart`).
  2. Normalize `.m4a` uploads to `audio/mp4` with `SettableMetadata`, and accept `audio/mpeg|audio/mp3|audio/wav|audio/x-wav|audio/wave|audio/mp4|audio/x-m4a|audio/m4a|audio/aac|audio/mp4a-latm` across `storage.rules` and `functions/src/handlers/onTrackUploaded.ts` (including `.m4a` fallback for `application/octet-stream`/`video/mp4`).
  3. Always enforce `<= 25 MB`, `rightsWarranty.owns100Percent == true`, electronic signature, and private Email + Phone on `users/{uid}` (never on public `tracks/`).

### B. Reliable Nationwide Mugshot Pins & Web CORS
- **Never Poison the Marker Cache:** `MapMarkerIconService` must **never** cache `null`/fallback icons permanently on timeout or `HTTP 403`. Keep 15 s retry cooldown, max 3 retries, 10 s timeout, and proxy-first fetching.
- **Keep Mugshots Visible:** Query `hasMugshot == true` in parallel across Area/City/State scopes (`FirestoreIncidentRepository`) and keep up to **60** circular photo pins unclustered on top (`zIndexInt: 3`) in `CrimeMapScreen`.
- **Web CORS & `.gov` 403 Bypass:** Route external mugshot URLs through the SSRF-safe allowlisted `mugshotPhotoProxy` Cloud Function (`/api/mugshot-proxy`, `ACAO: *`, `HTTP 400` on bare/disallowed URLs).
- **Free Record Removal Sync:** `submitMugshotRemoval` (`REMOVAL_REQUEST_FEE = 0`) must redact **both** `incidents/{id}` (`hasMugshot = false`, redacted offender) **and** any matching `live_pins` (`isRedacted = true`, `previewImageUrl = null`).

### C. Curated Map UX, 30 s Auto-Fade & Glowing Creator Pins
- **Clutter Control:** First-launch `InterestOnboardingSheet` (persisted in Hive CE `user_interests`, re-openable via **"Customize My Map"**) curates initial layers.
- **30 s Auto-Fade + Proximity Reveal:** Public Cameras and Hip-Hop Memorials display for the first 30 s, then fade off the map unless `camerasAlwaysOn` / `memorialsAlwaysOn` is toggled on or the user enters live GPS proximity (~400 m cameras / ~500 m memorials), triggering reveal + chime/banner.
- **Live Creator Pins:** Place active `IndieTrack` uploads by city with deterministic hash micro-offset (`creator_pin_placement.dart`), custom glowing `62×74` badges (`buildCreatorPin`), and lightweight sinusoidal `anchor` animation (~140 ms periodic timer — never rebuild bitmaps per tick).
- **Live Pins Community Space:** Keep **`Live Pins`** at the **#1 top spot** in `CrimeMapsNavDrawer` (`/live-pins`). Guests view all threads; writes/votes/follows prompt `AuthSheet`. Shared links (`https://crimemaps-515702.web.app/pin/<id>`, `hosting/pin.html`) poll public Firestore REST API with zero hardcoded secrets so SMS/text recipients see live-updating comments & votes.

### D. Monetization, Billing Integrity & Google Maps COGS Controls
- **Zero Free-Pro Leak:** Guard mock purchase fallbacks strictly behind `if (AppEnv.useMockData)`. In live builds, inspect `PurchasesErrorHelper.getErrorCode(e)` for `purchaseCancelledError` and **never** set `isPro = true` on cancel or error.
- **Live Store Pricing:** Always render `StoreProduct.priceString` from RevenueCat Offerings/Products (`pro_monthly`, `pro_annual`, `boost_24h_zip`, `boost_7d_city`, `boost_30d_metro`).
- **Server-Side Boost Persistence:** Never trust client writes to `boostTargetZip`/`boostedUntil` (blocked by `firestore.rules`). Persist via Admin SDK in `activateTrackBoost` (`onCall`, replay-protected via `boost_receipts/{id}`, DMCA-guarded) and `revenueCatWebhook` (`onRequest`, bound via `defineSecret('REVENUECAT_WEBHOOK_AUTH')`, fail-closed `401`/`503`).
- **>70% Google Maps COGS Reduction:**
  - Keep native Android/iOS Maps SDK (`$0` unlimited) and external Street View / Google Maps deep-links (`$0`) free.
  - Pro-gate paid **Street View Static** (`$7/1k`), **Routes API v2 `TRAFFIC_AWARE`** (`$10/1k`), and **Photorealistic 3D Tiles Flyover** (`StreetView3dScreen`).
  - Persist `savedGeofences` in Hive CE with a **2-zone Free cap** (unlimited Pro).
- **Non-HUD Ad Placement:** Mount `FreeTierAdBanner` (auto-hides for Pro) ONLY on secondary screens (`GeoRadioScreen`, `MemorialsScreen`, `CameraRadarScreen`). **NEVER** show ads on active Car-Nav HUD or `MugshotRemovalSheet` / `/removal.html`.

### E. GitHub Actions CI Pitfalls (Functions & Tests)
- **Never Read Gitignored `.env.*` in Tests:** CI does not have local `functions/.env.<project-id>`. Always validate the tracked, zero-secret `functions/.env.live.example` (and optionally also check local `.env.<project>` only when `fs.existsSync(...)` is true).
- **TypeScript Test RootDir:** When tests live outside `functions/src/` (e.g., `functions/test/`), `functions/tsconfig.test.json` MUST override `"rootDir": "."` so `tsc -p tsconfig.test.json --noEmit` avoids `TS6059`.

---

## 3. Standard Release & Live Verification Workflow

Run this exact pipeline whenever shipping a new Crime Maps version (`1.0.0+N`):

1. **Codegen & Static Gates:**
   - `dart run build_runner build --delete-conflicting-outputs`
   - `flutter analyze --no-pub --fatal-infos` (must be **0 issues**)
   - `flutter test --no-pub` (100% pass)
   - `cd functions; npx tsc -p tsconfig.test.json --noEmit; npm run build; npm test` (0 TS errors, 100% Jest pass)
2. **Compliance & Secret Scan:**
   - Confirm 0 matches for hardcoded API/webhook/billing key prefixes (matching `.github/workflows/ci.yml`) across `lib/`, `functions/src/`, `hosting/`, `docs/`, `memory.md`, and `.agents/`.
   - Confirm 0 banned Apple 1.4.4 law-enforcement evasion strings (matching `.github/workflows/ci.yml` & [crime-maps-rules.md](../../rules/crime-maps-rules.md)).
   - Confirm Presumed Innocent disclaimer + `REMOVAL_REQUEST_FEE = 0` + 0 ads on removal/HUD flows.
3. **Firebase Live Deploy (`crimemaps-515702`):**
   - Deploy only modified targets: `firebase deploy --only firestore:rules,firestore:indexes,storage,functions:<names> --project crimemaps-515702`.
4. **Bump `pubspec.yaml` & Build Signed Production Artifacts (`USE_MOCK_DATA=false`):**
   - Build signed AAB (`flutter build appbundle --release --no-pub ...`) and verify signature with `jarsigner -verify build/app/outputs/bundle/release/app-release.aab` (`jar verified.`).
   - Build APK (`flutter build apk --release --no-pub ...`) and Flutter Web (`flutter build web --release --no-pub --base-href "/app/" ...` → `hosting/app/`).
   - Deploy Hosting (`firebase deploy --only hosting --project crimemaps-515702`) and verify `HTTP 200` on `/`, `/app/`, `/pin/test-pin`, `/trailer.html`, `/app-ads.txt`, and `/api/mugshot-proxy` (plus `HTTP 400` SSRF guard).
5. **Update `memory.md`, Commit & Push:**
   - Update [memory.md](../../../memory.md) with version, test counts, deploy status, and artifacts.
   - Commit & push with `git -c http.sslBackend=openssl push origin main` and confirm all 3 GitHub Actions jobs pass green.

---

## 4. Swarm Execution Blueprint (Multi-Feature Sprints)

When the user invokes `/swarm` for a multi-feature release:
- **Zero File Collisions:** Assign strictly disjoint directories/files to each specialist worker (e.g., `creator_portal + storage.rules`, `firestore.rules + hosting/`, `lib/features/community/`, `lib/features/map/ + app_router.dart`).
- **Pin Cross-Boundary Contracts Upfront:** State exact Firestore collection/field schemas, Cloud Function callable names/payloads, and exported Flutter widget constructors inside every dependent worker's startup brief.
- **Single Final Shipper:** Have all authors hand off to one dedicated `qa-shipper` worker that runs `build_runner`, full tests, Firebase deploys, signed builds, and `memory.md` updates once all authors post `[done]`.
- **Lifecycle Hygiene:** Keep `monitor` alive (post `@monitor resume` after server restarts; post `[done] <summary>` with no `@` when finished) and kill completed task workers once done.

---

## 5. Deep-Dive References

Read these only when the current task needs detailed operational numbers, store checklists, or monetization math:
- **Store Console, RevenueCat, AdMob & Promo Media Ops:** [release-and-ops-cheatsheet.md](./references/release-and-ops-cheatsheet.md)
- **2027 $1M+/Mo Net Profit Strategy & Unit Economics:** [MONETIZATION_MASTER_PLAN_2027.md](../../../docs/MONETIZATION_MASTER_PLAN_2027.md)
- **Legal & Store Compliance Matrix (24 Official Sources):** [APP_STORE_COMPLIANCE.md](../../../docs/APP_STORE_COMPLIANCE.md)
- **Store Listing Copy & SKU Tables:** [STORE_LISTING_KIT.md](../../../docs/STORE_LISTING_KIT.md)
- **Living Project State:** [memory.md](../../../memory.md)
