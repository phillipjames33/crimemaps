/**
 * Server-side Artist Track Boost persistence (`activateTrackBoost`) and
 * RevenueCat Webhook handler (`revenueCatWebhook`).
 *
 * Security & Compliance guarantees:
 * - Strict authentication (`request.auth?.uid` for callable; constant-time
 *   Bearer token verification for webhook, failing closed with HTTP 503 when
 *   `REVENUECAT_WEBHOOK_AUTH` is not configured).
 * - DMCA Safe Harbor: tracks with `status === 'flagged_dmca'` or `'rejected'`
 *   can NEVER be boosted, and boost updates never mutate `status`.
 * - Replay protection & idempotency via `boost_receipts/{id}` inside a
 *   Firestore transaction.
 * - Zero secrets hardcoded or logged.
 */
import * as crypto from 'crypto';
import { FieldValue, Timestamp } from 'firebase-admin/firestore';
import { HttpsError } from 'firebase-functions/v2/https';
import { LoggerLike } from '../handlers/ingestCrimeFeeds';
import {
  asArray,
  asRecord,
  defaultFetcher,
  HttpFetcher,
  JsonRecord,
  readNumber,
} from '../utils/json';

// ───────────────────────────── Constants & Types ─────────────────────────────

export type BoostProductId = 'boost_24h_zip' | 'boost_7d_city' | 'boost_30d_metro';

const HOUR_MS = 60 * 60 * 1000;
const DAY_MS = 24 * HOUR_MS;

export const BOOST_DURATION_MS: Readonly<Record<BoostProductId, number>> = {
  boost_24h_zip: 24 * HOUR_MS,
  boost_7d_city: 7 * DAY_MS,
  boost_30d_metro: 30 * DAY_MS,
};

const VALID_ZIP_REGEX = /^\d{5}$/;
const MAX_TRACK_ID_LENGTH = 200;
const MAX_TRANSACTION_ID_LENGTH = 160;
/** Max age window for recent RevenueCat non-subscription purchase verification (15 minutes). */
const RC_RECENT_PURCHASE_WINDOW_MS = 15 * 60 * 1000;
const RC_FUTURE_CLOCK_SKEW_MS = 5 * 60 * 1000;

const PRO_ACTIVATION_EVENTS: ReadonlySet<string> = new Set([
  'INITIAL_PURCHASE',
  'RENEWAL',
  'UNCANCELLATION',
  'PRODUCT_CHANGE',
]);

export interface ActivateTrackBoostInput {
  trackId: string;
  targetZip: string;
  productId: BoostProductId;
  transactionId: string;
}

export interface ActivateTrackBoostResult {
  ok: true;
  trackId: string;
  boostTargetZip: string;
  boostedUntil: string;
  boostTier: BoostProductId;
}

export interface ActivateTrackBoostDeps {
  db: FirebaseFirestore.Firestore;
  data: unknown;
  uid: string | null;
  revenueCatSecretApiKey?: string;
  fetcher?: HttpFetcher;
  now?: Date;
  logger?: LoggerLike;
}

export interface WebhookRequestLike {
  method: string;
  headers: Readonly<Record<string, string | string[] | undefined>>;
  body: unknown;
}

export interface WebhookResponseLike {
  status(code: number): WebhookResponseLike;
  json(body: Record<string, unknown>): unknown;
}

export interface RevenueCatWebhookDeps {
  db: FirebaseFirestore.Firestore;
  req: WebhookRequestLike;
  res: WebhookResponseLike;
  expectedAuthToken?: string;
  now?: Date;
  logger?: LoggerLike;
}

// ───────────────────────────── Helper Utilities ─────────────────────────────

export function isBoostProductId(value: unknown): value is BoostProductId {
  return typeof value === 'string' && Object.prototype.hasOwnProperty.call(BOOST_DURATION_MS, value);
}

export function isUsableSecretValue(val: unknown): val is string {
  if (typeof val !== 'string') return false;
  const trimmed = val.trim();
  const lower = trimmed.toLowerCase();
  return (
    trimmed.length > 0 &&
    !lower.includes('placeholder') &&
    !lower.startsWith('replace') &&
    !lower.startsWith('your_') &&
    lower !== 'unset' &&
    lower !== 'none'
  );
}

/**
 * Produces a safe Firestore document ID for `boost_receipts/{id}` with zero
 * path-traversal risk. Preserves clean alphanumeric/dot/dash/underscore IDs.
 */
export function sanitizeReceiptId(raw: string): string {
  const trimmed = raw.trim();
  const cleaned = trimmed.replace(/[^A-Za-z0-9._-]/g, '_');
  if (cleaned.length === 0 || cleaned === '.' || cleaned === '..') {
    const hash = crypto.createHash('sha256').update(trimmed).digest('hex').slice(0, 32);
    return `rcpt_${hash}`;
  }
  return cleaned.slice(0, MAX_TRANSACTION_ID_LENGTH);
}

/** Constant-time UTF-8 token comparison using `crypto.timingSafeEqual`. */
export function timingSafeTokenEqual(provided: string, expected: string): boolean {
  const providedBuf = Buffer.from(provided, 'utf8');
  const expectedBuf = Buffer.from(expected, 'utf8');
  if (providedBuf.byteLength !== expectedBuf.byteLength) {
    // Compare equal-length dummy buffer before returning false.
    crypto.timingSafeEqual(expectedBuf, expectedBuf);
    return false;
  }
  return crypto.timingSafeEqual(providedBuf, expectedBuf);
}

function readStrictString(obj: JsonRecord, key: string): string | null {
  const val = obj[key];
  if (typeof val !== 'string') return null;
  const trimmed = val.trim();
  return trimmed.length > 0 ? trimmed : null;
}

function parseTimestampMillis(value: unknown): number {
  if (value === null || value === undefined) return 0;
  if (value instanceof Timestamp) return value.toMillis();
  if (value instanceof Date) {
    const ms = value.getTime();
    return Number.isNaN(ms) ? 0 : ms;
  }
  if (typeof value === 'number' && Number.isFinite(value)) return value;
  if (typeof value === 'string' && value.trim().length > 0) {
    const parsed = Date.parse(value);
    return Number.isNaN(parsed) ? 0 : parsed;
  }
  if (typeof value === 'object') {
    const maybeToMillis = (value as { toMillis?: unknown }).toMillis;
    if (typeof maybeToMillis === 'function') {
      const ms: unknown = maybeToMillis.call(value);
      if (typeof ms === 'number' && Number.isFinite(ms)) return ms;
    }
    const maybeToDate = (value as { toDate?: unknown }).toDate;
    if (typeof maybeToDate === 'function') {
      const d: unknown = maybeToDate.call(value);
      if (d instanceof Date && !Number.isNaN(d.getTime())) return d.getTime();
    }
  }
  return 0;
}

function isTrackBoostEligible(statusRaw: unknown): boolean {
  const status = typeof statusRaw === 'string' ? statusRaw.trim() : '';
  return status !== 'flagged_dmca' && status !== 'rejected';
}

function extractAuthToken(headers: Readonly<Record<string, string | string[] | undefined>>): string | null {
  let rawHeader: string | undefined;
  for (const [key, value] of Object.entries(headers)) {
    if (key.toLowerCase() === 'authorization') {
      rawHeader = Array.isArray(value) ? value[0] : value;
      break;
    }
  }
  if (typeof rawHeader !== 'string') return null;
  const trimmed = rawHeader.trim();
  if (trimmed.length === 0) return null;
  const stripped = trimmed.replace(/^Bearer\s+/i, '').trim();
  return stripped.length > 0 ? stripped : null;
}

function readSubscriberAttribute(event: JsonRecord, attrName: string): string | null {
  const attrs = asRecord(event['subscriber_attributes']);
  if (attrs === null) return null;
  const entry = attrs[attrName];
  if (typeof entry === 'string') {
    const trimmed = entry.trim();
    return trimmed.length > 0 ? trimmed : null;
  }
  const entryRec = asRecord(entry);
  if (entryRec !== null) {
    return readStrictString(entryRec, 'value');
  }
  return null;
}

// ───────────────────── Validation & RevenueCat REST Check ─────────────────────

export function validateActivateTrackBoostInput(raw: unknown): ActivateTrackBoostInput {
  const obj = asRecord(raw);
  if (obj === null) {
    throw new HttpsError('invalid-argument', 'Request payload must be a JSON object.');
  }

  const trackId = readStrictString(obj, 'trackId');
  if (trackId === null || trackId.length > MAX_TRACK_ID_LENGTH || trackId.includes('/')) {
    throw new HttpsError('invalid-argument', 'trackId must be a valid non-empty track identifier.');
  }

  const targetZip = readStrictString(obj, 'targetZip');
  if (targetZip === null || !VALID_ZIP_REGEX.test(targetZip)) {
    throw new HttpsError('invalid-argument', 'targetZip must be a 5-digit US ZIP code.');
  }

  const productIdRaw = readStrictString(obj, 'productId');
  if (!isBoostProductId(productIdRaw)) {
    throw new HttpsError(
      'invalid-argument',
      `productId must be one of: ${Object.keys(BOOST_DURATION_MS).join(', ')}.`,
    );
  }

  const transactionId = readStrictString(obj, 'transactionId');
  if (transactionId === null || transactionId.length > MAX_TRANSACTION_ID_LENGTH) {
    throw new HttpsError(
      'invalid-argument',
      `transactionId must be a non-empty string of at most ${MAX_TRANSACTION_ID_LENGTH} characters.`,
    );
  }

  return {
    trackId,
    targetZip,
    productId: productIdRaw,
    transactionId,
  };
}

/**
 * Verifies a consumable boost purchase against RevenueCat REST API v1
 * (`GET /v1/subscribers/{uid}`) when `REVENUECAT_SECRET_API_KEY` is configured.
 */
export async function verifyRevenueCatConsumablePurchase(params: {
  uid: string;
  productId: BoostProductId;
  transactionId: string;
  apiKey: string;
  fetcher: HttpFetcher;
  now: Date;
}): Promise<void> {
  const url = `https://api.revenuecat.com/v1/subscribers/${encodeURIComponent(params.uid)}`;
  let response;
  try {
    response = await params.fetcher(url, {
      method: 'GET',
      headers: {
        Authorization: `Bearer ${params.apiKey}`,
        Accept: 'application/json',
      },
    });
  } catch {
    throw new HttpsError(
      'unavailable',
      'Unable to reach RevenueCat to verify the boost purchase receipt.',
    );
  }

  if (!response.ok) {
    if (response.status === 404) {
      throw new HttpsError(
        'failed-precondition',
        'No RevenueCat subscriber record was found for this user.',
      );
    }
    throw new HttpsError(
      'unavailable',
      `RevenueCat purchase verification failed with status ${response.status}.`,
    );
  }

  let body: unknown;
  try {
    body = await response.json();
  } catch {
    throw new HttpsError('unavailable', 'RevenueCat returned an unreadable verification payload.');
  }

  const root = asRecord(body);
  const subscriber = root !== null ? asRecord(root['subscriber']) : null;
  const nonSubscriptions = subscriber !== null ? asRecord(subscriber['non_subscriptions']) : null;
  const purchases = nonSubscriptions !== null ? asArray(nonSubscriptions[params.productId]) : [];

  const nowMs = params.now.getTime();
  const matched = purchases.some((item) => {
    const rec = asRecord(item);
    if (rec === null) return false;

    const id = readStrictString(rec, 'id');
    const storeTxId = readStrictString(rec, 'store_transaction_id');
    if (id === params.transactionId || storeTxId === params.transactionId) {
      return true;
    }

    const purchaseMs =
      parseTimestampMillis(rec['purchase_date']) ||
      parseTimestampMillis(rec['original_purchase_date']);
    if (
      purchaseMs > 0 &&
      nowMs - purchaseMs <= RC_RECENT_PURCHASE_WINDOW_MS &&
      purchaseMs - nowMs <= RC_FUTURE_CLOCK_SKEW_MS
    ) {
      return true;
    }

    return false;
  });

  if (!matched) {
    throw new HttpsError(
      'failed-precondition',
      'Purchase receipt could not be verified for the requested boost package.',
    );
  }
}

// ───────────────────── 1. Callable: activateTrackBoost ─────────────────────

export async function runActivateTrackBoost(
  deps: ActivateTrackBoostDeps,
): Promise<ActivateTrackBoostResult> {
  const uid = typeof deps.uid === 'string' ? deps.uid.trim() : '';
  if (uid.length === 0) {
    throw new HttpsError('unauthenticated', 'Authentication is required to activate a track boost.');
  }

  const input = validateActivateTrackBoostInput(deps.data);
  const now = deps.now ?? new Date();
  const log = deps.logger ?? console;
  const fetcher = deps.fetcher ?? defaultFetcher;

  const rawApiKey =
    'revenueCatSecretApiKey' in deps
      ? deps.revenueCatSecretApiKey
      : process.env['REVENUECAT_SECRET_API_KEY'];
  const rcApiKey = isUsableSecretValue(rawApiKey) ? rawApiKey.trim() : undefined;

  if (rcApiKey !== undefined) {
    await verifyRevenueCatConsumablePurchase({
      uid,
      productId: input.productId,
      transactionId: input.transactionId,
      apiKey: rcApiKey,
      fetcher,
      now,
    });
  }

  const sanitizedTransactionId = sanitizeReceiptId(input.transactionId);
  const trackRef = deps.db.collection('tracks').doc(input.trackId);
  const receiptRef = deps.db.collection('boost_receipts').doc(sanitizedTransactionId);

  const result = await deps.db.runTransaction(async (tx): Promise<ActivateTrackBoostResult> => {
    const [trackSnap, receiptSnap] = await Promise.all([tx.get(trackRef), tx.get(receiptRef)]);

    if (!trackSnap.exists) {
      throw new HttpsError('not-found', `Track "${input.trackId}" was not found.`);
    }

    const trackData = asRecord(trackSnap.data()) ?? {};
    const artistId = readStrictString(trackData, 'artistId');
    if (artistId !== uid) {
      throw new HttpsError('permission-denied', 'Only the track owner may activate a boost.');
    }

    if (!isTrackBoostEligible(trackData['status'])) {
      throw new HttpsError(
        'failed-precondition',
        'DMCA-flagged or rejected tracks are not eligible for promotion.',
      );
    }

    if (receiptSnap.exists) {
      const receiptData = asRecord(receiptSnap.data()) ?? {};
      const receiptUid = readStrictString(receiptData, 'uid') ?? readStrictString(receiptData, 'artistId');
      const receiptTrackId = readStrictString(receiptData, 'trackId');

      if (receiptUid === uid && receiptTrackId === input.trackId) {
        const storedUntilMs =
          parseTimestampMillis(receiptData['boostedUntil']) ||
          parseTimestampMillis(trackData['boostedUntil']) ||
          now.getTime();
        const storedZip = readStrictString(receiptData, 'targetZip') ?? input.targetZip;
        const storedProductRaw = readStrictString(receiptData, 'productId');
        const storedTier: BoostProductId = isBoostProductId(storedProductRaw)
          ? storedProductRaw
          : input.productId;

        return {
          ok: true,
          trackId: input.trackId,
          boostTargetZip: storedZip,
          boostedUntil: new Date(storedUntilMs).toISOString(),
          boostTier: storedTier,
        };
      }

      throw new HttpsError(
        'already-exists',
        'This transaction receipt has already been redeemed.',
      );
    }

    const existingBoostedUntilMs = parseTimestampMillis(trackData['boostedUntil']);
    const durationMs = BOOST_DURATION_MS[input.productId];
    const boostedUntilMs = Math.max(existingBoostedUntilMs, now.getTime()) + durationMs;
    const boostedUntil = Timestamp.fromMillis(boostedUntilMs);
    const boostedUntilIso = new Date(boostedUntilMs).toISOString();

    tx.set(receiptRef, {
      transactionId: input.transactionId,
      sanitizedTransactionId,
      uid,
      artistId: uid,
      trackId: input.trackId,
      targetZip: input.targetZip,
      productId: input.productId,
      durationMs,
      boostedUntil,
      source: 'callable',
      processedAt: Timestamp.fromMillis(now.getTime()),
      createdAt: FieldValue.serverTimestamp(),
    });

    tx.update(trackRef, {
      boostTargetZip: input.targetZip,
      boostedUntil,
      boostTier: input.productId,
      boostUpdatedAt: FieldValue.serverTimestamp(),
    });

    return {
      ok: true,
      trackId: input.trackId,
      boostTargetZip: input.targetZip,
      boostedUntil: boostedUntilIso,
      boostTier: input.productId,
    };
  });

  log.info('activateTrackBoost persisted boost', {
    trackId: result.trackId,
    boostTargetZip: result.boostTargetZip,
    boostTier: result.boostTier,
    boostedUntil: result.boostedUntil,
  });

  return result;
}

// ───────────────────── 2. HTTP Webhook: revenueCatWebhook ─────────────────────

function parseWebhookBody(rawBody: unknown): JsonRecord | null {
  if (typeof rawBody === 'string') {
    try {
      return asRecord(JSON.parse(rawBody) as unknown);
    } catch {
      return null;
    }
  }
  return asRecord(rawBody);
}

export async function runRevenueCatWebhook(deps: RevenueCatWebhookDeps): Promise<void> {
  const { req, res, db } = deps;
  const now = deps.now ?? new Date();
  const log = deps.logger ?? console;

  if (req.method !== 'POST') {
    res.status(405).json({ ok: false, error: 'Method Not Allowed' });
    return;
  }

  const rawExpectedToken =
    'expectedAuthToken' in deps
      ? deps.expectedAuthToken
      : process.env['REVENUECAT_WEBHOOK_AUTH'];
  if (!isUsableSecretValue(rawExpectedToken)) {
    log.error('revenueCatWebhook rejected request: webhook auth token not configured');
    res.status(503).json({ ok: false, error: 'Webhook authentication is not configured.' });
    return;
  }

  const providedToken = extractAuthToken(req.headers);
  if (providedToken === null || !timingSafeTokenEqual(providedToken, rawExpectedToken.trim())) {
    log.warn('revenueCatWebhook rejected unauthorized request');
    res.status(401).json({ ok: false, error: 'Unauthorized' });
    return;
  }

  const payload = parseWebhookBody(req.body);
  const event = payload !== null ? asRecord(payload['event']) : null;
  if (event === null) {
    res.status(400).json({ ok: false, error: 'Missing RevenueCat event object.' });
    return;
  }

  const eventType = readStrictString(event, 'type');
  if (eventType === null) {
    res.status(400).json({ ok: false, error: 'Missing event.type.' });
    return;
  }

  const appUserId = readStrictString(event, 'app_user_id');

  // ── Case A: Consumable Artist Boost purchase ──
  if (eventType === 'NON_RENEWING_PURCHASE') {
    const productIdRaw = readStrictString(event, 'product_id');
    if (!isBoostProductId(productIdRaw)) {
      res.status(200).json({ ok: true, ignored: true, reason: 'non_boost_product' });
      return;
    }

    const trackId = readSubscriberAttribute(event, 'pending_boost_track_id');
    const targetZip = readSubscriberAttribute(event, 'pending_boost_zip');
    const rawEventId =
      readStrictString(event, 'id') ?? readStrictString(event, 'transaction_id');
    const rawTxId = readStrictString(event, 'transaction_id');

    if (
      appUserId === null ||
      appUserId.includes('/') ||
      trackId === null ||
      trackId.length > MAX_TRACK_ID_LENGTH ||
      trackId.includes('/') ||
      targetZip === null ||
      !VALID_ZIP_REGEX.test(targetZip) ||
      rawEventId === null
    ) {
      log.warn('revenueCatWebhook NON_RENEWING_PURCHASE missing required boost attributes', {
        hasAppUserId: appUserId !== null,
        hasTrackId: trackId !== null,
        hasValidZip: targetZip !== null && VALID_ZIP_REGEX.test(targetZip),
        productId: productIdRaw,
      });
      res.status(200).json({ ok: true, ignored: true, reason: 'invalid_boost_attributes' });
      return;
    }

    const sanitizedEventId = sanitizeReceiptId(rawEventId);
    const sanitizedTxId = rawTxId !== null ? sanitizeReceiptId(rawTxId) : null;
    const trackRef = db.collection('tracks').doc(trackId);
    const eventReceiptRef = db.collection('boost_receipts').doc(sanitizedEventId);
    const txReceiptRef =
      sanitizedTxId !== null && sanitizedTxId !== sanitizedEventId
        ? db.collection('boost_receipts').doc(sanitizedTxId)
        : null;

    const outcome = await db.runTransaction(
      async (
        tx,
      ): Promise<
        | { status: 'ignored'; reason: string }
        | { status: 'idempotent'; trackId: string }
        | { status: 'activated'; trackId: string; boostedUntil: string }
      > => {
        const reads = [tx.get(trackRef), tx.get(eventReceiptRef)];
        if (txReceiptRef !== null) {
          reads.push(tx.get(txReceiptRef));
        }
        const snaps = await Promise.all(reads);
        const trackSnap = snaps[0];
        const eventReceiptSnap = snaps[1];
        const txReceiptSnap = txReceiptRef !== null ? snaps[2] : undefined;

        if (!trackSnap.exists) {
          return { status: 'ignored', reason: 'track_not_found' };
        }

        const trackData = asRecord(trackSnap.data()) ?? {};
        const artistId = readStrictString(trackData, 'artistId');
        if (artistId !== appUserId) {
          return { status: 'ignored', reason: 'track_owner_mismatch' };
        }

        if (!isTrackBoostEligible(trackData['status'])) {
          return { status: 'ignored', reason: 'track_not_eligible' };
        }

        if (eventReceiptSnap.exists || (txReceiptSnap !== undefined && txReceiptSnap.exists)) {
          return { status: 'idempotent', trackId };
        }

        const existingBoostedUntilMs = parseTimestampMillis(trackData['boostedUntil']);
        const durationMs = BOOST_DURATION_MS[productIdRaw];
        const boostedUntilMs = Math.max(existingBoostedUntilMs, now.getTime()) + durationMs;
        const boostedUntil = Timestamp.fromMillis(boostedUntilMs);
        const boostedUntilIso = new Date(boostedUntilMs).toISOString();

        const receiptDoc = {
          eventId: rawEventId,
          transactionId: rawTxId ?? rawEventId,
          sanitizedReceiptId: sanitizedEventId,
          uid: appUserId,
          artistId: appUserId,
          trackId,
          targetZip,
          productId: productIdRaw,
          durationMs,
          boostedUntil,
          source: 'revenuecat_webhook',
          processedAt: Timestamp.fromMillis(now.getTime()),
          createdAt: FieldValue.serverTimestamp(),
        };

        tx.set(eventReceiptRef, receiptDoc);
        if (txReceiptRef !== null) {
          tx.set(txReceiptRef, receiptDoc);
        }

        tx.update(trackRef, {
          boostTargetZip: targetZip,
          boostedUntil,
          boostTier: productIdRaw,
          boostUpdatedAt: FieldValue.serverTimestamp(),
        });

        return { status: 'activated', trackId, boostedUntil: boostedUntilIso };
      },
    );

    if (outcome.status === 'ignored') {
      log.warn('revenueCatWebhook skipped boost persistence', {
        trackId,
        reason: outcome.reason,
      });
      res.status(200).json({ ok: true, ignored: true, reason: outcome.reason });
      return;
    }

    if (outcome.status === 'idempotent') {
      res.status(200).json({ ok: true, idempotent: true, trackId: outcome.trackId });
      return;
    }

    log.info('revenueCatWebhook persisted track boost', {
      trackId: outcome.trackId,
      boostTargetZip: targetZip,
      boostTier: productIdRaw,
      boostedUntil: outcome.boostedUntil,
    });
    res.status(200).json({
      ok: true,
      action: 'boost_activated',
      trackId: outcome.trackId,
      boostTargetZip: targetZip,
      boostedUntil: outcome.boostedUntil,
      boostTier: productIdRaw,
    });
    return;
  }

  // ── Case B: Pro subscription activation / renewal ──
  if (PRO_ACTIVATION_EVENTS.has(eventType)) {
    if (appUserId === null || appUserId.includes('/')) {
      res.status(200).json({ ok: true, ignored: true, reason: 'missing_app_user_id' });
      return;
    }

    const proProductId = readStrictString(event, 'product_id');
    const expirationAtMs = readNumber(event, 'expiration_at_ms');
    const proExpiresAt =
      expirationAtMs !== null && expirationAtMs > 0 ? Timestamp.fromMillis(expirationAtMs) : null;

    await db.collection('users').doc(appUserId).set(
      {
        isPro: true,
        proProductId,
        proExpiresAt,
        updatedAt: FieldValue.serverTimestamp(),
      },
      { merge: true },
    );

    log.info('revenueCatWebhook mirrored Pro active entitlement', {
      eventType,
      appUserId,
      proProductId,
    });
    res.status(200).json({ ok: true, action: 'pro_activated' });
    return;
  }

  // ── Case C: Pro subscription expiration ──
  if (eventType === 'EXPIRATION') {
    if (appUserId === null || appUserId.includes('/')) {
      res.status(200).json({ ok: true, ignored: true, reason: 'missing_app_user_id' });
      return;
    }

    await db.collection('users').doc(appUserId).set(
      {
        isPro: false,
        updatedAt: FieldValue.serverTimestamp(),
      },
      { merge: true },
    );

    log.info('revenueCatWebhook mirrored Pro expiration', { appUserId });
    res.status(200).json({ ok: true, action: 'pro_expired' });
    return;
  }

  // ── Case D: Unhandled / informational RevenueCat event types ──
  res.status(200).json({ ok: true, ignored: true, eventType });
}
