/**
 * Official public government booking, arrest, and wanted-mugshot adapters:
 *  - Oklahoma Office of the Attorney General Most Wanted (`oklahoma.gov`)
 *  - Lee County Sheriff's Office (FL) Public Bookings (`sheriffleefl.org`)
 *  - Socrata Public County Jail / Arrest Logs (Fulton County GA, King County WA, Montgomery County MD)
 */
import { CrimeFeedProvider, RawCrimeRecord } from '../types';
import {
  asArray,
  asRecord,
  defaultFetcher,
  fetchJson,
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
} from './usMetroAnchors';

const DEFAULT_HEADERS: Record<string, string> = {
  Accept: 'application/json',
  'User-Agent': 'CrimeMapsCivicSafety/1.0',
};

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
  limit?: number;
}

const LEE_COUNTY_DEFAULT_URL = 'https://www.sheriffleefl.org/public-api/bookings';

/**
 * Fetches live official county jail bookings from the Lee County Sheriff's
 * Office public JSON API (`https://www.sheriffleefl.org/public-api/bookings`).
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
          // Lee County API returns inline base64 rather than an HTTPS URL; keep null for mobile compatibility.
          bookingPhotoUrl: null,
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
