# HipHop Maps — Google Play Production Access Application Kit

> **Target Milestone:** Google Play Closed Testing → **Production Track Graduation**  
> **14-Day Unlock Date:** **December 24, 2026** (`12 of 14` continuous days verified live on Dec 22, 2026)  
> **Companion References:** [CUSTOM_DOMAINS_SETUP.md](./CUSTOM_DOMAINS_SETUP.md) · [STORE_LISTING_KIT.md](./STORE_LISTING_KIT.md) · [APP_STORE_COMPLIANCE.md](./APP_STORE_COMPLIANCE.md) · [HIPHOP_MAPS_APPDISTRO_V12_RELEASE.md](./HIPHOP_MAPS_APPDISTRO_V12_RELEASE.md)

---

## 0. Verified Application Snapshot (Ground-Truth Metadata)

| Field | Verified Value |
| :--- | :--- |
| **App Name** | **HipHop Maps** *(rebranded from early alpha `Crime Maps`; Default store listing submitted Dec 22, 2026)* |
| **Android Package Name** | `com.crimemaps.crime_maps` |
| **Google Play App ID** | `4972632198261277290` |
| **Developer Account ID** | `6782521364678333368` (`CrimeMaps` account group · Enrolled in **15% Service Fee Tier** · `phillip@crimemapsai.com`) |
| **Firebase / GCP Project (NEVER CHANGE)** | `crimemaps-515702` (`21` live Cloud Functions v2, Firestore `nam5`, Storage `us-east1`, Cloud Vision SafeSearch) |
| **Production Custom Domains & Fallbacks** | **HipHop Maps:** `https://hiphopmaps.com` *(target `hiphopmaps`, fallback `https://crimemaps-515702.web.app`)* · **411 AppStore (AppDistro Protocol):** `https://411appstore.com` *(target `appstore411`, fallback `https://appstore-411.web.app`)* |
| **Active Closed Testing Track** | `Closed testing - Alpha` · **178 countries/regions** · `Policy status: No issues found` (`0` warnings) |
| **Configured Tester Lists** | **19 active Google Account entries** (`Crime Maps Internal Testers` [1] + `Phils App Test Group` [18]) |
| **Opted-In Tester Count & Clock** | **12+ testers continuously opted in** · `12` continuous days verified Dec 22, 2026 → **Unlocks Dec 24, 2026** |
| **Closed Testing Release Velocity** | Continuous iteration across **`1.0.0 (1)` → `1.0.0 (17)`** (Dec 6 – Dec 27, 2026) |
| **Monetization & Store Readiness** | **6 active Play Billing SKUs** (`pro_weekly`, `pro_monthly`, `pro_annual`, `boost_24h_zip`, `boost_7d_city`, `boost_30d_metro`), RevenueCat RTDN (`3/3 Valid credentials`), AdMob (`pub-3688093979456543`, `https://hiphopmaps.com/app-ads.txt` + fallback `https://crimemaps-515702.web.app/app-ads.txt` verified, `3/3` Privacy & Messaging consent flows live) |

---

## 1. 3-Minute Dec 24 Production Submission Runbook

Execute these exact steps on **December 24, 2026** as soon as the 14-day continuous closed-testing timer completes.

### Pre-Flight Check (30 Seconds — Before Clicking Apply)
1. Sign in to **Google Play Console** (`phillip@crimemapsai.com`, Developer Account `6782521364678333368`) and open **HipHop Maps** (`App ID 4972632198261277290`).
2. Open **Policy and programs → Policy status** and confirm **`No issues found`** (`0` active policy tasks), and open **Publishing overview** to confirm no pending unsubmitted draft changes are blocking review.
3. Confirm your latest signed release bundle (`1.0.0 (13)` or `1.0.0 (14)`, built from `build/app/outputs/bundle/release/app-release.aab` with `USE_MOCK_DATA=false` and `jarsigner -verify` → `jar verified.`) is live on **`Testing → Closed testing → Closed testing - Alpha`** *(shipping newer `.aab` builds to Closed Testing never resets the 14-day clock and queues the build for 1-click Production promotion)*.

### Step 1 — Submit the "Apply for Access to Production" Questionnaire (90 Seconds)
1. Go to **Dashboard** and locate the **"Apply for access to production"** banner (unlocked once the tracker reads `12+ testers have been opted in for 14 days continuously`).
2. Click **Apply for production**.
3. Copy and paste the exact pre-verified answers from **Section 2** below into **Part 1**, **Part 2**, and **Part 3** (every free-text response is strictly verified under Google Play's **300-character limit**).
4. Click **Apply / Submit**.
5. **Hold Rule During Google Review ( typically 24–72 hours):** Keep `Closed testing - Alpha` active and do **not** remove tester email lists or instruct testers to uninstall until Google Play emails **"Congratulations! Your app has been granted Google Play production access."**

### Step 2 — Promote the Latest Verified Build to `Production` (45 Seconds — Upon Approval)
1. Once Production access is granted, navigate to **Test and release → Testing → Closed testing → Manage track (`Closed testing - Alpha`)**.
2. On the latest active release (`1.0.0 (14)` or `1.0.0 (13)`), click **Promote release → Production** *(or go to **Test and release → Production → Create new release → Add from library** and pick the latest verified `versionCode`)*.
3. Confirm **Countries / regions** includes all **178 countries/regions**.
4. Paste the verified **Production Launch Release Notes (`468 / 500 chars` LF · `473 / 500 chars` CRLF)** below into `<en-US> ... </en-US>`:

```text
HipHop Maps v1.0.0 (17) — Official Production Launch:
• Two-Tab Dark Map: switch between HipHop & Crime with zero overlap
• Top 10 Cities (ATL, NYC, CHI, LA, DET, MEM, HOU, DAL, MIA, PHL): 600 ranked Rappers, DJs & Producers (100% verified photos)
• 164 Culture Spots, 130 Memorials, HipHop Family Tree & Bookmarks
• 100%-owned Indie Streams + 411 AppStore (411appstore.com) chat cards
• 30 official open-data portals, Presumed Innocent, 45-day TTL & 100% free removal
```

5. Set rollout to **100% Full Rollout**, click **Next → Save and publish**, and confirm submission in **Publishing overview**.

### Step 3 — Day-1 Google AdMob Store Linking, Custom Domain Sync & Full Ad-Serving Unlock (30 Seconds — Once Play URL Goes Live)
1. Confirm `https://play.google.com/store/apps/details?id=com.crimemaps.crime_maps` resolves publicly (`HTTP 200`) in an incognito browser tab.
2. Once `https://hiphopmaps.com` SSL is Active (see [CUSTOM_DOMAINS_SETUP.md](./CUSTOM_DOMAINS_SETUP.md)), update Play Console **Store settings → Website** (`https://hiphopmaps.com`), **Privacy Policy** (`https://hiphopmaps.com/privacy.html`), and **Account Deletion** (`https://hiphopmaps.com/removal.html`).
3. Open **Google AdMob Console** (`https://admob.google.com/v2/home` · Publisher `pub-3688093979456543`).
4. Go to **Apps → HipHop Maps (Android) → App settings → App store details → Add store** (Link to Google Play).
5. Search **`com.crimemaps.crime_maps`**, select **HipHop Maps**, and click **Link store / Save**.
   - *Impact:* Pairs immediately with `https://hiphopmaps.com/app-ads.txt` (and live Firebase fallback `https://crimemaps-515702.web.app/app-ads.txt`) plus active `3/3` Privacy & Messaging consent flows (US State Regulations, GDPR, iOS ATT) to trigger AdMob's automatic store verification and **remove the pre-store *Limited ad serving* cap** across all active Android units (Banner, Rewarded 3D Peek, Transition Interstitial, App Open, Feed Native).

### Step 4 — Day-1 Production Signing Certificate Check (Optional 30-Second Sanity Check)
- In Play Console → **Test and release → Setup → App signing**, confirm Google Play's **App signing key certificate** (`SHA-1` and `SHA-256`) is registered on Firebase Android app `1:864680228535:android:763df22703a56cfa757f32` (and in GCP `Maps Platform API Key` Android restrictions if package+SHA restrictions are enabled) alongside the local upload keystore SHA-1 (`26:A4:B0:0A:37:BD:D5:D3:2A:E4:0D:29:79:9A:55:21:F2:49:C9:FD`). This guarantees Google Sign-In, Play Integrity App Check, and Google Maps tiles work seamlessly on Play-distributed installs.

---

## 2. Copy-Paste Answers for Every Google Play Production Access Question

> **Character-Limit Guarantee:** Google Play Console enforces a strict **300-character maximum** (including spaces and punctuation) on free-text questionnaire boxes. Every single copy-paste block below is pure single-line ASCII verified between **264 and 283 characters** so zero text is ever clipped when pasting.

---

### Part 1: About Your Closed Test

#### Q1.1 — How did you recruit users for your closed test?
*(Play prompt: "How did you recruit users for your closed test? For example, did you ask friends and family, or use a paid testing provider?")*  
**Verified Length: `283 / 300 characters`**
```text
Direct outreach (zero paid farms) to hip-hop fans, indie artists & urban commuters in our personal and creator network. Configured 19 active Google accounts across 2 Play lists using a 30s demo trailer & opt-in guide; 12+ real testers stayed continuously opted in across all 14 days.
```

#### Q1.2 — How easy was it to recruit testers for your app?
*(Play prompt: "How easy was it to recruit testers for your app?" — Multiple-choice selection + optional follow-up text)*
- **Select Multiple-Choice Option:** **`Neither difficult nor easy`** *(authentic & balanced; `Easy` is also acceptable if no follow-up box is displayed)*
- **If Play Console displays an accompanying explanation box (`264 / 300 characters`):**
```text
Interest from hip-hop fans and indie artists was high, though confirming each invitee opted in with an active Google Play account email (replacing non-Google addresses) and kept builds installed continuously across all 14 days required hands-on personal follow-up.
```

#### Q1.3 — Describe the engagement you received from testers during your closed test
*(Play prompt: "Describe the engagement you received from testers during your closed test" / "Did testers engage with all features of your app in a way you'd expect real users to in production?")*  
**Verified Length: `265 / 300 characters`**
```text
12+ testers actively used 16+ builds (v1.0.0+1 to +17), testing Top 10 Hip-Hop Cities, Top 20 Rapper/DJ/Producer & Memorial pins, 164 Spots, 30s previews, Creator Portal .m4a/SafeSearch uploads, 411 AppStore shares & the Crime/Camera tab like live production users.
```

---

### Part 2: About Your App / Production Readiness

#### Q2.1 — Who is the target audience for your app?
*(Play prompt: "Who is the target audience for your app or game? Describe your intended users as specifically as possible.")*  
**Verified Length: `265 / 300 characters`**
```text
Hip-hop music fans, cultural travelers, indie rappers/podcasters publishing 100%-owned local tracks, and daily commuters (ages 18+) across major U.S. metros exploring neighborhood music roots, studios, landmarks, memorials, and official open-data civic safety maps.
```

#### Q2.2 — How does your app provide value to users / what makes it unique?
*(Play prompt: "Describe how your app or game provides value to users" / "What is your value proposition or what makes your app unique?")*  
**Verified Length: `270 / 300 characters`**
```text
Maps America's Top 10 Hip-Hop Cities on a dark car-nav UI: 600 ranked Rappers, DJs & Producers, 1920s-present HipHop Family Tree, 164 Culture Spots, 130 Memorials, 100%-owned Indie Streams, 411 AppStore chat cards & an isolated Crime/Camera tab from 30 official portals.
```

#### Q2.3 — Expected first-year installs & production update cadence
*(Play prompt: "How many installs do you expect your app to have in its first year?" [Dropdown] + Update management)*
- **Select Dropdown Range:** **`10,000 – 100,000`** *(credible Year-1 growth driven by indie creator uploads, Top 20 city debate shares, and zero-install 411 AppStore messenger previews without triggering unrealistic `1M+` new-account skepticism; select `1,000 – 10,000` only if you prefer a conservative baseline)*
- **If Play Console prompts for your expected update & rollout plan (`272 / 300 characters`):**
```text
Biweekly releases and 24h hotfixes gated by GitHub Actions CI (259+ Flutter & 104+ Cloud Functions tests, 0 static analysis issues), staged Google Play rollouts (20%->50%->100%), automated 15-min Cloud Functions v2 feed checks, and daily Android Vitals crash/ANR tracking.
```

#### Q2.4 — Quality assurance, stability & crash/policy monitoring
*(Play prompt: "How do you test and monitor app quality, stability, and crashes?" — if shown separately under Production Readiness)*  
**Verified Length: `269 / 300 characters`**
```text
3-job CI gate (0-issue flutter analyze, 259+ Flutter & 104+ Jest tests, secret/policy scan), Android 15 (SDK 36) validation, Cloud Vision SafeSearch + UGC Report/Block moderation, 21 Gen2 Cloud Functions health checks, and 0 crashes/ANRs in Play Console Android Vitals.
```

---

### Part 3: Feedback & Changes Made During Closed Testing

#### Q3.1 — Provide a summary of the feedback you received from testers (and how it was collected)
*(Play prompt: "Provide a summary of the feedback that you received from testers. Include how you collected the feedback.")*  
**Verified Length: `279 / 300 characters`**
```text
Collected via email (phillip@crimemapsai.com), group chat with Phils App Test Group & in-app prompts. Testers asked to: 1) fix Android .m4a audio uploads & screen cover art, 2) fix missing portraits/mugshots, 3) declutter pins into HipHop vs Crime tabs, 4) clarify feature names.
```

#### Q3.2 — What changes did you make to your app based on closed testing feedback?
*(Play prompt: "What changes did you make to your app or game based on what you learned during your closed test?")*  
**Verified Length: `269 / 300 characters`**
```text
Shipped 16+ builds (v1.0.0+1 to +17): fixed .m4a uploads & added Vision SafeSearch; built SSRF-safe proxy + 100% portraits (600 Rappers/DJs/Producers, 130 memorials); decluttered to Top 10 Cities, HipHop|Crime tabs, 164 Spots & hiphopmaps.com / 411appstore.com domains.
```

#### Q3.3 — How did you decide that your app is ready for production?
*(Play prompt: "How did you determine that your app or game is ready for production?")*  
**Verified Length: `274 / 300 characters`**
```text
All tester-reported .m4a, portrait & map-clutter bugs fixed across 16+ builds; 12+ testers completed 14 days with 0 Play Vitals crashes/ANRs & 0 policy warnings; 259+ Flutter & 104+ backend tests pass; all 6 Play SKUs, AdMob consent, SafeSearch & free removal verified live.
```

---

## 3. Closed-Testing Evidence Ledger (Audit Trail Behind Our Answers)

If Google Play Trust & Safety ever sends a manual follow-up inquiry, every statement in Section 2 maps directly to shipped releases and commits on `main`:

| Release | Date (2026) | Tester Feedback Addressed & Verified Deliverable |
| :--- | :--- | :--- |
| **`1.0.0 (1)–(3)`** | Dec 6 – Dec 7 | Resolved Play `Misleading Claims` store listing notice (**Submission #2 approved Dec 6**); added prominent Non-Government Disclaimer + **24 official open-data URLs**; launched `mugshotPhotoProxy` (`ACAO: *`, SSRF-safe) + retry cache fix. |
| **`1.0.0 (4)`** | Dec 8 | Hardened RevenueCat Play Billing (`0` free-Pro cancel leaks), live consumable Creator Boosts (`activateTrackBoost` + `revenueCatWebhook`), Pro Maps COGS gating, and non-HUD AdMob placement (`0` ads on driving HUD or Free Record Removal). |
| **`1.0.0 (5)`** | Dec 10 | Fixed Android `DocumentsProvider` greyed-out **`.m4a` Creator Portal audio uploads** (`FileType.audio` + MIME normalization across `storage.rules` & `onTrackUploaded`); shipped **Live Pins** community threads, 30s auto-fade, and Interest Onboarding. |
| **`1.0.0 (6)`** | Dec 10 | Shipped **UGC Report & Block** (`content_reports` + `users/{uid}/blocked_users` + local Hive sync) on every Live Pin and comment, plus dedicated `/creators` Web portal. |
| **`1.0.0 (7)–(8)`** | Dec 12 | Eliminated multi-pin viewport clutter via chronological newest-to-oldest **Hero Pins**, TikTok-style `VerticalPinFeedSheet` overscroll handoff, and street-level **Exact Location Focus**. |
| **`1.0.0 (9)`** | Dec 13 | Added automated **Google Cloud Vision SafeSearch** cover-art screening (`screenCoverImage` + `onTrackUploaded`), locked **`NO-NUDITY FILTER ON`** Creator Portal certification, and clean generic cover fallback. |
| **`1.0.0 (10)`** | Dec 13 | Activated full policy-compliant AdMob engine (Banner, Rewarded 3D Peek, Transition Interstitial [3-min cap], App Open [4-min cooldown]) with `3/3` Privacy & Messaging consent flows and `app-ads.txt` verification. |
| **`1.0.0 (11)–(12)`** | Dec 20 – Dec 22 | Rebranded to **HipHop Maps**; focused strictly on **Top 10 Hip-Hop Cities** (`200` Top 20 Rappers, `164` Culture Spots, `129` Memorials); added zero-bleed **`HipHop | Crime` two-tab switcher**; renamed `Roots & Streams` → **`HipHop Family Tree`** and `Wristband` → **`Bookmarks`**; launched **AppDistro** messenger cards. |
| **`1.0.0 (13)–(14)`** | Dec 22 – Dec 24 | Verified **100% real artist & memorial portraits** (`282/282` artists, `200/200` Top 20 Rappers, `130/130` memorials via CORS-open CDN + allowlisted proxy), Top 20 Debate viral sharing, B2B Culture Spot sponsorship inquiries, and Default Store Listing rebrand to **HipHop Maps**. |
| **`1.0.0 (15)–(16)`** | Dec 24 | Expanded to **200 Top 20 DJs** and **200 Top 20 Producers** (`600` total ranked city icons with 100% direct-GET verified portraits), **Claim Your Glowing Pin** DJ/Producer flows, **3-Way Debate Cards** (`Rappers | DJs | Producers`), and **10-city live official arrests & verified mugshots** (`30` official portals, Florida `$5k/day` permanent tombstone shield, Crime Tab Mugshots-Only filter & 15m sync). |
| **`1.0.0 (17)`** | Dec 27 | Launched multi-site Firebase Hosting custom domains **`https://hiphopmaps.com`** (target `hiphopmaps`, fallback `crimemaps-515702.web.app`) and **`https://411appstore.com`** (**411 AppStore**, powered by AppDistro protocol, target `appstore411`, fallback `appstore-411.web.app`) while preserving all hidden technical IDs (`com.crimemaps.crime_maps`, `com.crimemaps.crimeMaps`, `crimemaps-515702`). |

---

## 4. Common Google Play Production Rejection Traps & How This Kit Avoids Every One

| # | Common Google Play Rejection Trap | Why Other Apps Get Rejected | How HipHop Maps Avoids It 100% |
| :--- | :--- | :--- | :--- |
| **1** | **Zero Release Iteration ("Set-and-Forget 14-Day Wait")** | Developers upload `versionCode 1`, wait 14 days with zero updates, and claim "testers found no bugs." Reviewers flag the closed test as superficial and require another 14-day cycle. | Shipped **13+ signed releases (`1.0.0 (1)` → `(13)/(14)`)** throughout the closed test, directly addressing `.m4a` uploads, portrait CORS, map clutter, photo moderation, and naming clarity. |
| **2** | **Paid Testing Farms or Premature Tester Drop-Off During Review** | Paid tester rings never exercise core flows or uninstall on Day 14 while Google's 24–72h Production review is still pending, dropping opted-in testers below 12. | Recruited **19 real Google accounts** (`12+` continuously opted in with headroom), exercised 20 live Cloud Functions, and enforced the **Step 1.5 Hold Rule** keeping `Closed testing - Alpha` untouched until Production approval lands. |
| **3** | **Generic Boilerplate Questionnaire Answers** | Vague statements (*"Friends tested the UI and everything worked great"*) fail manual Production Access review criteria. | Every `<= 300`-char response names concrete technical bugs, exact build numbers, feature modules, test counts (`217+` Flutter / `88+` Jest), and Android Vitals stability (`0` crashes / `0` ANRs). |
| **4** | **`Misleading Claims` / Government Impersonation Policy** | Mapping municipal police/booking open data without a prominent non-government disclaimer and direct official source links triggers store rejection. | Already resolved & Play-approved (**Submission #2, Dec 6, 2026**): top-line **Non-Government Disclaimer** + all **24 official public open-data URLs** mirrored across Play Store Full Description, in-app `☰` **Data Sources & Disclaimer** dialog, and `hosting/index.html`. |
| **5** | **Incomplete UGC Moderation (Audio, Cover Photos & Comments)** | Apps allowing user comments or creator uploads without reporting, user-blocking, and explicit-image filtering get rejected under Google Play's UGC policy. | Enforces `⋮` **Report** & **Block User** on every Live Pin and comment (`1.0.0+6`), synchronous + server-side **Cloud Vision SafeSearch** no-nudity cover screening (`1.0.0+9`), **100% Indie Ownership Warranty**, and 1-tap **DMCA Safe Harbor** takedowns. |
| **6** | **Data Safety, Account Deletion, or Manifest Permission Drift** | Collecting phone numbers or Ad IDs without declaring them in Data Safety, missing web account deletion, or leaving unused background location permissions in `AndroidManifest.xml`. | Unused `ACCESS_BACKGROUND_LOCATION` & `FOREGROUND_SERVICE_LOCATION` permissions stripped; optional creator **Phone number** & AdMob `AD_ID` declared in Play Data Safety (**Submission #4**); both in-app **Delete Account Permanently** and `https://hiphopmaps.com/removal.html` (fallback `https://crimemaps-515702.web.app/removal.html`) live (`HTTP 200`). |
| **7** | **Public Record Extortion / Civic Camera Framing Violations** | Paywalling or placing ads on arrest record removal, retaining bookings indefinitely, pinning private homes, or violating Apple Guideline 1.4.4 / Play Deceptive Behavior civic framing rules. | Mandatory **Presumed Innocent** disclaimer, automatic **45-day Firestore TTL**, **100% Free Record Removal (`REMOVAL_REQUEST_FEE = 0`, zero login, zero ads)** syncing across `incidents` & `live_pins`, 3-layer residential anti-doxxing, and automated CI compliance scans. |
| **8** | **Day-1 Production Signing Key & AdMob Store-Link Blind Spots** | Play App Signing re-signs Production builds with Google's signing key (breaking OAuth/Maps if only upload SHA-1 is registered), while unlinked AdMob apps stay under *Limited ad serving*. | Runbook **Step 3** links `com.crimemaps.crime_maps` in AdMob on Day 1 (pairing with live `/app-ads.txt` & `3/3` consent flows), and **Step 4** verifies Play App Signing SHA-1/SHA-256 parity in Firebase & GCP. |
