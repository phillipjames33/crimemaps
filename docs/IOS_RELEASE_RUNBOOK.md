# HipHop Maps — iOS App Store & TestFlight Release Runbook

Concise founder checklist to ship **HipHop Maps** *(iOS Bundle ID `com.crimemaps.crimeMaps` — NEVER change this hidden technical identifier)* to TestFlight and the Apple App Store directly from Windows using GitHub Actions macOS runners (`.github/workflows/ios-build.yml`).

- **Display Name:** `HipHop Maps` *(formerly early alpha `Crime Maps`)*
- **iOS Bundle Identifier (NEVER CHANGE):** `com.crimemaps.crimeMaps`
- **Minimum iOS Target:** `15.0` (Flutter `3.38.5`)
- **Firebase Project (NEVER CHANGE):** `crimemaps-515702`
- **Primary Web & Legal Portal:** `https://hiphopmaps.com/` *(Firebase fallback/staging: `https://crimemaps-515702.web.app/`)*
- **411 AppStore (AppDistro Protocol):** `https://411appstore.com/` *(Firebase fallback/staging: `https://appstore-411.web.app/`)*
- **Support / Compliance Email:** `phillip@crimemapsai.com`

---

## 1. Apple Developer Portal Capabilities (`com.crimemaps.crimeMaps`)

Open **Apple Developer → Certificates, Identifiers & Profiles → Identifiers → `com.crimemaps.crimeMaps`**:

- [ ] **Push Notifications:** Enabled (required for FCM geo/city/state safety alert topics; matches `aps-environment` in `ios/Runner/Runner.entitlements`).
- [ ] **Sign in with Apple:** Enabled as **Primary App ID** (required by Apple Guideline 4.8 alongside Google Sign-In; matches `com.apple.developer.applesignin` in `ios/Runner/Runner.entitlements`).
- [ ] **In-App Purchase:** Enabled (required for Pro subscriptions & Artist Geo-Boost consumables).
- [ ] **Distribution Certificate:** Create an **Apple Distribution** certificate and export it as a password-protected `.p12` file.
- [ ] **Provisioning Profile:** Create an **App Store Connect** distribution profile bound to `com.crimemaps.crimeMaps` and your Apple Distribution certificate, then download the `.mobileprovision` file.

---

## 2. Enroll in Apple's 15% Small Business Program (Do Before First Sale)

- [ ] Enroll at `https://developer.apple.com/app-store/small-business-program/` to cut Apple's commission from **30% → 15%** on up to **$1,000,000/year** in proceeds.
- [ ] Confirm **App Store Connect → Business → Paid Applications Agreement**, tax forms (`W-9`), and banking details are **Active**.

---

## 3. App Store Connect — Create All 5 In-App Purchase SKUs & Connect RevenueCat

Open **App Store Connect → My Apps → Crime Maps (`com.crimemaps.crimeMaps`) → Monetization**:

### A. Auto-Renewable Subscriptions (Subscription Group: `Crime Maps Pro`)

| Product ID | Type | Reference Name | Price (USD) | Notes |
|---|---|---|---|---|
| `pro_monthly` | Auto-Renewable (1 Month) | Crime Maps Pro Monthly | `$6.99/mo` | Maps to RevenueCat `$rc_monthly` / `pro` entitlement |
| `pro_annual` | Auto-Renewable (1 Year) | Crime Maps Pro Annual | `$49.99/yr` | Maps to RevenueCat `$rc_annual` / `pro` entitlement (optional 7-Day Free Trial introductory offer) |
| `pro_weekly` *(optional)* | Auto-Renewable (1 Week) | Crime Maps Pro Weekly | `$3.49/wk` | Gracefully surfaced in `PaywallScreen` if added to RevenueCat Offerings |

### B. Consumable One-Time Products (Indie Stream/Podcast Artist Geo-Boosts)

| Product ID | Type | Reference Name | Price (USD) |
|---|---|---|---|
| `boost_24h_zip` | Consumable | 24-Hour Zip Code Boost | `$4.99` |
| `boost_7d_city` | Consumable | 7-Day Citywide Boost | `$19.99` |
| `boost_30d_metro` | Consumable | 30-Day Metro Feature Boost | `$49.99` |

### C. Connect App Store Connect to RevenueCat

- [ ] In **App Store Connect → Users and Access → Integrations → In-App Purchase**, generate an **In-App Purchase Key (`.p8`)** and note its **Key ID** and **Issuer ID**.
- [ ] In **RevenueCat → Project → Apps → + New → Apple App Store**:
  - Bundle ID: `com.crimemaps.crimeMaps`
  - Upload the **In-App Purchase `.p8` key** (plus optional App-Specific Shared Secret).
  - Copy RevenueCat's **Apple Server-to-Server Notifications V2 URL** into **App Store Connect → App Information → App Store Server Notifications** (Production & Sandbox).
- [ ] Import all 5 products (`pro_monthly`, `pro_annual`, `boost_24h_zip`, `boost_7d_city`, `boost_30d_metro`) into RevenueCat, attach `pro_monthly` + `pro_annual` to the `pro` entitlement and `default` offering, and copy the **RevenueCat Apple App Store Public SDK Key** for GitHub Secrets (`REVENUECAT_IOS_KEY`).

---

## 4. Upload APNs `.p8` Key to Firebase Cloud Messaging

- [ ] Open **Apple Developer → Certificates, Identifiers & Profiles → Keys → +**
- [ ] Name: `Crime Maps APNs Key`, check **Apple Push Notifications service (APNs)** → Register → **Download `.p8`** (one-time download — store safely outside Git) and record the **Key ID** and **Team ID**.
- [ ] Open **Firebase Console (`crimemaps-515702`) → Project Settings → Cloud Messaging → Apple app configuration (`com.crimemaps.crimeMaps`) → APNs Authentication Key → Upload** the `.p8` file with Key ID & Team ID.

---

## 5. Enable Sign in with Apple in Firebase Authentication

- [ ] Open **Firebase Console (`crimemaps-515702`) → Authentication → Sign-in method → Add new provider → Apple → Enable → Save**.
  - Native iOS Sign in with Apple uses your Bundle ID (`com.crimemaps.crimeMaps`) directly and requires **no** OAuth Services ID or private key unless you later enable Apple Sign-In on Web or Android.
- [ ] Confirm **Google** sign-in provider is also enabled and that your iOS app's `REVERSED_CLIENT_ID` from `GoogleService-Info.plist` is stored in GitHub Secret `GOOGLE_REVERSED_CLIENT_ID` (injected into `Info.plist` `CFBundleURLTypes` via `Secrets.xcconfig`).

---

## 6. Configure GitHub Secrets & Run Cloud macOS `.ipa` / TestFlight Builds

Open **GitHub Repository → Settings → Secrets and variables → Actions → New repository secret**:

### Required for `unsigned_verify` (Optional — runs with safe defaults even with 0 secrets)
Zero secrets required to verify that Flutter + CocoaPods + Xcode compile cleanly on `macos-latest` (`flutter build ios --release --no-codesign`).

### Required for `signed_ipa` (Signed `.ipa` Artifact)

| Secret Name | Source / Value |
|---|---|
| `GOOGLE_SERVICE_INFO_PLIST_BASE64` | Base64 of `ios/Runner/GoogleService-Info.plist` from Firebase Console |
| `GOOGLE_REVERSED_CLIENT_ID` | `REVERSED_CLIENT_ID` value from `GoogleService-Info.plist` (`com.googleusercontent.apps.<id>`) |
| `GOOGLE_MAPS_API_KEY` | iOS-restricted Google Maps SDK key (`com.crimemaps.crimeMaps`) |
| `GOOGLE_MAPS_MAP_ID` | Google Maps Cloud Map ID (optional) |
| `ADMOB_IOS_APP_ID` | Production AdMob iOS App ID (`ca-app-pub-...~...`) |
| `ADMOB_IOS_BANNER_UNIT_ID` | Production AdMob iOS Banner Ad Unit ID |
| `ADMOB_IOS_REWARDED_UNIT_ID` | Optional Production AdMob iOS Rewarded Video Ad Unit ID (3D Flyover peek) |
| `REVENUECAT_IOS_KEY` | RevenueCat Apple App Store Public SDK Key |
| `APPLE_TEAM_ID` | 10-character Apple Developer Team ID |
| `APPLE_BUILD_CERTIFICATE_BASE64` | Base64 of Apple Distribution `.p12` certificate |
| `APPLE_P12_PASSWORD` | Export password for the `.p12` file |
| `APPLE_PROVISIONING_PROFILE_BASE64` | Base64 of App Store `.mobileprovision` file |
| `APPLE_KEYCHAIN_PASSWORD` | Random string used for the ephemeral CI keychain |

### Additional Secrets for `testflight` (Auto-Upload to App Store Connect)

| Secret Name | Source / Value |
|---|---|
| `ASC_API_KEY_ID` | App Store Connect API Key ID (App Manager role) |
| `ASC_ISSUER_ID` | App Store Connect Issuer UUID |
| `ASC_API_KEY_P8_BASE64` | Base64 of `AuthKey_<ID>.p8` |

### Windows PowerShell Base64 Helper (Copy-Paste Locally, Never Commit)

```powershell
# Encode any binary/plist/p12/p8 file to clipboard for GitHub Secrets (does not print to terminal):
[Convert]::ToBase64String([IO.File]::ReadAllBytes("C:\path\to\file")) | Set-Clipboard
```

### Triggering a Build

1. Open **GitHub → Actions → `iOS Release Build & TestFlight` → Run workflow**.
2. Choose `build_mode`:
   - `unsigned_verify`: Fast macOS compilation + CocoaPods + plist lint check (zero Apple certs needed).
   - `signed_ipa`: Produces a downloadable signed `crime-maps-ios-ipa` artifact (14-day retention).
   - `testflight`: Builds the signed `.ipa`, saves the artifact, and uploads straight to **App Store Connect → TestFlight**.

---

## 7. App Store Connect Metadata, Privacy & Copy-Paste Apple Review Notes

### Store Metadata & Privacy Quick Reference
- **Support & Marketing URL:** `https://hiphopmaps.com/` *(Firebase fallback: `https://crimemaps-515702.web.app/`)*
- **Privacy Policy URL:** `https://hiphopmaps.com/privacy.html`
- **Terms of Service & DMCA URL:** `https://hiphopmaps.com/terms.html`
- **Account & Record Removal URL:** `https://hiphopmaps.com/removal.html`
- **411 AppStore Messenger Distribution Portal (AppDistro Protocol):** `https://411appstore.com/` *(Firebase fallback: `https://appstore-411.web.app/`)*
- **Export Compliance:** `ITSAppUsesNonExemptEncryption = false` (already set in `Info.plist`; standard OS HTTPS/TLS only).
- **App Tracking Transparency (ATT):** iOS AdMob requests default to `nonPersonalizedAds: true` so the app complies cleanly with ATT without requiring an intrusive pre-launch tracking prompt; `NSUserTrackingUsageDescription` is included as a safe fallback.
- **Non-Government Disclaimer:** HipHop Maps is an independent private application and is **not affiliated with, endorsed by, or representing any government or law enforcement agency**. All public safety data is sourced from 30 official public open-data portals listed in the in-app drawer and `https://hiphopmaps.com/` (fallback `https://crimemaps-515702.web.app/`).

### Copy-Paste App Review Notes (App Store Connect → App Review Information → Notes)

> **1. Guideline 1.4.4 — Civic Camera Transparency (Not Law Enforcement Evasion):**
> HipHop Maps includes a **Civic Camera Transparency & Privacy Awareness** layer on its isolated Crime tab mapping publicly documented civic infrastructure cameras (municipal ALPR/Flock poles, DOT traffic cameras, public intersection safety cameras) from open civic datasets (OpenStreetMap / DeFlock) and moderated community contributions. This layer is strictly for civic transparency, public data mapping, and personal privacy awareness—never for interfering with or circumventing law enforcement or traffic controls. Private residential camera street-address pinning is strictly blocked across UI, Firestore rules, and backend ingestion.
>
> **2. Guideline 1.2 — User-Generated Content (UGC) Moderation, Report & Block:**
> Community Live Pins and pin comments include one-tap **Report Content** and **Block User** actions directly on every pin and comment. Blocking immediately hides all content from the blocked user locally and persists the block record; reports are queued in `content_reports` for moderation within 24 hours. Indie Stream/Podcast uploads require 100% master/publishing ownership attestation with an electronic signature, automated Google Cloud Vision SafeSearch no-nudity cover screening, and include a one-click **Report Copyright Infringement (DMCA)** takedown that immediately hides flagged streams.
>
> **3. Guideline 3.1.2(c) — Subscriptions & Free Public Safety Features:**
> `PaywallScreen` clearly displays pricing, billing period, auto-renewal cancellation terms, **Restore Purchases**, **Terms of Service**, **Privacy Policy**, and **Free Record Removal** links. Standard map viewing, external Maps/Street View handoffs, and **100% Free Record Removal / Expungement** (with visible *"Presumed Innocent"* disclaimer and automatic 45-day Firestore TTL) are always free and ad-free.
>
> **4. Guideline 4.8 — Sign in with Apple:**
> Because optional Google Sign-In is offered (for saving preferences, posting Live Pins, or creator uploads), **Sign in with Apple** is enabled (`com.apple.developer.applesignin`) and presented with equivalent prominence inside the Account sheet. Guest browsing requires no sign-in.
>
> **5. Guideline 5.1.1(v) — In-App Permanent Account Deletion:**
> Signed-in users can permanently delete their Firebase Auth account and `users/{uid}` Firestore profile directly inside the app via **Account → Delete Account Permanently** (with confirmation dialog), or on the web at `https://hiphopmaps.com/removal.html` (fallback `https://crimemaps-515702.web.app/removal.html`).
