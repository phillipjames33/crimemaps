/**
 * CAP Week 1 — Dynamic Living OG Card & Screenshot-Proof OCR Capsule Renderer.
 *
 * Generates crisp 1200x630 (OG) or 1080x1080 (?mode=capsule) PNG images for any
 * HipHop Maps Live Pin (`live_pins/{pinId}`) with:
 *  - ZERO faces on link previews by default (privacy-first compliance)
 *  - Instant redacted tombstone rendering when `isRedacted === true`
 *  - Presumed Innocent badge on `incident` cards
 *  - Live upvote & comment counters, scannable QR matrix, and OCR shortlink pill
 */
import * as fs from 'node:fs';
import * as path from 'node:path';
import { initWasm, Resvg } from '@resvg/resvg-wasm';
import * as QRCode from 'qrcode';
import { REDACTED_LIVE_PIN_SUBTITLE } from './submitMugshotRemoval';
import { asRecord } from '../utils/json';

export interface PinOgCardModel {
  pinId: string;
  targetType: 'incident' | 'track' | 'memorial' | 'pin';
  title: string;
  subtitle: string;
  cityLabel: string;
  upvotes: number;
  commentCount: number;
  isRedacted: boolean;
  shortUrl: string;
  mode: 'og' | 'capsule';
}

export interface OgRequestLike {
  method: string;
  path?: string;
  url?: string;
  query: Record<string, unknown>;
}

export interface OgResponseLike {
  status(code: number): OgResponseLike;
  setHeader(name: string, value: string): void;
  send(body: Buffer | string): void;
}

const PIN_ID_PATTERN = /^[a-zA-Z0-9_-]{1,120}$/;

function getHipHopMapsPinHost(): string {
  const raw =
    typeof process.env.HIPHOP_MAPS_ORIGIN === 'string'
      ? process.env.HIPHOP_MAPS_ORIGIN.trim().replace(/\/+$/, '')
      : '';
  const origin = raw.startsWith('https://') || raw.startsWith('http://') ? raw : 'https://hiphopmaps.com';
  try {
    return new URL(origin).host;
  } catch {
    return 'hiphopmaps.com';
  }
}

let wasmInitPromise: Promise<void> | null = null;
let cachedFontBuffers: Uint8Array[] | null = null;

function ensureWasmInitialized(): Promise<void> {
  if (wasmInitPromise === null) {
    const wasmPath = require.resolve('@resvg/resvg-wasm/index_bg.wasm');
    const wasmBytes = fs.readFileSync(wasmPath);
    wasmInitPromise = initWasm(wasmBytes);
  }
  return wasmInitPromise;
}

function loadFontBuffers(): Uint8Array[] {
  if (cachedFontBuffers !== null) return cachedFontBuffers;
  const candidates = [
    path.resolve(__dirname, '../../assets/fonts/Roboto-Regular.ttf'),
    path.resolve(__dirname, '../../assets/fonts/Roboto-Bold.ttf'),
    path.resolve(process.cwd(), 'assets/fonts/Roboto-Regular.ttf'),
    path.resolve(process.cwd(), 'assets/fonts/Roboto-Bold.ttf'),
  ];
  const seen = new Set<string>();
  const buffers: Uint8Array[] = [];
  for (const filePath of candidates) {
    if (!seen.has(filePath) && fs.existsSync(filePath)) {
      seen.add(filePath);
      buffers.push(new Uint8Array(fs.readFileSync(filePath)));
    }
  }
  cachedFontBuffers = buffers;
  return buffers;
}

function escapeXml(raw: string): string {
  return raw
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

function wrapLines(text: string, maxCharsPerLine: number, maxLines: number): string[] {
  const words = text.trim().replace(/\s+/g, ' ').split(' ').filter(Boolean);
  if (words.length === 0) return [];
  const lines: string[] = [];
  let current = '';

  for (const word of words) {
    const next = current.length === 0 ? word : `${current} ${word}`;
    if (next.length <= maxCharsPerLine) {
      current = next;
    } else {
      if (current.length > 0) {
        lines.push(current);
        if (lines.length >= maxLines) break;
      }
      current = word.length > maxCharsPerLine ? `${word.slice(0, maxCharsPerLine - 1)}…` : word;
    }
  }
  if (lines.length < maxLines && current.length > 0) {
    lines.push(current);
  }
  if (lines.length === maxLines && words.join(' ').length > lines.join(' ').length + 2) {
    const last = lines[maxLines - 1] ?? '';
    lines[maxLines - 1] = last.endsWith('…') ? last : `${last.slice(0, Math.max(1, maxCharsPerLine - 1))}…`;
  }
  return lines;
}

function buildQrSvgPath(url: string, x: number, y: number, size: number): string {
  const qr = QRCode.create(url, { errorCorrectionLevel: 'M' });
  const count = qr.modules.size;
  const data = qr.modules.data;
  const quiet = 2;
  const totalModules = count + quiet * 2;
  const cell = size / totalModules;
  let pathD = '';

  for (let row = 0; row < count; row++) {
    for (let col = 0; col < count; col++) {
      if (data[row * count + col]) {
        const px = (x + (col + quiet) * cell).toFixed(2);
        const py = (y + (row + quiet) * cell).toFixed(2);
        const w = (cell + 0.08).toFixed(2);
        pathD += `M${px},${py}h${w}v${w}h-${w}z`;
      }
    }
  }

  return `<rect x="${x}" y="${y}" width="${size}" height="${size}" rx="16" fill="#FFFFFF"/>` +
    `<path d="${pathD}" fill="#0B0F17"/>`;
}

function categoryTheme(targetType: PinOgCardModel['targetType'], isRedacted: boolean): {
  label: string;
  accent: string;
  accentSoft: string;
} {
  if (isRedacted) {
    return {
      label: 'RECORD REMOVED / REDACTED',
      accent: '#10B981',
      accentSoft: 'rgba(16,185,129,0.18)',
    };
  }
  switch (targetType) {
    case 'incident':
      return {
        label: 'LIVE CRIME PIN • PUBLIC RECORD',
        accent: '#EF4444',
        accentSoft: 'rgba(239,68,68,0.18)',
      };
    case 'track':
      return {
        label: 'INDIE STREAM / PODCAST DROP',
        accent: '#38BDF8',
        accentSoft: 'rgba(56,189,248,0.18)',
      };
    case 'memorial':
      return {
        label: 'HIP-HOP MEMORIAL TRIBUTE',
        accent: '#F59E0B',
        accentSoft: 'rgba(245,158,11,0.18)',
      };
    default:
      return {
        label: 'LIVE COMMUNITY PIN',
        accent: '#10B981',
        accentSoft: 'rgba(16,185,129,0.18)',
      };
  }
}

export function buildPinOgSvg(model: PinOgCardModel): string {
  const isCapsule = model.mode === 'capsule';
  const width = isCapsule ? 1080 : 1200;
  const height = isCapsule ? 1080 : 630;
  const theme = categoryTheme(model.targetType, model.isRedacted);

  const safeTitle = model.isRedacted ? 'Record Removed Pending Verification' : model.title;
  const safeSubtitle = model.isRedacted ? REDACTED_LIVE_PIN_SUBTITLE : model.subtitle;

  const titleLines = wrapLines(safeTitle, isCapsule ? 24 : 28, 3);
  const subLines = wrapLines(safeSubtitle, isCapsule ? 44 : 48, 2);

  const qrSize = isCapsule ? 210 : 176;
  const qrX = width - qrSize - 56;
  const qrY = height - qrSize - 56;
  const fullShortUrl = `https://${model.shortUrl}`;
  const qrBlock = buildQrSvgPath(fullShortUrl, qrX, qrY, qrSize);

  const radarCx = isCapsule ? 860 : 970;
  const radarCy = isCapsule ? 250 : 210;

  const titleStartY = isCapsule ? 275 : 225;
  const titleLineHeight = isCapsule ? 66 : 56;
  const titleFontSize = isCapsule ? 54 : 46;

  const subStartY = titleStartY + titleLines.length * titleLineHeight + 18;
  const statsY = isCapsule ? 680 : 458;

  const presumedInnocentBadge =
    !model.isRedacted && model.targetType === 'incident'
      ? `<rect x="56" y="${statsY - 58}" width="540" height="36" rx="8" fill="rgba(245,158,11,0.14)" stroke="rgba(245,158,11,0.45)" stroke-width="1.2"/>
         <text x="72" y="${statsY - 34}" fill="#FDE68A" font-family="Roboto" font-size="16" font-weight="700">ALLEGED PUBLIC RECORD • PRESUMED INNOCENT UNTIL PROVEN GUILTY</text>`
      : '';

  const cityPill =
    model.cityLabel.trim().length > 0
      ? `<rect x="56" y="128" width="${Math.min(460, Math.max(180, model.cityLabel.length * 13 + 48))}" height="38" rx="19" fill="rgba(255,255,255,0.07)" stroke="rgba(148,163,184,0.32)" stroke-width="1"/>
         <text x="78" y="153" fill="#CBD5E1" font-family="Roboto" font-size="19" font-weight="700">${escapeXml(model.cityLabel.toUpperCase())}</text>`
      : '';

  const titleSvg = titleLines
    .map(
      (line, idx) =>
        `<text x="56" y="${titleStartY + idx * titleLineHeight}" fill="#F8FAFC" font-family="Roboto" font-size="${titleFontSize}" font-weight="700">${escapeXml(line)}</text>`,
    )
    .join('\n');

  const subSvg = subLines
    .map(
      (line, idx) =>
        `<text x="56" y="${subStartY + idx * 32}" fill="#94A3B8" font-family="Roboto" font-size="22" font-weight="400">${escapeXml(line)}</text>`,
    )
    .join('\n');

  const upvoteText = `UPVOTES: ${model.upvotes}`;
  const commentText = `LIVE COMMENTS: ${model.commentCount}`;

  return `<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}" viewBox="0 0 ${width} ${height}">
  <defs>
    <linearGradient id="bgGrad" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#070B12"/>
      <stop offset="55%" stop-color="#0F172A"/>
      <stop offset="100%" stop-color="#141F35"/>
    </linearGradient>
    <radialGradient id="glow" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="${theme.accent}" stop-opacity="0.34"/>
      <stop offset="100%" stop-color="${theme.accent}" stop-opacity="0"/>
    </radialGradient>
  </defs>

  <rect width="${width}" height="${height}" fill="url(#bgGrad)"/>

  <!-- Subtle tactical grid -->
  <g stroke="rgba(56,189,248,0.06)" stroke-width="1">
    <line x1="0" y1="160" x2="${width}" y2="160"/>
    <line x1="0" y1="320" x2="${width}" y2="320"/>
    <line x1="0" y1="480" x2="${width}" y2="480"/>
    <line x1="300" y1="0" x2="300" y2="${height}"/>
    <line x1="600" y1="0" x2="600" y2="${height}"/>
    <line x1="900" y1="0" x2="900" y2="${height}"/>
  </g>

  <!-- Glowing Radar Emblem -->
  <circle cx="${radarCx}" cy="${radarCy}" r="220" fill="url(#glow)"/>
  <circle cx="${radarCx}" cy="${radarCy}" r="150" fill="none" stroke="${theme.accent}" stroke-opacity="0.28" stroke-width="2"/>
  <circle cx="${radarCx}" cy="${radarCy}" r="102" fill="none" stroke="${theme.accent}" stroke-opacity="0.48" stroke-width="2"/>
  <circle cx="${radarCx}" cy="${radarCy}" r="54" fill="none" stroke="${theme.accent}" stroke-opacity="0.72" stroke-width="2.5"/>
  <circle cx="${radarCx}" cy="${radarCy}" r="14" fill="${theme.accent}"/>

  <!-- Outer Frame -->
  <rect x="24" y="24" width="${width - 48}" height="${height - 48}" rx="28" fill="none" stroke="rgba(148,163,184,0.22)" stroke-width="1.5"/>

  <!-- Top Brand & Category Badge -->
  <circle cx="70" cy="82" r="9" fill="${theme.accent}"/>
  <text x="90" y="90" fill="#F8FAFC" font-family="Roboto" font-size="24" font-weight="700">HIPHOP MAPS</text>

  <rect x="288" y="60" width="${Math.min(520, theme.label.length * 12 + 44)}" height="42" rx="21" fill="${theme.accentSoft}" stroke="${theme.accent}" stroke-width="1.5"/>
  <text x="310" y="88" fill="#F8FAFC" font-family="Roboto" font-size="18" font-weight="700">${escapeXml(theme.label)}</text>

  ${cityPill}
  ${titleSvg}
  ${subSvg}
  ${presumedInnocentBadge}

  <!-- Live Stats Pills -->
  <rect x="56" y="${statsY}" width="210" height="48" rx="12" fill="rgba(16,185,129,0.16)" stroke="rgba(16,185,129,0.48)" stroke-width="1.5"/>
  <text x="76" y="${statsY + 31}" fill="#6EE7B7" font-family="Roboto" font-size="20" font-weight="700">${escapeXml(upvoteText)}</text>

  <rect x="282" y="${statsY}" width="270" height="48" rx="12" fill="rgba(56,189,248,0.16)" stroke="rgba(56,189,248,0.48)" stroke-width="1.5"/>
  <text x="302" y="${statsY + 31}" fill="#BAE6FD" font-family="Roboto" font-size="20" font-weight="700">${escapeXml(commentText)}</text>

  <!-- Screenshot-Proof High-Contrast OCR Shortlink Pill -->
  <rect x="56" y="${height - 110}" width="${qrX - 88}" height="54" rx="14" fill="#0F172A" stroke="#38BDF8" stroke-width="2"/>
  <text x="78" y="${height - 76}" fill="#38BDF8" font-family="Roboto" font-size="22" font-weight="700">${escapeXml(model.shortUrl)}</text>

  <!-- Scannable QR Capsule -->
  ${qrBlock}
  <text x="${qrX + qrSize / 2}" y="${qrY - 12}" text-anchor="middle" fill="#CBD5E1" font-family="Roboto" font-size="15" font-weight="700">SCAN OR TAP TO JOIN LIVE</text>
  <text x="56" y="${height - 32}" fill="#94A3B8" font-family="Roboto" font-size="13" font-weight="700">DISTRIBUTED VIA 411 APPSTORE • 411APPSTORE.COM</text>
</svg>`;
}

export async function renderPinOgPng(model: PinOgCardModel): Promise<Buffer> {
  await ensureWasmInitialized();
  const svg = buildPinOgSvg(model);
  const resvg = new Resvg(svg, {
    font: {
      fontBuffers: loadFontBuffers(),
      loadSystemFonts: false,
      defaultFontFamily: 'Roboto',
    },
  });
  return Buffer.from(resvg.render().asPng());
}

export function extractPinIdFromOgPath(rawPath: string, queryPinId: unknown): string | null {
  if (typeof queryPinId === 'string' && PIN_ID_PATTERN.test(queryPinId.trim())) {
    return queryPinId.trim();
  }
  const cleaned = rawPath.split('?')[0]?.trim() ?? '';
  const match = /\/api\/og\/pin\/([a-zA-Z0-9_-]{1,120})(?:\.png)?$/i.exec(cleaned);
  if (match?.[1] !== undefined) {
    const baseId = match[1].replace(/-v\d+$/i, '');
    if (PIN_ID_PATTERN.test(baseId)) {
      return baseId;
    }
  }
  return null;
}

export interface RunRenderPinOgImageDeps {
  db: FirebaseFirestore.Firestore;
  req: OgRequestLike;
  res: OgResponseLike;
}

export async function runRenderPinOgImage(deps: RunRenderPinOgImageDeps): Promise<void> {
  const { db, req, res } = deps;
  if (req.method !== 'GET' && req.method !== 'HEAD') {
    res.status(405).send('Method Not Allowed');
    return;
  }

  const rawPath = req.path ?? req.url ?? '';
  const pinId = extractPinIdFromOgPath(rawPath, req.query['id']);
  const mode: 'og' | 'capsule' = req.query['mode'] === 'capsule' ? 'capsule' : 'og';
  const hiphopHost = getHipHopMapsPinHost();

  let model: PinOgCardModel = {
    pinId: pinId ?? 'live',
    targetType: 'pin',
    title: 'HipHop Maps — Real-Time Live Pin Thread',
    subtitle: 'Tap to vote, comment, and explore Hip-Hop roots, memorials, indie drops & live civic alerts.',
    cityLabel: 'UNITED STATES',
    upvotes: 0,
    commentCount: 0,
    isRedacted: false,
    shortUrl: pinId !== null ? `${hiphopHost}/p/${pinId}` : `${hiphopHost}/app/`,
    mode,
  };

  if (pinId !== null) {
    try {
      const snap = await db.collection('live_pins').doc(pinId).get();
      if (snap.exists) {
        const data = asRecord(snap.data()) ?? {};
        const rawType = typeof data['targetType'] === 'string' ? data['targetType'] : 'pin';
        const targetType: PinOgCardModel['targetType'] =
          rawType === 'incident' || rawType === 'track' || rawType === 'memorial' ? rawType : 'pin';
        const isRedacted = data['isRedacted'] === true;
        const cityName = typeof data['cityName'] === 'string' ? data['cityName'].trim() : '';
        const stateCode = typeof data['stateCode'] === 'string' ? data['stateCode'].trim() : '';
        const cityLabel = [cityName, stateCode].filter(Boolean).join(', ') || 'HIPHOP MAPS LIVE';

        model = {
          pinId,
          targetType,
          title:
            typeof data['title'] === 'string' && data['title'].trim().length > 0
              ? data['title'].trim()
              : 'HipHop Maps Live Pin',
          subtitle:
            typeof data['subtitle'] === 'string' && data['subtitle'].trim().length > 0
              ? data['subtitle'].trim()
              : 'Tap to join this real-time thread — zero app install required.',
          cityLabel,
          upvotes: typeof data['upvotes'] === 'number' && Number.isFinite(data['upvotes']) ? data['upvotes'] : 0,
          commentCount:
            typeof data['commentCount'] === 'number' && Number.isFinite(data['commentCount'])
              ? data['commentCount']
              : 0,
          isRedacted,
          shortUrl: `${hiphopHost}/p/${pinId}`,
          mode,
        };
      }
    } catch {
      // Fall back to clean branded card if Firestore lookup transiently fails.
    }
  }

  const png = await renderPinOgPng(model);
  res.setHeader('Content-Type', 'image/png');
  res.setHeader(
    'Cache-Control',
    model.isRedacted
      ? 'public, max-age=0, s-maxage=30, must-revalidate'
      : 'public, max-age=15, s-maxage=60',
  );
  res.setHeader('X-Content-Type-Options', 'nosniff');
  if (mode === 'capsule') {
    res.setHeader(
      'Content-Disposition',
      `inline; filename="hiphopmaps-pin-${model.pinId}.png"`,
    );
  }
  res.status(200).send(req.method === 'HEAD' ? Buffer.alloc(0) : png);
}
