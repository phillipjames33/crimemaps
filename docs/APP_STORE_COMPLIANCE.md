# Crime Maps — App Store & Google Play Compliance Review Notes

Use the sections below when submitting **Crime Maps** to **Apple App Store Connect** and **Google Play Console**. Every guardrail documented here is enforced in Flutter UI code, Firestore/Storage security rules, and Firebase Cloud Functions v2.

---

## 1. Apple App Store Guideline 1.4.4 — Civic Camera Transparency (NOT Law Enforcement Evasion)

**Copy-Paste Reviewer Note:**
> Crime Maps includes a **Civic Camera Transparency & Privacy Awareness** layer that maps publicly documented civic infrastructure cameras (such as municipal Automated License Plate Readers / Flock poles, DOT traffic monitoring cameras, and public intersection safety cameras) sourced from open civic datasets (OpenStreetMap / DeFlock) and moderated community contributions.
>
> This feature is designed strictly for **civic transparency, public data mapping, and personal privacy awareness**—never for evading law enforcement, speed enforcement, or traffic safety controls. Automated pre-commit compliance checks enforce zero evasion terminology across all application UI strings, push notifications, and backend code.

---

## 2. Public Arrest Records — Presumed Innocent & 100% Free Removal

- **Visible Presumed Innocent Disclaimer:** Every alleged offender card and record removal form renders the exact notice:
  > *"Alleged / Public Arrest Record — All individuals are presumed innocent until proven guilty."*
- **45-Day Automatic Firestore TTL:** All `incidents` documents containing `allegedOffender` booking data set `expireAt = bookingDate + 45 days` with a native Firestore TTL policy deployed via `firestore.indexes.json`.
- **100% Free Record Removal / Expungement:** The **"Request Record Removal / Expungement"** workflow is accessible directly from every offender card without signing in and without any paywall or fee. Calling `submitMugshotRemoval` immediately redacts `allegedOffender` fields pending verification and logs an audit entry in `removal_requests`.

---

## 3. Historical Neighborhood Context Overlays & Community Moderation

- All historical territory polygon overlays display the mandatory label **"Historical / Publicly Documented Neighborhood Context"** along with a `citationDate` and `sourceReference`.
- Direct client writes to the live `territories` collection are blocked in `firestore.rules`. Community suggestions/corrections are routed exclusively to the `territory_submissions` moderation queue (`moderationStatus == 'pending_review'`).

---

## 4. Anti-Doxxing (Private Residential Camera Protection)

- Exact street-address pinning of private residential doorbells or home security cameras is strictly forbidden across three layers:
  1. Flutter `FirestoreCameraRepository` throws `AntiDoxxingViolationException` on `isPrivateResidence == true`.
  2. `firestore.rules` rejects any camera write unless `type in ['alpr_flock', 'traffic', 'red_light']` and `isPrivateResidence != true`.
  3. Cloud Function `syncPublicCameras` strips private/residential OSM tags before writing to Firestore.
- Residential data is only permitted as anonymized neighborhood-level density circles (`ResidentialDensityCell`).

---

## 5. Indie Stream/Podcast Rights & DMCA Safe Harbor (17 U.S.C. § 512(c))

- **100% Ownership Attestation & Auth-Gated Creator Portal:** Independent musicians and podcast hosts must sign in (`FirebaseAuth` with required Email & Phone Number publisher contact stored privately on `users/{uid}` for Account management and Fraud prevention, security, and compliance — never written to public `tracks/` documents or shared with third parties, mirrored in Google Play Data Safety) and execute the 100% master & publishing rights warranty plus typed electronic legal signature (`rightsWarranty.owns100Percent == true`, `signedName`, `signedAt`, `version`) before uploading `MP3`, `WAV`, or `M4A` (`audio/mpeg`, `audio/wav`, `audio/mp4`) audio or optional cover art (`image/jpeg`, `image/png`, `image/webp`). This is enforced in the Flutter Creator Portal UI, `storage.rules`, `firestore.rules`, and Cloud Function `onTrackUploaded`.
- **Instant DMCA Soft-Takedown:** Every Indie Stream/Podcast card and the persistent mini-player expose a one-click **"Report Copyright Infringement (DMCA)"** flow that records a sworn claim in `dmca_claims` and immediately transitions `tracks/{trackId}.status` to `'flagged_dmca'`, removing the stream from public queries.

---

## 6. Hosted Legal Portal, In-App Account Deletion (Guideline 5.1.1(v)) & Subscription Disclosures (Guideline 3.1.2(c))

- **Live Hosted Legal & Transparency Portal (Firebase Hosting — `crimemaps-515702`):**
  - Overview & Support URL: `https://crimemaps-515702.web.app/`
  - Privacy Policy URL (App Store Connect & Google Play Data Safety): `https://crimemaps-515702.web.app/privacy.html`
  - Terms of Service & DMCA Policy URL: `https://crimemaps-515702.web.app/terms.html`
  - 100% Free Record Removal & Web Account Deletion URL (Google Play Account Deletion): `https://crimemaps-515702.web.app/removal.html`
- **Public Contact & Compliance Email:** `phillip@crimemapsai.com`
- **In-App Permanent Account Deletion (Apple Guideline 5.1.1(v)):** Signed-in users can permanently delete their Firebase Auth account and `users/{uid}` Firestore profile directly inside the **Account** sheet (`AuthSheet` -> **Delete Account Permanently** with confirmation dialog). Guest browsing and 100% free record removal never require an account.
- **Paywall Legal Disclosures (Apple Guideline 3.1.2(c)):** `PaywallScreen` displays auto-renewal cancellation terms alongside clickable **Privacy Policy**, **Terms of Service**, and **Free Record Removal** links. Paid Photorealistic 3D Tiles flyover (`StreetView3dScreen`) is gated to Crime Maps Pro while standard Maps SDK navigation and external Street View remain free.

---

## 7. Coast-to-Coast Hip-Hop Memorials — Documentary Framing & Open-License Photography

- **Neutral Documentary Content:** The **Hip-Hop Memorials** directory and map portrait pins present 69 publicly documented U.S. cultural history locations across 30 U.S. cities using neutral journalistic summaries, verified public intersections/addresses, non-graphic Google Street View landmark views, and public police/court/press citations.
- **Commercial-Safe Free-Licensed Photos & Visible Attribution:** All 41 bundled images in `assets/memorials/` are verified Public Domain, CC0, CC BY, CC BY-SA, or Wikimedia Attribution photographs (zero copyrighted press agency photos, zero Wikipedia non-free fair use, zero Non-Commercial `NC` licenses); the remaining 28 entries without free-licensed Commons portraits intentionally render clean gold-ring initials pins without misattributed imagery. Every card displays visible creator and license attribution on-screen and inside the tap-to-view portrait dialog, backed by the full source registry in [assets/memorials/ATTRIBUTION.md](../assets/memorials/ATTRIBUTION.md).
- **Official Open-Data Arrest, Booking & Warrant Sources:** Public crime, booking, and warrant entries come strictly from 24 official municipal, county, state, federal, and international public open-data feeds (including Texas DPS Most Wanted, Canadian County Sheriff's Office OKC Metro, Oklahoma Attorney General Most Wanted, Oklahoma City PD, FBI Wanted API, Lee/Fulton/King/Miami-Dade County bookings, Chicago/SF/Dallas/Detroit/Memphis/Charlotte/Nashville/Las Vegas/Columbus/Kansas City/Baton Rouge/Gainesville PD open data, INTERPOL Red Notices, JailBase U.S. County Jail API, and OpenStreetMap) — never commercial mugshot aggregator scraping.

---

## 8. Google Play Misleading Claims Policy — Non-Government Disclaimer & Official Source Links

- **Prominent Non-Government Disclaimer:** Crime Maps is an independent private application and is **not affiliated with, endorsed by, or representing any government entity, police department, or law enforcement agency**. This disclaimer is displayed prominently at the top of:
  1. The Google Play Store **Default store listing → Full description**.
  2. The in-app upper-left **`☰` Navigation Drawer** footer and interactive **"Data Sources & Disclaimer"** dialog (`ComplianceConstants.nonGovernmentDisclaimer` + `ComplianceConstants.officialDataSources`).
  3. The live public web portal (`https://crimemaps-515702.web.app/`).
- **Direct Official Source URLs Listed Across Store, App & Web (24 Portals):**
  - Chicago PD Open Data: `https://data.cityofchicago.org/`
  - San Francisco PD Open Data: `https://data.sfgov.org/`
  - Dallas PD Open Data: `https://www.dallasopendata.com/`
  - Detroit PD Open Data: `https://data.detroitmi.gov/`
  - Memphis PD Open Data: `https://data.memphistn.gov/`
  - Miami-Dade Corrections Open Data: `https://gis-mdc.opendata.arcgis.com/`
  - FBI Wanted Public API: `https://www.fbi.gov/wanted`
  - Texas Department of Public Safety (DPS) Most Wanted: `https://www.dps.texas.gov/Texas10MostWanted/MostWanted/StillWanted`
  - Oklahoma Attorney General Most Wanted: `https://oklahoma.gov/oag/news/okmostwanted.html`
  - Oklahoma City PD Open Data: `https://data.okc.gov/`
  - Canadian County Sheriff's Office (OKC Metro): `https://www.ccsheriff.net/inmate-search`
  - Lee County Sheriff's Office (FL) Public Bookings & Mugshots: `https://www.sheriffleefl.org/booking-search/`
  - Fulton County Sheriff's Office Jail Roster: `https://sharefulton.fultoncountyga.gov/`
  - King County Adult Jail Bookings: `https://data.kingcounty.gov/`
  - Charlotte-Mecklenburg PD Open Data: `https://data.charlottenc.gov/`
  - Metro Nashville PD Open Data: `https://data.nashville.gov/`
  - Las Vegas Metro PD Open Data: `https://opendataportal-lasvegas.opendata.arcgis.com/`
  - Columbus Division of Police Open Data: `https://opendata.columbus.gov/`
  - Kansas City MO PD Open Data: `https://data.kcmo.org/`
  - Baton Rouge PD Open Data: `https://data.brla.gov/`
  - Gainesville PD Open Data: `https://data.cityofgainesville.org/`
  - INTERPOL Public Red Notices: `https://www.interpol.int/How-we-work/Notices/Red-Notices/View-Red-Notices`
  - JailBase U.S. County Jail API: `https://www.jailbase.com/api/`
  - OpenStreetMap Public Civic Data: `https://www.openstreetmap.org/`
