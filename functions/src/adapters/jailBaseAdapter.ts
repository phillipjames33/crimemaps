/**
 * JailBase REST API adapter (`JailBaseAdapter`).
 *
 * Connects to the JailBase RESTful API (via RapidAPI `jailbase-jailbase.p.rapidapi.com`
 * or a configured custom JailBase gateway) to ingest U.S. county jail arrest
 * records, booking details, charges, and mugshots across Oklahoma County
 * (`ok-ocso`), Tulsa County (`ok-tcso`), and county jails in mugshot-permitting states.
 *
 * Credentials are NEVER hardcoded: `JAILBASE_API_KEY` is injected at runtime
 * from Firebase Secret Manager (`defineSecret`). Every ingested record enforces
 * the mandatory Presumed Innocent disclaimer, 45-day automatic TTL, and 100%
 * free record removal preservation.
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
import { CrimeFeedAdapter } from './crimeFeedAdapter';
import { deterministicCoordOffset } from './usMetroAnchors';

export interface JailBaseCountySource {
  /** JailBase county source ID, e.g. `ok-ocso`, `az-mcso`, `fl-mdcr`. */
  sourceId: string;
  citySlug: string;
  cityName: string;
  stateCode: string;
  countyName: string;
  latitude: number;
  longitude: number;
}

export interface JailBaseFeedConfig {
  id: string;
  /** RapidAPI host (defaults to `jailbase-jailbase.p.rapidapi.com`). */
  rapidApiHost?: string;
  /** Optional base URL override (defaults to `https://jailbase-jailbase.p.rapidapi.com`). */
  baseUrl?: string;
  /** Optional explicit list of county sources; defaults to nationwide mugshot-permitting counties. */
  sources?: readonly JailBaseCountySource[];
  /** Max pages per county source (defaults to 1 = up to 10-20 recent bookings/county). */
  maxPagesPerSource?: number;
  /** Max total records per ingestion run (defaults to 200). */
  limit?: number;
}

export const JAILBASE_DEFAULT_RAPIDAPI_HOST = 'jailbase-jailbase.p.rapidapi.com';
export const JAILBASE_DEFAULT_BASE_URL = `https://${JAILBASE_DEFAULT_RAPIDAPI_HOST}`;

/**
 * Curated county jail sources across Oklahoma and U.S. states that publicly
 * release county booking records & mugshots via JailBase.
 */
export const DEFAULT_JAILBASE_COUNTY_SOURCES: readonly JailBaseCountySource[] = [
  // Oklahoma (top priority — Oklahoma City & Tulsa testers)
  {
    sourceId: 'ok-ocso',
    citySlug: 'oklahoma_city',
    cityName: 'Oklahoma City',
    stateCode: 'OK',
    countyName: 'Oklahoma County',
    latitude: 35.4676,
    longitude: -97.5164,
  },
  {
    sourceId: 'ok-tcso',
    citySlug: 'tulsa',
    cityName: 'Tulsa',
    stateCode: 'OK',
    countyName: 'Tulsa County',
    latitude: 36.1540,
    longitude: -95.9928,
  },
  // Arizona
  {
    sourceId: 'az-mcso',
    citySlug: 'phoenix',
    cityName: 'Phoenix',
    stateCode: 'AZ',
    countyName: 'Maricopa County',
    latitude: 33.4484,
    longitude: -112.0740,
  },
  // Georgia
  {
    sourceId: 'ga-fcso',
    citySlug: 'atlanta',
    cityName: 'Atlanta',
    stateCode: 'GA',
    countyName: 'Fulton County',
    latitude: 33.7756,
    longitude: -84.3963,
  },
  {
    sourceId: 'ga-gcso',
    citySlug: 'atlanta',
    cityName: 'Atlanta',
    stateCode: 'GA',
    countyName: 'Gwinnett County',
    latitude: 33.9519,
    longitude: -84.0005,
  },
  // Florida
  {
    sourceId: 'fl-bcso',
    citySlug: 'miami',
    cityName: 'Miami',
    stateCode: 'FL',
    countyName: 'Broward County',
    latitude: 26.1224,
    longitude: -80.1373,
  },
  {
    sourceId: 'fl-hcso',
    citySlug: 'tampa',
    cityName: 'Tampa',
    stateCode: 'FL',
    countyName: 'Hillsborough County',
    latitude: 27.9506,
    longitude: -82.4572,
  },
  {
    sourceId: 'fl-ocso',
    citySlug: 'orlando',
    cityName: 'Orlando',
    stateCode: 'FL',
    countyName: 'Orange County',
    latitude: 28.5383,
    longitude: -81.3792,
  },
  {
    sourceId: 'fl-jso',
    citySlug: 'jacksonville',
    cityName: 'Jacksonville',
    stateCode: 'FL',
    countyName: 'Duval County',
    latitude: 30.3322,
    longitude: -81.6557,
  },
  // Texas
  {
    sourceId: 'tx-dcso',
    citySlug: 'dallas',
    cityName: 'Dallas',
    stateCode: 'TX',
    countyName: 'Dallas County',
    latitude: 32.7767,
    longitude: -96.7970,
  },
  {
    sourceId: 'tx-hcso',
    citySlug: 'houston',
    cityName: 'Houston',
    stateCode: 'TX',
    countyName: 'Harris County',
    latitude: 29.7604,
    longitude: -95.3698,
  },
  {
    sourceId: 'tx-tcso',
    citySlug: 'austin',
    cityName: 'Austin',
    stateCode: 'TX',
    countyName: 'Travis County',
    latitude: 30.2672,
    longitude: -97.7431,
  },
  // Tennessee
  {
    sourceId: 'tn-scso',
    citySlug: 'memphis',
    cityName: 'Memphis',
    stateCode: 'TN',
    countyName: 'Shelby County',
    latitude: 35.1495,
    longitude: -90.0490,
  },
  {
    sourceId: 'tn-dcso',
    citySlug: 'nashville',
    cityName: 'Nashville',
    stateCode: 'TN',
    countyName: 'Davidson County',
    latitude: 36.1627,
    longitude: -86.7816,
  },
  // North Carolina
  {
    sourceId: 'nc-mcso',
    citySlug: 'charlotte',
    cityName: 'Charlotte',
    stateCode: 'NC',
    countyName: 'Mecklenburg County',
    latitude: 35.2271,
    longitude: -80.8431,
  },
  // Ohio
  {
    sourceId: 'oh-fcso',
    citySlug: 'columbus',
    cityName: 'Columbus',
    stateCode: 'OH',
    countyName: 'Franklin County',
    latitude: 39.9612,
    longitude: -82.9988,
  },
  // Indiana
  {
    sourceId: 'in-mcso',
    citySlug: 'indianapolis',
    cityName: 'Indianapolis',
    stateCode: 'IN',
    countyName: 'Marion County',
    latitude: 39.7684,
    longitude: -86.1581,
  },
  // Arkansas
  {
    sourceId: 'ar-pcso',
    citySlug: 'little_rock',
    cityName: 'Little Rock',
    stateCode: 'AR',
    countyName: 'Pulaski County',
    latitude: 34.7465,
    longitude: -92.2896,
  },
  // Alabama
  {
    sourceId: 'al-jcso',
    citySlug: 'birmingham',
    cityName: 'Birmingham',
    stateCode: 'AL',
    countyName: 'Jefferson County',
    latitude: 33.5186,
    longitude: -86.8104,
  },
  // Kentucky
  {
    sourceId: 'ky-lmc',
    citySlug: 'louisville',
    cityName: 'Louisville',
    stateCode: 'KY',
    countyName: 'Jefferson County',
    latitude: 38.2527,
    longitude: -85.7585,
  },
  // Iowa
  {
    sourceId: 'ia-pcso',
    citySlug: 'des_moines',
    cityName: 'Des Moines',
    stateCode: 'IA',
    countyName: 'Polk County',
    latitude: 41.5868,
    longitude: -93.6250,
  },
  // Kansas
  {
    sourceId: 'ks-scso',
    citySlug: 'wichita',
    cityName: 'Wichita',
    stateCode: 'KS',
    countyName: 'Sedgwick County',
    latitude: 37.6872,
    longitude: -97.3301,
  },
  // Nevada
  {
    sourceId: 'nv-ccdc',
    citySlug: 'las_vegas',
    cityName: 'Las Vegas',
    stateCode: 'NV',
    countyName: 'Clark County',
    latitude: 36.1699,
    longitude: -115.1398,
  },
  // South Carolina
  {
    sourceId: 'sc-rcso',
    citySlug: 'columbia',
    cityName: 'Columbia',
    stateCode: 'SC',
    countyName: 'Richland County',
    latitude: 34.0007,
    longitude: -81.0348,
  },
];

function parseJailBaseDate(raw: string | null, fallback: Date): Date {
  if (raw === null || raw.trim().length === 0) return fallback;
  const parsed = new Date(raw.trim());
  return Number.isNaN(parsed.getTime()) ? fallback : parsed;
}

function normalizePhotoUrl(raw: string | null): string | null {
  if (raw === null) return null;
  const trimmed = raw.trim();
  if (trimmed.length === 0) return null;
  if (trimmed.startsWith('https://')) return trimmed;
  if (trimmed.startsWith('http://')) return `https://${trimmed.slice('http://'.length)}`;
  if (trimmed.startsWith('//')) return `https:${trimmed}`;
  return null;
}

function extractCharges(row: JsonRecord): string[] {
  const out: string[] = [];
  for (const item of asArray(row['charges'])) {
    if (typeof item === 'string' && item.trim().length > 0) {
      out.push(item.trim());
    } else {
      const obj = asRecord(item);
      const desc =
        obj !== null
          ? readString(obj, 'description') ??
            readString(obj, 'charge') ??
            readString(obj, 'title')
          : null;
      if (desc !== null && desc.trim().length > 0) {
        out.push(desc.trim());
      }
    }
    if (out.length >= 6) break;
  }
  return out.length > 0 ? out : ['Public County Jail Booking (Alleged)'];
}

/**
 * Fetches recent county jail bookings & mugshots from the JailBase REST API.
 */
export class JailBaseAdapter implements CrimeFeedAdapter {
  readonly provider: CrimeFeedProvider = 'jailbase';

  constructor(
    private readonly config: JailBaseFeedConfig,
    private readonly apiKey: string,
    private readonly fetcher: HttpFetcher = defaultFetcher,
    private readonly clock: () => Date = () => new Date(),
  ) {
    if (apiKey.trim().length === 0) {
      throw new Error('JailBase adapter requires JAILBASE_API_KEY from Secret Manager.');
    }
  }

  get id(): string {
    return this.config.id;
  }

  buildRecentUrl(sourceId: string, page: number): string {
    const base = (this.config.baseUrl ?? JAILBASE_DEFAULT_BASE_URL).replace(/\/+$/, '');
    const params = new URLSearchParams({
      source_id: sourceId,
      page: String(page),
    });
    return `${base}/recent/?${params.toString()}`;
  }

  buildHeaders(): Record<string, string> {
    const host = this.config.rapidApiHost ?? JAILBASE_DEFAULT_RAPIDAPI_HOST;
    return {
      Accept: 'application/json',
      'User-Agent': 'CrimeMapsCivicSafety/1.0',
      'X-RapidAPI-Key': this.apiKey,
      'X-RapidAPI-Host': host,
    };
  }

  async fetchRecords(_since: Date): Promise<RawCrimeRecord[]> {
    const sources = this.config.sources ?? DEFAULT_JAILBASE_COUNTY_SOURCES;
    const maxPages = Math.max(1, this.config.maxPagesPerSource ?? 1);
    const maxTotal = this.config.limit ?? 200;
    const now = this.clock();
    const headers = this.buildHeaders();
    const results: RawCrimeRecord[] = [];

    const BATCH_SIZE = 4;
    for (let i = 0; i < sources.length && results.length < maxTotal; i += BATCH_SIZE) {
      const slice = sources.slice(i, i + BATCH_SIZE);
      const batch = await Promise.allSettled(
        slice.map((county) => this.fetchCountyRecords(county, maxPages, headers, now)),
      );
      for (const settled of batch) {
        if (settled.status !== 'fulfilled') continue;
        for (const rec of settled.value) {
          if (results.length >= maxTotal) break;
          results.push(rec);
        }
      }
    }

    return results;
  }

  private async fetchCountyRecords(
    county: JailBaseCountySource,
    maxPages: number,
    headers: Record<string, string>,
    now: Date,
  ): Promise<RawCrimeRecord[]> {
    const out: RawCrimeRecord[] = [];

    for (let page = 1; page <= maxPages; page++) {
      const payload = asRecord(
        await fetchJson(this.fetcher, this.buildRecentUrl(county.sourceId, page), headers),
      );
      if (payload === null) break;

      const records = asArray(payload['records'])
        .map(asRecord)
        .filter((r): r is JsonRecord => r !== null);
      if (records.length === 0) break;

      for (const row of records) {
        const recordId =
          readString(row, 'id') ??
          readString(row, 'booking_id') ??
          readString(row, 'record_id');
        const name = readString(row, 'name');
        if (recordId === null || name === null) continue;

        const charges = extractCharges(row);
        const mugshotUrl = normalizePhotoUrl(
          readString(row, 'mugshot') ??
            readString(row, 'mugshot_url') ??
            readString(row, 'image_url'),
        );
        const bookDate = parseJailBaseDate(
          readString(row, 'book_date') ?? readString(row, 'book_date_formatted'),
          now,
        );

        // Keep bulk county bookings >24h old on occurredAt so onHighSeverityIncident
        // never spams push notifications while preserving real bookingDate for 45-day TTL.
        const occurredAt = new Date(
          Math.min(bookDate.getTime(), now.getTime() - 26 * 60 * 60 * 1000),
        );

        const safeId = `${county.sourceId}_${recordId}`.replace(/[^a-zA-Z0-9_-]/g, '_');
        const { dLat, dLng } = deterministicCoordOffset(`jb_${safeId}`);
        const sourceAgency = `${county.countyName} Detention (via JailBase API)`;

        out.push({
          provider: 'jailbase',
          externalId: safeId,
          title: `County Booking: ${charges[0].slice(0, 72)}`,
          description: charges.join(' • '),
          address: `${county.countyName}, ${county.cityName}, ${county.stateCode}`,
          placeName: `${county.countyName} Jail Booking`,
          placeType: 'county_booking',
          latitude: county.latitude + dLat,
          longitude: county.longitude + dLng,
          cityName: county.cityName,
          citySlug: county.citySlug,
          stateCode: county.stateCode,
          occurredAt,
          sourceAgency,
          booking: {
            name,
            bookingPhotoUrl: mugshotUrl,
            charges,
            bookingDate: bookDate,
            sourceAgency,
          },
        });
      }

      const nextPage = payload['next_page'];
      if (nextPage === null || nextPage === undefined || nextPage === 0 || nextPage === false) {
        break;
      }
    }

    return out;
  }
}
