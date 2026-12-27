# Custom Domains Setup Runbook — `hiphopmaps.com` & `411appstore.com`

> **5-Minute Founder Runbook** for connecting both production custom domains to **Firebase Hosting** inside project **`crimemaps-515702`** (Project Number `864680228535`), verifying HTTPS/SSL activation, and syncing **Google Play Console** + **Google AdMob** with zero downtime.

---

## 0. Dual-Site Firebase Hosting Architecture

Both domains live inside the same Firebase project (`crimemaps-515702`) using Firebase Hosting **multi-site targets** defined in [`.firebaserc`](../.firebaserc) and [`firebase.json`](../firebase.json):

| Custom Domain | `www` Redirect | Firebase Hosting Site ID | Hosting Target | Public Dir | Live Firebase Fallback / Staging Origin | Primary Role |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **`https://hiphopmaps.com`** | `www.hiphopmaps.com` → `hiphopmaps.com` | **`crimemaps-515702`** *(default site)* | `hiphopmaps` | `hosting/` | `https://crimemaps-515702.web.app` | **HipHop Maps** flagship web app (`/app/`), Creator Portal (`/creators`), 30s Trailer (`/trailer.html`), Legal & Free Removal (`/privacy.html`, `/terms.html`, `/removal.html`), `app-ads.txt`, Live Pins (`/p/<id>`), Family Tree trails (`/trail/<id>`) |
| **`https://411appstore.com`** | `www.411appstore.com` → `411appstore.com` | **`appstore-411`** | `appstore411` | `hosting_411/` | `https://appstore-411.web.app` | **411 AppStore** (powered by the AppDistro / CAP protocol): universal messenger app store (`/`), discovery manifest (`/.well-known/chatapp.json`), `< 50 KB` Debate Receipt Micro-Shells (`/d/hiphop-maps/...`), dynamic `1200x630` OG PNGs (`/api/og/appdistro/...`), developer submit API (`/api/appdistro/submit`) |

**Multi-site deploy commands (Windows PowerShell 5.1):**
```powershell
# Deploy both sites together:
firebase deploy --only hosting --project crimemaps-515702

# Or deploy one site independently:
firebase deploy --only hosting:hiphopmaps --project crimemaps-515702
firebase deploy --only hosting:appstore411 --project crimemaps-515702
```

> [!TIP]
> **Zero-Downtime Design:** Both Firebase fallback origins (`https://crimemaps-515702.web.app` and `https://appstore-411.web.app`) stay live permanently. All internal web portal links and API fetches use relative paths, and the native mobile `AppEnv.mugshotPhotoProxyUrl` defaults to the Firebase CDN fallback so live Android/iOS builds never break while DNS propagates.

---

## 1. Step-by-Step Firebase Console Click-Path (~2 Minutes)

Open the Firebase Hosting dashboard for **`crimemaps-515702`**:  
`https://console.firebase.google.com/project/crimemaps-515702/hosting/sites`

### A. Connect `hiphopmaps.com` + `www.hiphopmaps.com` → Site `crimemaps-515702`
1. In the left navigation, click **Build → Hosting**.
2. Select site **`crimemaps-515702`** (target `hiphopmaps`) and click **View** (if on the multi-site list).
3. Click **Add custom domain**.
4. Enter **`hiphopmaps.com`** → click **Continue**.
5. Copy the **TXT ownership verification record** (and/or **A record IPv4 addresses**) Firebase displays. Keep this tab open.
6. Repeat **Add custom domain** for **`www.hiphopmaps.com`**:
   - Check **"Redirect `www.hiphopmaps.com` to an existing website"** → enter **`hiphopmaps.com`** → click **Continue**.
   - Copy the DNS records Firebase displays for `www`.

### B. Connect `411appstore.com` + `www.411appstore.com` → Site `appstore-411`
*(If site `appstore-411` does not appear yet in the Sites list, run `firebase hosting:sites:create appstore-411 --project crimemaps-515702` once in PowerShell and refresh the console.)*
1. Under **Build → Hosting**, select site **`appstore-411`** (target `appstore411`) → click **View**.
2. Click **Add custom domain**.
3. Enter **`411appstore.com`** → click **Continue**.
4. Copy the **TXT verification record** and **A record IPv4 addresses** Firebase displays.
5. Repeat **Add custom domain** for **`www.411appstore.com`**:
   - Check **"Redirect `www.411appstore.com` to an existing website"** → enter **`411appstore.com`** → click **Continue**.
   - Copy the DNS records Firebase displays for `www`.

### C. Authorize Both Domains in Firebase Authentication (30 Seconds)
1. In Firebase Console (`crimemaps-515702`), go to **Build → Authentication → Settings → Authorized domains**.
2. Click **Add domain** and add **`hiphopmaps.com`**.
3. Click **Add domain** and add **`411appstore.com`**.
   - *Why:* Ensures Google Sign-In, Apple Sign-In, and Email Auth work cleanly on `https://hiphopmaps.com/app/` and `/creators` without `auth/unauthorized-domain` errors.

---

## 2. Add DNS Verification & A Records at Your Registrar (~2 Minutes)

Add the exact records shown by Firebase Console at your DNS registrar for **both** `hiphopmaps.com` and `411appstore.com`:

| Record Type | Host / Name | Value / Points To | TTL | Notes |
| :--- | :--- | :--- | :--- | :--- |
| **TXT** | `@` *(root / apex)* | Exact Firebase verification value (`hosting-site=...`) | Auto / 5 min | Required to prove domain ownership before Firebase issues SSL |
| **A** | `@` *(root / apex)* | Exact Firebase IPv4 address(es) shown in Console *(typically `199.36.158.100`)* | Auto / 5 min | **Delete any existing parked/conflicting `@` A or AAAA records first!** |
| **A** *(or CNAME)* | `www` | Exact value shown by Firebase for the `www` redirect domain | Auto / 5 min | Enables automatic HTTPS `301` redirect from `www` → apex |

### Registrar-Specific Notes
- **GoDaddy:**
  1. Go to **My Products → Domains → DNS → DNS Records** for the domain.
  2. Delete GoDaddy's default **Parked** `A` record (`@`) and any default `www` CNAME pointing to `@` before adding Firebase's records.
  3. Add the Firebase **TXT** (`@`) and **A** (`@` and `www`) records with TTL **600 seconds** → **Save**.
- **Namecheap:**
  1. Go to **Domain List → Manage → Advanced DNS**.
  2. Delete any **URL Redirect Record** or **Parking Page** CNAME on `@` / `www`.
  3. Add the Firebase **TXT** (`@`) and **A** (`@` and `www`) records with TTL **1 min** or **Automatic** → click the green checkmark to save.
- **Cloudflare (CRITICAL SSL RULE):**
  1. Go to **DNS → Records** for the domain.
  2. Add the Firebase **TXT** (`@`) and **A** (`@` and `www`) records.
  3. > [!WARNING]
     > **SET CLOUDFLARE PROXY TO "DNS ONLY" (GRAY CLOUD) WHILE FIREBASE PROVISIONS SSL!**  
     > Do **NOT** leave the Orange Cloud ("Proxied") turned on for `@` or `www`. Cloudflare's proxy intercepts Firebase Hosting's ACME/HTTP-01 TLS challenge and will keep your domain stuck in **`Needs setup` / `Pending`** indefinitely. Keeping **DNS Only (Gray Cloud)** permanently is also recommended because Firebase Hosting already serves globally through Fastly/Google Cloud CDN with automatic SSL renewal.

After saving DNS records, return to Firebase Console and click **Verify** / **Finish**. Status progresses from **`Needs setup`** → **`Pending`** (minting TLS certificate, usually **15 minutes to 2 hours**, max 24 hours) → **`Connected`**.

---

## 3. SSL Active & Endpoint Verification Commands (~1 Minute)

Wait until Firebase Console shows **`Connected`** for both `hiphopmaps.com` and `411appstore.com`, then verify DNS + HTTPS `200` responses from your terminal.

### Option A — Windows PowerShell 5.1 (Workspace Default)
```powershell
# 1. Confirm DNS resolves to Firebase Hosting A record
Resolve-DnsName hiphopmaps.com -Type A
Resolve-DnsName 411appstore.com -Type A

# 2. Verify all required HipHop Maps endpoints return HTTP 200
$hipHopUrls = @(
  "https://hiphopmaps.com/",
  "https://hiphopmaps.com/app-ads.txt",
  "https://hiphopmaps.com/privacy.html",
  "https://hiphopmaps.com/terms.html",
  "https://hiphopmaps.com/removal.html",
  "https://hiphopmaps.com/app/",
  "https://hiphopmaps.com/.well-known/assetlinks.json",
  "https://hiphopmaps.com/creators",
  "https://hiphopmaps.com/trailer.html"
)
foreach ($u in $hipHopUrls) {
  $r = Invoke-WebRequest -Uri $u -UseBasicParsing -MaximumRedirection 5
  Write-Host ("{0}  {1}  ({2} bytes)" -f $r.StatusCode, $u, $r.RawContentLength)
}

# 3. Verify all required 411 AppStore endpoints return HTTP 200
$store411Urls = @(
  "https://411appstore.com/",
  "https://411appstore.com/.well-known/chatapp.json",
  "https://411appstore.com/d/hiphop-maps/debate-atlanta",
  "https://411appstore.com/api/og/appdistro/hiphop-maps/debate-atlanta.png",
  "https://411appstore.com/api/appdistro/apps",
  "https://411appstore.com/app-ads.txt"
)
foreach ($u in $store411Urls) {
  $r = Invoke-WebRequest -Uri $u -UseBasicParsing -MaximumRedirection 5
  Write-Host ("{0}  {1}  ({2} bytes)" -f $r.StatusCode, $u, $r.RawContentLength)
}
```

### Option B — `curl` (macOS / Linux / Git Bash)
```bash
# Verify HipHop Maps endpoints
for url in \
  "https://hiphopmaps.com/" \
  "https://hiphopmaps.com/app-ads.txt" \
  "https://hiphopmaps.com/privacy.html" \
  "https://hiphopmaps.com/terms.html" \
  "https://hiphopmaps.com/removal.html" \
  "https://hiphopmaps.com/app/" \
  "https://hiphopmaps.com/.well-known/assetlinks.json"; do
  printf "%s  %s\n" "$(curl -sSL -o /dev/null -w '%{http_code}' "$url")" "$url"
done

# Verify 411 AppStore endpoints
for url in \
  "https://411appstore.com/" \
  "https://411appstore.com/.well-known/chatapp.json" \
  "https://411appstore.com/d/hiphop-maps/debate-atlanta" \
  "https://411appstore.com/api/og/appdistro/hiphop-maps/debate-atlanta.png"; do
  printf "%s  %s\n" "$(curl -sSL -o /dev/null -w '%{http_code}' "$url")" "$url"
done
```

---

## 4. Post-SSL Verification, Store Console & AdMob Checklist

Complete these four checkpoints **only after** both domains display **`Connected`** (SSL Active) in Firebase Hosting:

### Checkpoint 1 — Verify `hiphopmaps.com` Live Endpoints (`HTTP 200`)
- [ ] `https://hiphopmaps.com/app-ads.txt` → `HTTP 200`, body contains exact line: `google.com, pub-3688093979456543, DIRECT, f08c47fec0942fa0`
- [ ] `https://hiphopmaps.com/privacy.html` → `HTTP 200`
- [ ] `https://hiphopmaps.com/terms.html` → `HTTP 200`
- [ ] `https://hiphopmaps.com/removal.html` → `HTTP 200` (100% Free Record Removal & Account Deletion)
- [ ] `https://hiphopmaps.com/app/` → `HTTP 200` (live Flutter Web app loads cleanly with zero console CORS errors)
- [ ] `https://hiphopmaps.com/.well-known/assetlinks.json` → `HTTP 200` (`application/json`, contains `com.crimemaps.crime_maps`)
- [ ] `https://www.hiphopmaps.com/` → `301` redirect to `https://hiphopmaps.com/`

### Checkpoint 2 — Verify `411appstore.com` Live Endpoints (`HTTP 200`)
- [ ] `https://411appstore.com/` → `HTTP 200` (**411 AppStore** flagship portal + interactive 3-Way Top 20 Debate Launcher)
- [ ] `https://411appstore.com/.well-known/chatapp.json` → `HTTP 200` (`application/json`, `platform: "411 AppStore"`, Flagship App #1 `hiphop-maps`)
- [ ] `https://411appstore.com/d/hiphop-maps/debate-atlanta` → `HTTP 200` (`text/html`, `< 50 KB` Micro-Shell)
- [ ] `https://411appstore.com/api/og/appdistro/hiphop-maps/debate-atlanta.png` → `HTTP 200` (`image/png`, `1200x630` Debate OG card)
- [ ] `https://www.411appstore.com/` → `301` redirect to `https://411appstore.com/`

### Checkpoint 3 — Update Google Play Console, Apple App Store Connect & Verify AdMob `app-ads.txt`
1. **Google Play Console** (`phillip@crimemapsai.com` · Account `6782521364678333368` · App ID `4972632198261277290`):
   - [ ] **Grow users → Store presence → Store settings → Website:** set to **`https://hiphopmaps.com`** *(this is the developer website URL AdMob crawls for `/app-ads.txt`!)*.
   - [ ] **Policy and programs → App content → Privacy policy:** set to **`https://hiphopmaps.com/privacy.html`**.
   - [ ] **Policy and programs → App content → Data safety → Account deletion URL:** set to **`https://hiphopmaps.com/removal.html`**.
   - [ ] Submit changes via **Publishing overview** (updating Store settings / Privacy / Account deletion URLs does **not** reset the 14-day Closed Testing clock).
2. **Google AdMob Console** (`https://admob.google.com/v2/home` · Publisher `pub-3688093979456543`):
   - [ ] Open **Apps → View all apps → `app-ads.txt` tab**.
   - [ ] After Play Console publishes the `https://hiphopmaps.com` Website update, wait up to 24 hours and confirm **HipHop Maps** shows **`app-ads.txt` verified (green checkmark)** on `hiphopmaps.com/app-ads.txt`.
   - [ ] Keep `https://crimemaps-515702.web.app/app-ads.txt` and `https://411appstore.com/app-ads.txt` live permanently so zero crawl requests ever 404 during transition.
3. **Apple App Store Connect** (for iOS `com.crimemaps.crimeMaps`):
   - [ ] **Support URL:** `https://hiphopmaps.com/`
   - [ ] **Marketing URL:** `https://hiphopmaps.com/`
   - [ ] **Privacy Policy URL:** `https://hiphopmaps.com/privacy.html`

---

## 5. CRITICAL — The "NEVER CHANGE" Rule for Hidden Technical Identifiers

> [!CAUTION]
> **Custom domains and visible app names (`HipHop Maps`, `411 AppStore`) are brand surfaces. NEVER rename or alter the underlying technical identifiers below.** Changing any of them will break existing user installs, reset Google Play history/reviews, sever RevenueCat subscription receipts, disconnect AdMob payouts, or orphan production Firestore data.

| Hidden Technical Identifier | Permanent Value (DO NOT CHANGE) | Why It Must Never Change |
| :--- | :--- | :--- |
| **Android Package Name / Application ID** | `com.crimemaps.crime_maps` | Permanently bound to Google Play App ID `4972632198261277290`, upload/app-signing keys, RevenueCat RTDN, AdMob store linking, and Android App Links (`assetlinks.json`). |
| **iOS Bundle Identifier** | `com.crimemaps.crimeMaps` | Permanently bound to App Store Connect, Apple Distribution certificates/profiles, Sign in with Apple, APNs `.p8`, and RevenueCat iOS SDK. |
| **Firebase / GCP Project ID** | `crimemaps-515702` *(Project # `864680228535`)* | Owns production Firestore (`nam5`), Firebase Auth UIDs, Firebase Storage (`us-east1`), Secret Manager secrets, and all 21 deployed Gen2 Cloud Functions. |
| **RevenueCat Project, Entitlement & SKUs** | Project `CrimeMapsAi` (`proj3c8fa1e5`), entitlement `pro_access`, SKUs `pro_weekly`, `pro_monthly`, `pro_annual`, `boost_24h_zip`, `boost_7d_city`, `boost_30d_metro` | Preserves live Play/Apple billing receipts, active subscriptions, and `revenueCatWebhook` / `activateTrackBoost` server-side fulfillment. |
| **Google AdMob Publisher, App IDs & Unit IDs** | Publisher `pub-3688093979456543` + production Android/iOS App IDs & 10 Ad Unit IDs *(stored only in gitignored `.env` & `Secrets.xcconfig`)* | Preserves approved ad serving, `app-ads.txt` verification, and Privacy & Messaging consent flows. |
| **Cloud Function Export Names & API Routes** | `appDistroRegistry`, `appDistroExecute`, `appDistroSubmitApp`, `renderAppDistroReceipt`, `renderAppDistroOg`, `mugshotPhotoProxy`, `/api/appdistro/*`, `/d/*` | Keeps 411 AppStore 100% backwards-compatible with every deployed mobile binary, webhook, and shared link. |

---

## 6. Quick Troubleshooting

- **Domain stuck on `Pending` after 2+ hours:** Check Cloudflare Proxy status — switch Orange Cloud → **DNS Only (Gray Cloud)** and verify no leftover GoDaddy/Namecheap parked `A` or `AAAA` records exist using `Resolve-DnsName hiphopmaps.com -Type A` and `Resolve-DnsName hiphopmaps.com -Type AAAA`.
- **`ERR_CERT_COMMON_NAME_INVALID` on first visit:** DNS just propagated and Firebase is still finishing TLS certificate minting; re-check in 15–30 minutes without toggling DNS records.
- **Google/Apple Web Sign-In fails on `hiphopmaps.com/app/`:** Confirm `hiphopmaps.com` and `411appstore.com` were added under Firebase Console → **Authentication → Settings → Authorized domains** (Step 1C).
- **AdMob warns `app-ads.txt not found` after Play Website update:** Confirm `Invoke-WebRequest https://hiphopmaps.com/app-ads.txt -UseBasicParsing` returns `HTTP 200` with `google.com, pub-3688093979456543, DIRECT, f08c47fec0942fa0`, then click **Check for updates** inside AdMob after Play Store reflects the new Website field.
