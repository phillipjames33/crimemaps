/**
 * Roots & Streams — Offline Wikidata SPARQL, MusicBrainz, Commons & iTunes ETL Script.
 *
 * Implements the live-verified 5-stage offline ingestion pipeline documented in
 * `docs/ROOTS_AND_STREAMS_PLAN.md` (Section 3):
 *  1. Live-verified Wikidata SPARQL queries (`P737` influenced by, `P1066` student of,
 *     `P434` MusicBrainz ID with `SAMPLE()`, `?mentor wdt:P136 []` musician filter,
 *     `FILTER(LANG(?l) = "en")` Blazegraph timeout guard, and safe `P2031` start-year sanity).
 *  2. MusicBrainz `url-rels` / `artist-rels` / `recording-rels` resolver (`<= 1 req / 1.1s`)
 *     for Rosetta Stone cross-API IDs (`itunesArtistId`, `discogsId`, `amgArtistId`,
 *     `deezerArtistId`, `spotifyArtistId`) and sample/cover ISRCs.
 *  3. Apple iTunes `/lookup?id={itunesArtistId}&entity=song` preview cacher (`<= 20 req/min`,
 *     7-day Firestore `expiresAt` TTL — NEVER proxies `.m4a` bytes).
 *  4. Wikimedia Commons `extmetadata` license verifier (`CC0`, `PD`, `CC-BY-*`, `CC-BY-SA-*` only).
 *  5. `etlRunId`-tagged Firestore batch writer for `roots_artists`, `roots_edges`, and `roots_tracks`.
 *
 * Usage:
 *   npx tsc -p tsconfig.json
 *   node lib/scripts/wikidataRootsEtl.js [--dry-run] [--emulator] [--limit=20] [--etl-run-id=etl_manual]
 */
import * as crypto from 'node:crypto';
import { getApp, getApps, initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { US_METRO_ANCHORS } from '../adapters/usMetroAnchors';
import { asArray, asRecord, defaultFetcher, HttpFetcher } from '../utils/json';

export const WIKIDATA_SPARQL_ENDPOINT = 'https://query.wikidata.org/sparql';
export const MUSICBRAINZ_API_BASE = 'https://musicbrainz.org/ws/2';
export const ITUNES_API_BASE = 'https://itunes.apple.com';
export const COMMONS_API_ENDPOINT = 'https://commons.wikimedia.org/w/api.php';
export const DEFAULT_ROOTS_USER_AGENT =
  'CrimeMapsRootsBot/1.0 (https://crimemaps-515702.web.app; support@crimemaps-515702.web.app)';

export const MUSICBRAINZ_MIN_INTERVAL_MS = 1100;
export const ITUNES_MIN_INTERVAL_MS = 3000; // <= 20 requests / minute
export const ITUNES_TTL_DAYS = 7;
export const MAX_EGO_NEIGHBORS = 20;

export type RootsEdgeType =
  | 'INFLUENCED_BY'
  | 'STUDENT_OF'
  | 'SAMPLED'
  | 'COVERED'
  | 'SIMILAR_TO'
  | 'MEMBER_OF'
  | 'COLLABORATED_WITH'
  | 'PRODUCED_FOR';

export type RootsEdgeSource =
  | 'wikidata'
  | 'musicbrainz'
  | 'lastfm'
  | 'discogs'
  | 'wikipedia_llm'
  | 'editorial';

/**
 * Live-verified Wikidata SPARQL query pulling musicians, `P737`/`P1066` edges,
 * `P434` MBIDs with `SAMPLE()`, and `?mentor wdt:P136 []` non-musician guard.
 */
export function buildMusicianLineageSparql(limit: number = 20): string {
  const safeLimit = Math.max(1, Math.min(200, Math.floor(limit)));
  return `SELECT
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
    LIMIT ${safeLimit * 2}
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
LIMIT ${safeLimit}`;
}

/**
 * Live-verified Cross-Genre Lineage Spine query bridging 1920s Blues/Jazz
 * pioneers into Rock, Funk, Reggae, Hip-Hop, and R&B.
 */
export const WIKIDATA_CROSS_GENRE_SPINE_SPARQL = `SELECT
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
    (wd:Q93349 wd:Q239533)
    (wd:Q44570 wd:Q45001)
    (wd:Q1779 wd:Q313368)
    (wd:Q49575 wd:Q1779)
    (wd:Q690766 wd:Q358538)
    (wd:Q5928 wd:Q5921)
    (wd:Q1478077 wd:Q5928)
    (wd:Q1478077 wd:Q5950)
    (wd:Q409 wd:Q5950)
    (wd:Q1239933 wd:Q472595)
    (wd:Q21914464 wd:Q472595)
    (wd:Q41816524 wd:Q6107)
    (wd:Q120256480 wd:Q130798)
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
ORDER BY ?mentorStartYear ?followerStartYear`;

export interface SparqlBindingCell {
  type: string;
  value: string;
}

export type SparqlBindingRow = Record<string, SparqlBindingCell | undefined>;

export interface MusicBrainzArtistRels {
  mbid: string;
  aliasMbids: string[];
  wikidataQid: string | null;
  discogsId: number | null;
  amgArtistId: number | null;
  itunesArtistId: number | null;
  deezerArtistId: number | null;
  spotifyArtistId: string | null;
  artistEdges: Array<{
    targetMbid: string;
    targetName: string;
    type: 'MEMBER_OF' | 'COLLABORATED_WITH' | 'PRODUCED_FOR';
  }>;
}

export interface MusicBrainzRecordingRel {
  type: 'SAMPLED' | 'COVERED';
  workTitle: string;
  srcIsrc: string | null;
  dstIsrc: string | null;
  targetArtistMbid: string | null;
  targetArtistName: string | null;
}

export interface CommonsLicenseVerification {
  approved: boolean;
  licenseCode: string | null;
  credit: string | null;
  thumbUrl: string | null;
  imageUrl: string | null;
  reason: string;
}

export interface RootsTrackDoc {
  id: string;
  mbid: string;
  title: string;
  artistName: string;
  albumTitle: string | null;
  releaseYear: number | null;
  previewUrl: string;
  storeUrl: string;
  artworkUrl: string | null;
  provider: 'itunes';
  providerTrackId: string;
  isrc: string | null;
  expiresAt: Date;
  fetchedAt: Date;
  etlRunId: string;
}

export interface RootsEgoNeighbor {
  mbid: string;
  name: string;
  thumbUrl: string | null;
  activeStartYear: number | null;
  eraLabel: string;
  edgeId: string;
  type: RootsEdgeType;
  confidence: number;
  source: RootsEdgeSource;
  isAlgorithmic: boolean;
  evidenceCount: number;
  workTitle: string | null;
  evidenceQuoteShort: string | null;
}

export interface RootsArtistSeedInput {
  mbid: string;
  wikidataQid: string | null;
  discogsId: number | null;
  amgArtistId: number | null;
  itunesArtistId: number | null;
  deezerArtistId: number | null;
  spotifyArtistId: string | null;
  aliasMbids: string[];
  name: string;
  artistType: 'person' | 'group' | 'orchestra' | 'choir' | 'character' | 'other';
  primaryGenres: string[];
  activeStartYear: number | null;
  activeEndYear: number | null;
  birthYear: number | null;
  deathYear: number | null;
  originCity: string | null;
  citySlug: string | null;
  stateCode: string | null;
  countryCode: string;
  lat: number | null;
  lng: number | null;
  memorialIds: string[];
  bioSummary: string | null;
  wikipediaUrl: string | null;
  thumbUrl: string | null;
  imageUrl: string | null;
  imageLicense: string | null;
  imageCredit: string | null;
  popularityScore: number;
  topTracks: RootsTrackDoc[];
}

export interface RootsEdgeCitation {
  source: RootsEdgeSource;
  quote: string | null;
  url: string;
  retrievedAt: Date;
  verifiedByHuman: boolean;
}

export interface RootsEdgeSeedInput {
  srcMbid: string;
  dstMbid: string;
  type: RootsEdgeType;
  workTitle?: string | null;
  srcIsrc?: string | null;
  dstIsrc?: string | null;
  confidence: number;
  isAlgorithmic: boolean;
  citations: RootsEdgeCitation[];
}

export interface RateLimiter {
  waitTurn(): Promise<void>;
}

export function createMinIntervalLimiter(minIntervalMs: number): RateLimiter {
  let nextAllowedMs = 0;
  return {
    async waitTurn(): Promise<void> {
      const nowMs = Date.now();
      const delay = Math.max(0, nextAllowedMs - nowMs);
      nextAllowedMs = Math.max(nowMs, nextAllowedMs) + minIntervalMs;
      if (delay > 0) {
        await new Promise<void>((resolve) => {
          setTimeout(resolve, delay);
        });
      }
    },
  };
}

export function extractWikidataQid(uriOrQid: string | undefined): string | null {
  if (!uriOrQid) return null;
  const m = /(Q\d+)$/i.exec(uriOrQid.trim());
  return m?.[1]?.toUpperCase() ?? null;
}

export function parseWktPoint(wkt: string | undefined): { lat: number; lng: number } | null {
  if (!wkt) return null;
  const m = /Point\(\s*([-+]?\d+(?:\.\d+)?)\s+([-+]?\d+(?:\.\d+)?)\s*\)/i.exec(wkt);
  if (!m?.[1] || !m[2]) return null;
  const lng = Number(m[1]);
  const lat = Number(m[2]);
  if (!Number.isFinite(lat) || !Number.isFinite(lng) || Math.abs(lat) > 90 || Math.abs(lng) > 180) {
    return null;
  }
  return { lat, lng };
}

/**
 * Guards against erroneous Wikidata `P2031` work-start statements (e.g. death year
 * entered on P2031 such as Bobby Parker 1937-2013 returning 2013).
 */
export function resolveSafeActiveStartYear(input: {
  workStartYear: number | null;
  inceptionYear: number | null;
  birthYear: number | null;
  deathYear: number | null;
  currentYear?: number;
}): number | null {
  const maxYear = input.deathYear ?? input.currentYear ?? new Date().getUTCFullYear();
  if (input.workStartYear !== null && Number.isInteger(input.workStartYear)) {
    const afterChildhood = input.birthYear === null || input.workStartYear >= input.birthYear + 10;
    const beforeDeath = input.deathYear === null
      ? input.workStartYear <= maxYear
      : input.workStartYear < input.deathYear;
    if (afterChildhood && beforeDeath && input.workStartYear >= 1850) {
      return input.workStartYear;
    }
  }
  if (
    input.inceptionYear !== null &&
    Number.isInteger(input.inceptionYear) &&
    input.inceptionYear >= 1850 &&
    input.inceptionYear <= maxYear
  ) {
    return input.inceptionYear;
  }
  if (input.birthYear !== null && Number.isInteger(input.birthYear) && input.birthYear >= 1830) {
    return input.birthYear + 16;
  }
  return null;
}

export function isEraLineagePlausible(
  mentorStartYear: number | null,
  followerStartYear: number | null,
): boolean {
  if (mentorStartYear === null || followerStartYear === null) return true;
  return mentorStartYear <= followerStartYear + 15;
}

export function resolveCrimeMapsCityAnchor(
  originPlace: string | null,
): { citySlug: string; stateCode: string; lat: number; lng: number } | null {
  if (!originPlace) return null;
  for (const anchor of US_METRO_ANCHORS) {
    if (anchor.pattern.test(originPlace)) {
      return {
        citySlug: anchor.citySlug,
        stateCode: anchor.stateCode,
        lat: anchor.latitude,
        lng: anchor.longitude,
      };
    }
  }
  return null;
}

export async function runWikidataSparql(
  query: string,
  fetcher: HttpFetcher = defaultFetcher,
  userAgent: string = DEFAULT_ROOTS_USER_AGENT,
): Promise<SparqlBindingRow[]> {
  const url = `${WIKIDATA_SPARQL_ENDPOINT}?query=${encodeURIComponent(query)}`;
  const res = await fetcher(url, {
    method: 'GET',
    headers: {
      Accept: 'application/sparql-results+json',
      'User-Agent': userAgent,
    },
  });
  if (!res.ok) {
    throw new Error(`Wikidata SPARQL failed with HTTP ${res.status}`);
  }
  const json = asRecord(await res.json());
  const results = asRecord(json?.['results']);
  const bindings = asArray(results?.['bindings']);
  return bindings
    .map((b) => asRecord(b))
    .filter((r): r is Record<string, unknown> => r !== null)
    .map((r) => {
      const out: SparqlBindingRow = {};
      for (const [k, v] of Object.entries(r)) {
        const cell = asRecord(v);
        if (cell !== null && typeof cell['value'] === 'string') {
          out[k] = {
            type: typeof cell['type'] === 'string' ? cell['type'] : 'literal',
            value: cell['value'],
          };
        }
      }
      return out;
    });
}

function parseNumericIdFromUrl(url: string, pattern: RegExp): number | null {
  const m = pattern.exec(url);
  if (!m?.[1]) return null;
  const n = Number(m[1]);
  return Number.isSafeInteger(n) && n > 0 ? n : null;
}

/**
 * Parses MusicBrainz artist JSON (`inc=url-rels+artist-rels+aliases`) into
 * cross-API Rosetta Stone identifiers and artist-to-artist relationships.
 */
export function parseMusicBrainzArtistPayload(
  mbid: string,
  payload: unknown,
): MusicBrainzArtistRels {
  const root = asRecord(payload) ?? {};
  const result: MusicBrainzArtistRels = {
    mbid: mbid.toLowerCase(),
    aliasMbids: [],
    wikidataQid: null,
    discogsId: null,
    amgArtistId: null,
    itunesArtistId: null,
    deezerArtistId: null,
    spotifyArtistId: null,
    artistEdges: [],
  };

  for (const rel of asArray(root['relations'])) {
    const rec = asRecord(rel);
    if (rec === null) continue;
    const targetType = typeof rec['target-type'] === 'string' ? rec['target-type'] : '';
    const relType = typeof rec['type'] === 'string' ? rec['type'].toLowerCase() : '';

    if (targetType === 'url') {
      const urlRec = asRecord(rec['url']);
      const resource = typeof urlRec?.['resource'] === 'string' ? urlRec['resource'].trim() : '';
      if (!resource) continue;

      if (resource.includes('wikidata.org/wiki/')) {
        result.wikidataQid = result.wikidataQid ?? extractWikidataQid(resource);
      } else if (resource.includes('discogs.com/artist/')) {
        result.discogsId =
          result.discogsId ?? parseNumericIdFromUrl(resource, /\/artist\/(\d+)/i);
      } else if (resource.includes('allmusic.com/artist/')) {
        result.amgArtistId =
          result.amgArtistId ?? parseNumericIdFromUrl(resource, /-mn(\d+)/i);
      } else if (resource.includes('music.apple.com/') && resource.includes('/artist/')) {
        result.itunesArtistId =
          result.itunesArtistId ?? parseNumericIdFromUrl(resource, /\/artist\/(?:[^/]+\/)?(\d+)/i);
      } else if (resource.includes('deezer.com/') && resource.includes('/artist/')) {
        result.deezerArtistId =
          result.deezerArtistId ?? parseNumericIdFromUrl(resource, /\/artist\/(\d+)/i);
      } else if (resource.includes('open.spotify.com/artist/')) {
        const m = /\/artist\/([a-zA-Z0-9]+)/.exec(resource);
        if (m?.[1]) result.spotifyArtistId = result.spotifyArtistId ?? m[1];
      }
      continue;
    }

    if (targetType === 'artist') {
      const artistRec = asRecord(rec['artist']);
      const targetMbid = typeof artistRec?.['id'] === 'string' ? artistRec['id'].toLowerCase() : '';
      const targetName = typeof artistRec?.['name'] === 'string' ? artistRec['name'].trim() : '';
      if (!targetMbid || !targetName || targetMbid === mbid.toLowerCase()) continue;

      if (relType === 'member of band') {
        result.artistEdges.push({ targetMbid, targetName, type: 'MEMBER_OF' });
      } else if (relType === 'collaboration' || relType === 'supporting musician') {
        result.artistEdges.push({ targetMbid, targetName, type: 'COLLABORATED_WITH' });
      } else if (relType === 'producer') {
        result.artistEdges.push({ targetMbid, targetName, type: 'PRODUCED_FOR' });
      }
    }
  }

  return result;
}

export async function resolveMusicBrainzArtistRels(
  mbid: string,
  fetcher: HttpFetcher = defaultFetcher,
  limiter: RateLimiter = createMinIntervalLimiter(MUSICBRAINZ_MIN_INTERVAL_MS),
  userAgent: string = DEFAULT_ROOTS_USER_AGENT,
): Promise<MusicBrainzArtistRels> {
  await limiter.waitTurn();
  const url = `${MUSICBRAINZ_API_BASE}/artist/${encodeURIComponent(mbid)}?inc=url-rels+artist-rels+aliases&fmt=json`;
  const res = await fetcher(url, {
    method: 'GET',
    headers: { Accept: 'application/json', 'User-Agent': userAgent },
  });
  if (!res.ok) {
    throw new Error(`MusicBrainz artist lookup failed (${res.status}) for ${mbid}`);
  }
  return parseMusicBrainzArtistPayload(mbid, await res.json());
}

/**
 * Parses MusicBrainz recording search/lookup payload (`inc=recording-rels+isrcs`)
 * to extract `SAMPLED` and `COVERED` track-level evidence.
 */
export function parseMusicBrainzRecordingsPayload(payload: unknown): MusicBrainzRecordingRel[] {
  const root = asRecord(payload) ?? {};
  const out: MusicBrainzRecordingRel[] = [];
  for (const recItem of asArray(root['recordings'])) {
    const rec = asRecord(recItem);
    if (rec === null) continue;
    const workTitle = typeof rec['title'] === 'string' ? rec['title'].trim() : '';
    const srcIsrcs = asArray(rec['isrcs']).filter((x): x is string => typeof x === 'string');
    const srcIsrc = srcIsrcs[0]?.toUpperCase() ?? null;

    for (const rel of asArray(rec['relations'])) {
      const relRec = asRecord(rel);
      if (relRec === null) continue;
      const relType = typeof relRec['type'] === 'string' ? relRec['type'].toLowerCase() : '';
      const mappedType: 'SAMPLED' | 'COVERED' | null =
        relType.includes('samples') ? 'SAMPLED' : relType === 'cover' ? 'COVERED' : null;
      if (mappedType === null) continue;

      const targetRecording = asRecord(relRec['recording']);
      const targetIsrcs = asArray(targetRecording?.['isrcs']).filter(
        (x): x is string => typeof x === 'string',
      );
      const credits = asArray(targetRecording?.['artist-credit']);
      const firstCredit = asRecord(credits[0]);
      const targetArtist = asRecord(firstCredit?.['artist']);

      out.push({
        type: mappedType,
        workTitle,
        srcIsrc,
        dstIsrc: targetIsrcs[0]?.toUpperCase() ?? null,
        targetArtistMbid:
          typeof targetArtist?.['id'] === 'string' ? targetArtist['id'].toLowerCase() : null,
        targetArtistName:
          typeof targetArtist?.['name'] === 'string' ? targetArtist['name'].trim() : null,
      });
    }
  }
  return out;
}

export async function resolveMusicBrainzRecordingRels(
  mbid: string,
  fetcher: HttpFetcher = defaultFetcher,
  limiter: RateLimiter = createMinIntervalLimiter(MUSICBRAINZ_MIN_INTERVAL_MS),
  userAgent: string = DEFAULT_ROOTS_USER_AGENT,
): Promise<MusicBrainzRecordingRel[]> {
  await limiter.waitTurn();
  const url = `${MUSICBRAINZ_API_BASE}/recording?artist=${encodeURIComponent(mbid)}&inc=recording-rels+isrcs&limit=25&fmt=json`;
  const res = await fetcher(url, {
    method: 'GET',
    headers: { Accept: 'application/json', 'User-Agent': userAgent },
  });
  if (!res.ok) {
    throw new Error(`MusicBrainz recording lookup failed (${res.status}) for ${mbid}`);
  }
  return parseMusicBrainzRecordingsPayload(await res.json());
}

function stripHtmlTags(raw: string): string {
  return raw.replace(/<[^>]*>/g, ' ').replace(/\s+/g, ' ').trim();
}

/**
 * Verifies Wikimedia Commons `extmetadata` licensing.
 * Accepts ONLY `CC0`, `Public domain`, `CC-BY-*`, or `CC-BY-SA-*`.
 */
export function verifyCommonsLicense(
  extmetadata: Record<string, unknown> | null,
): { approved: boolean; licenseCode: string | null; credit: string | null; reason: string } {
  if (extmetadata === null) {
    return { approved: false, licenseCode: null, credit: null, reason: 'Missing extmetadata.' };
  }
  const readMetaValue = (key: string): string => {
    const entry = asRecord(extmetadata[key]);
    return typeof entry?.['value'] === 'string' ? stripHtmlTags(entry['value']) : '';
  };

  const shortName = readMetaValue('LicenseShortName');
  const usageTerms = readMetaValue('UsageTerms');
  const combined = `${shortName} ${usageTerms}`.trim();
  const lower = combined.toLowerCase();

  if (
    lower.includes('noncommercial') ||
    lower.includes('non-commercial') ||
    lower.includes('noderivs') ||
    /\bcc[\s-]*by[\s-]*(?:nc|nd)\b/i.test(combined) ||
    lower.includes('fair use') ||
    lower.includes('copyrighted')
  ) {
    return {
      approved: false,
      licenseCode: shortName || null,
      credit: null,
      reason: `Disallowed license (${shortName || usageTerms}).`,
    };
  }

  let normalizedCode: string | null = null;
  if (/\bcc0\b/i.test(combined) || lower.includes('cc zero')) {
    normalizedCode = 'CC0';
  } else if (lower.includes('public domain') || /\bpd\b/i.test(shortName)) {
    normalizedCode = 'PD';
  } else if (/\bcc[\s-]*by[\s-]*sa\b/i.test(combined)) {
    const ver = /(\d\.\d)/.exec(combined)?.[1] ?? '4.0';
    normalizedCode = `CC-BY-SA-${ver}`;
  } else if (/\bcc[\s-]*by\b/i.test(combined)) {
    const ver = /(\d\.\d)/.exec(combined)?.[1] ?? '4.0';
    normalizedCode = `CC-BY-${ver}`;
  }

  if (normalizedCode === null) {
    return {
      approved: false,
      licenseCode: shortName || null,
      credit: null,
      reason: `Unrecognized or non-free license (${shortName || 'unknown'}).`,
    };
  }

  const artist = readMetaValue('Artist') || readMetaValue('Credit') || 'Wikimedia Commons Contributor';
  const credit = `${artist} (${normalizedCode})`;
  return {
    approved: true,
    licenseCode: normalizedCode,
    credit,
    reason: 'Approved open license.',
  };
}

export async function verifyCommonsImageFile(
  fileUrlOrTitle: string,
  fetcher: HttpFetcher = defaultFetcher,
  userAgent: string = DEFAULT_ROOTS_USER_AGENT,
): Promise<CommonsLicenseVerification> {
  const fileMatch = /File:([^?#]+)$/i.exec(fileUrlOrTitle) ?? /\/([^/?#]+)$/.exec(fileUrlOrTitle);
  const rawName = fileMatch?.[1] ? decodeURIComponent(fileMatch[1]) : fileUrlOrTitle;
  const title = rawName.startsWith('File:') ? rawName : `File:${rawName}`;

  const url = `${COMMONS_API_ENDPOINT}?action=query&titles=${encodeURIComponent(title)}&prop=imageinfo&iiprop=extmetadata|url&iiurlwidth=800&format=json`;
  const res = await fetcher(url, {
    method: 'GET',
    headers: { Accept: 'application/json', 'User-Agent': userAgent },
  });
  if (!res.ok) {
    return {
      approved: false,
      licenseCode: null,
      credit: null,
      thumbUrl: null,
      imageUrl: null,
      reason: `Commons API returned HTTP ${res.status}`,
    };
  }

  const json = asRecord(await res.json());
  const query = asRecord(json?.['query']);
  const pages = asRecord(query?.['pages']) ?? {};
  const firstPage = asRecord(Object.values(pages)[0]);
  const firstInfo = asRecord(asArray(firstPage?.['imageinfo'])[0]);
  if (firstInfo === null) {
    return {
      approved: false,
      licenseCode: null,
      credit: null,
      thumbUrl: null,
      imageUrl: null,
      reason: 'No imageinfo returned by Commons.',
    };
  }

  const licenseCheck = verifyCommonsLicense(asRecord(firstInfo['extmetadata']));
  if (!licenseCheck.approved) {
    return {
      ...licenseCheck,
      thumbUrl: null,
      imageUrl: null,
    };
  }

  const thumbUrl = typeof firstInfo['thumburl'] === 'string' ? firstInfo['thumburl'] : null;
  const imageUrl = typeof firstInfo['url'] === 'string' ? firstInfo['url'] : thumbUrl;
  return {
    approved: true,
    licenseCode: licenseCheck.licenseCode,
    credit: licenseCheck.credit,
    thumbUrl,
    imageUrl,
    reason: licenseCheck.reason,
  };
}

function normalizeArtistNameForMatch(raw: string): string {
  return raw
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, ' ')
    .trim();
}

/**
 * Fetches 30s Apple iTunes audio preview metadata via deterministic `/lookup?id=`
 * (`<= 20 req/min`), caching URLs for 7 days and NEVER proxying `.m4a` audio bytes.
 */
export async function fetchItunesPreviewTracks(params: {
  mbid: string;
  artistName: string;
  itunesArtistId: number | null;
  etlRunId: string;
  now?: Date;
  limit?: number;
  fetcher?: HttpFetcher;
  limiter?: RateLimiter;
}): Promise<RootsTrackDoc[]> {
  const fetcher = params.fetcher ?? defaultFetcher;
  const limiter = params.limiter ?? createMinIntervalLimiter(ITUNES_MIN_INTERVAL_MS);
  const now = params.now ?? new Date();
  const limit = Math.max(1, Math.min(10, params.limit ?? 5));
  const expiresAt = new Date(now.getTime() + ITUNES_TTL_DAYS * 24 * 60 * 60 * 1000);

  await limiter.waitTurn();
  const url = params.itunesArtistId !== null
    ? `${ITUNES_API_BASE}/lookup?id=${params.itunesArtistId}&entity=song&limit=${limit}`
    : `${ITUNES_API_BASE}/search?term=${encodeURIComponent(params.artistName)}&entity=song&attribute=artistTerm&limit=${limit * 2}`;

  const res = await fetcher(url, {
    method: 'GET',
    headers: { Accept: 'application/json', 'User-Agent': DEFAULT_ROOTS_USER_AGENT },
  });
  if (!res.ok) {
    throw new Error(`iTunes API returned HTTP ${res.status} for ${params.artistName}`);
  }

  const json = asRecord(await res.json());
  const results = asArray(json?.['results']);
  const normalizedTarget = normalizeArtistNameForMatch(params.artistName);
  const tracks: RootsTrackDoc[] = [];

  for (const raw of results) {
    const rec = asRecord(raw);
    if (rec === null || rec['wrapperType'] !== 'track') continue;
    const previewUrl = typeof rec['previewUrl'] === 'string' ? rec['previewUrl'].trim() : '';
    const storeUrl = typeof rec['trackViewUrl'] === 'string' ? rec['trackViewUrl'].trim() : '';
    const title = typeof rec['trackName'] === 'string' ? rec['trackName'].trim() : '';
    const artistName = typeof rec['artistName'] === 'string' ? rec['artistName'].trim() : '';
    const trackIdNum = typeof rec['trackId'] === 'number' ? rec['trackId'] : null;

    if (!previewUrl.startsWith('https://') || !storeUrl.startsWith('https://') || !title || trackIdNum === null) {
      continue;
    }

    // Guard against song-title collisions (e.g. another artist singing a song titled "Ma Rainey").
    if (params.itunesArtistId === null) {
      const candidateNorm = normalizeArtistNameForMatch(artistName);
      if (candidateNorm !== normalizedTarget && !candidateNorm.includes(normalizedTarget)) {
        continue;
      }
    }

    const releaseDateStr = typeof rec['releaseDate'] === 'string' ? rec['releaseDate'] : '';
    const yearMatch = /^(\d{4})/.exec(releaseDateStr);
    const releaseYear = yearMatch?.[1] ? Number(yearMatch[1]) : null;
    const artwork100 = typeof rec['artworkUrl100'] === 'string' ? rec['artworkUrl100'].trim() : '';
    const artworkUrl = artwork100 ? artwork100.replace('100x100bb', '600x600bb') : null;
    const providerTrackId = String(trackIdNum);

    tracks.push({
      id: `itunes_${providerTrackId}`,
      mbid: params.mbid.toLowerCase(),
      title,
      artistName: artistName || params.artistName,
      albumTitle: typeof rec['collectionName'] === 'string' ? rec['collectionName'].trim() : null,
      releaseYear,
      previewUrl,
      storeUrl,
      artworkUrl,
      provider: 'itunes',
      providerTrackId,
      isrc: null,
      expiresAt,
      fetchedAt: now,
      etlRunId: params.etlRunId,
    });
    if (tracks.length >= limit) break;
  }

  return tracks;
}

function buildEdgeId(edge: RootsEdgeSeedInput): { srcMbid: string; dstMbid: string; edgeId: string } {
  const symmetric = edge.type === 'SIMILAR_TO' || edge.type === 'COLLABORATED_WITH';
  let srcMbid = edge.srcMbid.toLowerCase();
  let dstMbid = edge.dstMbid.toLowerCase();
  if (symmetric && srcMbid > dstMbid) {
    [srcMbid, dstMbid] = [dstMbid, srcMbid];
  }
  const base = `${srcMbid}__${edge.type}__${dstMbid}`;
  if (edge.workTitle && edge.workTitle.trim().length > 0) {
    const hash = crypto
      .createHash('sha1')
      .update(edge.workTitle.trim().toLowerCase())
      .digest('hex')
      .slice(0, 8);
    return { srcMbid, dstMbid, edgeId: `${base}__${hash}` };
  }
  return { srcMbid, dstMbid, edgeId: base };
}

function formatEraLabel(startYear: number | null, endYear: number | null): string {
  if (startYear === null) return 'Archive';
  if (endYear !== null && endYear >= startYear) return `${startYear}-${endYear}`;
  return `${startYear}-present`;
}

function neighborScore(edge: RootsEdgeSeedInput, otherPopularity: number): number {
  return edge.confidence * Math.max(1, edge.citations.length) * Math.log1p(Math.max(1, otherPopularity));
}

function toEgoNeighbor(
  edgeId: string,
  edge: RootsEdgeSeedInput,
  other: RootsArtistSeedInput,
): RootsEgoNeighbor {
  const firstCitation = edge.citations[0];
  return {
    mbid: other.mbid,
    name: other.name,
    thumbUrl: other.thumbUrl,
    activeStartYear: other.activeStartYear,
    eraLabel: formatEraLabel(other.activeStartYear, other.activeEndYear),
    edgeId,
    type: edge.type,
    confidence: edge.confidence,
    source: firstCitation?.source ?? 'wikidata',
    isAlgorithmic: edge.isAlgorithmic,
    evidenceCount: edge.citations.length,
    workTitle: edge.workTitle ?? null,
    evidenceQuoteShort: firstCitation?.quote ? firstCitation.quote.slice(0, 140) : null,
  };
}

const SYMMETRIC_EDGE_TYPES = new Set<RootsEdgeType>(['SIMILAR_TO', 'COLLABORATED_WITH']);

/**
 * Materializes `roots_artists` (O(1) 1-hop ego buckets), `roots_edges`, and `roots_tracks`
 * in Firestore batches stamped with `etlRunId` for deterministic rollback.
 */
export async function writeRootsEtlBatch(params: {
  db: FirebaseFirestore.Firestore;
  artists: RootsArtistSeedInput[];
  edges: RootsEdgeSeedInput[];
  tracks?: RootsTrackDoc[];
  etlRunId: string;
  now?: Date;
  dryRun?: boolean;
}): Promise<{ artistsWritten: number; edgesWritten: number; tracksWritten: number }> {
  const now = params.now ?? new Date();
  const artistMap = new Map<string, RootsArtistSeedInput>();
  for (const a of params.artists) {
    artistMap.set(a.mbid.toLowerCase(), { ...a, mbid: a.mbid.toLowerCase() });
  }

  const mentorsByArtist = new Map<string, Array<{ score: number; item: RootsEgoNeighbor }>>();
  const peersByArtist = new Map<string, Array<{ score: number; item: RootsEgoNeighbor }>>();
  const followersByArtist = new Map<string, Array<{ score: number; item: RootsEgoNeighbor }>>();

  const canonicalEdges: Array<{ edgeId: string; srcMbid: string; dstMbid: string; edge: RootsEdgeSeedInput }> = [];
  const seenEdgeIds = new Set<string>();

  for (const edge of params.edges) {
    const { srcMbid, dstMbid, edgeId } = buildEdgeId(edge);
    if (srcMbid === dstMbid || seenEdgeIds.has(edgeId)) continue;
    const srcArtist = artistMap.get(srcMbid);
    const dstArtist = artistMap.get(dstMbid);
    if (srcArtist === undefined || dstArtist === undefined) continue;

    seenEdgeIds.add(edgeId);
    canonicalEdges.push({ edgeId, srcMbid, dstMbid, edge });

    if (SYMMETRIC_EDGE_TYPES.has(edge.type)) {
      const pSrc = peersByArtist.get(srcMbid) ?? [];
      pSrc.push({
        score: neighborScore(edge, dstArtist.popularityScore),
        item: toEgoNeighbor(edgeId, edge, dstArtist),
      });
      peersByArtist.set(srcMbid, pSrc);

      const pDst = peersByArtist.get(dstMbid) ?? [];
      pDst.push({
        score: neighborScore(edge, srcArtist.popularityScore),
        item: toEgoNeighbor(edgeId, edge, srcArtist),
      });
      peersByArtist.set(dstMbid, pDst);
    } else {
      // Directed edge: src is child/follower -> dst is mentor/source
      const mList = mentorsByArtist.get(srcMbid) ?? [];
      mList.push({
        score: neighborScore(edge, dstArtist.popularityScore),
        item: toEgoNeighbor(edgeId, edge, dstArtist),
      });
      mentorsByArtist.set(srcMbid, mList);

      const fList = followersByArtist.get(dstMbid) ?? [];
      fList.push({
        score: neighborScore(edge, srcArtist.popularityScore),
        item: toEgoNeighbor(edgeId, edge, srcArtist),
      });
      followersByArtist.set(dstMbid, fList);
    }
  }

  const allTracks: RootsTrackDoc[] = [...(params.tracks ?? [])];
  for (const artist of artistMap.values()) {
    for (const track of artist.topTracks) {
      allTracks.push(track);
    }
  }

  if (params.dryRun === true) {
    return {
      artistsWritten: artistMap.size,
      edgesWritten: canonicalEdges.length,
      tracksWritten: allTracks.length,
    };
  }

  type WriteOp = (batch: FirebaseFirestore.WriteBatch) => void;
  const ops: WriteOp[] = [];

  for (const artist of artistMap.values()) {
    const sortTop = (list: Array<{ score: number; item: RootsEgoNeighbor }>) =>
      list
        .slice()
        .sort((a, b) => b.score - a.score)
        .map((x) => x.item);

    const allMentors = sortTop(mentorsByArtist.get(artist.mbid) ?? []);
    const allPeers = sortTop(peersByArtist.get(artist.mbid) ?? []);
    const allFollowers = sortTop(followersByArtist.get(artist.mbid) ?? []);

    const docRef = params.db.collection('roots_artists').doc(artist.mbid);
    ops.push((batch) => {
      batch.set(
        docRef,
        {
          ...artist,
          mergedIntoMbid: null,
          eraLabel: formatEraLabel(artist.activeStartYear, artist.activeEndYear),
          mentors: allMentors.slice(0, MAX_EGO_NEIGHBORS),
          peers: allPeers.slice(0, MAX_EGO_NEIGHBORS),
          followers: allFollowers.slice(0, MAX_EGO_NEIGHBORS),
          mentorTotal: allMentors.length,
          peerTotal: allPeers.length,
          followerTotal: allFollowers.length,
          hasMoreMentors: allMentors.length > MAX_EGO_NEIGHBORS,
          hasMorePeers: allPeers.length > MAX_EGO_NEIGHBORS,
          hasMoreFollowers: allFollowers.length > MAX_EGO_NEIGHBORS,
          etlRunId: params.etlRunId,
          updatedAt: now,
        },
        { merge: true },
      );
    });
  }

  for (const { edgeId, srcMbid, dstMbid, edge } of canonicalEdges) {
    const docRef = params.db.collection('roots_edges').doc(edgeId);
    ops.push((batch) => {
      batch.set(
        docRef,
        {
          srcMbid,
          dstMbid,
          type: edge.type,
          workTitle: edge.workTitle ?? null,
          srcIsrc: edge.srcIsrc ?? null,
          dstIsrc: edge.dstIsrc ?? null,
          confidence: edge.confidence,
          isAlgorithmic: edge.isAlgorithmic,
          evidenceCount: edge.citations.length,
          citations: edge.citations,
          etlRunId: params.etlRunId,
          updatedAt: now,
        },
        { merge: true },
      );
    });
  }

  for (const track of allTracks) {
    const docRef = params.db.collection('roots_tracks').doc(track.id);
    ops.push((batch) => {
      batch.set(
        docRef,
        {
          ...track,
          etlRunId: params.etlRunId,
        },
        { merge: true },
      );
    });
  }

  const CHUNK_SIZE = 450;
  for (let i = 0; i < ops.length; i += CHUNK_SIZE) {
    const batch = params.db.batch();
    for (const apply of ops.slice(i, i + CHUNK_SIZE)) {
      apply(batch);
    }
    await batch.commit();
  }

  return {
    artistsWritten: artistMap.size,
    edgesWritten: canonicalEdges.length,
    tracksWritten: allTracks.length,
  };
}

function parseCliArgs(argv: readonly string[]): {
  dryRun: boolean;
  emulator: boolean;
  limit: number;
  etlRunId: string;
} {
  let dryRun = false;
  let emulator = false;
  let limit = 20;
  let etlRunId = `etl_${new Date().toISOString().slice(0, 10).replace(/-/g, '_')}_001`;
  for (const arg of argv) {
    if (arg === '--dry-run') dryRun = true;
    else if (arg === '--emulator') emulator = true;
    else if (arg.startsWith('--limit=')) {
      const parsed = Number(arg.slice('--limit='.length));
      if (Number.isInteger(parsed) && parsed > 0) limit = parsed;
    } else if (arg.startsWith('--etl-run-id=')) {
      const val = arg.slice('--etl-run-id='.length).trim();
      if (val.length > 0) etlRunId = val;
    }
  }
  return { dryRun, emulator, limit, etlRunId };
}

export async function runWikidataRootsEtlCli(argv: readonly string[]): Promise<void> {
  const opts = parseCliArgs(argv);
  if (opts.emulator && !process.env['FIRESTORE_EMULATOR_HOST']) {
    process.env['FIRESTORE_EMULATOR_HOST'] = '127.0.0.1:8080';
  }
  const app = getApps().length === 0 ? initializeApp({ projectId: 'crimemaps-515702' }) : getApp();
  const db = getFirestore(app);
  const now = new Date();

  const mbLimiter = createMinIntervalLimiter(MUSICBRAINZ_MIN_INTERVAL_MS);
  const itunesLimiter = createMinIntervalLimiter(ITUNES_MIN_INTERVAL_MS);

  const spineRows = await runWikidataSparql(WIKIDATA_CROSS_GENRE_SPINE_SPARQL);
  const generalRows = await runWikidataSparql(buildMusicianLineageSparql(opts.limit));
  const combined = [...spineRows, ...generalRows];

  const artistMap = new Map<string, RootsArtistSeedInput>();
  const edges: RootsEdgeSeedInput[] = [];

  for (const row of combined) {
    const srcMbid = row['followerMbid']?.value ?? row['artistMbid']?.value ?? '';
    const dstMbid = row['mentorMbid']?.value ?? '';
    if (!srcMbid || !dstMbid || srcMbid === dstMbid) continue;

    const srcName = row['followerLabel']?.value ?? row['artistLabel']?.value ?? '';
    const dstName = row['mentorLabel']?.value ?? '';
    if (!srcName || !dstName) continue;

    const srcYearRaw = row['followerStartYear']?.value ?? row['startYear']?.value;
    const dstYearRaw = row['mentorStartYear']?.value;
    const srcStart = srcYearRaw ? Number(srcYearRaw) : null;
    const dstStart = dstYearRaw ? Number(dstYearRaw) : null;
    if (!isEraLineagePlausible(dstStart, srcStart)) continue;

    if (!artistMap.has(srcMbid.toLowerCase())) {
      const originPlace = row['followerOrigin']?.value ?? row['originPlace']?.value ?? null;
      const anchor = resolveCrimeMapsCityAnchor(originPlace);
      const coords = parseWktPoint(row['originCoords']?.value);
      const imgUri = row['followerImage']?.value ?? row['commonsImage']?.value;
      const commons = imgUri ? await verifyCommonsImageFile(imgUri) : null;
      const mbRels = await resolveMusicBrainzArtistRels(srcMbid, defaultFetcher, mbLimiter).catch(
        () => null,
      );
      const tracks = await fetchItunesPreviewTracks({
        mbid: srcMbid,
        artistName: srcName,
        itunesArtistId: mbRels?.itunesArtistId ?? null,
        etlRunId: opts.etlRunId,
        now,
        limiter: itunesLimiter,
      }).catch(() => []);

      artistMap.set(srcMbid.toLowerCase(), {
        mbid: srcMbid.toLowerCase(),
        wikidataQid: extractWikidataQid(row['follower']?.value ?? row['artist']?.value),
        discogsId: mbRels?.discogsId ?? null,
        amgArtistId: mbRels?.amgArtistId ?? null,
        itunesArtistId: mbRels?.itunesArtistId ?? null,
        deezerArtistId: mbRels?.deezerArtistId ?? null,
        spotifyArtistId: mbRels?.spotifyArtistId ?? null,
        aliasMbids: mbRels?.aliasMbids ?? [],
        name: srcName,
        artistType: 'person',
        primaryGenres: (row['followerGenres']?.value ?? row['genres']?.value ?? '')
          .split(',')
          .map((g) => g.trim())
          .filter(Boolean)
          .slice(0, 5),
        activeStartYear: resolveSafeActiveStartYear({
          workStartYear: srcStart,
          inceptionYear: null,
          birthYear: null,
          deathYear: null,
        }),
        activeEndYear: null,
        birthYear: null,
        deathYear: null,
        originCity: originPlace,
        citySlug: anchor?.citySlug ?? null,
        stateCode: anchor?.stateCode ?? null,
        countryCode: 'US',
        lat: coords?.lat ?? anchor?.lat ?? null,
        lng: coords?.lng ?? anchor?.lng ?? null,
        memorialIds: [],
        bioSummary: null,
        wikipediaUrl: row['followerWiki']?.value ?? row['wikipediaUrl']?.value ?? null,
        thumbUrl: commons?.approved ? commons.thumbUrl : null,
        imageUrl: commons?.approved ? commons.imageUrl : null,
        imageLicense: commons?.approved ? commons.licenseCode : null,
        imageCredit: commons?.approved ? commons.credit : null,
        popularityScore: 50,
        topTracks: tracks,
      });
    }

    if (!artistMap.has(dstMbid.toLowerCase())) {
      const originPlace = row['mentorOrigin']?.value ?? null;
      const anchor = resolveCrimeMapsCityAnchor(originPlace);
      artistMap.set(dstMbid.toLowerCase(), {
        mbid: dstMbid.toLowerCase(),
        wikidataQid: extractWikidataQid(row['mentor']?.value),
        discogsId: null,
        amgArtistId: null,
        itunesArtistId: null,
        deezerArtistId: null,
        spotifyArtistId: null,
        aliasMbids: [],
        name: dstName,
        artistType: 'person',
        primaryGenres: [],
        activeStartYear: resolveSafeActiveStartYear({
          workStartYear: dstStart,
          inceptionYear: null,
          birthYear: null,
          deathYear: null,
        }),
        activeEndYear: null,
        birthYear: null,
        deathYear: null,
        originCity: originPlace,
        citySlug: anchor?.citySlug ?? null,
        stateCode: anchor?.stateCode ?? null,
        countryCode: 'US',
        lat: anchor?.lat ?? null,
        lng: anchor?.lng ?? null,
        memorialIds: [],
        bioSummary: null,
        wikipediaUrl: null,
        thumbUrl: null,
        imageUrl: null,
        imageLicense: null,
        imageCredit: null,
        popularityScore: 60,
        topTracks: [],
      });
    }

    const propUri = row['edgeProp']?.value ?? '';
    const edgeType: RootsEdgeType = propUri.endsWith('P1066') ? 'STUDENT_OF' : 'INFLUENCED_BY';
    edges.push({
      srcMbid: srcMbid.toLowerCase(),
      dstMbid: dstMbid.toLowerCase(),
      type: edgeType,
      confidence: 0.85,
      isAlgorithmic: false,
      citations: [
        {
          source: 'wikidata',
          quote: `${srcName} documented via Wikidata ${edgeType === 'STUDENT_OF' ? 'P1066' : 'P737'} (${dstName}).`,
          url: row['follower']?.value ?? row['artist']?.value ?? WIKIDATA_SPARQL_ENDPOINT,
          retrievedAt: now,
          verifiedByHuman: false,
        },
      ],
    });
  }

  const summary = await writeRootsEtlBatch({
    db,
    artists: Array.from(artistMap.values()),
    edges,
    etlRunId: opts.etlRunId,
    now,
    dryRun: opts.dryRun,
  });

  console.log(
    JSON.stringify({
      ok: true,
      dryRun: opts.dryRun,
      etlRunId: opts.etlRunId,
      ...summary,
    }),
  );
}

if (require.main === module) {
  runWikidataRootsEtlCli(process.argv.slice(2)).catch((err: unknown) => {
    console.error('wikidataRootsEtl failed:', err instanceof Error ? err.message : String(err));
    process.exitCode = 1;
  });
}
