# 411 AppStore (AppDistro Protocol) — Messenger-Native App Distribution: Master Blueprint

**Official Platform Name: `411 AppStore` (`https://411appstore.com`, powered by the `AppDistro` / CAP Protocol) | Live Flagship App #1: `HipHop Maps` (`hiphop-maps`, `https://hiphopmaps.com`), then a neutral platform for millions of chat-native apps**

| | |
|---|---|
| **Platform** | **`411 AppStore`** (`https://411appstore.com`, `https://411appstore.com/.well-known/chatapp.json`; Firebase Hosting site `appstore-411`, target `appstore411`, fallback `https://appstore-411.web.app`) — powered by the backwards-compatible **AppDistro Protocol** (`appDistro*` Gen2 Cloud Functions & `/api/appdistro/*` endpoints) |
| **Flagship App #1** | **`HipHop Maps`** (`https://hiphopmaps.com`, `/app/`, `/creators`; Firebase Hosting site `crimemaps-515702`, target `hiphopmaps`, fallback `https://crimemaps-515702.web.app`) |
| **Core Architecture** | **1 Core Service Layer** (Identity, Permissions, State, Payments, Agent-Callable Actions, **Receipts**) rendered into **3 Surfaces** (**Preview**, **WebView**, **OS Layer**) |
| **Author** | `master-synthesizer` (Chief Architect / Devil's Advocate), synthesizing swarm reports #176 (`viral-monetization`), #177 (`platform-architect`), #178 (`apple-google-proto`), #179 (`wildcard-moonshot`), #180 (`whatsapp-tg-proto`), aligned with **411 AppStore** (`411appstore.com`) & **HipHop Maps** (`hiphopmaps.com`) production launch |
| **Date** | 2026-12-22 *(Domains & 411 AppStore Branding Updated 2026-12-27)* |
| **Scope** | Strategy + architecture + compliance + live Firebase 411 AppStore / AppDistro Core Service Layer (`functions/src/appdistro/`). |
| **Live assets referenced** | `411appstore.com` (fallback `appstore-411.web.app`), `hiphopmaps.com` (fallback `crimemaps-515702.web.app`), [CUSTOM_DOMAINS_SETUP.md](./CUSTOM_DOMAINS_SETUP.md), [hosting_411/index.html](file:///c:/Users/phill/Downloads/crimemaps/hosting_411/index.html), [appdistro.html](file:///c:/Users/phill/Downloads/crimemaps/hosting/appdistro.html), [chatapp.json](file:///c:/Users/phill/Downloads/crimemaps/hosting/.well-known/chatapp.json), [pin.html](file:///c:/Users/phill/Downloads/crimemaps/hosting/pin.html), [firebase.json](file:///c:/Users/phill/Downloads/crimemaps/firebase.json), [functions/src/index.ts](file:///c:/Users/phill/Downloads/crimemaps/functions/src/index.ts), [firestore.rules](file:///c:/Users/phill/Downloads/crimemaps/firestore.rules) |

> [!IMPORTANT]
> **The one-sentence answer to the "impossible" challenge:** You can't put an app store inside six messengers, and you don't need to. **411 AppStore (`https://411appstore.com`, AppDistro Protocol)** puts **1 Core Service Layer** (**Identity, Permissions, State, Payments, Agent-Callable Actions, Receipts**) behind the **3 Surfaces** every messenger is forced to render: a **Preview** (`1200x630` Living Receipt OG PNG), an **in-app WebView** (`< 50 KB` Micro-Shell), and the **OS Layer** around it (Universal/App Links, `chatapp.json`, Wallet, keyboard, share sheet). Add one native adapter per messenger where its API allows it, and **HipHop Maps (`https://hiphopmaps.com`, Flagship App #1)** — and later any web app — is "installed" in every chat **without anyone being asked to visit an app store**.

---

## 0. Executive Summary

**The unified solution: `411 AppStore` (`https://411appstore.com`, powered by the `AppDistro` / CAP Protocol), 1 Core Service Layer rendered into 3 Surfaces + Receipts**

0. **411 AppStore / AppDistro Core Service Layer (`functions/src/appdistro/appDistroService.ts`):**
   - **Registry (`appdistro_apps/{appId}`):** Built-in Flagship App #1 **`hiphop-maps`** (**HipHop Maps**, `https://hiphopmaps.com` — 200 Top 20 Rappers, 200 Top 20 DJs, 200 Top 20 Producers, **HipHop Family Tree**, 164 Culture Spots, 130 Memorials & isolated 10-city Crime/Civic Safety tab) merged with dynamically onboarded 3rd-party apps via `https://411appstore.com/api/appdistro/apps` and `/api/appdistro/submit`.
   - **Identity (`resolveAppDistroIdentity`):** Progressive `cap_uid` (`t0_guest` signed opaque ID → `t1_messenger` verified hash → `t2_passkey` linked UID).
   - **Permissions (`evaluateAppDistroPermission`):** Action-level auth tier scope, per-`capUid` rate limiting, PII scrubbing, and content-policy enforcement.
   - **Payments (`resolveAppDistroBillingRail`):** Channel-aware billing router (`Telegram` → Telegram Stars, `iMessage` / iOS host → Apple IAP, `Discord` → Discord SKU, `WhatsApp`/`RCS`/`SMS`/`Web` → Stripe Payment Element).
   - **Agent-Callable Actions (`POST https://411appstore.com/api/appdistro/execute`):** Structured actions (`city_top20`, `city_top20_djs`, `city_top20_producers`, `family_tree`, `culture_spots`, `sonic_dna`, `live_pin_share`) that execute deterministically and emit persistent, versioned **Receipts** (`appdistro_receipts/{receiptId}`) with shareable `https://411appstore.com/d/<appId>/<receiptId>` and `https://411appstore.com/api/og/appdistro/<appId>/<receiptId>.png` links.

1. **Surface 1 & 2 — Universal Layer (Preview + WebView, works in 100% of threads):** A living `1200x630` Receipt OG card is rendered at the edge (`https://411appstore.com/api/og/appdistro/<appId>/<receiptId>.png`), and tapping it opens a **Tier-A Receipt Micro-Shell of 50 KB or less** (`https://411appstore.com/d/<appId>/<receiptId>`): instant, no login, interactive, with 1-tap share-back and direct deep-link into **HipHop Maps (`https://hiphopmaps.com/app/`)**. This is the only rich primitive that works in a **mixed iPhone + Android + SMS/RCS group chat**. Everything else is an upgrade on top of it.
2. **Native adapters (one per messenger, built only where official APIs allow):** Telegram is the richest surface (inline guest mode, full-screen Mini App, Stars). The others:
   - **Apple:** iMessage live layout, App Clip, and Guideline 4.7 mini apps.
   - **Google:** RBM Discover agent with TALL webviews.
   - **WhatsApp:** Flows plus a CTA URL.
   - **Discord:** Activities.
   - **Messenger/IG:** generic templates.

   Every 1:1-only adapter ends with a **share-back into the group**, so their 1:1 limits feed the universal layer instead of capping it.
3. **Surface 3 — OS overlay layer (retention + moat):** Verified discovery manifests (`/.well-known/chatapp.json`, `/.well-known/assetlinks.json`), Wallet passes for lock-screen push with no app install, a **declarative-JSON keyboard dock**, Android `ACTION_PROCESS_TEXT`, a share extension, OCR-able image capsules, and a `.vcf` intent router follow the user into *every* messenger at once.

All three surfaces share one **Core Service Layer** (**Receipts & Session Bus**), one **progressive identity** (`cap_uid`), one **attribution graph** (`?r=&h=&ch=`), and one **channel-aware billing router** (IAP / Stars / Discord SKU / Stripe). That router turns each platform's payment rules from a risk into a lookup table.

### Top 5 Breakthroughs (ranked by ROI × legality × speed)

| # | Breakthrough | Why it's a breakthrough | Ships |
|---|---|---|---|
| 1 | **Living OG Cards + Tier-A Micro-Shell (≤ 50 KB)** evolved from `hosting/pin.html` | It's the only rich surface that works in mixed-OS group chats. It opens in under 1 s inside every in-chat webview, and the Flutter WASM payload (~12–17 MB) is never loaded on a cold tap. | Week 1 |
| 2 | **Telegram Super-Distribution** (inline guest mode, prepared messages, full-screen Mini App, Stars + `starRef` affiliate, Managed Bots for 3rd parties) | A real in-group app surface with native payments and a built-in affiliate rail. It's also the platform's first multi-tenant app store. | Week 2 |
| 3 | **Wallet Pass Retention** (Apple `.pkpass` + Google Wallet "Neighborhood Watch Pass") | Lock-screen push and location relevance with **zero App Store install** and no App Review. This closes the biggest weakness of web distribution: it can't re-engage users. | Week 2 |
| 4 | **Apple Native In-Chat Layer** (iMessage `MSMessageLiveLayout` bubbles + digital-invocation App Clip + Mini Apps Partner Program at 15% for 3rd-party HTML5) | Live-updating bubbles in blue threads, App Clip cards with no install, and the **only Apple-sanctioned path** to host 3rd-party web apps inside an iOS app. | Week 4 (clip/ext); Month 2–3 (partner program) |
| 5 | **Total-Messenger Overlay Moat** (Guideline 4.4.1-compliant declarative keyboard dock + `ACTION_PROCESS_TEXT` + share extension + OCR/Nano-QR capsules + `.vcf` intent router) | It goes with the user into iMessage, WhatsApp, Google Messages, IG, Snapchat, Hinge and X **at the same time**, with no messenger API needed. No competitor that depends on a single messenger can copy it. | OCR capsules Week 1; Android overlay Month 2; iOS keyboard Month 3 |

**Supporting layers** (built in Week 3, as 1:1 concierges that feed the group loop):
- **Google Messages RCS:** RBM Discover agent with carousels and TALL webviews. Reaches Android and iOS 18+ iPhones (carrier-dependent).
- **WhatsApp Hybrid:** a Flows JSON native picker hands off via CTA URL to the Micro-Shell. Click-to-WhatsApp ads open a free 72-hour window.

> [!TIP]
> **The contrarian insight most teams miss:** the critical path is **approval lead time**, not engineering. RBM carrier launch, WhatsApp business verification, Apple Pass Type ID, the Apple Mini Apps Partner Program and Discord app review all take days to weeks. **Submit every one of them on Day 1** while engineering builds the universal layer.

---

## 1. The Contrarian Thesis: Three Laws

| Law | Statement | Consequence for the build |
|---|---|---|
| **Law 1: The group chat is always mixed.** | Real groups contain iPhones, Androids, green bubbles, and people on WhatsApp/Telegram. P2P RCS has **no rich cards and no extension API**. RBM is **1:1 only**. iMessage extensions render **only in blue threads**. (#178) | The **edge-rendered link preview is the product**. Native adapters are upgrades, never the foundation. |
| **Law 2: 1:1 channels are concierges, not destinations.** | RBM, WhatsApp Cloud API, Apple Messages for Business and Messenger are all 1:1 and policy-gated. | Every 1:1 interaction ends with **"Drop this in your group"**, which produces the universal link and feeds Law 1. |
| **Law 3: Own the tap, not the messenger.** | WeChat won by owning the container. We can't. But we can own the **first 1,000 ms after the tap**, plus identity, state, attribution and payment. (#176) | Tier-A shell budget ≤ 50 KB. No login wall. The full app loads only on an explicit CTA. |

---

## 2. Devil's-Advocate Reconciliation Ledger

Every material conflict between the five reports, with a binding verdict.

### 2.1 Billing & Store Rules (the #1 legal tension)

| Surface | Digital goods (Pro, Boosts, unlocks) | Physical goods / real-world services | Rule source | Verdict |
|---|---|---|---|---|
| **Our iOS app / App Clip / iMessage extension** | **Apple IAP (StoreKit 2 via RevenueCat)**, standard 15–30% | Apple Pay / Stripe allowed | App Store Guideline 3.1.1 / 3.1.3 | #177 suggested "Apple Pay in the App Clip for Boosts". **Overruled** (#178 is correct): Boosts are digital, so they go through IAP. Keep the App Clip free of purchases (view/vote/share plus a `SKOverlay` button to the full app) to stay compliant. |
| **3rd-party HTML5 mini apps inside our iOS host app** | **Apple IAP via the Mini Apps Partner Program: 15% commission**, Advanced Commerce API, SKUs named "[Mini App] - [Product]", Declared Age Range API, consumption reporting | Stripe / Apple Pay | Guideline 4.7 + Mini Apps Partner Program | This is the *only* sanctioned iOS path for a multi-app container. Budget 15% Apple + our 10–12% fee **on top**; Apple's cut is not part of ours. |
| **Telegram Mini App** | **Telegram Stars (XTR) only** (`createInvoiceLink`, `subscription_period`) | Invoice API + Stripe/fiat (Stars forbidden for physical) | Telegram Mini Apps / Bot payments terms | Paying for digital goods with Stripe inside a Telegram Mini App violates Telegram's terms (#180). Treat Stars' ~30–35% effective spread (approx.) as a **cost of distribution**, offset by `starRefProgram` virality. |
| **In-chat webviews we don't own** (WhatsApp/IG/Messenger in-app browser, `SFSafariViewController`, Chrome Custom Tabs, RBM webview, plain Safari/Chrome) | **Stripe Payment Element** (Apple Pay / Google Pay on web), ~2.9% + $0.30 (US cards) | Stripe | It's our website. Store rules bind the *host app's* developer, not the linked site. | **Primary profit rail.** Every flow that doesn't have to be native ends here. |
| **Discord Activity** | Discord SKUs/Entitlements (15% on first $1M, then 30%, per #180) | Stripe | Discord Monetization terms | Phase 2. Don't route digital goods off-platform inside Activities. |
| **US iOS external purchase links** | A link-out to web checkout *may* be allowed for the US storefront (Epic v. Apple injunction, 2025) | n/a | Court order, still being litigated | ⚠ **Optional, legal sign-off required.** Never the default rail. |

**Router rule (implemented once in `cap.pay.checkout({skuId})`):**
`if host == telegram && sku.digital → Stars` · `elif host ∈ {our iOS app, App Clip, iMessage ext, iOS mini-app host} && sku.digital → IAP` · `elif host == discord && sku.digital → Discord SKU` · `else → Stripe Payment Element (Connect split)`.

### 2.2 Other Cross-Report Conflicts

| Tension | Reports in conflict | Verdict |
|---|---|---|
| **Micro-Shell budget**: < 40 KB / < 50 KB / < 80 KB / < 500 KB | #177 says < 40 KB shell and < 500 KB launcher. #179 says < 80 KB. #180 says < 50 KB. | **Binding:** **≤ 50 KB gzipped critical path** (HTML + inline CSS/JS + `__CAP_BOOTSTRAP__`). **≤ 150 KB total above-the-fold** including the card image. **0 bytes of WASM / Maps JS SDK** before an explicit "Open full map" tap. The `pin.html` baseline is already 32,622 B raw. |
| **App Clip size**: < 5 MB / < 10 MB / < 15 MB / 100 MB | #177, #179, #178 | **100 MB is the legal ceiling** (iOS 17+, digital invocation only). **< 10 MB is the engineering target**, because launch speed decides conversion. Build it in native SwiftUI with a `WKWebView` Micro-Shell. No Flutter engine in the clip. |
| **Trojan Keyboard deep-links to the container** | #179 | ⚠ **Devil's catch:** App Store **Guideline 4.4.1** requires keyboard extensions to provide real keyboard input, stay functional without Full Access, and **not launch other apps except Settings**. **Fix:** ship it as a **genuine keyboard** that has the app dock row. The dock inserts **text/URLs** via `textDocumentProxy` (the URL unfurls into a living OG card on send). Rich images need Full Access + pasteboard. "Open full app" is *not* a launch button: the inserted link's tap does the handoff. Android IME (`InputMethodService` + Commit Content API) is more permissive, so **build Android first**. |
| **`.vcf` One-Contact router in iMessage groups** via Linq/Dial-style relays | #179 | ⚠ Hardware/Apple-ID relays aren't Apple-sanctioned (they're Beeper-adjacent ToS risk). **Verdict:** the `.vcf` contact is a **multi-channel card**: Telegram bot handle, WhatsApp number (1:1), RBM agent (1:1), and a 10DLC-registered SMS number (1:1, reactive only, STOP/HELP). **No iMessage relays, ever.** Group presence is legitimate only on **Telegram and Discord**. Everywhere else the router answers 1:1 and hands back a group-shareable link (Law 2). |
| **Wallet `relevantLocations` = "GPS geofence popups"** | #179 | ⚠ Lock-screen location relevance is **best-effort and has been narrowed in recent iOS versions**. **Don't promise geofence alerts.** The reliable primitive is **pass update via APNs + `changeMessage`**, which shows a real lock-screen notification. Google Wallet message notifications are rate-limited (roughly a few per day per pass; verify). Frame it as a **utility membership pass** (member ID, home ZIP watch status, Pro QR), never as an ad channel. |
| **`og:video` autoplay "in every chat"** | #179 | ⚠ Client behavior varies, and WhatsApp doesn't autoplay. **Verdict:** progressive enhancement only. `og:image` must stand alone. Test the matrix in Week 1. |
| **Versioned slugs to bust OG caches** | #177, #179 | ✅ Valid for WhatsApp/Telegram/Discord/Meta crawler caches. iMessage builds the preview **on the sender's device at send time**, so it's already fresh per send. Keep `?v=<stateRev>` / `-v12`. **Removal must tombstone every version** (see §8). |
| **Telegram Bot API 9.6 Managed Bots / 10.0 Inline Guest Mode / 10.4 In-Bubble Widgets** | #180 (sole source) | ⚠ **Verify each method name against the official Bot API changelog before sprint commit.** The core loop (inline mode, `web_app` buttons, `savePreparedInlineMessage` + `shareMessage`, full-screen, Stars) works without them. Treat guest mode, widgets and Managed Bots as **accelerators**, not dependencies. |
| **RBM webview modes on iPhone** | #178 says "couldn't confirm". #179 implies it works. | ⚠ Assume **cards/carousels/chips render on iOS 18+ (carrier-dependent)** but **webviews fall back to Safari**. The Tier-A shell works in Safari anyway, so the result is the same. |
| **RBM in group chats** | #178 says impossible. #179 says "use provisioned P2P numbers". | **#178 wins.** RBM is 1:1. A2P numbers in consumer group MMS are carrier-restricted and spam-risky, so **don't**. Mixed groups get the living OG card. |
| **WhatsApp as an "AI app router"** | #179 vs. #180 | **#180 wins.** Meta restricts general-purpose AI assistants on the Business API. Run a **deterministic app-ID router** (`NavigationList` + `#crimemaps` keyword) under **one verified platform entity**. No open-ended LLM chat on WhatsApp. |
| **WhatsApp cost model** | #180 | Since Oct 2026, service messages are billed after **1,000 free/month** (~$0.0034 NA via Cloud API, approx.). **Design for 1 Flow + 1 CTA message per session.** Use Click-to-WhatsApp ads (72-hour free window) for paid bursts. |
| **Mugshots in link previews** | #179 wants circular mugshots on cards. #176/#178/#180 flag legal/carrier/Meta risk. | **Default OG card = area radar + headline + live counts, no faces.** Faces appear only *inside* the shell, behind the Presumed Innocent badge and free removal link, and only for non-redacted records via `mugshotPhotoProxy`. Templates submitted to RBM/WhatsApp stay neutral ("Civic Alert / Live Pin / Indie Drop"). |
| **K-factor**: founder's K = 2.0 vs. base 0.53 | #176 | **Plan on K ≈ 0.5 (2× free-user multiplier). Design for K > 1 during alert spikes.** Measure from Day 7 with signed hop params. Keep paid backstops (Click-to-WhatsApp, Telegram Ads). |
| **Repo facts** | #177 cites polling at `pin.html:500` | Actual: `setInterval` poll at [pin.html:930](file:///c:/Users/phill/Downloads/crimemaps/hosting/pin.html#L930). Static OG tags at [pin.html:8-11](file:///c:/Users/phill/Downloads/crimemaps/hosting/pin.html#L8-L11). `/pin/**` currently rewrites to static `/pin.html` in [firebase.json](file:///c:/Users/phill/Downloads/crimemaps/firebase.json). The other gaps confirmed. |

---

## 3. 2026 Dead Ends: Do NOT Spend Money Here

| Dead end | Status / reason | Replace with |
|---|---|---|
| **Google Play Instant** | Shut down Dec 2025: Instant APIs stopped, "Try Now" removed (#178) | Tier-A Micro-Shell + verified Android App Links (`assetlinks.json`) + installable PWA |
| **Snapchat Minis** | Discontinued (#180) | Living OG cards + OCR capsules shared in Snap chats; keyboard dock (Month 3) |
| **Meta `MessengerExtensions` JS SDK** (`getContext()`, `messenger_extensions=true`) | iOS `WKWebView` bridge crashes (`2071010`), EEA feature stripping, IG iOS cookie isolation (#180) | Plain HTTPS webview + **signed opaque `?tok=`**. Never 3rd-party OAuth inside Meta webviews. |
| **Messenger free Recurring Notifications** | Sunset; replaced by the paid Marketing Messages API (#180) | Wallet pass updates + Telegram + 1:1 opt-in channels |
| **Unapproved iMessage relays** (Mac farms, Beeper/pypush-style, Apple-ID automation) | Against Apple ToS; throttling/ban risk at scale (#178, #179) | iMessage extension + App Clip + Apple Messages for Business (support only) + OG cards |
| **Unofficial WhatsApp group bots** (Baileys etc.) | Number bans (#179) | Official Cloud API 1:1 + "Drop to group" share-back |
| **Raw Flutter Web on a cold chat tap** (`canvaskit.wasm` 7.08 MB / `skwasm` 3.55–5.05 MB + `main.dart.js` 4.67 MB + Maps JS) | Multi-second blank screen in chat webviews means massive drop-off (#180) | **Tier-A ≤ 50 KB shell**. Tier-B Flutter only on an explicit "Open full map" CTA. |
| **Arbitrary 3rd-party `<iframe>` in a launcher** | Breaks on `X-Frame-Options` / `frame-ancestors`; host is liable under Telegram ToS (#180) | SDK-onboarded apps that allowlist our origin, `openTelegramLink` handoff, or per-app Managed Bots |
| **Apple Messages for Business as a growth channel** | Customer-initiated only; requires an MSP + live agents (#178) | Use only as a **free record-removal/support channel** |
| **RBM "posing" as 3rd-party brands** | Brand-verification violation (#178) | One **"⟨Platform⟩ Discover"** agent that serves 3rd-party apps *as content* |
| **Ads in App Clips / iMessage extensions** | Not allowed (#178) | AdMob stays in the full app's secondary screens only (per existing playbook) |

---

## 4. Unified Architecture

```mermaid
flowchart TD
    DEV["Crime Maps or any 3rd-party dev: one chatapp.json manifest + cap SDK under 8 KB"] --> EDGE
    EDGE["CAP Edge Channel Compiler: crawler UA detection, Satori OG renderer, versioned slugs, signed hop links"]

    EDGE --> OG["Universal Layer: Living OG Card 1200x630, works in every thread on both OSes"]
    EDGE --> TG["Telegram Adapter: inline mode, prepared messages, full-screen Mini App, Stars + starRef"]
    EDGE --> APL["Apple Adapter: iMessage Live Layout bubble, digital App Clip, Guideline 4.7 mini-app host"]
    EDGE --> RCS["Google Adapter: RBM Discover agent, carousels, TALL webview, iOS 18 RBM fallback"]
    EDGE --> WA["WhatsApp Adapter: Flows JSON picker, CTA URL button, Click-to-WA 72h window"]
    EDGE --> DM["Discord Activity + Messenger and IG generic templates"]
    EDGE --> OVL["OS Overlay Moat: declarative keyboard dock, PROCESS_TEXT, share extension, vcf router"]

    OG --> GROUP["Mixed iPhone + Android + SMS + RCS group chat"]
    TG --> SHELL
    APL --> SHELL
    RCS --> SHELL
    WA --> SHELL
    DM --> SHELL
    OVL --> OG
    GROUP --> SHELL["Tier-A Micro-Shell: 50 KB or less, no login, live votes and replies"]

    SHELL --> BUS["Session Bus: cap_sessions with stateRev, realtime stream, private group fork"]
    SHELL --> ID["Progressive Identity: T0 guest, T1 messenger-verified, T2 passkey cap_uid"]
    SHELL --> PAY["Channel-Aware Billing Router"]
    SHELL --> WALLET["Retention: Apple and Google Wallet pass updates via APNs"]
    SHELL --> FULL["Tier-B: Flutter Web app or native app, explicit CTA only"]
    SHELL -->|"share back to group"| GROUP

    PAY --> IAP["Apple IAP: App Clip, extension, iOS mini-app host at 15 percent"]
    PAY --> STARS["Telegram Stars XTR for digital goods"]
    PAY --> STRIPE["Stripe Payment Element + Connect split for web and webviews"]

    BUS --> SAFE["Trust and Safety Gate: redaction, free removal tombstones, moderation, rate limits"]
    ID --> GRAPH["Attribution Graph: r, h, ch hop params, cross-messenger K-factor"]
```

### 4.1 The Viral Loop (one Live Pin, five messengers)

```mermaid
sequenceDiagram
    participant A as Sharer in iMessage group
    participant E as CAP Edge
    participant B as Android friend in same group
    participant S as Tier-A Shell
    participant T as Telegram group
    A->>E: Shares /p/okc-73102-v12?r=A&h=1&ch=imsg
    E-->>A: Living OG card with radar, headline, live counts
    B->>S: Taps card, shell opens in under 1s
    S->>S: Guest T0 vote and reply, stateRev increments
    S->>B: Prompt to share with family group
    B->>T: Re-shares link with h=2 and ch=tg
    T->>S: Opens as Telegram Mini App with initData auth
    S->>E: Hop graph logged, K-factor updated
```

### 4.2 Core Components (Crime Maps-grounded)

| Component | Crime Maps v1 implementation (on existing Firebase stack) | Platform generalization |
|---|---|---|
| **Edge Channel Compiler** | Gen2 `renderPinPage` (`/pin/**` and `/p/**` rewrite) + `renderPinOgImage` (`/api/og/pin/:id.png`, `satori` + `@resvg/resvg-wasm`), `Cache-Control: public, max-age=15, s-maxage=60` | `c.app/<appId>/<sessionId>` router (Cloudflare Worker or Cloud Run), `platform_apps/{appId}` registry |
| **Tier-A Micro-Shell** | `hosting/pin.html` evolved: realtime stream replaces the 4 s poll, guest actions, `<audio>` for track pins, static map snapshot, ≤ 4 KB channel adapter | Generic shell that hydrates any manifest's `card` + `actions`, and lazy-loads the dev's full app on expand |
| **Session Bus** | `live_pins/{id}` + `comments` (already public and PII-stripped) + new `submitLivePinAction` (`onRequest`, App Check + rate limit + PII filter) | `cap_sessions/{sessionId}` + `events`, `stateRev`, 128-bit private-group forks (`parentSessionId`) |
| **Identity** | T0 signed HttpOnly guest token → T1 Telegram `initData` HMAC / WhatsApp `wa_tok` / RBM sender hash → T2 Passkey linked to `firebase_uid` | Portable `cap_uid` across all apps |
| **Attribution** | `?r=<code>&h=<hop>&ch=<channel>` → `share_hops` collection → K dashboard | Developer-facing attribution API (a paid tier) |
| **Billing Router** | Telegram Stars + existing RevenueCat (`revenueCatWebhook`, `activateTrackBoost`) + Stripe web checkout writing the same server-side entitlement | Stripe Connect Express split: **85% dev / 10–12% platform / 0–5% sharer bounty** (net of rail fees) |
| **Trust & Safety** | `submitMugshotRemoval` (`REMOVAL_REQUEST_FEE = 0`), `isRedacted`, `mugshotPhotoProxy` allowlist, `screenCoverImage` | Shared moderation API: a platform capability we sell to other apps |

---

## 5. The Seven Fused Breakthrough Layers

### Layer 1: Tier-A Micro-Shell + Living Dynamic OG Cards *(Universal: Week 1)*
- **What:** Every pin, memorial, track and alert gets a **state-versioned URL** whose preview is rendered at the edge. The rendered card shows the area radar, the headline, `▲ 42 · 💬 17 · 🟢 6 viewing`, and a "Tap to open live" pill. A tap opens the ≤ 50 KB shell in whatever webview the messenger uses.
- **Why it's legal everywhere:** it's a website. No messenger API or review is involved.
- **Crime Maps specifics:**
  - Replace the hardcoded `og-card.png` with the per-pin render.
  - Add `<meta name="apple-itunes-app" ... app-clip-bundle-id=...>` once the clip ships (Week 4), so iMessage shows the **native App Clip card**.
  - Add `frame-ancestors https://*.discordsays.com https://web.telegram.org https://*.telegram.org 'self'` on `/m/**`.
- **Screenshot-proof capsules (fused from Moonshot 4):** every *exported image* (debate card, alert card, memorial card, track card) carries a high-contrast `411appstore.com/d/...` or `hiphopmaps.com/p/<code>` text pill + a small QR. iOS Live Text and Android OCR / Circle-to-Search make the flat JPEG tappable even after it's been forwarded 50 times. Track pins also export a ≤ 1.2 MB square MP4 (artist hook + animated pin + shortlink).
- **Guardrail:** no faces on OG cards by default. A redaction tombstones every `-v*` image within 60 s (CDN purge + `s-maxage=60`).

### Layer 2: Telegram Super-Distribution *(Week 2)*
- **Growth loop:**
  - Inline mode: `@CrimeMapsBot 73102` returns cards in **any** chat (guest mode, ⚠ verify, removes the "bot must be a member" requirement).
  - `savePreparedInlineMessage` + `WebApp.shareMessage` for 1-tap share-back.
  - `shareToStory` for alerts and memorials.
  - `addToHomeScreen` for a home-screen icon with no store.
- **App surface:** full-screen Mini App (`requestFullscreen`, `LocationManager`, `DeviceStorage`/`SecureStorage`) loading the Tier-A shell with **silent `initData` HMAC auth**.
- **Money:** Pro + Boosts in **Stars** (`createInvoiceLink`, `subscription_period`). Turn on **`starRefProgram`** (`commission_permille`) so sharers earn on referred spend, a native viral bounty with no custom affiliate system.
- **In-bubble widgets** (⚠ verify `sendWidget`/`editMessageWidgetData`): when available, Live Pin votes happen *inside the bubble* with zero taps.
- **Platform scale:** **Managed Bots** (⚠ verify) let one platform bot mint an isolated sub-bot per 3rd-party app, which **isolates Stars liability, `/paysupport` and content responsibility per app**. Until that's verified, use `openTelegramLink` handoff to each partner's own Mini App + a directory bot.

### Layer 3: Apple Native In-Chat Layer *(Week 4 → Month 3)*
| Piece | What it does | Constraint |
|---|---|---|
| **iMessage extension** (`MSMessagesAppViewController`, `MSMessageLiveLayout`, `MSSession`) | Live Pin bubble that **redraws with fresh votes/comments** on view; vote in-bubble; memorial card; 30 s Indie Stream preview | Blue threads only. **Native SwiftUI**, no Flutter (extension memory limits). Recipients without the app see the template fallback, which links to the App Clip/web. |
| **Digital-invocation App Clip** (≤ 100 MB ceiling, < 10 MB target) | Native App Clip card in Messages/Safari, 60 fps Live Pin view, Sign in with Apple, `SKOverlay` 1-tap full install, App Group handoff of `?r=` | No ads. Only the parent app's own functionality. Digital purchases go through the full app's IAP. |
| **Universal Links + AASA** | Installed users land on the exact pin | `hosting/.well-known/apple-app-site-association` |
| **Guideline 4.7 Mini-App Host + Mini Apps Partner Program (15%)** | The **only** sanctioned iOS container for 3rd-party HTML5 apps: curated manifest, standard WebKit, IAP via Advanced Commerce API | Requires an Apple-approved app manifest, Declared Age Range API, consumption reporting, and per-mini-app SKU naming |
| **Apple Messages for Business** | Free record-removal / support channel | Customer-initiated only. Not for growth. |

### Layer 4: Google Messages / Cross-OS RCS *(Week 3; carrier approval starts Day 1)*
- **One "Crime Maps" RBM agent** (later **"⟨Platform⟩ Discover"**) via an aggregator (Twilio/Sinch-class) that serves:
  - **Carousels (2–10 cards):** Live Pins near you, new memorials, trending local tracks.
  - **Suggestion chips:** "Open map", "Follow area", "Drop in my group", "STOP".
  - `openUrlAction{application: WEBVIEW, webviewViewMode: TALL}` into the Tier-A shell.
- **Reach:** Android Google Messages natively. **iOS 18+ iPhones** get cards/chips (carrier-dependent, user can disable). Assume webviews fall back to Safari there.
- **Rules:** 1:1 only, opt-in required, STOP keyword. Entry via `sms:` link / QR / web "Get alerts in Messages" button. Lead carrier submissions with **Live Pins / Memorials / Indie Stream**, not mugshots.

### Layer 5: WhatsApp Hybrid *(Week 3; business verification starts Day 1)*
1. Entry: `wa.me/<num>?text=crimemaps` from the shell, a Click-to-WhatsApp ad (**72-hour free window**), or a WhatsApp Channel post.
2. One **WhatsApp Flow** (declarative JSON, no HTML): `NavigationList` app picker → ZIP `TextInput` → `ImageCarousel` preview. Keep the endpoint < 1 s (10 s hard limit) and the JSON < 100 KB.
3. One **CTA URL message** with a single-use signed `?wa_tok=`. It opens the Tier-A shell in WhatsApp's in-app browser with a **silent phone-hash session**.
4. A shell button ("Drop live card in your group") uses `whatsapp://send?text=<living-OG-url>`, which produces the group loop with zero bot presence in the group.
- **Policy:** one verified platform entity, a deterministic router (no general AI assistant), neutral template language, mugshot views only inside the webview.

### Layer 6: Zero-Install Retention, Apple Wallet & Google Wallet *(Week 2)*
- From any webview: **"Add Neighborhood Watch Pass"** gives an Apple `.pkpass` (signed with our Pass Type ID) or a Google Wallet Generic pass.
- **Pass contents:** member code, home ZIP watch status, Pro tier QR, back-of-pass deep links to the shell, `relevantLocations` (≤ 10, best-effort).
- **Re-engagement:** a server update of a pass field via **APNs pass push** with `changeMessage: "New civic alert near %@"` produces a **native lock-screen notification**. Rate-limit to meaningful events (≤ 1/day default, user-tunable). Google Wallet uses the Messages API within its notification quotas.
- **Why it matters:** iOS Web Push works only for **home-screen PWAs** (iOS 16.4+), not inside WhatsApp/IG webviews. Wallet is the only no-install push channel available from a chat tap.
- **Compliance:** utility framing, opt-out, no 3rd-party ads on passes. No App Review needed; a Pass Type ID certificate is included in the Apple Developer Program.

### Layer 7: Total-Messenger Overlay Moat *(Month 2–3)*
| Component | Platform | Compliant design | Reach |
|---|---|---|---|
| **Declarative JSON "Trojan Keyboard" App Dock** | Android `InputMethodService` first; iOS `UIInputViewController` second | A **real keyboard** (4.4.1) with an app-dock row. 3rd-party apps supply **server-driven JSON cards only, no remote JS/HTML**, which keeps it compliant with Guideline 2.5.2 and under the ~48–60 MB extension memory cap. It inserts living-OG **URLs/text** via `textDocumentProxy` (iOS) or Commit Content API (Android, rich images). It works without Full Access (cached catalog); Full Access unlocks live search with an explicit "zero keystroke logging" disclosure (Giphy/Bitmoji/Grammarly precedent). The isolated search pill never reads host text. | iMessage, WhatsApp, Google Messages, Telegram, IG DM, Snapchat, Hinge, X, Discord, all at once |
| **`ACTION_PROCESS_TEXT`** | Android (can ship inside the existing Crime Maps Android app) | Activity with a `PROCESS_TEXT` intent filter: highlight an address or artist name in any messenger, tap "⚡ Crime Maps", and an overlay shows the shell with a "send back" result | Every Android text field |
| **Share Extension** | iOS (`NSExtensionActivationRule`) + Android share target | Share a link, address or screenshot from any chat, get a shell overlay, and drop the card back | Every iOS/Android app |
| **`.vcf` One-Contact AI Intent Router** | Telegram (groups), Discord (groups), WhatsApp / RBM / 10DLC SMS (1:1) | One saved contact card listing every channel. Intent parsing via an `chatapp-mcp.json` manifest mounts the best mini-app pre-filled with context. **Reactive only**, STOP/HELP, deterministic on WhatsApp. **No iMessage relays.** | Every channel with an official 1:1 or group API |

---

## 6. Channel Capability Matrix

| Messenger | Group-chat presence | In-chat UI | Silent auth | Digital-goods rail | Review / approval gate | Crime Maps v1 action |
|---|---|---|---|---|---|---|
| **Any thread** (iMessage, SMS, P2P RCS, any app) | ✅ link preview | Living OG card → in-app webview | T0 guest | Stripe (web) | None | **Week 1** |
| **Telegram** | ✅ inline mode, bots, widgets (⚠) | Full-screen Mini App | `initData` HMAC | **Stars** | BotFather (instant) | **Week 2** |
| **Apple iMessage** | ✅ blue threads (extension) | `MSMessageLiveLayout` + `WKWebView` | Sign in with Apple / passkey | **IAP** | App Review | **Week 4** |
| **Google Messages (RBM)** | ❌ 1:1 only | Carousels + TALL webview | Sender hash | Stripe (webview) | Google + per-carrier launch | **Week 3** (submit Day 1) |
| **WhatsApp** | ❌ bots in groups (share-back only) | Flows JSON + CTA URL webview | `wa_tok` phone hash | Stripe (webview) | Meta business verification + templates | **Week 3** (submit Day 1) |
| **Discord** | ✅ user-installable Activities in DMs/group DMs/text channels | iframe via `discordsays.com` proxy (WebSockets yes, WebRTC no) | Discord OAuth via SDK | Discord SKUs | Developer Portal + URL mappings | **Week 4 stretch / Month 2** |
| **Messenger / IG DM** | ❌ (24 h window, 1:1) | Generic template + `web_url` (`tall`) | Signed `?tok=` (no Extensions SDK) | Stripe (webview) | Meta app review | **Month 2** |
| **Snapchat / Hinge / X DMs** | n/a (no API) | OG card + keyboard dock | T0 | Stripe | None | Week 1 (cards), Month 3 (keyboard) |

---

## 7. Identity, Attribution & Economics

- **Progressive identity:** T0 is a 0-tap guest (signed HttpOnly token + rate limit + App Check / Turnstile) and **removes the login wall for vote/reply**. T1 is silent messenger verification. T2 is a 1-tap passkey that links `tg_id`, `wa_hash`, `firebase_uid` and Apple/Google into one `cap_uid`.
- **Attribution:** signed `?r=&h=&ch=`, persisted via first-party cookie, App Group `UserDefaults` (App Clip → full app) and Play Install Referrer. The cross-messenger hop graph (iMessage → WhatsApp → Telegram) is **proprietary data no single messenger owner has**.
- **K-factor planning** (from #176): base case K ≈ 0.53 → **2.1× free-user multiplier**; alert-driven spikes K ≈ 1.5. The effective CAC target is **< $1** versus ~$3 paid.
- **Platform take:** 10–12% platform fee on Stripe GMV (5% intro for the first 100 developers). Developer SaaS tiers: Free / $49 Pro / $499 Scale. Sponsored launcher slots unlock at 10k+ launcher MAU. **Illustrative** trajectory: Y2 ≈ $4M, Y4 ≈ $280M (scenario, not forecast).

---

## 8. Crime Maps Trust, Safety & Store-Compliance Guardrails (non-negotiable)

| Guardrail | Enforcement point |
|---|---|
| **Presumed Innocent** badge on every booking/mugshot view in the shell, the App Clip and the iMessage bubble | Shell template + native views |
| **Free removal** (`REMOVAL_REQUEST_FEE = 0`) linked from every record view. AMB/WhatsApp/RBM can accept removal requests, never upsell | `submitMugshotRemoval` → also **purge all OG versions** (`/api/og/pin/<id>*`) + CDN invalidation |
| **No faces in link previews by default.** Redacted records never render a mugshot anywhere (OG, bubble, Wallet, capsule) | `renderPinOgImage` checks `isRedacted` + the `mugshotPhotoProxy` allowlist |
| **Neutral template language** for RBM / WhatsApp / Wallet ("Civic Alert", "Live Pin", "Indie Drop") | Template review checklist |
| **No ads** in App Clip, iMessage extension, removal flows, or Car-Nav HUD | Build targets exclude AdMob |
| **Apple 1.4.4 phrase hygiene:** no enforcement-evasion framing in any copy, card, template or keyboard catalog | Existing CI phrase scan + copy review |
| **Reactive-only messaging** (TCPA / 10DLC / RBM / WhatsApp opt-in, STOP/HELP) | Channel adapters |
| **Rate limits + PII filter + moderation** on every guest action | `submitLivePinAction` + `screenCoverImage` |
| **No secrets in hosting/docs**; Telegram bot token, Meta tokens, RBM keys, Pass certs and Stripe keys via `defineSecret` | Existing CI secret scan |

---

## 9. Crime Maps Week 1–4 Execution Roadmap

> [!IMPORTANT]
> **Day 1 long-lead submissions (do in parallel with Week 1 engineering):**
> 1. RBM agent via aggregator, including the carrier launch packet (use case: civic alerts + community pins).
> 2. Meta Business verification + WhatsApp Cloud API number + display name.
> 3. Apple Pass Type ID + Google Wallet issuer account.
> 4. Register `@CrimeMapsBot`, enable inline mode, create the Mini App.
> 5. App Clip + iMessage extension bundle IDs, plus `associated-domains` planning.
> 6. Discord application (user-install contexts).
> 7. Apple Mini Apps Partner Program inquiry (platform phase).
> 8. Domain strategy: **`411appstore.com`** (411 AppStore platform & `/d/<appId>/<receiptId>` receipts; Firebase fallback `appstore-411.web.app`) + **`hiphopmaps.com`** (Flagship App #1 HipHop Maps & `/p/<id>` pins; Firebase fallback `crimemaps-515702.web.app`) + per-tenant domain reputation plan (see [CUSTOM_DOMAINS_SETUP.md](./CUSTOM_DOMAINS_SETUP.md)).

### Week 1: Universal Layer ("works in every chat by Friday")
| Day | Deliverable | Files / functions (new unless noted) |
|---|---|---|
| 1–2 | `renderPinPage` Gen2 `onRequest`: SSR per-pin `og:title/description/image`, inline `window.__CAP_BOOTSTRAP__`, `Cache-Control: public, max-age=15, s-maxage=60`. Repoint the `/pin/**` rewrite and add `/p/**` versioned slugs. | `functions/src/handlers/renderPinPage.ts`, `firebase.json` (rewrite) |
| 2–3 | `renderPinOgImage`: `satori` + `resvg-wasm`, 1200×630, radar + headline + live counts, `isRedacted` guard, version-aware purge | `functions/src/handlers/renderPinOgImage.ts` |
| 3–4 | **Tier-A shell**: `pin.html` → ≤ 50 KB gz. Replace the `setInterval` poll (L930) with a realtime stream. **Guest T0 vote/reply** via `submitLivePinAction` (App Check, rate limit, PII filter). `<audio>` track preview. Static map snapshot. ≤ 4 KB channel adapter (Telegram / Discord / Meta `?tok=` / WhatsApp `wa_tok`). `frame-ancestors` CSP on `/m/**`. | `hosting/pin.html`, `functions/src/handlers/submitLivePinAction.ts`, `firestore.rules` (read-only additions) |
| 4–5 | **Attribution:** signed `?r=&h=&ch=`, `share_hops` collection, share-after-value prompt ("Send to your group"), native share sheet + `sms:` + `whatsapp://send` + Telegram share URL | `hosting/pin.html`, `functions/src/handlers/logShareHop.ts` |
| 5 | **OCR capsule export**: shortlink pill + QR baked into exported alert/memorial/track images. Client-matrix test of OG rendering (iMessage, WhatsApp, Telegram, Google Messages, Discord, IG, Messenger, X, Snap). | `functions/src/handlers/renderPinOgImage.ts` (export variant) |
| **Gate** | p75 first paint < 1.5 s on 4G in a WhatsApp/IG webview · OG renders correctly in ≥ 8/9 clients · tap rate > 30% in pilot chats · redaction purges every version in ≤ 60 s | |

### Week 2: Telegram Engine + Wallet Retention
| Day | Deliverable | Files / functions |
|---|---|---|
| 1–2 | `telegramBotWebhook`: inline query `@CrimeMapsBot <zip\|city>` → result cards with `web_app` button. `/start` deep-link params carry `r`. | `functions/src/handlers/telegramBotWebhook.ts`, `/api/cap/search` |
| 2–3 | Full-screen Mini App loading the Tier-A shell. `initData` HMAC → T1 identity. `savePreparedInlineMessage` + `shareMessage`, `shareToStory`, `addToHomeScreen`. | `hosting/pin.html` adapter, `functions/src/handlers/telegramAuth.ts` |
| 3–4 | **Stars checkout** for Pro + Boosts (`createInvoiceLink`, `subscription_period`), `pre_checkout_query` / `successful_payment` writing the **same** server-side entitlement as `activateTrackBoost`. Enable `starRefProgram`. | `functions/src/handlers/telegramPayments.ts` |
| 4–5 | **Wallet passes**: `issueWatchPass` (Apple `.pkpass` signer + Google Wallet JWT) and `updateWatchPass` (PassKit web service endpoints + APNs pass push on high-severity incidents in the home ZIP, piggybacking on the existing `onHighSeverityIncident`). Throttle to ≤ 1/day by default. | `functions/src/handlers/walletPass*.ts` |
| **Gate** | Telegram inline → Mini App → Stars purchase verified end-to-end · Wallet pass install rate > 10% of engaged shell sessions · pass-push open rate measured | |

### Week 3: 1:1 Concierges (WhatsApp + RCS), each feeding the group loop
| Day | Deliverable | Files / functions |
|---|---|---|
| 1–2 | `whatsappWebhook` (Cloud API): keyword router + **1 Flow** (`NavigationList` → ZIP → `ImageCarousel`), endpoint < 1 s | `functions/src/handlers/whatsappWebhook.ts`, `whatsappFlowEndpoint.ts` |
| 2–3 | CTA URL reply with single-use `wa_tok` → shell with silent session → "Drop live card in your group" (`whatsapp://send`). Click-to-WhatsApp ad test ($200 budget, 72-hour free window). | same |
| 3–5 | `rcsWebhook` via aggregator: opt-in flow, area-alert **carousel**, chips (Open map / Follow area / Drop in my group / STOP), `openUrlAction` `WEBVIEW` + `TALL`. If carrier launch is still pending, run in **test-device mode** and keep the launch packet moving. | `functions/src/handlers/rcsWebhook.ts` |
| **Gate** | WhatsApp: Flow completion > 40%, ≤ 2 billable messages per session · RBM: test agent live on Android + iOS 18 test device · share-back rate from 1:1 channels > 15% | |

### Week 4: Apple Native Layer + Platform Proof (App #2)
| Day | Deliverable | Files / targets |
|---|---|---|
| 1–3 | **App Clip** (SwiftUI + `WKWebView` Tier-A shell, < 10 MB, digital invocation): `NSUserActivity` pin routing, Sign in with Apple, `SKOverlay`, App Group `r` handoff. Add `apple-app-site-association` + `assetlinks.json` and `apple-itunes-app` with `app-clip-bundle-id` on shell pages. | `ios/` new App Clip target, `hosting/.well-known/*` |
| 2–4 | **iMessage extension**: `MSMessageLiveLayout` Live Pin bubble (fresh counts on render, in-bubble vote), memorial card, 30 s stream preview, template fallback URL → App Clip/web | `ios/` new iMessage extension target |
| 4 | **Android `ACTION_PROCESS_TEXT`** activity in the existing app (stretch). Discord Activity URL mappings (stretch). | `android/` manifest + activity |
| 4–5 | **Platform extraction:** publish `/.well-known/chatapp.json`, `platform_apps/{appId}` registry, `@cap/sdk` v0.1. Onboard **App #2** (a group poll or split-bill mini-app) through the *same* edge compiler, session bus, identity, attribution and Stripe Connect rail **in under one day**. | `hosting/.well-known/chatapp.json`, platform repo |
| **Gate** | App Clip + iMessage extension submitted to App Review · App #2 live in Telegram + OG + WhatsApp with zero channel-specific code · measured K ≥ 0.5 on the pilot cohort | |

### Month 2–3 (post-POC)
- Android keyboard dock (declarative JSON), then the iOS keyboard (Guideline 4.4.1 review).
- Share extensions; `.vcf` intent router; Messenger/IG adapter.
- Telegram Managed Bots for 3rd parties (once verified).
- iOS Guideline 4.7 mini-app host + Mini Apps Partner Program onboarding.
- First 100 hand-picked developers at a 5% intro fee.
- 20–50 seeded neighborhoods/colleges.

---

## 10. KPIs & Stage Gates

| Stage | Gate to advance |
|---|---|
| **POC (Weeks 1–4)** | Tap rate > 30% · p75 first paint < 1.5 s · measured K ≥ 0.5 · 0 compliance incidents · App Clip/extension submitted |
| **Phase 1 (Months 1–4): Crime Maps local** | K ≥ 0.5 sustained 8 weeks · D30 > 20% (Wallet pass + Telegram home-screen users tracked separately) · 100k activated users at effective CAC < $1 |
| **Phase 2 (Months 4–10): first 100 apps** | 100 apps live · 20+ with K > 0 measured · $1M+ annualized GMV · 3+ paying SaaS developers per 100 |
| **Phase 3 (Year 2+): open platform** | 10k apps · 20M chat-MAU · ads + SaaS > 30% of revenue |

---

## 11. Risk Register

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Carrier rejects the RBM agent (crime content) | Med | Med | Lead with Live Pins/Memorials/Indie Stream; the universal OG layer is unaffected |
| WhatsApp quality downgrade / template rejection | Med | Med | Neutral templates, deterministic router, mugshots only in the webview |
| Apple rejects the keyboard (4.4.1) or the mini-app host (4.7) | Med | Med | Real keyboard, no app launches, declarative JSON; join the Partner Program before launching the host |
| Telegram API claims (9.6/10.0/10.4) differ from reality | Med | Low | Core loop doesn't depend on them; verify before sprint |
| Defamation / state mugshot laws | Med | **High** | Free removal, Presumed Innocent, no faces in previews by default, OG tombstones, legal review before scaled seeding |
| Link-domain reputation / spam flags | Med | High | Dedicated rate-limited domains, Safe Browsing monitoring, per-tenant domains for 3rd parties |
| K stays < 0.5 | Med | Med | Paid backstops (Click-to-WhatsApp, Telegram Ads); alert-driven loops; sharer rewards via `starRef` / Stripe bounty |
| Stars economics (~30–35% spread) eat margin | High | Low | Telegram is a distribution channel; push high-ARPU purchases toward web checkout where allowed outside Telegram |
| Wallet pass push perceived as spam | Low | Med | ≤ 1/day, user-tunable, utility content only, 1-tap removal |

---

## 12. Verify-Before-Build Checklist

| Claim | Source report | Verify at |
|---|---|---|
| Bot API 9.6 Managed Bots, 10.0 Inline Guest Mode, 10.4 In-Bubble Widgets | #180 | Official Telegram Bot API changelog |
| Stars payout rate / 21-day hold / `starRefProgram` params | #180 | Telegram Stars + affiliate docs |
| Mini Apps Partner Program requirements and 15% rate | #178 | Apple Developer news + program terms |
| App Clip 100 MB digital-invocation limit (iOS 17+) | #178 | Apple App Clip size documentation |
| RBM on iOS 18 (carriers, webview behavior) | #178 | Aggregator + Google RBM docs; device test |
| WhatsApp Oct 2026 service-message pricing, 1,000 free tier | #180 | Meta WhatsApp pricing page |
| Wallet location relevance behavior on current iOS; Google Wallet message quotas | #179 | Apple PassKit + Google Wallet API docs; device test |
| `og:video` inline behavior per client | #179 | Week 1 client test matrix |
| Snapchat Minis status | #180 | Snap developer docs |
| US external-purchase link-out status | §2.1 | Counsel + current App Store Review Guidelines |

---

## Appendix A: `chatapp.json` v1 (`411 AppStore` [AppDistro Protocol] × `HipHop Maps`)

Served live at `https://411appstore.com/.well-known/chatapp.json` *(Firebase fallback: `https://appstore-411.web.app/.well-known/chatapp.json`)*:

```json
{
  "platform": "411 AppStore",
  "protocol": "appdistro/cap/1.0",
  "appId": "hiphop-maps",
  "rank": 1,
  "name": "HipHop Maps",
  "entryUrl": "https://hiphopmaps.com/app/",
  "microShellUrl": "https://411appstore.com/d/hiphop-maps/",
  "platformUrl": "https://411appstore.com",
  "allowedOrigins": [
    "https://411appstore.com",
    "https://hiphopmaps.com",
    "https://appstore-411.web.app",
    "https://crimemaps-515702.web.app"
  ],
  "endpoints": {
    "registry": "/api/appdistro/apps",
    "submit": "/api/appdistro/submit",
    "execute": "/api/appdistro/execute",
    "receipt": "/d/{appId}/{receiptId}",
    "ogImage": "/api/og/appdistro/{appId}/{receiptId}.png"
  },
  "capabilities": ["state_sync", "receipts", "agent_actions", "votes", "comments", "payments", "location", "inline_search", "audio_previews"],
  "actions": [
    { "id": "city_top20", "label": "Top 20 City Rappers", "authTier": 0 },
    { "id": "city_top20_djs", "label": "Top 20 City DJs", "authTier": 0 },
    { "id": "city_top20_producers", "label": "Top 20 City Producers", "authTier": 0 },
    { "id": "family_tree", "label": "HipHop Family Tree", "authTier": 0 },
    { "id": "culture_spots", "label": "Culture Spots Guide", "authTier": 0 },
    { "id": "sonic_dna", "label": "Sonic DNA Passport", "authTier": 0 },
    { "id": "live_pin_share", "label": "Share Live Pin", "authTier": 0 }
  ],
  "skus": [
    { "id": "boost_24h_zip", "type": "digital" },
    { "id": "boost_7d_city", "type": "digital" },
    { "id": "boost_30d_metro", "type": "digital" },
    { "id": "pro_monthly", "type": "subscription" },
    { "id": "pro_annual", "type": "subscription" }
  ],
  "safety": { "previewFaces": false, "presumedInnocent": true, "removalUrl": "https://hiphopmaps.com/removal.html", "removalFee": 0 }
}
```

`cap.pay.checkout({skuId})` resolves the rail from host context (§2.1). Prices always come from the live store/Stars/Stripe catalog, never hardcoded in the manifest.

---

**Bottom line for the founder:** *We don't need to own the messenger. We need to own the first second after the tap, and the lock screen after that.* With **411 AppStore (`https://411appstore.com`)** running the AppDistro protocol and **HipHop Maps (`https://hiphopmaps.com`)** as Flagship App #1, every group chat becomes an app distribution surface—and the exact same pipes onboard App #2 and beyond.
