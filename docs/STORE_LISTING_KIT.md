# HipHop Maps — Google Play Console & Apple App Store Connect Submission Kit

Use this copy-paste kit together with [APP_STORE_COMPLIANCE.md](./APP_STORE_COMPLIANCE.md) when creating your **Google Play Console** and **Apple App Store Connect** listings. Every string below is verified against Apple App Store Guideline 1.4.4, 3.1.2(c), and 5.1.1(v), as well as Google Play Data Safety & Misleading Claims policies.

---

## 1. Store Listing Metadata

| Field | Google Play Limit | Apple App Store Limit | Recommended Copy |
| :--- | :--- | :--- | :--- |
| **App Name** | 30 chars | 30 chars | `HipHop Maps` |
| **Subtitle (iOS)** | — | 30 chars | `Music Roots, Streams & Safety` |
| **Short Description (Android)** | 80 chars | — | `Hip-Hop Legends Family Tree, 69 Memorials, Indie Stream & Civic Safety Map.` |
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

Explore the Hip-Hop Legends Family Tree (Roots & Streams), 69 Hip-Hop Memorials, 100% indie local music & podcasts, and street-smart civic safety & navigation on one dark car-nav map across 35 U.S. cities.

HIP-HOP LEGENDS FAMILY TREE (ROOTS & STREAMS)
• Trace cited mentorship & sampling roots from 1920s Blues, Gospel & Soul pioneers (Ma Rainey, James Brown, Isaac Hayes, George Clinton) to Hip-Hop Legends across 35 metros.
• Audition 30s previews, explore Museum Trails & Sonic DNA, and jump in 1 tap to any artist's hometown map or memorial.

COAST-TO-COAST HIP-HOP MEMORIALS
• Explore 69 cultural history sites across 30 U.S. cities with verified addresses, Street View, open-licensed portraits, 1-tap Roots links & navigation.

INDIE STREAM/PODCAST & CREATOR PORTAL
• Stream 100% creator-owned local music & podcasts with Glowing Creator Pins and a background mini-player.
• Verified creators owning 100% of master & publishing rights upload MP3/WAV/M4A audio + cover art to their city/ZIP, tag up to 3 root influences & get DMCA Safe Harbor protection.

STREET-SMART CIVIC SAFETY MAP & NAVIGATION
• Opens to your closest major U.S. city across 35 metros incl. OKC, Atlanta, Chicago, Dallas, Houston, Miami, Phoenix, Nashville, Charlotte, Las Vegas, Detroit, Memphis, LA & NYC.
• Dark car-nav Google routing with maneuver HUD, ETA, 1-tap Google Maps handoff, Street View & Pro 3D Flyovers.

OFFICIAL PUBLIC DATA SOURCES
HipHop Maps aggregates public records strictly from official open-data portals:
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

### Release Notes (v1.0.0 — verified <= 500 chars)
```text
HipHop Maps launch highlights:
• Hip-Hop Legends Family Tree (Roots & Streams) with 30s previews, Trails & Sonic DNA across 35 U.S. cities
• 69 Coast-to-Coast Hip-Hop Memorials with 1-tap Roots lineage links
• Indie Stream/Podcast, Glowing Creator Pins & Creator Portal uploads
• Street-smart dark car-nav map across 35 cities with Google turn-by-turn routing, 24 official public feeds & Civic Camera Transparency
• Presumption of Innocence, 45-day auto-expiry & 100% free record removal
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
| **Approximate / Precise Location** | Processed on-device; coarse geohash query sent to Firestore | No | Yes — 35 city presets work without GPS | Closest-city centering, turn-by-turn navigation, nearby public incidents, local Indie Stream/Podcast, on-device civic camera proximity alerts |
| **Purchase History** | Yes (via RevenueCat) | No (Apple/Google/RevenueCat processors) | Optional | Unlock HipHop Maps Pro & Creator Boosts |
| **User Content (Audio / Submissions)** | Only if uploaded by user | No | Optional | Indie Stream/Podcast audio/podcast streaming & moderated historical notes |
| **Device / Advertising ID** | Free tier only (AdMob) | Advertising (Free tier only; zero ads for Pro) | Disabled for Pro subscribers | Non-intrusive sponsor support on Free tier |

- **Data encrypted in transit:** **Yes** (HTTPS/TLS across Firebase, Google Maps, RevenueCat).
- **Users can request data & account deletion:** **Yes** — instant in-app **Delete Account Permanently** button inside the **Account** sheet (`AuthSheet`) AND web portal at `https://crimemaps-515702.web.app/removal.html`.

---

## 4. Store Graphic Assets Generated in Repository

- **Google Play Hi-Res App Icon (`512 x 512`):** [assets/store/app_icon_512x512.png](../assets/store/app_icon_512x512.png) (plus Android `mipmap-*`, all 15 opaque iOS `AppIcon.appiconset` PNGs including `1024x1024`, and Web `icons/`)
- **Google Play Feature Graphic (`1024 x 500`):** [assets/store/feature_graphic_1024x500.png](../assets/store/feature_graphic_1024x500.png) (also hosted as OpenGraph preview at `https://crimemaps-515702.web.app/og-card.png`)
- **Live Android Phone Screenshots (`1080 x 2100`, 24-bit RGB PNG, ratio `1.94 <= 2.0`):** [assets/store/screenshots/](../assets/store/screenshots/)

---

## 5. App Reviewer Testing Guide (Copy-Paste into Review Notes)

1. **No Account Required & Closest-City Map:** Launch directly onto the full-screen dark car-nav Map (automatically centered on the closest major city, with 35 city presets including Oklahoma City, Atlanta, Chicago, Dallas, and Miami inside the top search pill's filter panel) and tap any Hip-Hop Memorial portrait pin or incident pin.
2. **Test 100% Free Record Removal:** Tap any booking/arrest record pin to verify the visible *"Presumed innocent until proven guilty"* notice and tap **Request Record Removal / Expungement** — confirm it works with zero login and zero fee.
3. **Test Civic Camera Transparency:** Open the upper-left **`☰`** drawer → **Civic Camera Radar** to inspect publicly mapped civic infrastructure cameras (OpenStreetMap). Private residential camera submissions are rejected across client, Firestore rules, and Cloud Functions.
4. **Test Indie Stream/Podcast & Creator Portal:** Open **`☰`** → **Indie Stream/Podcast** to filter `All | Music | Podcasts` and inspect one-click **Report Copyright Infringement (DMCA)** on every card; open **Creator Portal** to verify the mandatory 100% ownership warranty checkbox, electronic signature, and signed-in upload flow.
5. **Test Account Creation & Permanent Deletion (Guideline 5.1.1(v)):** Tap the **Account** chip inside the **`☰`** drawer, create a test email account, then tap **Delete Account Permanently** to confirm immediate deletion of the account and profile document.
6. **Test Subscriptions & Legal Links (Guideline 3.1.2(c)):** Open **`☰`** → **HipHop Maps Pro** to inspect Monthly/Annual options, **Restore**, auto-renewal disclosures, and live **Privacy Policy** / **Terms of Service** links.
