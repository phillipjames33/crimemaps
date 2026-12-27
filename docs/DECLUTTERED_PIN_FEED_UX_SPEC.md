# Crime Maps — Decluttered 4-Hero-Pin Map + TikTok Vertical Pin Feed

**UX spec & shared Dart contracts** · v1.0 (2026-12-12) · Owner: `ux-designer`
Consumers: `pin-sort-engine` (domain), `feed-ui-builder` (feed UI), `map-declutter-eng` (map integration), `v7-qa-shipper` (QA).
Production Web Origins: `https://hiphopmaps.com` (HipHop Maps, fallback `https://crimemaps-515702.web.app`) · `https://411appstore.com` (411 AppStore messenger distribution, fallback `https://appstore-411.web.app`).

> This is the single source of truth. If a coordinator brief and this spec disagree on a name or rule, **this spec wins**. §9 lists every such override.

---

## 0. Grounding: what the code looks like today

| Area | Current reality (verified in repo) | Impact on this design |
|---|---|---|
| Theme | `AppTheme.bgDark #0B0F17`, `surfaceDark #131B29`, `surfaceElevated #1B263B`, `borderSubtle #283548`, `accentCrimson #EF4444`, `accentAmber #F59E0B`, `accentCyan #38BDF8`, `accentPurple #A855F7`, `textPrimary #F1F5F9`, `textSecondary #94A3B8`. Glass overlays use `Color(0xEB0E1624)`. | All new surfaces reuse these tokens. Nothing new in `AppTheme`. |
| Markers | `MapMarkerIconService`: `buildMugshotPin` 58×68 (severity ring), `buildIncidentBadgePin` 38×44, `buildMemorialPin` 54×64 (gold rim `#FDE68A`, star), `buildCreatorPin` 62×74 (neon `#22D3EE`/`#EC4899`, bouncing anchor), `buildLivePin` 50×60 (crimson→gold ring, gold speech-bubble **comment count**, crimson live dot top-right). All anchored at bottom tip `(0.5, 1.0)` except creator (bounce Y). | Hero pins **reuse these painters verbatim** and only add a stack band on top (§2). |
| Map | `CrimeMapScreen._buildMarkers` renders *every* incident (≤60 unclustered mugshots + clusters), memorial, creator track and live pin. | Replaced by ≤4 hero markers (§3). Cameras, territories, density, nav destination unchanged. |
| Detail sheets | `IncidentDetailSheet` / `MemorialDetailSheet` take optional `scrollController`; both use one `SingleChildScrollView`. `CreatorPinDetailSheet` has **no** `scrollController` and its internal `SingleChildScrollView` is `primary` (uses `PrimaryScrollController`). All three embed `CommunityThreadSection` (comments, up/down votes, Report, Block). | Pages embed these widgets 1:1 → 100% of info/actions preserved. Each page **must own its own `ScrollController`** (§4.5) or PageView neighbours collide on the PrimaryScrollController. |
| Live pins | No detail sheet exists; UI lives in private `_LivePinCard` inside `live_pins_community_screen.dart` (share link, Report pin, Block creator, expandable `CommunityThreadSection(livePinId:)`). | `feed-ui-builder` creates public `LivePinDetailCard` (§4.7). |
| Navigate | Sheets' `_handleNavigate` calls `Navigator.of(context).maybePop()` then `onNavigate(item)` when a callback is given. | Inside the feed this pops **the feed route** → map then shows FreeNavigationChoiceSheet (free) or route preview (Pro). Desired; keep. |
| Models | `Incident` (not `CrimeIncident`), `HipHopMemorial` (no DateTime; `dateLabel` = `"MMM d, yyyy"` for all 69 seeds), `IndieTrack` (**no `createdAt`**; upload time = `rightsWarranty.signedAt`), `LivePin` (`createdAt`, `lastActivityAt`, `isRedacted`, `creatorUid`). | Sort keys in §5.3. |

---

## 1. Experience overview

```mermaid
flowchart LR
    A["App opens (any city / state / My Area)"] --> B["Map shows <= 4 Hero Pins<br/>1 per enabled category<br/>each = #1 newest item + stack pill"]
    B -->|tap Hero Pin| C["Vertical Pin Feed<br/>starts at #1 NEWEST"]
    C -->|swipe up / Next| C
    C -->|"Exact Location on Map"| D["Focus Mode<br/>camera to exact lat,lng z16.2 tilt40<br/>focused marker + halo"]
    D -->|"Back to Feed" or tap marker| C
    D -->|"Show All 4 Hero Pins" / Android back| B
    C -->|close X / pull down on #1 / back| B
```

Principles:
1. **One glance, four answers.** The map never shows more than 4 content pins (cameras/territories excepted).
2. **Newest first, always.** Hero = item #1; feed order = exact newest→oldest; the HUD always tells you where you are (`1 of 47`).
3. **Never trapped.** Users can always reach the next item without scrolling through a long comment thread (4 independent escape routes, §4.4).
4. **Zero feature loss.** Every page embeds the existing production widget; legal surfaces render unchanged.

---

## 2. Hero Stack Pins — visual spec (`map-declutter-eng`)

### 2.1 Category tokens (shared by map pins, feed HUD, focus banner)

| `HeroPinCategory` | HUD title | Base pin painter (unchanged scheme) | `accentArgb` | `secondaryArgb` | Glyph (UI) | Stack pill fill → text | z-index |
|---|---|---|---|---|---|---|---|
| `liveCrime` | `LIVE CRIME MAPS` | `buildMugshotPin` if #1 has a non-redacted photo, else `buildIncidentBadgePin` (existing severity/category ring logic) | `0xFFEF4444` | `0xFFFB7185` | `Icons.local_police_rounded` | solid `#EF4444` → `#FFFFFF` | 13 |
| `hipHopMemorial` | `HIP-HOP MEMORIALS` | `buildMemorialPin` (portrait/initials, gold rim, star, region ring) | `0xFFF59E0B` | `0xFFFDE68A` | `Icons.star_rounded` | linear `#FDE68A → #F59E0B` (top→bottom) → `#0B0F17` | 12 |
| `indieStream` | `INDIE STREAMS & PODCASTS` | `buildCreatorPin` (neon cyan/magenta halo, cover art or EQ/mic glyph, **bounce kept**) | `0xFF22D3EE` | `0xFFEC4899` | `Icons.graphic_eq_rounded` | linear `#22D3EE → #EC4899` (left→right) → `#FFFFFF` + 1px `#000000@60%` text shadow | 14 |
| `livePins` | `LIVE PINS` | `buildLivePin` (crimson→gold ring, gold bubble keeps **comment** count, live dot) | `0xFFEF4444` | `0xFFF59E0B` | `Icons.sensors_rounded` | `#131B29` fill + 1.4px gradient border `#EF4444 → #F59E0B` → text `#F59E0B` | 11 |

The live-pins pill is intentionally *dark with gold text* so it never reads as the gold comment-count bubble inside the pin.

### 2.2 Stack band geometry (added on top of each existing painter)

Applies only when `stackCount >= 2`. When `stackCount` is `null` or `1` the descriptor is **byte-identical** to today's pin.

```
        ┌────────┐        <- stack pill (h 15, r 7.5, min w 20, pad x 5)   y = 0.5 .. 15.5
        │   47   │           text 9.5 / w900 / letterSpacing 0.2
     ╭──┴────────┴──╮     <- ghost ring 2  (offset y −6, accent stroke α .30)
    ╭┴──────────────┴╮    <- ghost ring 1  (offset y −3, accent stroke α .55)
    │  existing pin  │    <- unchanged painter output, translated down by +16
    │  (photo/glyph) │
    ╰──────╮  ╭──────╯
            \/            <- tip stays at the bottom edge → anchor (0.5, 1.0) unchanged
```

- Canvas: `width` unchanged, `height + 16` logical px (`_stackBandHeight = 16.0`). Painter output is translated `dy = 16`.
- Ghost rings: same radius as the pin's ring, fill `#0B0F17`, stroke 1.4px in the category accent (α .55 and .30), drawn **behind** the main ring, offset straight up (−3, −6) so the bitmap stays horizontally symmetric (x-anchor 0.5 still points at the tip).
- Pill: centred on `cx`; 1.6px outline `#0B0F17`; drop shadow `#000000@45%` blur 2. Label = `formatStackCount(n)` → `"2"…"99"`, `"99+"`.
- Creator bounce: the canvas is taller, so rescale the bounce so the pin travels the same pixels: `anchorY = 1 + (CreatorPinPlacement.computeBounceAnchorY(...) - 1) * 74 / (74 + 16)`.
- Cache keys **must** include the stack label (e.g. `…|s47`). Mugshot non-poisoning rule is preserved: only cache permanently when the photo decoded; `hasCachedMugshotPhoto({photoUrl, ringColor, int? stackCount})` gains the same optional param.

### 2.3 Marker behaviour

| Property | Value |
|---|---|
| `markerId` | `HeroPinCategory.heroMarkerId` → `hero_live_crime`, `hero_hip_hop_memorial`, `hero_indie_stream`, `hero_live_pins` |
| `position` | `HeroPinPlacement.displayLat/displayLng` (§5.4); equals the #1 item's exact coords unless displaced for overlap |
| `infoWindow` | `InfoWindow.noText` — tap opens the feed immediately (no intermediate bubble) |
| `onTap` | `HapticFeedback.selectionClick()` → `VerticalPinFeedSheet.show(category, items: stack.items, initialIndex: 0, …)` |
| Leader line (only when displaced) | `Polyline(id: 'hero_leader_<wire>', points: [display, exact], width: 1, color: accent@50%, patterns: [dash(6), gap(4)], zIndex: 1)` |

### 2.4 Which hero pins are visible

A category shows its hero pin iff **all** are true:
1. Its viewport layer flag is on (`showIncidentsLayer`, `showMemorialsLayer`, `showCreatorPinsLayer`, `showLivePinsLayer`) — these are already driven by Interest Onboarding; `HeroPinCategory.interest` maps to `MapInterest` for any direct checks.
2. Its stack (after scope + existing filters) is non-empty.
3. Memorial only: `MapVisibilityFilter.visibleMemorials(...)` is non-empty (keeps the 30s intro auto-fade / proximity reveal / `memorialsAlwaysOn`). The stack itself (and its count) is built from the full scoped+search-filtered memorial list, not just the visible subset.
4. Not in Focus Mode (§6) — hero pins are hidden while a focus is active.

Existing incident filters (`showSavedOnly`, `showMugshotsOnly`, category/severity/search) are applied **before** sorting; live pins exclude `isRedacted` and `blockedUserIdsProvider`.

Camera: once per scope/city change (never during navigation or car-follow), if any visible hero is outside the visible region, `animateCamera(newLatLngBounds(heroDisplayPositions, 96))`, capped at zoom 14.

---

## 3. Map integration summary (`map-declutter-eng`)

- `_buildMarkers` no longer loops incidents/memorials/creators/live pins. It builds a `DeclutteredHeroBundle` (§5.2) and emits one marker per `bundle.visibleStacks`, laid out with `layoutHeroPins` (§5.4) using `heroSeparationDegreesForZoom(_renderedZoom)`.
- `_buildZoomClusteredIncidentMarkers` / `_maxUnclusteredMugshotPins` become dead code for the default map; delete or leave unused-but-referenced only if analyzer is clean.
- Cameras (30s auto-fade, proximity reveal, Always On), territories, density circles, nav destination marker, route polylines, My Location FAB, nav HUD, Interest Onboarding: **unchanged**.

---

## 4. Vertical Pin Feed — UX architecture (`feed-ui-builder`)

### 4.1 Route

- `VerticalPinFeedSheet.show` pushes a full-screen `PageRouteBuilder<ExactLocationFocus>` on `Navigator.of(context, rootNavigator: true)`:
  `opaque: false`, `barrierColor: Color(0x99000000)`, enter 280ms / exit 220ms, `SlideTransition(Offset(0, 0.06) → zero)` + `FadeTransition`, `Curves.easeOutCubic`.
- `opaque: false` lets the map show through during pull-down-to-close.
- `PopScope`: Android back / iOS edge swipe closes with result `null`.
- Not a `showModalBottomSheet` (its drag-to-dismiss fights a vertical PageView).

### 4.2 Layout wireframe (portrait, 390×844 reference)

```
┌──────────────────────────────────────────────┐  status bar (SafeArea top)
│ (✕)  ● LIVE CRIME MAPS • 1 of 47 • NEWEST  ATL│  HUD 52px  ← drag zone A
│▓▓▓▓░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░│  progress 2px
├──────────────────────────────────────────┬───┤
│                                          │ ˄ │  right rail (44px chips,
│   PAGE i  (vertical PageView)            │   │   gap 10, glass)
│   = existing detail widget, embedded     │ ˅ │   Prev / Next
│     IncidentDetailSheet / Memorial… /    │   │
│     CreatorPin… / LivePinDetailCard      │ 💬│   Comments
│   own ScrollController, right inset 52   │ ⇪ │   Share
│                                          │   │
│        ╭──────────────────────────╮      │   │
│        │ ˄ Swipe up for #2 of 47  │      │   │  hint (page 0) / edge cue
│        ╰──────────────────────────╯      │   │
├──────────────────────────────────────────┴───┤
│ [ ◎  Exact Location on Map              ]    │  sticky bar 64px ← drag zone B
└──────────────────────────────────────────────┘  SafeArea bottom
```

Structure: `Scaffold(backgroundColor: bgDark)` → `Column[ HUD, Progress, Expanded(Stack[ PageView, Rail, Hint, PullIndicator ]), StickyBar ]`, wrapped in a `Transform.translate` used only by pull-down-to-close.
Background: `bgDark` + top `RadialGradient` of `accent@10%` (radius 0.9) for category identity.

### 4.3 Components

**HUD (key `feed_hud`)**
- Close: 40×40 circle, `#0B0F17@72%`, border `borderSubtle`, `Icons.close_rounded` 20, key `feed_close_button`, semantics "Close feed".
- Centre pill (key `feed_hud_counter`): bg `#0B0F17@78%`, 1px border = category accent (gradient for `indieStream` cyan→magenta, `livePins` crimson→gold), radius 20, padding 12×7. Content: 7px pulsing accent dot (opacity 0.4↔1.0, 1200ms; static if `disableAnimations`) + text `"{displayTitle} • {i+1} of {n} • {suffix}"`, 12.5 / w800 / letterSpacing 0.8; the title segment in accent, the rest `textPrimary`.
  - `suffix`: `NEWEST` at i = 0; `OLDEST` at i = n−1 (n > 1); otherwise relative age of `chronoTimestamp` (`5m ago`, `3h ago`, `2d ago`, else `MMM d, yyyy`; memorials always `MMM d, yyyy`).
  - n = 1 → `"… • 1 of 1 • NEWEST"`.
  - Long titles: pill text scales down via `FittedBox(fit: BoxFit.scaleDown)`; never ellipsizes the counter.
- Optional trailing scope chip (`scopeLabel`, e.g. `ATLANTA` / `GA` / `MY AREA`): 10.5 / w700 / `textSecondary`.
- Tap the pill → scroll current page to top (`animateTo(0, 300ms)`).

**Progress bar** (key `feed_progress`): 2px, track `borderSubtle`, fill = accent gradient, width fraction `(i+1)/n`, animates 250ms.

**Right rail** (key `feed_rail`): `Positioned(right: 8, bottom: 24)`, chips 44×44, radius 22, bg `#0B0F17@72%`, border `borderSubtle`, icon 22 `textPrimary`.

| Key | Icon | Action | State |
|---|---|---|---|
| `feed_rail_prev` | `keyboard_arrow_up_rounded` | previous page | disabled (α .35) at i = 0 |
| `feed_rail_next` | `keyboard_arrow_down_rounded` | next page | accent-filled + glow on page 0 while hint is visible; at i = n−1 → shows caught-up footer |
| `feed_rail_comments` | `mode_comment_outlined` | `controller.animateTo(maxScrollExtent, 450ms)` (thread sits at the end of every page) | hidden if no thread |
| `feed_rail_share` | `sensors_rounded` | Same share entry point the embedded widget uses (`LivePinShareSheet.show` for incident/memorial/track; copy/SMS live link for live pins) | — |

Semantics: `"Next item, {i+2} of {n}"` / `"Previous item, {i} of {n}"`.

**Sticky action bar** (key `feed_sticky_bar`): height 64 + safe bottom; bg `surfaceDark`, top border `borderSubtle`. One primary pill, full width minus 16px margins, height 48, radius 24:
- Key `feed_exact_location_button`, icon `Icons.my_location_rounded` 20, label **`Exact Location on Map`**, 15 / w800, text `#FFFFFF` (memorial: `#0B0F17`).
- Fill: liveCrime `#EF4444→#B91C1C`; memorial `#FDE68A→#F59E0B`; indieStream `#22D3EE→#EC4899`; livePins `#EF4444→#F59E0B`. Glow `accent@35%` blur 14.
- Tap → `HapticFeedback.mediumImpact()` → `Navigator.pop(context, items[i].toExactLocationFocus(i))`.
- Hidden with `AnimatedSlide` (0, 1) while the keyboard is open (`viewInsets.bottom > 0`) so the comment composer stays visible.

**Swipe hint** (key `feed_swipe_hint`, page 0 only, n > 1): pill above the sticky bar, `#0B0F17@85%`, border `accent@55%`: chevron-up bouncing (translateY 0 ↔ −6, 900ms, reverse-repeat) + `"Swipe up for #2 of {n}"` 13 / w700. Dismisses on first page change, first rail tap, or after 6s. With `disableAnimations`: static.

**Edge cue** (key `feed_edge_cue`): when the current page's inner scroll reaches its end (`extentAfter < 1`), fade in (180ms) a small chip `"˄ Swipe up for next"` at the same spot as the hint. At i = n−1 it reads `"You're all caught up"`.

**Pull indicator** (key `feed_pull_indicator`): visible while `pull != 0`. Forward pull: capsule `"˄ Release for #{i+2} • {nextTitle}"` with a 16px circular progress ring = `pull / threshold` in accent; crossing the threshold fires `HapticFeedback.lightImpact()` once and turns the ring solid. Backward pull: `"˅ Release for #{i} • {prevTitle}"`; at i = 0: `"˅ Release to close"`.

**Caught-up footer** (key `feed_end_caught_up`): at i = n−1, a forward pull or Next shows a rubber-banded footer card: `"You're all caught up • {n} of {n} • OLDEST"` + button `Back to Newest` (key `feed_back_to_newest`, `animateToPage(0, 450ms)`).

### 4.4 Gesture model — solving inner-scroll vs vertical PageView

**Problem.** Every page holds a long vertical scrollable (record + Street View + actions + live comments). A plain vertical `PageView` either never gets the drag (the inner scrollable wins the gesture arena), or pages accidentally while someone is reading comments.

**Solution: edge-armed handoff + a finger-following outer page.**

1. Outer `PageView.builder(scrollDirection: Axis.vertical, physics: const NeverScrollableScrollPhysics(), allowImplicitScrolling: false, controller: _pageController)`. The outer page is moved **only by our pull controller**, so the inner scrollable always owns normal scrolling.
2. Each page is wrapped in `ScrollConfiguration(behavior: _FeedPageScrollBehavior(gate))`, whose `getScrollPhysics` returns `_FeedHandoffScrollPhysics(gate, parent: AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()))` on every platform. The embedded widgets pass `physics: null`, so they inherit it with no change to their code.
   - `AlwaysScrollable` → short pages still emit overscroll.
   - `Clamping` → overscroll is reported as `OverscrollNotification` (iOS bounce would hide it). The pull indicator replaces the bounce.
   - `_FeedHandoffScrollPhysics.applyPhysicsToUserOffset` returns `0.0` for **vertical** positions while `gate.isPulling` is true. The content freezes while the page is being pulled; horizontal chip rows are unaffected.
3. **Arming (the anti-accident rule).** On `ScrollStartNotification` (depth 0, vertical, `dragDetails != null`), record `armedForward = metrics.extentAfter <= 1` and `armedBackward = metrics.extentBefore <= 1`. A pull can start **only if the drag began at that edge**. If a user flicks through comments and hits the bottom mid-gesture, nothing pages; the edge cue appears and the next deliberate swipe pages. Short pages are at both edges, so one swipe pages immediately.
4. **Start.** On `OverscrollNotification` with `dragDetails != null` in an armed direction → `gate.isPulling = true`. Ballistic overscroll (`dragDetails == null`, i.e. momentum) is **always ignored**, so a hard fling never skips a page.
5. **Track.** While pulling, a `Listener` around the page feeds raw `onPointerMove` `delta.dy` into the pull (both directions), plus a `VelocityTracker`. If the pull returns to 0, `isPulling = false` and the content unfreezes and scrolls normally (reversing is lossless).
6. **Follow the finger.** `_pageController.position.jumpTo(i * extent + pull)`: the next page physically slides in under the finger. At i = n−1 the forward pull is rubber-banded ×0.35 and reveals the caught-up footer. At i = 0 a backward pull translates the whole route down ×0.6 (pull-to-close) and the map shows through.
7. **Release** (`onPointerUp` / `onPointerCancel`):
   - forward commit if `pull >= 0.22 × extent` **or** (`pull >= 48` **and** `vUp >= 650 px/s`) → `animateToPage(i+1, 300ms, easeOutCubic)`.
   - backward commit with mirrored thresholds → `i−1`. At i = 0: close if `pullDown >= 0.25 × extent` or `vDown >= 900`.
   - otherwise spring back: `animateTo(i * extent, 220ms, easeOutCubic)`.
   - On commit: `HapticFeedback.selectionClick()` and `SemanticsService.announce("{title}, {i+1} of {n}")`.
8. **Dedicated swipe zones** that page **regardless** of inner scroll position: the HUD (zone A) and the sticky bar (zone B), via `GestureDetector(behavior: translucent, onVerticalDragStart/Update/End)` → the same pull controller. Taps on their buttons still win (drag needs to pass touch slop).
9. **Keyboard / composer guard.** While `viewInsets.bottom > 0` or the primary focus is an `EditableText` inside the page, inner handoff is disabled (zones A/B and the rail still work).
10. **Desktop / web.** Mouse-wheel overscroll has no `dragDetails`, so it's ignored. Use `CallbackShortcuts`: `↓` / `PageDown` / `J` → next, `↑` / `PageUp` / `K` → prev, `Esc` → close. The rail is always available.

**Four escape routes from a 200-comment thread:** (1) swipe again at the bottom edge, (2) drag the HUD, (3) drag the sticky bar, (4) tap rail Next.

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> ContentScroll: drag starts mid-content
    Idle --> Armed: drag starts at top or bottom edge
    ContentScroll --> Idle: release (momentum overscroll ignored)
    Armed --> ContentScroll: drag moves away from edge
    Armed --> Pulling: user overscroll in armed direction
    Pulling --> ContentScroll: pull returns to 0 (content unfreezes)
    Pulling --> Commit: release past 22pct or fast flick
    Pulling --> SpringBack: release below threshold
    Commit --> Idle: animateToPage done, new page at top
    SpringBack --> Idle
    Idle --> Pulling: drag on HUD or sticky bar zone
```

### 4.5 Page composition & scroll controllers

- Each page is a private `StatefulWidget` that owns **one `ScrollController`** (created in `initState`, disposed in `dispose`) and passes it to the embedded widget. This avoids the PrimaryScrollController "attached to multiple scroll views" assertion while two pages are on screen.
- Every page starts at offset 0 when it is (re)built; there is no `AutomaticKeepAlive`.
- Wrapper: `Padding(right: 52)` (rail gutter) → `ClipRRect(top 24)` → `ColoredBox(surfaceDark)` → embedded widget with `embeddedInFeed: true`.

| Category | Embedded widget | Callbacks wired from `show(...)` |
|---|---|---|
| `liveCrime` | `IncidentDetailSheet(incident, scrollController, embeddedInFeed: true, onRequestRemoval, onUpgradeToPro, onNavigate: onNavigateIncident)` | Navigate pops the feed (existing `maybePop`) then calls the map's `_startNavigationToIncident` → free FreeNavigationChoiceSheet / Pro route preview |
| `hipHopMemorial` | `MemorialDetailSheet(memorial, scrollController, embeddedInFeed: true, onUpgradeToPro, onNavigate: onNavigateMemorial)` | same pattern |
| `indieStream` | `CreatorPinDetailSheet(track, lat, lng, scrollController, embeddedInFeed: true)` | Play / Follow / 3D Stage / Share / DMCA unchanged |
| `livePins` | `LivePinDetailCard(pin, scrollController, embeddedInFeed: true)` | Report / Block / Share / thread |

**`embeddedInFeed: true` (all 3 sheets + new card):** hide the 42×4 drag handle; drop `SafeArea(bottom)` (the feed owns safe areas); set top padding to 14. Everything else renders byte-for-byte as standalone. Defaults keep all existing callers 100% backward compatible.

**Prefetch & COGS:** precache only the **next** item's mugshot / portrait asset / cover art (`precacheImage`, via the existing mugshot proxy for `.gov` URLs). **Never** prefetch Static Street View or 3D tiles. Static Street View renders only on built pages (Pro-gated as today), and 3D needs an explicit tap (Pro or Rewarded Peek).

**Live updates:** the feed shows a **snapshot** list taken at open; comments and votes stay realtime through `CommunityThreadSection`. Exception: `livePins` watches `blockedUserIdsProvider`. If the current pin's creator gets blocked, remove that page, keep the index clamped, and show a SnackBar `"Blocked {name}. Their posts are hidden."`. If the list becomes empty, close the feed.

**Popping actions:** any embedded action that pops its navigator (Navigate, non-Pro 3D → `/pro`) closes the feed with result `null`. This matches standalone behaviour and is intended.

### 4.6 Motion & accessibility tokens

| Token | Value |
|---|---|
| Page commit | 300ms `Curves.easeOutCubic` |
| Spring back | 220ms `Curves.easeOutCubic` |
| Back to Newest | 450ms `Curves.easeInOutCubic` |
| Route in / out | 280ms / 220ms |
| Commit threshold | 22% of page extent, or ≥48px with ≥650 px/s |
| Close threshold (i = 0) | 25% of extent, or ≥900 px/s |
| Last-page rubber band | ×0.35 |
| Reduce motion (`MediaQuery.disableAnimations`) | `jumpToPage`, static hint/dot, no route slide |
| Min touch target | 44×44 (rail, close); 48 tall (sticky CTA) |
| Text scale | HUD uses `FittedBox`; sticky label `maxLines: 1` with scaleDown |

### 4.7 `LivePinDetailCard` content (port of `_LivePinCard` expanded state)

From top to bottom: accent by `targetType` (incident crimson / track purple / memorial amber, as today) → preview image (proxied via `AppEnv` mugshot proxy when proxyable; placeholder if empty) → **Presumed Innocent disclaimer** (`ComplianceConstants.presumedInnocentDisclaimer`) whenever `targetType == incident` → title, subtitle, `creatorName` + relative activity, quoted `initialComment` → share link actions (Copy / SMS, `pin.shareUrl`) → overflow **Report pin** (`ReportContentDialog.show`) + **Block creator** (`ReportContentDialog.confirmBlockUser` → `communityActionsProvider.blockUser`), hidden for your own pins → `CommunityThreadSection(livePinId: pin.id)` (comments, up/down votes, comment Report/Block). Redacted pins never reach the card (filtered upstream); the card still renders a "Content removed" placeholder if `isRedacted`.

---

## 5. Shared Dart contracts (exact)

### 5.1 `lib/features/map/domain/decluttered_pin_feed.dart` — owner `pin-sort-engine`

Pure Dart. Allowed imports: `dart:math`, `../../community/domain/community_models.dart`, `../../geo_radio/domain/track_model.dart`, `../../incidents/domain/incident_model.dart`, `../../incidents/domain/incident_repository.dart` (for `MapScope`), `../../memorials/domain/memorial_model.dart`, `map_interest.dart`. **No** `package:flutter`, no Firebase, no Riverpod. Hand-written value classes (no codegen).

```dart
enum HeroPinCategory {
  liveCrime(
    wireValue: 'live_crime',
    displayTitle: 'LIVE CRIME MAPS',
    shortLabel: 'Live Crime',
    interest: MapInterest.mugshotsArrests,
    accentArgb: 0xFFEF4444,
    secondaryArgb: 0xFFFB7185,
    markerZIndex: 13,
  ),
  hipHopMemorial(
    wireValue: 'hip_hop_memorial',
    displayTitle: 'HIP-HOP MEMORIALS',
    shortLabel: 'Memorials',
    interest: MapInterest.hipHopMemorials,
    accentArgb: 0xFFF59E0B,
    secondaryArgb: 0xFFFDE68A,
    markerZIndex: 12,
  ),
  indieStream(
    wireValue: 'indie_stream',
    displayTitle: 'INDIE STREAMS & PODCASTS',
    shortLabel: 'Indie Streams',
    interest: MapInterest.creatorPins,
    accentArgb: 0xFF22D3EE,
    secondaryArgb: 0xFFEC4899,
    markerZIndex: 14,
  ),
  livePins(
    wireValue: 'live_pins',
    displayTitle: 'LIVE PINS',
    shortLabel: 'Live Pins',
    interest: MapInterest.livePinsCommunity,
    accentArgb: 0xFFEF4444,
    secondaryArgb: 0xFFF59E0B,
    markerZIndex: 11,
  );

  const HeroPinCategory({
    required this.wireValue,
    required this.displayTitle,
    required this.shortLabel,
    required this.interest,
    required this.accentArgb,
    required this.secondaryArgb,
    required this.markerZIndex,
  });

  final String wireValue;
  final String displayTitle;
  final String shortLabel;
  final MapInterest interest;
  final int accentArgb;
  final int secondaryArgb;
  final int markerZIndex;

  /// `hero_live_crime`, `hero_hip_hop_memorial`, `hero_indie_stream`, `hero_live_pins`.
  String get heroMarkerId => 'hero_$wireValue';

  /// Canonical display order (== `values` order).
  static const List<HeroPinCategory> displayOrder = <HeroPinCategory>[
    liveCrime, hipHopMemorial, indieStream, livePins,
  ];
}

/// Immutable "go to this exact spot" request emitted by the feed.
class ExactLocationFocus {
  const ExactLocationFocus({
    required this.category,
    required this.itemId,
    required this.title,
    required this.subtitle,
    required this.lat,
    required this.lng,
    required this.initialFeedIndex,
  });

  final HeroPinCategory category;
  final String itemId;
  final String title;
  final String subtitle;
  final double lat;          // EXACT item latitude (never the displaced hero position)
  final double lng;          // EXACT item longitude
  final int initialFeedIndex; // index of this item in the sorted stack when emitted

  ExactLocationFocus copyWith({int? initialFeedIndex});
  @override bool operator ==(Object other);   // all 7 fields
  @override int get hashCode;                 // Object.hash(all 7 fields)
  @override String toString();
}

/// One page of a vertical feed. Sealed → exhaustive `switch` in the UI.
sealed class HeroFeedItem {
  const HeroFeedItem();
  HeroPinCategory get category;
  String get id;
  String get title;
  String get subtitle;
  double get lat;
  double get lng;
  /// Sort key; `null` sorts last (oldest).
  DateTime? get chronoTimestamp;

  ExactLocationFocus toExactLocationFocus(int feedIndex) => ExactLocationFocus(
        category: category, itemId: id, title: title, subtitle: subtitle,
        lat: lat, lng: lng, initialFeedIndex: feedIndex,
      );
}

final class IncidentFeedItem extends HeroFeedItem {
  const IncidentFeedItem(this.incident);
  final Incident incident;
  // category => liveCrime; id => incident.id; title => incident.title;
  // subtitle => '${incident.placeName} • ${incident.cityName}, ${incident.stateCode}';
  // lat/lng => incident.geo.latitude / longitude;
  // chronoTimestamp => incident.allegedOffender?.bookingDate ?? incident.occurredAt;
  bool get hasMugshot; // offender != null && !redacted && bookingPhotoUrl non-blank
}

final class MemorialFeedItem extends HeroFeedItem {
  const MemorialFeedItem(this.memorial);
  final HipHopMemorial memorial;
  // category => hipHopMemorial; title => memorial.artistName;
  // subtitle => '${memorial.landmarkName} • ${memorial.cityName}, ${memorial.stateCode}';
  // chronoTimestamp => parseMemorialDateLabel(memorial.dateLabel);
}

final class TrackFeedItem extends HeroFeedItem {
  const TrackFeedItem({
    required this.track,
    required this.lat,       // from CreatorPinPlacement (presentation) — passed in
    required this.lng,
    required this.cityLabel,
  });
  final IndieTrack track;
  @override final double lat;
  @override final double lng;
  final String cityLabel;
  // category => indieStream; id => track.id;
  // title => '${track.artistName} — ${track.title}'; subtitle => '${track.genre} • $cityLabel';
  // chronoTimestamp => track.rightsWarranty.signedAt;   // upload timestamp
}

final class LivePinFeedItem extends HeroFeedItem {
  const LivePinFeedItem(this.pin);
  final LivePin pin;
  // category => livePins; title => pin.title; subtitle => pin.subtitle;
  // lat/lng => pin.lat / pin.lng; chronoTimestamp => pin.createdAt;
}

// ---- Chronological sorters: newest → oldest. Pure, stable, never mutate input,
// ---- return unmodifiable lists. Final tie-break is always `id` ascending.
List<Incident> sortIncidentsChronological(Iterable<Incident> incidents);
List<HipHopMemorial> sortMemorialsChronological(Iterable<HipHopMemorial> memorials);
List<IndieTrack> sortTracksChronological(Iterable<IndieTrack> tracks);
List<TrackFeedItem> sortTrackItemsChronological(Iterable<TrackFeedItem> items);
List<LivePin> sortLivePinsChronological(Iterable<LivePin> pins);

/// Generic: chronoTimestamp desc (null last) → id asc.
List<HeroFeedItem> sortFeedItemsChronological(Iterable<HeroFeedItem> items);

/// Lenient UTC parser: "Sep 13, 1996", "Sept 13, 1996", "September 13, 1996",
/// "Sep 13 1996", "Sep 1996", "September 1996", "1996", ISO "1996-09-13".
/// Month-only → day 1; year-only → Jan 1. Returns null when unparseable.
DateTime? parseMemorialDateLabel(String raw);

/// "1".."99", then "99+". Values < 1 render "1".
String formatStackCount(int count);

/// Scope gate for categories that the repository doesn't scope yet.
/// (Incidents are already scoped by `scopedIncidentsProvider`.)
class HeroScope {
  const HeroScope({
    required this.scope,
    required this.activeCitySlug,
    required this.activeStateCode,
    required this.centerLat,
    required this.centerLng,
    this.areaRadiusMeters = 8046.72, // 5 mi
  });
  final MapScope scope;
  final String activeCitySlug;
  final String activeStateCode;
  final double centerLat;
  final double centerLng;
  final double areaRadiusMeters;

  bool includesMemorial(HipHopMemorial m);  // city: citySlug==; state: stateCode== (case-insens.); area: haversine<=radius
  bool includesTrack(TrackFeedItem t);      // city: track.citySlug==; state: track.stateCode==; area: haversine(t.lat,t.lng)<=radius
  bool includesLivePin(LivePin p);          // city: normalized cityKey startsWith activeCitySlug OR haversine<=40km;
                                            // state: haversine<=250km; area: haversine<=radius
}

class HeroPinStack {
  const HeroPinStack({required this.category, required this.items});
  final HeroPinCategory category;
  final List<HeroFeedItem> items; // newest → oldest, unmodifiable, all same category
  int get totalCount => items.length;
  bool get isEmpty => items.isEmpty;
  HeroFeedItem? get hero => items.isEmpty ? null : items.first;
  String get stackBadgeLabel => formatStackCount(totalCount);
  /// Index of [itemId], or -1.
  int indexOfItemId(String itemId);
  /// Reopen helper: indexOfItemId(focus.itemId) if >= 0, else focus.initialFeedIndex clamped to [0, n-1].
  int resolveFocusIndex(ExactLocationFocus focus);
}

class DeclutteredHeroBundle {
  const DeclutteredHeroBundle(this.stacks);

  /// Sorts every category, drops redacted live pins and blocked creators,
  /// and leaves disabled categories as empty stacks.
  factory DeclutteredHeroBundle.build({
    required Iterable<Incident> incidents,
    required Iterable<HipHopMemorial> memorials,
    required Iterable<TrackFeedItem> tracks,
    required Iterable<LivePin> livePins,
    Set<String> blockedUserIds = const <String>{},
    Set<HeroPinCategory> enabledCategories = const <HeroPinCategory>{
      HeroPinCategory.liveCrime, HeroPinCategory.hipHopMemorial,
      HeroPinCategory.indieStream, HeroPinCategory.livePins,
    },
  });

  final Map<HeroPinCategory, HeroPinStack> stacks; // always has all 4 keys

  HeroPinStack stackFor(HeroPinCategory category);
  /// Enabled + non-empty, in displayOrder. length <= 4.
  List<HeroPinStack> get visibleStacks;
  int get heroPinCount => visibleStacks.length;
}
```

### 5.2 Sort rules (newest → oldest)

| Category | Primary key (desc) | Tie-breaks (in order) |
|---|---|---|
| `liveCrime` | `allegedOffender?.bookingDate ?? occurredAt` | has mugshot first → severity `critical > high > medium > low` → `id` asc |
| `hipHopMemorial` | `parseMemorialDateLabel(dateLabel)` (null last) | `artistName` asc (case-insensitive) → `id` asc |
| `indieStream` | `rightsWarranty.signedAt` | `boostedUntil` desc (null last) → `id` asc |
| `livePins` | `createdAt` | `lastActivityAt` desc → `id` asc |

All 69 seeded memorial labels match `MMM d, yyyy` (verified); the parser must still accept the lenient formats above.

### 5.3 `lib/features/map/domain/hero_pin_layout.dart` — owner `pin-sort-engine`

Pure Dart (`dart:math` + `decluttered_pin_feed.dart`).

```dart
class HeroPinPlacement {
  const HeroPinPlacement({
    required this.category,
    required this.exactLat,
    required this.exactLng,
    required this.displayLat,
    required this.displayLng,
  });
  final HeroPinCategory category;
  final double exactLat, exactLng;     // hero item's true coordinates
  final double displayLat, displayLng; // where the marker is drawn
  bool get isDisplaced => displayLat != exactLat || displayLng != exactLng;
}

/// ≈64 screen px at [zoom], expressed in degrees of latitude; never below 0.0025.
/// formula: max(0.0025, 64 * 360 / (256 * pow(2, zoom)))
double heroSeparationDegreesForZoom(double zoom);

/// Deterministic, order-independent layout (results returned in displayOrder).
/// Any heroes closer than [minSeparationDegrees] (lng scaled by cos(lat)) form a group;
/// a group is spread around its centroid on fixed category slots at radius
/// 0.75 * minSeparationDegrees: liveCrime = N (90°), hipHopMemorial = E (0°),
/// indieStream = S (270°), livePins = W (180°); lng offset divided by cos(lat) (clamped ≥ 0.25).
/// Non-overlapping heroes keep display == exact.
List<HeroPinPlacement> layoutHeroPins(
  List<HeroFeedItem> heroes, {
  double minSeparationDegrees = 0.0025,
});
```

`map-declutter-eng` calls `layoutHeroPins(bundle.visibleStacks.map((s) => s.hero!).toList(), minSeparationDegrees: heroSeparationDegreesForZoom(_renderedZoom))`. Focus always uses exact coordinates.

### 5.4 `lib/features/map/presentation/widgets/vertical_pin_feed_sheet.dart` — owner `feed-ui-builder`

```dart
class VerticalPinFeedSheet extends ConsumerStatefulWidget {
  const VerticalPinFeedSheet({
    super.key,
    required this.category,
    required this.items,
    this.initialIndex = 0,
    this.onRequestRemoval,
    this.onUpgradeToPro,
    this.onNavigateIncident,
    this.onNavigateMemorial,
    this.scopeLabel,
  });

  final HeroPinCategory category;
  final List<HeroFeedItem> items;          // already sorted newest → oldest, same category
  final int initialIndex;
  final void Function(Incident incident)? onRequestRemoval;
  final VoidCallback? onUpgradeToPro;
  final void Function(Incident incident)? onNavigateIncident;
  final void Function(HipHopMemorial memorial)? onNavigateMemorial;
  final String? scopeLabel;

  /// Pushes the full-screen feed. Returns immediately with `null` (no route) when
  /// [items] is empty. [initialIndex] is clamped to [0, items.length - 1].
  /// When the user taps "Exact Location on Map", the route pops with the focus;
  /// AFTER the pop completes, [onGoToExactLocation] is invoked exactly once,
  /// and the same focus is returned. Close / back / Navigate → returns null and
  /// the callback is not called.
  static Future<ExactLocationFocus?> show(
    BuildContext context, {
    required HeroPinCategory category,
    required List<HeroFeedItem> items,
    int initialIndex = 0,
    required void Function(ExactLocationFocus focus) onGoToExactLocation,
    void Function(Incident incident)? onRequestRemoval,
    VoidCallback? onUpgradeToPro,
    void Function(Incident incident)? onNavigateIncident,
    void Function(HipHopMemorial memorial)? onNavigateMemorial,
    String? scopeLabel,
  });

  @override
  ConsumerState<VerticalPinFeedSheet> createState();
}

/// Presentation-only styling helper (same file).
extension HeroPinCategoryStyle on HeroPinCategory {
  Color get accent => Color(accentArgb);
  Color get secondary => Color(secondaryArgb);
  IconData get icon;                 // per §2.1
  Gradient get ctaGradient;          // per §4.3 sticky bar
  Color get ctaForeground;           // white, memorial #0B0F17
}
```

Debug asserts: every item's `category == category`.

### 5.5 Embedded params on existing widgets — owner `feed-ui-builder` (all optional, default = current behaviour)

```dart
IncidentDetailSheet({..., ScrollController? scrollController, bool embeddedInFeed = false});
MemorialDetailSheet({..., ScrollController? scrollController, bool embeddedInFeed = false});
CreatorPinDetailSheet({required track, required lat, required lng,
                       ScrollController? scrollController,   // NEW → its internal SingleChildScrollView
                       bool embeddedInFeed = false});        // NEW
```

`lib/features/community/presentation/widgets/live_pin_detail_card.dart` (NEW):

```dart
class LivePinDetailCard extends ConsumerWidget {
  const LivePinDetailCard({
    super.key,
    required this.pin,
    this.scrollController,
    this.embeddedInFeed = false,
  });
  final LivePin pin;
  final ScrollController? scrollController;
  final bool embeddedInFeed;
}
```

Do **not** add an inline "Exact Location" button inside the sheets; the sticky bar owns it, so it isn't duplicated.

### 5.6 Widget keys (tests depend on these)

| Key | Widget |
|---|---|
| `vertical_pin_feed` | feed root |
| `vertical_pin_feed_page_view` | outer PageView |
| `vertical_pin_feed_page_{index}` | page wrapper |
| `feed_hud`, `feed_hud_counter`, `feed_close_button`, `feed_progress` | HUD |
| `feed_hud_drag_zone`, `feed_sticky_drag_zone` | swipe zones A / B |
| `feed_rail_prev`, `feed_rail_next`, `feed_rail_comments`, `feed_rail_share` | rail |
| `feed_exact_location_button` | sticky CTA |
| `feed_swipe_hint`, `feed_edge_cue`, `feed_pull_indicator`, `feed_end_caught_up`, `feed_back_to_newest` | cues |
| `focus_location_banner`, `focus_back_to_feed`, `focus_show_all_hero_pins` | map focus banner |
| Marker ids `hero_*`, `focus_exact_location`; Circle ids `focus_halo_inner`, `focus_halo_outer` | map |

Testing tip: with the outer physics set to `NeverScrollable`, `tester.drag` on page content scrolls the content. Drive paging with `tester.tap(find.byKey(Key('feed_rail_next')))`, or `tester.fling(find.byKey(Key('feed_hud_drag_zone')), Offset(0, -400), 1200)` then `pumpAndSettle`. Use a tall surface (`tester.view.physicalSize = Size(1170, 2532); devicePixelRatio = 3`).

---

## 6. Exact Location Focus Mode (`map-declutter-eng`)

**Trigger:** `onGoToExactLocation(focus)` (called after the feed has popped).

1. Store `ExactLocationFocus? _activeFocus` (screen state; no Freezed change required) and remember `_focusSourceItems = bundle.stackFor(focus.category).items` (snapshot for reopen).
2. Camera: if not navigating, `setCarFollowMode(false)` first. Then animate to `CameraPosition(target: LatLng(focus.lat, focus.lng), zoom: 16.2, tilt: 40, bearing: current)`. Extend `_focusCoordinate` with an optional `tilt` instead of calling `animateCamera` ad hoc, so `mapControllerProvider` stays the source of truth.
3. Markers while focused: **hide all 4 hero pins**. Add one marker `focus_exact_location` at the exact coordinates, using the item's **own** category pin without a stack band (mugshot / badge, memorial portrait, creator cover (no bounce), live bubble), `zIndexInt: 20`, `anchor (0.5, 1.0)`, `InfoWindow.noText`. `onTap` = Back to Feed.
4. Halo circles: `focus_halo_inner` radius 18 m, fill `accent@20%`, stroke `accent@90%` 2px; `focus_halo_outer` radius 55 m, fill transparent, stroke `accent@45%` 1px. Both `zIndex 2`.
5. **Focus banner** (key `focus_location_banner`), bottom-floating, above the My Location FAB and nav HUD:
   - Container `Color(0xEB0E1624)`, 1px border `accent@55%`, radius 18, padding 12×10, horizontal margin 12, `AnimatedSlide` in from (0, 0.4) over 240ms.
   - Row: 34px disc (category gradient + `icon`, white) · Column[`EXACT LOCATION` 10.5 / w800 / ls 1.1 / accent; `title` 14 / w700 / textPrimary / 1 line; `subtitle` 12 / textSecondary / 1 line].
   - Actions row: **`Back to Feed`** (key `focus_back_to_feed`, `Icons.keyboard_arrow_up_rounded`, tonal: bg `accent@18%`, fg accent) and **`Show All {k} Hero Pins`** (key `focus_show_all_hero_pins`, TextButton `textSecondary`; k = `bundle.heroPinCount`; with all four enabled it reads `Show All 4 Hero Pins`).
6. **Back to Feed:** `VerticalPinFeedSheet.show(category: focus.category, items: _focusSourceItems, initialIndex: HeroPinStack(...).resolveFocusIndex(focus), onGoToExactLocation: _enterFocus, …)`. Focus stays active until the user picks a new focus or resets.
7. **Show All Hero Pins** / Android back (`PopScope` while focused): clear `_activeFocus`, remove the focus marker and circles, restore the hero pins; the camera does not move.
8. A new focus from the feed replaces the old one.

---

## 7. Legal & monetization guardrails (must survive inside the feed)

| Guardrail | How the design keeps it |
|---|---|
| **Presumed Innocent** | `AllegedOffenderCard` renders inside every embedded `IncidentDetailSheet` page unchanged; `LivePinDetailCard` shows `ComplianceConstants.presumedInnocentDisclaimer` for incident-type pins. Hero markers carry no names or charges (no info window text). |
| **100% Free Record Removal** | `onRequestRemoval` is threaded from `CrimeMapScreen.widget.onRequestOffenderRemoval` → `show(...)` → every incident page. `MugshotRemovalSheet` stays ad-free; no rewarded/ads surfaces on removal. |
| **Apple 1.2 UGC** | Report + Block on comments (`CommunityThreadSection`), live pins (`LivePinDetailCard`); blocked creators are filtered from the hero bundle and live in the feed. |
| **Apple 1.4.4** | No new copy that implies evading police or locating individuals; CTA copy is "Exact Location on Map" for the record/landmark location only. No banned strings. |
| **DMCA Safe Harbor** | `CreatorPinDetailSheet`'s "Report Copyright Infringement (DMCA)" renders on every indie page. |
| **Pro Maps COGS gating** | Navigate → free FreeNavigationChoiceSheet vs Pro route preview (existing map callbacks). Static Street View stays Pro-gated per built page, with no prefetch. 3D Flyover = Pro / Rewarded 3D Peek, tap-only. Feed open/scroll triggers **zero** Directions, Places, or 3D Tiles calls. |
| **Ads** | No ads inside the feed in this release (keeps focus and avoids ad-adjacent-to-mugshot issues). |

---

## 8. File ownership & acceptance checklist

| Owner | Files | Done when |
|---|---|---|
| `pin-sort-engine` | `lib/features/map/domain/decluttered_pin_feed.dart`, `lib/features/map/domain/hero_pin_layout.dart`, `test/features/map/decluttered_pin_feed_test.dart` | §5.1–5.3 signatures exact; tests: sort order + tie-breaks for all 4, all 69 memorial labels parse non-null, lenient formats, empty/single lists, bundle ≤ 4 visible stacks, blocked/redacted filtered, `resolveFocusIndex`, layout separation ≥ min for 2–4 colocated heroes, determinism |
| `feed-ui-builder` | `vertical_pin_feed_sheet.dart`, `live_pin_detail_card.dart`, embedded params on 3 sheets, `test/features/map/vertical_pin_feed_sheet_test.dart` | Rail Next / HUD fling moves page 0 → 1 in sorted order; HUD shows `1 of N • NEWEST` → `2 of N`; Presumed Innocent + Free Removal visible on incident pages; CTA pops with `ExactLocationFocus` of the **visible** item (exact lat/lng, `initialFeedIndex == i`) and the callback fires once; empty list → no route; existing incident/memorial/community tests still green |
| `map-declutter-eng` | `crime_map_screen.dart`, `map_marker_icon_service.dart`, (`map_controller.dart`, `map_viewport_state.dart`, `scope_toggle_bar.dart` only if needed), `test/features/map/map_declutter_integration_test.dart` | ≤ 1 marker per category with `hero_*` ids in City and State scope; stack band only when n ≥ 2; cache key includes label; focus enter/reopen/reset transitions; cameras/nav/FAB/onboarding unchanged |

---

## 9. Overrides of coordinator briefs (read this, all three engineers)

1. **Model name:** there is no `CrimeIncident`; use `Incident` (`lib/features/incidents/domain/incident_model.dart`).
2. **Field name:** `ExactLocationFocus.initialFeedIndex` (not `feedIndex`).
3. **Track chronology:** `IndieTrack` has no `createdAt`. Use `rightsWarranty.signedAt` (the upload / rights-signing timestamp). Do not add fields to `IndieTrack`.
4. **Live pin chronology:** primary key `createdAt` desc (the user asked for the newest pin), tie-break `lastActivityAt` desc. The hero is the newest pin, not the most active.
5. **Hero separation:** the fixed `0.0025°` is sub-pixel at city/state zoom. Use `heroSeparationDegreesForZoom(zoom)` (≈64px, floor 0.0025°).
6. **`VerticalPinFeedSheet.show` returns `Future<ExactLocationFocus?>`** and also invokes `onGoToExactLocation` after the pop (makes tests and map wiring trivial).
7. **Focus marker:** reuse the item's own category pin + halo circles. No new `buildFocusPin` painter is required.
