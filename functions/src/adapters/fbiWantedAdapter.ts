/**
 * Official FBI Wanted Public API adapter (`https://api.fbi.gov/wanted/v1/list`).
 *
 * Returns official U.S. wanted / fugitive public records with FBI-hosted
 * mugshot / poster photographs mapped across all U.S. FBI Field Offices.
 */
import { CrimeFeedProvider, RawCrimeRecord } from '../types';
import {
  asArray,
  asRecord,
  defaultFetcher,
  fetchJson,
  HttpFetcher,
  JsonRecord,
  readString,
} from '../utils/json';
import {
  deterministicCoordOffset,
  FBI_FIELD_OFFICE_ANCHORS,
  MetroAnchor,
  resolveUsMetroAnchor,
} from './usMetroAnchors';

export interface FbiWantedConfig {
  id: string;
  /** Number of general 50-item pages to fetch (default: 3 => 150 records). */
  pages?: number;
  /** Priority FBI Field Office slugs to query directly for guaranteed metro coverage. */
  priorityFieldOffices?: readonly string[];
  /** Maximum total records emitted across all pages/offices (default: 220). */
  limit?: number;
}

const DEFAULT_FBI_FIELD_OFFICES: readonly string[] = [
  'oklahomacity',
  'atlanta',
  'miami',
  'tampa',
  'phoenix',
  'charlotte',
  'nashville',
  'lasvegas',
  'kansascity',
  'neworleans',
  'indianapolis',
  'louisville',
  'birmingham',
  'littlerock',
  'dallas',
  'houston',
  'chicago',
  'detroit',
  'memphis',
  'seattle',
  'milwaukee',
];

const FBI_HEADERS: Record<string, string> = {
  Accept: 'application/json',
  'User-Agent': 'CrimeMapsCivicSafety/1.0',
};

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

function resolveFbiAnchor(item: JsonRecord): MetroAnchor | null {
  for (const rawOffice of asArray(item['field_offices'])) {
    if (typeof rawOffice !== 'string') continue;
    const key = rawOffice.toLowerCase().replace(/[^a-z]/g, '');
    const anchor = FBI_FIELD_OFFICE_ANCHORS[key];
    if (anchor !== undefined) return anchor;
  }

  const fallbackText = [
    readString(item, 'title') ?? '',
    readString(item, 'description') ?? '',
    asArray(item['possible_states']).filter((s): s is string => typeof s === 'string').join(' '),
  ].join(' ');
  return resolveUsMetroAnchor(fallbackText);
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

function cleanHtmlText(raw: string | null): string | undefined {
  if (raw === null) return undefined;
  const cleaned = raw.replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim();
  return cleaned.length > 0 ? cleaned.slice(0, 280) : undefined;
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

  private async fetchPageUrl(url: string): Promise<JsonRecord[]> {
    try {
      const payload = asRecord(await fetchJson(this.fetcher, url, FBI_HEADERS));
      if (payload === null) return [];
      return asArray(payload['items'])
        .map(asRecord)
        .filter((r): r is JsonRecord => r !== null);
    } catch {
      return [];
    }
  }

  async fetchRecords(_since: Date): Promise<RawCrimeRecord[]> {
    const pages = Math.max(1, Math.min(this.config.pages ?? 3, 6));
    const offices = this.config.priorityFieldOffices ?? DEFAULT_FBI_FIELD_OFFICES;
    const limit = this.config.limit ?? 220;

    const urls: string[] = [];
    for (let page = 1; page <= pages; page += 1) {
      urls.push(`${FbiWantedAdapter.BASE_URL}?pageSize=50&page=${page}`);
    }
    for (const office of offices) {
      const cleanOffice = office.toLowerCase().replace(/[^a-z]/g, '');
      if (cleanOffice.length > 0) {
        urls.push(`${FbiWantedAdapter.BASE_URL}?field_offices=${cleanOffice}&pageSize=15`);
      }
    }

    const byUid = new Map<string, JsonRecord>();
    const BATCH_SIZE = 6;
    for (let i = 0; i < urls.length; i += BATCH_SIZE) {
      const batch = urls.slice(i, i + BATCH_SIZE);
      const results = await Promise.all(batch.map((u) => this.fetchPageUrl(u)));
      for (const items of results) {
        for (const item of items) {
          const uid = readString(item, 'uid');
          if (uid !== null && !byUid.has(uid)) {
            byUid.set(uid, item);
          }
        }
      }
    }

    const now = this.clock();
    // Historical / wanted notice occurrence >24h ago so onHighSeverityIncident never spams push alerts.
    const occurredAt = new Date(now.getTime() - 48 * 60 * 60 * 1000);
    const records: RawCrimeRecord[] = [];

    for (const [uid, item] of byUid.entries()) {
      if (records.length >= limit) break;
      if (isMissingOrUnidentifiedPoster(item)) continue;

      const photoUrl = extractFbiPhotoUrl(item);
      if (photoUrl === null) continue;

      const anchor = resolveFbiAnchor(item);
      if (anchor === null) continue;

      const titleRaw = readString(item, 'title');
      if (titleRaw === null) continue;

      const charges = extractFbiCharges(item);
      const { dLat, dLng } = deterministicCoordOffset(`fbi_${uid}`);
      const caution = cleanHtmlText(readString(item, 'caution'));
      const warning = readString(item, 'warning_message');
      const description =
        caution ?? warning ?? `${charges.join(' • ')} — ${anchor.cityName}, ${anchor.stateCode}`;

      records.push({
        provider: 'fbi_wanted',
        externalId: `fbi_${uid.replace(/[^a-zA-Z0-9_-]/g, '_')}`,
        title: `FBI Wanted: ${charges[0].slice(0, 72)}`,
        description,
        address: `FBI ${anchor.cityName} Field Office Area • ${anchor.cityName}, ${anchor.stateCode}`,
        placeName: `${anchor.cityName} Metro • FBI Wanted Public Notice`,
        placeType: 'public_warrant',
        latitude: anchor.latitude + dLat,
        longitude: anchor.longitude + dLng,
        cityName: anchor.cityName,
        citySlug: anchor.citySlug,
        stateCode: anchor.stateCode,
        occurredAt,
        sourceAgency: 'FBI Wanted Public API (api.fbi.gov)',
        booking: {
          name: titleRaw,
          bookingPhotoUrl: photoUrl,
          charges,
          bookingDate: now,
          sourceAgency: 'FBI Wanted Public API (api.fbi.gov)',
        },
      });
    }

    return records;
  }
}
