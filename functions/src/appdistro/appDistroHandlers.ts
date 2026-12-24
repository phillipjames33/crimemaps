/**
 * AppDistro HTTP Handlers — Registry, Action Execution, 1200x630 Living Receipt PNG,
 * and < 50 KB Universal Preview/WebView/OS Receipt Micro-Shell.
 */
import * as fs from 'node:fs';
import * as path from 'node:path';
import { initWasm, Resvg } from '@resvg/resvg-wasm';
import * as QRCode from 'qrcode';
import { asRecord } from '../utils/json';
import {
  APPDISTRO_ORIGIN,
  APPDISTRO_PROTOCOL,
  AppDistroReceipt,
  buildDefaultAppDistroReceipt,
  buildMessengerShareLinks,
  executeAppDistroAction,
  getAppDistroApp,
  getAppDistroCatalog,
  getAppDistroReceipt,
  submitAppDistroListing,
} from './appDistroService';

export const APPDISTRO_EMBED_CSP =
  "frame-ancestors https://*.discordsays.com https://web.telegram.org https://*.telegram.org 'self'";

export interface AppDistroHttpRequestLike {
  method: string;
  path?: string;
  url?: string;
  query: Record<string, unknown>;
  body?: unknown;
  headers?: Record<string, string | string[] | undefined>;
  ip?: string;
}

export interface AppDistroJsonResponseLike {
  status(code: number): AppDistroJsonResponseLike;
  setHeader(name: string, value: string): void;
  json(payload: unknown): void;
  send(body: string): void;
}

export interface AppDistroBinaryResponseLike {
  status(code: number): AppDistroBinaryResponseLike;
  setHeader(name: string, value: string): void;
  send(body: Buffer | string): void;
}

export interface AppDistroPageResponseLike {
  status(code: number): AppDistroPageResponseLike;
  setHeader(name: string, value: string): void;
  send(body: string): void;
}

const SLUG_PATTERN = /^[a-z0-9_-]{1,64}$/i;
const ID_PATTERN = /^[a-zA-Z0-9_-]{1,120}$/;

let wasmInitPromise: Promise<void> | null = null;
let cachedFontBuffers: Uint8Array[] | null = null;

function ensureWasmInitialized(): Promise<void> {
  if (wasmInitPromise === null) {
    const wasmPath = require.resolve('@resvg/resvg-wasm/index_bg.wasm');
    const wasmBytes = fs.readFileSync(wasmPath);
    wasmInitPromise = initWasm(wasmBytes).catch((err: unknown) => {
      const msg = err instanceof Error ? err.message : String(err);
      if (!msg.includes('Already initialized')) {
        wasmInitPromise = null;
        throw err;
      }
    });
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

function setCorsJsonHeaders(
  res: AppDistroJsonResponseLike,
  methods: string,
  cacheControl: string,
): void {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', methods);
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
  res.setHeader('Cache-Control', cacheControl);
}

function parseJsonBody(raw: unknown): Record<string, unknown> | null {
  if (typeof raw === 'string') {
    try {
      return asRecord(JSON.parse(raw));
    } catch {
      return null;
    }
  }
  return asRecord(raw);
}

function escapeXml(raw: string): string {
  return raw
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

function escapeHtml(raw: string): string {
  return raw
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

function safeInlineJson(payload: unknown): string {
  return JSON.stringify(payload)
    .replace(/</g, '\\u003c')
    .replace(/>/g, '\\u003e')
    .replace(/&/g, '\\u0026')
    .replace(/\u2028/g, '\\u2028')
    .replace(/\u2029/g, '\\u2029');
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
      current = word.length > maxCharsPerLine ? `${word.slice(0, maxCharsPerLine - 1)}...` : word;
    }
  }
  if (lines.length < maxLines && current.length > 0) {
    lines.push(current);
  }
  if (lines.length === maxLines && words.join(' ').length > lines.join(' ').length + 2) {
    const last = lines[maxLines - 1] ?? '';
    lines[maxLines - 1] = last.endsWith('...')
      ? last
      : `${last.slice(0, Math.max(1, maxCharsPerLine - 3))}...`;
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

  return (
    `<rect x="${x}" y="${y}" width="${size}" height="${size}" rx="16" fill="#FFFFFF"/>` +
    `<path d="${pathD}" fill="#0B0F17"/>`
  );
}

// ───────────────────── Route Parsers ─────────────────────

export function parseAppDistroRegistryPath(
  rawPath: string,
  query: Record<string, unknown>,
): { appId: string | null } {
  const cleanPath = rawPath.split('?')[0]?.trim() ?? '';
  const match = /\/api\/appdistro\/apps\/([a-z0-9_-]{1,64})\/?$/i.exec(cleanPath);
  if (match?.[1] !== undefined && SLUG_PATTERN.test(match[1])) {
    return { appId: match[1].toLowerCase() };
  }
  const qApp = typeof query['appId'] === 'string' ? query['appId'].trim() : '';
  if (qApp.length > 0 && SLUG_PATTERN.test(qApp)) {
    return { appId: qApp.toLowerCase() };
  }
  return { appId: null };
}

export function parseAppDistroReceiptRoute(
  rawPath: string,
  query: Record<string, unknown>,
): { appId: string; receiptId: string | null } {
  const cleanPath = rawPath.split('?')[0]?.trim() ?? '';

  const ogMatch = /\/api\/og\/appdistro\/([a-z0-9_-]{1,64})\/([a-zA-Z0-9_.-]{1,130})$/i.exec(cleanPath);
  if (ogMatch?.[1] !== undefined && ogMatch?.[2] !== undefined) {
    const cleanId = ogMatch[2].replace(/\.png$/i, '').replace(/-v\d+$/i, '');
    return {
      appId: ogMatch[1].toLowerCase(),
      receiptId: ID_PATTERN.test(cleanId) ? cleanId : null,
    };
  }

  const pageMatch = /^\/d\/([a-z0-9_-]{1,64})\/([a-zA-Z0-9_-]{1,130})\/?$/i.exec(cleanPath);
  if (pageMatch?.[1] !== undefined && pageMatch?.[2] !== undefined) {
    const cleanId = pageMatch[2].replace(/-v\d+$/i, '');
    return {
      appId: pageMatch[1].toLowerCase(),
      receiptId: ID_PATTERN.test(cleanId) ? cleanId : null,
    };
  }

  const qApp =
    typeof query['appId'] === 'string' && SLUG_PATTERN.test(query['appId'].trim())
      ? query['appId'].trim().toLowerCase()
      : 'hiphop-maps';
  const qReceipt =
    typeof query['receiptId'] === 'string' && ID_PATTERN.test(query['receiptId'].trim())
      ? query['receiptId'].trim()
      : null;
  return { appId: qApp, receiptId: qReceipt };
}

// ───────────────────── 1. Registry Endpoint ─────────────────────

export interface RunAppDistroRegistryDeps {
  db: FirebaseFirestore.Firestore;
  req: AppDistroHttpRequestLike;
  res: AppDistroJsonResponseLike;
}

export async function runAppDistroRegistry(deps: RunAppDistroRegistryDeps): Promise<void> {
  const { db, req, res } = deps;
  setCorsJsonHeaders(res, 'GET, OPTIONS', 'public, max-age=30, s-maxage=60');

  if (req.method === 'OPTIONS') {
    res.status(204).send('');
    return;
  }
  if (req.method !== 'GET') {
    res.status(405).json({ ok: false, error: 'Method Not Allowed' });
    return;
  }

  const rawPath = req.path ?? req.url ?? '';
  const { appId } = parseAppDistroRegistryPath(rawPath, req.query);

  if (appId !== null) {
    const app = await getAppDistroApp(db, appId);
    if (app === null) {
      res.status(404).json({ ok: false, error: `App "${appId}" not found in AppDistro registry.` });
      return;
    }
    res.status(200).json({
      ok: true,
      platform: 'AppDistro',
      protocol: APPDISTRO_PROTOCOL,
      app,
    });
    return;
  }

  const apps = await getAppDistroCatalog(db);
  res.status(200).json({
    ok: true,
    platform: 'AppDistro',
    protocol: APPDISTRO_PROTOCOL,
    flagshipAppId: 'hiphop-maps',
    count: apps.length,
    apps,
  });
}

// ───────────────────── 2. Action Execute Endpoint ─────────────────────

export interface RunAppDistroExecuteDeps {
  db: FirebaseFirestore.Firestore;
  req: AppDistroHttpRequestLike;
  res: AppDistroJsonResponseLike;
  now?: Date;
}

export async function runAppDistroExecute(deps: RunAppDistroExecuteDeps): Promise<void> {
  const { db, req, res } = deps;
  setCorsJsonHeaders(res, 'POST, OPTIONS', 'no-store');

  if (req.method === 'OPTIONS') {
    res.status(204).send('');
    return;
  }
  if (req.method !== 'POST') {
    res.status(405).json({ ok: false, error: 'Method Not Allowed' });
    return;
  }

  const body = parseJsonBody(req.body);
  if (body === null) {
    res.status(400).json({ ok: false, error: 'Invalid JSON request body.' });
    return;
  }

  // Merge flat top-level action arguments into params if params object isn't nested.
  const nestedParams = asRecord(body['params']);
  const mergedParams: Record<string, unknown> = nestedParams ? { ...nestedParams } : {};
  const reservedKeys = new Set([
    'appId',
    'action',
    'params',
    'channel',
    'guestId',
    'capToken',
    'messengerAuth',
    'uid',
  ]);
  for (const [k, v] of Object.entries(body)) {
    if (!reservedKeys.has(k) && !(k in mergedParams)) {
      mergedParams[k] = v;
    }
  }

  const result = await executeAppDistroAction({
    db,
    appId: body['appId'],
    action: body['action'],
    params: mergedParams,
    channel: body['channel'],
    guestId: body['guestId'],
    capToken: body['capToken'],
    messengerAuth: body['messengerAuth'],
    uid: body['uid'],
    now: deps.now,
  });

  if (!result.ok) {
    res.status(result.statusCode).json({ ok: false, error: result.error });
    return;
  }

  res.status(200).json({
    ok: true,
    platform: 'AppDistro',
    receipt: result.receipt,
    identity: {
      capUid: result.identity.capUid,
      tier: result.identity.tier,
      channel: result.identity.channel,
      verified: result.identity.verified,
    },
  });
}

// ───────────────────── 2b. Developer Submission Endpoint ─────────────────────

export interface RunAppDistroSubmitAppDeps {
  db: FirebaseFirestore.Firestore;
  req: AppDistroHttpRequestLike;
  res: AppDistroJsonResponseLike;
  now?: Date;
}

function extractClientIp(req: AppDistroHttpRequestLike): string {
  const fwd = req.headers?.['x-forwarded-for'];
  if (typeof fwd === 'string' && fwd.trim().length > 0) {
    return fwd.split(',')[0]?.trim() ?? '';
  }
  if (Array.isArray(fwd) && typeof fwd[0] === 'string' && fwd[0].trim().length > 0) {
    return fwd[0].split(',')[0]?.trim() ?? '';
  }
  return typeof req.ip === 'string' ? req.ip.trim() : '';
}

export async function runAppDistroSubmitApp(deps: RunAppDistroSubmitAppDeps): Promise<void> {
  const { db, req, res } = deps;
  setCorsJsonHeaders(res, 'POST, OPTIONS', 'no-store');

  if (req.method === 'OPTIONS') {
    res.status(204).send('');
    return;
  }
  if (req.method !== 'POST') {
    res.status(405).json({ ok: false, error: 'Method Not Allowed' });
    return;
  }

  const body = parseJsonBody(req.body);
  if (body === null) {
    res.status(400).json({ ok: false, error: 'Invalid JSON request body.' });
    return;
  }

  const result = await submitAppDistroListing(
    {
      appName: body['appName'],
      slug: body['slug'],
      webUrl: body['webUrl'],
      developerEmail: body['developerEmail'],
      category: body['category'],
      tagline: body['tagline'],
      actions: body['actions'],
      clientIp: extractClientIp(req),
      now: deps.now,
    },
    db,
  );

  if (!result.ok) {
    res.status(result.statusCode).json({ ok: false, error: result.error });
    return;
  }

  res.status(201).json(result);
}

// ───────────────────── 3. Living Receipt 1200x630 PNG ─────────────────────

function buildTop20DebateOgSvg(receipt: AppDistroReceipt): string {
  const width = 1200;
  const height = 630;
  const headlineSize = receipt.title.length > 24 ? 40 : 46;
  const top5 = receipt.highlights.slice(0, 5);
  const panelY = 216;

  const rowsSvg = top5
    .map((item, idx) => {
      const cleanedName = item.replace(/^#\d+\s+/, '');
      const clipped = cleanedName.length > 44 ? `${cleanedName.slice(0, 41)}...` : cleanedName;
      const rowY = panelY + 44 + idx * 48;
      const isTopOne = idx === 0;
      const badgeFill = isTopOne ? '#F59E0B' : 'rgba(16,185,129,0.22)';
      const badgeStroke = isTopOne ? '#FDE68A' : 'rgba(16,185,129,0.65)';
      const badgeText = isTopOne ? '#0B0F17' : '#6EE7B7';
      return (
        `<rect x="76" y="${rowY}" width="46" height="36" rx="10" fill="${badgeFill}" stroke="${badgeStroke}" stroke-width="1.4"/>` +
        `<text x="99" y="${rowY + 24}" text-anchor="middle" fill="${badgeText}" font-family="Roboto" font-size="18" font-weight="700">#${idx + 1}</text>` +
        `<text x="138" y="${rowY + 25}" fill="#F8FAFC" font-family="Roboto" font-size="22" font-weight="700">${escapeXml(clipped)}</text>`
      );
    })
    .join('\n');

  const qrSize = 204;
  const qrX = width - qrSize - 56;
  const qrY = 304;
  const qrBlock = buildQrSvgPath(receipt.shareUrl, qrX, qrY, qrSize);
  const shortDisplay = `crimemaps-515702.web.app/d/hiphop-maps/${receipt.receiptId}`;

  return `<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}" viewBox="0 0 ${width} ${height}">
  <defs>
    <linearGradient id="dbBg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#05080F"/>
      <stop offset="55%" stop-color="#0D1524"/>
      <stop offset="100%" stop-color="#141C2B"/>
    </linearGradient>
    <radialGradient id="dbGlowGold" cx="85%" cy="16%" r="58%">
      <stop offset="0%" stop-color="#F59E0B" stop-opacity="0.28"/>
      <stop offset="55%" stop-color="#10B981" stop-opacity="0.12"/>
      <stop offset="100%" stop-color="#05080F" stop-opacity="0"/>
    </radialGradient>
  </defs>

  <rect width="${width}" height="${height}" fill="url(#dbBg)"/>
  <rect width="${width}" height="${height}" fill="url(#dbGlowGold)"/>

  <g stroke="rgba(245,158,11,0.06)" stroke-width="1">
    <line x1="0" y1="158" x2="${width}" y2="158"/>
    <line x1="0" y1="315" x2="${width}" y2="315"/>
    <line x1="0" y1="472" x2="${width}" y2="472"/>
    <line x1="300" y1="0" x2="300" y2="${height}"/>
    <line x1="600" y1="0" x2="600" y2="${height}"/>
    <line x1="900" y1="0" x2="900" y2="${height}"/>
  </g>

  <rect x="24" y="24" width="${width - 48}" height="${height - 48}" rx="28" fill="none" stroke="rgba(245,158,11,0.34)" stroke-width="1.6"/>

  <!-- Top Brand Pill -->
  <rect x="56" y="44" width="560" height="44" rx="22" fill="rgba(16,185,129,0.16)" stroke="#10B981" stroke-width="1.5"/>
  <circle cx="84" cy="66" r="8" fill="#F59E0B"/>
  <text x="104" y="73" fill="#F8FAFC" font-family="Roboto" font-size="18" font-weight="700">APPDISTRO × HIPHOP MAPS • TOP 20 DEBATE</text>

  <!-- City & Vote Pills -->
  <rect x="632" y="46" width="248" height="40" rx="20" fill="rgba(245,158,11,0.16)" stroke="rgba(245,158,11,0.52)" stroke-width="1.2"/>
  <text x="756" y="72" text-anchor="middle" fill="#FDE68A" font-family="Roboto" font-size="16" font-weight="700">${escapeXml(receipt.cityLabel.toUpperCase().slice(0, 22))}</text>

  <rect x="894" y="46" width="250" height="40" rx="20" fill="rgba(56,189,248,0.14)" stroke="rgba(56,189,248,0.45)" stroke-width="1.2"/>
  <text x="1019" y="72" text-anchor="middle" fill="#BAE6FD" font-family="Roboto" font-size="15" font-weight="700">TOP 5 • VOTE LIVE</text>

  <!-- Headline & Subheadline -->
  <text x="56" y="148" fill="#F8FAFC" font-family="Roboto" font-size="${headlineSize}" font-weight="700">${escapeXml(receipt.title)}</text>
  <text x="56" y="188" fill="#FBBF24" font-family="Roboto" font-size="22" font-weight="700">WHO DID WE MISS? VOTE &amp; DEBATE LIVE</text>

  <!-- Top 5 Ranked Rappers Panel -->
  <rect x="56" y="${panelY}" width="846" height="294" rx="18" fill="rgba(15,23,42,0.88)" stroke="rgba(16,185,129,0.42)" stroke-width="1.4"/>
  <text x="76" y="${panelY + 26}" fill="#6EE7B7" font-family="Roboto" font-size="14" font-weight="700">TOP 5 RANKED RAPPERS • FULL TOP 20 ON HIPHOP MAPS</text>
  ${rowsSvg}

  <!-- High-Contrast Shortlink Pill -->
  <rect x="56" y="528" width="846" height="48" rx="14" fill="#0A101C" stroke="#F59E0B" stroke-width="1.8"/>
  <text x="78" y="559" fill="#FDE68A" font-family="Roboto" font-size="19" font-weight="700">${escapeXml(shortDisplay.slice(0, 62))}</text>

  <!-- Scannable QR Capsule -->
  <text x="${qrX + qrSize / 2}" y="286" text-anchor="middle" fill="#CBD5E1" font-family="Roboto" font-size="14" font-weight="700">SCAN TO VOTE &amp; DEBATE</text>
  ${qrBlock}
  <text x="${qrX + qrSize / 2}" y="544" text-anchor="middle" fill="#94A3B8" font-family="Roboto" font-size="14" font-weight="700">Telegram • WhatsApp • SMS</text>
</svg>`;
}

function buildTop20DjDebateOgSvg(receipt: AppDistroReceipt): string {
  const width = 1200;
  const height = 630;
  const headlineSize = receipt.title.length > 24 ? 40 : 46;
  const top5 = receipt.highlights.slice(0, 5);
  const panelY = 216;

  const rowsSvg = top5
    .map((item, idx) => {
      const cleanedName = item.replace(/^#\d+\s+/, '');
      const clipped = cleanedName.length > 44 ? `${cleanedName.slice(0, 41)}...` : cleanedName;
      const rowY = panelY + 44 + idx * 48;
      const isTopOne = idx === 0;
      const badgeFill = isTopOne ? '#F59E0B' : 'rgba(6,182,212,0.22)';
      const badgeStroke = isTopOne ? '#FDE68A' : 'rgba(139,92,246,0.75)';
      const badgeText = isTopOne ? '#0B0F17' : '#67E8F9';
      return (
        `<rect x="76" y="${rowY}" width="46" height="36" rx="10" fill="${badgeFill}" stroke="${badgeStroke}" stroke-width="1.4"/>` +
        `<text x="99" y="${rowY + 24}" text-anchor="middle" fill="${badgeText}" font-family="Roboto" font-size="18" font-weight="700">#${idx + 1}</text>` +
        `<text x="138" y="${rowY + 25}" fill="#F8FAFC" font-family="Roboto" font-size="22" font-weight="700">${escapeXml(clipped)}</text>`
      );
    })
    .join('\n');

  const qrSize = 204;
  const qrX = width - qrSize - 56;
  const qrY = 304;
  const qrBlock = buildQrSvgPath(receipt.shareUrl, qrX, qrY, qrSize);
  const shortDisplay = `crimemaps-515702.web.app/d/hiphop-maps/${receipt.receiptId}`;

  return `<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}" viewBox="0 0 ${width} ${height}">
  <defs>
    <linearGradient id="djBg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#070514"/>
      <stop offset="55%" stop-color="#130D2E"/>
      <stop offset="100%" stop-color="#1A1238"/>
    </linearGradient>
    <radialGradient id="djGlowViolet" cx="84%" cy="18%" r="60%">
      <stop offset="0%" stop-color="#8B5CF6" stop-opacity="0.34"/>
      <stop offset="52%" stop-color="#06B6D4" stop-opacity="0.16"/>
      <stop offset="100%" stop-color="#070514" stop-opacity="0"/>
    </radialGradient>
  </defs>

  <rect width="${width}" height="${height}" fill="url(#djBg)"/>
  <rect width="${width}" height="${height}" fill="url(#djGlowViolet)"/>

  <g stroke="rgba(139,92,246,0.09)" stroke-width="1">
    <line x1="0" y1="158" x2="${width}" y2="158"/>
    <line x1="0" y1="315" x2="${width}" y2="315"/>
    <line x1="0" y1="472" x2="${width}" y2="472"/>
    <line x1="300" y1="0" x2="300" y2="${height}"/>
    <line x1="600" y1="0" x2="600" y2="${height}"/>
    <line x1="900" y1="0" x2="900" y2="${height}"/>
  </g>

  <rect x="24" y="24" width="${width - 48}" height="${height - 48}" rx="28" fill="none" stroke="rgba(139,92,246,0.48)" stroke-width="1.6"/>

  <!-- Top Brand Pill -->
  <rect x="56" y="44" width="590" height="44" rx="22" fill="rgba(139,92,246,0.22)" stroke="#8B5CF6" stroke-width="1.5"/>
  <circle cx="84" cy="66" r="8" fill="#06B6D4"/>
  <text x="104" y="73" fill="#F8FAFC" font-family="Roboto" font-size="18" font-weight="700">APPDISTRO × HIPHOP MAPS • TOP 20 DJS DEBATE</text>

  <!-- City & Vote Pills -->
  <rect x="660" y="46" width="236" height="40" rx="20" fill="rgba(245,158,11,0.16)" stroke="rgba(245,158,11,0.55)" stroke-width="1.2"/>
  <text x="778" y="72" text-anchor="middle" fill="#FDE68A" font-family="Roboto" font-size="16" font-weight="700">${escapeXml(receipt.cityLabel.toUpperCase().slice(0, 20))}</text>

  <rect x="910" y="46" width="234" height="40" rx="20" fill="rgba(6,182,212,0.16)" stroke="rgba(6,182,212,0.52)" stroke-width="1.2"/>
  <text x="1027" y="72" text-anchor="middle" fill="#A5F3FC" font-family="Roboto" font-size="15" font-weight="700">TOP 5 DJS • VOTE LIVE</text>

  <!-- Headline & Subheadline -->
  <text x="56" y="148" fill="#F8FAFC" font-family="Roboto" font-size="${headlineSize}" font-weight="700">${escapeXml(receipt.title)}</text>
  <text x="56" y="188" fill="#22D3EE" font-family="Roboto" font-size="22" font-weight="700">WHO RUNS THE TURNTABLES? VOTE &amp; DEBATE LIVE</text>

  <!-- Top 5 Ranked DJs Panel -->
  <rect x="56" y="${panelY}" width="846" height="294" rx="18" fill="rgba(13,10,30,0.88)" stroke="rgba(139,92,246,0.5)" stroke-width="1.4"/>
  <text x="76" y="${panelY + 26}" fill="#C4B5FD" font-family="Roboto" font-size="14" font-weight="700">TOP 5 RANKED DJS • FULL TOP 20 ON HIPHOP MAPS</text>
  ${rowsSvg}

  <!-- High-Contrast Shortlink Pill -->
  <rect x="56" y="528" width="846" height="48" rx="14" fill="#0B0719" stroke="#F59E0B" stroke-width="1.8"/>
  <text x="78" y="559" fill="#FDE68A" font-family="Roboto" font-size="18" font-weight="700">${escapeXml(shortDisplay.slice(0, 64))}</text>

  <!-- Scannable QR Capsule -->
  <text x="${qrX + qrSize / 2}" y="286" text-anchor="middle" fill="#DDD6FE" font-family="Roboto" font-size="14" font-weight="700">SCAN TO VOTE &amp; DEBATE</text>
  ${qrBlock}
  <text x="${qrX + qrSize / 2}" y="544" text-anchor="middle" fill="#94A3B8" font-family="Roboto" font-size="14" font-weight="700">Telegram • WhatsApp • SMS</text>
</svg>`;
}

export function buildAppDistroReceiptOgSvg(receipt: AppDistroReceipt): string {
  const isDjDebate =
    receipt.receiptId.toLowerCase().startsWith('debate-djs-') ||
    receipt.action === 'top20_djs_debate';
  if (isDjDebate) {
    return buildTop20DjDebateOgSvg(receipt);
  }
  if (
    receipt.receiptId.toLowerCase().startsWith('debate-') ||
    receipt.action === 'top20_debate'
  ) {
    return buildTop20DebateOgSvg(receipt);
  }

  const width = 1200;
  const height = 630;
  const accent = receipt.isRedacted
    ? '#10B981'
    : receipt.action === 'family_tree' || receipt.action === 'sonic_dna'
      ? '#F59E0B'
      : '#38BDF8';
  const accentSoft = receipt.isRedacted
    ? 'rgba(16,185,129,0.16)'
    : accent === '#F59E0B'
      ? 'rgba(245,158,11,0.16)'
      : 'rgba(56,189,248,0.16)';

  const brandHeader =
    receipt.appId === 'hiphop-maps'
      ? 'APPDISTRO × HIPHOP MAPS'
      : `APPDISTRO × ${receipt.appName.toUpperCase()}`;

  const titleLines = wrapLines(receipt.title, 28, 2);
  const subLines = wrapLines(receipt.subtitle, 54, 2);

  const titleSvg = titleLines
    .map(
      (line, idx) =>
        `<text x="56" y="${178 + idx * 54}" fill="#F8FAFC" font-family="Roboto" font-size="44" font-weight="700">${escapeXml(line)}</text>`,
    )
    .join('\n');

  const subStartY = 178 + titleLines.length * 54 + 6;
  const subSvg = subLines
    .map(
      (line, idx) =>
        `<text x="56" y="${subStartY + idx * 28}" fill="#94A3B8" font-family="Roboto" font-size="20" font-weight="400">${escapeXml(line)}</text>`,
    )
    .join('\n');

  const visibleHighlights = receipt.highlights.slice(0, 4);
  const extraCount = Math.max(0, receipt.highlights.length - visibleHighlights.length);
  const panelY = 336;
  const highlightLinesSvg = visibleHighlights
    .map((item, idx) => {
      const clipped = item.length > 74 ? `${item.slice(0, 71)}...` : item;
      return `<text x="76" y="${panelY + 48 + idx * 29}" fill="#E2E8F0" font-family="Roboto" font-size="18" font-weight="700">• ${escapeXml(clipped)}</text>`;
    })
    .join('\n');
  const moreTag =
    extraCount > 0
      ? `<text x="894" y="${panelY + 24}" text-anchor="end" fill="#FDE68A" font-family="Roboto" font-size="14" font-weight="700">+${extraCount} MORE IN RECEIPT</text>`
      : '';

  const qrSize = 176;
  const qrX = width - qrSize - 56;
  const qrY = height - qrSize - 56;
  const qrBlock = buildQrSvgPath(receipt.shareUrl, qrX, qrY, qrSize);
  const shortDisplay = `crimemaps-515702.web.app/d/${receipt.appId}/${receipt.receiptId}`;

  return `<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}" viewBox="0 0 ${width} ${height}">
  <defs>
    <linearGradient id="adBg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#060911"/>
      <stop offset="55%" stop-color="#0E1626"/>
      <stop offset="100%" stop-color="#171E2E"/>
    </linearGradient>
    <radialGradient id="adGlow" cx="84%" cy="18%" r="55%">
      <stop offset="0%" stop-color="${accent}" stop-opacity="0.28"/>
      <stop offset="65%" stop-color="#F59E0B" stop-opacity="0.08"/>
      <stop offset="100%" stop-color="#060911" stop-opacity="0"/>
    </radialGradient>
  </defs>

  <rect width="${width}" height="${height}" fill="url(#adBg)"/>
  <rect width="${width}" height="${height}" fill="url(#adGlow)"/>

  <g stroke="rgba(56,189,248,0.06)" stroke-width="1">
    <line x1="0" y1="158" x2="${width}" y2="158"/>
    <line x1="0" y1="315" x2="${width}" y2="315"/>
    <line x1="0" y1="472" x2="${width}" y2="472"/>
    <line x1="300" y1="0" x2="300" y2="${height}"/>
    <line x1="600" y1="0" x2="600" y2="${height}"/>
    <line x1="900" y1="0" x2="900" y2="${height}"/>
  </g>

  <rect x="24" y="24" width="${width - 48}" height="${height - 48}" rx="28" fill="none" stroke="rgba(148,163,184,0.28)" stroke-width="1.6"/>

  <!-- Top Brand Pill -->
  <rect x="56" y="54" width="446" height="44" rx="22" fill="${accentSoft}" stroke="${accent}" stroke-width="1.5"/>
  <circle cx="84" cy="76" r="8" fill="${accent}"/>
  <text x="104" y="84" fill="#F8FAFC" font-family="Roboto" font-size="20" font-weight="700">${escapeXml(brandHeader.slice(0, 32))}</text>

  <!-- City & Action Pills -->
  <rect x="518" y="56" width="248" height="40" rx="20" fill="rgba(245,158,11,0.14)" stroke="rgba(245,158,11,0.45)" stroke-width="1.2"/>
  <text x="642" y="82" text-anchor="middle" fill="#FDE68A" font-family="Roboto" font-size="16" font-weight="700">${escapeXml(receipt.cityLabel.toUpperCase().slice(0, 22))}</text>

  <rect x="780" y="56" width="210" height="40" rx="20" fill="rgba(16,185,129,0.14)" stroke="rgba(16,185,129,0.45)" stroke-width="1.2"/>
  <text x="885" y="82" text-anchor="middle" fill="#6EE7B7" font-family="Roboto" font-size="15" font-weight="700">${escapeXml(`${receipt.action.toUpperCase()} • v${receipt.stateRev}`.slice(0, 22))}</text>

  ${titleSvg}
  ${subSvg}

  <!-- Receipt Highlights Panel -->
  <rect x="56" y="${panelY}" width="854" height="162" rx="16" fill="rgba(15,23,42,0.86)" stroke="rgba(56,189,248,0.34)" stroke-width="1.4"/>
  <text x="76" y="${panelY + 24}" fill="#38BDF8" font-family="Roboto" font-size="14" font-weight="700">LIVING RECEIPT HIGHLIGHTS</text>
  ${moreTag}
  ${highlightLinesSvg}

  <!-- High-Contrast OCR Shortlink Pill -->
  <rect x="56" y="514" width="${qrX - 88}" height="60" rx="14" fill="#0B111E" stroke="${accent}" stroke-width="2"/>
  <text x="78" y="551" fill="${accent}" font-family="Roboto" font-size="20" font-weight="700">${escapeXml(shortDisplay.slice(0, 56))}</text>

  <!-- Scannable QR Capsule -->
  ${qrBlock}
  <text x="${qrX + qrSize / 2}" y="${qrY - 12}" text-anchor="middle" fill="#CBD5E1" font-family="Roboto" font-size="14" font-weight="700">SCAN RECEIPT</text>
</svg>`;
}

export async function renderAppDistroReceiptPng(receipt: AppDistroReceipt): Promise<Buffer> {
  await ensureWasmInitialized();
  const svg = buildAppDistroReceiptOgSvg(receipt);
  const resvg = new Resvg(svg, {
    font: {
      fontBuffers: loadFontBuffers(),
      loadSystemFonts: false,
      defaultFontFamily: 'Roboto',
    },
  });
  const rendered = resvg.render();
  const png = Buffer.from(rendered.asPng());
  rendered.free();
  resvg.free();
  return png;
}

export interface RunRenderAppDistroOgDeps {
  db: FirebaseFirestore.Firestore;
  req: AppDistroHttpRequestLike;
  res: AppDistroBinaryResponseLike;
}

export async function runRenderAppDistroOg(deps: RunRenderAppDistroOgDeps): Promise<void> {
  const { db, req, res } = deps;
  if (req.method !== 'GET' && req.method !== 'HEAD') {
    res.status(405).send('Method Not Allowed');
    return;
  }

  const rawPath = req.path ?? req.url ?? '';
  const { appId, receiptId } = parseAppDistroReceiptRoute(rawPath, req.query);

  let receipt: AppDistroReceipt | null = null;
  if (receiptId !== null) {
    receipt = await getAppDistroReceipt(db, appId, receiptId);
  }
  if (receipt === null) {
    const app = await getAppDistroApp(db, appId);
    receipt = buildDefaultAppDistroReceipt(app, appId, receiptId ?? 'featured');
  }

  const png = await renderAppDistroReceiptPng(receipt);
  res.setHeader('Content-Type', 'image/png');
  res.setHeader(
    'Cache-Control',
    receipt.isRedacted
      ? 'public, max-age=0, s-maxage=30, must-revalidate'
      : 'public, max-age=15, s-maxage=60',
  );
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader(
    'Content-Disposition',
    `inline; filename="appdistro-${receipt.appId}-${receipt.receiptId}.png"`,
  );
  res.status(200).send(req.method === 'HEAD' ? Buffer.alloc(0) : png);
}

// ───────────────────── 4. < 50 KB Receipt Micro-Shell ─────────────────────

export function buildAppDistroReceiptHtml(receipt: AppDistroReceipt): string {
  const isDjDebate =
    receipt.receiptId.toLowerCase().startsWith('debate-djs-') ||
    receipt.action === 'top20_djs_debate';
  const isDebate =
    isDjDebate ||
    receipt.receiptId.toLowerCase().startsWith('debate-') ||
    receipt.action === 'top20_debate';
  const shortCityName = (receipt.cityLabel.split(',')[0] ?? receipt.cityLabel).trim() || 'Your City';
  const ogTitle = isDjDebate
    ? `${receipt.title} — Top 20 DJs Debate | AppDistro × ${receipt.appName}`
    : isDebate
      ? `${receipt.title} — Top 20 Debate | AppDistro × ${receipt.appName}`
      : `${receipt.title} | AppDistro × ${receipt.appName}`;
  const ogDescription = isDjDebate
    ? `${receipt.cityLabel} • WHO RUNS THE TURNTABLES? VOTE & DEBATE LIVE`
    : isDebate
      ? `${receipt.cityLabel} • WHO DID WE MISS? VOTE & DEBATE LIVE`
      : `${receipt.cityLabel} • ${receipt.subtitle}`;
  const ogImageVersioned = isDebate
    ? receipt.ogImageUrl
    : `${receipt.ogImageUrl}?v=${receipt.stateRev}`;
  const shareMessage = isDjDebate
    ? `${receipt.cityLabel} Top 20 DJs on HipHop Maps — Who runs the turntables? Vote & debate live:`
    : isDebate
      ? `${receipt.cityLabel} Top 20 Rappers on HipHop Maps — Who did we miss? Vote & debate live:`
      : `${receipt.title} (${receipt.cityLabel}) via AppDistro × ${receipt.appName}:`;
  const shareLinks = buildMessengerShareLinks({
    url: receipt.shareUrl,
    text: shareMessage,
  });
  const waHref = shareLinks.whatsappUrl;
  const tgHref = shareLinks.telegramShareUrl;
  const smsHref = shareLinks.smsUrl;

  const visibleHighlights = isDebate ? receipt.highlights.slice(0, 5) : receipt.highlights;
  const highlightsHtml = visibleHighlights
    .map(
      (item, idx) =>
        `<li class="item"><span class="idx">${idx + 1}</span><span>${escapeHtml(item)}</span></li>`,
    )
    .join('');

  const debateMoreBanner = isDjDebate
    ? `<div class="debate-note dj">Showing #1–#5 DJs preview for ${escapeHtml(receipt.cityLabel)}. Explore #6–#20 DJs, glowing DJ pins &amp; Culture Spots on the live map.</div>`
    : isDebate
      ? `<div class="debate-note">Showing #1–#5 preview for ${escapeHtml(receipt.cityLabel)}. Explore #6–#20, artist portraits, 30s previews &amp; Culture Spots on the live map.</div>`
      : '';
  const primaryCtaLabel = isDjDebate
    ? 'Open Top 20 DJs on HipHop Maps →'
    : isDebate
      ? 'Open Full Top 20 on HipHop Maps &rarr;'
      : `Open in ${escapeHtml(receipt.appName)} &rarr;`;
  const djClaimCta = isDjDebate
    ? `<a class="btn dj-claim" href="/creators">DJ in ${escapeHtml(shortCityName)}? Claim Your Glowing Pin →</a>`
    : '';

  const complianceBanner = receipt.presumedInnocentNotice
    ? `<div class="callout">${escapeHtml(receipt.presumedInnocentNotice)} <a href="/removal.html">Request 100% Free Removal &rarr;</a></div>`
    : '';

  return `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover">
  <title>${escapeHtml(ogTitle)}</title>
  <meta name="description" content="${escapeHtml(ogDescription)}">
  <meta property="og:type" content="website">
  <meta property="og:title" content="${escapeHtml(ogTitle)}">
  <meta property="og:description" content="${escapeHtml(ogDescription)}">
  <meta property="og:image" content="${escapeHtml(ogImageVersioned)}">
  <meta property="og:image:width" content="1200">
  <meta property="og:image:height" content="630">
  <meta property="og:url" content="${escapeHtml(receipt.shareUrl)}">
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:title" content="${escapeHtml(ogTitle)}">
  <meta name="twitter:description" content="${escapeHtml(ogDescription)}">
  <meta name="twitter:image" content="${escapeHtml(ogImageVersioned)}">
  <link rel="manifest" href="/.well-known/chatapp.json">
  <style>
    :root{color-scheme:dark}
    *{box-sizing:border-box}
    body{margin:0;background:#070b12;color:#e6edf7;font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif;line-height:1.5}
    main{max-width:760px;margin:0 auto;padding:18px 16px 44px}
    .topbar{display:flex;flex-wrap:wrap;justify-content:space-between;align-items:center;gap:10px;margin-bottom:14px}
    .brand{font-weight:800;font-size:.92rem;letter-spacing:.04em;color:#38bdf8;text-decoration:none}
    .pill-row{display:flex;flex-wrap:wrap;gap:8px;margin-bottom:10px}
    .pill{display:inline-flex;align-items:center;padding:4px 10px;border-radius:999px;font-size:.74rem;font-weight:700;background:rgba(56,189,248,.14);border:1px solid rgba(56,189,248,.38);color:#bae6fd}
    .pill.gold{background:rgba(245,158,11,.15);border-color:rgba(245,158,11,.42);color:#fde68a}
    .pill.green{background:rgba(16,185,129,.15);border-color:rgba(16,185,129,.42);color:#6ee7b7}
    .card{background:linear-gradient(160deg,#101726 0%,#152033 100%);border:1px solid #263651;border-radius:18px;padding:20px;margin-bottom:14px}
    h1{margin:6px 0 6px;font-size:1.48rem;line-height:1.25;color:#f8fafc}
    .sub{margin:0 0 12px;color:#fbbf24;font-size:.94rem;font-weight:600}
    .list{list-style:none;padding:0;margin:14px 0 0;display:flex;flex-direction:column;gap:8px}
    .item{display:flex;align-items:flex-start;gap:10px;padding:10px 12px;border-radius:12px;background:#0b111d;border:1px solid #22314a;font-size:.92rem;color:#e2e8f0}
    .idx{min-width:24px;height:24px;border-radius:50%;display:inline-flex;align-items:center;justify-content:center;font-size:.76rem;font-weight:800;background:rgba(245,158,11,.18);border:1px solid rgba(245,158,11,.5);color:#fde68a}
    .debate-note{margin-top:10px;padding:10px 12px;border-radius:10px;background:rgba(16,185,129,.1);border:1px solid rgba(16,185,129,.35);font-size:.84rem;color:#a7f3d0}
    .debate-note.dj{background:rgba(139,92,246,.14);border-color:rgba(139,92,246,.45);color:#ddd6fe}
    .btn-row{display:flex;flex-wrap:wrap;gap:8px;margin-top:14px}
    .btn{display:inline-flex;align-items:center;justify-content:center;padding:10px 14px;border-radius:10px;font-weight:700;font-size:.86rem;text-decoration:none;border:1px solid #2b3d5a;background:rgba(255,255,255,.05);color:#f8fafc;cursor:pointer}
    .btn.primary{background:linear-gradient(135deg,#f59e0b,#fbbf24);color:#120c02;border-color:transparent}
    .btn.dj-claim{background:linear-gradient(135deg,rgba(139,92,246,.28),rgba(6,182,212,.2));border-color:rgba(139,92,246,.68);color:#ede9fe}
    .btn.wa{background:rgba(34,197,94,.16);border-color:rgba(34,197,94,.45);color:#86efac}
    .btn.tg{background:rgba(56,189,248,.14);border-color:rgba(56,189,248,.45);color:#bae6fd}
    .callout{margin-top:12px;padding:12px 14px;border-radius:10px;background:rgba(245,158,11,.1);border-left:4px solid #f59e0b;font-size:.86rem;color:#fde68a}
    .callout a{color:#ffffff;font-weight:700}
    .meta-foot{font-size:.78rem;color:#94a3b8;margin-top:10px}
    .toast{min-height:1.2em;font-size:.82rem;color:#6ee7b7;margin-top:8px}
    body.embedded .topbar{display:none}
  </style>
  <script>window.__APPDISTRO_RECEIPT__=${safeInlineJson(receipt)};</script>
</head>
<body>
  <main>
    <div class="topbar">
      <a class="brand" href="/appdistro">APPDISTRO &times; ${escapeHtml(receipt.appName.toUpperCase())}</a>
      <a class="btn" href="/appdistro">About AppDistro</a>
    </div>
    <section class="card">
      <div class="pill-row">
        <span class="pill gold">Distributed via AppDistro</span>
        <span class="pill">${escapeHtml(receipt.cityLabel)}</span>
        <span class="pill green">${escapeHtml(receipt.action)} &bull; rev v${receipt.stateRev}</span>
      </div>
      <h1>${escapeHtml(receipt.title)}</h1>
      <p class="sub">${escapeHtml(receipt.subtitle)}</p>
      ${complianceBanner}
      <ol class="list">${highlightsHtml}</ol>
      ${debateMoreBanner}
      <div class="btn-row">
        <a class="btn primary" href="${escapeHtml(receipt.ctaUrl)}">${primaryCtaLabel}</a>
        ${djClaimCta}
        <button id="copyReceiptBtn" type="button" class="btn">Copy Link</button>
        <a class="btn tg" href="${escapeHtml(tgHref)}" target="_blank" rel="noopener">Telegram</a>
        <a class="btn wa" href="${escapeHtml(waHref)}" target="_blank" rel="noopener">WhatsApp</a>
        <a class="btn" href="${escapeHtml(smsHref)}">iMessage / SMS</a>
        <a class="btn" href="${escapeHtml(ogImageVersioned)}" target="_blank" rel="noopener">Receipt PNG</a>
      </div>
      <div id="copyStatus" class="toast" role="status" aria-live="polite"></div>
      <div class="meta-foot">Receipt ID: ${escapeHtml(receipt.receiptId)} &middot; Rail: ${escapeHtml(receipt.billingRail)} &middot; Identity: ${escapeHtml(receipt.identityTier)}</div>
    </section>
  </main>
  <script>
    (function(){
      if(window.Telegram&&window.Telegram.WebApp){try{window.Telegram.WebApp.ready();window.Telegram.WebApp.expand();document.body.classList.add('embedded');}catch(e){}}
      var btn=document.getElementById('copyReceiptBtn');
      var st=document.getElementById('copyStatus');
      var r=window.__APPDISTRO_RECEIPT__||{};
      if(btn){btn.addEventListener('click',function(){
        var url=r.shareUrl||window.location.href;
        if(navigator.clipboard&&navigator.clipboard.writeText){
          navigator.clipboard.writeText(url).then(function(){if(st)st.textContent='Receipt link copied — drop into Telegram, WhatsApp, or iMessage!';}).catch(function(){});
          return;
        }
        if(navigator.share){navigator.share({title:document.title,url:url}).catch(function(){});}
      });}
    })();
  </script>
</body>
</html>`;
}

export interface RunRenderAppDistroReceiptDeps {
  db: FirebaseFirestore.Firestore;
  req: AppDistroHttpRequestLike;
  res: AppDistroPageResponseLike;
}

export async function runRenderAppDistroReceipt(
  deps: RunRenderAppDistroReceiptDeps,
): Promise<void> {
  const { db, req, res } = deps;
  if (req.method !== 'GET' && req.method !== 'HEAD') {
    res.status(405).send('Method Not Allowed');
    return;
  }

  const rawPath = req.path ?? req.url ?? '';
  const { appId, receiptId } = parseAppDistroReceiptRoute(rawPath, req.query);

  let receipt: AppDistroReceipt | null = null;
  if (receiptId !== null) {
    receipt = await getAppDistroReceipt(db, appId, receiptId);
  }
  if (receipt === null) {
    const app = await getAppDistroApp(db, appId);
    receipt = buildDefaultAppDistroReceipt(app, appId, receiptId ?? 'featured');
  }

  const html = buildAppDistroReceiptHtml(receipt);
  res.setHeader('Content-Type', 'text/html; charset=utf-8');
  res.setHeader(
    'Cache-Control',
    receipt.isRedacted
      ? 'public, max-age=0, s-maxage=30, must-revalidate'
      : 'public, max-age=15, s-maxage=60',
  );
  res.setHeader('Content-Security-Policy', APPDISTRO_EMBED_CSP);
  res.status(200).send(req.method === 'HEAD' ? '' : html);
}

export { APPDISTRO_ORIGIN };
