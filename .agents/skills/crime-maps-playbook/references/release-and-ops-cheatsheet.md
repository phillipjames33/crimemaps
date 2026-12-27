# Crime Maps — Store Console, Monetization & Marketing Ops Reference

Loaded on demand from [SKILL.md](../SKILL.md). Zero secrets or credentials are stored here.

---

## 1. Google Play Console Operational Facts (`com.crimemaps.crime_maps`)

- **Identifiers:** Account ID `6782521364678333368` (`CrimeMaps`, owner `phillip@crimemapsai.com`), App ID `4972632198261277290`, Enrolled in **15% Service Fee Tier** (`CrimeMaps` account group).
- **Closed Testing Rules:**
  - Personal accounts require **12+ opted-in testers continuously for 14 days** before applying for Production (`https://play.google.com/apps/testing/com.crimemaps.crime_maps`).
  - Shipping a newer `.aab` requires clicking **Create new release** on Closed Testing – Alpha; it **does not reset** the 14-day clock or tester lists.
  - Tester email lists **only accept active Google Accounts** (Play Console returns `HTTP 400: "This email address doesn't exist"` for non-Google emails like unlinked `@yahoo.com`).
  - Browser automation cannot upload binaries/screenshots on Play Console protected auth screens; always hand the owner the verified local `build/app/outputs/bundle/release/app-release.aab` path and a `< 500` character release note.
- **Policy Compliance (`Misleading Claims` Prevention):**
  - Keep a prominent **Non-Government Entity Disclaimer** at the top of the Full Description plus all **30 official public data source URLs** mirrored 1-to-1 across Play Store listing, in-app `ComplianceConstants` drawer dialog, and `hosting/index.html`.
- **Known Non-Blocking Play Advisories (Audited Safe):**
  - `play-services-safetynet:18.0.0`: Pulled transitively by `firebase_app_check: 0.3.2+10`. Never force-exclude (plugin class imports it directly); release builds use `AndroidProvider.playIntegrity`. Clean removal awaits a future FlutterFire v4 upgrade.
  - Android 15 Edge-to-Edge: `compileSdk = 36`, `targetSdk = 36`, zero deprecated XML/Dart bar-color calls; advisory originates from Flutter 3.38.5 embedding backward-compat guards.

---

## 2. RevenueCat & Google AdMob Operational Facts

- **RevenueCat (`CrimeMapsAi` / `proj3c8fa1e5`):**
  - Android RTDN wired via `crimemapsai.com` GCP project `plasma-system-516601-n8` (`Play-Store-Notifications` Pub/Sub topic) — verified `3/3 Valid credentials`.
  - Entitlement: `pro_access` (`default` Offering: `$rc_monthly` / `pro_monthly:monthly-base`, `$rc_annual` / `pro_annual:annual-base`). Consumables: `boost_24h_zip`, `boost_7d_city`, `boost_30d_metro`.
  - Webhook: `Crime Maps Boosts & Pro Sync` (`https://us-central1-crimemaps-515702.cloudfunctions.net/revenueCatWebhook`), Both Production & Sandbox, 18/18 events, Bearer token stored solely in Firebase Secret Manager (`REVENUECAT_WEBHOOK_AUTH`).
- **Google AdMob (`phillip@crimemapsai.com`):**
  - Active console URL is `https://admob.google.com/v2/home` (not `apps.admob.google.com`).
  - `https://hiphopmaps.com/app-ads.txt` (and fallback `https://crimemaps-515702.web.app/app-ads.txt` + `https://411appstore.com/app-ads.txt`) are live. Update Play Console Website to `https://hiphopmaps.com` once SSL is `Connected` (see [CUSTOM_DOMAINS_SETUP.md](../../../../docs/CUSTOM_DOMAINS_SETUP.md)), and link the Play Store app (`Add store`) in AdMob once HipHop Maps is publicly listed in Production.

---

## 3. 2027 Monetization Architecture Summary ($1M+/Mo Net Profit)

Full financial model, stress tests, and quarterly P&L live in [MONETIZATION_MASTER_PLAN_2027.md](../../../../docs/MONETIZATION_MASTER_PLAN_2027.md). Core strategic takeaways from competitive & cross-category research:

1. **Never rely on a single engine:** Citizen (~$35M ARR) caps out on subs alone; Nextdoor/NewsBreak lack recurring sub margins; Life360 hit FTC/AG backlash from selling raw GPS telemetry.
2. **Stack 5 Synergistic Engines (Q4 2027 Base: 2.65M US MAU → $2.36M Gross → $1.30M/mo NET PROFIT):**
   - **Consumer Pro & Family Subs (`38.2%`):** `pro_weekly`, `pro_monthly`, `pro_annual` (7–14d trial), 4-seat `family_circle`, plus external **Web2App** checkout on `hiphopmaps.com` (fallback `crimemaps-515702.web.app`; 3.5% Stripe vs 15–30% store cut; never inject unauthorized in-app checkout steering).
   - **Hyper-Local AdTech, Audio DAI & Direct Sponsors (`31.5%`):** Free tier only — AdMob/MAX mediation, optional Rewarded Video 3D Flyover unlocks, $15–$25 CPM Indie Stream audio DAI, and Waze-style Zero-Speed local sponsor cards (strictly when GPS speed = 0 for ≥4s; never on removal flows).
   - **Creator Economy Negative-CAC Flywheel (`12.1%`):** Geo-targeted ZIP/City/Metro boosts, Creator Pro analytics SaaS, and auto-generated 9:16 social promo cards so indie artists/podcasters market Crime Maps to their fans for free.
   - **Contextual Zero-Store-Fee Affiliates (`13.4%`):** Opt-in home security, auto insurance/dashcams, identity monitoring, and an isolated standalone Legal Resources tab (physically/functionally walled off from Free Record Removal).
   - **Aggregated Non-FCRA B2B Safety-Index API & Fleet/Media Licensing (`4.9%`):** Self-serve $29/$149/$699 tiers + $2,500–$3,500/mo newsroom/fleet feeds — zero arrestee PII, zero user GPS data, strict Non-CRA/FCRA terms.
3. **Six Non-Negotiable Red Lines:**
   - 100% Free Record Removal (`REMOVAL_REQUEST_FEE = 0`, zero extortion/upsell/ads on removal views).
   - Presumed Innocent disclaimer + 45-day automatic Firestore TTL.
   - Non-CRA / FCRA boundary (never market for employment, tenant, or credit screening).
   - Apple 1.4.4 Civic Transparency framing & anti-doxxing (no private residential camera pinning).
   - 100% Indie Ownership Warranty + instant DMCA Safe Harbor (`flagged_dmca` overrides paid boosts).
   - Zero personal GPS data brokerage.

---

## 4. Local Promotional Video Pipeline (Zero Paid Video APIs Needed)

When producing downloadable vertical (9:16, 1080×1920) promo trailers for tester outreach or social campaigns on Windows:
- Use an isolated scratch venv (`pillow`, `numpy`, `imageio-ffmpeg` [bundles static `ffmpeg.exe`], `edge-tts`).
- Measure exact `edge-tts` clip durations first before mixing audio so voiceover acts never overlap; auto-duck synthesized `numpy` cinematic SFX/soundtrack underneath the mastered narration.
- Encode with `libx264 -crf 22 -maxrate 4.2M -bufsize 8.4M -pix_fmt yuv420p -movflags +faststart -c:a aac -b:a 192k` to keep 30 s 1080×1920 HD videos around **~9–12 MB** (under Gmail's 25 MB attachment cap and playable natively on Android/iOS/WhatsApp/SMS).
- Always visually inspect extracted keyframe PNGs before delivery, keep only public-domain / open-licensed visuals, include Presumed Innocent + Free Record Removal footers, commit canonical copy in `marketing/`, and deploy a watch + 1-tap CTA landing page on Firebase Hosting (`hosting/trailer.html`, gitignoring duplicate `hosting/trailer.mp4`).
