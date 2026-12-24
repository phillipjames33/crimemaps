# HipHop Maps — Google Play Console & Apple App Store Connect Submission Kit

Use this copy-paste kit together with [APP_STORE_COMPLIANCE.md](./APP_STORE_COMPLIANCE.md) when creating your **Google Play Console** and **Apple App Store Connect** listings. Every string below is verified against Apple App Store Guideline 1.4.4, 3.1.2(c), and 5.1.1(v), as well as Google Play Data Safety & Misleading Claims policies.

---

## 1. Store Listing Metadata

| Field | Google Play Limit | Apple App Store Limit | Recommended Copy |
| :--- | :--- | :--- | :--- |
| **App Name** | 30 chars | 30 chars | `HipHop Maps` |
| **Subtitle (iOS)** | — | 30 chars | `Music Roots, Streams & Safety` |
| **Short Description (Android)** | 80 chars | — | `Top 10 Hip-Hop Cities, 200 Rappers, 164 Culture Spots, 130 Memorials & Safety.` |
| **Primary Category** | Music & Audio / Navigation | Music | Music (Secondary: Navigation / Reference) |
| **Support URL** | Required | Required | `https://crimemaps-515702.web.app/` |
| **Privacy Policy URL** | Required | Required | `https://crimemaps-515702.web.app/privacy.html` |
| **Terms of Service / EULA URL** | Recommended | Required (Subscriptions) | `https://crimemaps-515702.web.app/terms.html` |
| **Account Deletion & Free Removal URL** | Required (Data Safety) | Recommended | `https://crimemaps-515702.web.app/removal.html` |
| **Contact Email** | Required | Required | `phillip@crimemapsai.com` |
| **Bundle / Package ID** | `com.crimemaps.crime_maps` | `com.crimemaps.crimeMaps` | Matches Firebase & RevenueCat (`CrimeMapsAi`) |

### Apple App Store Keywords (99 / 100 chars)
```text
hiphop,music roots,hip hop memorials,indie music,podcasts,civic safety,crime map,navigation,cameras
```

### Full Description (Copy-Paste for Both Stores — verified <= 4,000 chars)
```text
DISCLAIMER: HipHop Maps is an independent private application and is NOT affiliated with, endorsed by, or representing any government entity, police department, sheriff's office, or law enforcement agency.

Explore the Top 10 Hip-Hop Cities on one dark car-nav map — 200 Top 20 Rappers, 164 Culture Spots, 130 Memorials, HipHop Family Tree, 100% indie local streams, AppDistro messenger sharing & a dedicated Crime tab.

TWO-TAB MAP (HIPHOP | CRIME)
• HipHop Tab: Top 20 Rappers photo pins (#1–#20/city), 164 Culture Spots (Studios, Labels, Media/Radio, Venues/Clubs, Streetwear), 130 Memorials (110 in Top 10), Indie Streams & Hip-Hop Live Pins — zero crime bleed.
• Crime Tab: 1-tap switch to live civic safety, incidents, mugshots, civic cameras & historical zones — zero hip-hop bleed.

TOP 10 CITIES, 200 RAPPERS & HIPHOP FAMILY TREE
• Covers Atlanta, New York, Chicago, Los Angeles, Detroit, Memphis, Houston, Dallas, Miami & Philadelphia with ranked Top 20 Rappers pinned to real neighborhoods, 30s Apple Music previews & cited roots back to 1920s Blues, Gospel, Jazz, Funk & Soul.
• Save artists & Museum Trails to Bookmarks, build your Sonic DNA Passport & share live AppDistro cards in Apple Messages, Google Messages, WhatsApp & Telegram.

INDIE STREAM/PODCAST & CREATOR PORTAL
• Stream 100% creator-owned local music & podcasts with Glowing Creator Pins. Verified creators owning 100% of master & publishing rights upload MP3/WAV/M4A + clean art, tag up to 3 roots & get DMCA Safe Harbor protection.

OFFICIAL PUBLIC DATA SOURCES
Public records aggregated strictly from official open-data portals:
• Chicago PD: https://data.cityofchicago.org/
• San Francisco PD: https://data.sfgov.org/
• Dallas PD: https://www.dallasopendata.com/
• Detroit PD: https://data.detroitmi.gov/
• Memphis PD: https://data.memphistn.gov/
• Miami-Dade Corrections: https://gis-mdc.opendata.arcgis.com/
• FBI Wanted: https://www.fbi.gov/wanted
• Oklahoma AG Most Wanted: https://oklahoma.gov/oag/news/okmostwanted.html
• Oklahoma City PD: https://data.okc.gov/
• Canadian County Sheriff (OKC Metro): https://www.ccsheriff.net/inmate-search
• Texas DPS Most Wanted: https://www.dps.texas.gov/Texas10MostWanted/MostWanted/StillWanted
• Lee County Sheriff (FL): https://www.sheriffleefl.org/booking-search/
• Fulton County Jail (GA): https://sharefulton.fultoncountyga.gov/
• King County Jail (WA): https://data.kingcounty.gov/
• Charlotte-Mecklenburg PD: https://data.charlottenc.gov/
• Metro Nashville PD: https://data.nashville.gov/
• Las Vegas Metro PD: https://opendataportal-lasvegas.opendata.arcgis.com/
• Columbus Police: https://opendata.columbus.gov/
• Kansas City MO PD: https://data.kcmo.org/
• Baton Rouge PD: https://data.brla.gov/
• Gainesville PD: https://data.cityofgainesville.org/
• INTERPOL Red Notices: https://www.interpol.int/How-we-work/Notices/Red-Notices/View-Red-Notices
• JailBase County Jail API: https://www.jailbase.com/api/
• OpenStreetMap Civic Data: https://www.openstreetmap.org/

CIVIC CAMERA TRANSPARENCY & PRIVACY AWARENESS
• Maps public civic cameras (ALPR, DOT traffic, intersections) from OpenStreetMap via offline on-device spatial cache — zero continuous server GPS tracking and strict anti-doxxing blocking private residential cameras.

PRESUMPTION OF INNOCENCE & 100% FREE RECORD REMOVAL
• Every person in any public booking/arrest entry is presumed innocent until proven guilty.
• Entries expire automatically after 45 days. Record removal requests are ALWAYS 100% free with no login required.

HIPHOP MAPS PRO (OPTIONAL SUBSCRIPTION)
• Upgrade (Monthly or Annual) for ad-free Indie Stream/Podcast, 3D Flyovers, 365-day heatmaps, unlimited geofence alerts & offline camera sync. Auto-renews unless canceled 24h before renewal.
```

### Release Notes (v1.0.0 (15) — verified 451 / 500 chars)
```text
HipHop Maps v1.0.0 (15) — Top 20 DJs Edition:
• 200 Top 20 DJs across all 10 Hip-Hop cities (100% verified photos) + Top 20 DJs map filter chip
• Viral Top 20 DJs & Rappers Debate Cards: share any city's rankings in WhatsApp, Telegram & SMS via AppDistro
• Claim Your Glowing DJ Pin in Creator Portal (DJ Mix / Club Set, DJ Radio Drop & Chopped & Screwed)
• 200 Rappers, 164 Culture Spots, 130 Memorials, Two-Tab HipHop | Crime Map & 100% free removal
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
- **Users can request data & account deletion:** **Yes** — instant in-app **Delete Account Permanently** button inside the **Account** sheet (`AuthSheet`) AND web portal at `https://crimemaps-515702.web.app/removal.html`.

---

## 4. Store Graphic Assets & Production Application Kit in Repository

- **Google Play Hi-Res App Icon (`512 x 512`):** [assets/store/app_icon_512x512.png](../assets/store/app_icon_512x512.png) (plus Android `mipmap-*`, all 15 opaque iOS `AppIcon.appiconset` PNGs including `1024x1024`, and Web `icons/`)
- **Rebranded HipHop Maps Feature Graphic (`1024 x 500`, 24-bit RGB PNG, zero alpha):** [assets/store/feature_graphic_1024x500.png](../assets/store/feature_graphic_1024x500.png) (mirrored as OpenGraph preview at `https://crimemaps-515702.web.app/og-card.png`)
- **Rebranded HipHop Maps Phone Screenshots (`1080 x 2100`, 24-bit RGB PNG, ratio `1.944 <= 2.0`, zero alpha):** [assets/store/screenshots/](../assets/store/screenshots/) (`01_hiphop_top20_map.png`, `02_culture_spots.png`, `03_hiphop_family_tree.png`, `04_crime_safety_tab.png`, `05_bookmarks_pro.png` + compressed Web `.jpg` mirrors in `hosting/screenshots/`)
- **30-Second Vertical Launch Trailer (`1080 x 1920`, 30 fps, H.264/AAC, `5.58 MB`):** [marketing/HipHopMaps_Launch_Trailer_30s.mp4](../marketing/HipHopMaps_Launch_Trailer_30s.mp4) (hosted live at `https://crimemaps-515702.web.app/trailer.html`)
- **Dec 24 Google Play Production Access Application Kit (Copy-Paste Questionnaire + Runbook):** [PLAY_PRODUCTION_APPLICATION_KIT.md](./PLAY_PRODUCTION_APPLICATION_KIT.md)

---

## 5. App Reviewer Testing Guide (Copy-Paste into Review Notes)

1. **No Account Required & Two-Tab Top 10 Hip-Hop Map:** Launch directly onto the full-screen dark car-nav Map (default **HipHop** tab centered on the closest Top 10 Hip-Hop city: Atlanta, New York, Chicago, Los Angeles, Detroit, Memphis, Houston, Dallas, Miami, or Philadelphia), browse Artist Photo Pins, Culture Spot filters, and Memorial photo pins, then tap **Crime** in the top segmented bar to switch cleanly to public safety incidents & civic cameras.
2. **Test 100% Free Record Removal:** Tap any booking/arrest record pin to verify the visible *"Presumed innocent until proven guilty"* notice and tap **Request Record Removal / Expungement** — confirm it works with zero login and zero fee.
3. **Test Civic Camera Transparency:** Open the upper-left **`☰`** drawer → **Civic Camera Radar** to inspect publicly mapped civic infrastructure cameras (OpenStreetMap). Private residential camera submissions are rejected across client, Firestore rules, and Cloud Functions.
4. **Test Indie Stream/Podcast & Creator Portal:** Open **`☰`** → **Indie Stream/Podcast** to filter `All | Music | Podcasts` and inspect one-click **Report Copyright Infringement (DMCA)** on every card; open **Creator Portal** to verify the mandatory 100% ownership warranty checkbox, electronic signature, and signed-in upload flow.
5. **Test Account Creation & Permanent Deletion (Guideline 5.1.1(v)):** Tap the **Account** chip inside the **`☰`** drawer, create a test email account, then tap **Delete Account Permanently** to confirm immediate deletion of the account and profile document.
6. **Test Subscriptions & Legal Links (Guideline 3.1.2(c)):** Open **`☰`** → **HipHop Maps Pro** to inspect Monthly/Annual options, **Restore**, auto-renewal disclosures, and live **Privacy Policy** / **Terms of Service** links.
