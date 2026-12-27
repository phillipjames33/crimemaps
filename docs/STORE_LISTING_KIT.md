# HipHop Maps — Google Play Console & Apple App Store Connect Submission Kit

Use this copy-paste kit together with [APP_STORE_COMPLIANCE.md](./APP_STORE_COMPLIANCE.md) when creating your **Google Play Console** and **Apple App Store Connect** listings. Every string below is verified against Apple App Store Guideline 1.4.4, 3.1.2(c), and 5.1.1(v), as well as Google Play Data Safety & Misleading Claims policies.

---

## 1. Store Listing Metadata

| Field | Google Play Limit | Apple App Store Limit | Recommended Copy |
| :--- | :--- | :--- | :--- |
| **App Name** | 30 chars | 30 chars | `HipHop Maps` |
| **Subtitle (iOS)** | — | 30 chars | `Music Roots, Streams & Safety` |
| **Short Description (Android)** | 80 chars | — | `Top 10 Hip-Hop Cities: 600 Rappers, DJs & Producers, 164 Spots & Civic Safety.` |
| **Primary Category** | Music & Audio / Navigation | Music | Music (Secondary: Navigation / Reference) |
| **Support / Website URL** | Required | Required | `https://hiphopmaps.com/` *(Firebase fallback: `https://crimemaps-515702.web.app/`)* |
| **Privacy Policy URL** | Required | Required | `https://hiphopmaps.com/privacy.html` |
| **Terms of Service / EULA URL** | Recommended | Required (Subscriptions) | `https://hiphopmaps.com/terms.html` |
| **Account Deletion & Free Removal URL** | Required (Data Safety) | Recommended | `https://hiphopmaps.com/removal.html` |
| **411 AppStore Portal (AppDistro Protocol)** | Optional | Optional | `https://411appstore.com/` *(Firebase fallback: `https://appstore-411.web.app/`)* |
| **Contact Email** | Required | Required | `phillip@crimemapsai.com` |
| **Bundle / Package ID (NEVER CHANGE)** | `com.crimemaps.crime_maps` | `com.crimemaps.crimeMaps` | Matches Firebase & RevenueCat (`CrimeMapsAi`) |

### Apple App Store Keywords (99 / 100 chars)
```text
hiphop,music roots,hip hop memorials,indie music,podcasts,civic safety,crime map,navigation,cameras
```

### Full Description (Copy-Paste for Both Stores — verified 3,919 / 4,000 chars LF · 3,974 / 4,000 CRLF)
```text
DISCLAIMER: HipHop Maps is an independent private application and is NOT affiliated with, endorsed by, or representing any government entity, police department, sheriff's office, or law enforcement agency.

Explore America's Top 10 Hip-Hop Cities on hiphopmaps.com & one dark car-nav map — 600 ranked Rappers, DJs & Producers, 164 Culture Spots, 130 Memorials, HipHop Family Tree, 100% indie local streams, 411 AppStore sharing & an isolated Crime tab.

TWO-TAB MAP (HIPHOP | CRIME)
• HipHop Tab: Top 20 Rappers, DJs & Producers photo pins (#1–#20/city), 164 Culture Spots, 130 Memorials, Indie Streams & Hip-Hop Live Pins — zero crime bleed.
• Crime Tab: 1-tap switch to 10-city official arrests, verified mugshots, Mugshots-Only filter, civic cameras & historical zones — zero hip-hop bleed.

TOP 10 CITIES, 600 ICONS & HIPHOP FAMILY TREE
• Covers Atlanta, New York, Chicago, Los Angeles, Detroit, Memphis, Houston, Dallas, Miami & Philadelphia with 200 Rappers, 200 DJs & 200 Producers pinned to real neighborhoods, 30s Apple Music previews & cited roots back to 1920s Blues, Gospel, Jazz, Funk & Soul.
• Save artists & Trails to Bookmarks and share 3-Way Debate cards via 411 AppStore (411appstore.com) in Apple Messages, Google Messages, WhatsApp & Telegram.

INDIE STREAM/PODCAST & CREATOR PORTAL
• Stream 100% creator-owned music & podcasts with Glowing Creator Pins. Creators owning 100% of rights upload MP3/WAV/M4A + SafeSearch art at hiphopmaps.com/creators with DMCA Safe Harbor protection.

OFFICIAL PUBLIC DATA SOURCES (30 PORTALS)
Aggregated strictly from official open-data portals:
• Chicago PD: https://data.cityofchicago.org/
• NYPD Arrests: https://data.cityofnewyork.us/
• LAPD Open Data: https://data.lacity.org/
• Philadelphia PD: https://www.opendataphilly.org/
• Atlanta PD: https://opendata.atlantapd.org/
• Houston PD NIBRS: https://www.houstontx.gov/police/cs/index-2.htm
• CrimeStoppers Memphis Warrants: https://www.memphismostwanted.org/
• San Francisco PD: https://data.sfgov.org/
• Dallas PD: https://www.dallasopendata.com/
• Detroit PD: https://data.detroitmi.gov/
• Memphis PD: https://data.memphistn.gov/
• Miami-Dade Corrections: https://gis-mdc.opendata.arcgis.com/
• FBI Wanted: https://www.fbi.gov/wanted
• Texas DPS Most Wanted: https://www.dps.texas.gov/Texas10MostWanted/MostWanted/StillWanted
• Oklahoma AG Most Wanted: https://oklahoma.gov/oag/news/okmostwanted.html
• Oklahoma City PD: https://data.okc.gov/
• Canadian County Sheriff: https://www.ccsheriff.net/inmate-search
• Lee County Sheriff (FL): https://www.sheriffleefl.org/booking-search/
• Fulton County Jail (GA): https://sharefulton.fultoncountyga.gov/
• King County Jail (WA): https://data.kingcounty.gov/
• Charlotte PD: https://data.charlottenc.gov/
• Nashville PD: https://data.nashville.gov/
• Las Vegas PD: https://opendataportal-lasvegas.opendata.arcgis.com/
• Columbus Police: https://opendata.columbus.gov/
• Kansas City PD: https://data.kcmo.org/
• Baton Rouge PD: https://data.brla.gov/
• Gainesville PD: https://data.cityofgainesville.org/
• INTERPOL Red Notices: https://www.interpol.int/How-we-work/Notices/Red-Notices/View-Red-Notices
• JailBase API: https://www.jailbase.com/api/
• OpenStreetMap: https://www.openstreetmap.org/

CIVIC CAMERA TRANSPARENCY & PRIVACY AWARENESS
• Maps public civic cameras (ALPR, DOT traffic, intersections) from OpenStreetMap via offline on-device cache — zero server GPS tracking & anti-doxxing blocking private homes.

PRESUMPTION OF INNOCENCE & 100% FREE REMOVAL
• Every person in any public arrest/booking record is presumed innocent until proven guilty. Records expire after 45 days. Removal is ALWAYS 100% free with no login at hiphopmaps.com/removal.html.

HIPHOP MAPS PRO (OPTIONAL SUBSCRIPTION)
• Upgrade (Weekly/Monthly/Annual) for ad-free streams, 3D Flyovers, unlimited alert zones & offline camera sync. Auto-renews unless canceled 24h before renewal.
```

### Release Notes (v1.0.0 (17) — verified 468 / 500 chars LF · 471 / 500 CRLF)
```text
HipHop Maps v1.0.0 (17) — hiphopmaps.com & 411 AppStore Edition:
• Production custom domains live: hiphopmaps.com (Web App, Creators & Legal) + 411appstore.com (411 AppStore messenger app distribution)
• 3-Way Top 20 Debate Cards (Rappers | DJs | Producers) shareable across iMessage, Google Messages, WhatsApp & Telegram
• 600 ranked city icons (200 Rappers, 200 DJs, 200 Producers), 164 Culture Spots, 130 Memorials, 10-city live arrests/mugshots & 100% free removal
```

---

## 2. In-App Subscriptions & Consumables (Match RevenueCat `CrimeMapsAi`)

Create these exact Product IDs in **Google Play Console** (`com.crimemaps.crime_maps`) and **App Store Connect** (`com.crimemaps.crimeMaps`):

| Product ID | Type | Play Base Plan / Option | Suggested Price | Display Title |
| :--- | :--- | :--- | :--- | :--- |
| `pro_monthly` | Auto-Renewing Subscription | `monthly-base` (**Active**) | `$6.99 / month` | HipHop Maps Pro (Monthly) |
| `pro_annual` | Auto-Renewing Subscription | `annual-base` (**Active**) | `$49.99 / year` | HipHop Maps Pro (Annual) |
| `boost_24h_zip` | Consumable IAP | `buy-default` (**Active**) | `$4.99` | 24-Hour ZIP Code Boost |
| `boost_7d_city` | Consumable IAP | `buy-default` (**Active**) | `$19.99` | 7-Day Citywide Boost |
| `boost_30d_metro` | Consumable IAP | `buy-default` (**Active**) | `$49.99` | 30-Day Metro Area Boost |

---

## 3. Google Play Data Safety & Apple App Privacy Matrix

| Data Category | Collected? | Shared with 3rd Parties? | Optional / Guest Supported? | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| **Email Address, Phone Number & User ID** | Yes (if signed in; email & phone required to publish) | No (Firebase Auth & private `users/{uid}` only) | Yes — full map & free removal work as guest | Account management, creator/publisher contact verification, Pro sync |
| **Approximate / Precise Location** | Processed on-device; coarse geohash query sent to Firestore | No | Yes — Top 10 Hip-Hop city presets work without GPS | Closest-city centering, turn-by-turn navigation, nearby Culture Spots & Memorials, public incidents, local Indie Stream/Podcast, on-device civic camera proximity alerts |
| **Purchase History** | Yes (via RevenueCat) | No (Apple/Google/RevenueCat processors) | Optional | Unlock HipHop Maps Pro & Creator Boosts |
| **User Content (Audio / Submissions)** | Only if uploaded by user | No | Optional | Indie Stream/Podcast audio/podcast streaming & moderated historical notes |
| **Device / Advertising ID** | Free tier only (AdMob) | Advertising (Free tier only; zero ads for Pro) | Disabled for Pro subscribers | Non-intrusive sponsor support on Free tier |

- **Data encrypted in transit:** **Yes** (HTTPS/TLS across Firebase, Google Maps, RevenueCat).
- **Users can request data & account deletion:** **Yes** — instant in-app **Delete Account Permanently** button inside the **Account** sheet (`AuthSheet`) AND web portal at `https://hiphopmaps.com/removal.html` *(Firebase fallback: `https://crimemaps-515702.web.app/removal.html`)*.

---

## 4. Store Graphic Assets & Production Application Kit in Repository

- **Google Play Hi-Res App Icon (`512 x 512`):** [assets/store/app_icon_512x512.png](../assets/store/app_icon_512x512.png) (plus Android `mipmap-*`, all 15 opaque iOS `AppIcon.appiconset` PNGs including `1024x1024`, and Web `icons/`)
- **Rebranded HipHop Maps Feature Graphic (`1024 x 500`, 24-bit RGB PNG, zero alpha):** [assets/store/feature_graphic_1024x500.png](../assets/store/feature_graphic_1024x500.png) (mirrored as OpenGraph preview at `https://hiphopmaps.com/og-card.png`; **411 AppStore** OpenGraph preview at `https://411appstore.com/og-card.png`)
- **Rebranded HipHop Maps Phone Screenshots (`1080 x 2100`, 24-bit RGB PNG, ratio `1.944 <= 2.0`, zero alpha):** [assets/store/screenshots/](../assets/store/screenshots/) (`01_hiphop_top20_map.png`, `02_culture_spots.png`, `03_hiphop_family_tree.png`, `04_crime_safety_tab.png`, `05_bookmarks_pro.png` + compressed Web `.jpg` mirrors in `hosting/screenshots/`)
- **30-Second Vertical Launch Trailer (`1080 x 1920`, 30 fps, H.264/AAC, `5.58 MB`):** [marketing/HipHopMaps_Launch_Trailer_30s.mp4](../marketing/HipHopMaps_Launch_Trailer_30s.mp4) (hosted live at `https://hiphopmaps.com/trailer.html`, fallback `https://crimemaps-515702.web.app/trailer.html`)
- **Custom Domains Setup Runbook (`hiphopmaps.com` & `411appstore.com`):** [CUSTOM_DOMAINS_SETUP.md](./CUSTOM_DOMAINS_SETUP.md)
- **Google Play Production Access Application Kit (Copy-Paste Questionnaire + Runbook):** [PLAY_PRODUCTION_APPLICATION_KIT.md](./PLAY_PRODUCTION_APPLICATION_KIT.md)

---

## 5. App Reviewer Testing Guide (Copy-Paste into Review Notes)

1. **No Account Required & Two-Tab Top 10 Hip-Hop Map:** Launch directly onto the full-screen dark car-nav Map (default **HipHop** tab centered on the closest Top 10 Hip-Hop city: Atlanta, New York, Chicago, Los Angeles, Detroit, Memphis, Houston, Dallas, Miami, or Philadelphia), browse Artist Photo Pins, Culture Spot filters, and Memorial photo pins, then tap **Crime** in the top segmented bar to switch cleanly to public safety incidents & civic cameras.
2. **Test 100% Free Record Removal:** Tap any booking/arrest record pin to verify the visible *"Presumed innocent until proven guilty"* notice and tap **Request Record Removal / Expungement** — confirm it works with zero login and zero fee.
3. **Test Civic Camera Transparency:** Open the upper-left **`☰`** drawer → **Civic Camera Radar** to inspect publicly mapped civic infrastructure cameras (OpenStreetMap). Private residential camera submissions are rejected across client, Firestore rules, and Cloud Functions.
4. **Test Indie Stream/Podcast & Creator Portal:** Open **`☰`** → **Indie Stream/Podcast** to filter `All | Music | Podcasts` and inspect one-click **Report Copyright Infringement (DMCA)** on every card; open **Creator Portal** to verify the mandatory 100% ownership warranty checkbox, electronic signature, and signed-in upload flow.
5. **Test Account Creation & Permanent Deletion (Guideline 5.1.1(v)):** Tap the **Account** chip inside the **`☰`** drawer, create a test email account, then tap **Delete Account Permanently** to confirm immediate deletion of the account and profile document.
6. **Test Subscriptions & Legal Links (Guideline 3.1.2(c)):** Open **`☰`** → **HipHop Maps Pro** to inspect Monthly/Annual options, **Restore**, auto-renewal disclosures, and live **Privacy Policy** / **Terms of Service** links.
