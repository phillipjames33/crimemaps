import { Timestamp } from 'firebase-admin/firestore';
import { HttpsError } from 'firebase-functions/v2/https';
import { InMemoryFirestore } from '../src/__tests__/mockFirestore';
import {
  BOOST_DURATION_MS,
  BoostProductId,
  runActivateTrackBoost,
  runRevenueCatWebhook,
  sanitizeReceiptId,
  timingSafeTokenEqual,
  WebhookResponseLike,
} from '../src/services/boostService';
import { HttpFetcher } from '../src/utils/json';

const silentLogger = {
  info: jest.fn(),
  warn: jest.fn(),
  error: jest.fn(),
};

interface RecordedResponse {
  statusCode: number;
  body: Record<string, unknown> | null;
}

function createMockWebhookResponse(): { res: WebhookResponseLike; recorded: RecordedResponse } {
  const recorded: RecordedResponse = { statusCode: 0, body: null };
  const res: WebhookResponseLike = {
    status(code: number) {
      recorded.statusCode = code;
      return res;
    },
    json(body: Record<string, unknown>) {
      recorded.body = body;
      return res;
    },
  };
  return { res, recorded };
}

describe('boostService — activateTrackBoost', () => {
  const baseNow = new Date('2026-12-08T18:00:00.000Z');

  test.each<[BoostProductId, number]>([
    ['boost_24h_zip', 24 * 60 * 60 * 1000],
    ['boost_7d_city', 7 * 24 * 60 * 60 * 1000],
    ['boost_30d_metro', 30 * 24 * 60 * 60 * 1000],
  ])(
    'persists %s boost (%d ms) onto tracks/{trackId} and boost_receipts/{txId}',
    async (productId, expectedDurationMs) => {
      const db = new InMemoryFirestore();
      db.seedDoc('tracks/track_001', {
        id: 'track_001',
        artistId: 'artist_abc',
        status: 'active',
        boostedUntil: null,
        boostTargetZip: null,
      });

      const txId = `GPA.1234-5678-${productId}`;
      const result = await runActivateTrackBoost({
        db: db.asFirestore(),
        uid: 'artist_abc',
        data: {
          trackId: 'track_001',
          targetZip: '30309',
          productId,
          transactionId: txId,
        },
        revenueCatSecretApiKey: undefined,
        now: baseNow,
        logger: silentLogger,
      });

      const expectedUntilMs = baseNow.getTime() + expectedDurationMs;
      expect(BOOST_DURATION_MS[productId]).toBe(expectedDurationMs);
      expect(result).toEqual({
        ok: true,
        trackId: 'track_001',
        boostTargetZip: '30309',
        boostedUntil: new Date(expectedUntilMs).toISOString(),
        boostTier: productId,
      });

      const track = db.getDoc('tracks/track_001');
      expect(track?.['boostTargetZip']).toBe('30309');
      expect(track?.['boostTier']).toBe(productId);
      expect(track?.['status']).toBe('active');
      const storedUntil = track?.['boostedUntil'] as Timestamp;
      expect(storedUntil).toBeInstanceOf(Timestamp);
      expect(storedUntil.toMillis()).toBe(expectedUntilMs);

      const receipt = db.getDoc(`boost_receipts/${sanitizeReceiptId(txId)}`);
      expect(receipt).toBeDefined();
      expect(receipt?.['uid']).toBe('artist_abc');
      expect(receipt?.['trackId']).toBe('track_001');
      expect(receipt?.['productId']).toBe(productId);
      expect(receipt?.['targetZip']).toBe('30309');
    },
  );

  test('stacks duration cleanly onto an already active boost and resets from now if expired', async () => {
    const db = new InMemoryFirestore();
    const existingActiveUntil = Timestamp.fromMillis(baseNow.getTime() + 12 * 60 * 60 * 1000);
    db.seedDoc('tracks/track_active', {
      id: 'track_active',
      artistId: 'artist_1',
      status: 'active',
      boostedUntil: existingActiveUntil,
      boostTargetZip: '30303',
    });

    const stacked = await runActivateTrackBoost({
      db: db.asFirestore(),
      uid: 'artist_1',
      data: {
        trackId: 'track_active',
        targetZip: '30309',
        productId: 'boost_24h_zip',
        transactionId: 'tx_stack_1',
      },
      revenueCatSecretApiKey: undefined,
      now: baseNow,
      logger: silentLogger,
    });

    const expectedStackedMs = existingActiveUntil.toMillis() + BOOST_DURATION_MS.boost_24h_zip;
    expect(stacked.boostedUntil).toBe(new Date(expectedStackedMs).toISOString());

    // Expired boost should start from `now`, not from the past timestamp.
    const expiredUntil = Timestamp.fromMillis(baseNow.getTime() - 48 * 60 * 60 * 1000);
    db.seedDoc('tracks/track_expired', {
      id: 'track_expired',
      artistId: 'artist_1',
      status: 'active',
      boostedUntil: expiredUntil,
      boostTargetZip: '30303',
    });

    const fresh = await runActivateTrackBoost({
      db: db.asFirestore(),
      uid: 'artist_1',
      data: {
        trackId: 'track_expired',
        targetZip: '30318',
        productId: 'boost_24h_zip',
        transactionId: 'tx_fresh_1',
      },
      revenueCatSecretApiKey: undefined,
      now: baseNow,
      logger: silentLogger,
    });

    expect(fresh.boostedUntil).toBe(
      new Date(baseNow.getTime() + BOOST_DURATION_MS.boost_24h_zip).toISOString(),
    );
  });

  test('rejects unauthenticated callers with HttpsError unauthenticated', async () => {
    const db = new InMemoryFirestore();
    await expect(
      runActivateTrackBoost({
        db: db.asFirestore(),
        uid: null,
        data: {
          trackId: 'track_1',
          targetZip: '30309',
          productId: 'boost_24h_zip',
          transactionId: 'tx_unauth',
        },
        revenueCatSecretApiKey: undefined,
        now: baseNow,
        logger: silentLogger,
      }),
    ).rejects.toMatchObject({ code: 'unauthenticated' });
  });

  test('rejects non-owner artist with permission-denied and missing track with not-found', async () => {
    const db = new InMemoryFirestore();
    db.seedDoc('tracks/track_owned', {
      id: 'track_owned',
      artistId: 'real_artist',
      status: 'active',
    });

    await expect(
      runActivateTrackBoost({
        db: db.asFirestore(),
        uid: 'other_user',
        data: {
          trackId: 'track_owned',
          targetZip: '30309',
          productId: 'boost_24h_zip',
          transactionId: 'tx_wrong_owner',
        },
        revenueCatSecretApiKey: undefined,
        now: baseNow,
        logger: silentLogger,
      }),
    ).rejects.toMatchObject({ code: 'permission-denied' });

    expect(db.getDoc('boost_receipts/tx_wrong_owner')).toBeUndefined();

    await expect(
      runActivateTrackBoost({
        db: db.asFirestore(),
        uid: 'real_artist',
        data: {
          trackId: 'nonexistent_track',
          targetZip: '30309',
          productId: 'boost_24h_zip',
          transactionId: 'tx_missing',
        },
        revenueCatSecretApiKey: undefined,
        now: baseNow,
        logger: silentLogger,
      }),
    ).rejects.toMatchObject({ code: 'not-found' });
  });

  test('enforces DMCA Safe Harbor: rejects flagged_dmca and rejected tracks without mutating status', async () => {
    const db = new InMemoryFirestore();
    db.seedDoc('tracks/track_dmca', {
      id: 'track_dmca',
      artistId: 'artist_1',
      status: 'flagged_dmca',
      boostedUntil: null,
    });
    db.seedDoc('tracks/track_rejected', {
      id: 'track_rejected',
      artistId: 'artist_1',
      status: 'rejected',
      boostedUntil: null,
    });

    await expect(
      runActivateTrackBoost({
        db: db.asFirestore(),
        uid: 'artist_1',
        data: {
          trackId: 'track_dmca',
          targetZip: '30309',
          productId: 'boost_7d_city',
          transactionId: 'tx_dmca',
        },
        revenueCatSecretApiKey: undefined,
        now: baseNow,
        logger: silentLogger,
      }),
    ).rejects.toMatchObject({ code: 'failed-precondition' });

    expect(db.getDoc('tracks/track_dmca')?.['status']).toBe('flagged_dmca');
    expect(db.getDoc('tracks/track_dmca')?.['boostedUntil']).toBeNull();
    expect(db.getDoc('boost_receipts/tx_dmca')).toBeUndefined();

    await expect(
      runActivateTrackBoost({
        db: db.asFirestore(),
        uid: 'artist_1',
        data: {
          trackId: 'track_rejected',
          targetZip: '30309',
          productId: 'boost_24h_zip',
          transactionId: 'tx_rej',
        },
        revenueCatSecretApiKey: undefined,
        now: baseNow,
        logger: silentLogger,
      }),
    ).rejects.toMatchObject({ code: 'failed-precondition' });
  });

  test('rejects invalid ZIP codes, unknown productId, and invalid transactionId', async () => {
    const db = new InMemoryFirestore();
    db.seedDoc('tracks/track_1', { id: 'track_1', artistId: 'artist_1', status: 'active' });

    const invalidPayloads: unknown[] = [
      { trackId: 'track_1', targetZip: '3030', productId: 'boost_24h_zip', transactionId: 'tx_1' },
      { trackId: 'track_1', targetZip: '303091', productId: 'boost_24h_zip', transactionId: 'tx_1' },
      { trackId: 'track_1', targetZip: 'ABCDE', productId: 'boost_24h_zip', transactionId: 'tx_1' },
      { trackId: 'track_1', targetZip: '30309', productId: 'boost_99d_fake', transactionId: 'tx_1' },
      { trackId: 'track_1', targetZip: '30309', productId: 'boost_24h_zip', transactionId: '   ' },
      {
        trackId: 'track_1',
        targetZip: '30309',
        productId: 'boost_24h_zip',
        transactionId: 'a'.repeat(161),
      },
      { trackId: 'bad/path', targetZip: '30309', productId: 'boost_24h_zip', transactionId: 'tx_1' },
    ];

    for (const payload of invalidPayloads) {
      await expect(
        runActivateTrackBoost({
          db: db.asFirestore(),
          uid: 'artist_1',
          data: payload,
          revenueCatSecretApiKey: undefined,
          now: baseNow,
          logger: silentLogger,
        }),
      ).rejects.toMatchObject({ code: 'invalid-argument' });
    }
  });

  test('provides idempotent retry for same uid+trackId and blocks replay for different track/user', async () => {
    const db = new InMemoryFirestore();
    db.seedDoc('tracks/track_a', { id: 'track_a', artistId: 'artist_1', status: 'active' });
    db.seedDoc('tracks/track_b', { id: 'track_b', artistId: 'artist_1', status: 'active' });
    db.seedDoc('tracks/track_other', { id: 'track_other', artistId: 'artist_2', status: 'active' });

    const first = await runActivateTrackBoost({
      db: db.asFirestore(),
      uid: 'artist_1',
      data: {
        trackId: 'track_a',
        targetZip: '30309',
        productId: 'boost_24h_zip',
        transactionId: 'tx/replay/001',
      },
      revenueCatSecretApiKey: undefined,
      now: baseNow,
      logger: silentLogger,
    });

    // Idempotent retry for same uid + trackId returns same boostedUntil without double-stacking.
    const second = await runActivateTrackBoost({
      db: db.asFirestore(),
      uid: 'artist_1',
      data: {
        trackId: 'track_a',
        targetZip: '30309',
        productId: 'boost_24h_zip',
        transactionId: 'tx/replay/001',
      },
      revenueCatSecretApiKey: undefined,
      now: new Date(baseNow.getTime() + 60_000),
      logger: silentLogger,
    });

    expect(second).toEqual(first);
    const trackA = db.getDoc('tracks/track_a');
    expect((trackA?.['boostedUntil'] as Timestamp).toDate().toISOString()).toBe(first.boostedUntil);

    // Replay attempt on another track owned by the same user -> already-exists.
    await expect(
      runActivateTrackBoost({
        db: db.asFirestore(),
        uid: 'artist_1',
        data: {
          trackId: 'track_b',
          targetZip: '30309',
          productId: 'boost_24h_zip',
          transactionId: 'tx/replay/001',
        },
        revenueCatSecretApiKey: undefined,
        now: baseNow,
        logger: silentLogger,
      }),
    ).rejects.toMatchObject({ code: 'already-exists' });

    // Replay attempt by a different user on their own track -> already-exists.
    await expect(
      runActivateTrackBoost({
        db: db.asFirestore(),
        uid: 'artist_2',
        data: {
          trackId: 'track_other',
          targetZip: '30309',
          productId: 'boost_24h_zip',
          transactionId: 'tx/replay/001',
        },
        revenueCatSecretApiKey: undefined,
        now: baseNow,
        logger: silentLogger,
      }),
    ).rejects.toMatchObject({ code: 'already-exists' });
  });

  test('verifies consumable receipt via RevenueCat REST API v1 when secret key is configured', async () => {
    const db = new InMemoryFirestore();
    db.seedDoc('tracks/track_rc', { id: 'track_rc', artistId: 'artist_rc', status: 'active' });

    const verifiedFetcher: HttpFetcher = jest.fn(async (url, init) => {
      expect(url).toBe('https://api.revenuecat.com/v1/subscribers/artist_rc');
      expect(init?.headers?.['Authorization']).toBe('Bearer test_rc_secret_key');
      return {
        ok: true,
        status: 200,
        json: async () => ({
          subscriber: {
            non_subscriptions: {
              boost_7d_city: [
                {
                  id: 'rc_purchase_1',
                  store_transaction_id: 'GPA.9999-0001',
                  purchase_date: '2026-12-08T17:55:00.000Z',
                },
              ],
            },
          },
        }),
      };
    });

    const okResult = await runActivateTrackBoost({
      db: db.asFirestore(),
      uid: 'artist_rc',
      data: {
        trackId: 'track_rc',
        targetZip: '10001',
        productId: 'boost_7d_city',
        transactionId: 'GPA.9999-0001',
      },
      revenueCatSecretApiKey: 'test_rc_secret_key',
      fetcher: verifiedFetcher,
      now: baseNow,
      logger: silentLogger,
    });
    expect(okResult.ok).toBe(true);
    expect(verifiedFetcher).toHaveBeenCalledTimes(1);

    // Reject if RevenueCat subscriber has no matching or recent purchase for the SKU.
    const emptyFetcher: HttpFetcher = jest.fn(async () => ({
      ok: true,
      status: 200,
      json: async () => ({
        subscriber: {
          non_subscriptions: {},
        },
      }),
    }));

    await expect(
      runActivateTrackBoost({
        db: db.asFirestore(),
        uid: 'artist_rc',
        data: {
          trackId: 'track_rc',
          targetZip: '10001',
          productId: 'boost_30d_metro',
          transactionId: 'GPA.forged-999',
        },
        revenueCatSecretApiKey: 'test_rc_secret_key',
        fetcher: emptyFetcher,
        now: baseNow,
        logger: silentLogger,
      }),
    ).rejects.toBeInstanceOf(HttpsError);
  });
});

describe('boostService — revenueCatWebhook', () => {
  const baseNow = new Date('2026-12-08T18:00:00.000Z');
  const webhookSecret = 'wh_test_secret_token_987654321';

  test('fails closed with 503 when REVENUECAT_WEBHOOK_AUTH is unconfigured or placeholder', async () => {
    const db = new InMemoryFirestore();
    const { res, recorded } = createMockWebhookResponse();

    await runRevenueCatWebhook({
      db: db.asFirestore(),
      req: {
        method: 'POST',
        headers: { authorization: `Bearer ${webhookSecret}` },
        body: { event: { type: 'INITIAL_PURCHASE', app_user_id: 'user_1' } },
      },
      res,
      expectedAuthToken: undefined,
      now: baseNow,
      logger: silentLogger,
    });

    expect(recorded.statusCode).toBe(503);
    expect(db.getDoc('users/user_1')).toBeUndefined();

    const { res: res2, recorded: recorded2 } = createMockWebhookResponse();
    await runRevenueCatWebhook({
      db: db.asFirestore(),
      req: {
        method: 'POST',
        headers: { authorization: 'Bearer placeholder_token' },
        body: { event: { type: 'INITIAL_PURCHASE', app_user_id: 'user_1' } },
      },
      res: res2,
      expectedAuthToken: 'placeholder_token',
      now: baseNow,
      logger: silentLogger,
    });
    expect(recorded2.statusCode).toBe(503);
  });

  test('rejects missing or mismatched Authorization header with 401 and rejects non-POST with 405', async () => {
    const db = new InMemoryFirestore();

    const cases: Array<Record<string, string | undefined>> = [
      {},
      { authorization: 'Bearer wrong_token' },
      { authorization: 'wrong_len' },
      { authorization: 'Bearer ' },
    ];

    for (const headers of cases) {
      const { res, recorded } = createMockWebhookResponse();
      await runRevenueCatWebhook({
        db: db.asFirestore(),
        req: {
          method: 'POST',
          headers,
          body: { event: { type: 'EXPIRATION', app_user_id: 'user_1' } },
        },
        res,
        expectedAuthToken: webhookSecret,
        now: baseNow,
        logger: silentLogger,
      });
      expect(recorded.statusCode).toBe(401);
    }

    const { res: getRes, recorded: getRec } = createMockWebhookResponse();
    await runRevenueCatWebhook({
      db: db.asFirestore(),
      req: {
        method: 'GET',
        headers: { authorization: `Bearer ${webhookSecret}` },
        body: {},
      },
      res: getRes,
      expectedAuthToken: webhookSecret,
      now: baseNow,
      logger: silentLogger,
    });
    expect(getRec.statusCode).toBe(405);

    expect(timingSafeTokenEqual('abc', 'abc')).toBe(true);
    expect(timingSafeTokenEqual('abc', 'abcd')).toBe(false);
    expect(timingSafeTokenEqual('abc', 'abd')).toBe(false);
  });

  test('persists NON_RENEWING_PURCHASE artist boost idempotently and respects DMCA & ownership', async () => {
    const db = new InMemoryFirestore();
    db.seedDoc('tracks/track_wh_1', {
      id: 'track_wh_1',
      artistId: 'artist_wh',
      status: 'active',
      boostedUntil: null,
    });
    db.seedDoc('tracks/track_wh_dmca', {
      id: 'track_wh_dmca',
      artistId: 'artist_wh',
      status: 'flagged_dmca',
      boostedUntil: null,
    });

    const boostEventBody = {
      api_version: '1.0',
      event: {
        id: 'evt_boost_001',
        type: 'NON_RENEWING_PURCHASE',
        app_user_id: 'artist_wh',
        product_id: 'boost_30d_metro',
        transaction_id: 'GPA.webhook.001',
        subscriber_attributes: {
          pending_boost_track_id: { value: 'track_wh_1', updated_at_ms: baseNow.getTime() },
          pending_boost_zip: { value: '30309', updated_at_ms: baseNow.getTime() },
        },
      },
    };

    const { res: res1, recorded: rec1 } = createMockWebhookResponse();
    await runRevenueCatWebhook({
      db: db.asFirestore(),
      req: {
        method: 'POST',
        headers: { Authorization: `Bearer ${webhookSecret}` },
        body: boostEventBody,
      },
      res: res1,
      expectedAuthToken: webhookSecret,
      now: baseNow,
      logger: silentLogger,
    });

    expect(rec1.statusCode).toBe(200);
    expect(rec1.body?.['ok']).toBe(true);
    expect(rec1.body?.['action']).toBe('boost_activated');

    const expectedUntilMs = baseNow.getTime() + BOOST_DURATION_MS.boost_30d_metro;
    const updatedTrack = db.getDoc('tracks/track_wh_1');
    expect(updatedTrack?.['boostTargetZip']).toBe('30309');
    expect(updatedTrack?.['boostTier']).toBe('boost_30d_metro');
    expect((updatedTrack?.['boostedUntil'] as Timestamp).toMillis()).toBe(expectedUntilMs);
    expect(db.getDoc('boost_receipts/evt_boost_001')).toBeDefined();

    // Redelivering the exact same webhook event must be idempotent (no double-stacking).
    const { res: resDup, recorded: recDup } = createMockWebhookResponse();
    await runRevenueCatWebhook({
      db: db.asFirestore(),
      req: {
        method: 'POST',
        headers: { Authorization: webhookSecret }, // raw token also accepted
        body: boostEventBody,
      },
      res: resDup,
      expectedAuthToken: webhookSecret,
      now: new Date(baseNow.getTime() + 5 * 60_000),
      logger: silentLogger,
    });

    expect(recDup.statusCode).toBe(200);
    expect(recDup.body?.['idempotent']).toBe(true);
    expect((db.getDoc('tracks/track_wh_1')?.['boostedUntil'] as Timestamp).toMillis()).toBe(
      expectedUntilMs,
    );

    // DMCA-flagged track must NEVER be boosted by webhook.
    const { res: resDmca, recorded: recDmca } = createMockWebhookResponse();
    await runRevenueCatWebhook({
      db: db.asFirestore(),
      req: {
        method: 'POST',
        headers: { Authorization: `Bearer ${webhookSecret}` },
        body: {
          event: {
            id: 'evt_boost_dmca',
            type: 'NON_RENEWING_PURCHASE',
            app_user_id: 'artist_wh',
            product_id: 'boost_24h_zip',
            subscriber_attributes: {
              pending_boost_track_id: { value: 'track_wh_dmca' },
              pending_boost_zip: { value: '30309' },
            },
          },
        },
      },
      res: resDmca,
      expectedAuthToken: webhookSecret,
      now: baseNow,
      logger: silentLogger,
    });

    expect(recDmca.statusCode).toBe(200);
    expect(recDmca.body?.['ignored']).toBe(true);
    expect(db.getDoc('tracks/track_wh_dmca')?.['status']).toBe('flagged_dmca');
    expect(db.getDoc('tracks/track_wh_dmca')?.['boostedUntil']).toBeNull();

    // Unowned track must NEVER be boosted by webhook.
    const { res: resUnowned, recorded: recUnowned } = createMockWebhookResponse();
    await runRevenueCatWebhook({
      db: db.asFirestore(),
      req: {
        method: 'POST',
        headers: { Authorization: `Bearer ${webhookSecret}` },
        body: {
          event: {
            id: 'evt_boost_unowned',
            type: 'NON_RENEWING_PURCHASE',
            app_user_id: 'attacker_uid',
            product_id: 'boost_24h_zip',
            subscriber_attributes: {
              pending_boost_track_id: { value: 'track_wh_1' },
              pending_boost_zip: { value: '90210' },
            },
          },
        },
      },
      res: resUnowned,
      expectedAuthToken: webhookSecret,
      now: baseNow,
      logger: silentLogger,
    });

    expect(recUnowned.statusCode).toBe(200);
    expect(recUnowned.body?.['ignored']).toBe(true);
    expect(db.getDoc('tracks/track_wh_1')?.['boostTargetZip']).toBe('30309');
  });

  test('mirrors Pro activation events (INITIAL_PURCHASE, RENEWAL, UNCANCELLATION, PRODUCT_CHANGE) and EXPIRATION onto users/{uid}', async () => {
    const db = new InMemoryFirestore();
    db.seedDoc('users/pro_user_1', {
      displayName: 'Civic Member',
      isPro: false,
    });

    const expMs = baseNow.getTime() + 30 * 24 * 60 * 60 * 1000;
    for (const eventType of ['INITIAL_PURCHASE', 'RENEWAL', 'UNCANCELLATION', 'PRODUCT_CHANGE']) {
      const { res, recorded } = createMockWebhookResponse();
      await runRevenueCatWebhook({
        db: db.asFirestore(),
        req: {
          method: 'POST',
          headers: { Authorization: `Bearer ${webhookSecret}` },
          body: {
            event: {
              id: `evt_${eventType}`,
              type: eventType,
              app_user_id: 'pro_user_1',
              product_id: 'pro_monthly',
              expiration_at_ms: expMs,
            },
          },
        },
        res,
        expectedAuthToken: webhookSecret,
        now: baseNow,
        logger: silentLogger,
      });

      expect(recorded.statusCode).toBe(200);
      expect(recorded.body?.['ok']).toBe(true);

      const userDoc = db.getDoc('users/pro_user_1');
      expect(userDoc?.['displayName']).toBe('Civic Member'); // merged, not overwritten
      expect(userDoc?.['isPro']).toBe(true);
      expect(userDoc?.['proProductId']).toBe('pro_monthly');
      expect((userDoc?.['proExpiresAt'] as Timestamp).toMillis()).toBe(expMs);
    }

    // EXPIRATION flips isPro -> false while preserving existing fields.
    const { res: expRes, recorded: expRec } = createMockWebhookResponse();
    await runRevenueCatWebhook({
      db: db.asFirestore(),
      req: {
        method: 'POST',
        headers: { Authorization: `Bearer ${webhookSecret}` },
        body: {
          event: {
            id: 'evt_expiration',
            type: 'EXPIRATION',
            app_user_id: 'pro_user_1',
          },
        },
      },
      res: expRes,
      expectedAuthToken: webhookSecret,
      now: baseNow,
      logger: silentLogger,
    });

    expect(expRec.statusCode).toBe(200);
    expect(expRec.body?.['ok']).toBe(true);
    const expiredUser = db.getDoc('users/pro_user_1');
    expect(expiredUser?.['isPro']).toBe(false);
    expect(expiredUser?.['displayName']).toBe('Civic Member');

    // Unhandled / informational event returns 200 { ok: true }.
    const { res: testRes, recorded: testRec } = createMockWebhookResponse();
    await runRevenueCatWebhook({
      db: db.asFirestore(),
      req: {
        method: 'POST',
        headers: { Authorization: `Bearer ${webhookSecret}` },
        body: {
          event: {
            id: 'evt_test_ping',
            type: 'TEST',
            app_user_id: 'pro_user_1',
          },
        },
      },
      res: testRes,
      expectedAuthToken: webhookSecret,
      now: baseNow,
      logger: silentLogger,
    });

    expect(testRec.statusCode).toBe(200);
    expect(testRec.body?.['ok']).toBe(true);
  });
});
