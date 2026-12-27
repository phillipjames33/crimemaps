# Crime Maps — "Roots & Streams" Master Engineering, UX & Growth Plan
**Interactive Musical Lineage Graph, 30-Second Audio Preview Engine & Cultural Geo-Discovery Flywheel**

| Document Metadata | Value |
| :--- | :--- |
| **Feature Pillar** | **HipHop Family Tree** (originally designed as *Roots & Streams* — `/roots`, `/roots/a/:mbid`, CAP `https://hiphopmaps.com/trail/:id`, CAP `https://hiphopmaps.com/r/dna/:id`) |
| **Production Domains** | **`https://hiphopmaps.com`** (HipHop Maps, fallback `https://crimemaps-515702.web.app`) · **`https://411appstore.com`** (411 AppStore messenger distribution, fallback `https://appstore-411.web.app`) |
| **Target Stack** | Flutter (Android, iOS, Web) + Riverpod (`@riverpod`) + Freezed v3 + `hive_ce` + `just_audio` / `audio_service` + Firebase (`crimemaps-515702` Firestore, Cloud Functions v2 Node 22, Cloud Run ETL, Multi-Site Hosting) + Optional PostgreSQL Scale Layer |
| **Monetization Alignment** | Compounds Engines **E1** (Crime Maps Pro Subs & Web2App), **E2** (AdMob Adaptive Banner & Rewarded Video), **E3** (Indie Creator Lineage Geo-Boosts), **E4** (Apple Music Affiliates), and **E5** (Museums / HBCU / Radio B2B Licensing) toward the **2027 $1M+/Mo Net Profit Plan** |
| **Planning Status** | **Master Synthesis Complete (Planning Only — Zero Repo Code Edited)** · Ready for Founder Sign-Off |

---

## 1. Executive Plan Overview & System Architecture

### 1.1 Strategic Thesis: Why "Roots & Streams" Belongs Inside Crime Maps
Music streaming giants (Spotify, Apple Music) treat music as flat algorithmic playlists disconnected from **geography, history, documented human mentorship, and local independent creators**. Museum kiosks have rich lineage stories, but zero daily commuter habit, zero live GPS map, and zero creator marketplace.

Crime Maps already operates **four live production assets** on `crimemaps-515702` that no music app possesses:
1. **69 Coast-to-Coast Hip-Hop Cultural Memorials (`mem-*`)** with ~500m GPS proximity reveal and verified documentary citations.
2. **Dark Obsidian Car-Navigation Map (`/map`)** across 11+ U.S. metros (`Atlanta`, `Chicago`, `Los Angeles`, `New York`, `Memphis`, `Detroit`, `Miami`, `Houston`, `Dallas`, `San Francisco`, `Savannah`) with historical neighborhood context.
3. **In-Car Indie Geo-Radio & `PersistentMiniPlayer`** (`just_audio` + `audio_service`) with a rights-verified **Creator Portal** (`100%` ownership warranty) and RevenueCat **Geo-Boost** consumables.
4. **CAP Living Share Engine** (`@resvg/resvg-wasm` + `qrcode` server-side OG image renderer + `<50 KB` static Hosting micro-shells).

**Roots & Streams** connects those four assets into a self-reinforcing cultural discovery loop: users tap any Hip-Hop Memorial or search any artist from 1920s Delta Blues to 2026 Hip-Hop, explore cited **Mentors (`ROOTS ▲`)**, **Peers (`PEERS ◀▶`)**, and **Followers (`STREAMS ▼`)**, audition **100% legal 30-second previews** directly from Apple iTunes / Deezer CDNs, discover **Local Indie Descendants** from that city, and share a **Living Musical Trail / Sonic DNA Passport** into group chats.

### 1.2 End-to-End Architecture Diagram

```mermaid
flowchart TD
  subgraph Sources["1. External Music & Provenance Sources"]
    WD["Wikidata Weekly Dump (CC0 P737, P1066, P434, P19, P18)"]
    MB["MusicBrainz Dump + 1 req/1.1s Delta (CC0 MBID Rosetta Stone, url-rels, ISRCs)"]
    WP["Wikipedia Action API + Commons extmetadata (CC-BY-SA Quotes & Image Licenses)"]
    DC["Discogs + Optional Last.fm APIs (Secret Manager Throttled Enrichment)"]
    IT["Apple iTunes Lookup API (Primary 30s Previews, 7d Metadata TTL)"]
    DZ["Deezer API (Fallback 30s Previews, ~5m Signed hdnea URL)"]
  end

  subgraph ETL["2. Offline Bulk ETL & Scale Graph Engine"]
    CRJ["Cloud Run Batch Job + Scheduled Cloud Functions v2 (Node 22, etlRunId)"]
    GEM["Gemini Flash JSON Extractor (temp 0.0, conf >= 0.70, Verbatim Quotes)"]
    VER["ETL Verify Gate (Cycle Check, Musician Filter, Era Sanity, License Audit)"]
    PG["Optional Phase-2 PostgreSQL Canonical Store (Recursive CTE + Bidirectional BFS)"]
  end

  subgraph Firebase["3. Firebase Pre-Materialized Read Model (crimemaps-515702)"]
    RA["Firestore roots_artists/{mbid} (O(1) 1-Doc Read: Profile + Top-20 1-Hop Ego Buckets)"]
    RE["Firestore roots_edges/{edgeId} (Lazy Citations Array + Sample ISRCs)"]
    RT["Firestore roots_tracks/{id} (Preview Metadata + Native expiresAt TTL)"]
    TR["Firestore roots_trails/{trailId} & users/{uid}/roots_bookmarks"]
    PC["Existing pin_comments/roots_edge_{edgeId} & tracks.influenceMbids[]"]
    CF["Cloud Functions v2 (createRootsTrail, renderTrailOg WASM, resolveDeezerPreview, findSixDegreesPath)"]
  end

  subgraph Client["4. Flutter Mobile & Web App + Local Hive Cache"]
    HV["hive_ce Offline Boxes (250 Ego LRU, 250KB 5k Search Pack, Guest Wristband)"]
    UI["Top-Level GoRoutes /roots & /roots/a/:mbid (Mobile Arc, Tablet Radial, Web 3-Col)"]
    APS["AudioPlayerService Split: PlaybackSource {indie, preview} (Direct Apple/Deezer CDN)"]
    MP["PersistentMiniPlayer (Mounted in Shell & RootsScreen, 44dp Ring + Store Pill)"]
    BR["Bidirectional Bridges (69 Memorials <-> Roots <-> 11+ U.S. Metro Maps <-> Indie Descendants)"]
  end

  subgraph Viral["5. CAP Shareable Wristband & Web2App Funnel"]
    CAP["Hosting /trail/{id} & /r/dna/{id} (Tier-A <= 50KB Static HTML/SVG + HTML5 Audio)"]
    EXP["Browser-Side Playlist Export (Apple MusicKit JS + Optional Spotify PKCE)"]
  end

  WD --> CRJ
  MB --> CRJ
  WP --> GEM --> CRJ
  DC --> CRJ
  IT --> CRJ
  CRJ --> VER
  VER --> RA
  VER --> RE
  VER --> RT
  VER -.->|"Scale Trigger >100k Artists"| PG
  PG -.->|"Materialize Top Ego Buckets"| RA

  RA --> HV --> UI
  RE --> UI
  RT --> APS
  PC <--> UI
  BR <--> UI

  DZ -->|"Edge-Cached 180s Resolver"| CF
  CF --> APS
  IT -->|"Direct audio-ssl.itunes.apple.com Stream"| APS
  DZ -->|"Direct cdnt-preview.dzcdn.net Stream"| APS
  APS --> MP

  UI -->|"Save Wristband / Sonic DNA"| TR
  TR --> CF --> CAP
  CAP --> EXP
  CAP -->|"Deferred Deep Link / Web2App"| UI
```

### 1.3 Devil's Advocate Architectural Verdicts (Cross-Agent Reconciliation)

> [!WARNING]
> **Critical Repo Traps Caught During Swarm Audit (Must Obey Before Writing Any Code):**
> 1. **Shared Audio Player Hijack Trap (`GeoRadioController`):** Today, `GeoRadioController.build()` listens globally to `AudioPlayerService.completedStream -> next()` and `skipNextStream -> next()`. Playing a 30s preview on the unsplit player causes preview completion to **auto-launch an Indie track**, breaks lock-screen `⏭`, and shows stale Indie metadata. **Verdict:** Phase P0 splits `AudioPlayerService` via `enum PlaybackSource { indie, preview }` before building any UI.
> 2. **Root-Navigator Mini-Player Cover Trap (`app_router.dart`):** Adding `/roots` as a new `StatefulShellBranch` would trigger `AdService.maybeShowTransitionInterstitial` on tab switches (`didUpdateWidget` L252). Pushing `/roots` as a top-level `GoRoute` (`parentNavigatorKey: _rootNavigatorKey`, matching `/creator` at L181) avoids interstitials and keeps the 5-tab map-first bottom bar clean — **HOWEVER**, a root route covers the shell's `bottomNavigationBar` (L296). **Verdict:** `/roots` and `/roots/a/:mbid` are top-level `GoRoute`s AND `RootsScreen` mounts `PersistentMiniPlayer()` directly in its own `Scaffold.bottomNavigationBar` (backed by global Riverpod providers for zero audio dropout).
> 3. **Firestore `users/{userId}` Wildcard Rule Shadowing (`firestore.rules` L135):** `users/{userId}` currently has a wildcard `match /{subCollection}/{docId}` rule excluding `['blocked_users']`. **Verdict:** Must update L135 to `!(subCollection in ['blocked_users', 'roots_bookmarks'])` so `roots_bookmarks` validation cannot be bypassed.
> 4. **Deezer ~5-Minute `hdnea` HMAC Expiry vs. iTunes 7-Day Cache:** Live API testing proved Deezer `preview` URLs expire in **~5 minutes** (`hdnea=exp=...`), whereas iTunes `previewUrl`s remain stable for days. **Verdict:** Cache iTunes `previewUrl`s in Firestore (`+7d` `expiresAt`), but store only `deezerTrackId` for Deezer fallbacks and resolve fresh URLs on-demand via a 180-second edge-cached Cloud Function.
> 5. **Firestore-First Day 1, Postgres at Scale:** Do **not** stand up managed Neo4j or Cloud SQL for MVP. Pre-materialized `roots_artists/{mbid}` documents (~15–25 KB) deliver **1-document-read (`O(1)`)** mobile ego-graphs at near-`$0` fixed cost; introduce PostgreSQL (`Schema A` below) only when scaling past **100k+ artists / 500k+ edges** or arbitrary un-cached SQL analytics.

### 1.4 Bidirectional Bridges Across Crime Maps
- **Memorials → Roots (Grief-Safe Tribute Bridge):** Every `MemorialDetailSheet` across our **69 curated `mem-*` memorials** gets a primary `"Explore Musical Roots & Streams →"` CTA linking deterministically via a static `memorial_mbid_map.json` to `/roots/a/{mbid}?src=memorial`. **Strict rule:** When `src=memorial`, suppress all AdMob banners, Pro upsells, and paid Boost slots (`AdService` sensitive-flow flag).
- **Roots → Crime Maps (`$0` Native Map Bridge):** Artist cards with a mapped U.S. `citySlug` render `"📍 Atlanta, GA · View on Map →"` (`mapController.setActiveCity(citySlug)` + `go('/map')`), or `"Notify me when added"` as a city-expansion demand signal, plus a gold `"Memorial Pin"` chip whenever `memorialIds[]` is non-empty.
- **Creator Portal → Local Indie Descendants:** Creators uploading 100%-owned tracks pick up to **3 mentors** (`tracks.influenceMbids[]`) from the bundled offline autocomplete. Their tracks populate the `"🎤 Local Indie Descendants"` shelf below `STREAMS ▼`, ranked by proximity to the listener's active city + engagement quality, with mandatory `"Influence ≠ affiliation"` attestation and `ContentReport` / DMCA moderation.

---

## 2. Concrete Database Schemas (Ready to Copy-Paste)

### 2.1 Canonical Edge Direction Invariant & Entity Resolution Spine
- **Canonical Lineage Direction (`src` = Newer/Child → `dst` = Older/Mentor):**
  - For all directed lineage types (`INFLUENCED_BY`, `STUDENT_OF`, `SAMPLED`, `COVERED`, `PRODUCED_FOR`, `MEMBER_OF`), **`src_mbid` is ALWAYS the newer/child/derivative artist** and **`dst_mbid` is ALWAYS the older/mentor/source artist**:
    - `Kendrick Lamar --[INFLUENCED_BY]--> Tupac Shakur`
    - `Louis Armstrong --[STUDENT_OF]--> King Oliver`
    - `OutKast --[SAMPLED]--> Parliament`
    - `Tupac Shakur --[MEMBER_OF]--> Digital Underground`
  - **Upstream Mentors (`ROOTS ▲`) query:** `WHERE src_mbid = :focus_mbid` (reads `dst_mbid`).
  - **Downstream Followers (`STREAMS ▼`) query:** `WHERE dst_mbid = :focus_mbid` (reads `src_mbid`).
- **Symmetric Edges (`SIMILAR_TO`, `COLLABORATED_WITH`):** Canonicalize **`src_mbid < dst_mbid`** (lexicographic UUID comparison) before insert so reverse duplicates are impossible.
- **Cross-API Rosetta Stone:** **MusicBrainz Artist UUID (`mbid`)** is the primary key across Postgres, Firestore, and Hive.
  - Wikidata `P434` ↔ `wikidata_qid` (bidirectional verification)
  - Discogs `P1953` / `url-rels` ↔ `discogs_id`
  - AllMusic `P1728` / `url-rels` ↔ `amg_artist_id` (cross-checked via iTunes `lookup?amgArtistId=`)
  - Apple iTunes `P2850` / `url-rels` ↔ `itunes_artist_id`; Deezer `P2722` / `url-rels` ↔ `deezer_artist_id`; Spotify `P1902` ↔ `spotify_artist_id`
  - **MBID Merge Safety:** Persist `merged_into_mbid` and `alias_mbids[]` so MusicBrainz persona merges (e.g., `2Pac` ↔ `Tupac Shakur`) never orphan user bookmarks or deep links.
  - **Track Matching:** Normalized 12-char uppercase **ISRC** primary key, falling back to `UPC/EAN` + `(normalizedTitle, artistMbid, ±5s duration)` for pre-1970s blues/jazz masters (Ma Rainey, Blind Lemon Jefferson, King Oliver, Chick Webb, T-Bone Walker) lacking consistent reissue ISRCs.

---

### 2.2 Schema A — PostgreSQL Canonical DDL, Indexes & Recursive CTEs (ETL Source of Truth / Phase-2 Scale)

```sql
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE artists (
  mbid                uuid PRIMARY KEY,              -- MusicBrainz Artist ID (Rosetta Stone)
  merged_into_mbid    uuid REFERENCES artists(mbid), -- MBID merge redirect safety
  alias_mbids         uuid[] NOT NULL DEFAULT '{}',
  wikidata_qid        text UNIQUE,                   -- e.g. 'Q239533' (Ma Rainey)
  discogs_id          bigint UNIQUE,
  amg_artist_id       bigint,                        -- AllMusic / AMG ID
  itunes_artist_id    bigint,
  deezer_artist_id    bigint,
  spotify_artist_id   text,
  name                text NOT NULL,
  sort_name           text,
  disambiguation      text,
  artist_type         text NOT NULL DEFAULT 'person'
                      CHECK (artist_type IN ('person','group','orchestra','choir','character','other')),
  primary_genres      text[] NOT NULL DEFAULT '{}',
  origin_city         text,
  origin_city_slug    text,                          -- matches Crime Maps citySlug (e.g. 'atlanta')
  origin_state_code   char(2),                       -- matches stateCode (e.g. 'GA')
  origin_country_code char(2) NOT NULL DEFAULT 'US',
  origin_lat          double precision,
  origin_lng          double precision,
  birth_year          smallint,
  death_year          smallint,
  active_start_year   smallint,
  active_end_year     smallint,
  bio_summary         text,
  wikipedia_url       text,
  image_url           text,
  image_license       text,                          -- 'CC0', 'PD', 'CC-BY-4.0', 'CC-BY-SA-4.0'
  image_credit        text,
  memorial_ids        text[] NOT NULL DEFAULT '{}',  -- Crime Maps HipHopMemorial.id ('mem-*')
  indie_creator_uid   text,                          -- optional Firebase Auth UID bridge
  mentor_count        int NOT NULL DEFAULT 0,
  peer_count          int NOT NULL DEFAULT 0,
  follower_count      int NOT NULL DEFAULT 0,
  popularity_score    real NOT NULL DEFAULT 0,
  search_tsv          tsvector GENERATED ALWAYS AS (
                        setweight(to_tsvector('english', coalesce(name,'')), 'A') ||
                        setweight(to_tsvector('english', coalesce(origin_city,'')), 'B') ||
                        setweight(to_tsvector('english', coalesce(disambiguation,'')), 'C')
                      ) STORED,
  etl_run_id          text,
  updated_at          timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE artist_edges (
  id                bigserial PRIMARY KEY,
  src_mbid          uuid NOT NULL REFERENCES artists(mbid) ON DELETE CASCADE,
  dst_mbid          uuid NOT NULL REFERENCES artists(mbid) ON DELETE CASCADE,
  edge_type         text NOT NULL CHECK (edge_type IN (
                      'INFLUENCED_BY','STUDENT_OF','SAMPLED','COVERED',
                      'SIMILAR_TO','MEMBER_OF','COLLABORATED_WITH','PRODUCED_FOR'
                    )),
  work_title        text,                            -- song/album for SAMPLED/COVERED/PRODUCED_FOR
  src_isrc          char(12),
  dst_isrc          char(12),
  sample_offset_sec smallint,                        -- optional hook cue offset for Sample Detective A/B
  source            text NOT NULL CHECK (source IN (
                      'wikidata','musicbrainz','lastfm','discogs','wikipedia_llm','editorial'
                    )),
  confidence        numeric(3,2) NOT NULL CHECK (confidence BETWEEN 0 AND 1),
  evidence_quote    text,                            -- verbatim cited excerpt (<= 400 chars)
  evidence_url      text,
  verified_by_human boolean NOT NULL DEFAULT false,
  etl_run_id        text,
  created_at        timestamptz NOT NULL DEFAULT now(),
  updated_at        timestamptz NOT NULL DEFAULT now(),
  CHECK (src_mbid <> dst_mbid),
  CHECK (
    edge_type NOT IN ('SIMILAR_TO','COLLABORATED_WITH')
    OR src_mbid < dst_mbid
  )
);

CREATE UNIQUE INDEX uq_artist_edges_canon
  ON artist_edges (src_mbid, dst_mbid, edge_type, source, coalesce(work_title, ''));

-- Core traversal & inverted Followers indexes
CREATE INDEX idx_edges_src_type_conf ON artist_edges (src_mbid, edge_type, confidence DESC);
CREATE INDEX idx_edges_dst_type_conf ON artist_edges (dst_mbid, edge_type, confidence DESC);
CREATE INDEX idx_edges_lineage_hi ON artist_edges (dst_mbid, src_mbid, confidence DESC)
  WHERE confidence >= 0.65
    AND edge_type IN ('INFLUENCED_BY','STUDENT_OF','SAMPLED','COVERED','PRODUCED_FOR','MEMBER_OF');
CREATE INDEX idx_edges_src_hi ON artist_edges (src_mbid, dst_mbid, confidence DESC)
  WHERE confidence >= 0.65
    AND edge_type IN ('INFLUENCED_BY','STUDENT_OF','SAMPLED','COVERED','PRODUCED_FOR','MEMBER_OF');

CREATE INDEX idx_artists_search_tsv ON artists USING gin (search_tsv);
CREATE INDEX idx_artists_genres ON artists USING gin (primary_genres);
CREATE INDEX idx_artists_memorials ON artists USING gin (memorial_ids);
CREATE INDEX idx_artists_geo ON artists (origin_country_code, origin_state_code, origin_city_slug);
CREATE INDEX idx_artists_amg ON artists (amg_artist_id) WHERE amg_artist_id IS NOT NULL;
CREATE INDEX idx_artists_itunes ON artists (itunes_artist_id) WHERE itunes_artist_id IS NOT NULL;
CREATE INDEX idx_artists_deezer ON artists (deezer_artist_id) WHERE deezer_artist_id IS NOT NULL;

CREATE TABLE artist_tracks (
  id                 bigserial PRIMARY KEY,
  mbid               uuid NOT NULL REFERENCES artists(mbid) ON DELETE CASCADE,
  isrc               char(12),
  upc                varchar(14),
  title              text NOT NULL,
  artist_name        text NOT NULL,
  album_title        text,
  release_year       smallint,
  duration_ms        int,
  provider           text NOT NULL CHECK (provider IN ('itunes','deezer','indie_track')),
  provider_track_id  text NOT NULL,
  preview_url        text,                           -- NEVER proxy audio bytes; NULL/short-TTL for Deezer
  artwork_url        text,
  store_url          text NOT NULL,                  -- mandatory Apple Music / Deezer link-out
  indie_track_id     text,                           -- Crime Maps Firestore tracks/{id}
  rank_order         smallint NOT NULL DEFAULT 1,
  expires_at         timestamptz,
  fetched_at         timestamptz NOT NULL DEFAULT now(),
  UNIQUE (mbid, provider, provider_track_id)
);

CREATE INDEX idx_tracks_isrc ON artist_tracks (isrc) WHERE isrc IS NOT NULL;
CREATE INDEX idx_tracks_expiry ON artist_tracks (expires_at) WHERE expires_at IS NOT NULL;
CREATE INDEX idx_tracks_mbid_rank ON artist_tracks (mbid, rank_order);

CREATE TABLE user_bookmarks (
  firebase_uid  text NOT NULL,
  item_type     text NOT NULL CHECK (item_type IN ('artist','track','edge','trail')),
  item_id       text NOT NULL,                       -- mbid | track_id | edge_id | trail_id
  note          text,
  trail_tag     text,
  created_at    timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (firebase_uid, item_type, item_id)
);

CREATE TABLE user_trails (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  slug          text UNIQUE NOT NULL,
  firebase_uid  text,                                -- NULL for editorial Museum Trails
  title         text NOT NULL,
  description   text,
  stops         jsonb NOT NULL DEFAULT '[]'::jsonb,  -- [{mbid, track_id?, edge_id?, note?}]
  era_span      text,
  is_public     boolean NOT NULL DEFAULT true,
  is_editorial  boolean NOT NULL DEFAULT false,
  share_count   int NOT NULL DEFAULT 0,
  like_count    int NOT NULL DEFAULT 0,
  created_at    timestamptz NOT NULL DEFAULT now(),
  updated_at    timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_trails_public ON user_trails (is_editorial DESC, like_count DESC) WHERE is_public;
```

#### PostgreSQL Recursive CTEs: (a) 1–3 Hop Lineage + Inverted Followers & (b) 6-Hop Shortest Path

```sql
-- (a1) Upstream Mentors Lineage (1-3 hops backward in time: src -> dst)
WITH RECURSIVE mentors AS (
  SELECT e.dst_mbid AS mentor_mbid, e.src_mbid AS from_mbid,
         e.edge_type, e.confidence, 1 AS hop,
         ARRAY[e.src_mbid, e.dst_mbid] AS path
  FROM artist_edges e
  WHERE e.src_mbid = :seed_mbid::uuid
    AND e.confidence >= 0.65
    AND e.edge_type IN ('INFLUENCED_BY','STUDENT_OF','SAMPLED','COVERED','PRODUCED_FOR','MEMBER_OF')
  UNION ALL
  SELECT e.dst_mbid, e.src_mbid, e.edge_type, e.confidence, m.hop + 1,
         m.path || e.dst_mbid
  FROM mentors m
  JOIN artist_edges e ON e.src_mbid = m.mentor_mbid
  WHERE m.hop < 3
    AND e.confidence >= 0.65
    AND e.edge_type IN ('INFLUENCED_BY','STUDENT_OF','SAMPLED','COVERED','PRODUCED_FOR','MEMBER_OF')
    AND NOT (e.dst_mbid = ANY(m.path))
)
SELECT DISTINCT ON (a.mbid)
       m.hop, a.mbid, a.name, a.origin_city, a.active_start_year,
       m.edge_type, m.confidence, m.path
FROM mentors m
JOIN artists a ON a.mbid = m.mentor_mbid
ORDER BY a.mbid, m.hop ASC, m.confidence DESC;

-- (a2) Inverted Followers Lookup (1-3 hops forward in time: dst -> src)
WITH RECURSIVE followers AS (
  SELECT e.src_mbid AS follower_mbid, e.dst_mbid AS from_mbid,
         e.edge_type, e.confidence, 1 AS hop,
         ARRAY[e.dst_mbid, e.src_mbid] AS path
  FROM artist_edges e
  WHERE e.dst_mbid = :seed_mbid::uuid
    AND e.confidence >= 0.65
    AND e.edge_type IN ('INFLUENCED_BY','STUDENT_OF','SAMPLED','COVERED','PRODUCED_FOR','MEMBER_OF')
  UNION ALL
  SELECT e.src_mbid, e.dst_mbid, e.edge_type, e.confidence, f.hop + 1,
         f.path || e.src_mbid
  FROM followers f
  JOIN artist_edges e ON e.dst_mbid = f.follower_mbid
  WHERE f.hop < 3
    AND e.confidence >= 0.65
    AND e.edge_type IN ('INFLUENCED_BY','STUDENT_OF','SAMPLED','COVERED','PRODUCED_FOR','MEMBER_OF')
    AND NOT (e.src_mbid = ANY(f.path))
)
SELECT DISTINCT ON (a.mbid)
       f.hop, a.mbid, a.name, a.origin_city, a.active_start_year,
       f.edge_type, f.confidence, f.path
FROM followers f
JOIN artists a ON a.mbid = f.follower_mbid
ORDER BY a.mbid, f.hop ASC, f.confidence DESC;

-- (b) Shortest Lineage Path (Ancestor :from_mbid -> Descendant :to_mbid, max 6 hops)
WITH RECURSIVE paths AS (
  SELECT :from_mbid::uuid AS curr_mbid,
         0 AS depth,
         1.0::numeric(8,6) AS path_conf,
         ARRAY[:from_mbid::uuid] AS node_path,
         ARRAY[]::bigint[] AS edge_path
  UNION ALL
  SELECT e.src_mbid,
         p.depth + 1,
         (p.path_conf * e.confidence)::numeric(8,6),
         p.node_path || e.src_mbid,
         p.edge_path || e.id
  FROM paths p
  JOIN artist_edges e ON e.dst_mbid = p.curr_mbid
  WHERE p.depth < 6
    AND e.confidence >= 0.65
    AND e.edge_type IN ('INFLUENCED_BY','STUDENT_OF','SAMPLED','COVERED','PRODUCED_FOR','MEMBER_OF')
    AND NOT (e.src_mbid = ANY(p.node_path))
)
SELECT node_path, edge_path, depth, path_conf
FROM paths
WHERE curr_mbid = :to_mbid::uuid
ORDER BY depth ASC, path_conf DESC
LIMIT 1;
```

> [!TIP]
> **Dense-Graph BFS Optimization:** Beyond 100k+ edges, unpruned depth-6 SQL CTEs can fan out on super-hubs (e.g., James Brown, Parliament). Our Phase-2 `findSixDegreesPath` Cloud Function loads a compact **~2 MB quantized adjacency snapshot** in memory and executes **bidirectional BFS** in `<15 ms` with zero database read amplification.

---

### 2.3 Schema B — Aligned Firestore Pre-Materialized Read Model (`crimemaps-515702` Day-1 MVP)

ETL, Firestore documents, and Flutter Freezed domain models share **one unified JSON contract** (zero field-renaming adapters):

#### 1. `roots_artists/{mbid}` (1-Document Read = Full Mobile/Web 1-Hop Ego-Graph, ~15–25 KB)
```json
{
  "mbid": "73fdb566-a9b1-494c-9f32-51768ec9fd27",
  "mergedIntoMbid": null,
  "aliasMbids": [],
  "wikidataQid": "Q472595",
  "discogsId": 38561,
  "amgArtistId": 45021,
  "itunesArtistId": 460287,
  "deezerArtistId": 1005,
  "spotifyArtistId": "1G9G7WwrXka3Z1r7aIDjI7",
  "name": "OutKast",
  "sortName": "OutKast",
  "artistType": "group",
  "primaryGenres": ["Southern Hip-Hop", "Funk", "Psychedelic Soul"],
  "eraLabel": "1992–2014",
  "activeStartYear": 1992,
  "activeEndYear": 2014,
  "birthYear": null,
  "deathYear": null,
  "originCity": "Atlanta",
  "citySlug": "atlanta",
  "stateCode": "GA",
  "countryCode": "US",
  "lat": 33.749,
  "lng": -84.388,
  "memorialIds": [],
  "indieCreatorUid": null,
  "bioSummary": "André 3000 and Big Boi met at Tri-Cities High School in East Point, forging Southern hip-hop with live funk, horn arrangements, and psychedelic soul.",
  "wikipediaUrl": "https://en.wikipedia.org/wiki/OutKast",
  "thumbUrl": "https://upload.wikimedia.org/wikipedia/commons/thumb/.../320px-OutKast.jpg",
  "imageUrl": "https://upload.wikimedia.org/wikipedia/commons/thumb/.../800px-OutKast.jpg",
  "imageLicense": "CC-BY-SA-4.0",
  "imageCredit": "Photo by Wikimedia Contributor (CC BY-SA 4.0)",
  "popularityScore": 94.2,
  "topTracks": [
    {
      "id": "itunes_255336951",
      "title": "Hey Ya!",
      "artistName": "OutKast",
      "albumTitle": "Speakerboxxx/The Love Below",
      "releaseYear": 2003,
      "previewUrl": "https://audio-ssl.itunes.apple.com/itunes-assets/...plus.aac.p.m4a",
      "storeUrl": "https://music.apple.com/us/album/hey-ya/255336652?i=255336951",
      "artworkUrl": "https://is1-ssl.mzstatic.com/image/thumb/.../600x600bb.jpg",
      "provider": "itunes",
      "providerTrackId": "255336951",
      "isrc": "USAR10300592",
      "expiresAt": "2026-12-28T00:00:00Z"
    }
  ],
  "mentors": [
    {
      "mbid": "83c8c028-4a34-4e89-9307-b73e41103e50",
      "name": "Parliament",
      "thumbUrl": "https://upload.wikimedia.org/wikipedia/commons/thumb/.../240px-George_Clinton.jpg",
      "activeStartYear": 1968,
      "eraLabel": "1968–present",
      "edgeId": "73fdb566__SAMPLED__83c8c028",
      "type": "SAMPLED",
      "confidence": 0.97,
      "source": "musicbrainz",
      "isAlgorithmic": false,
      "evidenceCount": 2,
      "workTitle": "West Savannah",
      "evidenceQuoteShort": "Interpolates P-Funk synthesizer basslines and George Clinton vocal arrangements."
    }
  ],
  "peers": [],
  "followers": [],
  "mentorTotal": 9,
  "peerTotal": 7,
  "followerTotal": 23,
  "hasMoreMentors": false,
  "hasMorePeers": false,
  "hasMoreFollowers": true,
  "etlRunId": "etl_2026_12_21_001",
  "updatedAt": "2026-12-21T02:00:00Z"
}
```
*(Note: `mentors[]`, `peers[]`, and `followers[]` embed up to the top **20** neighbors sorted by `confidence × evidenceCount × log(popularityScore)`. Mobile/Web renders up to **8** visible nodes per band and opens the `+N more` bottom sheet using the embedded 20 before paginating `roots_edges`.)*

#### 2. Supporting Firestore Collections
- **`roots_edges/{edgeId}`** (`${srcMbid}__${type}__${dstMbid}` or `+ __${sha1_8(workTitle)}`):
  - Lazy provenance ledger fetched only when a user taps/hovers an edge badge or paginates `+N more`.
  - Fields: `{ srcMbid, dstMbid, type, workTitle?, srcIsrc?, dstIsrc?, sampleOffsetSec?, confidence, isAlgorithmic, evidenceCount, citations: [{ source, quote?, url, retrievedAt, verifiedByHuman }], etlRunId, updatedAt }`.
  - **Debate Bridge:** Community discussion threads attach straight to **`pin_comments/roots_edge_{edgeId}/comments/{commentId}`** — **zero `firestore.rules` changes needed for comments!**
- **`roots_tracks/{id}`** (`${provider}_${providerTrackId}`):
  - Refreshable preview metadata cache with native Firestore TTL enabled on **`expiresAt`** (`Timestamp`).
- **`roots_paths/{pairKey}`** (`${fromMbid}__${toMbid}`):
  - Pre-computed shortest paths for featured pairs (`{ fromMbid, toMbid, nodePath[], edgeIds[], depth, pathConfidence, updatedAt }`).
- **`users/{uid}/roots_bookmarks/{bookmarkId}`** (`${itemType}_${itemId}`):
  - `{ itemType: 'artist'|'track'|'edge'|'trail', itemId, title, subtitle?, thumbUrl?, activeStartYear?, trailTag?, note?, createdAt }`.
- **`roots_trails/{trailId}`**:
  - `{ slug, ownerUid?, isEditorial, isPublic, title, description?, eraSpan?, stops: [{ mbid, name, thumbUrl?, trackId?, edgeTypeFromPrev?, year?, note? }], shareCount, likeCount, createdAt, updatedAt }`.
- **`tracks/{trackId}` (Existing Indie Stream Collection Extension):**
  - Optional field **`influenceMbids: string[]`** (max 3 lowercase MBIDs, backward-compatible with `IndieTrack`).

#### 3. `firestore.rules` Additions (Ready to Copy-Paste)
```javascript
// 1. CRITICAL UPDATE on existing users/{userId} wildcard rule (~line 135):
//    && !(subCollection in ['blocked_users', 'roots_bookmarks']);

// 2. Optional clause added to existing tracks/{trackId} create validation:
//    && (!('influenceMbids' in request.resource.data)
//        || (request.resource.data.influenceMbids is list
//            && request.resource.data.influenceMbids.size() <= 3))

// 3. New Roots & Streams collection rules:
match /roots_artists/{mbid} {
  allow read: if true;
  allow write: if false; // Admin SDK ETL only
}

match /roots_edges/{edgeId} {
  allow read: if true;
  allow write: if false; // Admin SDK ETL only
}

match /roots_tracks/{trackId} {
  allow read: if true;
  allow write: if false; // Admin SDK / Resolver Function only
}

match /roots_paths/{pairKey} {
  allow read: if true;
  allow write: if false; // Admin SDK / Path Finder Function only
}

match /users/{uid}/roots_bookmarks/{bookmarkId} {
  allow read: if isSignedIn() && request.auth.uid == uid;
  allow create, update: if isSignedIn()
    && request.auth.uid == uid
    && request.resource.data.itemType in ['artist', 'track', 'edge', 'trail']
    && isBoundedString(request.resource.data.itemId, 200)
    && bookmarkId == request.resource.data.itemType + '_' + request.resource.data.itemId
    && isBoundedString(request.resource.data.title, 200)
    && isOptionalBoundedString(request.resource.data, 'note', 500)
    && isOptionalBoundedString(request.resource.data, 'trailTag', 80)
    && hasNoPrivateContactFields(request.resource.data);
  allow delete: if isSignedIn() && request.auth.uid == uid;
}

match /roots_trails/{trailId} {
  allow read: if resource.data.isPublic == true
    || (isSignedIn() && resource.data.ownerUid == request.auth.uid);
  allow create: if isSignedIn()
    && request.resource.data.ownerUid == request.auth.uid
    && request.resource.data.isEditorial == false
    && request.resource.data.stops is list
    && request.resource.data.stops.size() <= 50
    && isBoundedString(request.resource.data.title, 160)
    && isOptionalBoundedString(request.resource.data, 'description', 600)
    && hasNoPrivateContactFields(request.resource.data);
  allow update: if isSignedIn()
    && ((resource.data.ownerUid == request.auth.uid
         && request.resource.data.diff(resource.data).affectedKeys()
              .hasOnly(['title', 'description', 'stops', 'isPublic', 'eraSpan', 'updatedAt'])
         && request.resource.data.stops.size() <= 50)
        || (resource.data.isPublic == true
            && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['shareCount'])
            && request.resource.data.shareCount == resource.data.get('shareCount', 0) + 1));
  allow delete: if isSignedIn() && resource.data.ownerUid == request.auth.uid;
}
```

#### 4. `firestore.indexes.json` Additions (Composite Indexes + TTL Override)
```json
{
  "indexes": [
    {
      "collectionGroup": "roots_edges",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "srcMbid", "order": "ASCENDING" },
        { "fieldPath": "type", "order": "ASCENDING" },
        { "fieldPath": "confidence", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "roots_edges",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "dstMbid", "order": "ASCENDING" },
        { "fieldPath": "type", "order": "ASCENDING" },
        { "fieldPath": "confidence", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "roots_artists",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "countryCode", "order": "ASCENDING" },
        { "fieldPath": "stateCode", "order": "ASCENDING" },
        { "fieldPath": "citySlug", "order": "ASCENDING" },
        { "fieldPath": "popularityScore", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "roots_artists",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "primaryGenres", "arrayConfig": "CONTAINS" },
        { "fieldPath": "popularityScore", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "roots_trails",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "isPublic", "order": "ASCENDING" },
        { "fieldPath": "isEditorial", "order": "DESCENDING" },
        { "fieldPath": "likeCount", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "roots_trails",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "ownerUid", "order": "ASCENDING" },
        { "fieldPath": "updatedAt", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "tracks",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "status", "order": "ASCENDING" },
        { "fieldPath": "influenceMbids", "arrayConfig": "CONTAINS" },
        { "fieldPath": "playCount", "order": "DESCENDING" }
      ]
    }
  ],
  "fieldOverrides": [
    {
      "collectionGroup": "roots_tracks",
      "fieldPath": "expiresAt",
      "ttl": true,
      "indexes": []
    }
  ]
}
```

#### 5. `hive_ce` Offline & Zero-Read Cache Boxes (Matches `pubspec.yaml` `hive_ce: ^2.10.1`)
| Hive Box | Cap / TTL | Responsibility |
| :--- | :--- | :--- |
| `roots_artists_box` | LRU 250 docs · 7d TTL | Instant offline/back-button 1-hop ego-graphs + top-6 neighbor prefetch; checks `DateTime.now().isBefore(expiresAt)` before playing cached `previewUrl`. |
| `roots_edges_box` | LRU 500 docs · 14d TTL | Cached `EdgeEvidence` citations & paginated `+N more` neighbor lists. |
| `roots_trails_box` | 50 docs · 30d TTL | Pre-bundled 4 editorial Museum Trails + user's saved trails for offline listening metadata. |
| `roots_search_index_box` | ~5,000 entries (~250 KB) | Versioned compact `{name, mbid, eraLabel, primaryGenre, citySlug}` JSON pack → **0-Firestore-read instant offline autocomplete** for Search and Creator Portal mentor tagging. |
| `roots_wristband_box` | Unlimited local | Loginless guest Wristband storage + optimistic pending sync queue merged into `users/{uid}/roots_bookmarks` upon sign-in. |
| `roots_ui_prefs_box` | Tiny KV | Persists active edge-type filter chips (`SIMILAR_TO`, `PRODUCED_FOR`, `MEMBER_OF` **off by default**). |

---

## 3. Live-Verified Wikidata SPARQL Queries + ETL & Audio Preview Pipeline

### 3.1 Live-Tested Wikidata SPARQL Queries (`https://query.wikidata.org/sparql`)
Both queries below were executed live against WDQS (`User-Agent: CrimeMapsRootsBot/1.0`, `Accept: application/sparql-results+json`) and profiled against Blazegraph indexing behavior.

#### Query 1 — General Musician `P737` (Influenced By) & `P1066` (Student Of) + `P434` MBID + Origin + Genres (`200 OK` in `6,450 ms`)
```sparql
SELECT
  ?artist ?artistLabel
  (SAMPLE(?artistMbidRaw) AS ?artistMbid)
  ?edgeProp ?mentor ?mentorLabel
  (SAMPLE(?mentorMbidRaw) AS ?mentorMbid)
  (MIN(?startYearRaw) AS ?startYear)
  (SAMPLE(?originLabel) AS ?originPlace)
  (SAMPLE(?originCoord) AS ?originCoords)
  (GROUP_CONCAT(DISTINCT ?genreLabel; separator=", ") AS ?genres)
  (SAMPLE(?image) AS ?commonsImage)
  (SAMPLE(?enwiki) AS ?wikipediaUrl)
WHERE {
  {
    SELECT DISTINCT ?artist ?artistMbidRaw ?edgeProp ?mentor ?mentorMbidRaw WHERE {
      VALUES ?edgeProp { wdt:P737 wdt:P1066 }
      ?artist ?edgeProp ?mentor ;
              wdt:P434 ?artistMbidRaw ;
              wdt:P136 ?anyGenre .
      ?mentor wdt:P434 ?mentorMbidRaw ;
              wdt:P136 ?anyMentorGenre .
    }
    LIMIT 30
  }
  OPTIONAL { ?artist wdt:P2031 ?workStart . }
  OPTIONAL { ?artist wdt:P569 ?birthDate . }
  OPTIONAL { ?artist wdt:P571 ?inception . }
  BIND(YEAR(COALESCE(?workStart, ?birthDate, ?inception)) AS ?startYearRaw)
  OPTIONAL {
    ?artist (wdt:P19|wdt:P740) ?origin .
    ?origin rdfs:label ?originLabel .
    FILTER(LANG(?originLabel) = "en")
    OPTIONAL { ?origin wdt:P625 ?originCoord . }
  }
  OPTIONAL {
    ?artist wdt:P136 ?genre .
    ?genre rdfs:label ?genreLabel .
    FILTER(LANG(?genreLabel) = "en")
  }
  OPTIONAL { ?artist wdt:P18 ?image . }
  OPTIONAL {
    ?enwiki schema:about ?artist ;
            schema:isPartOf <https://en.wikipedia.org/> .
  }
  SERVICE wikibase:label { bd:serviceParam wikibase:language "[AUTO_LANGUAGE],mul,en". }
}
GROUP BY ?artist ?artistLabel ?edgeProp ?mentor ?mentorLabel
LIMIT 20
```

#### Query 2 — Cross-Genre Lineage Spine: 1920s Blues/Jazz → Rock/Funk/Reggae → Hip-Hop/R&B (`200 OK` in `3,464 ms`, 13 Verified Links)
```sparql
SELECT
  ?follower ?followerLabel
  (SAMPLE(?fMbidRaw) AS ?followerMbid)
  (MIN(?fYearRaw) AS ?followerStartYear)
  (SAMPLE(?fOriginLabel) AS ?followerOrigin)
  (GROUP_CONCAT(DISTINCT ?fGenreLabel; separator=", ") AS ?followerGenres)
  ?edgeProp
  ?mentor ?mentorLabel
  (SAMPLE(?mMbidRaw) AS ?mentorMbid)
  (MIN(?mYearRaw) AS ?mentorStartYear)
  (SAMPLE(?mOriginLabel) AS ?mentorOrigin)
  (SAMPLE(?fImage) AS ?followerImage)
  (SAMPLE(?fWiki) AS ?followerWiki)
WHERE {
  VALUES ?edgeProp { wdt:P737 wdt:P1066 }
  VALUES (?follower ?mentor) {
    (wd:Q93349 wd:Q239533)     # Bessie Smith -> Ma Rainey
    (wd:Q44570 wd:Q45001)      # John Lee Hooker -> Blind Lemon Jefferson
    (wd:Q1779 wd:Q313368)      # Louis Armstrong -> King Oliver (P1066 student of)
    (wd:Q49575 wd:Q1779)       # Dizzy Gillespie -> Louis Armstrong
    (wd:Q690766 wd:Q358538)    # Bobby Parker -> T-Bone Walker
    (wd:Q5928 wd:Q5921)        # Jimi Hendrix -> Chuck Berry
    (wd:Q1478077 wd:Q5928)     # Living Colour -> Jimi Hendrix
    (wd:Q1478077 wd:Q5950)     # Living Colour -> James Brown
    (wd:Q409 wd:Q5950)         # Bob Marley -> James Brown
    (wd:Q1239933 wd:Q472595)   # Donald Glover -> OutKast
    (wd:Q21914464 wd:Q472595)  # Dua Lipa -> OutKast
    (wd:Q41816524 wd:Q6107)    # Brent Faiyaz -> Tupac Shakur
    (wd:Q120256480 wd:Q130798) # Harry Mack -> Kendrick Lamar
  }
  ?follower ?edgeProp ?mentor .
  OPTIONAL { ?follower wdt:P434 ?fMbidRaw . }
  OPTIONAL { ?mentor wdt:P434 ?mMbidRaw . }
  OPTIONAL { ?follower wdt:P2031 ?fw . }
  OPTIONAL { ?follower wdt:P569 ?fb . }
  OPTIONAL { ?follower wdt:P571 ?fi . }
  BIND(YEAR(COALESCE(?fw, ?fb, ?fi)) AS ?fYearRaw)
  OPTIONAL { ?mentor wdt:P2031 ?mw . }
  OPTIONAL { ?mentor wdt:P569 ?mb . }
  OPTIONAL { ?mentor wdt:P571 ?mi . }
  BIND(YEAR(COALESCE(?mw, ?mb, ?mi)) AS ?mYearRaw)
  OPTIONAL {
    ?follower (wdt:P19|wdt:P740) ?fo .
    ?fo rdfs:label ?fOriginLabel . FILTER(LANG(?fOriginLabel) = "en")
  }
  OPTIONAL {
    ?mentor (wdt:P19|wdt:P740) ?mo .
    ?mo rdfs:label ?mOriginLabel . FILTER(LANG(?mOriginLabel) = "en")
  }
  OPTIONAL {
    ?follower wdt:P136 ?fg .
    ?fg rdfs:label ?fGenreLabel . FILTER(LANG(?fGenreLabel) = "en")
  }
  OPTIONAL { ?follower wdt:P18 ?fImage . }
  OPTIONAL { ?fWiki schema:about ?follower ; schema:isPartOf <https://en.wikipedia.org/> . }
  SERVICE wikibase:label { bd:serviceParam wikibase:language "[AUTO_LANGUAGE],mul,en". }
}
GROUP BY ?follower ?followerLabel ?edgeProp ?mentor ?mentorLabel
ORDER BY ?mentorStartYear ?followerStartYear
```

### 3.2 Seven Live Data-Quality & API Catches (Baked Into ETL)

| # | Live Discovery From API Testing | Concrete Fix in Crime Maps ETL |
| :--- | :--- | :--- |
| **1** | **Multi-MBID Row Explosion:** Tupac (`Q6107`) has 3 `P434` MBIDs (`2Pac`, `Tupac Shakur`, `Makaveli`); Wolfgang Voigt (`Q85367`) has 10+. Unaggregated joins explode row counts. | Use `SAMPLE(?mbidRaw)` in SPARQL and canonicalize personas in Stage 2 via MusicBrainz `is person` relationships (`aliasMbids[]`, `mergedIntoMbid`). |
| **2** | **Non-Musician `P737` Leakage:** `Sun Ra --[P737]--> Mary Baker Eddy` appeared because religious/literary authors can hold lyricist MBIDs without a music genre. | Require `?mentor wdt:P136 ?anyMentorGenre` (or occupation subclass of `wd:Q639669` musician / `wd:Q215380` musical group); drop non-musical targets from the music graph. |
| **3** | **Blazegraph `LANG` Timeout & Live `429`:** `FILTER(LANG(?l) IN ("en","mul"))` triggered >20s WDQS timeouts; burst queries hit `429 Too Many Requests`. | Use `FILTER(LANG(?l) = "en")` for live validation queries, and run production ingestion from **weekly GCS Wikidata dumps in a Cloud Run Batch Job** (never live WDQS scraping). |
| **4** | **Bad `P2031` Start-Year Statements:** `Bobby Parker (b. 1937)` returned `2013` (his death year mistakenly entered on a work-period property). | Compute `activeStartYear = COALESCE(validWorkStart, inceptionYear, birthYear + 16)` where `validWorkStart` must satisfy `birthYear + 10 <= workStart <= COALESCE(deathYear, currentYear)`. |
| **5** | **Sparse Outgoing `P737` on Icons:** Ma Rainey, Blind Lemon Jefferson, T-Bone Walker, Tupac, and Kendrick had **0 outgoing `P737` statements** in Wikidata, while T-Bone Walker's Wikipedia extract explicitly cited Blind Lemon Jefferson, and noted Chuck Berry & Jimi Hendrix among his followers. | Stage 4 runs a **Wikipedia Bio/Section AI Provenance Extractor** (Gemini Flash JSON mode) + a **~200-artist hand-curated editorial seed** (`source: 'editorial'`). |
| **6** | **iTunes Song-Title Collision:** `itunes.apple.com/search?term=Ma+Rainey&entity=song` returned *Memphis Minnie* singing a song titled `"Ma Rainey"`. | Always query `itunes.apple.com/lookup?id={itunesArtistId}&entity=song&limit=5` using the deterministic Apple artist ID from MusicBrainz `url-rels` (fallback to `attribute=artistTerm` + exact normalized artist-name guard). |
| **7** | **Deezer ~5-Minute `hdnea` Token Expiry:** Live Deezer `preview` URLs (`cdnt-preview.dzcdn.net/...mp3?hdnea=exp=...`) expire ~300 seconds after fetch; MusicBrainz `/recording` bursts return `503` and Discogs returns `401` without a token. | Cache iTunes URLs for **7 days**; resolve Deezer URLs **on-demand** via an edge-cached (`max-age=180`) Cloud Function; seed MusicBrainz from bulk dumps (`1 req/1.1s` delta); store `DISCOGS_TOKEN` in Secret Manager (`<= 60 req/min`). |

### 3.3 5-Stage Offline Scheduled ETL & AI Provenance Pipeline
1. **Stage 1 — Wikidata Dump & Commons License Audit (Cloud Run Batch, Weekly):**
   - Stream weekly Wikidata JSON/NT dump → filter entities with `P434` + musician/band class → extract `P737`, `P1066`, `P19/P740` (`P625` lat/lng mapped to Crime Maps `citySlug`), `P2031/P569/P571`, `enwiki`, and `P18`.
   - Call Wikimedia `api.php?action=query&prop=imageinfo&iiprop=extmetadata` per `P18` portrait; accept **only** `CC0`, `Public domain`, `CC-BY-*`, or `CC-BY-SA-*` and persist `imageLicense` + `imageCredit`. Reject fair-use/restricted files.
2. **Stage 2 — MusicBrainz Rosetta Stone & Sample Ledger (Bulk Dump + Daily `1 req/1.1s` Delta):**
   - Resolve `url-rels` (`wikidataQid`, `discogsId`, `amgArtistId`, `itunesArtistId`, `deezerArtistId`, `spotifyArtistId`), `artist-rels` (`MEMBER_OF`, `COLLABORATED_WITH`, `PRODUCED_FOR`), and `recording-rels` (`samples material` / `sampled by` → `SAMPLED`, `cover` → `COVERED`, plus `srcIsrc` & `dstIsrc` for Sample Detective).
3. **Stage 3 — Throttled Discogs & Optional Last.fm Enrichment (`onSchedule` Queue):**
   - Discogs (`defineSecret('DISCOGS_TOKEN')`, `<= 60 req/min`): enrich band memberships & producer credits.
   - Last.fm (`defineSecret('LASTFM_API_KEY')`, gated behind `roots_lastfm_enabled` until commercial license sign-off): `artist.getSimilar` → `SIMILAR_TO` edges flagged `isAlgorithmic: true` (**hidden by default in UI**).
4. **Stage 4 — Wikipedia Verbatim AI Provenance Extractor (Gemini Flash Structured JSON):**
   - Fetch plain-text sections (`Influences`, `Musical style`, `Legacy`, `Early life`, `Career`) + immutable `revid` from `en.wikipedia.org/w/api.php`.
   - Run **Gemini Flash** (`temperature: 0.0`, strict JSON schema) extracting `{ srcName, dstName, edgeType, evidenceQuote (<=400 chars verbatim), sectionTitle, confidence }`.
   - **4 Hard Guardrails:** (a) Both endpoints must resolve deterministically to existing `mbid`s; (b) ` evidenceQuote` must be an exact substring of the fetched Wikipedia text (zero hallucinated quotes!); (c) Era sanity filter (`mentor.activeStartYear <= follower.activeStartYear + 15` for lineage edges); (d) Drop `confidence < 0.70`, build immutable `https://en.wikipedia.org/w/index.php?oldid={revid}#{Section}`, and stamp `etlRunId` for 1-command rollback.
5. **Stage 5 — Verify Gate & Firestore Read-Model Materialization:**
   - **Verify Gate:** Reject self-loops, directed lineage cycles (DAG check on high-confidence `STUDENT_OF`/`INFLUENCED_BY`), and non-musician nodes before publishing.
   - Join static `memorial_mbid_map.json` (all **69 `mem-*` memorials** + **~200 hand-audited seed legends**), batch-fetch iTunes `/lookup?id={itunesArtistId}` (`<= 20 req/min`, `+7d` `expiresAt`), and batch-upsert `roots_artists/{mbid}`, `roots_edges/{edgeId}`, `roots_tracks/{id}`, and the `~250 KB` `roots_search_index.json` bundle.

---

## 4. Ego-Graph UI & 30-Second Audio Preview Player Design (Mobile Flutter + Web)

### 4.1 Visual Language Mapped to `AppTheme` (`#0B0F17` Obsidian)

| Edge Type | `AppTheme` Token | Colorblind-Safe Line Style | Badge Icon | UI Label | Default Visibility |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `STUDENT_OF` | `accentAmber #F59E0B` | Double solid line | `Icons.school_rounded` | **Mentor** | **ON** |
| `INFLUENCED_BY` | `accentCyan #38BDF8` | Single solid line | `Icons.auto_awesome` | **Influenced By** | **ON** |
| `SAMPLED` | `accentPurple #A855F7` | Dotted pulse line | `Icons.graphic_eq` | **Sampled** | **ON** |
| `COLLABORATED_WITH` | `accentEmerald #10B981` | Medium dashed line | `Icons.people_alt_rounded` | **Peer** | **ON** |
| `COVERED` | `accentRose #F472B6` *(new)* | Long-dash line | `Icons.queue_music` | **Covered** | **ON** |
| `MEMBER_OF` / `PRODUCED_FOR` | `accentCyan` @ 70% | Dash-dot line | `Icons.album_outlined` | **Group / Prod.** | **OFF** *(Filter chip)* |
| `SIMILAR_TO` *(Last.fm)* | `textSecondary` @ 50% | Thin grey dashed | `Icons.blur_on` | **Similar · algorithmic** | **OFF** *(Filter chip)* |

- **Crime Color Isolation:** **Never use `accentCrimson` for music edges** — crimson is reserved strictly for violent crime alerts on `/map`.
- **Anti-Hairball Cap:** Render at most **8** nodes per row (`confidence × evidenceCount × log(popularityScore)`), followed by a `+N more` chip opening a searchable/filterable bottom sheet. Never draw neighbor-to-neighbor edges.

### 4.2 Mobile Portrait Ego-Graph Wireframe (`360–430 dp`)

```text
┌────────────────────────────────────────────┐
│ ←  Roots & Streams          🔍   ◎    🎟 3 │ AppBar: back/drawer · search · radial · wristband
├────────────────────────────────────────────┤ (Pinned SliverPersistentHeader, 48dp)
│ ⟲ Ma Rainey ›ₐ Muddy Waters ›꜀ Hendrix ›ₚ ● OutKast  [＋Save path] │ Colored edge chevrons
├────────────────────────────────────────────┤
│ ROOTS ▲  Mentors & Influences (9)  [Filter▾]│
│    ╭───╮    ╭───╮    ╭───╮    ╭───╮    ╭─  │ Curved PageView (viewportFraction: 0.27)
│   ╭│ ◕ │╮  ╭│ ◕ │╮  ╭│ ◕ │╮  ╭│ ◕ │╮      │ yOffset = -k * |distFromCenter|^2 (gentle arc)
│    ╰───╯    ╰───╯    ╰───╯    ╰───╯        │
│ Parliament  Sly Stone  Curtis M.  Hendrix   │
│ [◉Sampled] [✦Infl.]  [✦Infl.]  [✦Infl.] ▶  │ Tap portrait = re-center | Tap badge = evidence
│        ╲        ╲      ╱       ╱            │ EdgeConvergencePainter: cubic Beziers -> hub
│ ╭──────────────────────────────────────────╮│
│ │ ┌───────┐ OutKast                  [🔖] ││ 1-tap Wristband bead-fly bookmark
│ │ │  ◕    │ ACTIVE 1992 – 2014            ││ 2.4s breathing cyan halo (RepaintBoundary)
│ │ │ 96dp  │ [Southern Hip-Hop][Funk][Soul]││
│ │ └───────┘ 📍 Atlanta, GA · View on Map →││ Deep-links to /map (setActiveCity('atlanta'))
│ │ "André 3000 and Big Boi met at Tri-Cities││
│ │  High School in East Point…"  Read more ▾││ Wikipedia excerpt + CC BY-SA attribution
│ │ ──────────── TOP PREVIEWS ─────────────── ││
│ │ ◔ Hey Ya!            0:17   ♡   ⋯        ││ Playing: 44dp countdown ring replaces ▶
│ │ ▶ Ms. Jackson        0:30   ♡   ⋯        ││
│ │ ▶ Rosa Parks         0:30   ♡   ⋯        ││
│ │ [ ▶ Play all 3 previews ]   Apple Music ↗ ││ Mandatory unhideable store attribution pill
│ ╰──────────────────────────────────────────╯│
│ PEERS ◀▶ (●Goodie Mob)(●UGK)(●Scarface)(+4)│ Emerald horizontal chip strip (52dp)
│        ╱        ╱      ╲       ╲            │
│ STREAMS ▼ Followers & Descendants (23)      │
│    ╭───╮    ╭───╮    ╭───╮    ╭───╮        │ Inverted smile arc
│ Kendrick  Killer Mike  Janelle M.  Gambino  │
│ [✦Infl.]  [🎓Mentor]  [✦Infl.]  [✦Infl.]   │
│ ── 🎤 Local Indie Descendants · Atlanta ──  │ IndieTracks with influenceMbids containing
│  (◕ lil_xyz ▶)(◕ ATLcreator ▶)  Sponsored⚡ │ OutKast (ranked by city proximity; 0 on memorials)
├────────────────────────────────────────────┤
│ ◔0:17 ▌Hey Ya! · OutKast  [ Preview·Apple Music↗] ♡ ⏭ ✕ │ PersistentMiniPlayer (preview body)
└────────────────────────────────────────────┘
```

#### Tapping Any Edge Badge → `EdgeEvidenceSheet` (Lazy Fetch from `roots_edges/{edgeId}`)
```text
┌ ◉ SAMPLED  ·  confidence 0.97  ·  2 verified sources ─────┐
│ OutKast — "West Savannah"  ◀ samples ▶  Parliament        │
│ "Interpolates P-Funk synthesizer basslines and vocal…"    │
│ — Wikipedia (oldid #124901822, retrieved 2026-12-20)    ↗ │
│ — MusicBrainz recording relationship                    ↗ │
│ [▶ A/B: Original ⇄ Flip]         [💬 Debate this edge (14)]│
└───────────────────────────────────────────────────────────┘
```

#### 380ms "Conveyor" Re-Centering Motion (`Curves.easeOutCubic` + Light Haptic)
- **Tap Mentor (`ROOTS ▲`):** Tapped portrait `Hero`-flies into the center card; stack slides **down** one band so the old center shrinks naturally into `STREAMS ▼` (as a follower of the newly focused mentor); new mentors fade in from top.
- **Tap Follower (`STREAMS ▼`):** Mirror image — stack slides **up**, old center becomes a `ROOTS ▲` mentor.
- **Tap Peer (`PEERS ◀▶`):** Horizontal cross-slide; old center moves into the peer strip.
- **Instant Feel:** Prefetches 1-hop `roots_artists` docs + `precacheImage` avatars for top-6 visible neighbors on every focus settle; degrades cleanly to crossfade when `MediaQuery.disableAnimationsOf(context)` is true.
- **Tablet / Landscape Radial Toggle (`◎`, default at width `>= 840dp`):** `InteractiveViewer` (`0.6x–2.5x`) stacking `CustomPaint(RadialEdgePainter)` underneath real `AnimatedPositioned` node widgets computed by a pure, unit-tested `radialLayout(EgoGraph, Size)` (`>= 14°` angular collision guard; shared nodes lerp smoothly on re-center).

### 4.3 Web 3-Column Interactive Ego-Graph Wireframe (`Flutter Web >= 1200 px`)

```text
┌────────────────────────────────────────────────────────────────────────────────────────┐
│ Roots & Streams  [🔍 Search 5,000+ artists…       ]  ●Mentor ●Infl ●Sampled ●Peer ◌Similar │🎟 Wristband (3)│
│ ⟲ Ma Rainey ›ₐ Muddy Waters ›꜀ Jimi Hendrix ›ₚ ● OutKast                     [＋Save path]│
├──────────────────────┬───────────────────────────────────────┬──────────────────────────┤
│ ROOTS ▲ (9)          │                                       │ STREAMS ▼ (23)           │
│ ┌─────────────────┐  │                                       │  ┌─────────────────┐     │
│ │◕ Parliament   ▶ │~~◉~~╮                                 ╭~~◉~~│ ▶ Kendrick L.  ◕│     │
│ └─────────────────┘     ╲   ┌───────────────────────────┐ ╱      └─────────────────┘     │
│ ┌─────────────────┐      ╲  │      ◕  OutKast  (128px)   │╱       ┌─────────────────┐     │
│ │◕ Sly Stone    ▶ │~~◉~~~~~▶│ 1992–2014 · 📍 Atlanta ↗   │~~◉~~~▶│ ▶ Janelle M.   ◕│     │
│ └─────────────────┘      ╱  │ [S. Hip-Hop][Funk][Soul]   │╲       └─────────────────┘     │
│ ┌─────────────────┐     ╱   │ ◔ Hey Ya!  ▶ Ms. Jackson   │ ╲      ┌─────────────────┐     │
│ │◕ Curtis M.    ▶ │~~◉~~╯   │ ▶ Rosa Parks  [🔖 Save]    │  ╰~~◉~~│ ▶ Killer Mike  ◕│     │
│ └─────────────────┘         └───────────────────────────┘        └─────────────────┘     │
│   + 6 more ▾                  ╱        │        ╲                    + 20 more ▾          │
│                     (◕ Goodie Mob ▶) (◕ UGK ▶) (◕ Scarface ▶)   ← PEERS arc (emerald)     │
│        ┌ Hover/Click Midpoint ◉ Badge ───────────────────────┐                            │
│        │ ◉ SAMPLED · 0.97 · 2 sources                        │                            │
│        │ "Interpolates P-Funk synthesizer basslines…"        │                            │
│        │ — Wikipedia ↗   — MusicBrainz rel ↗                 │                            │
│        │ [▶ A/B compare]  [🔖 Save edge]  [💬 Debate (14)]   │                            │
│        └─────────────────────────────────────────────────────┘                            │
├────────────────────────────────────────────────────────────────────────────────────────┤
│ ERA  ▁▂▅▃▂▁▁▂▃▆█▇▅▃  (DecadeHistogramPainter)                          [▶ Play this era]│
│      1920s 30s  40s  50s  60s  70s  80s [═══ 90s ═══ 00s] 10s  20s                        │
├────────────────────────────────────────────────────────────────────────────────────────┤
│ ◔ 0:17  Hey Ya! — OutKast    [ Preview · Apple Music ↗]      ♡   ⏭   ✕   ↩ Resume Indie │
└────────────────────────────────────────────────────────────────────────────────────────┘
```

- **Flowing Stream Beziers & Accessible Midpoint Badges:** Cubic Beziers animate dash flow from `ROOTS` → `STREAMS` (`PathMetric.extractPath`, 2.2s loop, static on reduced motion). Every curve places a real 20px `◉` widget at `getTangentForOffset(len / 2)` with `MouseRegion` + `OverlayPortal` popover (far more reliable and keyboard-accessible than raw canvas curve hit-testing).
- **Era Timeline Scrubber:** `RangeSlider` dims (never reflows/removes) out-of-era nodes; **`▶ Play this era`** queues in-range top previews chronologically into an instant audio documentary.
- **Keyboard & Deep-Link Sync:** `←/→` columns, `↓` Peers, `Enter` re-center, `Space` play/pause, `B` bookmark, `Backspace` rewind crumb, `/` search. Every re-center updates `context.go('/roots/a/<mbid>?path=<m1,m2,...>')`.
- **Frontend Verdict (No Second React/Cytoscape App in MVP):** Flutter Web smoothly renders `<= 40` 1-hop widgets at 60fps without duplicating codebases. Dedicated lightweight vanilla HTML/SVG/JS (`<= 50 KB`, matching `hosting/pin.html`) is used **only** for the cold-start CAP `/trail/<id>` and `/r/dna/<id>` share pages so chat-link recipients never wait on a ~12 MB Flutter Web bundle.

### 4.4 30-Second Audio Preview Player & `PlaybackSource` Split

```mermaid
flowchart LR
  Tile["PreviewTrackTile / Node Play Button"] --> PPC["PreviewPlayerController (@riverpod keepAlive)"]
  PPC -->|"Check expiresAt / Resolve"| PR["PreviewResolver (iTunes 7d Cache -> Deezer 180s CF)"]
  PPC -->|"playPreview(track)"| APS["AudioPlayerService (Single just_audio + audio_service)"]
  APS -->|"Emits PlaybackSource.preview"| SRC["playbackSourceStream"]
  SRC -->|"Early Return When != indie"| GRC["GeoRadioController (Indie Queue Protected)"]
  SRC --> NP["nowPlayingProvider (Sealed Indie | Preview)"]
  NP --> MP["PersistentMiniPlayer (Indie Body | Preview Body)"]
```

#### Mini-Player Preview Mode Wireframe
```text
┌───────────────────────────────────────────────────────────────────────┐
│ ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━░░░░░░░░░░ (2.5px purple bar) │
│ ╭─◔─╮  Hey Ya!  [PREVIEW 2/3]                 ♡    ⏭    ✕            │
│ │art│  OutKast · via Roots & Streams                                   │
│ ╰0:17╯ [ Preview · Apple Music ↗]   ↩ Resume Indie Stream             │
└───────────────────────────────────────────────────────────────────────┘
```

- **Direct CDN Streaming (Zero Proxying):** `AudioPlayerService.playPreview` passes Apple (`audio-ssl.itunes.apple.com`) or Deezer (`cdnt-preview.dzcdn.net`) URLs straight to `just_audio` (`HTMLAudioElement` on Web = zero CORS blockage). Crime Maps servers **never** proxy, transcode, or store audio bytes.
- **60fps `PreviewCountdownRing` (44dp):** `CustomPaint` arc (`strokeWidth: 3`) driven by a local linear `AnimationController` synced when `positionStream` drift exceeds `120ms`, wrapped in `.select` + `RepaintBoundary`. Transitions **cyan → amber at `<= 5s`** using actual loaded clip duration (~29.98s).
- **Mandatory Attribution & DMCA Guard:** `"Preview · Apple Music ↗"` or `"Preview · Deezer ↗"` pill is locked visible on every preview tile and mini-player (opens `storeUrl` via `url_launcher`). The Indie DMCA report icon is hidden during external previews (`⋯` offers `"Open in Apple Music/Deezer"` + `"Report wrong track match"`).
- **Car-Safe Hand-Off Rules:**
  - *Indie playing → user taps Preview:* Save `resumePoint(trackId, position)`, fade Indie out over `250ms`, start preview, show `↩ Resume Indie Stream` chip.
  - *Preview queue finishes:* **STOP.** Never auto-resume Indie Stream unprompted (prevents startling drivers in Car-Nav mode); user resumes Indie in 1 tap via the chip.
  - *Deezer HTTP 403 / expired `hdnea`:* Re-resolve once via `resolveDeezerPreview`; on failure toast `"Preview unavailable"` and advance queue.

### 4.5 Routing, Placement & Digital Wristband Export

- **Map-First Navigation Placement:** Launch stays `/map`. No 8th bottom-nav tab. Add `"Roots & Streams · Musical family tree & 30s previews"` inside `CrimeMapsNavDrawer` directly beneath `"Indie Stream/Podcast"`, guarded by Firebase Remote Config `roots_enabled` (staged rollout + instant legal kill switch).
- **Top-Level Routes:** `/roots` (Landing Page: *"Start from the Roots"* 1920s sepia rail, *"Start from Today"*, *4 Curated Museum Trails*, *69 Memorials Bridge*) and `/roots/a/:mbid` (`parentNavigatorKey: _rootNavigatorKey`), mounting `PersistentMiniPlayer()` in `RootsScreen`'s `Scaffold.bottomNavigationBar`.
- **"My Soundtrack / Digital Wristband" Drawer & Export:**

```text
┌──────────────────────────────────────┐
│ 🎟 My Soundtrack                 ✕    │
│ ◕─◕─◕─◕─◕─◕─◕  (Avatar beads sorted chronologically by era)
│ 1923 ───────────────────────── 2024  │
│ [ Trail ] [ Songs (5) ] [ Artists (4) ]   Sort: ⏳ By Era | 🕑 Saved
├──────────────────────────────────────┤
│ ── 1920s ──                          │
│ ◕ Ma Rainey        via Muddy W · Mentor   ▶  ⋮ │
│ ── 1950s ──                          │
│ ◕ Muddy Waters     "Hoochie Coochie Man"  ▶  ⋮ │
│ ── 1960s ──                          │
│ ◕ Jimi Hendrix     "Voodoo Child"         ▶  ⋮ │
│ ── 2000s ──                          │
│ ◕ OutKast          "Hey Ya!"              ▶  ⋮ │
├──────────────────────────────────────┤
│ [ ▶ Play my soundtrack (5 × 30s) ]    │
│ [ 🔗 Share Living Trail Card ] ← FREE │
│ Export: [ Apple Music ] [ Spotify ]   │ ← Web Trail Page (Pro / Rewarded)
└──────────────────────────────────────┘
```

  1. **1-Tap Bead Animation (Loginless):** Tapping `🔖` or `♡` arcs a glowing bead into `🎟` (`450ms` `Overlay`) and persists to `hive_ce` `roots_wristband_box` immediately (merges to `users/{uid}/roots_bookmarks` on login).
  2. **Primary Free Share — CAP Living Trail Card (`/trail/<id>`):** `createRootsTrail` writes `roots_trails/{trailId}` and renders a `1200×630` dark-obsidian OG chain card (`Ma Rainey → Muddy Waters → Hendrix → OutKast · 1923 → 2003`) via `@resvg/resvg-wasm`. Recipients tapping in iMessage/WhatsApp/Telegram open `hosting/trail.html` (`<= 50 KB`), play 30s previews loginlessly, and hit `"Build Yours in Crime Maps"` (Web2App funnel).
  3. **Browser-Side Apple Music & Spotify Export (Zero Native Plugins):** Hosted directly on `/trail/<id>`!
     - **Apple Music:** MusicKit JS authorized by `appleMusicDevToken` Cloud Function (ES256 key in Secret Manager) → matches `songs?filter[isrc]=` → `POST /v1/me/library/playlists`.
     - **Spotify (Optional):** OAuth PKCE (`playlist-modify-private`) → searches `isrc:` → creates playlist and displays a transparent match report (`"11/12 matched"`). Gated behind Pro or 1 AdMob Rewarded Video to stay safely inside Spotify Dev-Mode user limits.

### 4.6 Feature-First Flutter Component Layout (`lib/features/roots_streams/`)
```text
lib/features/roots_streams/
  domain/        roots_artist.dart, ego_graph.dart (EgoGraph, EgoNeighbor, EdgeType),
                 edge_evidence.dart, preview_track.dart, wristband_entry.dart,
                 roots_graph_source.dart (abstract provider interface — Freezed v3, 0 UI/Firebase imports)
  data/          firestore_roots_graph_source.dart (Firestore 1-hop + Hive TTL cache),
                 preview_resolver.dart (iTunes 7d -> Deezer 180s CF), wristband_repository.dart
  application/   ego_graph_controller.dart (@riverpod: focus, path stack, RecenterDirection, filters, era)
                 preview_player_controller.dart (@riverpod keepAlive: preview queue, resumePoint)
                 wristband_controller.dart (@riverpod)
  presentation/  roots_screen.dart (LayoutBuilder -> Mobile | Radial | Web3Column + PersistentMiniPlayer)
    widgets/     roots_landing_view.dart, breadcrumb_trail_bar.dart, lineage_arc_row.dart,
                 artist_node.dart, focus_artist_card.dart, peer_chip_strip.dart, edge_badge.dart,
                 edge_evidence_sheet.dart, edge_evidence_popover.dart, preview_track_tile.dart,
                 preview_countdown_ring.dart, attribution_pill.dart, radial_ego_canvas.dart,
                 radial_layout.dart, web_ego_graph.dart, bezier_edge_painter.dart,
                 era_timeline_scrubber.dart, wristband_drawer.dart, local_indie_descendants_shelf.dart
```

---

## 5. Best Suggestions & Crime Maps Unfair-Advantage Features (Ranked MVP → Phase 2 → Phase 3)

| Rank & Phase | Feature | How It Reuses Crime Maps' Live Stack | Revenue, Retention & Viral Impact |
| :--- | :--- | :--- | :--- |
| **#1 · MVP** | **Sonic DNA Passport** *(365-Day Loginless Spotify Wrapped Killer)* | Reuses our **already-deployed `@resvg/resvg-wasm` + `qrcode` renderer** (`renderPinOgImage.ts` `1080×1080` capsule mode)! Selecting/bookmarking 3+ artists computes an Ancestral Breakdown (*"42% Delta Blues · 28% Memphis Soul · 19% 90s Boom-Bap · Earliest Root: Ma Rainey 1923"*) + Nano-QR shortlink (`/r/dna/<id>`). | **Massive Zero-CAC Acquisition** across IG Stories, TikTok & group chats; Pro unlocks custom museum-foil themes & watermark-free HD exports. |
| **#2 · MVP** | **4 Hand-Curated Cultural "Museum Trails" + ~200 Seed Legends** | Seeded as `roots_trails` (`isEditorial: true`): *(1) Gospel-to-Hip-Hop Highway*, *(2) Memphis Beale St. Blues to Phonk*, *(3) Queens of the Mic*, *(4) Atlanta's DNA*, plus `memorial_mbid_map.json` for all **69 `mem-*` memorials**. | **Eliminates Blank-Screen Cold Start** in `<10s`; prime pitch for **Black Music Month (June)** & **Hip-Hop Anniversary (Aug 11)** App Store featuring. |
| **#3 · MVP** | **Indie Creator "Claim Your Lineage" (`tracks.influenceMbids[]`)** | Adds 3-mentor offline autocomplete to `CreatorPortalScreen` (`RightsWarranty` verified) and populates the GPS-ranked `"🎤 Local Indie Descendants"` shelf on legend pages. | **Free Creator-Driven UA:** Indie artists share their Crime Maps link because they sit directly beneath OutKast, Tupac, or Erykah Badu. |
| **#4 · MVP** | **"Debate This Edge" + Verified-Receipt Crowdsourcing** | Attaches directly to existing **`pin_comments/roots_edge_{edgeId}` + `AuthSheet` + `ContentReport`** (zero rules changes!). Fans vote *Agree / Stretch* and post cited links for a gold *Verified Receipt* badge (`>= 15` net upvotes queues for admin graph review). | **Barbershop Debate Virality + Self-Healing Data Moat** filling lineage nuances Wikidata misses. |
| **#5 · Phase 2** | **"Six Degrees of Sound" Path Finder + 100-Year Time-Machine Mix** | Sub-50ms bidirectional BFS Cloud Function over a ~2 MB in-memory graph snapshot (*Blind Lemon Jefferson 1926 → Future 2026*), auto-queuing each hop's 30s preview in `PersistentMiniPlayer` with an on-screen year ticker. | **Headline Pro & Rewarded-Ad Trigger:** 1 free daily run; watch 1 Rewarded Video (`<= 3/day`) for a pass or upgrade to **Crime Maps Pro** for unlimited runs + exports. |
| **#6 · Phase 2** | **"Geo-Roots Migration Map" + Era Slider & 3D Landmark Flyover** | Animates glowing quadratic Bezier polylines client-side in Dart on native Google Maps SDK (**`$0.00` Google Maps COGS!**) (*Mississippi Delta → Chicago → Memphis → Detroit → Atlanta → Compton*) + reuses `StreetView3dScreen` / `Rewarded3dChoiceSheet` at iconic crossroads. | **Unbeatable Visual Moat + Profitable 3D Tiles Monetization** (Pro / Rewarded Video) + App Store brand-safety halo alongside civic data. |
| **#7 · Phase 2** | **"Sample Detective" Tactile A/B Crossfader** | Pre-buffers two `just_audio` instances streaming official iTunes/Deezer CDN previews (`srcIsrc` ↔ `dstIsrc`), crossfading in `150ms` at optional `sampleOffsetSec` hook timestamps with dual store attribution pills (**zero audio proxying**). | **Addictive Session-Length & Apple Affiliate (`at=`/`ct=`) Driver** on `SAMPLED` and `COVERED` edges. |
| **#8 · Phase 2** | **"Lineage Spotlight Boost" Creator Marketplace** | Extends `ArtistBoostSheet` + replay-protected `activateTrackBoost` Cloud Function with RevenueCat consumables (`boost_lineage_7d`, `boost_lineage_30d`) + auto-generated `1080×1080` *"I'm in [Legend]'s Living Lineage"* promo poster. | **High-Margin E3 Consumable ARPPU** (`$9.99–$29.99` server-verified boosts; strictly excluded from memorial-tribute flows). |
| **#9 · Phase 2** | **"Living Monument Drive-By" GPS Proximity Lineage Radio** | Fuses Crime Maps' **69 Hip-Hop Memorials ~500m GPS Proximity Reveal** + Car-Nav `PersistentMiniPlayer`. Passing Nipsey Hussle Square or Beale St. offers a 1-tap, hands-free, **100% ad-free tribute story**: `[Root 30s → Memorial Legend 30s → Local City Indie Descendant 30s]` (graph UI locked `>15 mph`). | **100% Uncopyable Commuter Moat** uniting GPS memorials, cultural history, and local indie radio. |
| **#10 · Phase 2** | **"Blind-Drop Lineage Trivia" (Daily Audio Wordle)** | Scheduled daily 3-question audio/hop puzzle playable instantly inside the `<50 KB` CAP Micro-Shell (zero install needed) with spoiler-free emoji grid shares. | **High Viral K-Factor (`K >= 0.4`) & Daily Streak Retention**; hints monetize via Rewarded Video / Pro archive. |
| **#11 · Phase 3** | **Friend Sonic DNA Compatibility Bridge + B2B Museum / HBCU Licensing** | Tapping a friend's `/r/dna/<id>` computes *"You & @Marcus share 68% Sonic DNA"* + 3-song audio bridge; `"Roots in the Classroom"` free educator tier unlocks museum/festival/radio B2B sponsorships (E5) and funds enterprise **TiVo/Xperi** metadata licensing. | **Compounds Engines E4 & E5** toward Crime Maps' `$1M+/mo` 2027 net profit run-rate. |

---

## 6. Compliance, Licensing & Cost Guardrails

### 6.1 Legal, API & Store Compliance Matrix

| Source / Domain | Mandatory "MUST DO" Guardrails | Strictly Forbidden "MUST NOT DO" |
| :--- | :--- | :--- |
| **Apple iTunes Search & Lookup API** | Render unhideable `"Preview · Apple Music ↗"` badge linking to `trackViewUrl`; stream `previewUrl` and `artworkUrl` directly from Apple CDN; throttle ETL `<= 20 req/min` with 7d Firestore metadata cache & exponential backoff. | **NEVER** proxy, cache, re-host, or splice `.m4a` audio bytes; never strip attribution badges or imply Apple endorsement. |
| **Deezer API** | Display `"Preview · Deezer ↗"` link to `link`; treat `hdnea` preview URLs as ephemeral (~5m TTL via 180s edge-cached resolver); respect `<= 50 req/5s` quota; **verify commercial ToS clearance** before enabling `roots_deezer_enabled` in monetized builds. | **NEVER** download/store `.mp3` files, cache expired signed URLs in 7d snapshots, or ship commercially without ToS confirmation. |
| **Last.fm API** | Keep `roots_lastfm_enabled=false` in production until commercial license confirmation (non-commercial by default); label edges `Similar · algorithmic` and default filter to **OFF**. | **NEVER** mix unverified algorithmic similarity into cited historical mentorship or monetize Last.fm data under non-commercial terms. |
| **Spotify Web API** | Optional browser-side OAuth PKCE on `/trail/<id>` **solely** for user-initiated playlist export; display `"Open in Spotify"` attribution; gate behind Pro/Rewarded to respect Dev Mode user limits (extended quota requires `>= 250k MAU` + org review). | **NEVER** gate core Roots UX behind Spotify login, rely on deprecated Spotify `preview_url`s, or use Spotify data for ML/LLM training. |
| **MusicBrainz & Discogs** | Mirror CC0 core MusicBrainz dumps offline; send custom `User-Agent` with contact email at `<= 1 req/1.1s`; authenticate Discogs via Secret Manager `DISCOGS_TOKEN` (`<= 60 req/min`) and credit `"Data provided by Discogs"` on `"Music Data Credits"` screen. | **NEVER** fire live client-to-MusicBrainz calls from mobile apps or ingest non-CC0 annotations without license checks. |
| **Wikidata, Wikipedia & Wikimedia Commons** | Wikidata facts = CC0. Verify every Commons `P18` image via `extmetadata` (`PD`/`CC0`/`CC-BY`/`CC-BY-SA` only); display author, license link, and `"changes made"` notice; isolate `CC-BY-SA` cards/excerpts with attribution so the app binary is never SA-encumbered. | **NEVER** scrape fair-use album covers/portraits, hotlink full-res Commons originals without thumbnail caching, or crop credits off share cards. |
| **Memorial Sensitivity & Right of Publicity** | Frame strictly as editorial/educational cultural history; enforce **zero ads, zero Pro upsells, and zero paid Boosts** on `?src=memorial` and Living Monument Drive-By flows; provide free estate takedown contact mirroring `MugshotRemovalSheet` / DMCA flows. | **NEVER** use deceased or living artist likenesses in ad creatives, Boost promotions, or implied commercial endorsements. |
| **Indie Creator Mentor Tags & UGC** | Require creator checkbox `"My music is inspired by these artists; no affiliation or endorsement is claimed"`; render `"Influence ≠ affiliation"` label; wire `ContentReport`, user blocking, and DMCA instant-hide (`flagged_dmca`) for Apple Guideline 1.2 compliance. | **NEVER** publish unmoderated affiliation claims or expose private creator email/phone on public `tracks/` docs. |
| **Enterprise Upgrade Path (TiVo / Xperi)** | Isolate all graph reads behind abstract `RootsGraphSource` (`domain/roots_graph_source.dart`) + Remote Config `roots_denylist_mbids` kill switch so Xperi/AllMusic licensed metadata drops in cleanly once `> 50k MAU` or B2B deals justify enterprise licensing. | **NEVER** hard-couple Flutter presentation widgets to raw MusicBrainz/Wikidata JSON shapes or hardcode API keys in `lib/`, `hosting/`, or `docs/`. |

### 6.2 Near-`$0` Unit Economics & COGS Guardrails
- **1-Read Ego-Graph (`~$0.0000006` per uncached artist view):** Pre-materialized `roots_artists/{mbid}` + `hive_ce` 250-artist LRU cache means a typical 10-artist session costs **2–4 Firestore reads total**.
- **0-Read Autocomplete:** The bundled `~250 KB` top-5k `roots_search_index_box` eliminates per-keystroke Firestore queries completely.
- **`$0.00` Audio Bandwidth & Storage COGS:** All 30s previews stream directly from Apple/Deezer CDNs to the client device.
- **`$0.00` Migration Map COGS:** Client-side Dart Bezier arcs render on the free unlimited native Android/iOS Google Maps SDK, while high-COGS Photorealistic 3D Landmark Flyovers remain strictly Pro / Rewarded-Video gated.
- **AdMob Placement Discipline:** Adaptive banner **only** on Roots landing/search list views (auto-hidden for Pro); **never** over the ego-graph canvas, mini-player, Car-Nav HUD, or memorial-originated tribute flows. No entry interstitials.

---

## 7. Phased Build Plan & Open Founder Decisions

### 7.1 Zero-Collision Phased Engineering Roadmap (Swarm-Ready)

| Phase | Timeline | Disjoint File Ownership & Deliverables | Automated Exit & Verification Criteria |
| :--- | :--- | :--- | :--- |
| **P0: Audio Split & Data Spine** | **Week 1** | • **Audio:** `audio_player_service.dart` (`PlaybackSource`), `geo_radio_controller.dart` early-return guards, `persistent_mini_player.dart` preview body + `PreviewCountdownRing` + `AttributionPill`.<br>• **Rules/Schema:** `firestore.rules` (L135 exclusion + `roots_*`), `firestore.indexes.json`, `lib/features/roots_streams/domain/` (Freezed v3 + `RootsGraphSource`).<br>• **Seed ETL:** `functions/src/roots/` seed script + `memorial_mbid_map.json` (69 memorials + ~200 seed legends + 4 Museum Trails). | • Preview completion **never** triggers `GeoRadioController.next()`.<br>• Attribution pill locked visible in widget tests.<br>• `firestore.rules` emulator tests pass (L135 bookmark isolation + default-deny writes). |
| **P1: Mobile Ego-Graph, Bridges & MVP Virality** | **Weeks 1–2** | • **Routing/Drawer:** `app_router.dart` (`/roots`, `/roots/a/:mbid` on `_rootNavigatorKey`), `crime_maps_nav_drawer.dart`, Remote Config `roots_enabled`.<br>• **Mobile UI:** `roots_screen.dart` (mounts `PersistentMiniPlayer`), `breadcrumb_trail_bar.dart`, `lineage_arc_row.dart`, `focus_artist_card.dart`, `edge_evidence_sheet.dart` + `pin_comments/roots_edge_*` Debate tab, `wristband_drawer.dart` (`hive_ce`).<br>• **Bridges & Sonic DNA:** Memorial CTA (`?src=memorial` ad-free), Map city jump, Creator Portal `influenceMbids[]` + Descendants shelf, **Sonic DNA Passport** (`@resvg/resvg-wasm` `1080×1080` poster). | • Zero interstitial ads on `/roots` entry; `src=memorial` suppresses all ads/upsells.<br>• 380ms conveyor re-center & 8-node anti-hairball cap widget tests.<br>• Offline `hive_ce` graph + 0-read autocomplete verified. |
| **P2: Web 3-Column, Radial & CAP Living Trail** | **Weeks 2–3** | • **Web & Tablet:** `web_ego_graph.dart`, `bezier_edge_painter.dart`, midpoint `◉` hover popovers, `era_timeline_scrubber.dart` (`Play this era`), keyboard shortcuts, `radial_ego_canvas.dart` + `radial_layout.dart`.<br>• **CAP Share & Exports:** `hosting/trail.html` (`<= 50 KB`), `createRootsTrail`, `renderTrailOg`, `appleMusicDevToken` (Secret Manager), browser MusicKit JS + optional Spotify PKCE, `"Music Data Credits"` compliance screen. | • `radialLayout()` pure collision unit tests.<br>• `HTTP 200` on `/trail/<id>` (`<= 50 KB` payload, zero Flutter bundle load, OG card renders).<br>• CI secret scan & `flutter analyze --no-pub --fatal-infos` = **0 issues**. |
| **P3: Pro Power Features & Geo-Roots** | **Weeks 3–5** | • **Pro / Rewarded:** `findSixDegreesPath` in-memory bidirectional BFS + Time-Machine Mix, **Geo-Roots Migration Map** (`$0` Dart Bezier arcs + 3D Flyover bridge), **Sample Detective** dual-player A/B crossfader, **Blind-Drop Daily Trivia** CAP mode.<br>• **Creator Monetization & Commuter Moat:** `boost_lineage_7d`/`30d` in `ArtistBoostSheet` + `activateTrackBoost`, **Living Monument Drive-By** (~500m hands-free ad-free tribute story). | • Sub-50ms BFS benchmark + Rewarded/Pro entitlement gate tests (zero Free-Pro leak).<br>• Drive-By speed-lock (`>15 mph`) & 0-ad tribute tests pass. |
| **P4: Scale ETL, Postgres & B2B** | **Post-Launch Scale** | • Cloud Run weekly Wikidata/MusicBrainz bulk dump job + Gemini Flash Wikipedia provenance pipeline (`etlRunId` verify gate).<br>• Optional PostgreSQL canonical analytical store (`>100k` artists), Friend DNA Compatibility Bridge, `"Roots in the Classroom"` HBCU/Museum B2B portal, TiVo/Xperi evaluation (`>50k MAU`). | • DAG cycle-rejection & `<0.70` confidence filter tests; full 3-job GitHub Actions CI green. |

---

### 7.2 Open Founder Decisions (Confirm Yes / No Before Coding Starts)

Please confirm these **4 quick Yes/No decisions** so engineering can lock Phase P0–P1 contracts immediately:

1. **Bundle Into Existing Crime Maps Pro + Free Tier Caps (Recommended: YES):**
   - Keep **1-hop exploration, 30s previews, Museum Trails, Memorial/City bridges, basic Trail Card, and Sonic DNA Poster 100% free & loginless**, cap free saves at **5 Wristband stops / 3 saved Trails**, and bundle unlimited Wristband saves, **Six-Degrees Path Finder**, **Apple Music / Spotify playlist export**, and **HD foil DNA themes** into the **existing `Crime Maps Pro` RevenueCat entitlement** (with 1-run AdMob Rewarded Video passes for free users, and **no new subscription SKU** at launch) — **Yes / No?**
2. **100% Commercial-Safe Day-1 Data Gate (Recommended: YES):**
   - Launch Day-1 MVP strictly on **commercial-cleared sources** (*MusicBrainz CC0 + Wikidata CC0 + Wikipedia CC-BY-SA + license-verified Wikimedia Commons portraits + Apple iTunes Lookup direct CDN previews*), keeping **Deezer fallback previews** (`roots_deezer_enabled=false`) and **Last.fm algorithmic similarity** (`roots_lastfm_enabled=false`) behind Remote Config flags until written commercial ToS confirmation is on file — **Yes / No?**
3. **Zero New `pubspec.yaml` Packages vs. Adding `share_plus` (Recommended: ZERO NEW PACKAGES for MVP):**
   - Keep **zero new Flutter pub dependencies** for MVP (sharing CAP Trail/DNA links via `Clipboard` + `url_launcher` SMS/Email/CAP Messenger intents and running Apple MusicKit JS / Spotify PKCE on the `<= 50 KB` `/trail/<id>` web page), **OR** do you want us to add `share_plus` to `pubspec.yaml` for the native OS share sheet — **Keep Zero New Packages (Yes) / Add `share_plus` (No)?**
4. **Android + Web Launch Scope & Strict Commons-Verified Portraits (Recommended: YES):**
   - Ship MVP simultaneously to **Google Play (Android) + Web (`https://hiphopmaps.com` & `https://411appstore.com`, Firebase fallbacks `crimemaps-515702.web.app` & `appstore-411.web.app`)** first (with iOS following right after Apple Guideline 5.2 attribution review checklist sign-off), and display **only Wikimedia Commons license-verified (`PD` / `CC0` / `CC-BY` / `CC-BY-SA`) artist portraits** (using styled era/genre monogram medallions whenever an artist has no verified free portrait) — **Yes / No?**
