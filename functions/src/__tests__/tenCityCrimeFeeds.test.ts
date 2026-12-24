import {
  FbiWantedAdapter,
  TOP_10_FBI_OFFICE_CITY_ANCHORS,
  TOP_10_HIPHOP_FBI_FIELD_OFFICES,
} from '../adapters/fbiWantedAdapter';
import {
  AtlantaPdArcGisAdapter,
  ChicagoPdArrestsSocrataAdapter,
  createTenCityCrimeAdapters,
  DallasPdArrestsSocrataAdapter,
  DetroitPdFastArcGisAdapter,
  HoustonPdNibrsArcGisAdapter,
  LapdArrestsSocrataAdapter,
  LapdNibrsSocrataAdapter,
  MemphisShelbyWantedAdapter,
  NypdArrestsSocrataAdapter,
  PhiladelphiaCartoCrimeAdapter,
  TOP_10_HIPHOP_CITY_SLUGS,
} from '../adapters/tenCityBookingAdapters';
import { CrimeFeedAdapter } from '../adapters/crimeFeedAdapter';
import { normalizeCrimeRecord, runIngestCrimeFeeds } from '../handlers/ingestCrimeFeeds';
import {
  BinaryFetcher,
  isAllowedMugshotImageUrl,
  ProxyResponseLike,
  runMugshotPhotoProxy,
} from '../handlers/mugshotPhotoProxy';
import { runSubmitMugshotRemoval } from '../handlers/submitMugshotRemoval';
import { PRESUMED_INNOCENT_DISCLAIMER, REDACTED_OFFENDER_NAME } from '../utils/compliance';
import { HttpFetcher } from '../utils/json';
import { InMemoryFirestore } from './mockFirestore';

const FORTY_FIVE_DAYS_MS = 45 * 24 * 60 * 60 * 1000;
const TWENTY_FOUR_HOURS_MS = 24 * 60 * 60 * 1000;
const FIXED_NOW = new Date('2026-12-24T18:00:00.000Z');
const FIXED_SINCE = new Date('2026-12-10T00:00:00.000Z');

const silentLogger = {
  info: jest.fn(),
  warn: jest.fn(),
  error: jest.fn(),
};

function makeJsonFetcher(body: unknown, status = 200): HttpFetcher {
  return async () => ({
    ok: status >= 200 && status < 300,
    status,
    json: async () => body,
    text: async () => (typeof body === 'string' ? body : JSON.stringify(body)),
  });
}

describe('FbiWantedAdapter — ALL 10 Top Hip-Hop FBI Field Offices', () => {
  test('queries all 10 exact FBI field offices, spreads pins deterministically, and enforces compliance', async () => {
    const requestedUrls: string[] = [];
    const fetcher: HttpFetcher = async (url) => {
      requestedUrls.push(url);
      const parsed = new URL(url);
      const office = parsed.searchParams.get('field_offices') ?? 'unknown';
      return {
        ok: true,
        status: 200,
        json: async () => ({
          items: [
            {
              uid: `uid-${office}-a`,
              title: `SAMPLE FUGITIVE ${office.toUpperCase()} ONE`,
              field_offices: [office],
              subjects: ['Violent Crime - Murders'],
              poster_classification: 'default',
              caution: `<p>Wanted in ${office} metro area for alleged felony offenses.</p>`,
              images: [
                {
                  large: `https://www.fbi.gov/wanted/${office}-a/@@images/image/large`,
                  thumb: `https://www.fbi.gov/wanted/${office}-a/@@images/image/thumb`,
                },
              ],
            },
            {
              uid: `uid-${office}-b`,
              title: `SAMPLE FUGITIVE ${office.toUpperCase()} TWO`,
              field_offices: [office],
              subjects: ['Criminal Enterprise Investigations'],
              poster_classification: 'default',
              description: `Armed Robbery\r\n${office}`,
              images: [
                {
                  large: `https://www.fbi.gov/wanted/${office}-b/@@images/image/large`,
                },
              ],
            },
          ],
        }),
      };
    };

    const adapter = new FbiWantedAdapter(
      {
        id: 'fbi_wanted_top10_cities',
        pages: 0,
        priorityFieldOffices: TOP_10_HIPHOP_FBI_FIELD_OFFICES,
        officePageSize: 20,
        requestDelayMs: 0,
      },
      fetcher,
      () => FIXED_NOW,
    );

    const records = await adapter.fetchRecords(FIXED_SINCE);
    expect(requestedUrls).toHaveLength(10);
    for (const office of TOP_10_HIPHOP_FBI_FIELD_OFFICES) {
      expect(requestedUrls).toContain(
        `https://api.fbi.gov/wanted/v1/list?field_offices=${office}&pageSize=20`,
      );
    }

    expect(records).toHaveLength(20);
    const byCity = new Map<string, typeof records>();
    for (const rec of records) {
      const normalized = normalizeCrimeRecord(rec, FIXED_NOW);
      expect(normalized).not.toBeNull();
      expect(normalized?.hasMugshot).toBe(true);
      expect(normalized?.allegedOffender?.disclaimer).toBe(PRESUMED_INNOCENT_DISCLAIMER);
      expect(normalized?.allegedOffender?.bookingPhotoUrl).toMatch(/^https:\/\/www\.fbi\.gov\//);
      expect(normalized?.sourceAgency).toBe(`FBI ${normalized?.cityName} Field Office`);
      expect(
        (normalized?.expireAt?.getTime() ?? 0) -
          (normalized?.allegedOffender?.bookingDate.getTime() ?? 0),
      ).toBe(FORTY_FIVE_DAYS_MS);
      expect(FIXED_NOW.getTime() - rec.occurredAt.getTime()).toBeGreaterThan(TWENTY_FOUR_HOURS_MS);

      const list = byCity.get(rec.citySlug ?? '') ?? [];
      list.push(rec);
      byCity.set(rec.citySlug ?? '', list);
    }

    for (const slug of TOP_10_HIPHOP_CITY_SLUGS) {
      const cityRecords = byCity.get(slug);
      expect(cityRecords).toHaveLength(2);
      // Pins in the same city must spread deterministically and never stack on 1 pixel.
      const [first, second] = cityRecords!;
      expect(
        first.latitude !== second.latitude || first.longitude !== second.longitude,
      ).toBe(true);
    }

    // Verify exact anchor state codes match Top 10 expectations.
    expect(TOP_10_FBI_OFFICE_CITY_ANCHORS.philadelphia.stateCode).toBe('PA');
    expect(TOP_10_FBI_OFFICE_CITY_ANCHORS.newyork.citySlug).toBe('new_york');
  });
});

describe('10-City Official Arrest, Crime, Booking & Mugshot Adapters', () => {
  test('NypdArrestsSocrataAdapter maps NYPD uip8-fykc boroughs/precincts and skips out-of-bounds coords', async () => {
    const adapter = new NypdArrestsSocrataAdapter(
      { id: 'nypd_arrests_ytd', limit: 10 },
      undefined,
      makeJsonFetcher([
        {
          arrest_key: '332067061',
          arrest_date: '2026-09-30T00:00:00.000',
          ofns_desc: 'ASSAULT 3 & RELATED OFFENSES',
          pd_desc: 'ASSAULT 3',
          law_cat_cd: 'M',
          arrest_boro: 'K',
          arrest_precinct: '81',
          latitude: '40.696846',
          longitude: '-73.936508',
        },
        {
          arrest_key: '332067999',
          arrest_date: '2026-09-30T00:00:00.000',
          ofns_desc: 'ROBBERY',
          latitude: '0',
          longitude: '0',
        },
      ]),
      () => FIXED_NOW,
    );

    expect(adapter.buildUrl()).toContain('data.cityofnewyork.us/resource/uip8-fykc.json');
    const records = await adapter.fetchRecords(FIXED_SINCE);
    expect(records).toHaveLength(1);
    expect(records[0].citySlug).toBe('new_york');
    expect(records[0].stateCode).toBe('NY');
    expect(records[0].address).toContain('Brooklyn');
    expect(records[0].address).toContain('Precinct 81');
    expect(records[0].latitude).toBeCloseTo(40.696846);
  });

  test('LapdNibrsSocrataAdapter (k7nn-b2ep) and LapdArrestsSocrataAdapter (amvf-fr72) map LA records and skip (0,0)', async () => {
    const nibrs = new LapdNibrsSocrataAdapter(
      { id: 'lapd_nibrs_socrata', limit: 10 },
      undefined,
      makeJsonFetcher([
        {
          uniquenibrno: '26240651_120_0',
          date_occ: '2026-12-12T00:00:00.000',
          area_name: 'Central             ',
          nibr_description: '211 - PC - F - Robbery - 120',
          status_desc: 'Cleared by Arrest',
          hndrdth_loc_chk: 'San Pedro St & 6th St',
          hndrdth_lat: '34.0423',
          hndrdth_lon: '-118.2453',
        },
        {
          uniquenibrno: '26240652_000_0',
          date_occ: '2026-12-12T00:00:00.000',
          nibr_description: 'Redacted Location',
          hndrdth_lat: '0',
          hndrdth_lon: '0',
        },
      ]),
      () => FIXED_NOW,
    );

    const nibrsRecords = await nibrs.fetchRecords(FIXED_SINCE);
    expect(nibrsRecords).toHaveLength(1);
    expect(nibrsRecords[0].citySlug).toBe('los_angeles');
    expect(nibrsRecords[0].stateCode).toBe('CA');
    expect(nibrsRecords[0].title).toContain('LAPD Arrest:');
    expect(nibrsRecords[0].latitude).toBeCloseTo(34.0423);

    const arrests = new LapdArrestsSocrataAdapter(
      { id: 'lapd_arrests_socrata', limit: 10 },
      undefined,
      makeJsonFetcher([
        {
          rpt_id: '6953554',
          arst_date: '2025-06-25T00:00:00.000',
          area_desc: 'Van Nuys',
          grp_description: 'Larceny',
          chrg_desc: 'GRAND THEFT MONEY/PROPERTY > $400',
          location: '5700 N  SEPULVEDA BL',
          lat: '34.174',
          lon: '-118.4661',
          bkg_location: 'VALLEY - JAIL DIV',
        },
      ]),
      () => FIXED_NOW,
    );
    const arrestRecords = await arrests.fetchRecords(FIXED_SINCE);
    expect(arrestRecords).toHaveLength(1);
    expect(arrestRecords[0].citySlug).toBe('los_angeles');
    expect(arrestRecords[0].stateCode).toBe('CA');
  });

  test('PhiladelphiaCartoCrimeAdapter queries incidents_part1_part2 with NOT NULL guards', async () => {
    const adapter = new PhiladelphiaCartoCrimeAdapter(
      { id: 'philly_pd_carto', limit: 20 },
      makeJsonFetcher({
        rows: [
          {
            objectid: 197033,
            dc_dist: '35',
            dispatch_date_time: '2026-12-24T04:48:00Z',
            dc_key: 202635099688,
            location_block: '6100 BLOCK N BROAD ST',
            text_general_code: 'Aggravated Assault No Firearm',
            point_x: -75.14222587,
            point_y: 40.04663797,
          },
          {
            objectid: 197034,
            dispatch_date_time: null,
            point_x: null,
            point_y: null,
          },
        ],
      }),
      () => FIXED_NOW,
    );

    const url = adapter.buildUrl();
    expect(url).toContain('phl.carto.com/api/v2/sql');
    expect(new URL(url).searchParams.get('q')).toContain('dispatch_date_time IS NOT NULL');

    const records = await adapter.fetchRecords(FIXED_SINCE);
    expect(records).toHaveLength(1);
    expect(records[0].citySlug).toBe('philadelphia');
    expect(records[0].stateCode).toBe('PA');
    expect(records[0].latitude).toBeCloseTo(40.04663797);
    expect(records[0].longitude).toBeCloseTo(-75.14222587);
    expect(FIXED_NOW.getTime() - records[0].occurredAt.getTime()).toBeGreaterThan(
      TWENTY_FOUR_HOURS_MS,
    );
  });

  test('AtlantaPdArcGisAdapter filters out future-dated rows and maps valid APD incidents', async () => {
    const adapter = new AtlantaPdArcGisAdapter(
      { id: 'atlanta_pd_arcgis', limit: 20 },
      makeJsonFetcher({
        features: [
          {
            attributes: {
              OBJECTID: 245709524,
              IncidentNumber: '263570141',
              OccurredFromDate: new Date('2026-12-23T06:30:00.000Z').getTime(),
              NIBRS_Offense: 'Motor Vehicle Theft',
              StreetAddress: '1026 SAINT CHARLES AVE NE',
              Latitude: 33.775696,
              Longitude: -84.353919,
              NhoodName: 'Virginia Highland',
            },
          },
          {
            attributes: {
              OBJECTID: 999,
              IncidentNumber: 'BAD_2124',
              OccurredFromDate: new Date('2124-11-11T04:00:00.000Z').getTime(),
              NIBRS_Offense: 'Bad Future Row',
              Latitude: 33.77,
              Longitude: -84.38,
            },
          },
        ],
      }),
      () => FIXED_NOW,
    );

    const records = await adapter.fetchRecords(FIXED_SINCE);
    expect(records).toHaveLength(1);
    expect(records[0].citySlug).toBe('atlanta');
    expect(records[0].stateCode).toBe('GA');
    expect(records[0].placeName).toBe('Virginia Highland');
  });

  test('HoustonPdNibrsArcGisAdapter merges Layer 0 & Layer 1 and deduplicates incidents', async () => {
    const fetcher: HttpFetcher = async (url) => ({
      ok: true,
      status: 200,
      json: async () => ({
        features: url.includes('/MapServer/0/')
          ? [
              {
                attributes: {
                  OBJECTID: 10459,
                  INCIDENT_NUMBER: 'HX2026730330326',
                  OCC_DATETIME: new Date('2026-12-23T04:00:00.000Z').getTime(),
                  NIBRS_DESCR: 'AGGRAVATED ASSAULT   ',
                  BLK_ADDRESS: '5900 BLK OF E N SAM HOUSTON PKWY',
                  SUPER_NEIGHBORHOOD: 'IAH / AIRPORT AREA',
                  ZIP_CODE: '77396',
                  LATITUDE: 29.937947,
                  LONGITUDE: -95.30003,
                },
              },
            ]
          : [
              {
                attributes: {
                  OBJECTID: 10458,
                  INCIDENT_NUMBER: 'HX2026730329326',
                  OCC_DATETIME: new Date('2026-12-23T04:00:00.000Z').getTime(),
                  NIBRS_DESCR: 'AGG ROBBERY (DEADLY WEAPON)',
                  BLK_ADDRESS: '4700 BLK OF ARLINGTON ST',
                  ZIP_CODE: '77022',
                  LATITUDE: 29.834059,
                  LONGITUDE: -95.394469,
                },
              },
            ],
      }),
    });

    const adapter = new HoustonPdNibrsArcGisAdapter(
      { id: 'houston_pd_nibrs_arcgis', limitPerLayer: 10 },
      fetcher,
      () => FIXED_NOW,
    );
    const records = await adapter.fetchRecords(FIXED_SINCE);
    expect(records).toHaveLength(2);
    expect(records.every((r) => r.citySlug === 'houston' && r.stateCode === 'TX')).toBe(true);
  });

  test('DallasPdArrestsSocrataAdapter, ChicagoPdArrestsSocrataAdapter, and DetroitPdFastArcGisAdapter produce valid compliant records', async () => {
    const dallas = new DallasPdArrestsSocrataAdapter(
      { id: 'dallas_pd_arrests_socrata', limit: 10 },
      undefined,
      makeJsonFetcher([
        {
          arrestnumber: '26-039796',
          ararrestdate: '2026-12-24T00:00:00.000',
          arbkdate: '2026-12-24T01:58:38.000',
          arresteename: 'SAMPLE, DALLAS ARRESTEE',
          arladdress: '8008 HERB KELLEHER WAY',
          arlzip: '75235',
          araction: 'Arrested - Lew Sterrett',
          arweapon: 'Unarmed',
        },
      ]),
      () => FIXED_NOW,
    );
    const dallasRecords = await dallas.fetchRecords(FIXED_SINCE);
    expect(dallasRecords).toHaveLength(1);
    const normDallas = normalizeCrimeRecord(dallasRecords[0], FIXED_NOW);
    expect(normDallas?.citySlug).toBe('dallas');
    expect(normDallas?.stateCode).toBe('TX');
    expect(normDallas?.allegedOffender?.disclaimer).toBe(PRESUMED_INNOCENT_DISCLAIMER);
    expect(normDallas?.expireAt).not.toBeNull();

    const chicago = new ChicagoPdArrestsSocrataAdapter(
      { id: 'chicago_pd_arrests_socrata', limit: 10 },
      undefined,
      makeJsonFetcher([
        {
          id: '14418839',
          date: '2026-12-15T23:34:00.000',
          block: '054XX S ARCHER AVE',
          primary_type: 'BATTERY',
          description: 'AGGRAVATED BATTERY',
          location_description: 'STREET',
          latitude: '41.798543352',
          longitude: '-87.743750229',
        },
      ]),
      () => FIXED_NOW,
    );
    expect(chicago.buildUrl()).toContain('arrest%3Dtrue');
    const chicagoRecords = await chicago.fetchRecords(FIXED_SINCE);
    expect(chicagoRecords).toHaveLength(1);
    expect(chicagoRecords[0].citySlug).toBe('chicago');
    expect(chicagoRecords[0].stateCode).toBe('IL');

    const detroit = new DetroitPdFastArcGisAdapter(
      { id: 'detroit_pd_fast_arcgis', limit: 10 },
      makeJsonFetcher({
        features: [
          {
            attributes: {
              incident_entry_id: '1531442-5422',
              offense_category: 'ASSAULT',
              offense_description: 'FELONIOUS ASSAULT',
              nearest_intersection: 'Woodward Ave & W 7 Mile Rd',
              incident_occurred_at: new Date('2026-12-24T03:11:00.000Z').getTime(),
              latitude: 42.432107,
              longitude: -83.115194,
            },
          },
        ],
      }),
      () => FIXED_NOW,
    );
    expect(detroit.buildUrl(FIXED_SINCE)).toContain('incident_year%3D2026');
    const detroitRecords = await detroit.fetchRecords(FIXED_SINCE);
    expect(detroitRecords).toHaveLength(1);
    expect(detroitRecords[0].citySlug).toBe('detroit');
    expect(detroitRecords[0].stateCode).toBe('MI');
  });

  test('MemphisShelbyWantedAdapter extracts HTTPS official mugshots, skips captured entries, and enforces 45-day TTL', async () => {
    const wpPosts = [
      {
        id: 4675,
        date: '2026-11-20T19:07:15',
        content: {
          rendered: `
            <h3><b>These fugitives had active warrants in Shelby County, Tennessee as of November 19, 2026.</b></h3>
            <p><img src="http://www.memphismostwanted.org/wp-content/uploads/2026/12/Sample-One-240x300.jpg" /></p>
            <p><strong>Sample Memphis Subject</strong> DOB 09/12/1997<br />
            Wanted for <strong>Aggravated Assault, Robbery</strong><br />
            Last Known Address: 1045 Mullins Station Memphis Tennessee 38134<br />
            Warrant #26015485</p>
            <hr />
            <p><img src="http://www.memphismostwanted.org/wp-content/uploads/2026/12/Captured-Two-240x300.jpg" /></p>
            <p><strong>Captured Person</strong> CAPTURED<br />
            Wanted for <strong>Theft</strong></p>
          `,
        },
      },
    ];

    const adapter = new MemphisShelbyWantedAdapter(
      { id: 'memphis_shelby_most_wanted', limit: 10 },
      makeJsonFetcher(wpPosts),
      () => FIXED_NOW,
    );
    const records = await adapter.fetchRecords(FIXED_SINCE);
    expect(records).toHaveLength(1);

    const normalized = normalizeCrimeRecord(records[0], FIXED_NOW);
    expect(normalized).not.toBeNull();
    expect(normalized?.citySlug).toBe('memphis');
    expect(normalized?.stateCode).toBe('TN');
    expect(normalized?.hasMugshot).toBe(true);
    expect(normalized?.allegedOffender?.bookingPhotoUrl).toBe(
      'https://www.memphismostwanted.org/wp-content/uploads/2026/12/Sample-One-240x300.jpg',
    );
    expect(normalized?.allegedOffender?.charges).toEqual(['Aggravated Assault', 'Robbery']);
    expect(normalized?.allegedOffender?.disclaimer).toBe(PRESUMED_INNOCENT_DISCLAIMER);
    expect(
      (normalized?.expireAt?.getTime() ?? 0) -
        (normalized?.allegedOffender?.bookingDate.getTime() ?? 0),
    ).toBe(FORTY_FIVE_DAYS_MS);
  });
});

describe('runIngestCrimeFeeds — 10-City End-to-End, Redaction Preservation & Resilience', () => {
  function buildMockedTenCityFetcher(): HttpFetcher {
    return async (url) => {
      if (url.includes('api.fbi.gov/wanted/v1/list')) {
        const office = new URL(url).searchParams.get('field_offices') ?? 'atlanta';
        return {
          ok: true,
          status: 200,
          json: async () => ({
            items: [
              {
                uid: `fbi-10c-${office}`,
                title: `TEST WANTED ${office.toUpperCase()}`,
                field_offices: [office],
                subjects: ['Violent Crime'],
                poster_classification: 'default',
                images: [{ large: `https://www.fbi.gov/wanted/${office}/@@images/image/large` }],
              },
            ],
          }),
        };
      }
      if (url.includes('memphismostwanted.org')) {
        return {
          ok: true,
          status: 200,
          json: async () => [
            {
              content: {
                rendered:
                  '<p><img src="http://www.memphismostwanted.org/wp-content/uploads/2026/12/Mem-Sample.jpg" /></p>' +
                  '<p><strong>Memphis Warrant Sample</strong><br />Wanted for <strong>Aggravated Robbery</strong><br />' +
                  'Last Known Address: 100 Beale St Memphis TN 38103<br />Warrant #MEM991</p>',
              },
            },
          ],
        };
      }
      if (url.includes('dps.texas.gov')) {
        const html = url.endsWith('/StillWanted')
          ? `<div class="fugiDiv"><a href="StillWantedDetails?id=701"><span class="fName">Tex</span><span class="lName">Houston</span><img src="data:image/jpeg;base64,/9j/4AAQ==" />Wanted For: Murder Last Known Address: Houston, Texas</a></div>`
          : '';
        return { ok: true, status: 200, json: async () => ({}), text: async () => html };
      }
      if (url.includes('data.cityofnewyork.us')) {
        return {
          ok: true,
          status: 200,
          json: async () => [
            {
              arrest_key: 'NY1',
              arrest_date: '2026-12-20T00:00:00.000',
              ofns_desc: 'ROBBERY',
              arrest_boro: 'M',
              arrest_precinct: '14',
              latitude: '40.7505',
              longitude: '-73.9934',
            },
          ],
        };
      }
      if (url.includes('data.lacity.org')) {
        return {
          ok: true,
          status: 200,
          json: async () => [
            {
              uniquenibrno: 'LA1',
              date_occ: '2026-12-20T00:00:00.000',
              area_name: 'Hollywood',
              nibr_description: 'Robbery',
              status_desc: 'Cleared by Arrest',
              hndrdth_loc_chk: '6800 Hollywood Blvd',
              hndrdth_lat: '34.1016',
              hndrdth_lon: '-118.3387',
            },
          ],
        };
      }
      if (url.includes('phl.carto.com')) {
        return {
          ok: true,
          status: 200,
          json: async () => ({
            rows: [
              {
                dc_key: 'PHL1',
                dc_dist: '09',
                dispatch_date_time: '2026-12-23T08:00:00Z',
                location_block: '1500 BLOCK MARKET ST',
                text_general_code: 'Robbery Firearm',
                point_x: -75.1652,
                point_y: 39.9526,
              },
            ],
          }),
        };
      }
      if (url.includes('OpenDataWebsite_Crime_view')) {
        return {
          ok: true,
          status: 200,
          json: async () => ({
            features: [
              {
                attributes: {
                  IncidentNumber: 'ATL1',
                  OccurredFromDate: new Date('2026-12-22T12:00:00.000Z').getTime(),
                  NIBRS_Offense: 'Aggravated Assault',
                  StreetAddress: '100 PEACHTREE ST NW',
                  Latitude: 33.755,
                  Longitude: -84.39,
                  NhoodName: 'Downtown',
                },
              },
            ],
          }),
        };
      }
      if (url.includes('sharefulton.fultoncountyga.gov')) {
        return {
          ok: true,
          status: 200,
          json: async () => [
            {
              bookingnbr: 'FULTON1',
              name: 'SAMPLE, ATLANTA BOOKING',
              bookingdate: '2026-12-23T00:00:00.000',
            },
          ],
        };
      }
      if (url.includes('mycity2.houstontx.gov')) {
        return {
          ok: true,
          status: 200,
          json: async () => ({
            features: [
              {
                attributes: {
                  INCIDENT_NUMBER: 'HOU1',
                  OCC_DATETIME: new Date('2026-12-22T10:00:00.000Z').getTime(),
                  NIBRS_DESCR: 'AGG ROBBERY',
                  BLK_ADDRESS: '1200 MAIN ST',
                  LATITUDE: 29.7589,
                  LONGITUDE: -95.3677,
                },
              },
            ],
          }),
        };
      }
      if (url.includes('www.dallasopendata.com')) {
        return {
          ok: true,
          status: 200,
          json: async () => [
            {
              arrestnumber: 'DAL1',
              ararrestdate: '2026-12-23T00:00:00.000',
              arbkdate: '2026-12-23T04:00:00.000',
              arresteename: 'SAMPLE, DALLAS',
              arladdress: '1500 MAIN ST',
              arlzip: '75201',
              araction: 'Arrested - Lew Sterrett',
            },
          ],
        };
      }
      if (url.includes('data.cityofchicago.org')) {
        return {
          ok: true,
          status: 200,
          json: async () => [
            {
              id: 'CHI1',
              date: '2026-12-20T15:00:00.000',
              block: '001XX N STATE ST',
              primary_type: 'ROBBERY',
              description: 'ARMED: HANDGUN',
              latitude: '41.8835',
              longitude: '-87.6278',
            },
          ],
        };
      }
      if (url.includes('RMS_Crime_Incidents')) {
        return {
          ok: true,
          status: 200,
          json: async () => ({
            features: [
              {
                attributes: {
                  incident_entry_id: 'DET1',
                  offense_category: 'ROBBERY',
                  offense_description: 'ARMED ROBBERY',
                  nearest_intersection: 'Woodward Ave & Adams',
                  incident_occurred_at: new Date('2026-12-23T05:00:00.000Z').getTime(),
                  latitude: 42.336,
                  longitude: -83.05,
                },
              },
            ],
          }),
        };
      }
      if (url.includes('MPD_Public_Safety_Incidents')) {
        return {
          ok: true,
          status: 200,
          json: async () => ({
            features: [
              {
                attributes: {
                  Crime_ID: 'MEM1',
                  UCR_Category: 'ASSAULT',
                  UCR_Description: 'AGGRAVATED ASSAULT',
                  Street_Address: '200 BEALE ST',
                  Offense_Datetime: new Date('2026-12-22T09:00:00.000Z').getTime(),
                  Latitude: 35.1396,
                  Longitude: -90.052,
                },
              },
            ],
          }),
        };
      }
      if (url.includes('miamidade_jail_data')) {
        return {
          ok: true,
          status: 200,
          json: async () => ({
            features: [
              {
                attributes: {
                  ObjectId: 523490,
                  Defendant: 'SAMPLE MIAMI BOOKING',
                  BookDate: new Date('2026-12-23T00:00:00.000Z').getTime(),
                  Address: '100 BISCAYNE BLVD',
                  Zip: '33132',
                  Charge1: 'GRAND THEFT',
                },
              },
            ],
          }),
        };
      }
      return { ok: false, status: 404, json: async () => ({}) };
    };
  }

  test('populates all 10 Top Hip-Hop Cities with arrests AND official mugshots, preserves redactions, and isolates failing/slow adapters', async () => {
    const db = new InMemoryFirestore();
    const fetcher = buildMockedTenCityFetcher();

    const failingAdapter: CrimeFeedAdapter = {
      id: 'transient_upstream_failure',
      provider: 'socrata',
      fetchRecords: async () => {
        throw new Error('Upstream 503');
      },
    };
    const slowAdapter: CrimeFeedAdapter = {
      id: 'slow_timeout_adapter',
      provider: 'arcgis',
      fetchRecords: async () =>
        new Promise((resolve) => {
          setTimeout(() => resolve([]), 500);
        }),
    };

    const tenCityAdapters = createTenCityCrimeAdapters({
      fetcher,
      clock: () => FIXED_NOW,
      fbiRequestDelayMs: 0,
    });

    const first = await runIngestCrimeFeeds({
      db: db.asFirestore(),
      adapters: [...tenCityAdapters, failingAdapter, slowAdapter],
      since: FIXED_SINCE,
      now: FIXED_NOW,
      logger: silentLogger,
      concurrency: 4,
      perAdapterTimeoutMs: 120,
    });

    expect(first.failedAdapters).toEqual(
      expect.arrayContaining(['transient_upstream_failure', 'slow_timeout_adapter']),
    );
    expect(first.written).toBeGreaterThanOrEqual(20);

    // Every single one of the 10 Top Hip-Hop Cities MUST have BOTH incidents AND verified mugshots!
    for (const slug of TOP_10_HIPHOP_CITY_SLUGS) {
      const counts = first.cityCounts?.[slug];
      expect(counts).toBeDefined();
      expect(counts!.total).toBeGreaterThanOrEqual(2);
      expect(counts!.mugshots).toBeGreaterThanOrEqual(1);
    }

    // Verify compliance invariants across every stored offender document.
    const stored = db.getCollectionMap('incidents');
    let targetRedactionId = '';
    for (const [docId, doc] of stored.entries()) {
      const offender = doc['allegedOffender'] as Record<string, unknown> | null;
      if (offender !== null) {
        if (targetRedactionId === '' && doc['hasMugshot'] === true) {
          targetRedactionId = docId;
        }
        expect(offender['disclaimer']).toBe(PRESUMED_INNOCENT_DISCLAIMER);
        const bookingDate = offender['bookingDate'] as Date;
        const expireAt = doc['expireAt'] as Date;
        expect(expireAt.getTime() - bookingDate.getTime()).toBe(FORTY_FIVE_DAYS_MS);
      }
    }
    expect(targetRedactionId.length).toBeGreaterThan(0);

    // Free record removal redacts the incident, and re-running ingestion MUST preserve it.
    await runSubmitMugshotRemoval({
      db: db.asFirestore(),
      data: {
        incidentId: targetRedactionId,
        requesterName: 'Record Subject',
        reason: 'expunged',
      },
      requesterUid: null,
      now: FIXED_NOW,
      logger: silentLogger,
    });

    const second = await runIngestCrimeFeeds({
      db: db.asFirestore(),
      adapters: tenCityAdapters,
      since: FIXED_SINCE,
      now: FIXED_NOW,
      logger: silentLogger,
      perAdapterTimeoutMs: 2_000,
    });
    expect(second.preservedRedactions).toBe(1);
    const preservedDoc = db.getDoc(`incidents/${targetRedactionId}`);
    expect(preservedDoc?.['hasMugshot']).toBe(false);
    const preservedOffender = preservedDoc?.['allegedOffender'] as Record<string, unknown>;
    expect(preservedOffender['redacted']).toBe(true);
    expect(preservedOffender['name']).toBe(REDACTED_OFFENDER_NAME);
  });
});

describe('mugshotPhotoProxy — Newly Verified 10-City Official Hosts & Strict SSRF Protection', () => {
  test('accepts newly allowlisted official hosts and rejects insecure/SSRF URLs', () => {
    expect(
      isAllowedMugshotImageUrl(
        'https://www.memphismostwanted.org/wp-content/uploads/2026/12/Sample-One-240x300.jpg',
      ),
    ).toBe(true);
    expect(
      isAllowedMugshotImageUrl('https://memphismostwanted.org/wp-content/uploads/2026/12/a.jpg'),
    ).toBe(true);
    expect(isAllowedMugshotImageUrl('https://www.fbi.gov/wanted/test/@@images/image/large')).toBe(
      true,
    );
    expect(isAllowedMugshotImageUrl('https://www.dps.texas.gov/mug.jpg')).toBe(true);

    // Strict SSRF & HTTP rejection
    expect(
      isAllowedMugshotImageUrl(
        'http://www.memphismostwanted.org/wp-content/uploads/2026/12/insecure.jpg',
      ),
    ).toBe(false);
    expect(isAllowedMugshotImageUrl('https://169.254.169.254/latest/meta-data/')).toBe(false);
    expect(isAllowedMugshotImageUrl('https://127.0.0.1/secret.jpg')).toBe(false);
    expect(isAllowedMugshotImageUrl('https://localhost/admin.jpg')).toBe(false);
    expect(isAllowedMugshotImageUrl('https://metadata.google.internal/computeMetadata')).toBe(
      false,
    );
    expect(isAllowedMugshotImageUrl('https://user:pass@www.fbi.gov/mug.jpg')).toBe(false);
    expect(isAllowedMugshotImageUrl('https://untrusted.example.com/mug.jpg')).toBe(false);
  });

  test('streams verified memphismostwanted.org JPEG with CORS headers', async () => {
    const headers: Record<string, string> = {};
    let statusCode = 0;
    let body: Buffer | string | null = null;
    const res: ProxyResponseLike = {
      status(code: number) {
        statusCode = code;
        return res;
      },
      setHeader(name: string, value: string) {
        headers[name] = value;
      },
      send(payload: Buffer | string) {
        body = payload;
      },
      end() {
        // noop
      },
    };

    const jpegBytes = new Uint8Array([
      0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10, 0x4a, 0x46, 0x49, 0x46, 0x00, 0x01,
    ]);
    const fetcher: BinaryFetcher = async () =>
      new Response(jpegBytes, {
        status: 200,
        headers: { 'content-type': 'image/jpeg' },
      });

    await runMugshotPhotoProxy({
      req: {
        method: 'GET',
        query: {
          url: 'https://www.memphismostwanted.org/wp-content/uploads/2026/12/Sample-One-240x300.jpg',
        },
      },
      res,
      fetcher,
    });

    expect(statusCode).toBe(200);
    expect(headers['Content-Type']).toBe('image/jpeg');
    expect(headers['Access-Control-Allow-Origin']).toBe('*');
    expect(Buffer.isBuffer(body)).toBe(true);
  });
});
