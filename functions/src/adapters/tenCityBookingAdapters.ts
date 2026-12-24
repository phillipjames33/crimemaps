/**
 * Official 10-City Live Arrest, Police Incident, County Jail Booking & Verified
 * Mugshot Adapters covering ALL 10 Top Hip-Hop Cities:
 *  - `atlanta`      (Atlanta PD ArcGIS + Fulton County Jail Socrata + FBI Atlanta)
 *  - `new_york`     (NYPD Arrests YTD Socrata `uip8-fykc` + FBI New York)
 *  - `chicago`      (Chicago PD Arrests Socrata `ijzp-q8t2` + FBI Chicago)
 *  - `los_angeles`  (LAPD NIBRS Socrata `k7nn-b2ep` + LAPD Arrests `amvf-fr72` + FBI LA)
 *  - `detroit`      (Detroit PD RMS Fast Indexed ArcGIS + FBI Detroit)
 *  - `memphis`      (Memphis PD ArcGIS + CrimeStoppers Memphis & Shelby County Most Wanted + FBI Memphis)
 *  - `houston`      (Houston PD NIBRS Recent Crime MapServer + Texas DPS + FBI Houston)
 *  - `dallas`       (Dallas PD Arrests Socrata `sdr7-6v3j` + Texas DPS + FBI Dallas)
 *  - `miami`        (Miami-Dade Corrections Daily Jail Bookings ArcGIS + FBI Miami)
 *  - `philadelphia` (Philadelphia PD Carto SQL `incidents_part1_part2` + FBI Philadelphia)
 *
 * Strictly lawful public official APIs only (zero CAPTCHA bypass, zero paywalls).
 * Every named arrest/booking/wanted record carries the mandatory Presumed Innocent
 * disclaimer, automatic 45-day `expireAt` TTL, `hasMugshot` flag when a verified
 * photo URL is present, and >24h `occurredAt` FCM bulk-sync recency protection.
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
  readNumber,
  readString,
} from '../utils/json';
import {
  ArcGisCrimeFeedAdapter,
  CrimeFeedAdapter,
  MiamiDadeJailBookingAdapter,
} from './crimeFeedAdapter';
import { FbiWantedAdapter, TOP_10_HIPHOP_FBI_FIELD_OFFICES } from './fbiWantedAdapter';
import { SocrataBookingAdapter, TexasDpsMostWantedAdapter } from './publicBookingAdapters';
import { deterministicCoordOffset } from './usMetroAnchors';

export const TOP_10_HIPHOP_CITY_SLUGS = [
  'atlanta',
  'new_york',
  'chicago',
  'los_angeles',
  'detroit',
  'memphis',
  'houston',
  'dallas',
  'miami',
  'philadelphia',
] as const;

export type Top10HipHopCitySlug = (typeof TOP_10_HIPHOP_CITY_SLUGS)[number];

const JSON_HEADERS: Record<string, string> = {
  Accept: 'application/json',
  'User-Agent': 'CrimeMapsCivicSafety/1.0 (+https://crimemaps-515702.web.app)',
};

const BULK_FCM_GUARD_MS = 26 * 60 * 60 * 1000;
const WARRANT_FCM_GUARD_MS = 48 * 60 * 60 * 1000;

function clampBulkOccurredAt(rawDate: Date, now: Date): Date {
  const maxAllowed = now.getTime() - BULK_FCM_GUARD_MS;
  return new Date(Math.min(rawDate.getTime(), maxAllowed));
}

function inBounds(
  lat: number | null,
  lng: number | null,
  minLat: number,
  maxLat: number,
  minLng: number,
  maxLng: number,
): boolean {
  return (
    lat !== null &&
    lng !== null &&
    Number.isFinite(lat) &&
    Number.isFinite(lng) &&
    lat >= minLat &&
    lat <= maxLat &&
    lng >= minLng &&
    lng <= maxLng
  );
}

function stripHtmlEntities(raw: string): string {
  return raw
    .replace(/<[^>]+>/g, ' ')
    .replace(/&nbsp;/gi, ' ')
    .replace(/&amp;/gi, '&')
    .replace(/&#8217;|&#39;|&apos;/gi, "'")
    .replace(/&#8220;|&#8221;|&quot;/gi, '"')
    .replace(/&#8211;|&#8212;/gi, '-')
    .replace(/\s+/g, ' ')
    .trim();
}

function formatArcGisTimestamp(date: Date): string {
  return date.toISOString().substring(0, 19).replace('T', ' ');
}

function buildSocrataHeaders(appToken?: string): Record<string, string> {
  const headers: Record<string, string> = { ...JSON_HEADERS };
  if (appToken !== undefined && appToken.trim().length > 0) {
    headers['X-App-Token'] = appToken.trim();
  }
  return headers;
}

// ──────────────── 1. New York: NYPD Arrest Data YTD (Socrata) ────────────────

export interface NypdArrestsConfig {
  id: string;
  endpoint?: string;
  limit?: number;
}

const NYPD_ARRESTS_DEFAULT_URL = 'https://data.cityofnewyork.us/resource/uip8-fykc.json';

const NYC_BOROUGH_NAMES: Readonly<Record<string, string>> = {
  B: 'Bronx',
  K: 'Brooklyn',
  M: 'Manhattan',
  Q: 'Queens',
  S: 'Staten Island',
};

const NYC_LAW_CATEGORIES: Readonly<Record<string, string>> = {
  F: 'Felony',
  M: 'Misdemeanor',
  V: 'Violation',
};

/**
 * Fetches official NYPD Year-to-Date Arrest Data from NYC Open Data (`uip8-fykc`).
 * Note: NY Public Officers Law § 89(2)(b)(viii) prohibits bulk local arrestee
 * mugshots/names; NYPD arrests provide exact geocoded borough/precinct/offense
 * pins while FBI New York Field Office provides verified NY wanted mugshots.
 */
export class NypdArrestsSocrataAdapter implements CrimeFeedAdapter {
  readonly provider: CrimeFeedProvider = 'socrata';

  constructor(
    private readonly config: NypdArrestsConfig,
    private readonly appToken?: string,
    private readonly fetcher: HttpFetcher = defaultFetcher,
    private readonly clock: () => Date = () => new Date(),
  ) {}

  get id(): string {
    return this.config.id;
  }

  buildUrl(): string {
    const base = this.config.endpoint ?? NYPD_ARRESTS_DEFAULT_URL;
    const params = new URLSearchParams({
      $limit: String(this.config.limit ?? 60),
      $order: 'arrest_date DESC',
    });
    return `${base}?${params.toString()}`;
  }

  async fetchRecords(_since: Date): Promise<RawCrimeRecord[]> {
    const payload = await fetchJson(this.fetcher, this.buildUrl(), buildSocrataHeaders(this.appToken));
    const rows = asArray(payload).map(asRecord).filter((r): r is JsonRecord => r !== null);
    const now = this.clock();
    const out: RawCrimeRecord[] = [];

    for (const row of rows) {
      const arrestKey = readString(row, 'arrest_key');
      const ofnsDesc = readString(row, 'ofns_desc') ?? readString(row, 'pd_desc');
      const arrestDate = readDate(row, 'arrest_date');
      const lat = readNumber(row, 'latitude') ?? readNumber(row, 'geocoded_column.coordinates.1');
      const lng = readNumber(row, 'longitude') ?? readNumber(row, 'geocoded_column.coordinates.0');
      if (arrestKey === null || ofnsDesc === null || arrestDate === null) continue;
      if (!inBounds(lat, lng, 40.45, 40.95, -74.3, -73.65)) continue;

      const boroCode = (readString(row, 'arrest_boro') ?? '').toUpperCase();
      const boroName = NYC_BOROUGH_NAMES[boroCode] ?? 'New York City';
      const precinct = readString(row, 'arrest_precinct');
      const pdDesc = readString(row, 'pd_desc');
      const lawCat = NYC_LAW_CATEGORIES[(readString(row, 'law_cat_cd') ?? '').toUpperCase()];
      const descParts = [pdDesc, lawCat !== undefined ? `${lawCat} Arrest` : null, precinct !== null ? `Precinct ${precinct}` : null]
        .filter((p): p is string => p !== null && p.length > 0);

      out.push({
        provider: 'socrata',
        externalId: `nypd_${arrestKey}`,
        title: `NYPD Arrest: ${ofnsDesc.slice(0, 72)}`,
        description: descParts.join(' • ') || ofnsDesc,
        address: precinct !== null ? `${boroName} • NYPD Precinct ${precinct}, New York, NY` : `${boroName}, New York, NY`,
        placeName: `${boroName} • NYPD Public Arrest`,
        placeType: 'police_arrest',
        latitude: lat,
        longitude: lng,
        cityName: 'New York',
        citySlug: 'new_york',
        stateCode: 'NY',
        occurredAt: clampBulkOccurredAt(arrestDate, now),
        sourceAgency: 'New York City Police Department (NYPD Open Data)',
        booking: null,
      });
    }
    return out;
  }
}

// ──────────── 2. Los Angeles: LAPD NIBRS (k7nn-b2ep) & Arrests (amvf-fr72) ────────────

export interface LapdSocrataConfig {
  id: string;
  endpoint?: string;
  limit?: number;
}

const LAPD_NIBRS_DEFAULT_URL = 'https://data.lacity.org/resource/k7nn-b2ep.json';
const LAPD_ARRESTS_DEFAULT_URL = 'https://data.lacity.org/resource/amvf-fr72.json';

/**
 * Fetches active 2025–2026 LAPD NIBRS Offenses & Arrest Clearances from the
 * official City of Los Angeles Socrata portal (`k7nn-b2ep`).
 */
export class LapdNibrsSocrataAdapter implements CrimeFeedAdapter {
  readonly provider: CrimeFeedProvider = 'socrata';

  constructor(
    private readonly config: LapdSocrataConfig,
    private readonly appToken?: string,
    private readonly fetcher: HttpFetcher = defaultFetcher,
    private readonly clock: () => Date = () => new Date(),
  ) {}

  get id(): string {
    return this.config.id;
  }

  buildUrl(): string {
    const base = this.config.endpoint ?? LAPD_NIBRS_DEFAULT_URL;
    const params = new URLSearchParams({
      $where: 'hndrdth_lat IS NOT NULL AND hndrdth_lon IS NOT NULL',
      $order: 'date_occ DESC',
      $limit: String(this.config.limit ?? 60),
    });
    return `${base}?${params.toString()}`;
  }

  async fetchRecords(_since: Date): Promise<RawCrimeRecord[]> {
    const payload = await fetchJson(this.fetcher, this.buildUrl(), buildSocrataHeaders(this.appToken));
    const rows = asArray(payload).map(asRecord).filter((r): r is JsonRecord => r !== null);
    const now = this.clock();
    const out: RawCrimeRecord[] = [];

    for (const row of rows) {
      const id = readString(row, 'uniquenibrno') ?? readString(row, 'caseno');
      const rawDesc = readString(row, 'nibr_description');
      const occDate = readDate(row, 'date_occ') ?? readDate(row, 'date_rptd');
      const lat = readNumber(row, 'hndrdth_lat');
      const lng = readNumber(row, 'hndrdth_lon');
      if (id === null || rawDesc === null || occDate === null) continue;
      if (!inBounds(lat, lng, 33.65, 34.4, -118.75, -118.1)) continue;

      const areaName = readString(row, 'area_name') ?? 'Los Angeles';
      const statusDesc = readString(row, 'status_desc');
      const loc = readString(row, 'hndrdth_loc_chk') ?? `${areaName}, Los Angeles, CA`;
      const isArrest = statusDesc !== null && /arrest/i.test(statusDesc);
      const cleanOffense = rawDesc.replace(/\s+/g, ' ').trim();

      out.push({
        provider: 'socrata',
        externalId: `lapd_nibrs_${id}`,
        title: `${isArrest ? 'LAPD Arrest' : 'LAPD Report'}: ${cleanOffense.slice(0, 72)}`,
        description: [cleanOffense, statusDesc, `LAPD ${areaName} Division`]
          .filter((p): p is string => p !== null && p.length > 0)
          .join(' • '),
        address: `${loc}, Los Angeles, CA`,
        placeName: `${areaName} • LAPD Public Safety`,
        placeType: isArrest ? 'police_arrest' : 'street',
        latitude: lat,
        longitude: lng,
        cityName: 'Los Angeles',
        citySlug: 'los_angeles',
        stateCode: 'CA',
        occurredAt: clampBulkOccurredAt(occDate, now),
        sourceAgency: 'Los Angeles Police Department (LAPD NIBRS Open Data)',
        booking: null,
      });
    }
    return out;
  }
}

/**
 * Fetches official LAPD Arrest Data from `data.lacity.org` (`amvf-fr72`).
 */
export class LapdArrestsSocrataAdapter implements CrimeFeedAdapter {
  readonly provider: CrimeFeedProvider = 'socrata';

  constructor(
    private readonly config: LapdSocrataConfig,
    private readonly appToken?: string,
    private readonly fetcher: HttpFetcher = defaultFetcher,
    private readonly clock: () => Date = () => new Date(),
  ) {}

  get id(): string {
    return this.config.id;
  }

  buildUrl(): string {
    const base = this.config.endpoint ?? LAPD_ARRESTS_DEFAULT_URL;
    const params = new URLSearchParams({
      $limit: String(this.config.limit ?? 60),
      $order: 'arst_date DESC',
    });
    return `${base}?${params.toString()}`;
  }

  async fetchRecords(_since: Date): Promise<RawCrimeRecord[]> {
    const payload = await fetchJson(this.fetcher, this.buildUrl(), buildSocrataHeaders(this.appToken));
    const rows = asArray(payload).map(asRecord).filter((r): r is JsonRecord => r !== null);
    const now = this.clock();
    const out: RawCrimeRecord[] = [];

    for (const row of rows) {
      const rptId = readString(row, 'rpt_id');
      const chrgDesc = readString(row, 'chrg_desc') ?? readString(row, 'grp_description');
      const arstDate = readDate(row, 'arst_date');
      const lat = readNumber(row, 'lat') ?? readNumber(row, 'location_1.coordinates.1');
      const lng = readNumber(row, 'lon') ?? readNumber(row, 'location_1.coordinates.0');
      if (rptId === null || chrgDesc === null || arstDate === null) continue;
      if (!inBounds(lat, lng, 33.65, 34.4, -118.75, -118.1)) continue;

      const areaDesc = readString(row, 'area_desc') ?? 'Los Angeles';
      const rawLoc = (readString(row, 'location') ?? `${areaDesc}`).replace(/\s+/g, ' ').trim();
      const bkgLoc = readString(row, 'bkg_location');

      out.push({
        provider: 'socrata',
        externalId: `lapd_arst_${rptId}`,
        title: `LAPD Arrest: ${chrgDesc.slice(0, 72)}`,
        description: [chrgDesc, readString(row, 'grp_description'), bkgLoc]
          .filter((p): p is string => p !== null && p.length > 0)
          .join(' • '),
        address: `${rawLoc}, Los Angeles, CA`,
        placeName: `${areaDesc} • LAPD Arrest Record`,
        placeType: 'police_arrest',
        latitude: lat,
        longitude: lng,
        cityName: 'Los Angeles',
        citySlug: 'los_angeles',
        stateCode: 'CA',
        occurredAt: clampBulkOccurredAt(arstDate, now),
        sourceAgency: 'Los Angeles Police Department (LAPD Arrest Open Data)',
        booking: null,
      });
    }
    return out;
  }
}

// ──────────── 3. Philadelphia: PPD Crime Incidents (Carto SQL API) ────────────

export interface PhiladelphiaCartoConfig {
  id: string;
  endpoint?: string;
  limit?: number;
}

const PHILLY_CARTO_DEFAULT_URL = 'https://phl.carto.com/api/v2/sql';

/**
 * Fetches live Philadelphia Police Department Part 1 & Part 2 crime incidents
 * from OpenDataPhilly's public Carto SQL API (`incidents_part1_part2`).
 */
export class PhiladelphiaCartoCrimeAdapter implements CrimeFeedAdapter {
  readonly provider: CrimeFeedProvider = 'arcgis';

  constructor(
    private readonly config: PhiladelphiaCartoConfig,
    private readonly fetcher: HttpFetcher = defaultFetcher,
    private readonly clock: () => Date = () => new Date(),
  ) {}

  get id(): string {
    return this.config.id;
  }

  buildUrl(): string {
    const base = this.config.endpoint ?? PHILLY_CARTO_DEFAULT_URL;
    const limit = Math.max(1, Math.min(this.config.limit ?? 60, 200));
    const sql =
      'SELECT objectid, dc_dist, dispatch_date_time, dc_key, location_block, text_general_code, point_x, point_y ' +
      'FROM incidents_part1_part2 ' +
      'WHERE dispatch_date_time IS NOT NULL AND point_x IS NOT NULL AND point_y IS NOT NULL ' +
      `ORDER BY dispatch_date_time DESC LIMIT ${limit}`;
    return `${base}?${new URLSearchParams({ q: sql }).toString()}`;
  }

  async fetchRecords(_since: Date): Promise<RawCrimeRecord[]> {
    const payload = asRecord(await fetchJson(this.fetcher, this.buildUrl(), JSON_HEADERS));
    if (payload === null) return [];
    const rows = asArray(payload['rows']).map(asRecord).filter((r): r is JsonRecord => r !== null);
    const now = this.clock();
    const out: RawCrimeRecord[] = [];

    for (const row of rows) {
      const dcKey = readString(row, 'dc_key') ?? readString(row, 'objectid');
      const offense = readString(row, 'text_general_code');
      const dispatchDate = readDate(row, 'dispatch_date_time');
      const lat = readNumber(row, 'point_y');
      const lng = readNumber(row, 'point_x');
      if (dcKey === null || offense === null || dispatchDate === null) continue;
      if (!inBounds(lat, lng, 39.85, 40.16, -75.32, -74.93)) continue;

      const block = readString(row, 'location_block') ?? 'Philadelphia, PA';
      const dist = readString(row, 'dc_dist');

      out.push({
        provider: 'arcgis',
        externalId: `phl_carto_${dcKey}`,
        title: `PPD Incident: ${offense.slice(0, 72)}`,
        description: dist !== null ? `${offense} • Police District ${dist}` : offense,
        address: `${block}, Philadelphia, PA`,
        placeName: dist !== null ? `Philadelphia District ${dist}` : 'Philadelphia, PA',
        placeType: 'street',
        latitude: lat,
        longitude: lng,
        cityName: 'Philadelphia',
        citySlug: 'philadelphia',
        stateCode: 'PA',
        occurredAt: clampBulkOccurredAt(dispatchDate, now),
        sourceAgency: 'Philadelphia Police Department (OpenDataPhilly Carto)',
        booking: null,
      });
    }
    return out;
  }
}

// ──────────── 4. Atlanta: Atlanta PD Open Data (ArcGIS FeatureServer) ────────────

export interface AtlantaPdArcGisConfig {
  id: string;
  layerUrl?: string;
  limit?: number;
}

const ATLANTA_PD_DEFAULT_URL =
  'https://services3.arcgis.com/Et5Qfajgiyosiw4d/arcgis/rest/services/OpenDataWebsite_Crime_view/FeatureServer/0';

/**
 * Fetches live 2026 Atlanta Police Department NIBRS crime incidents from APD's
 * official ArcGIS Open Data FeatureServer, guarding against future-dated rows.
 */
export class AtlantaPdArcGisAdapter implements CrimeFeedAdapter {
  readonly provider: CrimeFeedProvider = 'arcgis';

  constructor(
    private readonly config: AtlantaPdArcGisConfig,
    private readonly fetcher: HttpFetcher = defaultFetcher,
    private readonly clock: () => Date = () => new Date(),
  ) {}

  get id(): string {
    return this.config.id;
  }

  buildUrl(since: Date): string {
    const base = (this.config.layerUrl ?? ATLANTA_PD_DEFAULT_URL).replace(/\/+$/, '');
    const now = this.clock();
    const lookback = new Date(Math.min(since.getTime(), now.getTime() - 14 * 24 * 60 * 60 * 1000));
    const where = `OccurredFromDate >= TIMESTAMP '${formatArcGisTimestamp(lookback)}' AND OccurredFromDate <= TIMESTAMP '${formatArcGisTimestamp(now)}'`;
    const params = new URLSearchParams({
      where,
      orderByFields: 'OccurredFromDate DESC',
      outFields:
        'OBJECTID,IncidentNumber,OccurredFromDate,NIBRS_Offense,NIBRS_Bucket,StreetAddress,Latitude,Longitude,NhoodName',
      resultRecordCount: String(this.config.limit ?? 60),
      f: 'json',
    });
    return `${base}/query?${params.toString()}`;
  }

  async fetchRecords(since: Date): Promise<RawCrimeRecord[]> {
    const payload = asRecord(await fetchJson(this.fetcher, this.buildUrl(since), JSON_HEADERS));
    if (payload === null) return [];
    const now = this.clock();
    const out: RawCrimeRecord[] = [];

    for (const rawFeat of asArray(payload['features'])) {
      const feat = asRecord(rawFeat);
      const attr = feat !== null ? asRecord(feat['attributes']) : null;
      if (attr === null) continue;

      const incNum = readString(attr, 'IncidentNumber') ?? readString(attr, 'OBJECTID');
      const offense = readString(attr, 'NIBRS_Offense') ?? readString(attr, 'NIBRS_Bucket');
      const occDate = readDate(attr, 'OccurredFromDate');
      const lat = readNumber(attr, 'Latitude');
      const lng = readNumber(attr, 'Longitude');
      if (incNum === null || offense === null || occDate === null) continue;
      if (occDate.getTime() > now.getTime() + 24 * 60 * 60 * 1000) continue;
      if (!inBounds(lat, lng, 33.55, 33.95, -84.6, -84.2)) continue;

      const street = readString(attr, 'StreetAddress') ?? 'Atlanta, GA';
      const nhood = readString(attr, 'NhoodName');

      out.push({
        provider: 'arcgis',
        externalId: `apd_${incNum}`,
        title: `APD Report: ${offense.slice(0, 72)}`,
        description: nhood !== null ? `${offense} • ${nhood}` : offense,
        address: `${street}, Atlanta, GA`,
        placeName: nhood ?? 'Atlanta, GA',
        placeType: 'street',
        latitude: lat,
        longitude: lng,
        cityName: 'Atlanta',
        citySlug: 'atlanta',
        stateCode: 'GA',
        occurredAt: clampBulkOccurredAt(occDate, now),
        sourceAgency: 'Atlanta Police Department Open Data',
        booking: null,
      });
    }
    return out;
  }
}

// ──────────── 5. Houston: HPD NIBRS Recent Crime Reports (MapServer) ────────────

export interface HoustonPdNibrsConfig {
  id: string;
  mapServerUrl?: string;
  limitPerLayer?: number;
}

const HOUSTON_HPD_MAPSERVER_DEFAULT =
  'https://mycity2.houstontx.gov/gisweb02/rest/services/HPD/NIBRS_Recent_Crime_Reports/MapServer';

/**
 * Fetches live 30-day rolling Houston Police Department NIBRS offenses across
 * Layer 0 (Crimes Against Persons) and Layer 1 (Crimes Against Property).
 */
export class HoustonPdNibrsArcGisAdapter implements CrimeFeedAdapter {
  readonly provider: CrimeFeedProvider = 'arcgis';

  constructor(
    private readonly config: HoustonPdNibrsConfig,
    private readonly fetcher: HttpFetcher = defaultFetcher,
    private readonly clock: () => Date = () => new Date(),
  ) {}

  get id(): string {
    return this.config.id;
  }

  buildLayerUrl(layerId: number): string {
    const base = (this.config.mapServerUrl ?? HOUSTON_HPD_MAPSERVER_DEFAULT).replace(/\/+$/, '');
    const params = new URLSearchParams({
      where: '1=1',
      orderByFields: 'OCC_DATETIME DESC',
      outFields:
        'OBJECTID,INCIDENT_NUMBER,OCC_DATETIME,NIBRS_DESCR,NIBRS_CATEGORY,BLK_ADDRESS,ST_ADDRESS,SUPER_NEIGHBORHOOD,ZIP_CODE,LATITUDE,LONGITUDE',
      resultRecordCount: String(this.config.limitPerLayer ?? 30),
      f: 'json',
    });
    return `${base}/${layerId}/query?${params.toString()}`;
  }

  async fetchRecords(_since: Date): Promise<RawCrimeRecord[]> {
    const layerIds = [0, 1];
    const settled = await Promise.allSettled(
      layerIds.map((layerId) => fetchJson(this.fetcher, this.buildLayerUrl(layerId), JSON_HEADERS)),
    );

    const now = this.clock();
    const seen = new Set<string>();
    const out: RawCrimeRecord[] = [];

    for (const res of settled) {
      if (res.status !== 'fulfilled') continue;
      const payload = asRecord(res.value);
      if (payload === null) continue;
      for (const rawFeat of asArray(payload['features'])) {
        const feat = asRecord(rawFeat);
        const attr = feat !== null ? asRecord(feat['attributes']) : null;
        if (attr === null) continue;

        const incNum = readString(attr, 'INCIDENT_NUMBER') ?? readString(attr, 'OBJECTID');
        const descr = readString(attr, 'NIBRS_DESCR')?.replace(/\s+/g, ' ').trim() ?? null;
        const occDate = readDate(attr, 'OCC_DATETIME');
        const lat = readNumber(attr, 'LATITUDE');
        const lng = readNumber(attr, 'LONGITUDE');
        if (incNum === null || descr === null || occDate === null) continue;
        if (seen.has(incNum)) continue;
        if (!inBounds(lat, lng, 29.45, 30.15, -95.85, -94.95)) continue;

        seen.add(incNum);
        const addr = readString(attr, 'BLK_ADDRESS') ?? readString(attr, 'ST_ADDRESS') ?? 'Houston, TX';
        const hood = readString(attr, 'SUPER_NEIGHBORHOOD');
        const zip = readString(attr, 'ZIP_CODE') ?? '';

        out.push({
          provider: 'arcgis',
          externalId: `hpd_${incNum}`,
          title: `HPD Report: ${descr.slice(0, 72)}`,
          description: hood !== null ? `${descr} • ${hood}` : descr,
          address: `${addr}, Houston, TX ${zip}`.trim(),
          placeName: hood ?? 'Houston, TX',
          placeType: 'street',
          latitude: lat,
          longitude: lng,
          cityName: 'Houston',
          citySlug: 'houston',
          stateCode: 'TX',
          occurredAt: clampBulkOccurredAt(occDate, now),
          sourceAgency: 'Houston Police Department NIBRS Open Data',
          booking: null,
        });
      }
    }
    return out;
  }
}

// ──────────── 6. Dallas: Dallas PD Police Arrests (Socrata sdr7-6v3j) ────────────

export interface DallasPdArrestsConfig {
  id: string;
  endpoint?: string;
  limit?: number;
}

const DALLAS_PD_ARRESTS_DEFAULT_URL = 'https://www.dallasopendata.com/resource/sdr7-6v3j.json';

const DALLAS_ZIP_COORDS: Readonly<Record<string, { lat: number; lng: number }>> = {
  '75201': { lat: 32.7876, lng: -96.7985 },
  '75202': { lat: 32.7791, lng: -96.8057 },
  '75204': { lat: 32.8012, lng: -96.7875 },
  '75206': { lat: 32.8286, lng: -96.7705 },
  '75207': { lat: 32.7908, lng: -96.8265 },
  '75208': { lat: 32.7495, lng: -96.8355 },
  '75210': { lat: 32.7745, lng: -96.7525 },
  '75211': { lat: 32.7351, lng: -96.8902 },
  '75212': { lat: 32.7785, lng: -96.8752 },
  '75214': { lat: 32.8265, lng: -96.7375 },
  '75215': { lat: 32.7565, lng: -96.7742 },
  '75216': { lat: 32.7075, lng: -96.7985 },
  '75217': { lat: 32.7082, lng: -96.6785 },
  '75219': { lat: 32.8085, lng: -96.8145 },
  '75220': { lat: 32.8665, lng: -96.8705 },
  '75224': { lat: 32.7085, lng: -96.8385 },
  '75226': { lat: 32.7832, lng: -96.7815 },
  '75227': { lat: 32.7652, lng: -96.6885 },
  '75228': { lat: 32.8255, lng: -96.6752 },
  '75230': { lat: 32.9022, lng: -96.7955 },
  '75231': { lat: 32.8805, lng: -96.7485 },
  '75235': { lat: 32.8332, lng: -96.8485 },
  '75237': { lat: 32.6585, lng: -96.8685 },
  '75240': { lat: 32.9365, lng: -96.7885 },
  '75243': { lat: 32.9102, lng: -96.7355 },
};

/**
 * Fetches live daily Dallas Police Department arrests (`sdr7-6v3j`), attaching
 * compliant AllegedOffender records (Presumed Innocent disclaimer + 45-day TTL).
 */
export class DallasPdArrestsSocrataAdapter implements CrimeFeedAdapter {
  readonly provider: CrimeFeedProvider = 'socrata_bookings';

  constructor(
    private readonly config: DallasPdArrestsConfig,
    private readonly appToken?: string,
    private readonly fetcher: HttpFetcher = defaultFetcher,
    private readonly clock: () => Date = () => new Date(),
  ) {}

  get id(): string {
    return this.config.id;
  }

  buildUrl(): string {
    const base = this.config.endpoint ?? DALLAS_PD_ARRESTS_DEFAULT_URL;
    const params = new URLSearchParams({
      $order: 'ararrestdate DESC',
      $limit: String(this.config.limit ?? 60),
    });
    return `${base}?${params.toString()}`;
  }

  async fetchRecords(_since: Date): Promise<RawCrimeRecord[]> {
    const payload = await fetchJson(this.fetcher, this.buildUrl(), buildSocrataHeaders(this.appToken));
    const rows = asArray(payload).map(asRecord).filter((r): r is JsonRecord => r !== null);
    const now = this.clock();
    const out: RawCrimeRecord[] = [];

    for (const row of rows) {
      const arrestNum = readString(row, 'arrestnumber') ?? readString(row, 'incidentnum');
      const arresteeName = readString(row, 'arresteename');
      const bookDate = readDate(row, 'arbkdate') ?? readDate(row, 'ararrestdate');
      if (arrestNum === null || arresteeName === null || bookDate === null) continue;

      const street = readString(row, 'arladdress') ?? 'Dallas, TX';
      const zip = (readString(row, 'arlzip') ?? '').slice(0, 5);
      const action = readString(row, 'araction') ?? 'Public Police Arrest (Alleged)';
      const weapon = readString(row, 'arweapon');
      const charges = [action];
      if (weapon !== null && !/^unarmed$/i.test(weapon)) {
        charges.push(`Weapon Noted: ${weapon}`);
      }

      const anchor = DALLAS_ZIP_COORDS[zip] ?? { lat: 32.7767, lng: -96.797 };
      const { dLat, dLng } = deterministicCoordOffset(`dpd_arst_${arrestNum}`);

      out.push({
        provider: 'socrata_bookings',
        externalId: `dpd_arrest_${arrestNum}`,
        title: `Dallas Arrest: ${action.slice(0, 72)}`,
        description: `${charges.join(' • ')} • ${street}`,
        address: `${street}, Dallas, TX ${zip}`.trim(),
        placeName: `Dallas PD Arrest (${zip || 'Dallas'})`,
        placeType: 'police_arrest',
        latitude: anchor.lat + dLat,
        longitude: anchor.lng + dLng,
        cityName: 'Dallas',
        citySlug: 'dallas',
        stateCode: 'TX',
        occurredAt: clampBulkOccurredAt(bookDate, now),
        sourceAgency: 'Dallas Police Department Arrests Open Data',
        booking: {
          name: arresteeName,
          bookingPhotoUrl: null,
          charges,
          bookingDate: bookDate,
          sourceAgency: 'Dallas Police Department Arrests Open Data',
        },
      });
    }
    return out;
  }
}

// ──────────── 7. Chicago: CPD Arrest-Flagged Incidents (Socrata ijzp-q8t2) ────────────

export interface ChicagoPdArrestsConfig {
  id: string;
  endpoint?: string;
  limit?: number;
}

const CHICAGO_PD_CRIMES_DEFAULT_URL = 'https://data.cityofchicago.org/resource/ijzp-q8t2.json';

/**
 * Fetches live geocoded Chicago Police Department arrest incidents (`arrest=true`)
 * from Chicago Data Portal (`ijzp-q8t2`).
 */
export class ChicagoPdArrestsSocrataAdapter implements CrimeFeedAdapter {
  readonly provider: CrimeFeedProvider = 'socrata';

  constructor(
    private readonly config: ChicagoPdArrestsConfig,
    private readonly appToken?: string,
    private readonly fetcher: HttpFetcher = defaultFetcher,
    private readonly clock: () => Date = () => new Date(),
  ) {}

  get id(): string {
    return this.config.id;
  }

  buildUrl(): string {
    const base = this.config.endpoint ?? CHICAGO_PD_CRIMES_DEFAULT_URL;
    const params = new URLSearchParams({
      $where: 'arrest=true AND latitude IS NOT NULL AND longitude IS NOT NULL',
      $order: 'date DESC',
      $limit: String(this.config.limit ?? 60),
    });
    return `${base}?${params.toString()}`;
  }

  async fetchRecords(_since: Date): Promise<RawCrimeRecord[]> {
    const payload = await fetchJson(this.fetcher, this.buildUrl(), buildSocrataHeaders(this.appToken));
    const rows = asArray(payload).map(asRecord).filter((r): r is JsonRecord => r !== null);
    const now = this.clock();
    const out: RawCrimeRecord[] = [];

    for (const row of rows) {
      const id = readString(row, 'id');
      const primaryType = readString(row, 'primary_type');
      const occDate = readDate(row, 'date');
      const lat = readNumber(row, 'latitude');
      const lng = readNumber(row, 'longitude');
      if (id === null || primaryType === null || occDate === null) continue;
      if (!inBounds(lat, lng, 41.6, 42.06, -87.98, -87.5)) continue;

      const block = readString(row, 'block') ?? 'Chicago, IL';
      const desc = readString(row, 'description');

      out.push({
        provider: 'socrata',
        externalId: `cpd_arrest_${id}`,
        title: `Chicago Arrest: ${primaryType.slice(0, 72)}`,
        description: desc !== null ? `${primaryType} — ${desc}` : primaryType,
        address: `${block}, Chicago, IL`,
        placeName: readString(row, 'location_description') ?? 'Chicago, IL',
        placeType: 'police_arrest',
        latitude: lat,
        longitude: lng,
        cityName: 'Chicago',
        citySlug: 'chicago',
        stateCode: 'IL',
        occurredAt: clampBulkOccurredAt(occDate, now),
        sourceAgency: 'Chicago Police Department Arrests Open Data',
        booking: null,
      });
    }
    return out;
  }
}

// ──────────── 8. Detroit: DPD RMS Incidents (Fast Indexed ArcGIS) ────────────

export interface DetroitPdFastConfig {
  id: string;
  layerUrl?: string;
  limit?: number;
}

const DETROIT_PD_RMS_DEFAULT_URL =
  'https://services2.arcgis.com/qvkbeam7Wirps6zC/arcgis/rest/services/RMS_Crime_Incidents/FeatureServer/0';

/**
 * Queries Detroit PD RMS Crime Incidents using the indexed `incident_year`
 * column + recent timestamp window (avoiding slow unindexed server-side sorts
 * so live sync completes in ~1.5s instead of timing out).
 */
export class DetroitPdFastArcGisAdapter implements CrimeFeedAdapter {
  readonly provider: CrimeFeedProvider = 'arcgis';

  constructor(
    private readonly config: DetroitPdFastConfig,
    private readonly fetcher: HttpFetcher = defaultFetcher,
    private readonly clock: () => Date = () => new Date(),
  ) {}

  get id(): string {
    return this.config.id;
  }

  buildUrl(since: Date): string {
    const base = (this.config.layerUrl ?? DETROIT_PD_RMS_DEFAULT_URL).replace(/\/+$/, '');
    const now = this.clock();
    const year = now.getUTCFullYear();
    const lookback = new Date(Math.max(since.getTime(), now.getTime() - 10 * 24 * 60 * 60 * 1000));
    const where = `incident_year=${year} AND incident_occurred_at >= TIMESTAMP '${formatArcGisTimestamp(lookback)}'`;
    const params = new URLSearchParams({
      where,
      outFields:
        'incident_entry_id,offense_category,offense_description,nearest_intersection,incident_occurred_at,latitude,longitude',
      outSR: '4326',
      resultRecordCount: String(this.config.limit ?? 60),
      f: 'json',
    });
    return `${base}/query?${params.toString()}`;
  }

  async fetchRecords(since: Date): Promise<RawCrimeRecord[]> {
    const payload = asRecord(await fetchJson(this.fetcher, this.buildUrl(since), JSON_HEADERS));
    if (payload === null) return [];
    const now = this.clock();
    const out: RawCrimeRecord[] = [];

    for (const rawFeat of asArray(payload['features'])) {
      const feat = asRecord(rawFeat);
      const attr = feat !== null ? asRecord(feat['attributes']) : null;
      if (attr === null) continue;
      const geom = feat !== null ? asRecord(feat['geometry']) : null;

      const entryId = readString(attr, 'incident_entry_id');
      const category = readString(attr, 'offense_category');
      const occDate = readDate(attr, 'incident_occurred_at');
      const lat = readNumber(attr, 'latitude') ?? (geom !== null ? readNumber(geom, 'y') : null);
      const lng = readNumber(attr, 'longitude') ?? (geom !== null ? readNumber(geom, 'x') : null);
      if (entryId === null || category === null || occDate === null) continue;
      if (!inBounds(lat, lng, 42.2, 42.5, -83.35, -82.88)) continue;

      const intersection = readString(attr, 'nearest_intersection') ?? 'Detroit, MI';
      const desc = readString(attr, 'offense_description')?.replace(/\s+/g, ' ').trim();

      out.push({
        provider: 'arcgis',
        externalId: `dpd_mi_${entryId}`,
        title: `Detroit PD: ${category.slice(0, 72)}`,
        description: desc !== undefined && desc.length > 0 ? desc : category,
        address: `${intersection}, Detroit, MI`,
        placeName: intersection,
        placeType: 'street',
        latitude: lat,
        longitude: lng,
        cityName: 'Detroit',
        citySlug: 'detroit',
        stateCode: 'MI',
        occurredAt: clampBulkOccurredAt(occDate, now),
        sourceAgency: 'Detroit Police Department Open Data',
        booking: null,
      });
    }

    out.sort((a, b) => b.occurredAt.getTime() - a.occurredAt.getTime());
    return out;
  }
}

// ──────────── 9. Memphis: Shelby County / Memphis Most Wanted (Official Mugshots) ────────────

export interface MemphisShelbyWantedConfig {
  id: string;
  endpoint?: string;
  limit?: number;
}

const MEMPHIS_MOST_WANTED_WP_URL = 'https://www.memphismostwanted.org/wp-json/wp/v2/posts';

const MEMPHIS_ZIP_COORDS: Readonly<Record<string, { lat: number; lng: number }>> = {
  '38103': { lat: 35.1495, lng: -90.0525 },
  '38104': { lat: 35.1365, lng: -90.0025 },
  '38105': { lat: 35.1612, lng: -90.0365 },
  '38106': { lat: 35.1055, lng: -90.0445 },
  '38107': { lat: 35.1685, lng: -90.0155 },
  '38108': { lat: 35.1745, lng: -89.9625 },
  '38109': { lat: 35.0605, lng: -90.0725 },
  '38111': { lat: 35.1155, lng: -89.9465 },
  '38112': { lat: 35.1485, lng: -89.9685 },
  '38114': { lat: 35.1075, lng: -89.9885 },
  '38115': { lat: 35.0565, lng: -89.8745 },
  '38116': { lat: 35.0365, lng: -90.0185 },
  '38117': { lat: 35.1165, lng: -89.8855 },
  '38118': { lat: 35.0615, lng: -89.9365 },
  '38122': { lat: 35.1585, lng: -89.9215 },
  '38126': { lat: 35.1305, lng: -90.0465 },
  '38127': { lat: 35.2265, lng: -90.0025 },
  '38128': { lat: 35.2165, lng: -89.9215 },
  '38134': { lat: 35.1985, lng: -89.8585 },
  '38135': { lat: 35.2425, lng: -89.8285 },
  '38141': { lat: 35.0355, lng: -89.8325 },
};

function normalizeMemphisWantedPhotoUrl(rawUrl: string): string | null {
  const trimmed = rawUrl.trim();
  if (/CrimeStoppers|logo|banner|captured|arrested/i.test(trimmed)) return null;
  const upgraded = trimmed.startsWith('http://')
    ? `https://${trimmed.slice('http://'.length)}`
    : trimmed;
  try {
    const parsed = new URL(upgraded);
    const host = parsed.hostname.toLowerCase();
    if (
      parsed.protocol !== 'https:' ||
      (host !== 'www.memphismostwanted.org' && host !== 'memphismostwanted.org')
    ) {
      return null;
    }
    return parsed.toString();
  } catch {
    return null;
  }
}

/**
 * Fetches active Shelby County / Memphis felony warrant mugshots from the
 * official CrimeStoppers of Memphis & Shelby County WordPress REST API
 * (`memphismostwanted.org/wp-json/wp/v2/posts`).
 */
export class MemphisShelbyWantedAdapter implements CrimeFeedAdapter {
  readonly provider: CrimeFeedProvider = 'tbi_wanted';

  constructor(
    private readonly config: MemphisShelbyWantedConfig,
    private readonly fetcher: HttpFetcher = defaultFetcher,
    private readonly clock: () => Date = () => new Date(),
  ) {}

  get id(): string {
    return this.config.id;
  }

  buildUrl(): string {
    const base = this.config.endpoint ?? MEMPHIS_MOST_WANTED_WP_URL;
    return `${base}?per_page=3`;
  }

  async fetchRecords(_since: Date): Promise<RawCrimeRecord[]> {
    const payload = await fetchJson(this.fetcher, this.buildUrl(), JSON_HEADERS);
    const posts = asArray(payload).map(asRecord).filter((r): r is JsonRecord => r !== null);
    const limit = this.config.limit ?? 25;
    const now = this.clock();
    const occurredAt = new Date(now.getTime() - WARRANT_FCM_GUARD_MS);
    const seen = new Set<string>();
    const out: RawCrimeRecord[] = [];

    for (const post of posts) {
      if (out.length >= limit) break;
      const contentObj = asRecord(post['content']);
      const html = contentObj !== null ? readString(contentObj, 'rendered') ?? '' : '';
      if (html.length === 0) continue;

      const blocks = html.split(/<hr\s*\/?>/i);
      for (const block of blocks) {
        if (out.length >= limit) break;
        if (/\b(?:CAPTURED|IN CUSTODY)\b/i.test(block)) continue;

        const imgMatch = /<img[^>]+src="([^"]+\.(?:jpg|jpeg|png))"/i.exec(block);
        if (imgMatch === null) continue;
        const photoUrl = normalizeMemphisWantedPhotoUrl(imgMatch[1]);
        if (photoUrl === null) continue;

        const strongMatches = [...block.matchAll(/<(?:strong|b)>([\s\S]*?)<\/(?:strong|b)>/gi)]
          .map((m) => stripHtmlEntities(m[1]))
          .filter((s) => s.length > 0 && !/active warrants in shelby county/i.test(s));

        const fullName = strongMatches[0];
        if (fullName === undefined || fullName.length < 3) continue;

        const plain = stripHtmlEntities(block);
        const wantedMatch =
          /Wanted\s+for\s+([\s\S]{3,180}?)(?:Last Known Address:|Warrant\s*#|$)/i.exec(plain);
        const rawCharges = (wantedMatch?.[1] ?? strongMatches[1] ?? '').trim();
        const charges =
          rawCharges.length > 0
            ? rawCharges
                .split(/,\s+(?=[A-Z0-9])/)
                .map((c) => c.trim())
                .filter((c) => c.length > 1)
                .slice(0, 5)
            : ['Shelby County Active Warrant (Alleged)'];
        if (charges.length === 0) charges.push('Shelby County Active Warrant (Alleged)');

        const addrMatch = /Last Known Address:\s*([\s\S]{3,100}?)(?:Warrant\s*#|$)/i.exec(plain);
        const rawAddress = (addrMatch?.[1] ?? 'Memphis, TN').trim();
        const warrantMatch = /Warrant\s*#\s*([A-Za-z0-9_-]+)/i.exec(plain);
        const warrantId = warrantMatch?.[1] ?? null;

        const dedupeKey = (warrantId ?? fullName).toLowerCase().replace(/[^a-z0-9]+/g, '_');
        if (seen.has(dedupeKey)) continue;
        seen.add(dedupeKey);

        const zipMatch = /\b(381\d{2})\b/.exec(rawAddress);
        const anchor = (zipMatch !== null ? MEMPHIS_ZIP_COORDS[zipMatch[1]] : undefined) ?? {
          lat: 35.1495,
          lng: -90.049,
        };
        const { dLat, dLng } = deterministicCoordOffset(`shelby_wanted_${dedupeKey}`);

        out.push({
          provider: 'tbi_wanted',
          externalId: `shelby_wanted_${dedupeKey}`,
          title: `Memphis Warrant: ${charges[0].slice(0, 72)}`,
          description: `${charges.join(' • ')}${warrantId !== null ? ` • Warrant #${warrantId}` : ''}`,
          address: rawAddress.includes('Memphis') ? rawAddress : `${rawAddress}, Memphis, TN`,
          placeName: 'Memphis / Shelby County Active Warrant',
          placeType: 'public_warrant',
          latitude: anchor.lat + dLat,
          longitude: anchor.lng + dLng,
          cityName: 'Memphis',
          citySlug: 'memphis',
          stateCode: 'TN',
          occurredAt,
          sourceAgency: 'CrimeStoppers of Memphis & Shelby County (memphismostwanted.org)',
          booking: {
            name: fullName,
            bookingPhotoUrl: photoUrl,
            charges,
            bookingDate: now,
            sourceAgency: 'CrimeStoppers of Memphis & Shelby County (memphismostwanted.org)',
          },
        });
      }
    }

    return out;
  }
}

// ──────────── 10-City Curated Live Adapter Factory ────────────

export interface TenCityAdaptersOptions {
  fetcher?: HttpFetcher;
  clock?: () => Date;
  socrataAppToken?: string;
  /** Polite FBI delay in ms (default: 120; pass 0 in tests). */
  fbiRequestDelayMs?: number;
}

/**
 * Builds the full curated 10-City live arrest, booking, and official mugshot
 * adapter set covering ALL 10 Top Hip-Hop Cities (`atlanta`, `new_york`,
 * `chicago`, `los_angeles`, `detroit`, `memphis`, `houston`, `dallas`,
 * `miami`, `philadelphia`).
 */
export function createTenCityCrimeAdapters(
  options: TenCityAdaptersOptions = {},
): CrimeFeedAdapter[] {
  const fetcher = options.fetcher ?? defaultFetcher;
  const clock = options.clock ?? (() => new Date());
  const appToken = options.socrataAppToken;

  return [
    // Official FBI Wanted Mugshots across ALL 10 Top Hip-Hop Field Offices
    new FbiWantedAdapter(
      {
        id: 'fbi_wanted_top10_cities',
        pages: 0,
        priorityFieldOffices: TOP_10_HIPHOP_FBI_FIELD_OFFICES,
        officePageSize: 20,
        limit: 220,
        requestDelayMs: options.fbiRequestDelayMs ?? 120,
        maxDurationMs: 6500,
      },
      fetcher,
      clock,
    ),
    // Official Memphis / Shelby County Warrant Mugshots
    new MemphisShelbyWantedAdapter(
      { id: 'memphis_shelby_most_wanted', limit: 25 },
      fetcher,
      clock,
    ),
    // Official Texas DPS Most Wanted Mugshots (Houston + Dallas + Austin)
    new TexasDpsMostWantedAdapter(
      { id: 'texas_dps_most_wanted', limit: 65 },
      fetcher,
      clock,
    ),
    // 1. New York — NYPD Arrest Data YTD (Socrata)
    new NypdArrestsSocrataAdapter(
      { id: 'nypd_arrests_ytd', limit: 60 },
      appToken,
      fetcher,
      clock,
    ),
    // 2. Los Angeles — LAPD NIBRS Offenses & Arrest Clearances (Socrata k7nn-b2ep)
    new LapdNibrsSocrataAdapter(
      { id: 'lapd_nibrs_socrata', limit: 60 },
      appToken,
      fetcher,
      clock,
    ),
    // 3. Philadelphia — PPD Crime Incidents (Carto SQL)
    new PhiladelphiaCartoCrimeAdapter(
      { id: 'philly_pd_carto', limit: 60 },
      fetcher,
      clock,
    ),
    // 4a. Atlanta — Atlanta PD Open Data (ArcGIS)
    new AtlantaPdArcGisAdapter(
      { id: 'atlanta_pd_arcgis', limit: 60 },
      fetcher,
      clock,
    ),
    // 4b. Atlanta — Fulton County Sheriff Daily Jail Roster (Socrata)
    new SocrataBookingAdapter(
      {
        id: 'fulton_county_ga_bookings',
        domain: 'sharefulton.fultoncountyga.gov',
        datasetId: '3vfv-9mmr',
        cityName: 'Atlanta',
        citySlug: 'atlanta',
        stateCode: 'GA',
        latitude: 33.749,
        longitude: -84.388,
        sourceAgency: "Fulton County Sheriff's Office Jail Roster",
        limit: 60,
        fieldMap: {
          id: 'bookingnbr',
          fullName: 'name',
          bookingDate: 'bookingdate',
        },
      },
      appToken,
      fetcher,
      clock,
    ),
    // 5. Houston — Houston PD NIBRS Recent Crime Reports (MapServer 0 & 1)
    new HoustonPdNibrsArcGisAdapter(
      { id: 'houston_pd_nibrs_arcgis', limitPerLayer: 30 },
      fetcher,
      clock,
    ),
    // 6. Dallas — Dallas PD Police Arrests (Socrata sdr7-6v3j)
    new DallasPdArrestsSocrataAdapter(
      { id: 'dallas_pd_arrests_socrata', limit: 60 },
      appToken,
      fetcher,
      clock,
    ),
    // 7. Chicago — Chicago PD Arrest-Flagged Incidents (Socrata ijzp-q8t2)
    new ChicagoPdArrestsSocrataAdapter(
      { id: 'chicago_pd_arrests_socrata', limit: 60 },
      appToken,
      fetcher,
      clock,
    ),
    // 8. Detroit — Detroit PD RMS Incidents (Fast Indexed ArcGIS)
    new DetroitPdFastArcGisAdapter(
      { id: 'detroit_pd_fast_arcgis', limit: 60 },
      fetcher,
      clock,
    ),
    // 9. Memphis — Memphis PD Public Safety Incidents (ArcGIS)
    new ArcGisCrimeFeedAdapter(
      {
        id: 'memphis_pd_arcgis',
        layerUrl:
          'https://services2.arcgis.com/saWmpKJIUAjyyNVc/arcgis/rest/services/MPD_Public_Safety_Incidents/FeatureServer/0',
        cityName: 'Memphis',
        stateCode: 'TN',
        sourceAgency: 'Memphis Police Department Open Data',
        limit: 60,
        fieldMap: {
          id: 'Crime_ID',
          title: 'UCR_Category',
          description: 'UCR_Description',
          address: 'Street_Address',
          occurredAt: 'Offense_Datetime',
          latitude: 'Latitude',
          longitude: 'Longitude',
        },
      },
      undefined,
      fetcher,
    ),
    // 10. Miami — Miami-Dade Corrections Daily Jail Bookings (ArcGIS)
    new MiamiDadeJailBookingAdapter(
      { id: 'miami_dade_jail_arcgis', limit: 60 },
      fetcher,
      clock,
    ),
  ];
}
