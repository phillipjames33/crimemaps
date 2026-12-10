import * as fs from 'fs';
import * as path from 'path';
import { createCameraFeedAdapters } from '../adapters/cameraFeedAdapter';
import {
  ArcGisCrimeFeedAdapter,
  createCrimeFeedAdapters,
  FbiWantedAdapter,
  InterpolRedNoticeAdapter,
  LeeCountyFlBookingAdapter,
  OklahomaAgMostWantedAdapter,
  SocrataBookingAdapter,
  SocrataCrimeFeedAdapter,
  TennesseeTbiMostWantedAdapter,
  TexasDpsMostWantedAdapter,
  UsMarshalsMostWantedAdapter,
} from '../adapters/crimeFeedAdapter';
import { runIngestCrimeFeeds } from '../handlers/ingestCrimeFeeds';
import { PRESUMED_INNOCENT_DISCLAIMER } from '../utils/compliance';
import { HttpFetcher } from '../utils/json';
import { InMemoryFirestore } from './mockFirestore';

function mockJsonFetcher(responseBody: unknown, status = 200): HttpFetcher {
  return async () => ({
    ok: status >= 200 && status < 300,
    status,
    json: async () => responseBody,
  });
}

describe('FBI Wanted, Oklahoma AG, Lee County, and Socrata booking adapters', () => {
  test('FbiWantedAdapter maps US field offices with official mugshots and skips missing persons', async () => {
    const fetcher: HttpFetcher = async (url) => {
      if (url.includes('field_offices=oklahomacity')) {
        return {
          ok: true,
          status: 200,
          json: async () => ({
            items: [
              {
                uid: 'fbi-okc-1',
                title: 'JONATHAN ADRIAN BAEZ PEREZ',
                field_offices: ['oklahomacity'],
                subjects: ['Law Enforcement Assistance'],
                poster_classification: 'default',
                description: 'Assault and Battery With a Deadly Weapon\r\nOklahoma City, Oklahoma',
                images: [
                  {
                    large: 'https://www.fbi.gov/wanted/law-enforcement-assistance/baez/@@images/image/large',
                    thumb: 'https://www.fbi.gov/wanted/law-enforcement-assistance/baez/@@images/image/thumb',
                  },
                ],
              },
            ],
          }),
        };
      }
      return {
        ok: true,
        status: 200,
        json: async () => ({
          items: [
            {
              uid: 'fbi-okc-1', // Duplicate across general list & field office query
              title: 'JONATHAN ADRIAN BAEZ PEREZ',
              field_offices: ['oklahomacity'],
              subjects: ['Law Enforcement Assistance'],
              poster_classification: 'default',
              images: [
                {
                  large: 'https://www.fbi.gov/wanted/law-enforcement-assistance/baez/@@images/image/large',
                  thumb: 'https://www.fbi.gov/wanted/law-enforcement-assistance/baez/@@images/image/thumb',
                },
              ],
            },
            {
              uid: 'fbi-phx-2',
              title: 'SAMPLE PHOENIX FUGITIVE',
              field_offices: ['phoenix'],
              subjects: ['Additional Violent Crimes'],
              poster_classification: 'default',
              caution: '<p>Wanted for armed robbery.</p>',
              images: [{ large: 'https://www.fbi.gov/wanted/phx/large' }],
            },
            {
              uid: 'fbi-missing-3',
              title: 'MISSING PERSON SAMPLE',
              field_offices: ['miami'],
              subjects: ['Kidnappings and Missing Persons'],
              poster_classification: 'missing',
              images: [{ large: 'https://www.fbi.gov/wanted/missing/large' }],
            },
          ],
        }),
      };
    };

    const now = new Date('2026-12-04T18:00:00.000Z');
    const adapter = new FbiWantedAdapter(
      { id: 'fbi_wanted_us', pages: 1, priorityFieldOffices: ['oklahomacity'], requestDelayMs: 0 },
      fetcher,
      () => now,
    );

    const records = await adapter.fetchRecords(new Date('2026-11-20T00:00:00.000Z'));
    expect(records).toHaveLength(2);

    const okc = records.find((r) => r.citySlug === 'oklahoma_city');
    expect(okc).toBeDefined();
    expect(okc?.stateCode).toBe('OK');
    expect(okc?.booking?.name).toBe('JONATHAN ADRIAN BAEZ PEREZ');
    expect(okc?.booking?.bookingPhotoUrl).toBe(
      'https://www.fbi.gov/wanted/law-enforcement-assistance/baez/@@images/image/large',
    );
    // Must be > 24h ago so onHighSeverityIncident never spams push notifications.
    expect(now.getTime() - (okc?.occurredAt.getTime() ?? 0)).toBeGreaterThan(24 * 60 * 60 * 1000);

    const phx = records.find((r) => r.citySlug === 'phoenix');
    expect(phx).toBeDefined();
    expect(phx?.stateCode).toBe('AZ');
    expect(phx?.description).toBe('Wanted for armed robbery.');
  });

  test('OklahomaAgMostWantedAdapter parses AEM model.json, resolves OK cities, and skips captured cards', async () => {
    const fetcher = mockJsonFetcher({
      ':items': {
        'responsivegrid-second': {
          ':items': {
            container_copy_copy_: {
              ':items': {
                img: { src: '/oag/news/okmostwanted/captured.jpeg' },
              },
            },
            container_945064080__849344810: {
              ':items': {
                container: {
                  ':items': {
                    image: {
                      src: '/oag/news/okmostwanted/_jcr_content/responsivegrid-second/container_945064080__849344810/container/image.coreimg.jpeg/123/website-mugshot-soto-enhanced.jpeg',
                    },
                  },
                },
                card: {
                  ':items': {
                    t1: { ':type': 'sok-wcm/components/content/v1/title', text: 'CAUTION' },
                    t2: { ':type': 'sok-wcm/components/content/v1/title', text: 'Christian Soto' },
                    t3: { ':type': 'sok-wcm/components/content/v1/title', text: 'First Degree Murder' },
                    t4: { ':type': 'sok-wcm/components/content/v1/title', text: '$5,000 Reward' },
                    txt: {
                      ':type': 'sok-wcm/components/content/v1/text',
                      text: '<p>Partnering with the Oklahoma City Police Department for a shooting in OKC.</p>',
                    },
                  },
                },
              },
            },
            container_945064080__2106288758: {
              ':items': {
                image: {
                  src: '/oag/news/okmostwanted/_jcr_content/cazares.jpeg',
                },
                t1: { ':type': 'sok-wcm/components/content/v1/title', text: 'Uriel Cazares' },
                t2: { ':type': 'sok-wcm/components/content/v1/title', text: 'First Degree Murder' },
                txt: {
                  ':type': 'sok-wcm/components/content/v1/text',
                  text: '<p>Working with Tulsa County Sheriff and Jenks police.</p>',
                },
              },
            },
            container_945064080__captured: {
              ':items': {
                image: { src: '/oag/news/okmostwanted/davis-captured.png' },
                t1: { ':type': 'sok-wcm/components/content/v1/title', text: 'Captured Person' },
              },
            },
          },
        },
      },
    });

    const now = new Date('2026-12-04T18:00:00.000Z');
    const adapter = new OklahomaAgMostWantedAdapter(
      { id: 'oklahoma_ag_most_wanted' },
      fetcher,
      () => now,
    );
    const records = await adapter.fetchRecords(new Date('2026-11-20T00:00:00.000Z'));

    expect(records).toHaveLength(2);
    expect(records[0].citySlug).toBe('oklahoma_city');
    expect(records[0].stateCode).toBe('OK');
    expect(records[0].booking?.name).toBe('Christian Soto');
    expect(records[0].booking?.charges).toEqual(['First Degree Murder']);
    expect(records[0].booking?.bookingPhotoUrl).toBe(
      'https://oklahoma.gov/oag/news/okmostwanted/_jcr_content/responsivegrid-second/container_945064080__849344810/container/image.coreimg.jpeg/123/website-mugshot-soto-enhanced.jpeg',
    );
    expect(records[1].citySlug).toBe('tulsa');
    expect(records[1].booking?.name).toBe('Uriel Cazares');
  });

  test('FbiWantedAdapter maps regional offices to specific 35-city metros (Des Moines, Wichita, Orlando, Savannah, Columbus) and stops on HTTP 429', async () => {
    let calls = 0;
    const fetcher: HttpFetcher = async (url) => {
      calls += 1;
      if (url.includes('page=2')) {
        return { ok: false, status: 429, json: async () => ({}) };
      }
      return {
        ok: true,
        status: 200,
        json: async () => ({
          items: [
            {
              uid: 'ia-1',
              title: 'IOWA FUGITIVE',
              field_offices: ['omaha'],
              description: 'Wanted in Des Moines, Iowa for armed robbery',
              images: [{ large: 'https://www.fbi.gov/wanted/ia1/@@images/image/large' }],
            },
            {
              uid: 'ks-1',
              title: 'KANSAS FUGITIVE',
              field_offices: ['kansascity'],
              description: 'Warrant issued in Wichita, Kansas',
              images: [{ large: 'https://www.fbi.gov/wanted/ks1/@@images/image/large' }],
            },
            {
              uid: 'fl-1',
              title: 'ORLANDO FUGITIVE',
              field_offices: ['tampa'],
              caution: '<p>Last seen near Orlando and Kissimmee, Florida.</p>',
              images: [{ large: 'https://www.fbi.gov/wanted/fl1/@@images/image/large' }],
            },
            {
              uid: 'ga-1',
              title: 'SAVANNAH FUGITIVE',
              field_offices: ['atlanta'],
              description: 'Chatham County / Savannah, GA shooting suspect',
              images: [{ large: 'https://www.fbi.gov/wanted/ga1/@@images/image/large' }],
            },
            {
              uid: 'oh-1',
              title: 'OHIO FUGITIVE',
              field_offices: ['cincinnati'],
              description: 'Wanted in Franklin County, Columbus, Ohio',
              images: [{ large: 'https://www.fbi.gov/wanted/oh1/@@images/image/large' }],
            },
          ],
        }),
      };
    };

    const adapter = new FbiWantedAdapter(
      { id: 'fbi_regional', pages: 4, requestDelayMs: 0 },
      fetcher,
      () => new Date('2026-12-07T18:00:00.000Z'),
    );
    const records = await adapter.fetchRecords(new Date('2026-11-20T00:00:00.000Z'));
    // Batch 1 fetches page=1 and page=2; hitting 429 stops before page=3/4.
    expect(calls).toBe(2);
    expect(records.map((r) => r.citySlug).sort()).toEqual([
      'columbus',
      'des_moines',
      'orlando',
      'savannah',
      'wichita',
    ]);
  });

  test('LeeCountyFlBookingAdapter maps FL ZIP anchors and attaches live leeBookingId proxy mugshot URL', async () => {
    const fetcher = mockJsonFetcher([
      {
        id: '22916301501601',
        bookingNumber: '1036951',
        bookingDate: '2026-12-04 09:42:00.000',
        givenName: 'JUSTIN',
        middleName: '',
        surName: 'HESKETH',
        address: '2215 NE 15TH ST CAPE CORAL FL 33909',
        inCustodyText: 'Released',
        image: '/9j/4AAQSkZJRg==',
      },
      {
        id: '22916301501602',
        bookingNumber: '1036952',
        bookingDate: '2026-12-04 09:50:00.000',
        givenName: 'NO',
        middleName: '',
        surName: 'PHOTO',
        address: 'FORT MYERS FL 33901',
        inCustodyText: 'In Custody',
        image: '',
      },
    ]);

    const now = new Date('2026-12-04T18:00:00.000Z');
    const adapter = new LeeCountyFlBookingAdapter({ id: 'lee_county_fl_bookings' }, fetcher, () => now);
    const records = await adapter.fetchRecords(new Date('2026-11-20T00:00:00.000Z'));

    expect(records).toHaveLength(2);
    expect(records[0].citySlug).toBe('cape_coral');
    expect(records[0].stateCode).toBe('FL');
    expect(records[0].booking?.name).toBe('JUSTIN HESKETH');
    expect(records[0].booking?.bookingPhotoUrl).toBe(
      'https://crimemaps-515702.web.app/api/mugshot-proxy?leeBookingId=1036951',
    );
    expect(records[1].booking?.bookingPhotoUrl).toBeNull();
    expect(now.getTime() - records[0].occurredAt.getTime()).toBeGreaterThan(24 * 60 * 60 * 1000);
  });

  test('TexasDpsMostWantedAdapter parses official dps.texas.gov HTML cards into Austin/Dallas/Houston with proxy URLs', async () => {
    const sampleHtml = `
      <div class="fugiDiv" id="fugDiv249">
        <a href="StillWantedDetails?id=249">
          <div class="nameDiv"><span class="fName"><strong>Jordan</strong></span><span class="lName"><strong>Example</strong></span></div>
          <img class="imagePic" src="data:image/jpeg;base64,/9j/4AAQSkZJRg==" />
          <div>Wanted For: Aggravated Assault with a Deadly Weapon</div>
          <div><strong>Last Known Address:</strong><span class="label">Austin, Texas</span></div>
        </a>
      </div>
      <div class="fugiDiv" id="fugDiv802">
        <a href="StillWantedDetails?id=802">
          <div class="nameDiv"><span class="fName"><strong>Alex</strong></span><span class="lName"><strong>Dallas</strong></span></div>
          <img class="imagePic" src="data:image/jpeg;base64,/9j/4AAQSkZJRg==" />
          <div>Wanted For: Murder</div>
          <div><strong>Last Known Address:</strong><span class="label">Dallas, Texas</span></div>
        </a>
      </div>
    `;
    const fetcher: HttpFetcher = async (url) => ({
      ok: true,
      status: 200,
      json: async () => ({}),
      text: async () => (url.endsWith('/StillWanted') ? sampleHtml : ''),
    });

    const now = new Date('2026-12-07T18:00:00.000Z');
    const adapter = new TexasDpsMostWantedAdapter({ id: 'texas_dps_most_wanted' }, fetcher, () => now);
    const records = await adapter.fetchRecords(new Date('2026-11-20T00:00:00.000Z'));

    expect(records).toHaveLength(2);
    expect(records[0].citySlug).toBe('austin');
    expect(records[0].stateCode).toBe('TX');
    expect(records[0].booking?.bookingPhotoUrl).toBe(
      'https://crimemaps-515702.web.app/api/mugshot-proxy?txDpsPage=StillWantedDetails&txDpsId=249',
    );
    expect(records[1].citySlug).toBe('dallas');
  });

  test('TennesseeTbiMostWantedAdapter parses tn.gov TBI Top 10 cards into Memphis and Nashville', async () => {
    const sampleHtml = `
      <div class="tn-textandimage textimage parbase">
        <img src="/tbi/tbis-top-10-most-wanted/_jcr_content/content/c1/image.img.jpg/111.jpg" />
        <p>Sample Memphis Suspect Reward: Up To $2,500 Sample Memphis Suspect is wanted by the Shelby County Sheriff&#39;s Office and TBI for First Degree Murder.</p>
      </div>
      <div class="tn-textandimage textimage parbase">
        <img src="/tbi/tbis-top-10-most-wanted/_jcr_content/content/c2/image.img.jpg/222.jpg" />
        <p>Sample Nashville Suspect Reward: $5,000 Sample Nashville Suspect is wanted by the Metro Nashville Police Department and TBI for Aggravated Robbery.</p>
      </div>
    `;
    const fetcher: HttpFetcher = async () => ({
      ok: true,
      status: 200,
      json: async () => ({}),
      text: async () => sampleHtml,
    });

    const adapter = new TennesseeTbiMostWantedAdapter(
      { id: 'tennessee_tbi_most_wanted' },
      fetcher,
      () => new Date('2026-12-07T18:00:00.000Z'),
    );
    const records = await adapter.fetchRecords(new Date('2026-11-20T00:00:00.000Z'));
    expect(records).toHaveLength(2);
    expect(records[0].citySlug).toBe('memphis');
    expect(records[0].booking?.bookingPhotoUrl).toBe(
      'https://www.tn.gov/tbi/tbis-top-10-most-wanted/_jcr_content/content/c1/image.img.jpg/111.jpg',
    );
    expect(records[1].citySlug).toBe('nashville');
  });

  test('UsMarshalsMostWantedAdapter parses usmarshals.gov listing & detail pages with .gov portraits', async () => {
    const listHtml = `
      <div class="card">
        <img src="/sites/default/files/acquiadam/most-wanted-king-robert-lee-300-350.jpg" />
        <a href="/what-we-do/fugitive-apprehension/15-most-wanted-fugitive/robert-lee-king">LEARN MORE</a>
      </div>
    `;
    const detailHtml = `
      <main>
        <h1>Robert Lee King</h1>
        <p>Wanted For Murder, Unlawful Flight to Avoid Prosecution Reward $25,000 Last known in Memphis, Tennessee.</p>
      </main>
    `;
    const fetcher: HttpFetcher = async (url) => ({
      ok: true,
      status: 200,
      json: async () => ({}),
      text: async () => (url.includes('robert-lee-king') ? detailHtml : listHtml),
    });

    const adapter = new UsMarshalsMostWantedAdapter(
      { id: 'us_marshals_15_most_wanted' },
      fetcher,
      () => new Date('2026-12-07T18:00:00.000Z'),
    );
    const records = await adapter.fetchRecords(new Date('2026-11-20T00:00:00.000Z'));
    expect(records).toHaveLength(1);
    expect(records[0].citySlug).toBe('memphis');
    expect(records[0].stateCode).toBe('TN');
    expect(records[0].booking?.bookingPhotoUrl).toBe(
      'https://www.usmarshals.gov/sites/default/files/acquiadam/most-wanted-king-robert-lee-300-350.jpg',
    );
  });

  test('SocrataBookingAdapter deduplicates multi-charge rows by booking ID', async () => {
    const fetcher = mockJsonFetcher([
      {
        book_of_arrest_number: '2026-016835',
        first_name: 'LUKAS',
        middle_name: 'ANDRES',
        last_name: 'SAMPLE',
        booking_date_time: '2026-11-30T21:30:48.000',
        charge: 'Assault Investigation',
      },
      {
        book_of_arrest_number: '2026-016835',
        first_name: 'LUKAS',
        middle_name: 'ANDRES',
        last_name: 'SAMPLE',
        booking_date_time: '2026-11-30T21:30:48.000',
        charge: 'Eluding Police',
      },
    ]);

    const now = new Date('2026-12-04T18:00:00.000Z');
    const adapter = new SocrataBookingAdapter(
      {
        id: 'king_county_wa_bookings',
        domain: 'data.kingcounty.gov',
        datasetId: 'j56h-zgnm',
        cityName: 'Seattle',
        citySlug: 'seattle',
        stateCode: 'WA',
        latitude: 47.6038,
        longitude: -122.3301,
        sourceAgency: 'King County Jail',
        fieldMap: {
          id: 'book_of_arrest_number',
          firstName: 'first_name',
          middleName: 'middle_name',
          lastName: 'last_name',
          bookingDate: 'booking_date_time',
          charge: 'charge',
        },
      },
      undefined,
      fetcher,
      () => now,
    );

    const records = await adapter.fetchRecords(new Date('2026-11-20T00:00:00.000Z'));
    expect(records).toHaveLength(1);
    expect(records[0].booking?.name).toBe('LUKAS ANDRES SAMPLE');
    expect(records[0].booking?.charges).toEqual(['Assault Investigation', 'Eluding Police']);
  });

  test('ArcGis string date filter (OKC CAD) and Socrata GeoJSON coordinates array (KCMO) work cleanly', async () => {
    const arcgisFetcher = jest.fn(
      mockJsonFetcher({
        features: [
          {
            attributes: {
              CADIncidentNumber: '202612-0008722',
              CallTimeLocal: '2026-12-04 14:23:46',
              Problem: 'Robbery Armed',
              Priority: 'P1 Emergency',
              ApproximateLocation: 'NW 10TH ST & CLASSEN BLVD, 73106',
              Latitude: 35.4785,
              Longitude: -97.5301,
            },
          },
        ],
      }),
    );

    const okcCad = new ArcGisCrimeFeedAdapter(
      {
        id: 'okc_pd_cad_arcgis',
        layerUrl: 'https://services5.arcgis.com/2mOVdIcRtNH2JsSF/ArcGIS/rest/services/OCPD_Public_CAD_Public_Web/FeatureServer/0',
        cityName: 'Oklahoma City',
        stateCode: 'OK',
        sourceAgency: 'Oklahoma City Police Department Open Data',
        dateFieldType: 'string',
        fieldMap: {
          id: 'CADIncidentNumber',
          title: 'Problem',
          description: 'Priority',
          address: 'ApproximateLocation',
          occurredAt: 'CallTimeLocal',
          latitude: 'Latitude',
          longitude: 'Longitude',
        },
      },
      undefined,
      arcgisFetcher,
    );

    const url = okcCad.buildUrl(new Date('2026-11-20T00:00:00.000Z'));
    expect(url).toContain("CallTimeLocal+%3E%3D+%272026-11-20+00%3A00%3A00%27");
    expect(url).not.toContain('TIMESTAMP');
    const okcRecords = await okcCad.fetchRecords(new Date('2026-11-20T00:00:00.000Z'));
    expect(okcRecords).toHaveLength(1);
    expect(okcRecords[0].cityName).toBe('Oklahoma City');
    expect(okcRecords[0].latitude).toBeCloseTo(35.4785);

    const kcmoFetcher = jest.fn(
      mockJsonFetcher([
        {
          report: 'KC26072377',
          offense: 'Trespass of Real Property',
          description: 'Trespass',
          address: '7600 PROSPECT AVE',
          report_date: '2026-11-30T05:34:04.000',
          location: { type: 'Point', coordinates: [-94.55746, 38.98718] },
        },
      ]),
    );
    const kcmo = new SocrataCrimeFeedAdapter(
      {
        id: 'kcmo_pd_socrata',
        domain: 'data.kcmo.org',
        datasetId: 'f7wj-ckmw',
        cityName: 'Kansas City',
        stateCode: 'MO',
        sourceAgency: 'Kansas City PD',
        whereExtra: 'location IS NOT NULL',
        fieldMap: {
          id: 'report',
          title: 'offense',
          description: 'description',
          address: 'address',
          occurredAt: 'report_date',
          latitude: 'location.coordinates.1',
          longitude: 'location.coordinates.0',
        },
      },
      undefined,
      kcmoFetcher,
    );
    expect(kcmo.buildUrl(new Date('2026-11-20T00:00:00.000Z'))).toContain('location+IS+NOT+NULL');
    const kcRecords = await kcmo.fetchRecords(new Date('2026-11-20T00:00:00.000Z'));
    expect(kcRecords).toHaveLength(1);
    expect(kcRecords[0].latitude).toBeCloseTo(38.98718);
    expect(kcRecords[0].longitude).toBeCloseTo(-94.55746);
  });

  test('InterpolRedNoticeAdapter resolves Oklahoma City and expanded US metro anchors', async () => {
    const fetcher: HttpFetcher = async (url) => {
      if (url.includes('arrestWarrantCountryId=US')) {
        return {
          ok: true,
          status: 200,
          json: async () => ({
            _embedded: {
              notices: [
                {
                  entity_id: '2026/11111',
                  forename: 'JOHN',
                  name: 'OKLAHOMA',
                  _links: {
                    self: { href: 'https://ws-public.interpol.int/notices/v1/red/2026-11111' },
                    thumbnail: { href: 'https://ws-public.interpol.int/notices/v1/red/2026-11111/images/1' },
                  },
                },
              ],
            },
          }),
        };
      }
      return {
        ok: true,
        status: 200,
        json: async () => ({
          entity_id: '2026/11111',
          forename: 'JOHN',
          name: 'OKLAHOMA',
          place_of_birth: 'OKLAHOMA CITY, OKLAHOMA',
          arrest_warrants: [{ charge: 'Armed Robbery' }],
        }),
      };
    };

    const adapter = new InterpolRedNoticeAdapter({ id: 'interpol_us_warrants', limit: 5 }, fetcher);
    const records = await adapter.fetchRecords(new Date('2026-11-01T00:00:00.000Z'));
    expect(records).toHaveLength(1);
    expect(records[0].citySlug).toBe('oklahoma_city');
    expect(records[0].stateCode).toBe('OK');
  });

  test('runIngestCrimeFeeds enforces Presumed Innocent disclaimer and 45-day TTL on FBI & OK AG records', async () => {
    const db = new InMemoryFirestore();
    const now = new Date('2026-12-04T18:00:00.000Z');
    const adapter = new OklahomaAgMostWantedAdapter(
      { id: 'ok_ag' },
      mockJsonFetcher({
        ':items': {
          'responsivegrid-second': {
            ':items': {
              container_945064080_test: {
                ':items': {
                  img: { src: '/oag/news/okmostwanted/mug.jpeg' },
                  t1: { ':type': 'sok-wcm/components/content/v1/title', text: 'Test Subject' },
                  t2: { ':type': 'sok-wcm/components/content/v1/title', text: 'First Degree Murder' },
                  txt: { ':type': 'sok-wcm/components/content/v1/text', text: 'Oklahoma City Police Department' },
                },
              },
            },
          },
        },
      }),
      () => now,
    );

    const result = await runIngestCrimeFeeds({
      db: db.asFirestore(),
      adapters: [adapter],
      since: new Date('2026-11-20T00:00:00.000Z'),
      now,
      logger: { info: jest.fn(), warn: jest.fn(), error: jest.fn() },
    });

    expect(result.written).toBe(1);
    const docs = Array.from(db.getCollectionMap('incidents').values());
    const offender = docs[0]['allegedOffender'] as Record<string, unknown>;
    expect(offender['disclaimer']).toBe(PRESUMED_INNOCENT_DISCLAIMER);
    const bookingDate = offender['bookingDate'] as Date;
    const expireAt = docs[0]['expireAt'] as Date;
    expect(expireAt.getTime() - bookingDate.getTime()).toBe(45 * 24 * 60 * 60 * 1000);
  });

  test('.env.live.example (and local .env.crimemaps-515702 when present) CRIME_FEED_SOURCES and CAMERA_FEED_SOURCES parse cleanly and include Oklahoma City', () => {
    const localEnvPath = path.resolve(__dirname, '..', '..', '.env.crimemaps-515702');
    const exampleEnvPath = path.resolve(__dirname, '..', '..', '.env.live.example');
    const envPaths = fs.existsSync(localEnvPath)
      ? [exampleEnvPath, localEnvPath]
      : [exampleEnvPath];

    for (const envPath of envPaths) {
      const raw = fs.readFileSync(envPath, 'utf8');
      const crimeLine = raw.split(/\r?\n/).find((l) => l.startsWith('CRIME_FEED_SOURCES='));
      const cameraLine = raw.split(/\r?\n/).find((l) => l.startsWith('CAMERA_FEED_SOURCES='));
      expect(crimeLine).toBeDefined();
      expect(cameraLine).toBeDefined();

      const crimeJson = crimeLine!.slice('CRIME_FEED_SOURCES='.length);
      const cameraJson = cameraLine!.slice('CAMERA_FEED_SOURCES='.length);

      const crimeAdapters = createCrimeFeedAdapters({
        useMockData: false,
        sourcesJson: crimeJson,
        secrets: {},
      });
      const cameraAdapters = createCameraFeedAdapters({
        useMockData: false,
        sourcesJson: cameraJson,
      });

      expect(crimeAdapters.map((a) => a.id)).toEqual(
        expect.arrayContaining([
          'fbi_wanted_us',
          'oklahoma_ag_most_wanted',
          'texas_dps_most_wanted',
          'okc_pd_cad_arcgis',
          'lee_county_fl_bookings',
          'fulton_county_ga_bookings',
          'king_county_wa_bookings',
          'charlotte_cmpd_arcgis',
          'nashville_mnpd_arcgis',
          'las_vegas_lvmpd_arcgis',
          'columbus_oh_pd_arcgis',
          'kcmo_pd_socrata',
          'baton_rouge_pd_socrata',
          'gainesville_fl_pd_socrata',
        ]),
      );
      expect(cameraAdapters.map((a) => a.id)).toEqual(
        expect.arrayContaining([
          'osm_oklahoma_city_metro',
          'osm_tulsa_metro',
          'osm_phoenix_metro',
          'osm_nashville_metro',
          'osm_charlotte_metro',
          'osm_new_orleans_metro',
          'osm_las_vegas_metro',
          'osm_columbus_metro',
          'osm_indianapolis_metro',
          'osm_kansas_city_metro',
        ]),
      );
    }
  });
});
