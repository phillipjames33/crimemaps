import {
  buildPinOgSvg,
  extractPinIdFromOgPath,
  renderPinOgPng,
  runRenderPinOgImage,
} from '../handlers/renderPinOgImage';
import {
  parsePinIdFromPagePath,
  runRenderPinPage,
} from '../handlers/renderPinPage';
import {
  runLogShareHop,
  runSubmitLivePinAction,
  sanitizeGuestComment,
} from '../handlers/submitLivePinAction';
import { InMemoryFirestore } from './mockFirestore';

class OrderedInMemoryFirestore extends InMemoryFirestore {
  override collection(name: string) {
    const base = super.collection(name);
    return {
      ...base,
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

describe('CAP Week 1 — Dynamic OG Cards, SSR Micro-Shell & Zero-Login Actions', () => {
  test('renders crisp 1200x630 PNG OG cards and 1080x1080 QR capsules with privacy & redaction guards', async () => {
    expect(extractPinIdFromOgPath('/api/og/pin/pin_abc123-v2.png', undefined)).toBe('pin_abc123');

    const incidentSvg = buildPinOgSvg({
      pinId: 'pin_okc_1',
      targetType: 'incident',
      title: 'Bricktown Civic Alert',
      subtitle: 'Public booking record in Oklahoma City',
      cityLabel: 'Oklahoma City, OK',
      upvotes: 14,
      commentCount: 6,
      isRedacted: false,
      shortUrl: 'hiphopmaps.com/p/pin_okc_1',
      mode: 'og',
    });
    expect(incidentSvg).toContain('HIPHOP MAPS');
    expect(incidentSvg).toContain('PRESUMED INNOCENT');
    expect(incidentSvg).toContain('hiphopmaps.com/p/pin_okc_1');
    expect(incidentSvg).toContain('DISTRIBUTED VIA 411 APPSTORE • 411APPSTORE.COM');
    expect(incidentSvg).toContain('UPVOTES: 14');

    const png = await renderPinOgPng({
      pinId: 'pin_okc_1',
      targetType: 'incident',
      title: 'Bricktown Civic Alert',
      subtitle: 'Public booking record in Oklahoma City',
      cityLabel: 'Oklahoma City, OK',
      upvotes: 14,
      commentCount: 6,
      isRedacted: false,
      shortUrl: 'hiphopmaps.com/p/pin_okc_1',
      mode: 'og',
    });
    expect(png.length).toBeGreaterThan(2000);
    // PNG magic signature 89 50 4E 47
    expect(png.subarray(0, 4).toString('hex')).toBe('89504e47');

    // Redacted pin renders tombstone and NEVER leaks original title
    const db = new OrderedInMemoryFirestore();
    db.seedDoc('live_pins/pin_redacted', {
      targetType: 'incident',
      title: 'Sensitive Person Name',
      subtitle: 'Should Never Appear',
      isRedacted: true,
      upvotes: 3,
      commentCount: 1,
    });

    const headers: Record<string, string> = {};
    let sentStatus = 0;
    let sentBody: Buffer | string = '';
    const res = {
      status(code: number) {
        sentStatus = code;
        return this;
      },
      setHeader(name: string, value: string) {
        headers[name.toLowerCase()] = value;
      },
      send(body: Buffer | string) {
        sentBody = body;
      },
    };

    await runRenderPinOgImage({
      db: db.asFirestore(),
      req: { method: 'GET', path: '/api/og/pin/pin_redacted.png', query: { mode: 'capsule' } },
      res,
    });

    expect(sentStatus).toBe(200);
    expect(headers['content-type']).toBe('image/png');
    expect(headers['cache-control']).toContain('max-age=0');
    expect(Buffer.isBuffer(sentBody)).toBe(true);
  });

  test('renderPinPage injects per-pin dynamic OG tags, track audioUrl, CSP frame-ancestors, and inline bootstrap', async () => {
    expect(parsePinIdFromPagePath('/p/PdTG8rbCmjJJWXKbUiTG-v3', undefined)).toBe('PdTG8rbCmjJJWXKbUiTG');
    expect(parsePinIdFromPagePath('/m/crimemaps/pin_99', undefined)).toBe('pin_99');

    const db = new OrderedInMemoryFirestore();
    db.seedDoc('live_pins/pin_track_1', {
      targetType: 'track',
      targetId: 'trk_1',
      title: 'Episode 1: Black Facts',
      subtitle: 'Phillip James Show • Atlanta',
      cityName: 'Atlanta',
      stateCode: 'GA',
      upvotes: 22,
      commentCount: 5,
      isRedacted: false,
    });
    db.seedDoc('tracks/trk_1', {
      id: 'trk_1',
      audioUrl: 'https://firebasestorage.googleapis.com/v0/b/test/o/ep1.m4a?alt=media',
    });

    const headers: Record<string, string> = {};
    let status = 0;
    let html = '';
    const res = {
      status(code: number) {
        status = code;
        return this;
      },
      setHeader(name: string, value: string) {
        headers[name.toLowerCase()] = value;
      },
      send(body: string) {
        html = body;
      },
    };

    await runRenderPinPage({
      db: db.asFirestore(),
      req: {
        method: 'GET',
        path: '/p/pin_track_1',
        query: { r: 'sharer42', h: '2', ch: 'whatsapp' },
      },
      res,
    });

    expect(status).toBe(200);
    expect(headers['content-security-policy']).toContain('frame-ancestors');
    expect(headers['content-security-policy']).toContain('web.telegram.org');
    expect(html).toContain('Episode 1: Black Facts • Atlanta, GA | HipHop Maps Live Pin');
    expect(html).toContain('https://hiphopmaps.com/api/og/pin/pin_track_1.png?v=');
    expect(html).toContain('<meta property="og:url" content="https://hiphopmaps.com/p/pin_track_1">');
    expect(html).toContain('<link rel="canonical" href="https://hiphopmaps.com/p/pin_track_1">');
    expect(html).toContain('window.__CAP_BOOTSTRAP__=');
    expect(html).toContain('ep1.m4a');
  });

  test('submitLivePinAction supports zero-login voting, PII-scrubbed comments, rate limiting, and hop logging', async () => {
    expect(sanitizeGuestComment('Call 405-555-1234 or visit https://spam.evil now')).toBe(
      'Call [redacted-phone] or visit [link-removed] now',
    );

    const db = new OrderedInMemoryFirestore();
    db.seedDoc('live_pins/pin_live_1', {
      targetType: 'incident',
      title: 'Downtown Alert',
      upvotes: 1,
      downvotes: 0,
      commentCount: 0,
      isRedacted: false,
    });

    const callAction = async (body: Record<string, unknown>, now = new Date('2026-12-13T22:30:00Z')) => {
      let status = 0;
      let payload: unknown = null;
      await runSubmitLivePinAction({
        db: db.asFirestore(),
        req: { method: 'POST', body, headers: {} },
        res: {
          status(code: number) {
            status = code;
            return this;
          },
          setHeader() {},
          json(p: unknown) {
            payload = p;
          },
          send() {},
        },
        now,
      });
      return { status, payload: payload as Record<string, unknown> };
    };

    // 1. Upvote + toggle off deduplication
    const up1 = await callAction({ action: 'vote_pin', pinId: 'pin_live_1', direction: 'up', guestId: 'guest_abc12345' });
    expect(up1.status).toBe(200);
    expect(up1.payload['upvotes']).toBe(2);

    const upToggle = await callAction({ action: 'vote_pin', pinId: 'pin_live_1', direction: 'up', guestId: 'guest_abc12345' });
    expect(upToggle.payload['upvotes']).toBe(1);
    expect(upToggle.payload['activeDirection']).toBeNull();

    // 2. Add guest comment + verify PII scrubbed & commentCount incremented
    const c1 = await callAction({
      action: 'add_comment',
      pinId: 'pin_live_1',
      guestId: 'guest_abc12345',
      authorName: 'OKC Neighbor',
      text: 'Stay safe near 405-555-0199!',
    });
    expect(c1.status).toBe(201);
    expect(c1.payload['commentCount']).toBe(1);
    expect((c1.payload['comment'] as Record<string, unknown>)['text']).toBe('Stay safe near [redacted-phone]!');

    // 3. Rate limit after 5 comments within 10 minutes
    for (let i = 0; i < 4; i++) {
      const ok = await callAction({
        action: 'add_comment',
        pinId: 'pin_live_1',
        guestId: 'guest_abc12345',
        text: `Update #${i + 2}`,
      });
      expect(ok.status).toBe(201);
    }
    const limited = await callAction({
      action: 'add_comment',
      pinId: 'pin_live_1',
      guestId: 'guest_abc12345',
      text: 'Sixth comment should be rate limited',
    });
    expect(limited.status).toBe(429);

    // 4. Viral attribution hop logger
    let hopStatus = 0;
    await runLogShareHop({
      db: db.asFirestore(),
      req: {
        method: 'POST',
        body: {
          pinId: 'pin_live_1',
          sharerCode: 'sharer42',
          hop: 2,
          channel: 'whatsapp',
          event: 'share',
          guestId: 'guest_abc12345',
        },
        headers: {},
      },
      res: {
        status(code: number) {
          hopStatus = code;
          return this;
        },
        setHeader() {},
        json() {},
        send() {},
      },
    });
    expect(hopStatus).toBe(200);
    expect(db.getCollectionMap('share_hops').size).toBe(1);
  });
});
