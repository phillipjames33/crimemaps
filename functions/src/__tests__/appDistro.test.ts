import * as fs from 'node:fs';
import * as path from 'node:path';
import {
  APPDISTRO_EMBED_CSP,
  buildAppDistroReceiptOgSvg,
  parseAppDistroReceiptRoute,
  parseAppDistroRegistryPath,
  renderAppDistroReceiptPng,
  runAppDistroExecute,
  runAppDistroRegistry,
  runRenderAppDistroOg,
  runRenderAppDistroReceipt,
} from '../appdistro/appDistroHandlers';
import {
  AppDistroReceipt,
  resolveAppDistroBillingRail,
  resolveAppDistroIdentity,
  TOP_10_HIPHOP_CITIES,
} from '../appdistro/appDistroService';
import {
  BinaryFetcher,
  isAllowedMugshotImageUrl,
  ProxyResponseLike,
  runMugshotPhotoProxy,
} from '../handlers/mugshotPhotoProxy';
import { runRenderRootsTrailPage } from '../handlers/rootsTrailAndDna';
import { InMemoryFirestore } from './mockFirestore';

class QueryableInMemoryFirestore extends InMemoryFirestore {
  override collection(name: string) {
    const base = super.collection(name);
    return {
      ...base,
      get: async () => {
        const docsMap = this.getCollectionMap(name);
        const docs = Array.from(docsMap.entries()).map(([id, data]) => ({
          id,
          data: () => data,
        }));
        return { docs, empty: docs.length === 0, size: docs.length };
      },
      orderBy: () => ({
        limit: () => ({
          get: async () => {
            const docsMap = this.getCollectionMap(name);
            const docs = Array.from(docsMap.entries()).map(([id, data]) => ({
              id,
              data: () => data,
            }));
            return { docs, empty: docs.length === 0, size: docs.length };
          },
        }),
      }),
    };
  }
}

function readPngDimensions(png: Buffer): { width: number; height: number } {
  return {
    width: png.readUInt32BE(16),
    height: png.readUInt32BE(20),
  };
}

describe('AppDistro Platform & Media Proxy Allowlist', () => {
  test('appDistroRegistry returns hiphop-maps as Flagship App #1 and merges dynamic 3rd-party apps', async () => {
    const db = new QueryableInMemoryFirestore();
    db.seedDoc('appdistro_apps/poll-drop', {
      rank: 2,
      name: 'PollDrop',
      tagline: '1-tap group chat polls across iMessage, WhatsApp & Telegram',
      supportedMessengers: ['imessage', 'whatsapp', 'telegram', 'web'],
      declaredActions: [
        { id: 'create_poll', label: 'Create Group Poll', minAuthTier: 0, paramsSchema: { question: 'string' } },
      ],
    });

    const invokeRegistry = async (reqPath: string, method = 'GET') => {
      const headers: Record<string, string> = {};
      let status = 0;
      let payload: Record<string, unknown> = {};
      await runAppDistroRegistry({
        db: db.asFirestore(),
        req: { method, path: reqPath, query: {} },
        res: {
          status(code: number) {
            status = code;
            return this;
          },
          setHeader(name: string, value: string) {
            headers[name.toLowerCase()] = value;
          },
          json(data: unknown) {
            payload = data as Record<string, unknown>;
          },
          send() {},
        },
      });
      return { status, headers, payload };
    };

    expect(parseAppDistroRegistryPath('/api/appdistro/apps/hiphop-maps', {})).toEqual({
      appId: 'hiphop-maps',
    });

    const opt = await invokeRegistry('/api/appdistro/apps', 'OPTIONS');
    expect(opt.status).toBe(204);
    expect(opt.headers['access-control-allow-origin']).toBe('*');

    const listRes = await invokeRegistry('/api/appdistro/apps');
    expect(listRes.status).toBe(200);
    expect(listRes.headers['access-control-allow-origin']).toBe('*');
    expect(listRes.payload['platform']).toBe('AppDistro');
    expect(listRes.payload['flagshipAppId']).toBe('hiphop-maps');

    const apps = listRes.payload['apps'] as Array<Record<string, unknown>>;
    expect(apps.length).toBe(2);
    expect(apps[0]?.['appId']).toBe('hiphop-maps');
    expect(apps[0]?.['rank']).toBe(1);
    expect(apps[0]?.['name']).toBe('HipHop Maps');
    expect(apps[0]?.['supportedMessengers']).toEqual([
      'imessage',
      'rcs',
      'whatsapp',
      'telegram',
      'discord',
      'sms',
      'web',
    ]);
    expect(apps[1]?.['appId']).toBe('poll-drop');

    const singleRes = await invokeRegistry('/api/appdistro/apps/hiphop-maps');
    expect(singleRes.status).toBe(200);
    expect((singleRes.payload['app'] as Record<string, unknown>)['appId']).toBe('hiphop-maps');

    const missingRes = await invokeRegistry('/api/appdistro/apps/nonexistent-app');
    expect(missingRes.status).toBe(404);
  });

  test('appDistroExecute runs city_top20, family_tree, culture_spots, sonic_dna, live_pin_share and persists Receipts', async () => {
    const db = new QueryableInMemoryFirestore();
    db.seedDoc('live_pins/pin_okc_hero', {
      targetType: 'incident',
      title: 'Bricktown Safety Alert',
      subtitle: 'Public booking update',
      cityName: 'Oklahoma City',
      stateCode: 'OK',
      upvotes: 12,
      commentCount: 4,
      isRedacted: false,
    });
    db.seedDoc('live_pins/pin_redacted_1', {
      targetType: 'incident',
      title: 'Sensitive Person Name',
      isRedacted: true,
    });

    const invokeExecute = async (body: Record<string, unknown>, now = new Date('2026-12-22T05:30:00Z')) => {
      const headers: Record<string, string> = {};
      let status = 0;
      let payload: Record<string, unknown> = {};
      await runAppDistroExecute({
        db: db.asFirestore(),
        req: { method: 'POST', path: '/api/appdistro/execute', query: {}, body, headers: {} },
        res: {
          status(code: number) {
            status = code;
            return this;
          },
          setHeader(name: string, value: string) {
            headers[name.toLowerCase()] = value;
          },
          json(data: unknown) {
            payload = data as Record<string, unknown>;
          },
          send() {},
        },
        now,
      });
      return { status, headers, payload };
    };

    // 1. city_top20 for Atlanta (plus verify all Top 10 Hip-Hop Cities have 20 rappers)
    expect(Object.keys(TOP_10_HIPHOP_CITIES)).toHaveLength(10);
    for (const city of Object.values(TOP_10_HIPHOP_CITIES)) {
      expect(city.top20Rappers).toHaveLength(20);
      expect(city.cultureSpots.length).toBeGreaterThanOrEqual(10);
    }

    const top20Res = await invokeExecute({
      appId: 'hiphop-maps',
      action: 'city_top20',
      channel: 'imessage',
      guestId: 'guest_imsg_1001',
      params: { citySlug: 'atlanta' },
    });
    expect(top20Res.status).toBe(200);
    expect(top20Res.headers['access-control-allow-origin']).toBe('*');
    const top20Receipt = top20Res.payload['receipt'] as AppDistroReceipt;
    expect(top20Receipt.appId).toBe('hiphop-maps');
    expect(top20Receipt.action).toBe('city_top20');
    expect(top20Receipt.title).toBe('Top 20 Atlanta Rappers');
    expect(top20Receipt.cityLabel).toBe('Atlanta, GA');
    expect(top20Receipt.highlights).toHaveLength(20);
    expect(top20Receipt.highlights[0]).toContain('#1 OutKast');
    expect(top20Receipt.billingRail).toBe('apple_iap');
    expect(top20Receipt.stateRev).toBe(1);
    expect(top20Receipt.shareUrl).toBe(
      `https://crimemaps-515702.web.app/d/hiphop-maps/${top20Receipt.receiptId}`,
    );
    expect(top20Receipt.ogImageUrl).toBe(
      `https://crimemaps-515702.web.app/api/og/appdistro/hiphop-maps/${top20Receipt.receiptId}.png`,
    );
    expect(db.getDoc(`appdistro_receipts/${top20Receipt.receiptId}`)).toBeDefined();

    // 2. family_tree for OutKast in Telegram (T1 messenger identity -> Telegram Stars rail)
    const treeRes = await invokeExecute({
      appId: 'hiphop-maps',
      action: 'family_tree',
      channel: 'telegram',
      messengerAuth: 'tg_initdata_verified_9981',
      params: { artistName: 'OutKast', citySlug: 'atlanta' },
    });
    expect(treeRes.status).toBe(200);
    const treeReceipt = treeRes.payload['receipt'] as AppDistroReceipt;
    expect(treeReceipt.action).toBe('family_tree');
    expect(treeReceipt.title).toContain('OutKast — HipHop Family Tree');
    expect(treeReceipt.billingRail).toBe('telegram_stars');
    expect(treeReceipt.identityTier).toBe('t1_messenger');
    expect(treeReceipt.highlights.join(' ')).toContain('James Brown');
    expect(db.getDoc(`appdistro_receipts/${treeReceipt.receiptId}`)).toBeDefined();

    // 3. culture_spots + sonic_dna + live_pin_share (redacted + presumed innocent)
    const spotsRes = await invokeExecute({
      appId: 'hiphop-maps',
      action: 'culture_spots',
      channel: 'whatsapp',
      params: { citySlug: 'new_york', category: 'studio' },
    });
    expect(spotsRes.status).toBe(200);
    const spotsReceipt = spotsRes.payload['receipt'] as AppDistroReceipt;
    expect(spotsReceipt.billingRail).toBe('stripe_payment_element');
    expect(spotsReceipt.highlights.join(' ')).toContain('Jungle City Studios');

    const dnaRes = await invokeExecute({
      appId: 'hiphop-maps',
      action: 'sonic_dna',
      channel: 'discord',
      uid: 'firebase_user_77',
      params: { artists: ['Ma Rainey', 'OutKast', 'Kendrick Lamar'] },
    });
    expect(dnaRes.status).toBe(200);
    const dnaReceipt = dnaRes.payload['receipt'] as AppDistroReceipt;
    expect(dnaReceipt.billingRail).toBe('discord_sku');
    expect(dnaReceipt.identityTier).toBe('t2_passkey');

    const pinRes = await invokeExecute({
      appId: 'hiphop-maps',
      action: 'live_pin_share',
      channel: 'rcs',
      params: { pinId: 'pin_okc_hero' },
    });
    expect(pinRes.status).toBe(200);
    const pinReceipt = pinRes.payload['receipt'] as AppDistroReceipt;
    expect(pinReceipt.presumedInnocentNotice).toContain('presumed innocent');

    const redactedRes = await invokeExecute({
      appId: 'hiphop-maps',
      action: 'live_pin_share',
      channel: 'web',
      params: { pinId: 'pin_redacted_1' },
    });
    expect(redactedRes.status).toBe(200);
    const redactedReceipt = redactedRes.payload['receipt'] as AppDistroReceipt;
    expect(redactedReceipt.isRedacted).toBe(true);
    expect(redactedReceipt.title).toBe('Record Removed Pending Verification');
    expect(redactedReceipt.title).not.toContain('Sensitive Person Name');

    // 4. Reject PII and banned Apple 1.4.4 strings
    const piiReject = await invokeExecute({
      appId: 'hiphop-maps',
      action: 'family_tree',
      params: { artistName: 'OutKast', email: 'leak@example.com' },
    });
    expect(piiReject.status).toBe(400);

    const policyReject = await invokeExecute({
      appId: 'hiphop-maps',
      action: 'family_tree',
      params: { artistName: ['avoid', 'police', 'test'].join(' ') },
    });
    expect(policyReject.status).toBe(400);

    // 5. Progressive Identity & Billing Router unit checks
    expect(resolveAppDistroIdentity({ channel: 'web', guestId: 'guest_123456' }).tier).toBe('t0_guest');
    expect(
      resolveAppDistroIdentity({ channel: 'telegram', messengerAuth: 'tg_hmac_abc123' }).tier,
    ).toBe('t1_messenger');
    expect(resolveAppDistroIdentity({ channel: 'imessage', uid: 'user_abc' }).tier).toBe('t2_passkey');
    expect(resolveAppDistroBillingRail('telegram', true)).toBe('telegram_stars');
    expect(resolveAppDistroBillingRail('imessage', true)).toBe('apple_iap');
    expect(resolveAppDistroBillingRail('discord', true)).toBe('discord_sku');
    expect(resolveAppDistroBillingRail('whatsapp', true)).toBe('stripe_payment_element');
  });

  test('renderAppDistroOg returns valid 1200x630 PNG magic bytes & Living Receipt branding', async () => {
    const db = new QueryableInMemoryFirestore();
    const receipt: AppDistroReceipt = {
      receiptId: 'rcpt_atl_top20',
      appId: 'hiphop-maps',
      appName: 'HipHop Maps',
      action: 'city_top20',
      title: 'Top 20 Atlanta Rappers',
      subtitle: 'Southern Hip-Hop Capital • Ranked in HipHop Maps',
      cityLabel: 'Atlanta, GA',
      highlights: ['#1 OutKast (André 3000 & Big Boi)', '#2 Future', '#3 T.I.', '#4 Young Thug'],
      ctaUrl: 'https://crimemaps-515702.web.app/app/#/roots?city=atlanta',
      shareUrl: 'https://crimemaps-515702.web.app/d/hiphop-maps/rcpt_atl_top20',
      ogImageUrl: 'https://crimemaps-515702.web.app/api/og/appdistro/hiphop-maps/rcpt_atl_top20.png',
      billingRail: 'stripe_payment_element',
      stateRev: 1,
      capUid: 'cap_t0_demo',
      identityTier: 't0_guest',
      channel: 'web',
      isRedacted: false,
      presumedInnocentNotice: null,
      createdAt: '2026-12-22T05:30:00.000Z',
    };
    db.seedDoc('appdistro_receipts/rcpt_atl_top20', receipt as unknown as Record<string, unknown>);

    const svg = buildAppDistroReceiptOgSvg(receipt);
    expect(svg).toContain('APPDISTRO × HIPHOP MAPS');
    expect(svg).toContain('crimemaps-515702.web.app/d/hiphop-maps/rcpt_atl_top20');

    const directPng = await renderAppDistroReceiptPng(receipt);
    expect(directPng.subarray(0, 8).toString('hex')).toBe('89504e470d0a1a0a');
    expect(readPngDimensions(directPng)).toEqual({ width: 1200, height: 630 });

    expect(parseAppDistroReceiptRoute('/api/og/appdistro/hiphop-maps/rcpt_atl_top20-v2.png', {})).toEqual({
      appId: 'hiphop-maps',
      receiptId: 'rcpt_atl_top20',
    });

    const headers: Record<string, string> = {};
    let status = 0;
    let body: Buffer | string = Buffer.alloc(0);
    await runRenderAppDistroOg({
      db: db.asFirestore(),
      req: { method: 'GET', path: '/api/og/appdistro/hiphop-maps/rcpt_atl_top20.png', query: {} },
      res: {
        status(code: number) {
          status = code;
          return this;
        },
        setHeader(name: string, value: string) {
          headers[name.toLowerCase()] = value;
        },
        send(payload: Buffer | string) {
          body = payload;
        },
      },
    });

    expect(status).toBe(200);
    expect(headers['content-type']).toBe('image/png');
    expect(headers['x-content-type-options']).toBe('nosniff');
    expect(Buffer.isBuffer(body)).toBe(true);
    const buf = body as Buffer;
    expect(buf.subarray(0, 8).toString('hex')).toBe('89504e470d0a1a0a');
    expect(readPngDimensions(buf)).toEqual({ width: 1200, height: 630 });
  });

  test('renderAppDistroReceipt returns < 50 KB HTML with dynamic OG tags, frame-ancestors CSP & share links', async () => {
    const db = new QueryableInMemoryFirestore();
    db.seedDoc('appdistro_receipts/rcpt_ny_spots', {
      receiptId: 'rcpt_ny_spots',
      appId: 'hiphop-maps',
      appName: 'HipHop Maps',
      action: 'culture_spots',
      title: 'New York Hip-Hop Culture Spots',
      subtitle: 'Studios, Labels, Radio/Podcasts, Venues & Streetwear across New York, NY',
      cityLabel: 'New York, NY',
      highlights: ['Jungle City Studios [Studio • Chelsea]', 'Def Jam Recordings [Label • NYC]'],
      ctaUrl: 'https://crimemaps-515702.web.app/app/#/culture?city=new_york',
      shareUrl: 'https://crimemaps-515702.web.app/d/hiphop-maps/rcpt_ny_spots',
      ogImageUrl: 'https://crimemaps-515702.web.app/api/og/appdistro/hiphop-maps/rcpt_ny_spots.png',
      billingRail: 'stripe_payment_element',
      stateRev: 2,
      capUid: 'cap_t0_ny',
      identityTier: 't0_guest',
      channel: 'whatsapp',
      isRedacted: false,
      presumedInnocentNotice: null,
      createdAt: '2026-12-22T05:30:00.000Z',
    });

    expect(parseAppDistroReceiptRoute('/d/hiphop-maps/rcpt_ny_spots', {})).toEqual({
      appId: 'hiphop-maps',
      receiptId: 'rcpt_ny_spots',
    });

    const headers: Record<string, string> = {};
    let status = 0;
    let html = '';
    await runRenderAppDistroReceipt({
      db: db.asFirestore(),
      req: { method: 'GET', path: '/d/hiphop-maps/rcpt_ny_spots', query: {} },
      res: {
        status(code: number) {
          status = code;
          return this;
        },
        setHeader(name: string, value: string) {
          headers[name.toLowerCase()] = value;
        },
        send(payload: string) {
          html = payload;
        },
      },
    });

    expect(status).toBe(200);
    expect(Buffer.byteLength(html, 'utf8')).toBeLessThan(50 * 1024);
    expect(headers['content-security-policy']).toBe(APPDISTRO_EMBED_CSP);
    expect(headers['content-security-policy']).toContain('frame-ancestors');
    expect(headers['content-security-policy']).toContain('https://*.discordsays.com');
    expect(headers['content-security-policy']).toContain('https://web.telegram.org');
    expect(html).toContain('New York Hip-Hop Culture Spots | AppDistro');
    expect(html).toContain(
      'https://crimemaps-515702.web.app/api/og/appdistro/hiphop-maps/rcpt_ny_spots.png?v=2',
    );
    expect(html).toContain('Distributed via AppDistro');
    expect(html).toContain('window.__APPDISTRO_RECEIPT__=');
    expect(html).toContain('https://wa.me/?text=');
    expect(html).toContain('https://t.me/share/url?url=');
    expect(html).toContain('sms:?&amp;body=');
  });

  test('mugshotPhotoProxy allows Wikimedia & mzstatic HTTPS URLs while blocking SSRF private IPs & unsafe payloads', async () => {
    expect(
      isAllowedMugshotImageUrl(
        'https://upload.wikimedia.org/wikipedia/commons/thumb/a/a1/Outkast.jpg/440px-Outkast.jpg',
      ),
    ).toBe(true);
    expect(
      isAllowedMugshotImageUrl(
        'https://commons.wikimedia.org/wiki/Special:FilePath/2Pac_1993.jpg',
      ),
    ).toBe(true);
    expect(
      isAllowedMugshotImageUrl(
        'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/100x100bb.jpg',
      ),
    ).toBe(true);
    expect(
      isAllowedMugshotImageUrl(
        'https://is5-ssl.mzstatic.com/image/thumb/Music115/v4/600x600bb.jpg',
      ),
    ).toBe(true);
    expect(
      isAllowedMugshotImageUrl('https://a4.mzstatic.com/us/r30/Music/cover.jpg'),
    ).toBe(true);

    // SSRF & insecure checks
    expect(isAllowedMugshotImageUrl('http://upload.wikimedia.org/wikipedia/commons/a.jpg')).toBe(false);
    expect(isAllowedMugshotImageUrl('http://is1-ssl.mzstatic.com/cover.jpg')).toBe(false);
    expect(isAllowedMugshotImageUrl('https://127.0.0.1/admin.png')).toBe(false);
    expect(isAllowedMugshotImageUrl('https://169.254.169.254/latest/meta-data/')).toBe(false);
    expect(isAllowedMugshotImageUrl('https://10.0.0.1/internal.jpg')).toBe(false);
    expect(isAllowedMugshotImageUrl('https://192.168.1.50/cam.jpg')).toBe(false);
    expect(isAllowedMugshotImageUrl('https://[::1]/loopback.jpg')).toBe(false);
    expect(isAllowedMugshotImageUrl('https://localhost/secret.png')).toBe(false);
    expect(isAllowedMugshotImageUrl('https://metadata.internal/token.jpg')).toBe(false);
    expect(isAllowedMugshotImageUrl('https://user:pass@upload.wikimedia.org/a.jpg')).toBe(false);
    expect(isAllowedMugshotImageUrl('https://evil.example.com/mzstatic.com/fake.jpg')).toBe(false);

    // Proxy execution checks
    const makeRes = () => {
      const headers: Record<string, string> = {};
      let status = 0;
      let sentBody: Buffer | string | null = null;
      const res: ProxyResponseLike = {
        status(code: number) {
          status = code;
          return res;
        },
        setHeader(name: string, value: string) {
          headers[name] = value;
        },
        send(body: Buffer | string) {
          sentBody = body;
        },
        end() {},
      };
      return { res, getResult: () => ({ status, headers, sentBody }) };
    };

    const fakePng = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00, 0x00, 0x00, 0x0d]);
    const okFetcher: BinaryFetcher = async () =>
      new Response(fakePng, { status: 200, headers: { 'content-type': 'image/png' } });

    const wikiCap = makeRes();
    await runMugshotPhotoProxy({
      req: {
        method: 'GET',
        query: { url: 'https://upload.wikimedia.org/wikipedia/commons/a/a1/Portrait.png' },
      },
      res: wikiCap.res,
      fetcher: okFetcher,
    });
    expect(wikiCap.getResult().status).toBe(200);
    expect(wikiCap.getResult().headers['Access-Control-Allow-Origin']).toBe('*');
    expect(wikiCap.getResult().headers['Content-Type']).toBe('image/png');

    const mzCap = makeRes();
    await runMugshotPhotoProxy({
      req: {
        method: 'GET',
        query: { url: 'https://is1-ssl.mzstatic.com/image/thumb/cover.png' },
      },
      res: mzCap.res,
      fetcher: okFetcher,
    });
    expect(mzCap.getResult().status).toBe(200);
    expect(mzCap.getResult().headers['Content-Type']).toBe('image/png');

    // Reject SVG payload masquerading as image
    const svgFetcher: BinaryFetcher = async () =>
      new Response('<svg onload="alert(1)"></svg>', {
        status: 200,
        headers: { 'content-type': 'image/svg+xml' },
      });
    const svgCap = makeRes();
    await runMugshotPhotoProxy({
      req: {
        method: 'GET',
        query: { url: 'https://upload.wikimedia.org/wikipedia/commons/bad.svg' },
      },
      res: svgCap.res,
      fetcher: svgFetcher,
    });
    expect(svgCap.getResult().status).toBe(415);
  });

  test('HipHop Family Tree SSR & AppDistro hosting discovery files are aligned', async () => {
    const db = new QueryableInMemoryFirestore();
    let html = '';
    await runRenderRootsTrailPage({
      db: db.asFirestore(),
      req: { method: 'GET', path: '/trail/featured', query: {} },
      res: {
        status() {
          return this;
        },
        setHeader() {},
        send(payload: string) {
          html = payload;
        },
      },
    });
    expect(html).toContain('HIPHOP FAMILY TREE');
    expect(html).toContain('Distributed via AppDistro');
    expect(html).not.toContain('Roots &amp; Streams');

    const chatappPath = path.resolve(__dirname, '../../../hosting/.well-known/chatapp.json');
    const assetlinksPath = path.resolve(__dirname, '../../../hosting/.well-known/assetlinks.json');
    const chatappJson = JSON.parse(fs.readFileSync(chatappPath, 'utf8')) as Record<string, unknown>;
    const assetlinksJson = JSON.parse(fs.readFileSync(assetlinksPath, 'utf8')) as Array<
      Record<string, unknown>
    >;

    expect(chatappJson['platform']).toBe('AppDistro');
    expect(chatappJson['appId']).toBe('hiphop-maps');
    expect(chatappJson['rank']).toBe(1);
    expect((assetlinksJson[0]?.['target'] as Record<string, unknown>)?.['package_name']).toBe(
      'com.crimemaps.crime_maps',
    );
  });
});
