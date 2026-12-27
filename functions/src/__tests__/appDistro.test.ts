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
  runAppDistroSubmitApp,
  runRenderAppDistroOg,
  runRenderAppDistroReceipt,
} from '../appdistro/appDistroHandlers';
import {
  APPSTORE_411_ORIGIN,
  AppDistroReceipt,
  buildDefaultAppDistroReceipt,
  buildMessengerShareLinks,
  buildTop20DebateReceipt,
  buildTop20DjDebateReceipt,
  buildTop20ProducerDebateReceipt,
  getAppDistroReceipt,
  HIPHOP_MAPS_ORIGIN,
  parseDebateCitySlug,
  parseDjDebateCitySlug,
  parseProducerDebateCitySlug,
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

describe('411 AppStore Platform & Media Proxy Allowlist', () => {
  test('appDistroRegistry returns hiphop-maps as Flagship App #1 with canonical origins and merges dynamic 3rd-party apps', async () => {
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

    const invokeRegistry = async (
      reqPath: string,
      method = 'GET',
      reqHeaders: Record<string, string | string[] | undefined> = {},
    ) => {
      const headers: Record<string, string> = {};
      let status = 0;
      let payload: Record<string, unknown> = {};
      await runAppDistroRegistry({
        db: db.asFirestore(),
        req: { method, path: reqPath, query: {}, headers: reqHeaders },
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

    expect(HIPHOP_MAPS_ORIGIN).toBe('https://hiphopmaps.com');
    expect(APPSTORE_411_ORIGIN).toBe('https://411appstore.com');

    expect(parseAppDistroRegistryPath('/api/appdistro/apps/hiphop-maps', {})).toEqual({
      appId: 'hiphop-maps',
    });

    const opt = await invokeRegistry('/api/appdistro/apps', 'OPTIONS');
    expect(opt.status).toBe(204);
    expect(opt.headers['access-control-allow-origin']).toBe('*');

    for (const allowedOrigin of [
      'https://hiphopmaps.com',
      'https://411appstore.com',
      'https://appstore-411.web.app',
      'https://crimemaps-515702.web.app',
    ]) {
      const corsRes = await invokeRegistry('/api/appdistro/apps', 'OPTIONS', { origin: allowedOrigin });
      expect(corsRes.status).toBe(204);
      expect(corsRes.headers['access-control-allow-origin']).toBe(allowedOrigin);
    }

    const listRes = await invokeRegistry('/api/appdistro/apps');
    expect(listRes.status).toBe(200);
    expect(listRes.headers['access-control-allow-origin']).toBe('*');
    expect(listRes.payload['platform']).toBe('411 AppStore');
    expect(listRes.payload['flagshipAppId']).toBe('hiphop-maps');

    const apps = listRes.payload['apps'] as Array<Record<string, unknown>>;
    expect(apps.length).toBe(2);
    expect(apps[0]?.['appId']).toBe('hiphop-maps');
    expect(apps[0]?.['rank']).toBe(1);
    expect(apps[0]?.['name']).toBe('HipHop Maps');
    expect(apps[0]?.['entryUrl']).toBe('https://hiphopmaps.com/app/');
    expect(apps[0]?.['microShellUrl']).toBe('https://411appstore.com/d/hiphop-maps/');
    expect(apps[0]?.['allowedOrigins']).toEqual(
      expect.arrayContaining([
        'https://hiphopmaps.com',
        'https://411appstore.com',
        'https://appstore-411.web.app',
        'https://crimemaps-515702.web.app',
      ]),
    );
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

    // 1. city_top20 for Atlanta (plus verify all Top 10 Hip-Hop Cities have 20 rappers, 20 DJs & 20 producers)
    expect(Object.keys(TOP_10_HIPHOP_CITIES)).toHaveLength(10);
    for (const city of Object.values(TOP_10_HIPHOP_CITIES)) {
      expect(city.top20Rappers).toHaveLength(20);
      expect(city.top20Djs).toHaveLength(20);
      expect(city.top20Producers).toHaveLength(20);
      expect(new Set(city.top20Producers).size).toBe(20);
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
    expect(top20Receipt.highlights[1]).toContain('#2 T.I.');
    expect(top20Receipt.highlights[2]).toContain('#3 Future');
    expect(top20Receipt.highlights[3]).toContain('#4 Gucci Mane');
    expect(top20Receipt.highlights[4]).toContain('#5 Young Thug');
    expect(top20Receipt.billingRail).toBe('apple_iap');
    expect(top20Receipt.stateRev).toBe(1);
    expect(top20Receipt.ctaUrl).toBe('https://hiphopmaps.com/app/#/roots?city=atlanta');
    expect(top20Receipt.shareUrl).toBe(
      `https://411appstore.com/d/hiphop-maps/${top20Receipt.receiptId}`,
    );
    expect(top20Receipt.ogImageUrl).toBe(
      `https://411appstore.com/api/og/appdistro/hiphop-maps/${top20Receipt.receiptId}.png`,
    );
    expect(db.getDoc(`appdistro_receipts/${top20Receipt.receiptId}`)).toBeDefined();

    // 1b. city_top20_djs for Atlanta via POST /api/appdistro/execute
    const top20DjsRes = await invokeExecute({
      appId: 'hiphop-maps',
      action: 'city_top20_djs',
      channel: 'telegram',
      messengerAuth: 'tg_initdata_dj_1002',
      params: { citySlug: 'atlanta' },
    });
    expect(top20DjsRes.status).toBe(200);
    const top20DjsReceipt = top20DjsRes.payload['receipt'] as AppDistroReceipt;
    expect(top20DjsReceipt.appId).toBe('hiphop-maps');
    expect(top20DjsReceipt.action).toBe('city_top20_djs');
    expect(top20DjsReceipt.title).toBe('Top 20 Atlanta DJs');
    expect(top20DjsReceipt.cityLabel).toBe('Atlanta, GA');
    expect(top20DjsReceipt.highlights).toHaveLength(20);
    expect(top20DjsReceipt.highlights[0]).toBe('#1 DJ Drama');
    expect(top20DjsReceipt.highlights[1]).toBe('#2 DJ Toomp');
    expect(top20DjsReceipt.highlights[2]).toBe('#3 DJ Scream');
    expect(top20DjsReceipt.highlights[3]).toBe('#4 DJ Esco');
    expect(top20DjsReceipt.highlights[4]).toBe('#5 Greg Street');
    expect(top20DjsReceipt.billingRail).toBe('telegram_stars');
    expect(db.getDoc(`appdistro_receipts/${top20DjsReceipt.receiptId}`)).toBeDefined();

    // 1c. city_top20_producers for Atlanta via POST /api/appdistro/execute
    const top20ProducersRes = await invokeExecute({
      appId: 'hiphop-maps',
      action: 'city_top20_producers',
      channel: 'whatsapp',
      guestId: 'guest_wa_prod_1003',
      params: { citySlug: 'atlanta' },
    });
    expect(top20ProducersRes.status).toBe(200);
    const top20ProducersReceipt = top20ProducersRes.payload['receipt'] as AppDistroReceipt;
    expect(top20ProducersReceipt.appId).toBe('hiphop-maps');
    expect(top20ProducersReceipt.action).toBe('city_top20_producers');
    expect(top20ProducersReceipt.title).toBe('Top 20 Atlanta Producers');
    expect(top20ProducersReceipt.cityLabel).toBe('Atlanta, GA');
    expect(top20ProducersReceipt.highlights).toHaveLength(20);
    expect(top20ProducersReceipt.highlights[0]).toBe('#1 Metro Boomin');
    expect(top20ProducersReceipt.highlights[1]).toBe('#2 Organized Noize');
    expect(top20ProducersReceipt.highlights[2]).toBe('#3 Zaytoven');
    expect(top20ProducersReceipt.highlights[3]).toBe('#4 Mike WiLL Made-It');
    expect(top20ProducersReceipt.highlights[4]).toBe('#5 Jermaine Dupri');
    expect(top20ProducersReceipt.billingRail).toBe('stripe_payment_element');
    expect(db.getDoc(`appdistro_receipts/${top20ProducersReceipt.receiptId}`)).toBeDefined();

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
    expect(pinReceipt.ctaUrl).toBe('https://hiphopmaps.com/p/pin_okc_hero');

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
    expect(redactedReceipt.ctaUrl).toBe('https://hiphopmaps.com/removal.html');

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
      ctaUrl: 'https://hiphopmaps.com/app/#/roots?city=atlanta',
      shareUrl: 'https://411appstore.com/d/hiphop-maps/rcpt_atl_top20',
      ogImageUrl: 'https://411appstore.com/api/og/appdistro/hiphop-maps/rcpt_atl_top20.png',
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
    expect(svg).toContain('411 APPSTORE × HIPHOP MAPS');
    expect(svg).toContain('411appstore.com/d/hiphop-maps/rcpt_atl_top20');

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
      ctaUrl: 'https://hiphopmaps.com/app/#/culture?city=new_york',
      shareUrl: 'https://411appstore.com/d/hiphop-maps/rcpt_ny_spots',
      ogImageUrl: 'https://411appstore.com/api/og/appdistro/hiphop-maps/rcpt_ny_spots.png',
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
    expect(html).toContain('New York Hip-Hop Culture Spots | 411 AppStore');
    expect(html).toContain(
      'https://411appstore.com/api/og/appdistro/hiphop-maps/rcpt_ny_spots.png?v=2',
    );
    expect(html).toContain('Distributed via 411 AppStore (411appstore.com)');
    expect(html).toContain('https://411appstore.com/.well-known/chatapp.json');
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

    const seenUserAgents: string[] = [];
    const fakePng = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00, 0x00, 0x00, 0x0d]);
    const okFetcher: BinaryFetcher = async (_url, init) => {
      if (init?.headers?.['User-Agent']) {
        seenUserAgents.push(init.headers['User-Agent']);
      }
      return new Response(fakePng, { status: 200, headers: { 'content-type': 'image/png' } });
    };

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
    expect(seenUserAgents[0]).toBe('HipHopMapsCivicSafety/1.0 (+https://hiphopmaps.com)');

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

  test('HipHop Family Tree SSR & 411 AppStore hosting discovery files are aligned', async () => {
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
    expect(html).toContain('Distributed via 411 AppStore &bull; 411appstore.com');
    expect(html).not.toContain('Roots &amp; Streams');

    const chatappPath = path.resolve(__dirname, '../../../hosting/.well-known/chatapp.json');
    const assetlinksPath = path.resolve(__dirname, '../../../hosting/.well-known/assetlinks.json');
    const chatappJson = JSON.parse(fs.readFileSync(chatappPath, 'utf8')) as Record<string, unknown>;
    const assetlinksJson = JSON.parse(fs.readFileSync(assetlinksPath, 'utf8')) as Array<
      Record<string, unknown>
    >;

    expect(['411 AppStore', 'AppDistro']).toContain(chatappJson['platform']);
    expect(chatappJson['appId']).toBe('hiphop-maps');
    expect(chatappJson['rank']).toBe(1);
    expect((assetlinksJson[0]?.['target'] as Record<string, unknown>)?.['package_name']).toBe(
      'com.crimemaps.crime_maps',
    );
  });

  test('HIPHOP_MAPS_ORIGIN and APPSTORE_411_ORIGIN honor environment overrides cleanly', () => {
    const prevHiphop = process.env.HIPHOP_MAPS_ORIGIN;
    const prevAppstore = process.env.APPSTORE_411_ORIGIN;
    try {
      process.env.HIPHOP_MAPS_ORIGIN = 'https://staging.hiphopmaps.com/';
      process.env.APPSTORE_411_ORIGIN = 'https://staging.411appstore.com/';
      const receipt = buildTop20DebateReceipt('atlanta');
      expect(receipt.ctaUrl).toBe('https://staging.hiphopmaps.com/app/#/map');
      expect(receipt.shareUrl).toBe('https://staging.411appstore.com/d/hiphop-maps/debate-atlanta');
      expect(receipt.ogImageUrl).toBe(
        'https://staging.411appstore.com/api/og/appdistro/hiphop-maps/debate-atlanta.png',
      );
    } finally {
      if (prevHiphop === undefined) delete process.env.HIPHOP_MAPS_ORIGIN;
      else process.env.HIPHOP_MAPS_ORIGIN = prevHiphop;
      if (prevAppstore === undefined) delete process.env.APPSTORE_411_ORIGIN;
      else process.env.APPSTORE_411_ORIGIN = prevAppstore;
    }
  });

  test('debate-atlanta & debate-new_york render 1200x630 Top 20 Debate OG PNGs and <50 KB Debate Receipt HTML across all 10 cities', async () => {
    const db = new QueryableInMemoryFirestore();

    for (const citySlug of Object.keys(TOP_10_HIPHOP_CITIES)) {
      const debateReceipt = buildTop20DebateReceipt(citySlug);
      const city = TOP_10_HIPHOP_CITIES[citySlug];
      expect(debateReceipt.receiptId).toBe(`debate-${citySlug}`);
      expect(debateReceipt.title).toBe(`${city.cityName.toUpperCase()} TOP 20 RAPPERS`);
      expect(debateReceipt.subtitle).toBe('WHO DID WE MISS? VOTE & DEBATE LIVE');

      const svg = buildAppDistroReceiptOgSvg(debateReceipt);
      expect(svg).toContain('411 APPSTORE × HIPHOP MAPS • TOP 20 DEBATE');
      expect(svg).toContain(`${city.cityName.toUpperCase()} TOP 20 RAPPERS`);
      expect(svg).toContain('WHO DID WE MISS? VOTE &amp; DEBATE LIVE');
      expect(svg).toContain(`411appstore.com/d/hiphop-maps/debate-${citySlug}`);
      for (let rank = 1; rank <= 5; rank++) {
        expect(svg).toContain(`#${rank}`);
      }
    }

    const testCityCases = [
      { slug: 'atlanta', headline: 'ATLANTA TOP 20 RAPPERS', firstArtist: 'OutKast' },
      { slug: 'new_york', headline: 'NEW YORK TOP 20 RAPPERS', firstArtist: 'The Notorious B.I.G.' },
    ];

    for (const testCase of testCityCases) {
      // 1. OG PNG verification (1200x630, valid PNG magic header)
      const ogHeaders: Record<string, string> = {};
      let ogStatus = 0;
      let ogBody: Buffer | string = Buffer.alloc(0);
      await runRenderAppDistroOg({
        db: db.asFirestore(),
        req: {
          method: 'GET',
          path: `/api/og/appdistro/hiphop-maps/debate-${testCase.slug}.png`,
          query: {},
        },
        res: {
          status(code: number) {
            ogStatus = code;
            return this;
          },
          setHeader(name: string, value: string) {
            ogHeaders[name.toLowerCase()] = value;
          },
          send(payload: Buffer | string) {
            ogBody = payload;
          },
        },
      });

      expect(ogStatus).toBe(200);
      expect(ogHeaders['content-type']).toBe('image/png');
      expect(Buffer.isBuffer(ogBody)).toBe(true);
      const pngBuf = ogBody as Buffer;
      expect(pngBuf.subarray(0, 8).toString('hex')).toBe('89504e470d0a1a0a');
      expect(readPngDimensions(pngBuf)).toEqual({ width: 1200, height: 630 });

      // 2. Debate Receipt Micro-Shell HTML (< 50 KB, dynamic og:image, Telegram/WhatsApp/SMS, CSP)
      const htmlHeaders: Record<string, string> = {};
      let htmlStatus = 0;
      let html = '';
      await runRenderAppDistroReceipt({
        db: db.asFirestore(),
        req: {
          method: 'GET',
          path: `/d/hiphop-maps/debate-${testCase.slug}`,
          query: {},
        },
        res: {
          status(code: number) {
            htmlStatus = code;
            return this;
          },
          setHeader(name: string, value: string) {
            htmlHeaders[name.toLowerCase()] = value;
          },
          send(payload: string) {
            html = payload;
          },
        },
      });

      expect(htmlStatus).toBe(200);
      expect(Buffer.byteLength(html, 'utf8')).toBeLessThan(50 * 1024);
      expect(htmlHeaders['content-security-policy']).toBe(APPDISTRO_EMBED_CSP);
      expect(htmlHeaders['content-security-policy']).toContain('frame-ancestors');
      expect(html).toContain(testCase.headline);
      expect(html).toContain(testCase.firstArtist);
      expect(html).toContain(
        `https://411appstore.com/api/og/appdistro/hiphop-maps/debate-${testCase.slug}.png`,
      );
      expect(html).toContain('Open Full Top 20 on HipHop Maps');
      expect(html).toContain('https://hiphopmaps.com/app/#/map');
      expect(html).toContain('https://t.me/share/url?url=');
      expect(html).toContain('https://wa.me/?text=');
      expect(html).toContain('sms:?&amp;body=');
    }
  });

  test('buildMessengerShareLinks generates WhatsApp, Telegram Share, Telegram Mini App, SMS & copyText', () => {
    const withBot = buildMessengerShareLinks({
      url: 'https://411appstore.com/d/hiphop-maps/debate-atlanta',
      text: 'Atlanta Top 20 Rappers — who did we miss?',
      telegramBotUsername: '@HipHopMapsBot',
    });

    expect(withBot.copyText).toBe(
      'Atlanta Top 20 Rappers — who did we miss? https://411appstore.com/d/hiphop-maps/debate-atlanta',
    );
    expect(withBot.whatsappUrl).toBe(
      `https://wa.me/?text=${encodeURIComponent(withBot.copyText)}`,
    );
    expect(withBot.telegramShareUrl).toBe(
      `https://t.me/share/url?url=${encodeURIComponent('https://411appstore.com/d/hiphop-maps/debate-atlanta')}&text=${encodeURIComponent('Atlanta Top 20 Rappers — who did we miss?')}`,
    );
    expect(withBot.telegramMiniAppUrl).toBe(
      'https://t.me/HipHopMapsBot?startapp=hiphop-maps__debate-atlanta',
    );
    expect(withBot.smsUrl).toBe(`sms:?&body=${encodeURIComponent(withBot.copyText)}`);

    const withoutBot = buildMessengerShareLinks({
      url: 'https://411appstore.com/d/hiphop-maps/debate-new_york',
      text: 'NYC Top 20',
    });
    expect(withoutBot.telegramMiniAppUrl).toBe(withoutBot.telegramShareUrl);
  });

  test('runAppDistroSubmitApp validates submissions, blocks SSRF/reserved slugs, rate-limits, and returns manifest template', async () => {
    const db = new QueryableInMemoryFirestore();

    const invokeSubmit = async (
      body: Record<string, unknown>,
      options: { method?: string; ip?: string; now?: Date } = {},
    ) => {
      const headers: Record<string, string> = {};
      let status = 0;
      let payload: Record<string, unknown> = {};
      await runAppDistroSubmitApp({
        db: db.asFirestore(),
        req: {
          method: options.method ?? 'POST',
          path: '/api/appdistro/submit',
          query: {},
          body,
          headers: options.ip ? { 'x-forwarded-for': options.ip } : {},
        },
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
        now: options.now ?? new Date('2026-12-22T22:00:00Z'),
      });
      return { status, headers, payload };
    };

    // 1. Valid submission
    const okRes = await invokeSubmit({
      appName: 'PollDrop Live',
      slug: 'polldrop-live',
      webUrl: 'https://polldrop.example.com/app',
      developerEmail: 'founder@polldrop.example.com',
      category: 'Social & Group Chat',
      tagline: '1-tap live group polls inside Telegram, WhatsApp & iMessage',
      actions: ['create_poll', { id: 'cast_vote', label: 'Cast Vote', params: ['pollId'] }],
    });

    expect(okRes.status).toBe(201);
    expect(okRes.headers['access-control-allow-origin']).toBe('*');
    expect(okRes.payload['ok']).toBe(true);
    expect(okRes.payload['status']).toBe('pending_review');
    const subId = okRes.payload['submissionId'] as string;
    expect(subId).toMatch(/^sub_/);
    const storedSub = db.getDoc(`appdistro_submissions/${subId}`);
    expect(storedSub).toBeDefined();
    expect(storedSub?.['status']).toBe('pending_review');
    expect(storedSub?.['slug']).toBe('polldrop-live');

    const manifest = okRes.payload['chatAppManifestTemplate'] as Record<string, unknown>;
    expect(manifest['platform']).toBe('411 AppStore');
    expect(manifest['appId']).toBe('polldrop-live');
    expect(manifest['entryUrl']).toBe('https://polldrop.example.com/app');
    expect(manifest['microShellUrl']).toBe('https://411appstore.com/d/polldrop-live/');
    expect(Array.isArray(okRes.payload['nextSteps'])).toBe(true);

    // 2. Reject invalid URLs & SSRF private hosts (400)
    const badUrls = [
      'http://insecure.example.com/app',
      'https://127.0.0.1/admin',
      'https://169.254.169.254/latest/meta-data/',
      'https://10.0.0.8/internal',
      'https://192.168.1.10/local',
      'https://localhost/dev',
      'https://[::1]/loopback',
      'https://metadata.internal/secret',
      'https://user:pass@example.com/app',
    ];
    for (const badUrl of badUrls) {
      const badRes = await invokeSubmit({
        appName: 'Bad Url App',
        slug: 'bad-url-app',
        webUrl: badUrl,
        developerEmail: 'dev@example.com',
        category: 'Utilities',
        tagline: 'Valid length tagline here',
      });
      expect(badRes.status).toBe(400);
      expect(badRes.payload['ok']).toBe(false);
    }

    // 3. Reject reserved slug `hiphop-maps` (409)
    const reservedRes = await invokeSubmit({
      appName: 'Clone App',
      slug: 'hiphop-maps',
      webUrl: 'https://clone.example.com/app',
      developerEmail: 'dev@example.com',
      category: 'Music & Culture',
      tagline: 'Attempting reserved slug',
    });
    expect(reservedRes.status).toBe(409);
    expect(reservedRes.payload['ok']).toBe(false);

    // 4. Reject invalid slug format & rate limit check
    const badSlugRes = await invokeSubmit({
      appName: 'Bad Slug',
      slug: 'Invalid_Slug!',
      webUrl: 'https://valid.example.com',
      developerEmail: 'dev@example.com',
      category: 'Utilities',
      tagline: 'Valid tagline text',
    });
    expect(badSlugRes.status).toBe(400);

    for (let i = 0; i < 5; i++) {
      const r = await invokeSubmit(
        {
          appName: `Rate Test ${i}`,
          slug: `rate-test-${i}`,
          webUrl: 'https://ratetest.example.com',
          developerEmail: 'burst@example.com',
          category: 'Utilities',
          tagline: 'Rate limit test application',
        },
        { ip: '203.0.113.55' },
      );
      expect(r.status).toBe(201);
    }
    const throttled = await invokeSubmit(
      {
        appName: 'Rate Test 6',
        slug: 'rate-test-6',
        webUrl: 'https://ratetest.example.com',
        developerEmail: 'burst@example.com',
        category: 'Utilities',
        tagline: 'Rate limit exceeded test',
      },
      { ip: '203.0.113.55' },
    );
    expect(throttled.status).toBe(429);

    // 5. Verify hosting/appdistro.html portal constraints & < 44 KB standalone budget
    const portalPath = path.resolve(__dirname, '../../../hosting/appdistro.html');
    const portalHtml = fs.readFileSync(portalPath, 'utf8');
    expect(Buffer.byteLength(portalHtml, 'utf8')).toBeLessThan(44 * 1024);
    expect(portalHtml).toContain('/api/og/appdistro/hiphop-maps/debate-');
    expect(portalHtml).toContain('debate-djs-');
    expect(portalHtml).toContain('debate-producers-');
    expect(portalHtml).toContain('Top 20 Rappers');
    expect(portalHtml).toContain('Top 20 DJs');
    expect(portalHtml).toContain('Top 20 Producers');
    expect(portalHtml).toContain('city_top20_djs');
    expect(portalHtml).toContain('city_top20_producers');
    expect(portalHtml).toContain('modeProducersBtn');
    expect(portalHtml).toMatch(/Claim.*Producer.*Pin|Claim Your Glowing Pin/i);
    expect(portalHtml).toContain('/api/appdistro/apps');
    expect(portalHtml).toContain('/api/appdistro/submit');
    expect(portalHtml).toContain('.well-known/chatapp.json');
  });

  test('debate-djs-atlanta & debate-djs-new_york render 1200x630 Top 20 DJs OG PNGs and <50 KB Debate Receipt HTML with /creators CTA across all 10 cities', async () => {
    const db = new QueryableInMemoryFirestore();

    expect(parseDebateCitySlug('debate-djs-atlanta')).toBeNull();
    expect(parseDjDebateCitySlug('debate-djs-atlanta')).toBe('atlanta');
    expect(parseDjDebateCitySlug('debate-djs-new_york')).toBe('new_york');

    const expectedTop5ByCity: Record<string, readonly string[]> = {
      atlanta: ['DJ Drama', 'DJ Toomp', 'DJ Scream', 'DJ Esco', 'Greg Street'],
      new_york: ['DJ Kool Herc', 'Grandmaster Flash', 'DJ Premier', 'Funkmaster Flex', 'Kid Capri'],
      chicago: ['DJ Timbuck2', 'DJ Pharris', 'DJ Victoriouz', 'DJ Rashad', 'DJ L'],
      los_angeles: ['Dr. Dre', 'DJ Quik', 'DJ Mustard', 'DJ Yella', 'The Alchemist'],
      detroit: ['J Dilla', 'DJ House Shoes', 'DJ Butter', 'DJ Dez', 'DJ Godfather'],
      memphis: ['DJ Paul', 'Juicy J', 'DJ Spanish Fly', 'DJ Squeeky', 'DJ Zirk'],
      houston: ['DJ Screw', 'OG Ron C', 'Michael "5000" Watts', 'DJ Mr. Rogers', 'DJ Chose'],
      dallas: ['DJ Spinderella', 'DJ Bay Bay', 'DJ Drop', 'DJ Kayotik', 'DJ Poizon Ivy'],
      miami: ['DJ Khaled', 'Mr. Mixx', 'DJ Craze', 'DJ Laz', 'DJ Irie'],
      philadelphia: ['DJ Jazzy Jeff', 'DJ Cash Money', 'Questlove', 'DJ Cosmic Kev', 'DJ Diamond Kuts'],
    };

    for (const citySlug of Object.keys(TOP_10_HIPHOP_CITIES)) {
      const djReceipt = buildTop20DjDebateReceipt(citySlug);
      const city = TOP_10_HIPHOP_CITIES[citySlug];
      expect(djReceipt.receiptId).toBe(`debate-djs-${citySlug}`);
      expect(djReceipt.action).toBe('top20_djs_debate');
      expect(djReceipt.title).toBe(`${city.cityName.toUpperCase()} TOP 20 DJS`);
      expect(djReceipt.subtitle).toBe('WHO RUNS THE TURNTABLES? VOTE & DEBATE LIVE');

      const expectedTop5 = expectedTop5ByCity[citySlug] ?? [];
      expect(djReceipt.highlights.slice(0, 5)).toEqual(
        expectedTop5.map((name, idx) => `#${idx + 1} ${name}`),
      );

      const svg = buildAppDistroReceiptOgSvg(djReceipt);
      expect(svg).toContain('411 APPSTORE × HIPHOP MAPS • TOP 20 DJS DEBATE');
      expect(svg).toContain(`${city.cityName.toUpperCase()} TOP 20 DJS`);
      expect(svg).toContain('WHO RUNS THE TURNTABLES? VOTE &amp; DEBATE LIVE');
      expect(svg).toContain(`411appstore.com/d/hiphop-maps/debate-djs-${citySlug}`);
      for (let rank = 1; rank <= 5; rank++) {
        expect(svg).toContain(`#${rank}`);
      }
    }

    const testCityCases = [
      {
        slug: 'atlanta',
        shortCity: 'Atlanta',
        headline: 'ATLANTA TOP 20 DJS',
        firstDj: 'DJ Drama',
      },
      {
        slug: 'new_york',
        shortCity: 'New York',
        headline: 'NEW YORK TOP 20 DJS',
        firstDj: 'DJ Kool Herc',
      },
    ];

    for (const testCase of testCityCases) {
      // 1. OG PNG verification (1200x630, valid PNG magic header)
      const ogHeaders: Record<string, string> = {};
      let ogStatus = 0;
      let ogBody: Buffer | string = Buffer.alloc(0);
      await runRenderAppDistroOg({
        db: db.asFirestore(),
        req: {
          method: 'GET',
          path: `/api/og/appdistro/hiphop-maps/debate-djs-${testCase.slug}.png`,
          query: {},
        },
        res: {
          status(code: number) {
            ogStatus = code;
            return this;
          },
          setHeader(name: string, value: string) {
            ogHeaders[name.toLowerCase()] = value;
          },
          send(payload: Buffer | string) {
            ogBody = payload;
          },
        },
      });

      expect(ogStatus).toBe(200);
      expect(ogHeaders['content-type']).toBe('image/png');
      expect(Buffer.isBuffer(ogBody)).toBe(true);
      const pngBuf = ogBody as Buffer;
      expect(pngBuf.subarray(0, 8).toString('hex')).toBe('89504e470d0a1a0a');
      expect(readPngDimensions(pngBuf)).toEqual({ width: 1200, height: 630 });

      // 2. Debate Receipt Micro-Shell HTML (< 50 KB, dynamic og:image, /creators CTA, Telegram/WhatsApp/SMS, CSP)
      const htmlHeaders: Record<string, string> = {};
      let htmlStatus = 0;
      let html = '';
      await runRenderAppDistroReceipt({
        db: db.asFirestore(),
        req: {
          method: 'GET',
          path: `/d/hiphop-maps/debate-djs-${testCase.slug}`,
          query: {},
        },
        res: {
          status(code: number) {
            htmlStatus = code;
            return this;
          },
          setHeader(name: string, value: string) {
            htmlHeaders[name.toLowerCase()] = value;
          },
          send(payload: string) {
            html = payload;
          },
        },
      });

      expect(htmlStatus).toBe(200);
      expect(Buffer.byteLength(html, 'utf8')).toBeLessThan(50 * 1024);
      expect(htmlHeaders['content-security-policy']).toBe(APPDISTRO_EMBED_CSP);
      expect(htmlHeaders['content-security-policy']).toContain('frame-ancestors');
      expect(html).toContain(testCase.headline);
      expect(html).toContain(testCase.firstDj);
      expect(html).toContain(
        `https://411appstore.com/api/og/appdistro/hiphop-maps/debate-djs-${testCase.slug}.png`,
      );
      expect(html).toContain('Open Top 20 DJs on HipHop Maps');
      expect(html).toContain('https://hiphopmaps.com/app/#/map');
      expect(html).toContain('href="https://hiphopmaps.com/creators"');
      expect(html).toContain(`DJ in ${testCase.shortCity}? Claim Your Glowing Pin →`);
      expect(html).toContain('https://t.me/share/url?url=');
      expect(html).toContain('https://wa.me/?text=');
      expect(html).toContain('sms:?&amp;body=');
    }
  });

  test('debate-producers-atlanta & debate-producers-new_york render 1200x630 Top 20 Producers OG PNGs and <50 KB Debate Receipt HTML with /creators CTA across all 10 cities', async () => {
    const db = new QueryableInMemoryFirestore();

    expect(parseDebateCitySlug('debate-producers-atlanta')).toBeNull();
    expect(parseDjDebateCitySlug('debate-producers-atlanta')).toBeNull();
    expect(parseProducerDebateCitySlug('debate-producers-atlanta')).toBe('atlanta');
    expect(parseProducerDebateCitySlug('debate-producers-new_york')).toBe('new_york');

    const expectedTop5ByCity: Record<string, readonly string[]> = {
      atlanta: ['Metro Boomin', 'Organized Noize', 'Zaytoven', 'Mike WiLL Made-It', 'Jermaine Dupri'],
      new_york: ['RZA', 'DJ Premier', 'Pete Rock', 'Havoc', 'Just Blaze'],
      chicago: ['Kanye West', 'No I.D.', 'Young Chop', 'Traxster', 'DJ L'],
      los_angeles: ['Dr. Dre', 'DJ Quik', 'Mustard', 'Hit-Boy', 'Madlib'],
      detroit: ['J Dilla', 'Eminem', 'Mr. Porter', 'Helluva', 'Black Milk'],
      memphis: ['DJ Paul', 'Juicy J', 'Tay Keith', 'Drumma Boy', 'Hitkidd'],
      houston: ['Mike Dean', 'Pimp C', 'DJ Screw', 'Mr. Lee', 'N.O. Joe'],
      dallas: ['S1 (Symbolyc One)', 'Cardo', 'Play-N-Skillz', 'The D.O.C.', 'Jah Born'],
      miami: ['Scott Storch', 'Cool & Dre', 'The Runners', 'Jim Jonsin', 'Ronny J'],
      philadelphia: ['Questlove', 'DJ Jazzy Jeff', 'Don Cannon', 'F1LTHY', 'Jahlil Beats'],
    };

    for (const citySlug of Object.keys(TOP_10_HIPHOP_CITIES)) {
      const producerReceipt = buildTop20ProducerDebateReceipt(citySlug);
      const city = TOP_10_HIPHOP_CITIES[citySlug];
      expect(producerReceipt.receiptId).toBe(`debate-producers-${citySlug}`);
      expect(producerReceipt.action).toBe('top20_producers_debate');
      expect(producerReceipt.title).toBe(`${city.cityName.toUpperCase()} TOP 20 PRODUCERS`);
      expect(producerReceipt.subtitle).toBe('WHO MADE THE HARDEST BEATS? VOTE & DEBATE LIVE');

      const expectedTop5 = expectedTop5ByCity[citySlug] ?? [];
      expect(producerReceipt.highlights.slice(0, 5)).toEqual(
        expectedTop5.map((name, idx) => `#${idx + 1} ${name}`),
      );

      const viaGet = await getAppDistroReceipt(
        db.asFirestore(),
        'hiphop-maps',
        `debate-producers-${citySlug}`,
      );
      expect(viaGet?.receiptId).toBe(`debate-producers-${citySlug}`);
      const viaDefault = buildDefaultAppDistroReceipt(
        null,
        'hiphop-maps',
        `debate-producers-${citySlug}`,
      );
      expect(viaDefault.receiptId).toBe(`debate-producers-${citySlug}`);

      const svg = buildAppDistroReceiptOgSvg(producerReceipt);
      expect(svg).toContain('411 APPSTORE × HIPHOP MAPS • TOP 20 PRODUCERS DEBATE');
      expect(svg).toContain(`${city.cityName.toUpperCase()} TOP 20 PRODUCERS`);
      expect(svg).toContain('WHO MADE THE HARDEST BEATS? VOTE &amp; DEBATE LIVE');
      expect(svg).toContain(`411appstore.com/d/hiphop-maps/debate-producers-${citySlug}`);
      for (let rank = 1; rank <= 5; rank++) {
        expect(svg).toContain(`#${rank}`);
      }
    }

    const testCityCases = [
      {
        slug: 'atlanta',
        shortCity: 'Atlanta',
        headline: 'ATLANTA TOP 20 PRODUCERS',
        firstProducer: 'Metro Boomin',
      },
      {
        slug: 'new_york',
        shortCity: 'New York',
        headline: 'NEW YORK TOP 20 PRODUCERS',
        firstProducer: 'RZA',
      },
    ];

    for (const testCase of testCityCases) {
      const ogHeaders: Record<string, string> = {};
      let ogStatus = 0;
      let ogBody: Buffer | string = Buffer.alloc(0);
      await runRenderAppDistroOg({
        db: db.asFirestore(),
        req: {
          method: 'GET',
          path: `/api/og/appdistro/hiphop-maps/debate-producers-${testCase.slug}.png`,
          query: {},
        },
        res: {
          status(code: number) {
            ogStatus = code;
            return this;
          },
          setHeader(name: string, value: string) {
            ogHeaders[name.toLowerCase()] = value;
          },
          send(payload: Buffer | string) {
            ogBody = payload;
          },
        },
      });

      expect(ogStatus).toBe(200);
      expect(ogHeaders['content-type']).toBe('image/png');
      expect(Buffer.isBuffer(ogBody)).toBe(true);
      const pngBuf = ogBody as Buffer;
      expect(pngBuf.subarray(0, 8).toString('hex')).toBe('89504e470d0a1a0a');
      expect(readPngDimensions(pngBuf)).toEqual({ width: 1200, height: 630 });

      const htmlHeaders: Record<string, string> = {};
      let htmlStatus = 0;
      let html = '';
      await runRenderAppDistroReceipt({
        db: db.asFirestore(),
        req: {
          method: 'GET',
          path: `/d/hiphop-maps/debate-producers-${testCase.slug}`,
          query: {},
        },
        res: {
          status(code: number) {
            htmlStatus = code;
            return this;
          },
          setHeader(name: string, value: string) {
            htmlHeaders[name.toLowerCase()] = value;
          },
          send(payload: string) {
            html = payload;
          },
        },
      });

      expect(htmlStatus).toBe(200);
      expect(Buffer.byteLength(html, 'utf8')).toBeLessThan(50 * 1024);
      expect(htmlHeaders['content-security-policy']).toBe(APPDISTRO_EMBED_CSP);
      expect(htmlHeaders['content-security-policy']).toContain('frame-ancestors');
      expect(html).toContain(testCase.headline);
      expect(html).toContain(testCase.firstProducer);
      expect(html).toContain(
        `https://411appstore.com/api/og/appdistro/hiphop-maps/debate-producers-${testCase.slug}.png`,
      );
      expect(html).toContain('Open Top 20 Producers on HipHop Maps →');
      expect(html).toContain('https://hiphopmaps.com/app/#/map');
      expect(html).toContain('href="https://hiphopmaps.com/creators"');
      expect(html).toContain(`Producer in ${testCase.shortCity}? Claim Your Glowing Pin →`);
      expect(html).toContain('https://t.me/share/url?url=');
      expect(html).toContain('https://wa.me/?text=');
      expect(html).toContain('sms:?&amp;body=');
    }
  });
});
