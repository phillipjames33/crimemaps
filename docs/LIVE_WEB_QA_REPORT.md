# Live Production Web App & AppDistro Visual/Functional QA Audit

> Domain Update (Dec 27, 2026): Production custom domains are now `https://hiphopmaps.com` (HipHop Maps) and `https://411appstore.com` (411 AppStore); Firebase fallback origins `crimemaps-515702.web.app` and `appstore-411.web.app` remain active.

- **Target Production Origin:** `https://crimemaps-515702.web.app`
- **Audit Scope:** Production Hosting routes, AppDistro CAP API & OG cards, 10-City Top 20 Rapper & Memorial CDN/Proxy portrait audit (spot-check + full-catalog `GET` scan), Hosting HTML/asset link & brand-string verification, and read-only Flutter Web/Mobile portrait-pin code inspection.
- **Deployed Flutter Web Build Verified:** `/app/version.json` -> `1.0.0+13` (`main.dart.js`: `5,299,357 B`, `flutter_bootstrap.js`: `9,739 B`, `env_config.js`: `81 B` JS).
- **Overall Verdict:** **PASS WITH ACTIONABLE WARNINGS (0 site-down outages; 4 concrete defects + 4 polish/config fixes queued for Wave 2 `v14-qa-shipper`).**

---

## Executive Summary Scorecard

| Audit Area | Result | Verified Metric | Key Takeaway |
|---|---|---|---|
| **1. Production Endpoints & Headers** | **PASS (12/13) · WARN (1/13)** | `13/13` routes return `HTTP 200` + valid MIME; `POST /api/appdistro/execute` returns `200` JSON receipt + live `200` receipt HTML & `200,443 B` PNG | `/.well-known/assetlinks.json` still contains `"PLAY_APP_SIGNING_SHA256_FINGERPRINT_REQUIRED"` placeholder (**WARN**) |
| **2a. 10-City Artist Portraits (30 Sample + 282 Full Scan)** | **WARN** | Sample: `29/30` direct `200` (`17.7–84.4 KB`, `ACAO: *`); Full `GET` scan: `277/282` (`98.2%`) `200`, `0` `Special:FilePath` | **5/282** artists (`UGK` Houston `#2`, `Playa Fly` Memphis `#13`, `DJ Kool Herc`, `Mark Battles`, `Jabee`) return `302` to Deezer's blank silhouette (`d41d8cd98f...`) on `GET` (even though `HEAD` falsely returns `200`) |
| **2b. 10-City Memorial Portraits (20 Sample + 77 Full Scan)** | **WARN** | Sample: `19/20` direct `200` (`24.1–108.0 KB`, `ACAO: *`); Full `GET` scan: `74/77` (`96.1%`) `200`, `0` `Special:FilePath` | **3/77** remote memorials (`mem-bladeicewood-detroit`, `mem-bettywright-miami`, `mem-slimdunkin-atlanta`) return `302` to Deezer's blank silhouette on `GET` |
| **2c. `/api/mugshot-proxy` Live Verification** | **PASS** | `cdn-images.dzcdn.net` -> `200` (`78,078 B`, `image/jpeg`, `ACAO: *`); `upload.wikimedia.org` -> `200` (`279,603 B`, `image/jpeg`, `ACAO: *`) | Both hosts proxy cleanly with `CORS: *`, `CORP: cross-origin`, `Cache-Control: 24h`. Note: Wikimedia rejects non-standard `/thumb/.../320px-` widths upstream with `400` |
| **3. Live HTML / Asset Links & Brand Copy** | **PASS (Links) · FAIL (`/app/` Meta Copy)** | `26/26` unique internal links, screenshots, CSS & OG images return `HTTP 200`; `0` `"Roots & Streams"` / `"Save to Wristband"` on `/`, `/creators`, `/appdistro`, legal pages, `/d/hiphop-maps/demo` | **`/app/` (`web/index.html` & `hosting/app/index.html`)** still contains `(Roots &amp; Streams)` in `<meta name="description">` and `<meta property="og:description">`; both `/` and `/app/` still advertise `69 Memorials` instead of `130` |
| **4. Flutter Portrait Pin & Proxy Code Hunt** | **WARN (3 Code Defects)** | Direct `dzcdn.net` loads on Web (`ACAO: *`) & Mobile today | (1) `AppEnv.isProxyableMugshotUrl` omits `cdn-images.dzcdn.net` / `e-cdns-images.dzcdn.net` (backend allows them); (2) `_resolveMemorialMarkerIcon` omits `isPermanent`, permanently caching transient fallback initials pins; (3) `hasCachedArtistPhoto` ignores `stackCount`, causing cache-key mismatch for stacked artist pins |

---

## 1. Live Production Endpoint & Header Verification

### 1.1 GET Routes (`https://crimemaps-515702.web.app`)

| Route | HTTP | Content-Type | Size (Bytes) | Key Body / Header Verification | Status |
|---|---:|---|---:|---|---|
| `/` | `200` | `text/html; charset=utf-8` | `33,580` | `<title>HipHop Maps — HipHop Family Tree, 69 Memorials, Indie Stream/Podcast &amp; Live Civic Safety</title>` | **PASS** *(stale `69` count noted in §3)* |
| `/app/` | `200` | `text/html; charset=utf-8` | `2,050` | `<base href="/app/">`, `<title>HipHop Maps</title>`, loads `flutter_bootstrap.js` (`9,739 B`), `main.dart.js` (`5,299,357 B`), `env_config.js` (`81 B` JS), `version.json` (`1.0.0+13`) | **PASS** *(meta copy defect in §3)* |
| `/creators` | `200` | `text/html; charset=utf-8` | `26,680` | `<title>HipHop Maps for Creators — Glowing Creator Pins, Musical Roots &amp; In-Car Indie Stream/Podcast</title>` | **PASS** |
| `/appdistro` | `200` | `text/html; charset=utf-8` | `19,967` | `<title>AppDistro — Distribute Any App Inside Apple Messages, Google Messages, WhatsApp &amp; Telegram</title>` | **PASS** |
| `/.well-known/chatapp.json` | `200` | `application/json` | `2,701` | `"platform":"AppDistro"`, `"protocol":"appdistro/cap/1.0"`, `"appId":"hiphop-maps"`, `"isFlagship":true`, 8 endpoints & capabilities | **PASS** |
| `/.well-known/assetlinks.json` | `200` | `application/json` | `293` | `package_name: "com.crimemaps.crime_maps"`, **BUT** `sha256_cert_fingerprints: ["PLAY_APP_SIGNING_SHA256_FINGERPRINT_REQUIRED"]` | **WARN** |
| `/api/appdistro/apps` | `200` | `application/json; charset=utf-8` | `2,616` | `{"ok":true,"platform":"AppDistro","protocol":"appdistro/cap/1.0","flagshipAppId":"hiphop-maps","count":1,...}`, `ACAO: *` | **PASS** |
| `/api/og/appdistro/hiphop-maps/demo.png` | `200` | `image/png` | `198,568` | Verified PNG magic bytes `89504e470d0a1a0a`, `Cache-Control: public, max-age=15, s-maxage=60` | **PASS** |
| `/d/hiphop-maps/demo` | `200` | `text/html; charset=utf-8` | `9,662` | `<title>Top 20 Atlanta Rappers \| AppDistro × HipHop Maps</title>` | **PASS** |
| `/privacy.html` | `200` | `text/html; charset=utf-8` | `6,669` | `<title>Privacy Policy — HipHop Maps</title>` | **PASS** |
| `/terms.html` | `200` | `text/html; charset=utf-8` | `6,440` | `<title>Terms of Service &amp; DMCA Policy — HipHop Maps</title>` | **PASS** |
| `/removal.html` | `200` | `text/html; charset=utf-8` | `5,151` | `<title>100% Free Record Removal &amp; Account Deletion — HipHop Maps</title>` | **PASS** |
| `/app-ads.txt` | `200` | `text/plain; charset=utf-8` | `59` | `google.com, pub-3688093979456543, DIRECT, f08c47fec0942fa0` | **PASS** |

### 1.2 Live `POST /api/appdistro/execute` Verification

- **Request:** `POST https://crimemaps-515702.web.app/api/appdistro/execute` with `{"appId":"hiphop-maps","action":"city_top20","params":{"city":"atlanta"}}`
- **Response:** `HTTP 200`, `application/json; charset=utf-8`, `1,248 B`, `Access-Control-Allow-Origin: *` -> **PASS**
- **Verified JSON Receipt Payload:**
  - `ok: true`, `platform: "AppDistro"`, `receipt.receiptId: "rcpt_mxz83ola_874e3ff4"`
  - `receipt.title: "Top 20 Atlanta Rappers"`, `receipt.cityLabel: "Atlanta, GA"`, `20` highlights (`#1 OutKast (André 3000 & Big Boi)` .. `#20 Rich Homie Quan`)
  - `receipt.ctaUrl: "https://crimemaps-515702.web.app/app/#/roots?city=atlanta"`
  - `receipt.shareUrl`: `https://crimemaps-515702.web.app/d/hiphop-maps/rcpt_mxz83ola_874e3ff4` -> Follow-up `GET` verified **`HTTP 200`**, `9,874 B`, `text/html; charset=utf-8` (**PASS**)
  - `receipt.ogImageUrl`: `https://crimemaps-515702.web.app/api/og/appdistro/hiphop-maps/rcpt_mxz83ola_874e3ff4.png` -> Follow-up `GET` verified **`HTTP 200`**, `200,443 B`, `image/png` (**PASS**)
  - `identity`: `{ "capUid": "cap_t0_4aaf93fa839112cb", "tier": "t0_guest", "channel": "web", "verified": false }`
- **Minor Note (WARN — Data Parity):** The AppDistro backend `city_top20` highlights for Atlanta list `#2 Future, #3 T.I., ..., #20 Rich Homie Quan`, whereas `lib/features/roots_streams/data/curated_roots_catalog.dart` ranks `#2 T.I., ..., #20 Lil Jon`. Aligning backend & Flutter Top 20 rankings keeps debate cards consistent with map pins.

---

## 2. 10-City Artist & Memorial Portrait Audit (Live CDN & Proxy)

### 2.1 Top 20 Rappers Spot-Check (`30` Artists: `#1`, `#2`, `#20` Across All 10 Cities)

Source parsed: `lib/features/roots_streams/data/curated_roots_catalog.dart` (`282` total `RootsArtist` entries; `20/20` ranked per Top 10 city; `0` `Special:FilePath` occurrences; host mix: `281` `cdn-images.dzcdn.net` + `1` `is1-ssl.mzstatic.com`). Requests executed with `Origin: https://crimemaps-515702.web.app` and redirects disabled (`NoRedirect`) to catch silent CDN placeholder redirects.

| City | Rank | Artist | HTTP (`GET`) | Content-Type | Bytes | `ACAO` | Result |
|---|---:|---|---:|---|---:|---|---|
| `atlanta` | `#1` | OutKast | `200` | `image/jpeg` | `82,782` | `*` | **PASS** |
| `atlanta` | `#2` | T.I. | `200` | `image/jpeg` | `32,377` | `*` | **PASS** |
| `atlanta` | `#20` | Lil Jon | `200` | `image/jpeg` | `41,477` | `*` | **PASS** |
| `new_york` | `#1` | The Notorious B.I.G. | `200` | `image/jpeg` | `75,209` | `*` | **PASS** |
| `new_york` | `#2` | Nas | `200` | `image/jpeg` | `49,222` | `*` | **PASS** |
| `new_york` | `#20` | Cardi B | `200` | `image/jpeg` | `55,406` | `*` | **PASS** |
| `chicago` | `#1` | Kanye West | `200` | `image/jpeg` | `49,693` | `*` | **PASS** |
| `chicago` | `#2` | Common | `200` | `image/jpeg` | `30,657` | `*` | **PASS** |
| `chicago` | `#20` | Lucki | `200` | `image/jpeg` | `59,724` | `*` | **PASS** |
| `los_angeles` | `#1` | Tupac Shakur (2Pac) | `200` | `image/jpeg` | `29,225` | `*` | **PASS** |
| `los_angeles` | `#2` | Dr. Dre | `200` | `image/jpeg` | `17,705` | `*` | **PASS** |
| `los_angeles` | `#20` | Dom Kennedy | `200` | `image/jpeg` | `32,844` | `*` | **PASS** |
| `detroit` | `#1` | Eminem | `200` | `image/jpeg` | `30,774` | `*` | **PASS** |
| `detroit` | `#2` | J Dilla | `200` | `image/jpeg` | `25,189` | `*` | **PASS** |
| `detroit` | `#20` | BabyTron | `200` | `image/jpeg` | `27,061` | `*` | **PASS** |
| `memphis` | `#1` | Three 6 Mafia | `200` | `image/jpeg` | `54,211` | `*` | **PASS** |
| `memphis` | `#2` | 8Ball & MJG | `200` | `image/jpeg` | `35,846` | `*` | **PASS** |
| `memphis` | `#20` | Al Kapone | `200` | `image/jpeg` | `48,281` | `*` | **PASS** |
| `houston` | `#1` | Scarface | `200` | `image/jpeg` | `49,531` | `*` | **PASS** |
| `houston` | `#2` | **UGK** | **`302`** | `text/html` | `0` | `*` | **FAIL** *(redirects to Deezer blank silhouette `d41d8cd98f...`)* |
| `houston` | `#20` | Don Toliver | `200` | `image/jpeg` | `45,186` | `*` | **PASS** |
| `dallas` | `#1` | The D.O.C. | `200` | `image/jpeg` | `32,206` | `*` | **PASS** |
| `dallas` | `#2` | Erykah Badu | `200` | `image/jpeg` | `28,857` | `*` | **PASS** |
| `dallas` | `#20` | B.Hamp | `200` | `image/jpeg` | `73,194` | `*` | **PASS** |
| `miami` | `#1` | Trick Daddy | `200` | `image/jpeg` | `41,599` | `*` | **PASS** |
| `miami` | `#2` | Rick Ross | `200` | `image/jpeg` | `84,407` | `*` | **PASS** |
| `miami` | `#20` | SpaceGhostPurrp | `200` | `image/jpeg` | `33,599` | `*` | **PASS** |
| `philadelphia` | `#1` | The Roots | `200` | `image/jpeg` | `71,985` | `*` | **PASS** |
| `philadelphia` | `#2` | Meek Mill | `200` | `image/jpeg` | `81,623` | `*` | **PASS** |
| `philadelphia` | `#20` | Sparks (State Property) | `200` | `image/jpeg` | `80,111` | `*` | **PASS** |

#### Full-Catalog `GET` Scan (`282/282` Artists) — Complete Deezer Placeholder Defect List

> **Important QA Discovery:** `cdn-images.dzcdn.net` returns **`HTTP 200`** on `HEAD` requests even for missing/stale artist hashes, and only emits **`HTTP 302` -> `/images/artist/d41d8cd98f00b204e9800998ecf8427e/500x500-000000-80-0-0.jpg`** (`md5("")`, a generic `9,622 B` grey silhouette) on actual `GET` requests. Scanning all `282` artist URLs via `GET` (`Range: bytes=0-15`, `NoRedirect`) confirmed **`277/282` (`98.2%`) real portraits (`200/206`, `>5 KB`, `ACAO: *`)** and exactly **5 stale placeholder URLs** needing replacement in Wave 2:

| City | Rank | Artist | Current Stale URL (`GET` -> `302 d41d8cd98f...`) |
|---|---:|---|---|
| `houston` | `#2` | **UGK** | `https://cdn-images.dzcdn.net/images/artist/d7a7551a575e5e55ab20c79a791d0600/500x500-000000-80-0-0.jpg` |
| `memphis` | `#13` | **Playa Fly** | `https://cdn-images.dzcdn.net/images/artist/8371ad1cdb29e612d7e12af04643c645/500x500-000000-80-0-0.jpg` |
| `new_york` | Pioneer | **DJ Kool Herc** | `https://cdn-images.dzcdn.net/images/artist/318722c7505f122d923750b45e8018c1/500x500-000000-80-0-0.jpg` |
| `indianapolis` | Metro | **Mark Battles** | `https://cdn-images.dzcdn.net/images/artist/9487113fa86e7d4368b36897d5d2d604/500x500-000000-80-0-0.jpg` |
| `oklahoma_city` | Metro | **Jabee** | `https://cdn-images.dzcdn.net/images/artist/9a730fa086fb5f17dd734393bd99fc85/500x500-000000-80-0-0.jpg` |

---

### 2.2 10-City Remote Memorial Portraits Spot-Check (`20` Remote Memorials: `2` Per City)

Source parsed: `lib/features/memorials/data/curated_memorial_repository.dart` (`130` total memorials: `53` bundled `assets/memorials/*.jpg` + `77` remote `cdn-images.dzcdn.net` URLs; **`0` `Special:FilePath` redirects**).

| City | Memorial ID | Artist | HTTP (`GET`) | Content-Type | Bytes | `ACAO` | Result |
|---|---|---|---:|---|---:|---|---|
| `atlanta` | `mem-shawtylo-atlanta` | Shawty Lo | `200` | `image/jpeg` | `35,905` | `*` | **PASS** |
| `atlanta` | `mem-trouble-conyers` | Trouble | `200` | `image/jpeg` | `60,154` | `*` | **PASS** |
| `new_york` | `mem-bigpun-bronx` | Big Pun | `200` | `image/jpeg` | `77,680` | `*` | **PASS** |
| `new_york` | `mem-scottlarock-bronx` | DJ Scott La Rock (BDP) | `200` | `image/jpeg` | `27,194` | `*` | **PASS** |
| `chicago` | `mem-fredosantana-chicago` | Fredo Santana | `200` | `image/jpeg` | `94,204` | `*` | **PASS** |
| `chicago` | `mem-lacapone-chicago` | L'A Capone | `200` | `image/jpeg` | `54,091` | `*` | **PASS** |
| `los_angeles` | `mem-mausberg-compton` | Mausberg | `200` | `image/jpeg` | `33,566` | `*` | **PASS** |
| `los_angeles` | `mem-slim400-inglewood` | Slim 400 | `200` | `image/jpeg` | `107,988` | `*` | **PASS** |
| `detroit` | **`mem-bladeicewood-detroit`** | **Blade Icewood** | **`302`** | `text/html` | `0` | `*` | **FAIL** *(redirects to Deezer blank silhouette `d41d8cd98f...`)* |
| `detroit` | `mem-dexosama-detroit` | Dex Osama | `200` | `image/jpeg` | `58,898` | `*` | **PASS** |
| `memphis` | `mem-koopstaknicca-memphis` | Koopsta Knicca | `200` | `image/jpeg` | `42,737` | `*` | **PASS** |
| `memphis` | `mem-lordinfamous-memphis` | Lord Infamous | `200` | `image/jpeg` | `43,084` | `*` | **PASS** |
| `houston` | `mem-bighawk-houston` | Big Hawk (H.A.W.K.) | `200` | `image/jpeg` | `68,206` | `*` | **PASS** |
| `houston` | `mem-fatpat-houston` | Fat Pat | `200` | `image/jpeg` | `24,105` | `*` | **PASS** |
| `dallas` | `mem-bfgstraap-dallas` | BFG Straap | `200` | `image/jpeg` | `47,368` | `*` | **PASS** |
| `dallas` | `mem-droguapo-dallas` | Dro Guapo | `200` | `image/jpeg` | `70,049` | `*` | **PASS** |
| `miami` | `mem-brothermarquis-miami` | Brother Marquis (2 Live Crew) | `200` | `image/jpeg` | `69,263` | `*` | **PASS** |
| `miami` | `mem-freshkidice-miami` | Fresh Kid Ice (2 Live Crew) | `200` | `image/jpeg` | `77,947` | `*` | **PASS** |
| `philadelphia` | `mem-leonardhubbard-philly` | Leonard "Hub" Hubbard (The Roots) | `200` | `image/jpeg` | `71,985` | `*` | **PASS** |
| `philadelphia` | `mem-malikb-philly` | Malik B. (The Roots) | `200` | `image/jpeg` | `53,588` | `*` | **PASS** |

#### Full-Catalog `GET` Scan (`77/77` Remote Memorials) — Complete Deezer Placeholder Defect List

Scanning all `77` remote memorial URLs via `GET` (`NoRedirect`) confirmed **`74/77` (`96.1%`) real portraits (`200/206`, `>5 KB`, `ACAO: *`)** and exactly **3 stale placeholder URLs**:

| City | Memorial ID | Current Stale URL (`GET` -> `302 d41d8cd98f...`) |
|---|---|---|
| `detroit` | **`mem-bladeicewood-detroit`** | `https://cdn-images.dzcdn.net/images/artist/50d619d6a5c7397a1b4749158df379ef/500x500-000000-80-0-0.jpg` |
| `miami` | **`mem-bettywright-miami`** | `https://cdn-images.dzcdn.net/images/artist/7a3eb7b28e000a5c78f9bff000c626a3/500x500-000000-80-0-0.jpg` |
| `atlanta` | **`mem-slimdunkin-atlanta`** | `https://cdn-images.dzcdn.net/images/artist/ad55bb30b5bbf841d704ef66a2590282/500x500-000000-80-0-0.jpg` |

---

### 2.3 Live `/api/mugshot-proxy` Verification

| Host Under Test | Target URL | Proxy HTTP | Content-Type | Bytes | `ACAO` | `CORP` | Cache-Control | Status |
|---|---|---:|---|---:|---|---|---|---|
| `cdn-images.dzcdn.net` | `.../images/artist/32b909447841adfe4fd4770b1c1530ed/500x500-000000-80-0-0.jpg` (OutKast) | `200` | `image/jpeg` | `78,078` | `*` | `cross-origin` | `public, max-age=86400, s-maxage=86400` | **PASS** |
| `upload.wikimedia.org` (full) | `https://upload.wikimedia.org/wikipedia/commons/3/3a/Cat03.jpg` | `200` | `image/jpeg` | `279,603` | `*` | `cross-origin` | `public, max-age=86400, s-maxage=86400` | **PASS** |
| `upload.wikimedia.org` (non-standard `/thumb/320px-`) | `.../commons/thumb/3/3a/Cat03.jpg/320px-Cat03.jpg` | `400` | `text/html; charset=utf-8` | `27` | `*` | `cross-origin` | *(none)* | **INFO** *(Wikimedia upstream returns `400` on non-standard thumb widths directly too; full/standard widths succeed `200`)* |

---

## 3. Live Hosting HTML / Asset Link & Brand-String Audit

Parsed all `<img src>`, `<a href>`, `<meta property="og:image">`, `<meta name="twitter:image">`, `<script src>`, and `<link rel="stylesheet|icon|manifest">` across live `/`, `/creators`, `/appdistro`, `/privacy.html`, `/terms.html`, `/removal.html` (plus `/d/hiphop-maps/demo` and `/app/`).

### 3.1 Internal Links, Images, OG Cards & Stylesheets (`26/26` Unique Targets)

| Check Category | Count Checked | `HTTP 200` | Broken (`404`/`5xx`) | Status |
|---|---:|---:|---:|---|
| Internal HTML / SPA routes (`/`, `/app/`, `/app/#/creator`, `/app/#/live-pins`, `/app/#/memorials`, `/app/#/radio`, `/app/#/roots`, `/appdistro`, `/creators`, `/d/hiphop-maps/featured`, `/privacy.html`, `/removal.html`, `/terms.html`, `/trailer.html`, hash anchors) | `16` | `16` | `0` | **PASS** |
| Screenshots & OG Images (`/screenshots/01..05_*.jpg`, `/og-card.png`, `/api/og/appdistro/hiphop-maps/featured.png`) | `7` | `7` (`50.7–198.5 KB`) | `0` | **PASS** |
| JSON / CSS Assets (`/.well-known/chatapp.json`, `/api/appdistro/apps`, `/styles.css`) | `3` | `3` | `0` | **PASS** |

### 3.2 Forbidden Legacy Copy & Stale Metric Audit

| Live Page | `"Roots & Streams"` Hits | `"Save to Wristband"` Hits | Stale `"69 Memorials"` Hits | Status |
|---|---:|---:|---:|---|
| `/` (`hosting/index.html`) | `0` | `0` | **`14`** (title, og:title, hero H1, stat-pill, CTA button `Explore 69 Hip-Hop Memorials`, feature cards — catalog is now `130`) | **WARN** |
| `/creators` (`hosting/creators.html`) | `0` | `0` | `0` | **PASS** |
| `/appdistro` (`hosting/appdistro.html`) | `0` | `0` | `0` | **PASS** |
| `/privacy.html` | `0` | `0` | `0` | **PASS** |
| `/terms.html` | `0` | `0` | `0` | **PASS** |
| `/removal.html` | `0` | `0` | `0` | **PASS** |
| `/d/hiphop-maps/demo` | `0` | `0` | `0` | **PASS** |
| **`/app/` (`web/index.html` & `hosting/app/index.html`)** | **`2`** (`<meta name="description">` line 8 & `<meta property="og:description">` line 19 still say `(Roots &amp; Streams)`) | `0` | **`3`** (`69 Hip-Hop Memorials` / `69 Memorials` on lines 8, 18, 19) | **FAIL** |

---

## 4. Code & Configuration Defect Hunt (Read-Only Inspection)

Inspected:
- `lib/features/map/presentation/crime_map_screen.dart`
- `lib/features/map/presentation/map_marker_icon_service.dart`
- `lib/core/config/app_env.dart`
- `lib/features/roots_streams/presentation/widgets/roots_theme_tokens.dart`
- `functions/src/handlers/mugshotPhotoProxy.ts`

### 4.1 How `cdn-images.dzcdn.net` Portraits Currently Flow on Mobile & Web

1. **Artists (`_resolveCityLegendMarkerIcon` -> `buildArtistPhotoPin`):**
   - `crime_map_screen.dart:1096-1102` passes `artist.imageUrl` through `ArtistPortraitAvatar.resolveDisplayUrl(...)`, which delegates to `AppEnv.resolveMugshotImageUrl(url)` (`roots_theme_tokens.dart:137`).
   - `MapMarkerIconService._fetchRemotePhotoBytes` (`map_marker_icon_service.dart:862-924`) iterates `buildCandidatePhotoUris(photoUrl)`. On Flutter Web (`kIsWeb`), it passes `headers: null` so the browser performs a clean simple CORS `GET` without preflight; on Mobile, it sends `User-Agent: CrimeMapsCivicSafety/1.0` + `Accept: image/*`.
   - Because `cdn-images.dzcdn.net` currently returns `Access-Control-Allow-Origin: *` directly, `277/282` artist portraits and `74/77` remote memorial portraits **decode and render cleanly on BOTH Mobile and Flutter Web today**.
2. **Defects Discovered During Code Inspection:**

| # | Severity | File & Lines | Defect Description | Impact |
|---|---|---|---|---|
| **C1** | **WARN** | `lib/core/config/app_env.dart:310-331` | **`isProxyableMugshotUrl` is missing `cdn-images.dzcdn.net` and `e-cdns-images.dzcdn.net`**, even though `functions/src/handlers/mugshotPhotoProxy.ts:75-76` explicitly allowlists both hosts and line 324's comment claims to mirror the backend allowlist. | `AppEnv.resolveMugshotImageUrl` never wraps `dzcdn.net` URLs on Web, and `MapMarkerIconService.buildCandidatePhotoUris` gets only 1 candidate (direct) with **zero `/api/mugshot-proxy` fallback** if Deezer ever tightens CORS or rate-limits browser UAs. *(Recommendation: keep direct-first or add proxy fallback for `dzcdn.net`, and mirror both hosts in `isProxyableMugshotUrl`.)* |
| **C2** | **FAIL** | `lib/features/map/presentation/crime_map_screen.dart:1027-1041` & `map_marker_icon_service.dart:247-279` | **`_resolveMemorialMarkerIcon` omits `isPermanent` when calling `_resolveIcon(...)`**, unlike `_resolveCityLegendMarkerIcon` (`line 1116`) and `_resolveIncidentMarkerIcon` (`line 984`). | In `_resolveIcon` (`crime_map_screen.dart:394`), `final permanent = isPermanent == null \|\| isPermanent();` evaluates to `true`. If a remote memorial portrait (`photoUrl`) suffers a transient timeout/offline failure on first fetch, `MapMarkerIconService._createMemorialPin` properly refuses to poison `_memorialCache` (`line 492`), **but `crime_map_screen.dart` permanently caches the fallback initials pin in `_iconDescriptors[cacheKey]`** and never retries, silently stranding users on initials pins until app restart! Fix: add `hasCachedMemorialPhoto({required String memorialId, int? stackCount})` on `MapMarkerIconService` and wire `isPermanent` in `_resolveMemorialMarkerIcon`. |
| **C3** | **WARN** | `lib/features/map/presentation/map_marker_icon_service.dart:313-314` & `crime_map_screen.dart:1118-1121` | **`hasCachedArtistPhoto({required String artistMbid, int? rank})` hardcodes `stackLabel = null`** (`_artistCacheKey(artistMbid, rank, null)`), ignoring `stackCount`. | When a Top 20 Rapper pin is stacked (`stackCount >= 2`), `_createArtistPhotoPin` caches it under `artist\|$mbid\|$rank\|s<N>`, while `isPermanent()` checks `artist\|$mbid\|$rank` (without `\|s<N>`). Result: `isPermanent()` returns `false` forever for stacked artist pins, keeping them in `_transientFallbackDescriptors` instead of `_iconDescriptors` and triggering redundant async `_resolveIcon` retries on map rebuilds. Fix: accept optional `int? stackCount` in `hasCachedArtistPhoto` and pass `stackCount: stackCount` from `crime_map_screen.dart:1118`. |

---

## 5. Concrete Wave 2 (`v14-qa-shipper`) Action Queue

Prioritized fixes before building `v1.0.0+14` and redeploying Firebase Hosting:

1. **[P0 — High] Replace 8 Stale Deezer `302` Blank-Placeholder Portrait URLs** (use real verified `cdn-images.dzcdn.net` album/artist hashes or bundled/Wikimedia portraits verified via `GET` with `NoRedirect`, **not** `HEAD`):
   - `lib/features/roots_streams/data/curated_roots_catalog.dart` (`5` artists): **UGK** (Houston `#2`), **Playa Fly** (Memphis `#13`), **DJ Kool Herc**, **Mark Battles**, **Jabee**.
   - `lib/features/memorials/data/curated_memorial_repository.dart` (`3` memorials): **`mem-bladeicewood-detroit`**, **`mem-bettywright-miami`**, **`mem-slimdunkin-atlanta`**.
2. **[P0 — High] Fix `_resolveMemorialMarkerIcon` Permanent Fallback Cache Bug (`C2`) & Stacked Artist Cache Key (`C3`):**
   - Add `hasCachedMemorialPhoto({required String memorialId, int? stackCount})` and `int? stackCount` parameter to `hasCachedArtistPhoto` in `lib/features/map/presentation/map_marker_icon_service.dart`.
   - Pass `isPermanent:` in `_resolveMemorialMarkerIcon` and `stackCount: stackCount` in `_resolveCityLegendMarkerIcon` in `lib/features/map/presentation/crime_map_screen.dart`.
3. **[P1 — Medium] Remove Remaining `(Roots &amp; Streams)` & Update `69` -> `130` Memorials Across Web HTML:**
   - Update `web/index.html` lines 8, 18, 19 (rebuilding Flutter Web for `hosting/app/index.html` as `1.0.0+14`) to remove `(Roots &amp; Streams)` and update `69` -> `130` Memorials.
   - Update `hosting/index.html` (`14` occurrences) from `69` -> `130` Memorials.
4. **[P1 — Medium] Mirror `dzcdn.net` in `AppEnv.isProxyableMugshotUrl` (`C1`):**
   - Add `cdn-images.dzcdn.net` and `e-cdns-images.dzcdn.net` to `lib/core/config/app_env.dart:310-331` (matching `functions/src/handlers/mugshotPhotoProxy.ts:75-76`) so Web/Mobile image loading has full proxy resilience if Deezer ever restricts CORS.
5. **[P2 — Release Gate] Populate Real SHA-256 Fingerprint in `hosting/.well-known/assetlinks.json`:**
   - Replace `"PLAY_APP_SIGNING_SHA256_FINGERPRINT_REQUIRED"` with the real Play App Signing SHA-256 certificate fingerprint from Google Play Console (`Setup -> App signing`) before Dec 24 Production launch so Android App Links auto-verify.
6. **[P2 — Minor] Align AppDistro Backend Atlanta Top 20 Ordering:**
   - Sync `functions/src/appdistro/appDistroService.ts` Atlanta Top 20 highlights (`#2 Future .. #20 Rich Homie Quan`) with `curated_roots_catalog.dart` (`#2 T.I. .. #20 Lil Jon`) so debate cards match map rank pills.
