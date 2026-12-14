/**
 * CAP Week 1 — Zero-Login Guest Interactive Actions (`submitLivePinAction`)
 * & Cross-Messenger Viral Attribution Hop Logger (`logShareHop`).
 *
 * Removes the login wall inside iMessage, Google Messages (RCS), WhatsApp,
 * Telegram, Discord, and Instagram/Messenger webviews while enforcing:
 *  - Per-guest transaction-deduplicated voting
 *  - Per-guest comment rate limiting (5 comments / 10 minutes)
 *  - PII / spam URL scrubbing & redacted-pin lockouts
 *  - Clean viral hop tracking (`?r=&h=&ch=`) in `share_hops`
 */
import * as crypto from 'node:crypto';
import { asRecord } from '../utils/json';
import { LoggerLike } from './ingestCrimeFeeds';

export interface JsonRequestLike {
  method: string;
  body: unknown;
  headers: Record<string, string | string[] | undefined>;
}

export interface JsonResponseLike {
  status(code: number): JsonResponseLike;
  setHeader(name: string, value: string): void;
  json(payload: unknown): void;
  send(body: string): void;
}

const ID_PATTERN = /^[a-zA-Z0-9_-]{1,120}$/;
const GUEST_ID_PATTERN = /^[a-zA-Z0-9_-]{8,80}$/;
const MAX_COMMENT_LENGTH = 500;
const MAX_AUTHOR_LENGTH = 40;
const RATE_LIMIT_WINDOW_MS = 10 * 60 * 1000;
const MAX_COMMENTS_PER_WINDOW = 5;

const ALLOWED_CHANNELS = new Set([
  'imessage',
  'rcs',
  'sms',
  'whatsapp',
  'telegram',
  'discord',
  'messenger',
  'instagram',
  'web',
  'native',
  'capsule',
  'unknown',
]);

const ALLOWED_EVENTS = new Set(['view', 'share', 'vote', 'comment', 'audio_play', 'install_click']);

/**
 * Strips raw phone numbers, SSNs, email addresses, and external spam URLs from
 * guest comments to protect privacy and prevent link-spam abuse in chat threads.
 */
export function sanitizeGuestComment(raw: string): string {
  return raw
    .replace(/\b\d{3}[-.\s]?\d{2}[-.\s]?\d{4}\b/g, '[redacted]')
    .replace(/\b(?:\+?1[-.\s]?)?\(?\d{3}\)?[-.\s]?\d{3}[-.\s]?\d{4}\b/g, '[redacted-phone]')
    .replace(/[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}/g, '[redacted-email]')
    .replace(/https?:\/\/\S+/gi, '[link-removed]')
    .replace(/\s+/g, ' ')
    .trim();
}

function hashKey(raw: string): string {
  return crypto.createHash('sha256').update(raw).digest('hex').slice(0, 24);
}

function parseBody(raw: unknown): Record<string, unknown> | null {
  if (typeof raw === 'string') {
    try {
      return asRecord(JSON.parse(raw));
    } catch {
      return null;
    }
  }
  return asRecord(raw);
}

function setCorsHeaders(res: JsonResponseLike): void {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');
  res.setHeader('Cache-Control', 'no-store');
}

export interface SubmitLivePinActionDeps {
  db: FirebaseFirestore.Firestore;
  req: JsonRequestLike;
  res: JsonResponseLike;
  now?: Date;
  logger?: LoggerLike;
}

export async function runSubmitLivePinAction(deps: SubmitLivePinActionDeps): Promise<void> {
  const { db, req, res } = deps;
  const now = deps.now ?? new Date();
  const log = deps.logger ?? console;
  setCorsHeaders(res);

  if (req.method === 'OPTIONS') {
    res.status(204).send('');
    return;
  }
  if (req.method !== 'POST') {
    res.status(405).json({ error: 'Method Not Allowed' });
    return;
  }

  const body = parseBody(req.body);
  if (body === null) {
    res.status(400).json({ error: 'Invalid JSON request body.' });
    return;
  }

  const action = typeof body['action'] === 'string' ? body['action'].trim() : '';
  const pinId = typeof body['pinId'] === 'string' ? body['pinId'].trim() : '';
  const guestId = typeof body['guestId'] === 'string' ? body['guestId'].trim() : '';

  if (!ID_PATTERN.test(pinId)) {
    res.status(400).json({ error: 'Valid pinId is required.' });
    return;
  }
  if (!GUEST_ID_PATTERN.test(guestId)) {
    res.status(400).json({ error: 'Valid guestId is required.' });
    return;
  }

  const pinRef = db.collection('live_pins').doc(pinId);

  if (action === 'vote_pin') {
    const direction = body['direction'] === 'up' || body['direction'] === 'down' ? body['direction'] : null;
    if (direction === null) {
      res.status(400).json({ error: 'direction must be "up" or "down".' });
      return;
    }

    const voteDocId = hashKey(`${pinId}:${guestId}`);
    const voteRef = db.collection('live_pin_web_votes').doc(voteDocId);

    try {
      const result = await db.runTransaction(async (tx) => {
        const [pinSnap, voteSnap] = await Promise.all([tx.get(pinRef), tx.get(voteRef)]);
        if (!pinSnap.exists) {
          return { notFound: true as const };
        }
        const pinData = asRecord(pinSnap.data()) ?? {};
        let upvotes = typeof pinData['upvotes'] === 'number' ? pinData['upvotes'] : 0;
        let downvotes = typeof pinData['downvotes'] === 'number' ? pinData['downvotes'] : 0;

        const prevData = voteSnap.exists ? asRecord(voteSnap.data()) : null;
        const prevDir = prevData?.['direction'] === 'up' || prevData?.['direction'] === 'down'
          ? prevData['direction']
          : null;

        let activeDirection: 'up' | 'down' | null = direction;
        if (prevDir === direction) {
          // Toggle off if guest taps the same vote again.
          activeDirection = null;
          if (direction === 'up') upvotes = Math.max(0, upvotes - 1);
          else downvotes = Math.max(0, downvotes - 1);
        } else {
          if (prevDir === 'up') upvotes = Math.max(0, upvotes - 1);
          if (prevDir === 'down') downvotes = Math.max(0, downvotes - 1);
          if (direction === 'up') upvotes += 1;
          else downvotes += 1;
        }

        tx.set(pinRef, { upvotes, downvotes, updatedAt: now }, { merge: true });
        tx.set(
          voteRef,
          { pinId, guestHash: hashKey(guestId), direction: activeDirection, updatedAt: now },
          { merge: true },
        );

        return { notFound: false as const, upvotes, downvotes, activeDirection };
      });

      if (result.notFound) {
        res.status(404).json({ error: 'Live Pin not found.' });
        return;
      }

      res.status(200).json({
        ok: true,
        action: 'vote_pin',
        pinId,
        upvotes: result.upvotes,
        downvotes: result.downvotes,
        activeDirection: result.activeDirection,
      });
      return;
    } catch (err) {
      log.error('submitLivePinAction vote_pin failed', {
        pinId,
        error: err instanceof Error ? err.message : String(err),
      });
      res.status(500).json({ error: 'Unable to record vote right now.' });
      return;
    }
  }

  if (action === 'vote_comment') {
    const commentId = typeof body['commentId'] === 'string' ? body['commentId'].trim() : '';
    const direction = body['direction'] === 'up' || body['direction'] === 'down' ? body['direction'] : null;
    if (!ID_PATTERN.test(commentId) || direction === null) {
      res.status(400).json({ error: 'Valid commentId and direction ("up"|"down") are required.' });
      return;
    }

    const commentRef = db.collection(`live_pins/${pinId}/comments`).doc(commentId);
    const voteRef = db.collection('live_pin_web_votes').doc(hashKey(`c:${pinId}:${commentId}:${guestId}`));

    try {
      const result = await db.runTransaction(async (tx) => {
        const [commentSnap, voteSnap] = await Promise.all([tx.get(commentRef), tx.get(voteRef)]);
        if (!commentSnap.exists) {
          return { notFound: true as const };
        }
        const data = asRecord(commentSnap.data()) ?? {};
        let upvotes = typeof data['upvotes'] === 'number' ? data['upvotes'] : 0;
        let downvotes = typeof data['downvotes'] === 'number' ? data['downvotes'] : 0;

        const prevData = voteSnap.exists ? asRecord(voteSnap.data()) : null;
        const prevDir = prevData?.['direction'] === 'up' || prevData?.['direction'] === 'down'
          ? prevData['direction']
          : null;

        let activeDirection: 'up' | 'down' | null = direction;
        if (prevDir === direction) {
          activeDirection = null;
          if (direction === 'up') upvotes = Math.max(0, upvotes - 1);
          else downvotes = Math.max(0, downvotes - 1);
        } else {
          if (prevDir === 'up') upvotes = Math.max(0, upvotes - 1);
          if (prevDir === 'down') downvotes = Math.max(0, downvotes - 1);
          if (direction === 'up') upvotes += 1;
          else downvotes += 1;
        }

        tx.set(commentRef, { upvotes, downvotes }, { merge: true });
        tx.set(
          voteRef,
          { pinId, commentId, guestHash: hashKey(guestId), direction: activeDirection, updatedAt: now },
          { merge: true },
        );
        return { notFound: false as const, upvotes, downvotes, activeDirection };
      });

      if (result.notFound) {
        res.status(404).json({ error: 'Comment not found.' });
        return;
      }

      res.status(200).json({
        ok: true,
        action: 'vote_comment',
        commentId,
        upvotes: result.upvotes,
        downvotes: result.downvotes,
        activeDirection: result.activeDirection,
      });
      return;
    } catch (err) {
      log.error('submitLivePinAction vote_comment failed', {
        pinId,
        commentId,
        error: err instanceof Error ? err.message : String(err),
      });
      res.status(500).json({ error: 'Unable to record comment vote right now.' });
      return;
    }
  }

  if (action === 'add_comment') {
    const rawText = typeof body['text'] === 'string' ? body['text'] : '';
    const sanitizedText = sanitizeGuestComment(rawText);
    if (sanitizedText.length === 0 || sanitizedText.length > MAX_COMMENT_LENGTH) {
      res.status(400).json({
        error: `Comment must be between 1 and ${MAX_COMMENT_LENGTH} characters.`,
      });
      return;
    }

    const rawAuthor = typeof body['authorName'] === 'string' ? body['authorName'].trim() : '';
    const safeAuthor =
      sanitizeGuestComment(rawAuthor).slice(0, MAX_AUTHOR_LENGTH) || 'Chat Guest';

    const guestHash = hashKey(guestId);
    const rateRef = db.collection('cap_rate_limits').doc(`comment_${guestHash}`);
    const commentId = `c_${now.getTime().toString(36)}_${crypto.randomBytes(4).toString('hex')}`;
    const commentRef = db.collection(`live_pins/${pinId}/comments`).doc(commentId);

    try {
      const result = await db.runTransaction(async (tx) => {
        const [pinSnap, rateSnap] = await Promise.all([tx.get(pinRef), tx.get(rateRef)]);
        if (!pinSnap.exists) {
          return { status: 'not_found' as const };
        }
        const pinData = asRecord(pinSnap.data()) ?? {};
        if (pinData['isRedacted'] === true) {
          return { status: 'redacted' as const };
        }

        const rateData = rateSnap.exists ? asRecord(rateSnap.data()) : null;
        const windowStartMs =
          typeof rateData?.['windowStartMs'] === 'number' ? rateData['windowStartMs'] : 0;
        const prevCount = typeof rateData?.['count'] === 'number' ? rateData['count'] : 0;
        const inSameWindow = now.getTime() - windowStartMs < RATE_LIMIT_WINDOW_MS;
        const nextCount = inSameWindow ? prevCount + 1 : 1;

        if (inSameWindow && prevCount >= MAX_COMMENTS_PER_WINDOW) {
          return { status: 'rate_limited' as const };
        }

        const nextCommentCount =
          (typeof pinData['commentCount'] === 'number' ? pinData['commentCount'] : 0) + 1;

        const commentDoc = {
          id: commentId,
          pinId,
          authorId: `guest_${guestHash.slice(0, 12)}`,
          authorName: safeAuthor,
          text: sanitizedText,
          upvotes: 1,
          downvotes: 0,
          source: 'cap_micro_shell',
          createdAt: now,
        };

        tx.set(commentRef, commentDoc);
        tx.set(pinRef, { commentCount: nextCommentCount, updatedAt: now }, { merge: true });
        tx.set(
          rateRef,
          {
            windowStartMs: inSameWindow ? windowStartMs : now.getTime(),
            count: nextCount,
            updatedAt: now,
          },
          { merge: true },
        );

        return { status: 'created' as const, comment: commentDoc, commentCount: nextCommentCount };
      });

      if (result.status === 'not_found') {
        res.status(404).json({ error: 'Live Pin not found.' });
        return;
      }
      if (result.status === 'redacted') {
        res.status(403).json({ error: 'Comments are closed on removed or redacted records.' });
        return;
      }
      if (result.status === 'rate_limited') {
        res.status(429).json({
          error: 'Too many replies in a short time. Please wait a few minutes before replying again.',
        });
        return;
      }

      res.status(201).json({
        ok: true,
        action: 'add_comment',
        commentCount: result.commentCount,
        comment: {
          ...result.comment,
          createdAt: now.toISOString(),
        },
      });
      return;
    } catch (err) {
      log.error('submitLivePinAction add_comment failed', {
        pinId,
        error: err instanceof Error ? err.message : String(err),
      });
      res.status(500).json({ error: 'Unable to post comment right now.' });
      return;
    }
  }

  res.status(400).json({ error: 'Unsupported action. Use vote_pin, vote_comment, or add_comment.' });
}

export interface LogShareHopDeps {
  db: FirebaseFirestore.Firestore;
  req: JsonRequestLike;
  res: JsonResponseLike;
  now?: Date;
}

export async function runLogShareHop(deps: LogShareHopDeps): Promise<void> {
  const { db, req, res } = deps;
  const now = deps.now ?? new Date();
  setCorsHeaders(res);

  if (req.method === 'OPTIONS') {
    res.status(204).send('');
    return;
  }
  if (req.method !== 'POST') {
    res.status(405).json({ error: 'Method Not Allowed' });
    return;
  }

  const body = parseBody(req.body);
  if (body === null) {
    res.status(400).json({ error: 'Invalid JSON request body.' });
    return;
  }

  const pinId = typeof body['pinId'] === 'string' ? body['pinId'].trim() : '';
  const channelRaw = typeof body['channel'] === 'string' ? body['channel'].trim().toLowerCase() : 'unknown';
  const eventRaw = typeof body['event'] === 'string' ? body['event'].trim().toLowerCase() : 'view';
  const sharerCodeRaw = typeof body['sharerCode'] === 'string' ? body['sharerCode'].trim() : '';
  const guestIdRaw = typeof body['guestId'] === 'string' ? body['guestId'].trim() : '';
  const hopRaw = typeof body['hop'] === 'number' && Number.isFinite(body['hop']) ? Math.max(0, Math.min(20, Math.floor(body['hop']))) : 0;

  if (!ID_PATTERN.test(pinId)) {
    res.status(400).json({ error: 'Valid pinId is required.' });
    return;
  }

  const channel = ALLOWED_CHANNELS.has(channelRaw) ? channelRaw : 'unknown';
  const event = ALLOWED_EVENTS.has(eventRaw) ? eventRaw : 'view';
  const sharerCode = ID_PATTERN.test(sharerCodeRaw) ? sharerCodeRaw.slice(0, 32) : null;
  const guestHash = guestIdRaw.length > 0 ? hashKey(guestIdRaw) : null;

  const hopDocId = `hop_${now.getTime().toString(36)}_${crypto.randomBytes(4).toString('hex')}`;
  await db.collection('share_hops').doc(hopDocId).set({
    pinId,
    channel,
    event,
    sharerCode,
    hop: hopRaw,
    guestHash,
    createdAt: now,
  });

  res.status(200).json({ ok: true, id: hopDocId });
}
