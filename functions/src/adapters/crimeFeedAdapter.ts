/**
 * Pluggable crime feed adapters (Socrata, ArcGIS FeatureServer, SpotCrime)
 * plus a seeded Atlanta / Georgia / multi-state mock adapter.
 *
 * Credentials are NEVER hardcoded: they are injected from Firebase Secret
 * Manager (`defineSecret`) or environment variables at runtime.
 */
import { buildMockCrimeRecords } from '../data/mockSeed';
import { CrimeFeedProvider, RawCrimeRecord } from '../types';
import {
  asArray,
  asRecord,
  defaultFetcher,
  fetchJson,
  HttpFetcher,
  JsonRecord,
  readDate,
  readNumber,
  readString,
} from '../utils/json';
import { FbiWantedAdapter, FbiWantedConfig } from './fbiWantedAdapter';
import { JailBaseAdapter, JailBaseFeedConfig } from './jailBaseAdapter';
import {
  CanadianCountyOkBookingAdapter,
  CanadianCountyOkBookingsConfig,
  LeeCountyBookingsConfig,
  LeeCountyFlBookingAdapter,
  OklahomaAgMostWantedAdapter,
  OklahomaAgMostWantedConfig,
  SocrataBookingAdapter,
  SocrataBookingFeedConfig,
  TennesseeTbiMostWantedAdapter,
  TennesseeTbiMostWantedConfig,
  TexasDpsMostWantedAdapter,
  TexasDpsMostWantedConfig,
  UsMarshalsMostWantedAdapter,
  UsMarshalsMostWantedConfig,
} from './publicBookingAdapters';
import { deterministicCoordOffset, resolveUsMetroAnchor } from './usMetroAnchors';

export {
  CanadianCountyOkBookingAdapter,
  CanadianCountyOkBookingsConfig,
  FbiWantedAdapter,
  FbiWantedConfig,
  LeeCountyBookingsConfig,
  LeeCountyFlBookingAdapter,
  OklahomaAgMostWantedAdapter,
  OklahomaAgMostWantedConfig,
  SocrataBookingAdapter,
  SocrataBookingFeedConfig,
  TennesseeTbiMostWantedAdapter,
  TennesseeTbiMostWantedConfig,
  TexasDpsMostWantedAdapter,
  TexasDpsMostWantedConfig,
  UsMarshalsMostWantedAdapter,
  UsMarshalsMostWantedConfig,
};

export interface CrimeFeedAdapter {
  /** Stable identifier for logging / deterministic ID namespacing. */
  readonly id: string;
  readonly provider: CrimeFeedProvider;
  fetchRecords(since: Date): Promise<RawCrimeRecord[]>;
}

/** Maps provider-specific field names onto the normalized record. */
export interface FeedFieldMap {
  id: string;
  title: string;
  occurredAt: string;
  latitude?: string;
  longitude?: string;
  address?: string;
  description?: string;
}

interface BaseFeedConfig {
  id: string;
  cityName: string;
  stateCode: string;
  sourceAgency: string;
  fieldMap: FeedFieldMap;
  limit?: number;
}

const DEFAULT_LIMIT = 1000;

function mapRecord(
  provider: CrimeFeedProvider,
  config: BaseFeedConfig,
  row: JsonRecord,
  coords?: { latitude: number | null; longitude: number | null },
): RawCrimeRecord | null {
  const f = config.fieldMap;
  const externalId = readString(row, f.id)?.trim() ?? null;
  const title = readString(row, f.title)?.trim() ?? null;
  const occurredAt = readDate(row, f.occurredAt);
  if (externalId === null || externalId.length === 0 || title === null || title.length === 0 || occurredAt === null) {
    return null;
  }
  const rawDesc = f.description !== undefined ? readString(row, f.description)?.trim() : undefined;
  const rawAddr = f.address !== undefined ? readString(row, f.address)?.trim() : undefined;
  return {
    provider,
    externalId,
    title,
    description: rawDesc !== undefined && rawDesc.length > 0 ? rawDesc : undefined,
    address: rawAddr !== undefined && rawAddr.length > 0 ? rawAddr : `${config.cityName}, ${config.stateCode}`,
    latitude: coords?.latitude ?? (f.latitude !== undefined ? readNumber(row, f.latitude) : null),
    longitude: coords?.longitude ?? (f.longitude !== undefined ? readNumber(row, f.longitude) : null),
    cityName: config.cityName,
    stateCode: config.stateCode,
    occurredAt,
    sourceAgency: config.sourceAgency,
    booking: null,
  };
}

// ───────────────────────────── Socrata (SODA) ─────────────────────────────

export interface SocrataFeedConfig extends BaseFeedConfig {
  domain: string;
  datasetId: string;
  /** Optional extra SoQL predicate joined with AND (e.g. "location IS NOT NULL"). */
  whereExtra?: string;
}

export class SocrataCrimeFeedAdapter implements CrimeFeedAdapter {
  readonly provider: CrimeFeedProvider = 'socrata';

  constructor(
    private readonly config: SocrataFeedConfig,
    private readonly appToken: string | undefined,
    private readonly fetcher: HttpFetcher = defaultFetcher,
  ) {}

  get id(): string {
    return this.config.id;
  }

  buildUrl(since: Date): string {
    const dateField = this.config.fieldMap.occurredAt;
    const sinceIso = since.toISOString().replace('Z', '');
    const whereClause =
      this.config.whereExtra !== undefined && this.config.whereExtra.trim().length > 0
        ? `${dateField} > '${sinceIso}' AND (${this.config.whereExtra.trim()})`
        : `${dateField} > '${sinceIso}'`;
    const params = new URLSearchParams({
      $where: whereClause,
      $order: `${dateField} DESC`,
      $limit: String(this.config.limit ?? DEFAULT_LIMIT),
    });
    return `https://${this.config.domain}/resource/${this.config.datasetId}.json?${params.toString()}`;
  }

  async fetchRecords(since: Date): Promise<RawCrimeRecord[]> {
    const headers: Record<string, string> = { Accept: 'application/json' };
    if (this.appToken !== undefined && this.appToken.length > 0) headers['X-App-Token'] = this.appToken;
    const payload = await fetchJson(this.fetcher, this.buildUrl(since), headers);
    return asArray(payload)
      .map(asRecord)
      .filter((r): r is JsonRecord => r !== null)
      .map((row) => mapRecord('socrata', this.config, row))
      .filter((r): r is RawCrimeRecord => r !== null);
  }
}

// ───────────────────────── ArcGIS FeatureServer ─────────────────────────

export interface ArcGisFeedConfig extends BaseFeedConfig {
  /** Full layer URL, e.g. https://services.arcgis.com/.../FeatureServer/0 */
  layerUrl: string;
  /** Set true only for private/token-gated ArcGIS layers; public open-data layers reject unused tokens (code 498). */
  requiresToken?: boolean;
  /** Set 'string' when the layer's date column is esriFieldTypeString (e.g. "YYYY-MM-DD HH:mm:ss"). */
  dateFieldType?: 'timestamp' | 'string';
}

export class ArcGisCrimeFeedAdapter implements CrimeFeedAdapter {
  readonly provider: CrimeFeedProvider = 'arcgis';

  constructor(
    private readonly config: ArcGisFeedConfig,
    private readonly token: string | undefined,
    private readonly fetcher: HttpFetcher = defaultFetcher,
  ) {}

  get id(): string {
    return this.config.id;
  }

  buildUrl(since: Date): string {
    const ts = since.toISOString().substring(0, 19).replace('T', ' ');
    const whereExpr =
      this.config.dateFieldType === 'string'
        ? `${this.config.fieldMap.occurredAt} >= '${ts}'`
        : `${this.config.fieldMap.occurredAt} >= TIMESTAMP '${ts}'`;
    const params = new URLSearchParams({
      where: whereExpr,
      orderByFields: `${this.config.fieldMap.occurredAt} DESC`,
      outFields: '*',
      outSR: '4326',
      f: 'json',
      resultRecordCount: String(this.config.limit ?? DEFAULT_LIMIT),
    });
    if (this.config.requiresToken === true && this.token !== undefined && this.token.length > 0) {
      params.set('token', this.token);
    }
    return `${this.config.layerUrl.replace(/\/+$/, '')}/query?${params.toString()}`;
  }

  async fetchRecords(since: Date): Promise<RawCrimeRecord[]> {
    const payload = asRecord(await fetchJson(this.fetcher, this.buildUrl(since)));
    if (payload === null) return [];
    const records: RawCrimeRecord[] = [];
    for (const feature of asArray(payload['features'])) {
      const feat = asRecord(feature);
      if (feat === null) continue;
      const attributes = asRecord(feat['attributes']);
      if (attributes === null) continue;
      const geometry = asRecord(feat['geometry']);
      const coords =
        geometry !== null
          ? { latitude: readNumber(geometry, 'y'), longitude: readNumber(geometry, 'x') }
          : undefined;
      const mapped = mapRecord('arcgis', this.config, attributes, coords);
      if (mapped !== null) records.push(mapped);
    }
    return records;
  }
}

// ───────────────────────────── SpotCrime ─────────────────────────────

export interface SpotCrimeFeedConfig {
  id: string;
  /** API endpoint (configurable; defaults to the public SpotCrime JSON API). */
  endpoint?: string;
  latitude: number;
  longitude: number;
  radiusMiles: number;
  cityName: string;
  stateCode: string;
}

const SPOTCRIME_DEFAULT_ENDPOINT = 'https://api.spotcrime.com/crimes.json';

/** Parses SpotCrime "MM/DD/YY hh:mm AM" timestamps (interpreted as UTC). */
export function parseSpotCrimeDate(value: string): Date | null {
  const m = /^(\d{1,2})\/(\d{1,2})\/(\d{2,4})\s+(\d{1,2}):(\d{2})\s*(AM|PM)?$/i.exec(value.trim());
  if (m === null) {
    const d = new Date(value);
    return Number.isNaN(d.getTime()) ? null : d;
  }
  const [, mo, da, yr, hh, mi, ap] = m;
  let year = Number(yr);
  if (year < 100) year += 2000;
  let hour = Number(hh) % 12;
  if (ap !== undefined && ap.toUpperCase() === 'PM') hour += 12;
  if (ap === undefined) hour = Number(hh);
  return new Date(Date.UTC(year, Number(mo) - 1, Number(da), hour, Number(mi)));
}

export class SpotCrimeFeedAdapter implements CrimeFeedAdapter {
  readonly provider: CrimeFeedProvider = 'spotcrime';

  constructor(
    private readonly config: SpotCrimeFeedConfig,
    private readonly apiKey: string,
    private readonly fetcher: HttpFetcher = defaultFetcher,
  ) {
    if (apiKey.trim().length === 0) {
      throw new Error('SpotCrime adapter requires SPOTCRIME_API_KEY from Secret Manager.');
    }
  }

  get id(): string {
    return this.config.id;
  }

  buildUrl(): string {
    const params = new URLSearchParams({
      lat: String(this.config.latitude),
      lon: String(this.config.longitude),
      radius: String(this.config.radiusMiles),
      key: this.apiKey,
    });
    return `${this.config.endpoint ?? SPOTCRIME_DEFAULT_ENDPOINT}?${params.toString()}`;
  }

  async fetchRecords(since: Date): Promise<RawCrimeRecord[]> {
    const payload = asRecord(await fetchJson(this.fetcher, this.buildUrl()));
    if (payload === null) return [];
    const out: RawCrimeRecord[] = [];
    for (const item of asArray(payload['crimes'])) {
      const row = asRecord(item);
      if (row === null) continue;
      const externalId = readString(row, 'cdid');
      const type = readString(row, 'type');
      const dateStr = readString(row, 'date');
      const occurredAt = dateStr === null ? null : parseSpotCrimeDate(dateStr);
      if (externalId === null || type === null || occurredAt === null) continue;
      if (occurredAt.getTime() < since.getTime()) continue;
      out.push({
        provider: 'spotcrime',
        externalId,
        title: type,
        description: readString(row, 'description') ?? type,
        address: readString(row, 'address') ?? `${this.config.cityName}, ${this.config.stateCode}`,
        latitude: readNumber(row, 'lat'),
        longitude: readNumber(row, 'lon'),
        cityName: this.config.cityName,
        stateCode: this.config.stateCode,
        occurredAt,
        sourceAgency: 'SpotCrime aggregated public report',
        streetViewUrl: null,
        booking: null,
      });
    }
    return out;
  }
}

// ───────────────────── INTERPOL U.S. Red Notices (Public API) ─────────────────────

export interface InterpolFeedConfig {
  id: string;
  /** Maximum number of U.S. arrest-warrant notices with photos to inspect. */
  limit?: number;
}

function parseWarrantCharges(detail: JsonRecord): string[] {
  const warrants = asArray(detail['arrest_warrants'])
    .map(asRecord)
    .filter((w): w is JsonRecord => w !== null);
  const charges: string[] = [];
  for (const w of warrants) {
    const raw = readString(w, 'charge');
    if (raw === null) continue;
    const parts = raw
      .split(/\r?\n|(?=\d+\)\s+)/)
      .map((s) => s.replace(/^\d+\)\s*/, '').trim())
      .filter((s) => s.length > 0);
    for (const p of parts) {
      if (charges.length < 5) charges.push(p);
    }
  }
  return charges.length > 0 ? charges : ['U.S. Arrest Warrant Notice (Alleged)'];
}

/**
 * Fetches official public U.S. Arrest Warrant Red Notices from the open
 * INTERPOL REST API (`ws-public.interpol.int`) including CORS-enabled public
 * photographs (`Access-Control-Allow-Origin: *`).
 */
export class InterpolRedNoticeAdapter implements CrimeFeedAdapter {
  readonly provider: CrimeFeedProvider = 'interpol';
  private static readonly LIST_URLS: readonly string[] = [
    'https://ws-public.interpol.int/notices/v1/red?arrestWarrantCountryId=US&nationality=US&resultPerPage=160&page=1',
    'https://ws-public.interpol.int/notices/v1/red?arrestWarrantCountryId=US&resultPerPage=160&page=1',
  ];
  private static readonly HEADERS: Record<string, string> = {
    Accept: 'application/json',
    'User-Agent': 'CrimeMapsCivicSafety/1.0',
  };

  constructor(
    private readonly config: InterpolFeedConfig,
    private readonly fetcher: HttpFetcher = defaultFetcher,
    private readonly clock: () => Date = () => new Date(),
  ) {}

  get id(): string {
    return this.config.id;
  }

  async fetchRecords(_since: Date): Promise<RawCrimeRecord[]> {
    const byEntityId = new Map<string, JsonRecord>();
    for (const listUrl of InterpolRedNoticeAdapter.LIST_URLS) {
      try {
        const payload = asRecord(
          await fetchJson(this.fetcher, listUrl, InterpolRedNoticeAdapter.HEADERS),
        );
        if (payload === null) continue;
        const embedded = asRecord(payload['_embedded']);
        const notices = asArray(embedded?.['notices'])
          .map(asRecord)
          .filter((n): n is JsonRecord => n !== null);
        for (const notice of notices) {
          const eid = readString(notice, 'entity_id');
          if (eid !== null && !byEntityId.has(eid)) {
            byEntityId.set(eid, notice);
          }
        }
      } catch {
        // Continue with other list pages if one fails transiently.
      }
    }

    const notices = Array.from(byEntityId.values());
    const maxToInspect = Math.min(this.config.limit ?? 160, notices.length);
    const candidates = notices.slice(0, maxToInspect);
    const now = this.clock();
    // Mark historical warrant occurrence >24h ago so onHighSeverityIncident does not spam push alerts.
    const occurredAt = new Date(now.getTime() - 48 * 60 * 60 * 1000);

    const records: RawCrimeRecord[] = [];
    const BATCH_SIZE = 5;
    for (let i = 0; i < candidates.length; i += BATCH_SIZE) {
      const slice = candidates.slice(i, i + BATCH_SIZE);
      const batchResults = await Promise.all(
        slice.map(async (notice): Promise<RawCrimeRecord | null> => {
          const entityId = readString(notice, 'entity_id');
          const links = asRecord(notice['_links']);
          const thumbHref = readString(asRecord(links?.['thumbnail']) ?? {}, 'href');
          const selfHref = readString(asRecord(links?.['self']) ?? {}, 'href');
          if (entityId === null || thumbHref === null || selfHref === null) return null;

          let detail: JsonRecord = notice;
          try {
            const det = asRecord(
              await fetchJson(this.fetcher, selfHref, InterpolRedNoticeAdapter.HEADERS),
            );
            if (det !== null) detail = det;
          } catch {
            // Fall back to list summary if detail request fails.
          }

          const pob = readString(detail, 'place_of_birth') ?? '';
          const anchor = resolveUsMetroAnchor(pob);
          if (anchor === null) return null;

          const forename = readString(detail, 'forename') ?? '';
          const surname = readString(detail, 'name') ?? '';
          const fullName = `${forename} ${surname}`.trim();
          if (fullName.length === 0) return null;

          const charges = parseWarrantCharges(detail);
          const primaryCharge = charges[0].slice(0, 72);
          const { dLat, dLng } = deterministicCoordOffset(entityId);

          return {
            provider: 'interpol',
            externalId: entityId.replace(/[^a-zA-Z0-9_-]/g, '_'),
            title: `U.S. Warrant Notice: ${primaryCharge}`,
            description: charges.join(' • '),
            address: `Public Warrant Record • ${pob}`,
            placeName: `${anchor.cityName} Metro • Public Warrant Notice`,
            placeType: 'public_warrant',
            latitude: anchor.latitude + dLat,
            longitude: anchor.longitude + dLng,
            cityName: anchor.cityName,
            citySlug: anchor.citySlug,
            stateCode: anchor.stateCode,
            occurredAt,
            sourceAgency: 'INTERPOL / U.S. Arrest Warrant Notice (interpol.int)',
            booking: {
              name: fullName,
              bookingPhotoUrl: thumbHref,
              charges,
              bookingDate: now,
              sourceAgency: 'INTERPOL / U.S. Arrest Warrant Notice (interpol.int)',
            },
          };
        }),
      );
      for (const rec of batchResults) {
        if (rec !== null) records.push(rec);
      }
    }

    return records;
  }
}

// ─────────────── Miami-Dade County Jail Bookings (Official ArcGIS) ───────────────

export interface MiamiDadeBookingsConfig {
  id: string;
  layerUrl?: string;
  limit?: number;
}

const MIAMI_DADE_JAIL_DEFAULT_URL =
  'https://services.arcgis.com/8Pc9XBTAsYuxx9Ny/arcgis/rest/services/miamidade_jail_data/FeatureServer/0';

const MIAMI_ZIP_COORDS: Readonly<Record<string, { lat: number; lng: number }>> = {
  '33125': { lat: 25.7815, lng: -80.2361 },
  '33127': { lat: 25.8142, lng: -80.1981 },
  '33128': { lat: 25.7785, lng: -80.2007 },
  '33130': { lat: 25.7676, lng: -80.2043 },
  '33131': { lat: 25.7652, lng: -80.1897 },
  '33132': { lat: 25.7824, lng: -80.1886 },
  '33136': { lat: 25.7885, lng: -80.2041 },
  '33137': { lat: 25.8140, lng: -80.1892 },
  '33138': { lat: 25.8548, lng: -80.1802 },
  '33139': { lat: 25.7826, lng: -80.1355 },
  '33142': { lat: 25.8105, lng: -80.2368 },
  '33147': { lat: 25.8470, lng: -80.2389 },
  '33150': { lat: 25.8617, lng: -80.2031 },
  '33161': { lat: 25.8965, lng: -80.1815 },
  '33169': { lat: 25.9410, lng: -80.2155 },
  '33010': { lat: 25.8295, lng: -80.2784 },
  '33012': { lat: 25.8664, lng: -80.2995 },
  '33015': { lat: 25.9420, lng: -80.3237 },
  '33030': { lat: 25.4754, lng: -80.4776 },
  '33054': { lat: 25.9023, lng: -80.2503 },
  '33056': { lat: 25.9501, lng: -80.2446 },
};

/**
 * Fetches live official daily county jail booking records from the Miami-Dade
 * County Corrections & Rehabilitation ArcGIS Open Data FeatureServer.
 * Every record automatically receives the mandatory Presumed Innocent notice,
 * 45-day automatic TTL, and 100% free record removal support.
 */
export class MiamiDadeJailBookingAdapter implements CrimeFeedAdapter {
  readonly provider: CrimeFeedProvider = 'miami_dade_bookings';

  constructor(
    private readonly config: MiamiDadeBookingsConfig,
    private readonly fetcher: HttpFetcher = defaultFetcher,
    private readonly clock: () => Date = () => new Date(),
  ) {}

  get id(): string {
    return this.config.id;
  }

  buildUrl(): string {
    const base = (this.config.layerUrl ?? MIAMI_DADE_JAIL_DEFAULT_URL).replace(/\/+$/, '');
    const params = new URLSearchParams({
      where: '1=1',
      outFields: '*',
      orderByFields: 'OBJECTID DESC',
      resultRecordCount: String(this.config.limit ?? 60),
      f: 'json',
    });
    return `${base}/query?${params.toString()}`;
  }

  async fetchRecords(_since: Date): Promise<RawCrimeRecord[]> {
    const payload = asRecord(
      await fetchJson(this.fetcher, this.buildUrl(), {
        Accept: 'application/json',
        'User-Agent': 'CrimeMapsCivicSafety/1.0',
      }),
    );
    if (payload === null) return [];

    const now = this.clock();
    const out: RawCrimeRecord[] = [];
    for (const feature of asArray(payload['features'])) {
      const feat = asRecord(feature);
      const attr = feat !== null ? asRecord(feat['attributes']) : null;
      if (attr === null) continue;

      const objectId = readString(attr, 'ObjectId') ?? readString(attr, 'OBJECTID');
      const defendant = readString(attr, 'Defendant');
      const bookDate = readDate(attr, 'BookDate') ?? now;
      if (objectId === null || defendant === null) continue;

      const charges = [
        readString(attr, 'Charge1'),
        readString(attr, 'Code2'),
        readString(attr, 'Charge3'),
      ].filter((c): c is string => c !== null && c.length > 0);
      if (charges.length === 0) charges.push('Public County Booking (Alleged)');

      const zip = (readString(attr, 'Zip') ?? '').slice(0, 5);
      const anchor = MIAMI_ZIP_COORDS[zip] ?? { lat: 25.7617, lng: -80.1918 };
      const { dLat, dLng } = deterministicCoordOffset(`miami_${objectId}`);
      const address = readString(attr, 'Address') ?? `Miami-Dade County, FL ${zip}`.trim();

      // Keep occurredAt > 24h ago for bulk daily bookings so FCM alerts don't flood.
      const occurredAt = new Date(
        Math.min(bookDate.getTime(), now.getTime() - 26 * 60 * 60 * 1000),
      );

      out.push({
        provider: 'miami_dade_bookings',
        externalId: `md_${objectId}`,
        title: `County Booking: ${charges[0]}`,
        description: charges.join(' • '),
        address: `${address}, Miami, FL ${zip}`.trim(),
        placeName: `Miami-Dade County Booking (${zip || 'Miami'})`,
        placeType: 'county_booking',
        latitude: anchor.lat + dLat,
        longitude: anchor.lng + dLng,
        cityName: 'Miami',
        citySlug: 'miami',
        stateCode: 'FL',
        occurredAt,
        sourceAgency: 'Miami-Dade County Corrections & Rehabilitation Open Data',
        booking: {
          name: defendant,
          bookingPhotoUrl: null,
          charges,
          bookingDate: bookDate,
          sourceAgency: 'Miami-Dade County Corrections & Rehabilitation Open Data',
        },
      });
    }
    return out;
  }
}

// ───────────────────────────── Mock (seeded) ─────────────────────────────

export class MockCrimeFeedAdapter implements CrimeFeedAdapter {
  readonly id = 'mock_atlanta_ga_us';
  readonly provider: CrimeFeedProvider = 'mock';

  constructor(private readonly clock: () => Date = () => new Date()) {}

  async fetchRecords(since: Date): Promise<RawCrimeRecord[]> {
    return buildMockCrimeRecords(this.clock()).filter((r) => r.occurredAt.getTime() >= since.getTime());
  }
}

// ───────────────────────────── Factory ─────────────────────────────

export type CrimeFeedSourceConfig =
  | ({ type: 'socrata' } & SocrataFeedConfig)
  | ({ type: 'arcgis' } & ArcGisFeedConfig)
  | ({ type: 'spotcrime' } & SpotCrimeFeedConfig)
  | ({ type: 'interpol' } & InterpolFeedConfig)
  | ({ type: 'miami_dade_bookings' } & MiamiDadeBookingsConfig)
  | ({ type: 'fbi_wanted' } & FbiWantedConfig)
  | ({ type: 'oklahoma_ag_wanted' } & OklahomaAgMostWantedConfig)
  | ({ type: 'lee_county_bookings' } & LeeCountyBookingsConfig)
  | ({ type: 'socrata_bookings' } & SocrataBookingFeedConfig)
  | ({ type: 'canadian_county_ok_bookings' } & CanadianCountyOkBookingsConfig)
  | ({ type: 'texas_dps_wanted' } & TexasDpsMostWantedConfig)
  | ({ type: 'tbi_wanted' } & TennesseeTbiMostWantedConfig)
  | ({ type: 'us_marshals_wanted' } & UsMarshalsMostWantedConfig)
  | ({ type: 'jailbase' } & JailBaseFeedConfig);

export interface CrimeFeedSecrets {
  spotCrimeApiKey?: string;
  socrataAppToken?: string;
  arcgisToken?: string;
  jailBaseApiKey?: string;
}

export interface CrimeFeedFactoryOptions {
  useMockData: boolean;
  /** JSON array of `CrimeFeedSourceConfig` (env `CRIME_FEED_SOURCES`). */
  sourcesJson?: string;
  secrets: CrimeFeedSecrets;
  fetcher?: HttpFetcher;
  clock?: () => Date;
}

const SUPPORTED_SOURCE_TYPES = new Set([
  'socrata',
  'arcgis',
  'spotcrime',
  'interpol',
  'miami_dade_bookings',
  'fbi_wanted',
  'oklahoma_ag_wanted',
  'lee_county_bookings',
  'socrata_bookings',
  'canadian_county_ok_bookings',
  'texas_dps_wanted',
  'tbi_wanted',
  'us_marshals_wanted',
  'jailbase',
]);

function isSourceConfig(value: unknown): value is CrimeFeedSourceConfig {
  const r = asRecord(value);
  if (r === null) return false;
  const type = r['type'];
  return typeof type === 'string' && SUPPORTED_SOURCE_TYPES.has(type) && typeof r['id'] === 'string';
}

export function parseFeedSources(json: string | undefined): CrimeFeedSourceConfig[] {
  if (json === undefined || json.trim().length === 0) return [];
  let parsed: unknown;
  try {
    parsed = JSON.parse(json);
  } catch {
    throw new Error('CRIME_FEED_SOURCES is not valid JSON.');
  }
  return asArray(parsed).filter(isSourceConfig);
}

/**
 * Builds the active adapter set. Falls back to the seeded mock adapter when
 * mock mode is on or no live feeds/credentials are configured.
 */
export function createCrimeFeedAdapters(options: CrimeFeedFactoryOptions): CrimeFeedAdapter[] {
  const fetcher = options.fetcher ?? defaultFetcher;
  if (options.useMockData) return [new MockCrimeFeedAdapter(options.clock)];

  const adapters: CrimeFeedAdapter[] = [];
  for (const source of parseFeedSources(options.sourcesJson)) {
    switch (source.type) {
      case 'socrata':
        adapters.push(new SocrataCrimeFeedAdapter(source, options.secrets.socrataAppToken, fetcher));
        break;
      case 'arcgis':
        adapters.push(new ArcGisCrimeFeedAdapter(source, options.secrets.arcgisToken, fetcher));
        break;
      case 'spotcrime': {
        const key = options.secrets.spotCrimeApiKey;
        if (key !== undefined && key.trim().length > 0) {
          adapters.push(new SpotCrimeFeedAdapter(source, key, fetcher));
        }
        break;
      }
      case 'interpol':
        adapters.push(new InterpolRedNoticeAdapter(source, fetcher, options.clock));
        break;
      case 'miami_dade_bookings':
        adapters.push(new MiamiDadeJailBookingAdapter(source, fetcher, options.clock));
        break;
      case 'fbi_wanted':
        adapters.push(new FbiWantedAdapter(source, fetcher, options.clock));
        break;
      case 'oklahoma_ag_wanted':
        adapters.push(new OklahomaAgMostWantedAdapter(source, fetcher, options.clock));
        break;
      case 'lee_county_bookings':
        adapters.push(new LeeCountyFlBookingAdapter(source, fetcher, options.clock));
        break;
      case 'socrata_bookings':
        adapters.push(
          new SocrataBookingAdapter(source, options.secrets.socrataAppToken, fetcher, options.clock),
        );
        break;
      case 'canadian_county_ok_bookings':
        adapters.push(new CanadianCountyOkBookingAdapter(source, fetcher, options.clock));
        break;
      case 'texas_dps_wanted':
        adapters.push(new TexasDpsMostWantedAdapter(source, fetcher, options.clock));
        break;
      case 'tbi_wanted':
        adapters.push(new TennesseeTbiMostWantedAdapter(source, fetcher, options.clock));
        break;
      case 'us_marshals_wanted':
        adapters.push(new UsMarshalsMostWantedAdapter(source, fetcher, options.clock));
        break;
      case 'jailbase': {
        const key = options.secrets.jailBaseApiKey;
        if (key !== undefined && key.trim().length > 0) {
          adapters.push(new JailBaseAdapter(source, key, fetcher, options.clock));
        }
        break;
      }
    }
  }
  return adapters.length > 0 ? adapters : [new MockCrimeFeedAdapter(options.clock)];
}
