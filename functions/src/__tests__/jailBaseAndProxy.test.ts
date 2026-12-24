import { createCrimeFeedAdapters } from '../adapters/crimeFeedAdapter';
import {
  DEFAULT_JAILBASE_COUNTY_SOURCES,
  JailBaseAdapter,
} from '../adapters/jailBaseAdapter';
import { CanadianCountyOkBookingAdapter } from '../adapters/publicBookingAdapters';
import { normalizeCrimeRecord } from '../handlers/ingestCrimeFeeds';
import {
  BinaryFetcher,
  isAllowedMugshotImageUrl,
  ProxyResponseLike,
  runMugshotPhotoProxy,
} from '../handlers/mugshotPhotoProxy';
import { PRESUMED_INNOCENT_DISCLAIMER } from '../utils/compliance';
import { HttpFetcher } from '../utils/json';

function mockJsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json' },
  });
}

describe('JailBaseAdapter & factory wiring', () => {
  it('includes Oklahoma County (ok-ocso), Tulsa County (ok-tcso), and nationwide mugshot-permitting counties by default', () => {
    const ids = DEFAULT_JAILBASE_COUNTY_SOURCES.map((s) => s.sourceId);
    expect(ids).toContain('ok-ocso');
    expect(ids).toContain('ok-tcso');
    expect(ids).toContain('az-mcso');
    expect(ids).toContain('ga-fcso');
    expect(ids).toContain('tx-dcso');
    expect(ids.length).toBeGreaterThanOrEqual(20);
  });

  it('fetches Oklahoma County bookings with mugshots, RapidAPI headers, 45-day TTL, and Presumed Innocent compliance', async () => {
    const calls: Array<{ url: string; headers: Record<string, string> | undefined }> = [];
    const fetcher: HttpFetcher = async (url, init) => {
      calls.push({ url, headers: init?.headers });
      return mockJsonResponse({
        status: 1,
        next_page: 0,
        records: [
          {
            id: 'OKC-99421',
            name: 'Jordan Example',
            book_date: '2026-12-03',
            mugshot: 'https://imgstore.jailbase.com/small/arrested/ok-ocso/2026-12-03/example.jpg',
            charges: ['BURGLARY - 2ND DEGREE', 'POSSESSION OF STOLEN PROPERTY'],
          },
        ],
      });
    };

    const now = new Date('2026-12-04T18:00:00Z');
    const adapter = new JailBaseAdapter(
      {
        id: 'jailbase_okc',
        sources: [DEFAULT_JAILBASE_COUNTY_SOURCES[0]],
        limit: 20,
      },
      'test-rapidapi-key',
      fetcher,
      () => now,
    );

    const records = await adapter.fetchRecords(new Date('2026-11-20T00:00:00Z'));
    expect(calls).toHaveLength(1);
    expect(calls[0].url).toBe('https://jailbase-jailbase.p.rapidapi.com/recent/?source_id=ok-ocso&page=1');
    expect(calls[0].headers?.['X-RapidAPI-Key']).toBe('test-rapidapi-key');
    expect(calls[0].headers?.['X-RapidAPI-Host']).toBe('jailbase-jailbase.p.rapidapi.com');

    expect(records).toHaveLength(1);
    const normalized = normalizeCrimeRecord(records[0], now);
    expect(normalized).not.toBeNull();
    expect(normalized?.citySlug).toBe('oklahoma_city');
    expect(normalized?.stateCode).toBe('OK');
    expect(normalized?.hasMugshot).toBe(true);
    expect(normalized?.allegedOffender?.bookingPhotoUrl).toBe(
      'https://imgstore.jailbase.com/small/arrested/ok-ocso/2026-12-03/example.jpg',
    );
    expect(normalized?.allegedOffender?.disclaimer).toBe(PRESUMED_INNOCENT_DISCLAIMER);
    expect(normalized?.expireAt).not.toBeNull();
  });

  it('skips JailBase cleanly in createCrimeFeedAdapters when JAILBASE_API_KEY is absent and activates when present', () => {
    const sourcesJson = JSON.stringify([{ type: 'jailbase', id: 'jb_us', limit: 50 }]);

    const withoutKey = createCrimeFeedAdapters({
      useMockData: false,
      sourcesJson,
      secrets: {},
    });
    expect(withoutKey).toHaveLength(1);
    expect(withoutKey[0].provider).toBe('mock');

    const withKey = createCrimeFeedAdapters({
      useMockData: false,
      sourcesJson,
      secrets: { jailBaseApiKey: 'live-secret-key' },
    });
    expect(withKey).toHaveLength(1);
    expect(withKey[0].provider).toBe('jailbase');
  });
});

describe('mugshotPhotoProxy SSRF allowlist & CORS response', () => {
  it('allows official .gov, INTERPOL, and JailBase HTTPS URLs while blocking SSRF/HTTP/arbitrary hosts', () => {
    expect(isAllowedMugshotImageUrl('https://www.fbi.gov/wanted/test/@@images/image/thumb')).toBe(true);
    expect(isAllowedMugshotImageUrl('https://oklahoma.gov/content/dam/ok/en/oag/mug.jpg')).toBe(true);
    expect(isAllowedMugshotImageUrl('https://ws-public.interpol.int/notices/v1/red/123/images/1')).toBe(true);
    expect(isAllowedMugshotImageUrl('https://imgstore.jailbase.com/small/arrested/ok-ocso/a.jpg')).toBe(true);
    expect(isAllowedMugshotImageUrl('https://www.ccsheriff.net/files/media/Personal-123.JPG')).toBe(true);
    expect(isAllowedMugshotImageUrl('https://upload.wikimedia.org/wikipedia/commons/a/ab/Portrait.jpg')).toBe(true);
    expect(isAllowedMugshotImageUrl('https://commons.wikimedia.org/wiki/Special:FilePath/Portrait.jpg')).toBe(true);
    expect(isAllowedMugshotImageUrl('https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ab/Portrait.jpg/400px-Portrait.jpg')).toBe(true);

    expect(isAllowedMugshotImageUrl('http://www.fbi.gov/insecure.jpg')).toBe(false);
    expect(isAllowedMugshotImageUrl('https://169.254.169.254/latest/meta-data/')).toBe(false);
    expect(isAllowedMugshotImageUrl('https://localhost/admin')).toBe(false);
    expect(isAllowedMugshotImageUrl('https://evil.example.com/steal.jpg')).toBe(false);
  });

  it('proxies allowlisted JPEG images with Access-Control-Allow-Origin: * and Cache-Control', async () => {
    const headers: Record<string, string> = {};
    let statusCode = 0;
    let sentBody: Buffer | string | null = null;
    const res: ProxyResponseLike = {
      status(code: number) {
        statusCode = code;
        return res;
      },
      setHeader(name: string, value: string) {
        headers[name] = value;
      },
      send(body: Buffer | string) {
        sentBody = body;
      },
      end() {
        // noop
      },
    };

    const fakeJpeg = new Uint8Array([0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10]);
    const fetcher: BinaryFetcher = async () =>
      new Response(fakeJpeg, {
        status: 200,
        headers: { 'content-type': 'image/jpeg' },
      });

    await runMugshotPhotoProxy({
      req: {
        method: 'GET',
        query: { url: 'https://www.fbi.gov/wanted/sample/@@images/image/thumb' },
      },
      res,
      fetcher,
    });

    expect(statusCode).toBe(200);
    expect(headers['Access-Control-Allow-Origin']).toBe('*');
    expect(headers['Content-Type']).toBe('image/jpeg');
    expect(headers['Cache-Control']).toContain('max-age=86400');
    expect(Buffer.isBuffer(sentBody)).toBe(true);
  });

  it('serves Lee County FL base64 JPEG mugshots via ?leeBookingId=<digits> and blocks SSRF injection', async () => {
    const capture = () => {
      const headers: Record<string, string> = {};
      let statusCode = 0;
      let sentBody: Buffer | string | null = null;
      const res: ProxyResponseLike = {
        status(code: number) {
          statusCode = code;
          return res;
        },
        setHeader(name: string, value: string) {
          headers[name] = value;
        },
        send(body: Buffer | string) {
          sentBody = body;
        },
        end() {
          // noop
        },
      };
      return { res, getResult: () => ({ statusCode, headers, sentBody }) };
    };

    const jpegBytes = Buffer.from([0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10, 0x4a, 0x46, 0x49, 0x46, 0x00, 0x01]);
    const fetcher: BinaryFetcher = async (url) => {
      expect(url).toBe('https://www.sheriffleefl.org/public-api/bookings/1037114');
      return new Response(JSON.stringify({ bookingNumber: '1037114', image: jpegBytes.toString('base64') }), {
        status: 200,
        headers: { 'content-type': 'application/json' },
      });
    };

    const good = capture();
    await runMugshotPhotoProxy({
      req: { method: 'GET', query: { leeBookingId: '1037114' } },
      res: good.res,
      fetcher,
    });
    expect(good.getResult().statusCode).toBe(200);
    expect(good.getResult().headers['Content-Type']).toBe('image/jpeg');
    expect(good.getResult().headers['Access-Control-Allow-Origin']).toBe('*');
    expect(Buffer.isBuffer(good.getResult().sentBody)).toBe(true);

    const bad = capture();
    await runMugshotPhotoProxy({
      req: { method: 'GET', query: { leeBookingId: '../admin' } },
      res: bad.res,
      fetcher,
    });
    expect(bad.getResult().statusCode).toBe(400);
  });

  it('serves Texas DPS embedded base64 JPEG mugshots via ?txDpsPage=...&txDpsId=<digits> and normalizes image/JPG + retries 415', async () => {
    const makeRes = () => {
      const headers: Record<string, string> = {};
      let statusCode = 0;
      const res: ProxyResponseLike = {
        status(code: number) {
          statusCode = code;
          return res;
        },
        setHeader(name: string, value: string) {
          headers[name] = value;
        },
        send() {
          // noop
        },
        end() {
          // noop
        },
      };
      return { res, getStatus: () => statusCode, getHeaders: () => headers };
    };

    const jpegBytes = Buffer.from([0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10, 0x4a, 0x46, 0x49, 0x46, 0x00, 0x01]);
    const txFetcher: BinaryFetcher = async (url) => {
      expect(url).toBe('https://www.dps.texas.gov/Texas10MostWanted/MostWanted/StillWantedDetails?id=249');
      return new Response(
        `<img src="data:image/jpeg;base64,${jpegBytes.toString('base64')}" />`,
        { status: 200, headers: { 'content-type': 'text/html' } },
      );
    };
    const txCap = makeRes();
    await runMugshotPhotoProxy({
      req: { method: 'GET', query: { txDpsPage: 'StillWantedDetails', txDpsId: '249' } },
      res: txCap.res,
      fetcher: txFetcher,
    });
    expect(txCap.getStatus()).toBe(200);
    expect(txCap.getHeaders()['Content-Type']).toBe('image/jpeg');

    let attempt = 0;
    const retryFetcher: BinaryFetcher = async () => {
      attempt += 1;
      if (attempt === 1) {
        return new Response('WAF 415', { status: 415, headers: { 'content-type': 'text/html' } });
      }
      return new Response(jpegBytes, { status: 200, headers: { 'content-type': 'image/JPG' } });
    };
    const retryCap = makeRes();
    await runMugshotPhotoProxy({
      req: { method: 'GET', query: { url: 'https://www.ccsheriff.net/files/media/Personal-1.JPG' } },
      res: retryCap.res,
      fetcher: retryFetcher,
    });
    expect(attempt).toBe(2);
    expect(retryCap.getStatus()).toBe(200);
    expect(retryCap.getHeaders()['Content-Type']).toBe('image/jpeg');
  });
});

describe('CanadianCountyOkBookingAdapter (Oklahoma City Metro)', () => {
  it('normalizes live Canadian County OK bookings with ccsheriff.net mugshots into Oklahoma City', async () => {
    const fetcher: HttpFetcher = async () =>
      mockJsonResponse({
        inmatesSlider: {
          data: [
            {
              BookingID: '55935',
              BookingDate: '2026-12-04T19:36:00',
              FullName: 'EXAMPLE, ALEX JORDAN',
              FName: 'ALEX',
              LName: 'EXAMPLE',
              Pic: 'Personal-177926-20261204.JPG',
              City: 'YUKON',
              State: 'OK',
              Zip: '73099',
              Charges: 'ASSAULT AND BATTERY<br> &bull; PUBLIC INTOXICATION',
            },
          ],
        },
      });

    const now = new Date('2026-12-04T22:00:00Z');
    const adapter = new CanadianCountyOkBookingAdapter({ id: 'ccso_ok', limit: 10 }, fetcher, () => now);
    const records = await adapter.fetchRecords(new Date('2026-11-20T00:00:00Z'));
    expect(records).toHaveLength(1);
    const normalized = normalizeCrimeRecord(records[0], now);
    expect(normalized?.citySlug).toBe('oklahoma_city');
    expect(normalized?.stateCode).toBe('OK');
    expect(normalized?.hasMugshot).toBe(true);
    expect(normalized?.allegedOffender?.bookingPhotoUrl).toBe(
      'https://www.ccsheriff.net/files/media/Personal-177926-20261204.JPG',
    );
    expect(normalized?.allegedOffender?.charges).toEqual([
      'ASSAULT AND BATTERY',
      'PUBLIC INTOXICATION',
    ]);
    expect(normalized?.allegedOffender?.disclaimer).toBe(PRESUMED_INNOCENT_DISCLAIMER);
  });
});
