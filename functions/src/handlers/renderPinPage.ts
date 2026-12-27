/**
 * CAP Week 1 — Server-Side Rendered Living Pin Micro-Shell (`renderPinPage`).
 *
 * Serves `/pin/:id`, `/p/:id(-vN)`, and `/m/crimemaps/:id` with:
 *  - Dynamic per-pin OpenGraph & Twitter Card metadata pointing to `/api/og/pin/:id.png`
 *  - Inline `window.__CAP_BOOTSTRAP__` payload for sub-500ms zero-waterfall First Paint
 *  - `frame-ancestors` CSP enabling native Telegram & Discord Mini App framing
 *  - Privacy-first redaction guardrails + Presumed Innocent / Free Removal parity
 */
import * as fs from 'node:fs';
import * as path from 'node:path';
import { GENERIC_TRACK_COVER_URL } from '../utils/compliance';
import { asRecord } from '../utils/json';
import { REDACTED_LIVE_PIN_SUBTITLE } from './submitMugshotRemoval';

export interface PinPageRequestLike {
  method: string;
  path?: string;
  url?: string;
  query: Record<string, unknown>;
}

export interface PinPageResponseLike {
  status(code: number): PinPageResponseLike;
  setHeader(name: string, value: string): void;
  send(body: string): void;
}

const PIN_ID_PATTERN = /^[a-zA-Z0-9_-]{1,120}$/;
export const PIN_PAGE_CSP =
  "frame-ancestors https://*.discordsays.com https://web.telegram.org https://*.telegram.org https://hiphopmaps.com https://411appstore.com https://appstore-411.web.app https://crimemaps-515702.web.app 'self'";

export function getHipHopMapsPinOrigin(): string {
  const raw =
    typeof process.env.HIPHOP_MAPS_ORIGIN === 'string'
      ? process.env.HIPHOP_MAPS_ORIGIN.trim().replace(/\/+$/, '')
      : '';
  return raw.startsWith('https://') || raw.startsWith('http://') ? raw : 'https://hiphopmaps.com';
}

let cachedShellHtml: string | null = null;

function escapeHtmlAttr(raw: string): string {
  return raw
    .replace(/&/g, '&amp;')
    .replace(/"/g, '&quot;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;');
}

function safeInlineJson(payload: unknown): string {
  return JSON.stringify(payload)
    .replace(/</g, '\\u003c')
    .replace(/>/g, '\\u003e')
    .replace(/&/g, '\\u0026')
    .replace(/\u2028/g, '\\u2028')
    .replace(/\u2029/g, '\\u2029');
}

function toIsoString(raw: unknown): string | null {
  if (raw instanceof Date) return raw.toISOString();
  if (typeof raw === 'string' && raw.trim().length > 0) return raw;
  if (typeof raw === 'object' && raw !== null && 'toDate' in raw) {
    const fn = (raw as { toDate: unknown }).toDate;
    if (typeof fn === 'function') {
      const d = fn.call(raw);
      if (d instanceof Date && !Number.isNaN(d.getTime())) {
        return d.toISOString();
      }
    }
  }
  return null;
}

export function parsePinIdFromPagePath(rawPath: string, queryPinId: unknown): string | null {
  if (typeof queryPinId === 'string' && PIN_ID_PATTERN.test(queryPinId.trim())) {
    return queryPinId.trim();
  }
  const cleanPath = rawPath.split('?')[0]?.trim() ?? '';
  const patterns = [
    /^\/(?:pin|p)\/([a-zA-Z0-9_-]{1,120})\/?$/i,
    /^\/m\/[a-zA-Z0-9_-]{1,40}\/([a-zA-Z0-9_-]{1,120})\/?$/i,
  ];
  for (const regex of patterns) {
    const m = regex.exec(cleanPath);
    if (m?.[1] !== undefined) {
      const baseId = m[1].replace(/-v\d+$/i, '');
      if (PIN_ID_PATTERN.test(baseId)) {
        return baseId;
      }
    }
  }
  return null;
}

function loadPinShellTemplate(): string {
  if (cachedShellHtml !== null) return cachedShellHtml;
  const candidates = [
    path.resolve(__dirname, '../../assets/pin-shell.html'),
    path.resolve(__dirname, '../../../hosting/pin.html'),
    path.resolve(process.cwd(), 'assets/pin-shell.html'),
    path.resolve(process.cwd(), '../hosting/pin.html'),
  ];
  for (const filePath of candidates) {
    if (fs.existsSync(filePath)) {
      cachedShellHtml = fs.readFileSync(filePath, 'utf8');
      return cachedShellHtml;
    }
  }
  throw new Error('CAP Micro-Shell template (pin-shell.html / hosting/pin.html) not found.');
}

export interface PinPageMetadata {
  pinId: string | null;
  pageTitle: string;
  ogTitle: string;
  ogDescription: string;
  ogImageUrl: string;
  canonicalUrl: string;
  isRedacted: boolean;
  bootstrap: Record<string, unknown>;
}

export function injectPinMetaAndBootstrap(templateHtml: string, meta: PinPageMetadata): string {
  let html = templateHtml;

  const replaceMeta = (pattern: RegExp, replacement: string): void => {
    html = html.replace(pattern, replacement);
  };

  replaceMeta(/<title>[\s\S]*?<\/title>/i, `<title>${escapeHtmlAttr(meta.pageTitle)}</title>`);
  replaceMeta(
    /<meta\s+name="description"\s+content="[^"]*"\s*\/?>/i,
    `<meta name="description" content="${escapeHtmlAttr(meta.ogDescription)}">`,
  );
  replaceMeta(
    /<meta\s+property="og:title"\s+content="[^"]*"\s*\/?>/i,
    `<meta property="og:title" content="${escapeHtmlAttr(meta.ogTitle)}">`,
  );
  replaceMeta(
    /<meta\s+property="og:description"\s+content="[^"]*"\s*\/?>/i,
    `<meta property="og:description" content="${escapeHtmlAttr(meta.ogDescription)}">`,
  );
  html = html.replace(/<meta\s+property="og:url"\s+content="[^"]*"\s*\/?>\s*/gi, '');
  html = html.replace(/<link\s+rel="canonical"\s+href="[^"]*"\s*\/?>\s*/gi, '');
  replaceMeta(
    /<meta\s+property="og:image"\s+content="[^"]*"\s*\/?>/i,
    `<meta property="og:image" content="${escapeHtmlAttr(meta.ogImageUrl)}">\n  <meta property="og:image:width" content="1200">\n  <meta property="og:image:height" content="630">\n  <meta property="og:url" content="${escapeHtmlAttr(meta.canonicalUrl)}">\n  <link rel="canonical" href="${escapeHtmlAttr(meta.canonicalUrl)}">`,
  );
  replaceMeta(
    /<meta\s+name="twitter:title"\s+content="[^"]*"\s*\/?>/i,
    `<meta name="twitter:title" content="${escapeHtmlAttr(meta.ogTitle)}">`,
  );
  replaceMeta(
    /<meta\s+name="twitter:description"\s+content="[^"]*"\s*\/?>/i,
    `<meta name="twitter:description" content="${escapeHtmlAttr(meta.ogDescription)}">`,
  );
  replaceMeta(
    /<meta\s+name="twitter:image"\s+content="[^"]*"\s*\/?>/i,
    `<meta name="twitter:image" content="${escapeHtmlAttr(meta.ogImageUrl)}">`,
  );

  const bootstrapScript = `<script>window.__CAP_BOOTSTRAP__=${safeInlineJson(meta.bootstrap)};</script>`;
  if (html.includes('</head>')) {
    html = html.replace('</head>', `  ${bootstrapScript}\n</head>`);
  } else {
    html = `${bootstrapScript}\n${html}`;
  }
  return html;
}

export interface RunRenderPinPageDeps {
  db: FirebaseFirestore.Firestore;
  req: PinPageRequestLike;
  res: PinPageResponseLike;
  templateHtmlOverride?: string;
}

export async function runRenderPinPage(deps: RunRenderPinPageDeps): Promise<void> {
  const { db, req, res } = deps;
  if (req.method !== 'GET' && req.method !== 'HEAD') {
    res.status(405).send('Method Not Allowed');
    return;
  }

  const rawPath = req.path ?? req.url ?? '';
  const pinId = parsePinIdFromPagePath(rawPath, req.query['id']);
  const refCode = typeof req.query['r'] === 'string' ? req.query['r'].trim().slice(0, 32) : '';
  const hopNum =
    typeof req.query['h'] === 'string' && /^\d+$/.test(req.query['h'])
      ? Math.min(20, Number(req.query['h']))
      : 0;
  const srcChannel =
    typeof req.query['ch'] === 'string' ? req.query['ch'].trim().toLowerCase().slice(0, 24) : '';

  let pinPayload: Record<string, unknown> | null = null;
  let commentsPayload: Array<Record<string, unknown>> = [];
  let audioUrl: string | null = null;
  let isRedacted = false;

  if (pinId !== null) {
    try {
      const pinSnap = await db.collection('live_pins').doc(pinId).get();
      if (pinSnap.exists) {
        const raw = asRecord(pinSnap.data()) ?? {};
        isRedacted = raw['isRedacted'] === true;

        const targetType = typeof raw['targetType'] === 'string' ? raw['targetType'] : 'pin';
        const targetId = typeof raw['targetId'] === 'string' ? raw['targetId'] : '';

        pinPayload = {
          id: pinId,
          targetType,
          targetId,
          title: isRedacted
            ? 'Record Removed Pending Verification'
            : typeof raw['title'] === 'string' && raw['title'].trim().length > 0
              ? raw['title'].trim()
              : 'HipHop Maps Live Pin',
          subtitle: isRedacted
            ? REDACTED_LIVE_PIN_SUBTITLE
            : typeof raw['subtitle'] === 'string'
              ? raw['subtitle'].trim()
              : '',
          cityName: typeof raw['cityName'] === 'string' ? raw['cityName'].trim() : '',
          stateCode: typeof raw['stateCode'] === 'string' ? raw['stateCode'].trim() : '',
          previewImageUrl: isRedacted
            ? ''
            : typeof raw['previewImageUrl'] === 'string'
              ? raw['previewImageUrl'].trim()
              : targetType === 'track'
                ? GENERIC_TRACK_COVER_URL
                : '',
          creatorName: typeof raw['creatorName'] === 'string' ? raw['creatorName'].trim() : '',
          initialComment: isRedacted
            ? ''
            : typeof raw['initialComment'] === 'string'
              ? raw['initialComment'].trim()
              : '',
          upvotes: typeof raw['upvotes'] === 'number' ? raw['upvotes'] : 0,
          downvotes: typeof raw['downvotes'] === 'number' ? raw['downvotes'] : 0,
          commentCount: typeof raw['commentCount'] === 'number' ? raw['commentCount'] : 0,
          isRedacted,
          createdAt: toIsoString(raw['createdAt']),
          updatedAt: toIsoString(raw['updatedAt']),
        };

        // Load initial comments + optional track audio URL in parallel.
        const [commentsResult, trackResult] = await Promise.all([
          db
            .collection(`live_pins/${pinId}/comments`)
            .orderBy('createdAt', 'desc')
            .limit(40)
            .get()
            .catch(() => null),
          targetType === 'track' && targetId.length > 0
            ? db
                .collection('tracks')
                .doc(targetId)
                .get()
                .catch(() => null)
            : Promise.resolve(null),
        ]);

        if (commentsResult !== null) {
          commentsPayload = commentsResult.docs.map((doc) => {
            const c = asRecord(doc.data()) ?? {};
            return {
              id: doc.id,
              authorName: typeof c['authorName'] === 'string' ? c['authorName'] : 'Community Member',
              text: typeof c['text'] === 'string' ? c['text'] : '',
              upvotes: typeof c['upvotes'] === 'number' ? c['upvotes'] : 0,
              downvotes: typeof c['downvotes'] === 'number' ? c['downvotes'] : 0,
              createdAt: toIsoString(c['createdAt']),
            };
          });
        }

        if (trackResult !== null && trackResult.exists) {
          const trackData = asRecord(trackResult.data()) ?? {};
          if (typeof trackData['audioUrl'] === 'string' && trackData['audioUrl'].trim().startsWith('https://')) {
            audioUrl = trackData['audioUrl'].trim();
          }
        }
      }
    } catch {
      // Serve fallback Micro-Shell cleanly; client script can still hydrate.
    }
  }

  const title =
    pinPayload !== null && typeof pinPayload['title'] === 'string'
      ? pinPayload['title']
      : 'Live Pin Thread';
  const cityParts = [
    pinPayload !== null && typeof pinPayload['cityName'] === 'string' ? pinPayload['cityName'] : '',
    pinPayload !== null && typeof pinPayload['stateCode'] === 'string' ? pinPayload['stateCode'] : '',
  ].filter(Boolean);
  const citySuffix = cityParts.length > 0 ? ` • ${cityParts.join(', ')}` : '';

  const upvotes = pinPayload !== null && typeof pinPayload['upvotes'] === 'number' ? pinPayload['upvotes'] : 0;
  const commentCount =
    pinPayload !== null && typeof pinPayload['commentCount'] === 'number'
      ? Math.max(pinPayload['commentCount'], commentsPayload.length)
      : commentsPayload.length;

  const origin = getHipHopMapsPinOrigin();
  const ogVersion = `${commentCount}-${upvotes}-${isRedacted ? 'r' : 'a'}`;
  const ogTitle = isRedacted
    ? 'Record Removed Pending Verification | HipHop Maps'
    : `${title}${citySuffix} | HipHop Maps Live Pin`;
  const ogDescription = isRedacted
    ? REDACTED_LIVE_PIN_SUBTITLE
    : `▲ ${upvotes} votes · ${commentCount} live comments — Tap to vote, reply, or stream instantly with zero install.`;
  const ogImageUrl =
    pinId !== null
      ? `${origin}/api/og/pin/${encodeURIComponent(pinId)}.png?v=${encodeURIComponent(ogVersion)}`
      : `${origin}/og-card.png`;
  const canonicalUrl = pinId !== null ? `${origin}/p/${encodeURIComponent(pinId)}` : `${origin}/pin`;

  const templateHtml = deps.templateHtmlOverride ?? loadPinShellTemplate();
  const renderedHtml = injectPinMetaAndBootstrap(templateHtml, {
    pinId,
    pageTitle: ogTitle,
    ogTitle,
    ogDescription,
    ogImageUrl,
    canonicalUrl,
    isRedacted,
    bootstrap: {
      pinId,
      pin: pinPayload,
      comments: commentsPayload,
      audioUrl,
      ogImageUrl,
      capsuleImageUrl:
        pinId !== null
          ? `${origin}/api/og/pin/${encodeURIComponent(pinId)}.png?mode=capsule&v=${encodeURIComponent(ogVersion)}`
          : `${origin}/og-card.png`,
      attribution: {
        refCode,
        hop: hopNum,
        channel: srcChannel,
      },
    },
  });

  res.setHeader('Content-Type', 'text/html; charset=utf-8');
  res.setHeader(
    'Cache-Control',
    isRedacted
      ? 'public, max-age=0, s-maxage=30, must-revalidate'
      : 'public, max-age=15, s-maxage=60',
  );
  res.setHeader('Content-Security-Policy', PIN_PAGE_CSP);
  res.status(200).send(req.method === 'HEAD' ? '' : renderedHtml);
}
