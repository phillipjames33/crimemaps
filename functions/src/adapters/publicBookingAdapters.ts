/**
 * Official public government booking, arrest, and wanted-mugshot adapters:
 *  - Oklahoma Office of the Attorney General Most Wanted (`oklahoma.gov`)
 *  - Lee County Sheriff's Office (FL) Public Bookings (`sheriffleefl.org`)
 *  - Socrata Public County Jail / Arrest Logs (Fulton County GA, King County WA, Montgomery County MD)
 *  - Canadian County Sheriff's Office (OKC Metro • `ccsheriff.net`)
 *  - Texas Department of Public Safety Most Wanted (`dps.texas.gov`)
 *  - Tennessee Bureau of Investigation Top 10 Most Wanted (`tn.gov`)
 *  - U.S. Marshals Service 15 Most Wanted (`usmarshals.gov`)
 */
import { CrimeFeedProvider, RawCrimeRecord } from '../types';
import {
  asArray,
  asRecord,
  defaultFetcher,
  fetchJson,
  fetchText,
  HttpFetcher,
  JsonRecord,
  readDate,
  readString,
} from '../utils/json';
import {
  deterministicCoordOffset,
  LEE_COUNTY_FL_ZIPS,
  MetroAnchor,
  OKLAHOMA_DEFAULT_ANCHOR,
  OKLAHOMA_LOCATION_ANCHORS,
  resolveUsMetroAnchor,
  TENNESSEE_DEFAULT_ANCHOR,
  TENNESSEE_LOCATION_ANCHORS,
  TEXAS_DEFAULT_ANCHOR,
  TEXAS_LOCATION_ANCHORS,
} from './usMetroAnchors';

const DEFAULT_HEADERS: Record<string, string> = {
  Accept: 'application/json',
  'User-Agent': 'CrimeMapsCivicSafety/1.0',
};

const BROWSER_HTML_HEADERS: Record<string, string> = {
  Accept: 'text/html,application/xhtml+xml,*/*;q=0.8',
  'Accept-Language': 'en-US,en;q=0.9',
  'User-Agent':
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
};

const DEFAULT_MUGSHOT_PROXY_BASE_URL = 'https://crimemaps-515702.web.app/api/mugshot-proxy';

// ──────────────── Oklahoma Attorney General Most Wanted (OK) ────────────────

export interface OklahomaAgMostWantedConfig {
  id: string;
  endpoint?: string;
  limit?: number;
}

const OK_AG_DEFAULT_MODEL_URL = 'https://oklahoma.gov/oag/news/okmostwanted.model.json';
const OK_AG_ORIGIN = 'https://oklahoma.gov';

const OK_AG_SKIP_TITLES = new Set(['CAUTION', 'BACKGROUND']);

function stripHtmlEntities(raw: string): string {
  return raw
    .replace(/<[^>]+>/g, ' ')
    .replace(/&nbsp;/gi, ' ')
    .replace(/&amp;/gi, '&')
    .replace(/&#39;/gi, "'")
    .replace(/&quot;/gi, '"')
    .replace(/\s+/g, ' ')
    .trim();
}

function walkAemCard(
  node: unknown,
  out: { imgSrc: string | null; titles: string[]; texts: string[] },
): void {
  if (Array.isArray(node)) {
    for (const item of node) walkAemCard(item, out);
    return;
  }
  const rec = asRecord(node);
  if (rec === null) return;

  const type = readString(rec, ':type') ?? '';
  const src = readString(rec, 'src');
  if (
    src !== null &&
    (src.includes('image.coreimg') || /\.(jpeg|jpg|png)(\?|$)/i.test(src)) &&
    out.imgSrc === null
  ) {
    out.imgSrc = src;
  }
  if (type.endsWith('/title')) {
    const titleText = readString(rec, 'text') ?? readString(rec, 'dc:title');
    if (titleText !== null) out.titles.push(stripHtmlEntities(titleText));
  }
  if (type.endsWith('/text')) {
    const bodyText = readString(rec, 'text');
    if (bodyText !== null) out.texts.push(stripHtmlEntities(bodyText));
  }

  for (const [k, v] of Object.entries(rec)) {
    if (k !== ':type') walkAemCard(v, out);
  }
}

function resolveOklahomaAnchor(text: string): MetroAnchor {
  for (const anchor of OKLAHOMA_LOCATION_ANCHORS) {
    if (anchor.pattern.test(text)) return anchor;
  }
  return OKLAHOMA_DEFAULT_ANCHOR;
}

/**
 * Fetches active Oklahoma Attorney General Most Wanted fugitives with official
 * `.gov` JPEG mugshots from `https://oklahoma.gov/oag/news/okmostwanted.model.json`.
 */
export class OklahomaAgMostWantedAdapter {
  readonly provider: CrimeFeedProvider = 'oklahoma_ag_wanted';

  constructor(
    private readonly config: OklahomaAgMostWantedConfig,
    private readonly fetcher: HttpFetcher = defaultFetcher,
    private readonly clock: () => Date = () => new Date(),
  ) {}

  get id(): string {
    return this.config.id;
  }

  async fetchRecords(_since: Date): Promise<RawCrimeRecord[]> {
    const endpoint = this.config.endpoint ?? OK_AG_DEFAULT_MODEL_URL;
    const payload = asRecord(await fetchJson(this.fetcher, endpoint, DEFAULT_HEADERS));
    if (payload === null) return [];

    const rootItems = asRecord(asRecord(asRecord(payload[':items'])?.['responsivegrid-second'])?.[':items']);
    if (rootItems === null) return [];

    const now = this.clock();
    const occurredAt = new Date(now.getTime() - 48 * 60 * 60 * 1000);
    const limit = this.config.limit ?? 30;
    const records: RawCrimeRecord[] = [];

    for (const [key, container] of Object.entries(rootItems)) {
      if (records.length >= limit) break;
      // Only inspect active wanted fugitive cards; skip header/captured containers.
      if (!key.startsWith('container_945064080')) continue;

      const extracted = { imgSrc: null as string | null, titles: [] as string[], texts: [] as string[] };
      walkAemCard(container, extracted);

      const imgSrc = extracted.imgSrc;
      if (imgSrc === null || /captured/i.test(imgSrc)) continue;

      const filteredTitles = extracted.titles.filter((t) => {
        const upper = t.toUpperCase();
        if (OK_AG_SKIP_TITLES.has(upper)) return false;
        if (/SHOULD BE CONSIDERED|VIOLENT SEX PREDATOR|SEXUALLY VIOLENT/i.test(t)) return false;
        if (/^\$[\d,]+\s+Reward$/i.test(t)) return false;
        return true;
      });

      const name = filteredTitles[0];
      if (name === undefined || name.length === 0) continue;

      const rawCharges = filteredTitles[1] ?? 'Oklahoma Felony Warrant (Alleged)';
      const charges = rawCharges
        .split(/,\s+(?=[A-Z])/)
        .map((c) => c.trim())
        .filter((c) => c.length > 0)
        .slice(0, 5);
      if (charges.length === 0) charges.push(rawCharges);

      const backgroundText =
        extracted.texts.find((t) => t.length > 40 && !/^Aliases\b/i.test(t) && !/reward of up to/i.test(t)) ??
        extracted.texts[extracted.texts.length - 1] ??
        '';
      const anchor = resolveOklahomaAnchor(backgroundText);
      const { dLat, dLng } = deterministicCoordOffset(`okag_${key}_${name}`);
      const photoUrl = imgSrc.startsWith('https://') ? imgSrc : `${OK_AG_ORIGIN}${imgSrc}`;

      records.push({
        provider: 'oklahoma_ag_wanted',
        externalId: `okag_${key}`,
        title: `OK Most Wanted: ${charges[0].slice(0, 72)}`,
        description:
          backgroundText.length > 0
            ? backgroundText.slice(0, 280)
            : `${charges.join(' • ')} — ${anchor.cityName}, OK`,
        address: `Oklahoma AG Public Warrant • ${anchor.cityName}, OK`,
        placeName: `${anchor.cityName} Metro • Oklahoma AG Most Wanted`,
        placeType: 'public_warrant',
        latitude: anchor.latitude + dLat,
        longitude: anchor.longitude + dLng,
        cityName: anchor.cityName,
        citySlug: anchor.citySlug,
        stateCode: 'OK',
        occurredAt,
        sourceAgency: 'Oklahoma Office of the Attorney General (oklahoma.gov)',
        booking: {
          name,
          bookingPhotoUrl: photoUrl,
          charges,
          bookingDate: now,
          sourceAgency: 'Oklahoma Office of the Attorney General (oklahoma.gov)',
        },
      });
    }

    return records;
  }
}

// ──────────────── Lee County Sheriff's Office Bookings (FL) ────────────────

export interface LeeCountyBookingsConfig {
  id: string;
  endpoint?: string;
  proxyBaseUrl?: string;
  limit?: number;
}

const LEE_COUNTY_DEFAULT_URL = 'https://www.sheriffleefl.org/public-api/bookings';

/**
 * Fetches live official county jail bookings WITH real JPEG mugshots from the
 * Lee County Sheriff's Office public JSON API (`sheriffleefl.org/public-api/bookings`).
 */
export class LeeCountyFlBookingAdapter {
  readonly provider: CrimeFeedProvider = 'lee_county_bookings';

  constructor(
    private readonly config: LeeCountyBookingsConfig,
    private readonly fetcher: HttpFetcher = defaultFetcher,
    private readonly clock: () => Date = () => new Date(),
  ) {}

  get id(): string {
    return this.config.id;
  }

  async fetchRecords(_since: Date): Promise<RawCrimeRecord[]> {
    const baseUrl = this.config.endpoint ?? LEE_COUNTY_DEFAULT_URL;
    const proxyBase = (this.config.proxyBaseUrl ?? DEFAULT_MUGSHOT_PROXY_BASE_URL).replace(/\/+$/, '');
    const limit = this.config.limit ?? 40;
    const url = `${baseUrl}?limit=${limit}`;
    const payload = await fetchJson(this.fetcher, url, DEFAULT_HEADERS);
    const rows = asArray(payload).map(asRecord).filter((r): r is JsonRecord => r !== null);

    const now = this.clock();
    const out: RawCrimeRecord[] = [];
    for (const row of rows.slice(0, limit)) {
      const bookingNumber = readString(row, 'bookingNumber') ?? readString(row, 'id');
      const givenName = readString(row, 'givenName') ?? '';
      const middleName = readString(row, 'middleName') ?? '';
      const surName = readString(row, 'surName') ?? '';
      const fullName = [givenName, middleName, surName].filter((p) => p.length > 0).join(' ').trim();
      if (bookingNumber === null || fullName.length === 0) continue;

      const bookDate = readDate(row, 'bookingDate') ?? now;
      const addressRaw = readString(row, 'address') ?? 'Lee County, FL';
      const zipMatch = /\b(339\d{2})\b/.exec(addressRaw);
      const zipAnchor = zipMatch !== null ? LEE_COUNTY_FL_ZIPS[zipMatch[1]] : undefined;
      const cityName = zipAnchor?.cityName ?? 'Fort Myers';
      const citySlug = zipAnchor?.citySlug ?? 'fort_myers';
      const baseLat = zipAnchor?.lat ?? 26.6406;
      const baseLng = zipAnchor?.lng ?? -81.8723;
      const { dLat, dLng } = deterministicCoordOffset(`lee_${bookingNumber}`);

      const statusText = readString(row, 'inCustodyText');
      const charges = statusText !== null ? [`County Booking (${statusText})`] : ['Public County Booking (Alleged)'];
      const occurredAt = new Date(Math.min(bookDate.getTime(), now.getTime() - 26 * 60 * 60 * 1000));

      const rawBase64Image = readString(row, 'image');
      const bookingPhotoUrl =
        rawBase64Image !== null && /^\d{1,12}$/.test(bookingNumber)
          ? `${proxyBase}?leeBookingId=${encodeURIComponent(bookingNumber)}`
          : null;

      out.push({
        provider: 'lee_county_bookings',
        externalId: `lee_${bookingNumber}`,
        title: `County Booking: ${cityName}, FL`,
        description: `${charges[0]} • ${addressRaw}`,
        address: addressRaw,
        placeName: `Lee County Sheriff Booking (${cityName})`,
        placeType: 'county_booking',
        latitude: baseLat + dLat,
        longitude: baseLng + dLng,
        cityName,
        citySlug,
        stateCode: 'FL',
        occurredAt,
        sourceAgency: "Lee County Sheriff's Office (FL) Open Data",
        booking: {
          name: fullName,
          bookingPhotoUrl,
          charges,
          bookingDate: bookDate,
          sourceAgency: "Lee County Sheriff's Office (FL) Open Data",
        },
      });
    }
    return out;
  }
}

// ──────────────── Socrata Public County Jail / Arrest Adapter ────────────────

export interface SocrataBookingFieldMap {
  id: string;
  fullName?: string;
  firstName?: string;
  middleName?: string;
  lastName?: string;
  bookingDate: string;
  charge?: string;
  address?: string;
  city?: string;
}

export interface SocrataBookingFeedConfig {
  id: string;
  domain: string;
  datasetId: string;
  cityName: string;
  citySlug?: string;
  stateCode: string;
  latitude: number;
  longitude: number;
  sourceAgency: string;
  fieldMap: SocrataBookingFieldMap;
  limit?: number;
}

function buildBookingName(row: JsonRecord, f: SocrataBookingFieldMap): string | null {
  if (f.fullName !== undefined) {
    const raw = readString(row, f.fullName);
    if (raw !== null) return raw;
  }
  const first = f.firstName !== undefined ? (readString(row, f.firstName) ?? '') : '';
  const middle = f.middleName !== undefined ? (readString(row, f.middleName) ?? '') : '';
  const last = f.lastName !== undefined ? (readString(row, f.lastName) ?? '') : '';
  const combined = [first, middle, last].filter((p) => p.length > 0).join(' ').trim();
  return combined.length > 0 ? combined : null;
}

/**
 * Fetches official county jail bookings or daily arrest logs from Socrata
 * government open-data portals (e.g. Fulton County GA, King County WA,
 * Montgomery County MD), deduplicating multi-charge rows by booking ID.
 */
export class SocrataBookingAdapter {
  readonly provider: CrimeFeedProvider = 'socrata_bookings';

  constructor(
    private readonly config: SocrataBookingFeedConfig,
    private readonly appToken: string | undefined,
    private readonly fetcher: HttpFetcher = defaultFetcher,
    private readonly clock: () => Date = () => new Date(),
  ) {}

  get id(): string {
    return this.config.id;
  }

  buildUrl(): string {
    const params = new URLSearchParams({
      $order: `${this.config.fieldMap.bookingDate} DESC`,
      $limit: String(this.config.limit ?? 80),
    });
    return `https://${this.config.domain}/resource/${this.config.datasetId}.json?${params.toString()}`;
  }

  async fetchRecords(_since: Date): Promise<RawCrimeRecord[]> {
    const headers: Record<string, string> = { ...DEFAULT_HEADERS };
    if (this.appToken !== undefined && this.appToken.length > 0) {
      headers['X-App-Token'] = this.appToken;
    }
    const payload = await fetchJson(this.fetcher, this.buildUrl(), headers);
    const rows = asArray(payload).map(asRecord).filter((r): r is JsonRecord => r !== null);

    const now = this.clock();
    const f = this.config.fieldMap;

    interface GroupedBooking {
      externalId: string;
      name: string;
      bookDate: Date;
      charges: string[];
      address: string;
    }

    const grouped = new Map<string, GroupedBooking>();
    for (const row of rows) {
      const externalId = readString(row, f.id);
      const name = buildBookingName(row, f);
      if (externalId === null || name === null) continue;

      const bookDate = readDate(row, f.bookingDate) ?? now;
      const charge = f.charge !== undefined ? readString(row, f.charge) : null;

      const existing = grouped.get(externalId);
      if (existing !== undefined) {
        if (charge !== null && !existing.charges.includes(charge) && existing.charges.length < 5) {
          existing.charges.push(charge);
        }
        continue;
      }

      const street = f.address !== undefined ? readString(row, f.address) : null;
      const city = f.city !== undefined ? readString(row, f.city) : null;
      const addressParts = [street, city ?? this.config.cityName, this.config.stateCode].filter(
        (p): p is string => p !== null && p.length > 0,
      );

      grouped.set(externalId, {
        externalId,
        name,
        bookDate,
        charges: charge !== null ? [charge] : ['Public County Booking (Alleged)'],
        address: addressParts.join(', '),
      });
    }

    const out: RawCrimeRecord[] = [];
    for (const item of grouped.values()) {
      const { dLat, dLng } = deterministicCoordOffset(`${this.config.id}_${item.externalId}`);
      const occurredAt = new Date(
        Math.min(item.bookDate.getTime(), now.getTime() - 26 * 60 * 60 * 1000),
      );
      out.push({
        provider: 'socrata_bookings',
        externalId: `${this.config.id}_${item.externalId}`,
        title: `County Booking: ${item.charges[0].slice(0, 72)}`,
        description: item.charges.join(' • '),
        address: item.address,
        placeName: `${this.config.cityName} Public Booking Record`,
        placeType: 'county_booking',
        latitude: this.config.latitude + dLat,
        longitude: this.config.longitude + dLng,
        cityName: this.config.cityName,
        citySlug: this.config.citySlug,
        stateCode: this.config.stateCode,
        occurredAt,
        sourceAgency: this.config.sourceAgency,
        booking: {
          name: item.name,
          bookingPhotoUrl: null,
          charges: item.charges,
          bookingDate: item.bookDate,
          sourceAgency: this.config.sourceAgency,
        },
      });
    }
    return out;
  }
}

// ────────── Canadian County Sheriff's Office (Oklahoma City Metro) ──────────

export interface CanadianCountyOkBookingsConfig {
  id: string;
  endpoint?: string;
  limit?: number;
}

const CANADIAN_COUNTY_OK_DEFAULT_URL =
  'https://www.ccsheriff.net/dmxConnect/api/Booking/bookieSlides.php';
const CANADIAN_COUNTY_OK_MEDIA_BASE = 'https://www.ccsheriff.net/files/media/';

const OKC_METRO_CANADIAN_ZIPS: Readonly<Record<string, { lat: number; lng: number }>> = {
  '73099': { lat: 35.5067, lng: -97.7625 }, // Yukon (OKC Metro)
  '73064': { lat: 35.3842, lng: -97.7245 }, // Mustang (OKC Metro)
  '73078': { lat: 35.6420, lng: -97.7464 }, // Piedmont (OKC Metro)
  '73036': { lat: 35.5323, lng: -97.9550 }, // El Reno
  '73127': { lat: 35.4934, lng: -97.6245 }, // West Oklahoma City
  '73128': { lat: 35.4642, lng: -97.6584 }, // West Oklahoma City
  '73170': { lat: 35.3510, lng: -97.5600 }, // South Oklahoma City
  '73107': { lat: 35.4795, lng: -97.5648 }, // Oklahoma City
  '73108': { lat: 35.4480, lng: -97.5650 }, // Oklahoma City
  '73109': { lat: 35.4240, lng: -97.5150 }, // Oklahoma City
  '73112': { lat: 35.5240, lng: -97.5680 }, // Oklahoma City
  '73119': { lat: 35.4240, lng: -97.5540 }, // Oklahoma City
  '73132': { lat: 35.5520, lng: -97.6190 }, // NW Oklahoma City
  '73142': { lat: 35.5950, lng: -97.6380 }, // NW Oklahoma City
  '73162': { lat: 35.5750, lng: -97.6100 }, // NW Oklahoma City
};

function parseHtmlCharges(raw: string | null): string[] {
  if (raw === null || raw.trim().length === 0) {
    return ['Public County Jail Booking (Alleged)'];
  }
  const parts = raw
    .replace(/<br\s*\/?>/gi, '\n')
    .replace(/&bull;|&#8226;/gi, '\n')
    .replace(/&amp;/gi, '&')
    .replace(/<[^>]+>/g, ' ')
    .split(/\r?\n/)
    .map((s) => s.replace(/\s+/g, ' ').trim())
    .filter((s) => s.length > 0);
  return parts.length > 0 ? parts.slice(0, 6) : ['Public County Jail Booking (Alleged)'];
}

/**
 * Fetches live daily county jail bookings WITH official JPEG mugshots from the
 * Canadian County Sheriff's Office (Oklahoma City Metro — Yukon, Mustang,
 * Piedmont, West OKC, El Reno) public JSON endpoint (`ccsheriff.net`).
 */
export class CanadianCountyOkBookingAdapter {
  readonly provider: CrimeFeedProvider = 'canadian_county_ok_bookings';

  constructor(
    private readonly config: CanadianCountyOkBookingsConfig,
    private readonly fetcher: HttpFetcher = defaultFetcher,
    private readonly clock: () => Date = () => new Date(),
  ) {}

  get id(): string {
    return this.config.id;
  }

  async fetchRecords(_since: Date): Promise<RawCrimeRecord[]> {
    const limit = this.config.limit ?? 40;
    const base = this.config.endpoint ?? CANADIAN_COUNTY_OK_DEFAULT_URL;
    const url = `${base}?limit=${limit}`;
    const payload = asRecord(await fetchJson(this.fetcher, url, DEFAULT_HEADERS));
    if (payload === null) return [];

    const slider = asRecord(payload['inmatesSlider']);
    const rows = asArray(slider?.['data'])
      .map(asRecord)
      .filter((r): r is JsonRecord => r !== null);

    const now = this.clock();
    const out: RawCrimeRecord[] = [];
    for (const row of rows.slice(0, limit)) {
      const bookingId = readString(row, 'BookingID') ?? readString(row, 'BookingNum');
      const fullNameRaw = readString(row, 'FullName');
      const pic = readString(row, 'Pic');
      if (bookingId === null || fullNameRaw === null) continue;

      const fName = readString(row, 'FName') ?? '';
      const lName = readString(row, 'LName') ?? '';
      const displayName =
        fName.length > 0 && lName.length > 0
          ? `${fName} ${lName}`.trim()
          : fullNameRaw.trim();

      const charges = parseHtmlCharges(readString(row, 'Charges'));
      const bookDate = readDate(row, 'BookingDate') ?? now;
      const zip = (readString(row, 'Zip') ?? '').slice(0, 5);
      const cityRaw = (readString(row, 'City') ?? 'Oklahoma City').trim();
      const anchor = OKC_METRO_CANADIAN_ZIPS[zip] ?? { lat: 35.4820, lng: -97.6200 };
      const { dLat, dLng } = deterministicCoordOffset(`ccso_ok_${bookingId}`);
      const photoUrl =
        pic !== null && pic.trim().length > 0
          ? `${CANADIAN_COUNTY_OK_MEDIA_BASE}${encodeURIComponent(pic.trim())}`
          : null;

      // Keep occurredAt >24h old for bulk daily bookings so FCM alerts don't flood.
      const occurredAt = new Date(
        Math.min(bookDate.getTime(), now.getTime() - 26 * 60 * 60 * 1000),
      );

      out.push({
        provider: 'canadian_county_ok_bookings',
        externalId: `ccso_${bookingId}`,
        title: `County Booking: ${charges[0].slice(0, 72)}`,
        description: charges.join(' • '),
        address: `${cityRaw}, OK ${zip}`.trim(),
        placeName: `Canadian County Booking (${cityRaw}, OKC Metro)`,
        placeType: 'county_booking',
        latitude: anchor.lat + dLat,
        longitude: anchor.lng + dLng,
        cityName: 'Oklahoma City',
        citySlug: 'oklahoma_city',
        stateCode: 'OK',
        occurredAt,
        sourceAgency: "Canadian County Sheriff's Office (OKC Metro • ccsheriff.net)",
        booking: {
          name: displayName,
          bookingPhotoUrl: photoUrl,
          charges,
          bookingDate: bookDate,
          sourceAgency: "Canadian County Sheriff's Office (OKC Metro • ccsheriff.net)",
        },
      });
    }
    return out;
  }
}

// ─────────────── Texas DPS Most Wanted (TX: Austin / Dallas / Houston) ───────────────

export interface TexasDpsMostWantedConfig {
  id: string;
  baseUrl?: string;
  proxyBaseUrl?: string;
  limit?: number;
}

const TX_DPS_DEFAULT_BASE = 'https://www.dps.texas.gov/Texas10MostWanted/MostWanted';

const TX_DPS_LIST_PAGES: ReadonlyArray<{
  listPath: string;
  detailPage: 'StillWantedDetails' | 'FugitiveDetails' | 'SexOffenderDetails';
}> = [
  { listPath: 'Fugitives', detailPage: 'FugitiveDetails' },
  { listPath: 'SexOffenders', detailPage: 'SexOffenderDetails' },
  { listPath: 'StillWanted', detailPage: 'StillWantedDetails' },
];

function resolveTexasAnchor(text: string): MetroAnchor {
  for (const anchor of TEXAS_LOCATION_ANCHORS) {
    if (anchor.pattern.test(text)) return anchor;
  }
  return TEXAS_DEFAULT_ANCHOR;
}

function normalizeTxDpsDetailPage(
  href: string,
  fallback: 'StillWantedDetails' | 'FugitiveDetails' | 'SexOffenderDetails',
): 'StillWantedDetails' | 'FugitiveDetails' | 'SexOffenderDetails' {
  const lower = href.toLowerCase();
  if (lower.includes('stillwanteddetails')) return 'StillWantedDetails';
  if (lower.includes('sexoffenderdetails')) return 'SexOffenderDetails';
  if (lower.includes('fugitivedetails')) return 'FugitiveDetails';
  return fallback;
}

/**
 * Fetches active Texas Department of Public Safety Most Wanted fugitives and
 * sex offenders (`dps.texas.gov`), streaming official JPEG mugshots via our
 * allowlisted `mugshotPhotoProxy` (`?txDpsPage=...&txDpsId=...`).
 */
export class TexasDpsMostWantedAdapter {
  readonly provider: CrimeFeedProvider = 'texas_dps_wanted';

  constructor(
    private readonly config: TexasDpsMostWantedConfig,
    private readonly fetcher: HttpFetcher = defaultFetcher,
    private readonly clock: () => Date = () => new Date(),
  ) {}

  get id(): string {
    return this.config.id;
  }

  async fetchRecords(_since: Date): Promise<RawCrimeRecord[]> {
    const baseUrl = (this.config.baseUrl ?? TX_DPS_DEFAULT_BASE).replace(/\/+$/, '');
    const proxyBase = (this.config.proxyBaseUrl ?? DEFAULT_MUGSHOT_PROXY_BASE_URL).replace(/\/+$/, '');
    const limit = this.config.limit ?? 65;

    const pages = await Promise.all(
      TX_DPS_LIST_PAGES.map(async (spec) => {
        try {
          const html = await fetchText(this.fetcher, `${baseUrl}/${spec.listPath}`, BROWSER_HTML_HEADERS);
          return { spec, html };
        } catch {
          return { spec, html: '' };
        }
      }),
    );

    const now = this.clock();
    const occurredAt = new Date(now.getTime() - 48 * 60 * 60 * 1000);
    const seenIds = new Set<string>();
    const out: RawCrimeRecord[] = [];

    for (const { spec, html } of pages) {
      if (html.length === 0) continue;
      const chunks = html.split(/<div\s+class="fugiDiv"/i).slice(1);
      for (const chunk of chunks) {
        if (out.length >= limit) break;
        // Skip captured banners if present on any list page.
        if (/capturedBanner|alt="Captured"/i.test(chunk)) continue;

        const hrefMatch = /href="([^"]*Details\?id=(\d+)[^"]*)"/i.exec(chunk);
        if (hrefMatch === null) continue;
        const txId = hrefMatch[2];
        if (seenIds.has(txId)) continue;
        if (!/data:image\/(?:jpeg|jpg|png|webp);base64,/i.test(chunk)) continue;

        const fNameRaw = /class="fName"[^>]*>([\s\S]*?)<\/span>/i.exec(chunk)?.[1] ?? '';
        const lNameRaw = /class="lName"[^>]*>([\s\S]*?)<\/span>/i.exec(chunk)?.[1] ?? '';
        const fullName = stripHtmlEntities(`${fNameRaw} ${lNameRaw}`).trim();
        if (fullName.length === 0) continue;

        const plainCard = stripHtmlEntities(
          chunk.replace(/data:image\/[a-zA-Z0-9+.-]+;base64,[A-Za-z0-9+/=\s]+/gi, ''),
        );
        const wantedMatch = /Wanted For:\s*([\s\S]*?)(?:Criminal History:|Gang Affiliations:|Last Known Address:|Reward|$)/i.exec(
          plainCard,
        );
        const lkaMatch = /Last Known Address:\s*([\s\S]*?)(?:Reward|Up to \$|$)/i.exec(plainCard);

        const rawCharges = (wantedMatch?.[1] ?? '').trim();
        const charges = rawCharges.length > 0
          ? rawCharges
              .split(/,\s+(?=[A-Z])/)
              .map((c) => c.trim())
              .filter((c) => c.length > 0)
              .slice(0, 5)
          : ['Texas DPS Most Wanted Felony Warrant (Alleged)'];
        if (charges.length === 0) charges.push('Texas DPS Most Wanted Felony Warrant (Alleged)');

        const lastKnown = (lkaMatch?.[1] ?? '').trim().slice(0, 80);
        const anchor = resolveTexasAnchor(`${lastKnown} ${plainCard}`);
        const detailPage = normalizeTxDpsDetailPage(hrefMatch[1], spec.detailPage);
        const photoUrl = `${proxyBase}?txDpsPage=${encodeURIComponent(detailPage)}&txDpsId=${encodeURIComponent(txId)}`;
        const { dLat, dLng } = deterministicCoordOffset(`txdps_${txId}`);

        seenIds.add(txId);
        out.push({
          provider: 'texas_dps_wanted',
          externalId: `txdps_${txId}`,
          title: `Texas Most Wanted: ${charges[0].slice(0, 72)}`,
          description: `${charges.join(' • ')}${lastKnown.length > 0 ? ` — Last Known: ${lastKnown}` : ''}`.slice(
            0,
            280,
          ),
          address: lastKnown.length > 0 ? `${lastKnown} • Texas DPS Warrant` : `${anchor.cityName}, TX`,
          placeName: `${anchor.cityName} Metro • Texas DPS Most Wanted`,
          placeType: 'public_warrant',
          latitude: anchor.latitude + dLat,
          longitude: anchor.longitude + dLng,
          cityName: anchor.cityName,
          citySlug: anchor.citySlug,
          stateCode: 'TX',
          occurredAt,
          sourceAgency: 'Texas Department of Public Safety (dps.texas.gov)',
          booking: {
            name: fullName,
            bookingPhotoUrl: photoUrl,
            charges,
            bookingDate: now,
            sourceAgency: 'Texas Department of Public Safety (dps.texas.gov)',
          },
        });
      }
    }

    return out;
  }
}

// ──────────── Tennessee Bureau of Investigation Top 10 Most Wanted (TN) ────────────

export interface TennesseeTbiMostWantedConfig {
  id: string;
  endpoint?: string;
  limit?: number;
}

const TBI_DEFAULT_URL = 'https://www.tn.gov/tbi/tbis-top-10-most-wanted.html';
const TBI_ORIGIN = 'https://www.tn.gov';

function resolveTennesseeAnchor(text: string): MetroAnchor {
  for (const anchor of TENNESSEE_LOCATION_ANCHORS) {
    if (anchor.pattern.test(text)) return anchor;
  }
  return TENNESSEE_DEFAULT_ANCHOR;
}

function extractTbiCharges(narrative: string): string[] {
  const match =
    /(?:for|charges?\s+of|sentence\s+for|accused\s+of)\s+([^.]{4,140})/i.exec(narrative);
  if (match === null) return ['TBI Top 10 Most Wanted Warrant (Alleged)'];
  const raw = match[1].replace(/\s+in connection to.*$/i, '').trim();
  const parts = raw
    .split(/,\s+(?:and\s+)?|\s+and\s+(?=[A-Z])/i)
    .map((c) => c.trim())
    .filter((c) => c.length > 2)
    .slice(0, 4);
  return parts.length > 0 ? parts : ['TBI Top 10 Most Wanted Warrant (Alleged)'];
}

/**
 * Fetches active Tennessee Bureau of Investigation Top 10 Most Wanted fugitives
 * with official `.gov` JPEG/PNG mugshots from `tn.gov/tbi/tbis-top-10-most-wanted.html`.
 */
export class TennesseeTbiMostWantedAdapter {
  readonly provider: CrimeFeedProvider = 'tbi_wanted';

  constructor(
    private readonly config: TennesseeTbiMostWantedConfig,
    private readonly fetcher: HttpFetcher = defaultFetcher,
    private readonly clock: () => Date = () => new Date(),
  ) {}

  get id(): string {
    return this.config.id;
  }

  async fetchRecords(_since: Date): Promise<RawCrimeRecord[]> {
    const endpoint = this.config.endpoint ?? TBI_DEFAULT_URL;
    const limit = this.config.limit ?? 15;
    const html = await fetchText(this.fetcher, endpoint, BROWSER_HTML_HEADERS);
    const blocks = html.split(/<div\s+class="tn-textandimage/i).slice(1);

    const now = this.clock();
    const occurredAt = new Date(now.getTime() - 48 * 60 * 60 * 1000);
    const out: RawCrimeRecord[] = [];

    for (let idx = 0; idx < blocks.length && out.length < limit; idx += 1) {
      const block = blocks[idx].slice(0, 4500);
      const imgMatch = /src="([^"]*\/_jcr_content\/[^"]+\.(?:jpg|jpeg|png))"/i.exec(block);
      if (imgMatch === null) continue;

      const rawImg = imgMatch[1].trim();
      if (/captured/i.test(rawImg)) continue;
      const photoUrl = rawImg.startsWith('https://') ? rawImg : `${TBI_ORIGIN}${rawImg}`;

      const cleaned = stripHtmlEntities(block.replace(/<script[\s\S]*?<\/script>/gi, ' '))
        .replace(/^[^">]*">\s*/, '')
        .trim();

      const nameMatch = /^([A-Z][A-Za-z.'-]+(?:\s+[A-Za-z.'-]+){1,4})\s+Reward:/i.exec(cleaned);
      if (nameMatch === null) continue;
      const fullName = nameMatch[1].trim();

      const narrative = cleaned.replace(/^[\s\S]*?Reward:\s*(?:Up\s+To\s+)?\$[\d,]+\s*/i, '').trim();
      const charges = extractTbiCharges(narrative);
      const anchor = resolveTennesseeAnchor(narrative);
      const slugKey = fullName.toLowerCase().replace(/[^a-z0-9]+/g, '_').replace(/^_|_$/g, '');
      const { dLat, dLng } = deterministicCoordOffset(`tbi_${slugKey}`);

      out.push({
        provider: 'tbi_wanted',
        externalId: `tbi_${slugKey}`,
        title: `TBI Most Wanted: ${charges[0].slice(0, 72)}`,
        description:
          narrative.length > 0
            ? narrative.slice(0, 280)
            : `${charges.join(' • ')} — ${anchor.cityName}, TN`,
        address: `Tennessee Bureau of Investigation Warrant • ${anchor.cityName}, TN`,
        placeName: `${anchor.cityName} Metro • TBI Top 10 Most Wanted`,
        placeType: 'public_warrant',
        latitude: anchor.latitude + dLat,
        longitude: anchor.longitude + dLng,
        cityName: anchor.cityName,
        citySlug: anchor.citySlug,
        stateCode: 'TN',
        occurredAt,
        sourceAgency: 'Tennessee Bureau of Investigation (tn.gov)',
        booking: {
          name: fullName,
          bookingPhotoUrl: photoUrl,
          charges,
          bookingDate: now,
          sourceAgency: 'Tennessee Bureau of Investigation (tn.gov)',
        },
      });
    }

    return out;
  }
}

// ──────────────── U.S. Marshals Service 15 Most Wanted (Federal) ────────────────

export interface UsMarshalsMostWantedConfig {
  id: string;
  endpoint?: string;
  limit?: number;
}

const USMS_DEFAULT_URL =
  'https://www.usmarshals.gov/what-we-do/fugitive-investigations/15-most-wanted-fugitive';
const USMS_ORIGIN = 'https://www.usmarshals.gov';

/**
 * Fetches active U.S. Marshals Service 15 Most Wanted federal fugitives with
 * official `.gov` portrait mugshots from `usmarshals.gov`.
 */
export class UsMarshalsMostWantedAdapter {
  readonly provider: CrimeFeedProvider = 'us_marshals_wanted';

  constructor(
    private readonly config: UsMarshalsMostWantedConfig,
    private readonly fetcher: HttpFetcher = defaultFetcher,
    private readonly clock: () => Date = () => new Date(),
  ) {}

  get id(): string {
    return this.config.id;
  }

  async fetchRecords(_since: Date): Promise<RawCrimeRecord[]> {
    const endpoint = this.config.endpoint ?? USMS_DEFAULT_URL;
    const limit = this.config.limit ?? 15;
    const listHtml = await fetchText(this.fetcher, endpoint, BROWSER_HTML_HEADERS);

    // Pair listing portraits with detail links from card containers on the main 15 Most Wanted page.
    const cardEntries: Array<{ slug: string; detailPath: string; listImgUrl: string | null }> = [];
    const seenPaths = new Set<string>();
    const linkRe = /href="(\/what-we-do\/fugitive-apprehension\/15-most-wanted-fugitive\/([a-z0-9-]+))"/gi;
    let m: RegExpExecArray | null;
    while ((m = linkRe.exec(listHtml)) !== null) {
      const detailPath = m[1];
      const slug = m[2];
      if (seenPaths.has(detailPath)) continue;
      seenPaths.add(detailPath);

      const windowStart = Math.max(0, m.index - 1400);
      const context = listHtml.slice(windowStart, m.index + 400);
      const imgMatches = [...context.matchAll(/src="(\/sites\/default\/files\/acquiadam[^"]+\.(?:jpg|jpeg|png))"/gi)];
      const lastImg = imgMatches.length > 0 ? imgMatches[imgMatches.length - 1][1] : null;
      cardEntries.push({
        slug,
        detailPath,
        listImgUrl: lastImg !== null ? `${USMS_ORIGIN}${lastImg}` : null,
      });
    }

    const now = this.clock();
    const occurredAt = new Date(now.getTime() - 48 * 60 * 60 * 1000);
    const out: RawCrimeRecord[] = [];

    const BATCH = 4;
    for (let i = 0; i < cardEntries.length && out.length < limit; i += BATCH) {
      const slice = cardEntries.slice(i, i + BATCH);
      const settled = await Promise.all(
        slice.map(async (entry): Promise<RawCrimeRecord | null> => {
          try {
            const detailHtml = await fetchText(
              this.fetcher,
              `${USMS_ORIGIN}${entry.detailPath}`,
              BROWSER_HTML_HEADERS,
            );
            const h1Raw = /<h1[^>]*>([\s\S]*?)<\/h1>/i.exec(detailHtml)?.[1] ?? '';
            const fullName = stripHtmlEntities(h1Raw)
              .replace(/^15 Most Wanted\s*/i, '')
              .trim();
            if (fullName.length === 0) return null;

            const mugMatch =
              /src="(\/sites\/default\/files\/acquiadam[^"]*(?:mug|most-wanted)[^"]*\.(?:jpg|jpeg|png))"/i.exec(
                detailHtml,
              );
            const photoUrl =
              mugMatch !== null ? `${USMS_ORIGIN}${mugMatch[1]}` : entry.listImgUrl;
            if (photoUrl === null) return null;

            const mainSection =
              /<main[^>]*>([\s\S]*?)<\/main>/i.exec(detailHtml)?.[1] ?? detailHtml;
            const plain = stripHtmlEntities(
              mainSection
                .replace(/<script[\s\S]*?<\/script>/gi, ' ')
                .replace(/<style[\s\S]*?<\/style>/gi, ' '),
            );

            const wantedMatch =
              /Wanted For\s+([\s\S]{3,160}?)(?:Aliases|Reward|Wanted Since|Date of Birth|$)/i.exec(plain);
            const rawCharges = (wantedMatch?.[1] ?? '').trim();
            const charges = rawCharges.length > 0
              ? rawCharges
                  .split(/,\s+(?=[A-Z])/)
                  .map((c) => c.trim())
                  .filter((c) => c.length > 0)
                  .slice(0, 5)
              : ['U.S. Marshals 15 Most Wanted Warrant (Alleged)'];

            // Strip footer/header boilerplate before geo-matching the narrative.
            const narrativeStart = plain.indexOf('Wanted For');
            const narrative = narrativeStart >= 0 ? plain.slice(narrativeStart, narrativeStart + 1800) : plain;
            const anchor = resolveUsMetroAnchor(narrative);
            if (anchor === null) return null;

            const { dLat, dLng } = deterministicCoordOffset(`usms_${entry.slug}`);
            return {
              provider: 'us_marshals_wanted',
              externalId: `usms_${entry.slug.replace(/[^a-zA-Z0-9_-]/g, '_')}`,
              title: `U.S. Marshals Wanted: ${charges[0].slice(0, 72)}`,
              description: `${charges.join(' • ')} — ${anchor.cityName}, ${anchor.stateCode}`,
              address: `U.S. Marshals Federal Warrant • ${anchor.cityName}, ${anchor.stateCode}`,
              placeName: `${anchor.cityName} Metro • U.S. Marshals 15 Most Wanted`,
              placeType: 'public_warrant',
              latitude: anchor.latitude + dLat,
              longitude: anchor.longitude + dLng,
              cityName: anchor.cityName,
              citySlug: anchor.citySlug,
              stateCode: anchor.stateCode,
              occurredAt,
              sourceAgency: 'U.S. Marshals Service (usmarshals.gov)',
              booking: {
                name: fullName,
                bookingPhotoUrl: photoUrl,
                charges,
                bookingDate: now,
                sourceAgency: 'U.S. Marshals Service (usmarshals.gov)',
              },
            };
          } catch {
            return null;
          }
        }),
      );
      for (const rec of settled) {
        if (rec !== null && out.length < limit) out.push(rec);
      }
    }

    return out;
  }
}
