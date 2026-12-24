/**
 * Official FBI Wanted Public API adapter (`https://api.fbi.gov/wanted/v1/list`).
 *
 * Returns official U.S. wanted / fugitive public records with FBI-hosted
 * mugshot / poster photographs mapped cleanly across all 35 U.S. preset metros
 * and U.S. FBI Field Offices while staying well within `api.fbi.gov` rate limits.
 */
import { CrimeFeedProvider, RawCrimeRecord } from '../types';
import {
  asArray,
  asRecord,
  defaultFetcher,
  HttpFetcher,
  JsonRecord,
  readString,
} from '../utils/json';
import {
  deterministicCoordOffset,
  FBI_FIELD_OFFICE_ANCHORS,
  FBI_FIELD_OFFICE_RELATED_STATES,
  MetroAnchor,
  resolveUsMetroAnchor,
  resolveUsMetroAnchorForStates,
} from './usMetroAnchors';

export const TOP_10_HIPHOP_FBI_FIELD_OFFICES = [
  'atlanta',
  'newyork',
  'chicago',
  'losangeles',
  'detroit',
  'memphis',
  'houston',
  'dallas',
  'miami',
  'philadelphia',
] as const;

export type Top10FbiFieldOffice = (typeof TOP_10_HIPHOP_FBI_FIELD_OFFICES)[number];

/** Exact Top 10 Hip-Hop City anchors keyed by FBI Field Office slug. */
export const TOP_10_FBI_OFFICE_CITY_ANCHORS: Readonly<Record<Top10FbiFieldOffice, MetroAnchor>> = {
  atlanta: {
    citySlug: 'atlanta',
    cityName: 'Atlanta',
    stateCode: 'GA',
    latitude: 33.7605,
    longitude: -84.3885,
  },
  newyork: {
    citySlug: 'new_york',
    cityName: 'New York',
    stateCode: 'NY',
    latitude: 40.7128,
    longitude: -74.006,
  },
  chicago: {
    citySlug: 'chicago',
    cityName: 'Chicago',
    stateCode: 'IL',
    latitude: 41.8835,
    longitude: -87.632,
  },
  losangeles: {
    citySlug: 'los_angeles',
    cityName: 'Los Angeles',
    stateCode: 'CA',
    latitude: 34.0522,
    longitude: -118.2437,
  },
  detroit: {
    citySlug: 'detroit',
    cityName: 'Detroit',
    stateCode: 'MI',
    latitude: 42.3314,
    longitude: -83.0458,
  },
  memphis: {
    citySlug: 'memphis',
    cityName: 'Memphis',
    stateCode: 'TN',
    latitude: 35.1495,
    longitude: -90.049,
  },
  houston: {
    citySlug: 'houston',
    cityName: 'Houston',
    stateCode: 'TX',
    latitude: 29.7589,
    longitude: -95.3677,
  },
  dallas: {
    citySlug: 'dallas',
    cityName: 'Dallas',
    stateCode: 'TX',
    latitude: 32.7767,
    longitude: -96.797,
  },
  miami: {
    citySlug: 'miami',
    cityName: 'Miami',
    stateCode: 'FL',
    latitude: 25.7617,
    longitude: -80.1918,
  },
  philadelphia: {
    citySlug: 'philadelphia',
    cityName: 'Philadelphia',
    stateCode: 'PA',
    latitude: 39.9526,
    longitude: -75.1652,
  },
};

export interface FbiWantedConfig {
  id: string;
  /** Number of general 50-item pages to fetch (0 = field offices only; default: 18). */
  pages?: number;
  /** Optional priority FBI Field Office slugs to query directly with `pageSize=20`. */
  priorityFieldOffices?: readonly string[];
  /**
   * When `priorityFieldOffices` is omitted, automatically queries all 10 Top Hip-Hop
   * Cities' FBI Field Offices (`pageSize=20`) right after the first general batch
   * (default: true).
   */
  includeTop10FieldOffices?: boolean;
  /** Records per field-office request (default: 20, max: 50). */
  officePageSize?: number;
  /** Maximum total records emitted across all pages/offices (default: 750). */
  limit?: number;
  /** Polite delay in ms between small request batches (default: 200; set 0 in unit tests). */
  requestDelayMs?: number;
  /**
   * Optional soft wall-clock deadline in ms. When exceeded between batches, the
   * adapter returns all mugshot records collected so far instead of timing out.
   */
  maxDurationMs?: number;
}

const FBI_HEADERS: Record<string, string> = {
  Accept: 'application/json',
  'User-Agent': 'CrimeMapsCivicSafety/1.0',
};

function sleep(ms: number): Promise<void> {
  if (ms <= 0) return Promise.resolve();
  return new Promise((resolve) => setTimeout(resolve, ms));
}

function isMissingOrUnidentifiedPoster(item: JsonRecord): boolean {
  const posterClass = (readString(item, 'poster_classification') ?? '').toLowerCase();
  if (posterClass === 'missing') return true;
  const subjects = asArray(item['subjects'])
    .filter((s): s is string => typeof s === 'string')
    .map((s) => s.toLowerCase());
  if (subjects.length === 0) return false;
  return subjects.every(
    (s) =>
      s.includes('missing persons') ||
      s.includes('kidnappings and missing') ||
      s.includes('unidentified persons'),
  );
}

function extractFbiPhotoUrl(item: JsonRecord): string | null {
  for (const rawImg of asArray(item['images'])) {
    const img = asRecord(rawImg);
    if (img === null) continue;
    const candidate =
      readString(img, 'large') ?? readString(img, 'thumb') ?? readString(img, 'original');
    if (candidate !== null && candidate.startsWith('https://')) {
      return candidate;
    }
  }
  return null;
}

function stripHtmlFull(raw: string | null): string {
  if (raw === null) return '';
  return raw.replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim();
}

function cleanHtmlText(raw: string | null): string | undefined {
  const cleaned = stripHtmlFull(raw);
  return cleaned.length > 0 ? cleaned.slice(0, 280) : undefined;
}

function resolveFbiAnchor(item: JsonRecord): MetroAnchor | null {
  const narrativeText = [
    readString(item, 'title') ?? '',
    readString(item, 'description') ?? '',
    readString(item, 'place_of_birth') ?? '',
    asArray(item['locations']).filter((s): s is string => typeof s === 'string').join(' '),
    stripHtmlFull(readString(item, 'caution')),
    stripHtmlFull(readString(item, 'details')),
    stripHtmlFull(readString(item, 'remarks')),
    asArray(item['possible_states']).filter((s): s is string => typeof s === 'string').join(' '),
  ].join(' ');

  const officeKeys = asArray(item['field_offices'])
    .filter((o): o is string => typeof o === 'string')
    .map((o) => o.toLowerCase().replace(/[^a-z]/g, ''))
    .filter((o) => o.length > 0);

  // 1. If a field office spans multiple metros or states (e.g. Omaha -> Des Moines IA,
  //    Kansas City -> Wichita KS, Tampa -> Orlando FL, Atlanta -> Savannah GA,
  //    Cincinnati/Cleveland -> Columbus OH, San Antonio -> Austin TX), prefer a
  //    specific metro match within the office's state(s) FIRST.
  const relatedStates: string[] = [];
  let primaryOfficeAnchor: MetroAnchor | null = null;
  for (const key of officeKeys) {
    const anchor = FBI_FIELD_OFFICE_ANCHORS[key];
    if (anchor !== undefined && primaryOfficeAnchor === null) {
      primaryOfficeAnchor = anchor;
    }
    const states = FBI_FIELD_OFFICE_RELATED_STATES[key];
    if (states !== undefined) {
      for (const st of states) {
        if (!relatedStates.includes(st)) relatedStates.push(st);
      }
    } else if (anchor !== undefined && !relatedStates.includes(anchor.stateCode)) {
      relatedStates.push(anchor.stateCode);
    }
  }

  if (relatedStates.length > 0) {
    const stateSpecific = resolveUsMetroAnchorForStates(narrativeText, relatedStates);
    if (stateSpecific !== null) return stateSpecific;
  }

  // 2. Fall back to the authoritative FBI Field Office anchor.
  if (primaryOfficeAnchor !== null) return primaryOfficeAnchor;

  // 3. Final fallback: scan narrative text against all 35 U.S. metro anchors.
  return resolveUsMetroAnchor(narrativeText);
}

function extractFbiCharges(item: JsonRecord): string[] {
  const charges: string[] = [];
  for (const s of asArray(item['subjects'])) {
    if (typeof s === 'string' && s.trim().length > 0 && charges.length < 3) {
      charges.push(s.trim());
    }
  }
  const desc = readString(item, 'description');
  if (desc !== null) {
    const firstLine = desc
      .split(/\r?\n/)
      .map((l) => l.trim())
      .find((l) => l.length > 0);
    if (firstLine !== undefined && !charges.includes(firstLine)) {
      charges.push(firstLine.slice(0, 120));
    }
  }
  return charges.length > 0 ? charges : ['FBI Public Wanted Notice (Alleged)'];
}

function isTop10FbiOffice(slug: string): slug is Top10FbiFieldOffice {
  return Object.prototype.hasOwnProperty.call(TOP_10_FBI_OFFICE_CITY_ANCHORS, slug);
}

function resolveAnchorForEntry(item: JsonRecord, queriedOffice?: string): MetroAnchor | null {
  if (queriedOffice !== undefined && isTop10FbiOffice(queriedOffice)) {
    return TOP_10_FBI_OFFICE_CITY_ANCHORS[queriedOffice];
  }
  return resolveFbiAnchor(item);
}

export class FbiWantedAdapter {
  readonly provider: CrimeFeedProvider = 'fbi_wanted';
  private static readonly BASE_URL = 'https://api.fbi.gov/wanted/v1/list';

  constructor(
    private readonly config: FbiWantedConfig,
    private readonly fetcher: HttpFetcher = defaultFetcher,
    private readonly clock: () => Date = () => new Date(),
  ) {}

  get id(): string {
    return this.config.id;
  }

  private async fetchPageUrl(url: string): Promise<{ items: JsonRecord[]; rateLimited: boolean }> {
    try {
      const res = await this.fetcher(url, { headers: FBI_HEADERS });
      if (res.status === 429) {
        return { items: [], rateLimited: true };
      }
      if (!res.ok) {
        return { items: [], rateLimited: false };
      }
      const payload = asRecord(await res.json());
      if (payload === null) return { items: [], rateLimited: false };
      const items = asArray(payload['items'])
        .map(asRecord)
        .filter((r): r is JsonRecord => r !== null);
      return { items, rateLimited: false };
    } catch {
      return { items: [], rateLimited: false };
    }
  }

  async fetchRecords(_since: Date): Promise<RawCrimeRecord[]> {
    const pages = Math.max(0, Math.min(this.config.pages ?? 18, 24));
    const officePageSize = Math.max(1, Math.min(this.config.officePageSize ?? 20, 50));
    const limit = this.config.limit ?? 750;
    const delayMs = this.config.requestDelayMs ?? 200;
    const maxDurationMs = this.config.maxDurationMs ?? 0;

    interface FbiRequestTarget {
      url: string;
      queriedOffice?: string;
    }

    const targets: FbiRequestTarget[] = [];
    const seenUrls = new Set<string>();
    const addTarget = (url: string, queriedOffice?: string): void => {
      if (seenUrls.has(url)) return;
      seenUrls.add(url);
      targets.push({ url, queriedOffice });
    };

    const addOffices = (offices: readonly string[]): void => {
      for (const office of offices) {
        const cleanOffice = office.toLowerCase().replace(/[^a-z]/g, '');
        if (cleanOffice.length > 0) {
          addTarget(
            `${FbiWantedAdapter.BASE_URL}?field_offices=${cleanOffice}&pageSize=${officePageSize}`,
            cleanOffice,
          );
        }
      }
    };

    if (this.config.priorityFieldOffices !== undefined) {
      addOffices(this.config.priorityFieldOffices);
      for (let page = 1; page <= pages; page += 1) {
        addTarget(`${FbiWantedAdapter.BASE_URL}?pageSize=50&page=${page}`);
      }
    } else if (this.config.includeTop10FieldOffices !== false) {
      const initialPages = Math.min(pages, 2);
      for (let page = 1; page <= initialPages; page += 1) {
        addTarget(`${FbiWantedAdapter.BASE_URL}?pageSize=50&page=${page}`);
      }
      addOffices(TOP_10_HIPHOP_FBI_FIELD_OFFICES);
      for (let page = initialPages + 1; page <= pages; page += 1) {
        addTarget(`${FbiWantedAdapter.BASE_URL}?pageSize=50&page=${page}`);
      }
    } else {
      for (let page = 1; page <= pages; page += 1) {
        addTarget(`${FbiWantedAdapter.BASE_URL}?pageSize=50&page=${page}`);
      }
    }

    const byUid = new Map<string, { item: JsonRecord; queriedOffice?: string }>();
    // Small polite batches prevent triggering api.fbi.gov's ~20 req/min HTTP 429 limit.
    const BATCH_SIZE = 2;
    const startedAt = Date.now();
    for (let i = 0; i < targets.length; i += BATCH_SIZE) {
      if (i > 0 && maxDurationMs > 0 && Date.now() - startedAt >= maxDurationMs) {
        break;
      }
      if (i > 0) await sleep(delayMs);
      const batch = targets.slice(i, i + BATCH_SIZE);
      const results = await Promise.all(
        batch.map(async (target) => ({
          target,
          ...(await this.fetchPageUrl(target.url)),
        })),
      );
      let hitRateLimit = false;
      for (const { target, items, rateLimited } of results) {
        if (rateLimited) hitRateLimit = true;
        for (const item of items) {
          const uid = readString(item, 'uid');
          if (uid === null) continue;
          const existing = byUid.get(uid);
          if (existing === undefined) {
            byUid.set(uid, { item, queriedOffice: target.queriedOffice });
          } else if (existing.queriedOffice === undefined && target.queriedOffice !== undefined) {
            existing.queriedOffice = target.queriedOffice;
          }
        }
      }
      if (hitRateLimit) break;
    }

    const now = this.clock();
    // Historical / wanted notice occurrence >24h ago so onHighSeverityIncident never spams push alerts.
    const occurredAt = new Date(now.getTime() - 48 * 60 * 60 * 1000);
    const records: RawCrimeRecord[] = [];

    for (const [uid, entry] of byUid.entries()) {
      if (records.length >= limit) break;
      const { item, queriedOffice } = entry;
      if (isMissingOrUnidentifiedPoster(item)) continue;

      const photoUrl = extractFbiPhotoUrl(item);
      if (photoUrl === null) continue;

      const anchor = resolveAnchorForEntry(item, queriedOffice);
      if (anchor === null) continue;

      const titleRaw = readString(item, 'title');
      if (titleRaw === null) continue;

      const charges = extractFbiCharges(item);
      const { dLat, dLng } = deterministicCoordOffset(`fbi_${anchor.citySlug}_${uid}`);
      const caution = cleanHtmlText(readString(item, 'caution'));
      const warning = readString(item, 'warning_message');
      const description =
        caution ?? warning ?? `${charges.join(' • ')} — ${anchor.cityName}, ${anchor.stateCode}`;
      const sourceAgency = `FBI ${anchor.cityName} Field Office`;

      records.push({
        provider: 'fbi_wanted',
        externalId: `fbi_${uid.replace(/[^a-zA-Z0-9_-]/g, '_')}`,
        title: `FBI Wanted: ${charges[0].slice(0, 72)}`,
        description,
        address: `${sourceAgency} Area • ${anchor.cityName}, ${anchor.stateCode}`,
        placeName: `${anchor.cityName} Metro • FBI Wanted Public Notice`,
        placeType: 'public_warrant',
        latitude: anchor.latitude + dLat,
        longitude: anchor.longitude + dLng,
        cityName: anchor.cityName,
        citySlug: anchor.citySlug,
        stateCode: anchor.stateCode,
        occurredAt,
        sourceAgency,
        booking: {
          name: titleRaw,
          bookingPhotoUrl: photoUrl,
          charges,
          bookingDate: now,
          sourceAgency,
        },
      });
    }

    return records;
  }
}
