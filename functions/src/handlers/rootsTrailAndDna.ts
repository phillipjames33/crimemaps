/**
 * HipHop Family Tree — AppDistro CAP (Cross-Messenger App Distribution) Backend Handlers.
 *
 * Exports:
 *  - `runRenderRootsCardImage` / `renderRootsCardImage`:
 *      Dynamic PNG renderer via `@resvg/resvg-wasm` + Apache Roboto + `qrcode`:
 *      - `/api/og/roots/dna/:id.png` (1080x1080 Sonic DNA Passport museum poster)
 *      - `/api/og/roots/trail/:id.png` (1200x630 Musical Trail OG card)
 *  - `runRenderRootsTrailPage` / `renderRootsTrailPage`:
 *      SSR `< 50 KB` CAP Micro-Shell for `/trail/:id` and `/r/dna/:id` with dynamic
 *      OG tags, Discord/Telegram `frame-ancestors` CSP, 30s Apple iTunes preview
 *      playback links with mandatory Apple Music attribution, Spotify/Apple Music
 *      playlist export launchers, and 1-tap WhatsApp / Telegram / iMessage shares.
 *  - `runCreateRootsTrail` / `createRootsTrail`:
 *      Zero-login / signed-in CORS POST endpoint storing validated, zero-PII
 *      `roots_trails/{id}` or `roots_dna/{id}` documents (max 30 stops).
 */
import * as crypto from 'node:crypto';
import * as fs from 'node:fs';
import * as path from 'node:path';
import { initWasm, Resvg } from '@resvg/resvg-wasm';
import * as QRCode from 'qrcode';
import { asArray, asRecord } from '../utils/json';

export type RootsCardKind = 'dna' | 'trail';

export interface RootsDnaSlice {
  label: string;
  percent: number;
  originRegion?: string;
}

export interface RootsTrailStop {
  mbid: string;
  name: string;
  year: number | null;
  edgeTypeFromPrev: string | null;
  trackId: string | null;
  trackTitle: string | null;
  previewUrl: string | null;
  storeUrl: string | null;
  artworkUrl: string | null;
  provider: 'itunes' | 'deezer' | 'indie_track';
  isrc: string | null;
  note: string | null;
  thumbUrl: string | null;
}

export interface RootsDnaCardModel {
  id: string;
  title: string;
  slices: RootsDnaSlice[];
  earliestRootName: string;
  earliestRootYear: number | null;
  primaryRegion: string;
  artistCount: number;
  summaryLine: string;
  shortUrl: string;
}

export interface RootsTrailCardModel {
  id: string;
  title: string;
  subtitle: string;
  eraSpan: string;
  artistChain: string[];
  trackCount: number;
  stopCount: number;
  shortUrl: string;
}

export interface RootsRequestLike {
  method: string;
  path?: string;
  url?: string;
  query: Record<string, unknown>;
}

export interface RootsBinaryResponseLike {
  status(code: number): RootsBinaryResponseLike;
  setHeader(name: string, value: string): void;
  send(body: Buffer | string): void;
}

export interface RootsPageResponseLike {
  status(code: number): RootsPageResponseLike;
  setHeader(name: string, value: string): void;
  send(body: string): void;
}

export interface RootsJsonRequestLike {
  method: string;
  body: unknown;
  headers: Record<string, string | string[] | undefined>;
}

export interface RootsJsonResponseLike {
  status(code: number): RootsJsonResponseLike;
  setHeader(name: string, value: string): void;
  json(payload: unknown): void;
  send(body: string): void;
}

function resolveCanonicalOrigin(raw: string | undefined, fallback: string): string {
  const trimmed = typeof raw === 'string' ? raw.trim().replace(/\/+$/, '') : '';
  return trimmed.startsWith('https://') || trimmed.startsWith('http://') ? trimmed : fallback;
}

export function getRootsHipHopOrigin(): string {
  return resolveCanonicalOrigin(process.env.HIPHOP_MAPS_ORIGIN, 'https://hiphopmaps.com');
}

export function getRootsAppStoreOrigin(): string {
  return resolveCanonicalOrigin(process.env.APPSTORE_411_ORIGIN, 'https://411appstore.com');
}

function getRootsHipHopHost(): string {
  try {
    return new URL(getRootsHipHopOrigin()).host;
  } catch {
    return 'hiphopmaps.com';
  }
}

function getRootsAppStoreHost(): string {
  try {
    return new URL(getRootsAppStoreOrigin()).host;
  } catch {
    return '411appstore.com';
  }
}

export const ROOTS_CAP_ORIGIN = getRootsHipHopOrigin();
export const ROOTS_CAP_CSP =
  "frame-ancestors https://*.discordsays.com https://web.telegram.org https://*.telegram.org https://hiphopmaps.com https://411appstore.com https://appstore-411.web.app https://crimemaps-515702.web.app 'self'";
export const MAX_TRAIL_STOPS = 30;
export const MAX_DNA_SLICES = 12;

const ROOTS_ALLOWED_CORS_ORIGINS: ReadonlySet<string> = new Set([
  'https://hiphopmaps.com',
  'https://www.hiphopmaps.com',
  'https://411appstore.com',
  'https://www.411appstore.com',
  'https://appstore-411.web.app',
  'https://crimemaps-515702.web.app',
]);

const ID_PATTERN = /^[a-zA-Z0-9_-]{1,120}$/;
const MBID_OR_ID_PATTERN = /^[a-zA-Z0-9_-]{1,100}$/;
const CURRENT_OR_FUTURE_MAX_YEAR = 2100;
const MIN_MUSIC_YEAR = 1850;

const ALLOWED_EDGE_TYPES = new Set([
  'INFLUENCED_BY',
  'STUDENT_OF',
  'SAMPLED',
  'COVERED',
  'SIMILAR_TO',
  'MEMBER_OF',
  'COLLABORATED_WITH',
  'PRODUCED_FOR',
]);

const FORBIDDEN_PII_KEYS = new Set([
  'email',
  'creatoremail',
  'authoremail',
  'useremail',
  'phone',
  'phonenumber',
  'creatorphone',
  'authorphone',
  'ssn',
  'ip',
  'ipaddress',
  'streetaddress',
  'homeaddress',
]);

const SLICE_COLORS = ['#F59E0B', '#38BDF8', '#10B981', '#A855F7', '#F472B6', '#FB7185'];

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

function escapeXml(raw: string): string {
  return raw
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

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

function scrubFreeTextPii(raw: string): string {
  return raw
    .replace(/\b\d{3}[-.\s]?\d{2}[-.\s]?\d{4}\b/g, '[redacted]')
    .replace(/\b(?:\+?1[-.\s]?)?\(?\d{3}\)?[-.\s]?\d{3}[-.\s]?\d{4}\b/g, '[redacted-phone]')
    .replace(/[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}/g, '[redacted-email]')
    .replace(/\s+/g, ' ')
    .trim();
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

function stripVersionSuffix(rawId: string): string | null {
  const trimmed = rawId.trim().replace(/\.png$/i, '').replace(/-v\d+$/i, '');
  return ID_PATTERN.test(trimmed) ? trimmed : null;
}

export function parseRootsOgRoute(
  rawPath: string,
  query: Record<string, unknown>,
): { kind: RootsCardKind; id: string | null } {
  const cleanPath = rawPath.split('?')[0]?.trim() ?? '';
  const dnaMatch = /\/api\/og\/roots\/dna\/([a-zA-Z0-9_.-]{1,130})$/i.exec(cleanPath);
  if (dnaMatch?.[1] !== undefined) {
    return { kind: 'dna', id: stripVersionSuffix(dnaMatch[1]) };
  }
  const trailMatch = /\/api\/og\/roots\/trail\/([a-zA-Z0-9_.-]{1,130})$/i.exec(cleanPath);
  if (trailMatch?.[1] !== undefined) {
    return { kind: 'trail', id: stripVersionSuffix(trailMatch[1]) };
  }

  const rawKind =
    typeof query['kind'] === 'string'
      ? query['kind'].trim().toLowerCase()
      : typeof query['type'] === 'string'
        ? query['type'].trim().toLowerCase()
        : typeof query['mode'] === 'string'
          ? query['mode'].trim().toLowerCase()
          : '';
  const kind: RootsCardKind = rawKind === 'dna' ? 'dna' : 'trail';

  if (typeof query['id'] === 'string') {
    return { kind, id: stripVersionSuffix(query['id']) };
  }
  const genericMatch = /\/api\/og\/roots\/([a-zA-Z0-9_.-]{1,130})$/i.exec(cleanPath);
  if (genericMatch?.[1] !== undefined) {
    return { kind, id: stripVersionSuffix(genericMatch[1]) };
  }
  return { kind, id: null };
}

export function parseRootsPageRoute(
  rawPath: string,
  query: Record<string, unknown>,
): { kind: RootsCardKind; id: string | null } {
  const cleanPath = rawPath.split('?')[0]?.trim() ?? '';
  const dnaMatch = /^\/r\/dna\/([a-zA-Z0-9_-]{1,120})\/?$/i.exec(cleanPath);
  if (dnaMatch?.[1] !== undefined) {
    return { kind: 'dna', id: stripVersionSuffix(dnaMatch[1]) };
  }
  if (/^\/r\/dna\/?$/i.test(cleanPath)) {
    const qId = typeof query['id'] === 'string' ? stripVersionSuffix(query['id']) : null;
    return { kind: 'dna', id: qId };
  }

  const trailMatch = /^\/trail\/([a-zA-Z0-9_-]{1,120})\/?$/i.exec(cleanPath);
  if (trailMatch?.[1] !== undefined) {
    return { kind: 'trail', id: stripVersionSuffix(trailMatch[1]) };
  }
  if (/^\/trail\/?$/i.test(cleanPath)) {
    const qId = typeof query['id'] === 'string' ? stripVersionSuffix(query['id']) : null;
    return { kind: 'trail', id: qId };
  }

  const qKind =
    typeof query['kind'] === 'string' && query['kind'].trim().toLowerCase() === 'dna'
      ? 'dna'
      : 'trail';
  const qId = typeof query['id'] === 'string' ? stripVersionSuffix(query['id']) : null;
  return { kind: qKind, id: qId };
}

export function formatDnaSummaryLine(slices: readonly RootsDnaSlice[]): string {
  return slices
    .slice(0, 4)
    .map((s) => `${Math.round(s.percent)}% ${s.label}`)
    .join(' • ');
}

export function buildRootsDnaSvg(model: RootsDnaCardModel): string {
  const width = 1080;
  const height = 1080;
  const slices = model.slices.length > 0
    ? model.slices.slice(0, 5)
    : [
        { label: 'Delta Blues', percent: 42, originRegion: 'Mississippi Delta' },
        { label: 'Memphis Soul', percent: 28, originRegion: 'Memphis, TN' },
        { label: '90s Boom-Bap', percent: 19, originRegion: 'New York, NY' },
        { label: 'Atlanta Trap & Crunk', percent: 11, originRegion: 'Atlanta, GA' },
      ];

  const totalPct = slices.reduce((acc, s) => acc + Math.max(0, s.percent), 0) || 100;
  const summaryText = model.summaryLine.trim().length > 0 ? model.summaryLine : formatDnaSummaryLine(slices);
  const summaryLines = wrapLines(summaryText, 48, 2);

  // Stacked proportional spectrum bar
  const barX = 64;
  const barY = 304;
  const barW = 952;
  const barH = 34;
  let segCursor = barX;
  const barSegments = slices
    .map((slice, idx) => {
      const segW = idx === slices.length - 1
        ? Math.max(12, barX + barW - segCursor)
        : Math.max(18, Math.round((Math.max(0, slice.percent) / totalPct) * barW));
      const color = SLICE_COLORS[idx % SLICE_COLORS.length] ?? '#F59E0B';
      const rect = `<rect x="${segCursor}" y="${barY}" width="${segW}" height="${barH}" fill="${color}"/>`;
      segCursor += segW;
      return rect;
    })
    .join('');

  // Breakdown rows
  const rowStartY = 380;
  const rowHeight = 76;
  const sliceRows = slices
    .slice(0, 4)
    .map((slice, idx) => {
      const y = rowStartY + idx * rowHeight;
      const color = SLICE_COLORS[idx % SLICE_COLORS.length] ?? '#F59E0B';
      const pct = Math.round(slice.percent);
      const trackW = 952;
      const fillW = Math.max(24, Math.min(trackW, Math.round((pct / 100) * trackW)));
      const regionTag = slice.originRegion ? slice.originRegion : '';
      return `
        <circle cx="80" cy="${y + 16}" r="9" fill="${color}"/>
        <text x="104" y="${y + 24}" fill="#F8FAFC" font-family="Roboto" font-size="26" font-weight="700">${pct}% ${escapeXml(slice.label)}</text>
        ${regionTag ? `<text x="1016" y="${y + 24}" text-anchor="end" fill="#94A3B8" font-family="Roboto" font-size="19" font-weight="400">${escapeXml(regionTag)}</text>` : ''}
        <rect x="64" y="${y + 38}" width="${trackW}" height="14" rx="7" fill="rgba(255,255,255,0.08)"/>
        <rect x="64" y="${y + 38}" width="${fillW}" height="14" rx="7" fill="${color}"/>
      `;
    })
    .join('\n');

  const earliestLabel = model.earliestRootYear !== null
    ? `${model.earliestRootName} (${model.earliestRootYear})`
    : model.earliestRootName;
  const titleLines = wrapLines(model.title, 30, 2);
  const titleSvg = titleLines
    .map(
      (line, idx) =>
        `<text x="64" y="${178 + idx * 52}" fill="#F8FAFC" font-family="Roboto" font-size="44" font-weight="700">${escapeXml(line)}</text>`,
    )
    .join('\n');

  const summarySvg = summaryLines
    .map(
      (line, idx) =>
        `<text x="64" y="${718 + idx * 30}" fill="#FDE68A" font-family="Roboto" font-size="22" font-weight="700">${escapeXml(line)}</text>`,
    )
    .join('\n');

  const qrSize = 204;
  const qrX = width - qrSize - 64;
  const qrY = height - qrSize - 64;
  const qrBlock = buildQrSvgPath(`https://${model.shortUrl}`, qrX, qrY, qrSize);

  const regionLine = model.primaryRegion.trim().length > 0
    ? `${model.artistCount} ARTISTS • ${model.primaryRegion.toUpperCase()}`
    : `${model.artistCount} ARTISTS MAPPED`;

  return `<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}" viewBox="0 0 ${width} ${height}">
  <defs>
    <linearGradient id="dnaBg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#06080E"/>
      <stop offset="50%" stop-color="#0D1322"/>
      <stop offset="100%" stop-color="#171923"/>
    </linearGradient>
    <radialGradient id="goldAura" cx="78%" cy="18%" r="55%">
      <stop offset="0%" stop-color="#F59E0B" stop-opacity="0.28"/>
      <stop offset="60%" stop-color="#D97706" stop-opacity="0.08"/>
      <stop offset="100%" stop-color="#06080E" stop-opacity="0"/>
    </radialGradient>
    <clipPath id="barClip">
      <rect x="${barX}" y="${barY}" width="${barW}" height="${barH}" rx="17"/>
    </clipPath>
  </defs>

  <rect width="${width}" height="${height}" fill="url(#dnaBg)"/>
  <rect width="${width}" height="${height}" fill="url(#goldAura)"/>

  <!-- Subtle museum poster grid -->
  <g stroke="rgba(245,158,11,0.06)" stroke-width="1">
    <line x1="0" y1="270" x2="${width}" y2="270"/>
    <line x1="0" y1="540" x2="${width}" y2="540"/>
    <line x1="0" y1="810" x2="${width}" y2="810"/>
    <line x1="270" y1="0" x2="270" y2="${height}"/>
    <line x1="540" y1="0" x2="540" y2="${height}"/>
    <line x1="810" y1="0" x2="810" y2="${height}"/>
  </g>

  <!-- Museum Gold Double Border -->
  <rect x="24" y="24" width="${width - 48}" height="${height - 48}" rx="28" fill="none" stroke="rgba(245,158,11,0.48)" stroke-width="2"/>
  <rect x="34" y="34" width="${width - 68}" height="${height - 68}" rx="22" fill="none" stroke="rgba(253,230,138,0.16)" stroke-width="1"/>

  <!-- Header Badge -->
  <rect x="64" y="64" width="560" height="46" rx="23" fill="rgba(245,158,11,0.16)" stroke="#F59E0B" stroke-width="1.6"/>
  <circle cx="92" cy="87" r="8" fill="#F59E0B"/>
  <text x="114" y="95" fill="#FDE68A" font-family="Roboto" font-size="21" font-weight="700">HIPHOP MAPS • SONIC DNA PASSPORT</text>

  <rect x="644" y="68" width="372" height="38" rx="19" fill="rgba(56,189,248,0.12)" stroke="rgba(56,189,248,0.42)" stroke-width="1.2"/>
  <text x="830" y="93" text-anchor="middle" fill="#BAE6FD" font-family="Roboto" font-size="16" font-weight="700">${escapeXml(regionLine.slice(0, 34))}</text>

  ${titleSvg}

  <!-- Proportional DNA Spectrum Bar -->
  <g clip-path="url(#barClip)">
    ${barSegments}
  </g>
  <rect x="${barX}" y="${barY}" width="${barW}" height="${barH}" rx="17" fill="none" stroke="rgba(255,255,255,0.18)" stroke-width="1.2"/>

  ${sliceRows}

  <!-- Summary Line -->
  <rect x="64" y="686" width="952" height="78" rx="14" fill="rgba(245,158,11,0.08)" stroke="rgba(245,158,11,0.3)" stroke-width="1.2"/>
  ${summarySvg}

  <!-- Earliest Root Museum Badge -->
  <rect x="64" y="792" width="690" height="128" rx="18" fill="rgba(16,185,129,0.12)" stroke="rgba(16,185,129,0.5)" stroke-width="1.6"/>
  <text x="88" y="832" fill="#6EE7B7" font-family="Roboto" font-size="18" font-weight="700">EARLIEST ROOT IN LINEAGE</text>
  <text x="88" y="878" fill="#F8FAFC" font-family="Roboto" font-size="34" font-weight="700">${escapeXml(earliestLabel.slice(0, 34))}</text>

  <!-- OCR Shortlink Pill -->
  <rect x="64" y="948" width="690" height="68" rx="14" fill="#0B111E" stroke="#F59E0B" stroke-width="2"/>
  <text x="88" y="990" fill="#FDE68A" font-family="Roboto" font-size="22" font-weight="700">${escapeXml(model.shortUrl)}</text>

  <!-- Scannable QR Capsule -->
  ${qrBlock}
  <text x="${qrX + qrSize / 2}" y="${qrY - 14}" text-anchor="middle" fill="#FDE68A" font-family="Roboto" font-size="14" font-weight="700">SCAN FOR SONIC DNA</text>
  <text x="64" y="1042" fill="#94A3B8" font-family="Roboto" font-size="14" font-weight="700">HIPHOP FAMILY TREE • DISTRIBUTED VIA 411 APPSTORE • 411APPSTORE.COM</text>
</svg>`;
}

export function buildRootsTrailSvg(model: RootsTrailCardModel): string {
  const width = 1200;
  const height = 630;

  const titleLines = wrapLines(model.title, 30, 2);
  const subLines = wrapLines(model.subtitle, 52, 2);
  const chainNames = model.artistChain.length > 0
    ? model.artistChain
    : ['Ma Rainey', 'Tupac Shakur', 'Kendrick Lamar'];

  const displayChain = chainNames.length <= 5
    ? chainNames
    : [...chainNames.slice(0, 2), '...', ...chainNames.slice(-2)];
  const chainText = displayChain.join(' -> ');
  const chainLines = wrapLines(chainText, 44, 2);

  const titleStartY = 186;
  const titleSvg = titleLines
    .map(
      (line, idx) =>
        `<text x="56" y="${titleStartY + idx * 54}" fill="#F8FAFC" font-family="Roboto" font-size="44" font-weight="700">${escapeXml(line)}</text>`,
    )
    .join('\n');

  const subStartY = titleStartY + titleLines.length * 54 + 10;
  const subSvg = subLines
    .map(
      (line, idx) =>
        `<text x="56" y="${subStartY + idx * 30}" fill="#94A3B8" font-family="Roboto" font-size="21" font-weight="400">${escapeXml(line)}</text>`,
    )
    .join('\n');

  const chainBoxY = 342;
  const chainSvg = chainLines
    .map(
      (line, idx) =>
        `<text x="78" y="${chainBoxY + 42 + idx * 34}" fill="#FDE68A" font-family="Roboto" font-size="25" font-weight="700">${escapeXml(line)}</text>`,
    )
    .join('\n');

  const qrSize = 176;
  const qrX = width - qrSize - 56;
  const qrY = height - qrSize - 56;
  const qrBlock = buildQrSvgPath(`https://${model.shortUrl}`, qrX, qrY, qrSize);

  const trackLabel = `${model.trackCount} ${model.trackCount === 1 ? 'TRACK' : 'TRACKS'} • ${model.stopCount} STOPS`;
  const eraLabel = model.eraSpan.trim().length > 0 ? model.eraSpan.trim() : '1920s - 2020s';

  return `<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}" viewBox="0 0 ${width} ${height}">
  <defs>
    <linearGradient id="trailBg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#070B12"/>
      <stop offset="55%" stop-color="#0F172A"/>
      <stop offset="100%" stop-color="#171E2E"/>
    </linearGradient>
    <radialGradient id="trailGlow" cx="85%" cy="22%" r="55%">
      <stop offset="0%" stop-color="#F59E0B" stop-opacity="0.28"/>
      <stop offset="60%" stop-color="#38BDF8" stop-opacity="0.1"/>
      <stop offset="100%" stop-color="#070B12" stop-opacity="0"/>
    </radialGradient>
  </defs>

  <rect width="${width}" height="${height}" fill="url(#trailBg)"/>
  <rect width="${width}" height="${height}" fill="url(#trailGlow)"/>

  <!-- Subtle tactical lineage grid -->
  <g stroke="rgba(56,189,248,0.06)" stroke-width="1">
    <line x1="0" y1="158" x2="${width}" y2="158"/>
    <line x1="0" y1="315" x2="${width}" y2="315"/>
    <line x1="0" y1="472" x2="${width}" y2="472"/>
    <line x1="300" y1="0" x2="300" y2="${height}"/>
    <line x1="600" y1="0" x2="600" y2="${height}"/>
    <line x1="900" y1="0" x2="900" y2="${height}"/>
  </g>

  <!-- Outer Frame -->
  <rect x="24" y="24" width="${width - 48}" height="${height - 48}" rx="28" fill="none" stroke="rgba(245,158,11,0.36)" stroke-width="1.8"/>

  <!-- Top Brand Pill -->
  <rect x="56" y="56" width="490" height="44" rx="22" fill="rgba(245,158,11,0.16)" stroke="#F59E0B" stroke-width="1.5"/>
  <circle cx="84" cy="78" r="8" fill="#F59E0B"/>
  <text x="104" y="86" fill="#FDE68A" font-family="Roboto" font-size="20" font-weight="700">HIPHOP MAPS • MUSICAL TRAIL</text>

  <!-- Track & Era Pills -->
  <rect x="566" y="58" width="240" height="40" rx="20" fill="rgba(56,189,248,0.14)" stroke="rgba(56,189,248,0.45)" stroke-width="1.2"/>
  <text x="686" y="84" text-anchor="middle" fill="#BAE6FD" font-family="Roboto" font-size="16" font-weight="700">${escapeXml(trackLabel)}</text>

  <rect x="822" y="58" width="180" height="40" rx="20" fill="rgba(16,185,129,0.14)" stroke="rgba(16,185,129,0.45)" stroke-width="1.2"/>
  <text x="912" y="84" text-anchor="middle" fill="#6EE7B7" font-family="Roboto" font-size="16" font-weight="700">${escapeXml(eraLabel.slice(0, 20))}</text>

  ${titleSvg}
  ${subSvg}

  <!-- Artist Lineage Chain Panel -->
  <rect x="56" y="${chainBoxY}" width="854" height="104" rx="16" fill="rgba(245,158,11,0.09)" stroke="rgba(245,158,11,0.38)" stroke-width="1.4"/>
  <text x="78" y="${chainBoxY + 20}" fill="#38BDF8" font-family="Roboto" font-size="13" font-weight="700">DOCUMENTED LINEAGE CHAIN</text>
  ${chainSvg}

  <!-- OCR Shortlink Pill -->
  <rect x="56" y="514" width="${qrX - 88}" height="60" rx="14" fill="#0B111E" stroke="#38BDF8" stroke-width="2"/>
  <text x="78" y="551" fill="#38BDF8" font-family="Roboto" font-size="22" font-weight="700">${escapeXml(model.shortUrl)}</text>

  <!-- Scannable QR Capsule -->
  ${qrBlock}
  <text x="${qrX + qrSize / 2}" y="${qrY - 12}" text-anchor="middle" fill="#CBD5E1" font-family="Roboto" font-size="14" font-weight="700">SCAN TO STREAM TRAIL</text>
  <text x="56" y="598" fill="#94A3B8" font-family="Roboto" font-size="13" font-weight="700">HIPHOP FAMILY TREE • DISTRIBUTED VIA 411 APPSTORE • 411APPSTORE.COM</text>
</svg>`;
}

export async function renderRootsSvgToPng(svg: string): Promise<Buffer> {
  await ensureWasmInitialized();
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

export async function renderRootsDnaPng(model: RootsDnaCardModel): Promise<Buffer> {
  return renderRootsSvgToPng(buildRootsDnaSvg(model));
}

export async function renderRootsTrailPng(model: RootsTrailCardModel): Promise<Buffer> {
  return renderRootsSvgToPng(buildRootsTrailSvg(model));
}

function normalizeStopsFromDoc(rawStops: unknown): RootsTrailStop[] {
  const out: RootsTrailStop[] = [];
  for (const item of asArray(rawStops)) {
    const rec = asRecord(item);
    if (rec === null) continue;
    const mbid = typeof rec['mbid'] === 'string' ? rec['mbid'].trim() : '';
    const name = typeof rec['name'] === 'string' ? rec['name'].trim() : '';
    if (name.length === 0) continue;
    const rawProvider = typeof rec['provider'] === 'string' ? rec['provider'].trim() : 'itunes';
    const provider: RootsTrailStop['provider'] =
      rawProvider === 'deezer' || rawProvider === 'indie_track' ? rawProvider : 'itunes';
    const rawPreview = typeof rec['previewUrl'] === 'string' ? rec['previewUrl'].trim() : null;
    const rawStore = typeof rec['storeUrl'] === 'string' ? rec['storeUrl'].trim() : null;
    const rawArt = typeof rec['artworkUrl'] === 'string' ? rec['artworkUrl'].trim() : null;
    const rawThumb = typeof rec['thumbUrl'] === 'string' ? rec['thumbUrl'].trim() : null;
    out.push({
      mbid: mbid || `artist_${out.length + 1}`,
      name,
      year: typeof rec['year'] === 'number' && Number.isFinite(rec['year']) ? rec['year'] : null,
      edgeTypeFromPrev:
        typeof rec['edgeTypeFromPrev'] === 'string' ? rec['edgeTypeFromPrev'].trim() : null,
      trackId: typeof rec['trackId'] === 'string' ? rec['trackId'].trim() : null,
      trackTitle: typeof rec['trackTitle'] === 'string' ? rec['trackTitle'].trim() : null,
      previewUrl: rawPreview !== null && rawPreview.startsWith('https://') ? rawPreview : null,
      storeUrl: rawStore !== null && rawStore.startsWith('https://') ? rawStore : null,
      artworkUrl: rawArt !== null && rawArt.startsWith('https://') ? rawArt : null,
      provider,
      isrc: typeof rec['isrc'] === 'string' ? rec['isrc'].trim() : null,
      note: typeof rec['note'] === 'string' ? rec['note'].trim() : null,
      thumbUrl: rawThumb !== null && rawThumb.startsWith('https://') ? rawThumb : null,
    });
  }
  return out.slice(0, MAX_TRAIL_STOPS);
}

function normalizeSlicesFromDoc(rawSlices: unknown): RootsDnaSlice[] {
  const out: RootsDnaSlice[] = [];
  for (const item of asArray(rawSlices)) {
    const rec = asRecord(item);
    if (rec === null) continue;
    const label = typeof rec['label'] === 'string' ? rec['label'].trim() : '';
    const percent =
      typeof rec['percent'] === 'number' && Number.isFinite(rec['percent']) ? rec['percent'] : 0;
    if (label.length === 0 || percent <= 0) continue;
    const originRegion =
      typeof rec['originRegion'] === 'string' && rec['originRegion'].trim().length > 0
        ? rec['originRegion'].trim()
        : undefined;
    out.push({ label, percent, originRegion });
  }
  return out.slice(0, MAX_DNA_SLICES);
}

function defaultDnaModel(id: string): RootsDnaCardModel {
  const slices: RootsDnaSlice[] = [
    { label: 'Delta Blues', percent: 42, originRegion: 'Mississippi Delta' },
    { label: 'Memphis Soul', percent: 28, originRegion: 'Memphis, TN' },
    { label: '90s Boom-Bap', percent: 19, originRegion: 'New York, NY' },
    { label: 'Southern Hip-Hop', percent: 11, originRegion: 'Atlanta, GA' },
  ];
  return {
    id,
    title: 'My Musical Ancestry',
    slices,
    earliestRootName: 'Ma Rainey',
    earliestRootYear: 1923,
    primaryRegion: 'Delta & Southern Roots',
    artistCount: 6,
    summaryLine: formatDnaSummaryLine(slices),
    shortUrl: `${getRootsHipHopHost()}/r/dna/${id}`,
  };
}

function defaultTrailModel(id: string): RootsTrailCardModel {
  return {
    id,
    title: 'HipHop Family Tree Musical Trail',
    subtitle: 'Explore cited musical mentorship, sample lineages, and 30s previews.',
    eraSpan: '1923 - 2026',
    artistChain: ['Ma Rainey', 'Tupac Shakur', 'Kendrick Lamar'],
    trackCount: 3,
    stopCount: 3,
    shortUrl: `${getRootsHipHopHost()}/trail/${id}`,
  };
}

function buildDnaModelFromDoc(id: string, data: Record<string, unknown>): RootsDnaCardModel {
  const slices = normalizeSlicesFromDoc(data['slices']);
  const fallback = defaultDnaModel(id);
  const effectiveSlices = slices.length > 0 ? slices : fallback.slices;
  const stops = normalizeStopsFromDoc(data['stops']);
  const summaryLine =
    typeof data['summaryLine'] === 'string' && data['summaryLine'].trim().length > 0
      ? data['summaryLine'].trim()
      : formatDnaSummaryLine(effectiveSlices);
  return {
    id,
    title:
      typeof data['title'] === 'string' && data['title'].trim().length > 0
        ? data['title'].trim()
        : 'Sonic DNA Passport',
    slices: effectiveSlices,
    earliestRootName:
      typeof data['earliestRootName'] === 'string' && data['earliestRootName'].trim().length > 0
        ? data['earliestRootName'].trim()
        : stops[0]?.name ?? fallback.earliestRootName,
    earliestRootYear:
      typeof data['earliestRootYear'] === 'number' && Number.isFinite(data['earliestRootYear'])
        ? data['earliestRootYear']
        : stops[0]?.year ?? fallback.earliestRootYear,
    primaryRegion:
      typeof data['primaryRegion'] === 'string' && data['primaryRegion'].trim().length > 0
        ? data['primaryRegion'].trim()
        : fallback.primaryRegion,
    artistCount:
      typeof data['artistCount'] === 'number' && Number.isFinite(data['artistCount']) && data['artistCount'] > 0
        ? Math.floor(data['artistCount'])
        : Math.max(stops.length, effectiveSlices.length),
    summaryLine,
    shortUrl: `${getRootsHipHopHost()}/r/dna/${id}`,
  };
}

function buildTrailModelFromDoc(id: string, data: Record<string, unknown>): RootsTrailCardModel {
  const stops = normalizeStopsFromDoc(data['stops']);
  const fallback = defaultTrailModel(id);
  const artistChain = stops.length > 0 ? stops.map((s) => s.name) : fallback.artistChain;
  const explicitTrackCount =
    typeof data['trackCount'] === 'number' && Number.isFinite(data['trackCount'])
      ? Math.max(0, Math.floor(data['trackCount']))
      : null;
  const previewTrackCount = stops.filter((s) => s.previewUrl !== null || s.trackId !== null).length;
  const trackCount = explicitTrackCount ?? (previewTrackCount > 0 ? previewTrackCount : artistChain.length);

  const years = stops.map((s) => s.year).filter((y): y is number => y !== null);
  const derivedEra =
    years.length >= 2
      ? `${Math.min(...years)} - ${Math.max(...years)}`
      : years.length === 1
        ? `${years[0]}`
        : fallback.eraSpan;

  return {
    id,
    title:
      typeof data['title'] === 'string' && data['title'].trim().length > 0
        ? data['title'].trim()
        : fallback.title,
    subtitle:
      typeof data['description'] === 'string' && data['description'].trim().length > 0
        ? data['description'].trim()
        : typeof data['subtitle'] === 'string' && data['subtitle'].trim().length > 0
          ? data['subtitle'].trim()
          : fallback.subtitle,
    eraSpan:
      typeof data['eraSpan'] === 'string' && data['eraSpan'].trim().length > 0
        ? data['eraSpan'].trim()
        : derivedEra,
    artistChain,
    trackCount,
    stopCount: stops.length > 0 ? stops.length : artistChain.length,
    shortUrl: `${getRootsHipHopHost()}/trail/${id}`,
  };
}

export interface RunRenderRootsCardImageDeps {
  db: FirebaseFirestore.Firestore;
  req: RootsRequestLike;
  res: RootsBinaryResponseLike;
}

export async function runRenderRootsCardImage(deps: RunRenderRootsCardImageDeps): Promise<void> {
  const { db, req, res } = deps;
  if (req.method !== 'GET' && req.method !== 'HEAD') {
    res.status(405).send('Method Not Allowed');
    return;
  }

  const rawPath = req.path ?? req.url ?? '';
  const { kind, id } = parseRootsOgRoute(rawPath, req.query);
  const safeId = id ?? (kind === 'dna' ? 'sample' : 'featured');

  let png: Buffer;
  if (kind === 'dna') {
    let model = defaultDnaModel(safeId);
    if (id !== null) {
      try {
        const snap = await db.collection('roots_dna').doc(id).get();
        if (snap.exists) {
          model = buildDnaModelFromDoc(id, asRecord(snap.data()) ?? {});
        }
      } catch {
        // Fall back gracefully to branded Sonic DNA card.
      }
    }
    png = await renderRootsDnaPng(model);
  } else {
    let model = defaultTrailModel(safeId);
    if (id !== null) {
      try {
        const snap = await db.collection('roots_trails').doc(id).get();
        if (snap.exists) {
          model = buildTrailModelFromDoc(id, asRecord(snap.data()) ?? {});
        }
      } catch {
        // Fall back gracefully to branded Musical Trail card.
      }
    }
    png = await renderRootsTrailPng(model);
  }

  res.setHeader('Content-Type', 'image/png');
  res.setHeader('Cache-Control', 'public, max-age=15, s-maxage=60');
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader(
    'Content-Disposition',
    `inline; filename="hiphopmaps-${kind}-${safeId}.png"`,
  );
  res.status(200).send(req.method === 'HEAD' ? Buffer.alloc(0) : png);
}

interface RootsPageRenderContext {
  kind: RootsCardKind;
  id: string;
  canonicalUrl: string;
  ogImageUrl: string;
  ogWidth: number;
  ogHeight: number;
  pageTitle: string;
  ogTitle: string;
  ogDescription: string;
  dnaModel: RootsDnaCardModel | null;
  trailModel: RootsTrailCardModel | null;
  stops: RootsTrailStop[];
}

function defaultStopsForFallback(): RootsTrailStop[] {
  return [
    {
      mbid: '041d2e84-e57e-48e0-a6a8-221a97630a0b',
      name: 'Ma Rainey',
      year: 1923,
      edgeTypeFromPrev: null,
      trackId: 'itunes_1440759202',
      trackTitle: 'See See Rider Blues',
      previewUrl: null,
      storeUrl: 'https://music.apple.com/us/search?term=Ma%20Rainey%20See%20See%20Rider%20Blues',
      artworkUrl: null,
      provider: 'itunes',
      isrc: null,
      note: 'Mother of the Blues — foundational Southern blues phrasing.',
      thumbUrl: null,
    },
    {
      mbid: '382f1005-e9ab-4684-afd4-0bdae4ee37f2',
      name: 'Tupac Shakur',
      year: 1991,
      edgeTypeFromPrev: 'INFLUENCED_BY',
      trackId: 'itunes_1440768508',
      trackTitle: 'Changes',
      previewUrl: null,
      storeUrl: 'https://music.apple.com/us/search?term=2Pac%20Changes',
      artworkUrl: null,
      provider: 'itunes',
      isrc: null,
      note: 'West Coast poetic storytelling bridging soul and street chronicle.',
      thumbUrl: null,
    },
    {
      mbid: '381086ea-f511-4aba-bdf9-71c753dc5077',
      name: 'Kendrick Lamar',
      year: 2011,
      edgeTypeFromPrev: 'INFLUENCED_BY',
      trackId: 'itunes_1440818890',
      trackTitle: 'Alright',
      previewUrl: null,
      storeUrl: 'https://music.apple.com/us/search?term=Kendrick%20Lamar%20Alright',
      artworkUrl: null,
      provider: 'itunes',
      isrc: null,
      note: 'Compton Pulitzer lyricist carrying Tupac and jazz-blues lineage.',
      thumbUrl: null,
    },
  ];
}

function buildAppleSearchFallbackUrl(stop: RootsTrailStop): string {
  if (stop.storeUrl !== null && stop.storeUrl.startsWith('https://')) {
    return stop.storeUrl;
  }
  const q = encodeURIComponent([stop.name, stop.trackTitle ?? ''].filter(Boolean).join(' '));
  return `https://music.apple.com/us/search?term=${q}`;
}

export function buildRootsCapHtml(ctx: RootsPageRenderContext): string {
  const shareText = ctx.kind === 'dna'
    ? `Check out my HipHop Maps Sonic DNA Passport (${ctx.dnaModel?.summaryLine ?? ''}): `
    : `Stream this HipHop Maps Musical Trail (${ctx.trailModel?.artistChain.join(' -> ') ?? ''}): `;

  const waHref = `https://wa.me/?text=${encodeURIComponent(shareText + ctx.canonicalUrl)}`;
  const tgHref = `https://t.me/share/url?url=${encodeURIComponent(ctx.canonicalUrl)}&text=${encodeURIComponent(shareText)}`;
  const smsHref = `sms:?&body=${encodeURIComponent(shareText + ctx.canonicalUrl)}`;

  const firstQuery = encodeURIComponent(
    ctx.stops
      .slice(0, 3)
      .map((s) => `${s.name}${s.trackTitle ? ` ${s.trackTitle}` : ''}`)
      .join(' '),
  );
  const appleExportHref = `https://music.apple.com/us/search?term=${firstQuery}`;
  const spotifyExportHref = `https://open.spotify.com/search/${firstQuery}`;

  const dnaBlock = ctx.kind === 'dna' && ctx.dnaModel !== null
    ? `<section class="card gold-card">
        <div class="badge-gold">SONIC DNA PASSPORT</div>
        <h1>${escapeHtmlAttr(ctx.dnaModel.title)}</h1>
        <p class="muted">${escapeHtmlAttr(ctx.dnaModel.summaryLine)}</p>
        <div class="root-pill">Earliest Root: <strong>${escapeHtmlAttr(ctx.dnaModel.earliestRootName)}${ctx.dnaModel.earliestRootYear !== null ? ` (${ctx.dnaModel.earliestRootYear})` : ''}</strong> &middot; ${escapeHtmlAttr(ctx.dnaModel.primaryRegion)}</div>
        <div class="slices">
          ${ctx.dnaModel.slices
            .slice(0, 6)
            .map((slice, idx) => {
              const color = SLICE_COLORS[idx % SLICE_COLORS.length] ?? '#F59E0B';
              const pct = Math.max(1, Math.min(100, Math.round(slice.percent)));
              return `<div class="slice-row">
                <div class="slice-head"><span>${pct}% ${escapeHtmlAttr(slice.label)}</span><span class="muted">${escapeHtmlAttr(slice.originRegion ?? '')}</span></div>
                <div class="bar-track"><div class="bar-fill" style="width:${pct}%;background:${color};"></div></div>
              </div>`;
            })
            .join('')}
        </div>
      </section>`
    : '';

  const trailHeaderBlock = ctx.kind === 'trail' && ctx.trailModel !== null
    ? `<section class="card gold-card">
        <div class="badge-gold">MUSICAL TRAIL &middot; ${escapeHtmlAttr(ctx.trailModel.eraSpan)}</div>
        <h1>${escapeHtmlAttr(ctx.trailModel.title)}</h1>
        <p class="muted">${escapeHtmlAttr(ctx.trailModel.subtitle)}</p>
        <div class="chain-box">${escapeHtmlAttr(ctx.trailModel.artistChain.join(' -> '))}</div>
        <div class="meta-row">
          <span class="pill">${ctx.trailModel.stopCount} Stops</span>
          <span class="pill">${ctx.trailModel.trackCount} 30s Previews</span>
        </div>
      </section>`
    : '';

  const stopsListHtml = ctx.stops
    .map((stop, idx) => {
      const storeHref = buildAppleSearchFallbackUrl(stop);
      const edgeTag = stop.edgeTypeFromPrev !== null
        ? `<span class="edge-chip">${escapeHtmlAttr(stop.edgeTypeFromPrev.replace(/_/g, ' '))}</span>`
        : '';
      const audioPlayerHtml = stop.previewUrl !== null
        ? `<audio class="preview-audio" controls preload="none" src="${escapeHtmlAttr(stop.previewUrl)}"></audio>`
        : '';
      const trackLabel = stop.trackTitle !== null
        ? `<div class="track-name">30s Preview: ${escapeHtmlAttr(stop.trackTitle)}</div>`
        : '';
      const noteHtml = stop.note !== null ? `<p class="stop-note">${escapeHtmlAttr(stop.note)}</p>` : '';
      return `<article class="stop-card">
        <div class="stop-top">
          <span class="stop-num">${idx + 1}</span>
          <div class="stop-meta">
            <div class="stop-name">${escapeHtmlAttr(stop.name)}${stop.year !== null ? ` <span class="muted">(${stop.year})</span>` : ''}</div>
            ${edgeTag}
          </div>
          <a class="apple-pill" href="${escapeHtmlAttr(storeHref)}" target="_blank" rel="noopener">Preview &bull; Apple Music &#8599;</a>
        </div>
        ${noteHtml}
        ${trackLabel}
        ${audioPlayerHtml}
      </article>`;
    })
    .join('');

  const bootstrapPayload = {
    kind: ctx.kind,
    id: ctx.id,
    canonicalUrl: ctx.canonicalUrl,
    ogImageUrl: ctx.ogImageUrl,
    dna: ctx.dnaModel,
    trail: ctx.trailModel,
    stops: ctx.stops,
  };

  const hiphopOrigin = getRootsHipHopOrigin();
  const appStoreOrigin = getRootsAppStoreOrigin();
  const appStoreHost = getRootsAppStoreHost();
  return `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover">
  <title>${escapeHtmlAttr(ctx.pageTitle)}</title>
  <meta name="description" content="${escapeHtmlAttr(ctx.ogDescription)}">
  <meta property="og:type" content="website">
  <meta property="og:title" content="${escapeHtmlAttr(ctx.ogTitle)}">
  <meta property="og:description" content="${escapeHtmlAttr(ctx.ogDescription)}">
  <meta property="og:image" content="${escapeHtmlAttr(ctx.ogImageUrl)}">
  <meta property="og:image:width" content="${ctx.ogWidth}">
  <meta property="og:image:height" content="${ctx.ogHeight}">
  <meta property="og:url" content="${escapeHtmlAttr(ctx.canonicalUrl)}">
  <link rel="canonical" href="${escapeHtmlAttr(ctx.canonicalUrl)}">
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:title" content="${escapeHtmlAttr(ctx.ogTitle)}">
  <meta name="twitter:description" content="${escapeHtmlAttr(ctx.ogDescription)}">
  <meta name="twitter:image" content="${escapeHtmlAttr(ctx.ogImageUrl)}">
  <link rel="stylesheet" href="/styles.css">
  <style>
    body { background: #070b12; color: #e6edf7; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; margin: 0; }
    main { max-width: 820px; margin: 0 auto; padding: 20px 16px 48px; }
    .topbar { display: flex; justify-content: space-between; align-items: center; gap: 10px; margin-bottom: 14px; }
    .brand-link { font-weight: 800; color: #fde68a; text-decoration: none; letter-spacing: 0.04em; }
    .card { background: #101726; border: 1px solid #25344d; border-radius: 18px; padding: 20px; margin-bottom: 16px; }
    .gold-card { border-color: rgba(245,158,11,0.45); background: linear-gradient(160deg, #101726 0%, #171d2c 100%); }
    .badge-gold { display: inline-block; font-size: 0.74rem; font-weight: 800; letter-spacing: 0.08em; padding: 5px 11px; border-radius: 999px; color: #fde68a; background: rgba(245,158,11,0.16); border: 1px solid rgba(245,158,11,0.45); margin-bottom: 10px; }
    h1 { margin: 4px 0 8px; font-size: 1.5rem; color: #f8fafc; }
    .muted { color: #94a3b8; font-size: 0.92rem; }
    .root-pill, .chain-box { margin-top: 10px; padding: 10px 12px; border-radius: 12px; background: rgba(245,158,11,0.1); border: 1px solid rgba(245,158,11,0.35); color: #fde68a; font-weight: 700; font-size: 0.94rem; }
    .meta-row, .btn-row { display: flex; flex-wrap: wrap; gap: 8px; margin-top: 12px; align-items: center; }
    .pill, .edge-chip { font-size: 0.76rem; font-weight: 700; padding: 4px 10px; border-radius: 999px; background: rgba(56,189,248,0.14); border: 1px solid rgba(56,189,248,0.35); color: #bae6fd; }
    .slices { display: flex; flex-direction: column; gap: 10px; margin-top: 14px; }
    .slice-head { display: flex; justify-content: space-between; font-size: 0.9rem; font-weight: 700; margin-bottom: 4px; }
    .bar-track { height: 10px; border-radius: 999px; background: rgba(255,255,255,0.08); overflow: hidden; }
    .bar-fill { height: 100%; border-radius: 999px; }
    .stop-card { background: #0d1422; border: 1px solid #223047; border-radius: 14px; padding: 14px; margin-bottom: 10px; }
    .stop-top { display: flex; flex-wrap: wrap; align-items: center; gap: 10px; justify-content: space-between; }
    .stop-num { width: 28px; height: 28px; border-radius: 50%; background: rgba(245,158,11,0.2); border: 1px solid #f59e0b; color: #fde68a; display: inline-flex; align-items: center; justify-content: center; font-weight: 800; font-size: 0.82rem; }
    .stop-meta { flex: 1; min-width: 160px; }
    .stop-name { font-weight: 700; color: #f8fafc; }
    .stop-note { margin: 8px 0 4px; color: #cbd5e1; font-size: 0.88rem; }
    .track-name { margin-top: 6px; font-size: 0.84rem; font-weight: 700; color: #38bdf8; }
    .preview-audio { width: 100%; height: 38px; margin-top: 8px; }
    .apple-pill { display: inline-flex; align-items: center; font-size: 0.76rem; font-weight: 700; padding: 5px 10px; border-radius: 999px; background: rgba(255,255,255,0.08); border: 1px solid rgba(255,255,255,0.22); color: #f8fafc; text-decoration: none; }
    .btn { display: inline-flex; align-items: center; gap: 6px; padding: 10px 14px; border-radius: 10px; font-weight: 700; font-size: 0.88rem; text-decoration: none; border: 1px solid #2c3e5a; color: #f8fafc; background: rgba(255,255,255,0.05); cursor: pointer; }
    .btn.primary { background: linear-gradient(135deg, #f59e0b, #d97706); color: #0b0f17; border-color: transparent; }
    .btn.wa { border-color: rgba(34,197,94,0.45); color: #86efac; background: rgba(34,197,94,0.12); }
    .btn.tg { border-color: rgba(56,189,248,0.45); color: #bae6fd; background: rgba(56,189,248,0.12); }
    .toast { font-size: 0.82rem; color: #6ee7b7; min-height: 1.2em; margin-top: 8px; }
  </style>
  <script>window.__ROOTS_CAP_BOOTSTRAP__=${safeInlineJson(bootstrapPayload)};</script>
</head>
<body>
  <main>
    <div class="topbar">
      <a class="brand-link" href="${escapeHtmlAttr(hiphopOrigin)}/app/#/roots">HIPHOP MAPS &bull; HIPHOP FAMILY TREE</a>
      <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;">
        <a class="badge-gold" href="${escapeHtmlAttr(appStoreOrigin)}/" target="_blank" rel="noopener" style="text-decoration:none;margin:0;">Distributed via 411 AppStore &bull; ${escapeHtmlAttr(appStoreHost)}</a>
        <a class="btn" href="${escapeHtmlAttr(hiphopOrigin)}/app/#/roots">Open Interactive Tree &#8594;</a>
      </div>
    </div>
    ${dnaBlock}
    ${trailHeaderBlock}
    <section class="card">
      <h2 style="margin-top:0;font-size:1.1rem;">Lineage &amp; 30-Second Previews</h2>
      ${stopsListHtml}
    </section>
    <section class="card">
      <h2 style="margin-top:0;font-size:1.05rem;">Share &amp; Export Playlist</h2>
      <div class="btn-row">
        <button id="copyShareBtn" type="button" class="btn primary">Copy Share Link</button>
        <a id="waShareBtn" class="btn wa" href="${escapeHtmlAttr(waHref)}" target="_blank" rel="noopener">WhatsApp</a>
        <a id="tgShareBtn" class="btn tg" href="${escapeHtmlAttr(tgHref)}" target="_blank" rel="noopener">Telegram</a>
        <a id="smsShareBtn" class="btn" href="${escapeHtmlAttr(smsHref)}">iMessage / SMS</a>
        <a class="btn" href="${escapeHtmlAttr(ctx.ogImageUrl)}" target="_blank" rel="noopener">Save Poster PNG</a>
      </div>
      <div class="btn-row">
        <a id="appleExportBtn" class="btn" href="${escapeHtmlAttr(appleExportHref)}" target="_blank" rel="noopener">Export to Apple Music &#8599;</a>
        <a id="spotifyExportBtn" class="btn" href="${escapeHtmlAttr(spotifyExportHref)}" target="_blank" rel="noopener">Export to Spotify &#8599;</a>
      </div>
      <div id="shareStatus" class="toast" role="status" aria-live="polite"></div>
    </section>
  </main>
  <script>
    (function () {
      var btn = document.getElementById('copyShareBtn');
      var status = document.getElementById('shareStatus');
      var data = window.__ROOTS_CAP_BOOTSTRAP__ || {};
      if (btn) {
        btn.addEventListener('click', function () {
          var url = data.canonicalUrl || window.location.href;
          if (navigator.share) {
            navigator.share({ title: document.title, url: url }).catch(function () {});
            return;
          }
          if (navigator.clipboard && navigator.clipboard.writeText) {
            navigator.clipboard.writeText(url).then(function () {
              if (status) status.textContent = 'Link copied — paste in WhatsApp, Telegram, or iMessage!';
            }).catch(function () {});
          }
        });
      }
    })();
  </script>
</body>
</html>`;
}

export interface RunRenderRootsTrailPageDeps {
  db: FirebaseFirestore.Firestore;
  req: RootsRequestLike;
  res: RootsPageResponseLike;
}

export async function runRenderRootsTrailPage(deps: RunRenderRootsTrailPageDeps): Promise<void> {
  const { db, req, res } = deps;
  if (req.method !== 'GET' && req.method !== 'HEAD') {
    res.status(405).send('Method Not Allowed');
    return;
  }

  const rawPath = req.path ?? req.url ?? '';
  const { kind, id } = parseRootsPageRoute(rawPath, req.query);
  const safeId = id ?? (kind === 'dna' ? 'sample' : 'featured');

  let dnaModel: RootsDnaCardModel | null = null;
  let trailModel: RootsTrailCardModel | null = null;
  let stops: RootsTrailStop[] = defaultStopsForFallback();

  if (kind === 'dna') {
    dnaModel = defaultDnaModel(safeId);
    if (id !== null) {
      try {
        const snap = await db.collection('roots_dna').doc(id).get();
        if (snap.exists) {
          const data = asRecord(snap.data()) ?? {};
          dnaModel = buildDnaModelFromDoc(id, data);
          const docStops = normalizeStopsFromDoc(data['stops']);
          if (docStops.length > 0) stops = docStops;
        }
      } catch {
        // Serve graceful fallback SSR shell.
      }
    }
  } else {
    trailModel = defaultTrailModel(safeId);
    if (id !== null) {
      try {
        const snap = await db.collection('roots_trails').doc(id).get();
        if (snap.exists) {
          const data = asRecord(snap.data()) ?? {};
          trailModel = buildTrailModelFromDoc(id, data);
          const docStops = normalizeStopsFromDoc(data['stops']);
          if (docStops.length > 0) stops = docStops;
        }
      } catch {
        // Serve graceful fallback SSR shell.
      }
    }
  }

  const hiphopOrigin = getRootsHipHopOrigin();
  const canonicalUrl =
    kind === 'dna'
      ? `${hiphopOrigin}/r/dna/${encodeURIComponent(safeId)}`
      : `${hiphopOrigin}/trail/${encodeURIComponent(safeId)}`;
  const ogImageUrl =
    kind === 'dna'
      ? `${hiphopOrigin}/api/og/roots/dna/${encodeURIComponent(safeId)}.png`
      : `${hiphopOrigin}/api/og/roots/trail/${encodeURIComponent(safeId)}.png`;

  const ogTitle =
    kind === 'dna' && dnaModel !== null
      ? `${dnaModel.title} — Sonic DNA Passport | HipHop Maps`
      : `${trailModel?.title ?? 'Musical Trail'} | HipHop Maps`;
  const ogDescription =
    kind === 'dna' && dnaModel !== null
      ? `${dnaModel.summaryLine} • Earliest Root: ${dnaModel.earliestRootName}${dnaModel.earliestRootYear !== null ? ` (${dnaModel.earliestRootYear})` : ''}`
      : `${trailModel?.artistChain.join(' -> ') ?? 'Musical Lineage'} • ${trailModel?.trackCount ?? stops.length} 30s Apple Music previews.`;

  const html = buildRootsCapHtml({
    kind,
    id: safeId,
    canonicalUrl,
    ogImageUrl,
    ogWidth: kind === 'dna' ? 1080 : 1200,
    ogHeight: kind === 'dna' ? 1080 : 630,
    pageTitle: ogTitle,
    ogTitle,
    ogDescription,
    dnaModel,
    trailModel,
    stops,
  });

  res.setHeader('Content-Type', 'text/html; charset=utf-8');
  res.setHeader('Cache-Control', 'public, max-age=15, s-maxage=60');
  res.setHeader('Content-Security-Policy', ROOTS_CAP_CSP);
  res.status(200).send(req.method === 'HEAD' ? '' : html);
}

function setTrailCorsHeaders(req: RootsJsonRequestLike, res: RootsJsonResponseLike): void {
  const rawOrigin = req.headers['origin'];
  const originStr =
    typeof rawOrigin === 'string'
      ? rawOrigin.trim().replace(/\/+$/, '')
      : Array.isArray(rawOrigin) && typeof rawOrigin[0] === 'string'
        ? rawOrigin[0].trim().replace(/\/+$/, '')
        : '';
  const allowOrigin =
    originStr.length > 0 &&
    (ROOTS_ALLOWED_CORS_ORIGINS.has(originStr) ||
      originStr === getRootsHipHopOrigin() ||
      originStr === getRootsAppStoreOrigin())
      ? originStr
      : '*';
  res.setHeader('Access-Control-Allow-Origin', allowOrigin);
  if (allowOrigin !== '*') {
    res.setHeader('Vary', 'Origin');
  }
  res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
  res.setHeader('Cache-Control', 'no-store');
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

function findForbiddenPiiKey(obj: unknown, depth: number = 0): string | null {
  if (depth > 5 || obj === null || obj === undefined) return null;
  if (Array.isArray(obj)) {
    for (const item of obj) {
      const hit = findForbiddenPiiKey(item, depth + 1);
      if (hit !== null) return hit;
    }
    return null;
  }
  const rec = asRecord(obj);
  if (rec === null) return null;
  for (const [k, v] of Object.entries(rec)) {
    if (FORBIDDEN_PII_KEYS.has(k.toLowerCase())) {
      return k;
    }
    const nested = findForbiddenPiiKey(v, depth + 1);
    if (nested !== null) return nested;
  }
  return null;
}

function isSafeHttpsUrl(value: unknown, maxLen: number): value is string {
  return (
    typeof value === 'string' &&
    value.trim().length > 0 &&
    value.trim().length <= maxLen &&
    value.trim().startsWith('https://')
  );
}

function validateAndSanitizeStops(
  rawStops: unknown,
  required: boolean,
): { ok: true; stops: RootsTrailStop[] } | { ok: false; error: string } {
  if (!Array.isArray(rawStops)) {
    if (!required && (rawStops === undefined || rawStops === null)) {
      return { ok: true, stops: [] };
    }
    return { ok: false, error: 'stops must be an array.' };
  }
  if (required && rawStops.length === 0) {
    return { ok: false, error: 'At least 1 stop is required.' };
  }
  if (rawStops.length > MAX_TRAIL_STOPS) {
    return { ok: false, error: `A maximum of ${MAX_TRAIL_STOPS} stops is allowed.` };
  }

  const sanitized: RootsTrailStop[] = [];
  for (let i = 0; i < rawStops.length; i++) {
    const rec = asRecord(rawStops[i]);
    if (rec === null) {
      return { ok: false, error: `stops[${i}] must be an object.` };
    }
    const mbid = typeof rec['mbid'] === 'string' ? rec['mbid'].trim() : '';
    const name = typeof rec['name'] === 'string' ? scrubFreeTextPii(rec['name']) : '';
    if (!MBID_OR_ID_PATTERN.test(mbid)) {
      return { ok: false, error: `stops[${i}].mbid is invalid.` };
    }
    if (name.length === 0 || name.length > 120) {
      return { ok: false, error: `stops[${i}].name must be 1-120 characters.` };
    }

    let year: number | null = null;
    if (rec['year'] !== undefined && rec['year'] !== null) {
      if (
        typeof rec['year'] !== 'number' ||
        !Number.isInteger(rec['year']) ||
        rec['year'] < MIN_MUSIC_YEAR ||
        rec['year'] > CURRENT_OR_FUTURE_MAX_YEAR
      ) {
        return { ok: false, error: `stops[${i}].year is out of valid range.` };
      }
      year = rec['year'];
    }

    let edgeTypeFromPrev: string | null = null;
    if (rec['edgeTypeFromPrev'] !== undefined && rec['edgeTypeFromPrev'] !== null) {
      if (
        typeof rec['edgeTypeFromPrev'] !== 'string' ||
        !ALLOWED_EDGE_TYPES.has(rec['edgeTypeFromPrev'].trim())
      ) {
        return { ok: false, error: `stops[${i}].edgeTypeFromPrev is invalid.` };
      }
      edgeTypeFromPrev = rec['edgeTypeFromPrev'].trim();
    }

    for (const urlField of ['previewUrl', 'storeUrl', 'artworkUrl', 'thumbUrl'] as const) {
      const val = rec[urlField];
      if (val !== undefined && val !== null && val !== '' && !isSafeHttpsUrl(val, 2000)) {
        return { ok: false, error: `stops[${i}].${urlField} must be an https:// URL.` };
      }
    }

    const rawProvider = typeof rec['provider'] === 'string' ? rec['provider'].trim() : 'itunes';
    if (rawProvider !== 'itunes' && rawProvider !== 'deezer' && rawProvider !== 'indie_track') {
      return { ok: false, error: `stops[${i}].provider is invalid.` };
    }

    const trackId =
      typeof rec['trackId'] === 'string' && rec['trackId'].trim().length > 0
        ? rec['trackId'].trim().slice(0, 120)
        : null;
    const trackTitle =
      typeof rec['trackTitle'] === 'string' && rec['trackTitle'].trim().length > 0
        ? scrubFreeTextPii(rec['trackTitle']).slice(0, 160)
        : null;
    const isrc =
      typeof rec['isrc'] === 'string' && rec['isrc'].trim().length > 0
        ? rec['isrc'].trim().toUpperCase().slice(0, 16)
        : null;
    const note =
      typeof rec['note'] === 'string' && rec['note'].trim().length > 0
        ? scrubFreeTextPii(rec['note']).slice(0, 240)
        : null;

    sanitized.push({
      mbid,
      name,
      year,
      edgeTypeFromPrev,
      trackId,
      trackTitle,
      previewUrl: isSafeHttpsUrl(rec['previewUrl'], 2000) ? rec['previewUrl'].trim() : null,
      storeUrl: isSafeHttpsUrl(rec['storeUrl'], 2000) ? rec['storeUrl'].trim() : null,
      artworkUrl: isSafeHttpsUrl(rec['artworkUrl'], 2000) ? rec['artworkUrl'].trim() : null,
      provider: rawProvider,
      isrc,
      note,
      thumbUrl: isSafeHttpsUrl(rec['thumbUrl'], 2000) ? rec['thumbUrl'].trim() : null,
    });
  }

  return { ok: true, stops: sanitized };
}

function validateAndSanitizeSlices(
  rawSlices: unknown,
): { ok: true; slices: RootsDnaSlice[] } | { ok: false; error: string } {
  if (!Array.isArray(rawSlices) || rawSlices.length === 0 || rawSlices.length > MAX_DNA_SLICES) {
    return {
      ok: false,
      error: `slices must contain between 1 and ${MAX_DNA_SLICES} entries.`,
    };
  }
  const slices: RootsDnaSlice[] = [];
  let sum = 0;
  for (let i = 0; i < rawSlices.length; i++) {
    const rec = asRecord(rawSlices[i]);
    if (rec === null) {
      return { ok: false, error: `slices[${i}] must be an object.` };
    }
    const label = typeof rec['label'] === 'string' ? scrubFreeTextPii(rec['label']) : '';
    const percent = rec['percent'];
    if (label.length === 0 || label.length > 80) {
      return { ok: false, error: `slices[${i}].label must be 1-80 characters.` };
    }
    if (typeof percent !== 'number' || !Number.isFinite(percent) || percent <= 0 || percent > 100) {
      return { ok: false, error: `slices[${i}].percent must be between 1 and 100.` };
    }
    const originRegion =
      typeof rec['originRegion'] === 'string' && rec['originRegion'].trim().length > 0
        ? scrubFreeTextPii(rec['originRegion']).slice(0, 80)
        : undefined;
    sum += percent;
    slices.push({ label, percent: Math.round(percent * 10) / 10, originRegion });
  }
  if (sum <= 0 || sum > 105) {
    return { ok: false, error: 'slices percentages sum is out of bounds.' };
  }
  return { ok: true, slices };
}

export interface RunCreateRootsTrailDeps {
  db: FirebaseFirestore.Firestore;
  req: RootsJsonRequestLike;
  res: RootsJsonResponseLike;
  now?: Date;
}

export async function runCreateRootsTrail(deps: RunCreateRootsTrailDeps): Promise<void> {
  const { db, req, res } = deps;
  const now = deps.now ?? new Date();
  const hiphopOrigin = getRootsHipHopOrigin();
  setTrailCorsHeaders(req, res);

  if (req.method === 'OPTIONS') {
    res.status(204).send('');
    return;
  }
  if (req.method !== 'POST') {
    res.status(405).json({ error: 'Method Not Allowed' });
    return;
  }

  const body = parseJsonBody(req.body);
  if (body === null) {
    res.status(400).json({ error: 'Invalid JSON request body.' });
    return;
  }

  const piiKey = findForbiddenPiiKey(body);
  if (piiKey !== null) {
    res.status(400).json({ error: `PII field "${piiKey}" is not permitted on public Roots shares.` });
    return;
  }

  const rawKind =
    typeof body['kind'] === 'string'
      ? body['kind'].trim().toLowerCase()
      : 'trail';
  if (rawKind !== 'trail' && rawKind !== 'dna') {
    res.status(400).json({ error: 'kind must be "trail" or "dna".' });
    return;
  }
  const kind: RootsCardKind = rawKind;

  const guestIdRaw = typeof body['guestId'] === 'string' ? body['guestId'].trim() : '';
  const creatorHash =
    guestIdRaw.length > 0
      ? crypto.createHash('sha256').update(guestIdRaw).digest('hex').slice(0, 16)
      : null;
  const isPublic = body['isPublic'] === false ? false : true;

  if (kind === 'dna') {
    const slicesCheck = validateAndSanitizeSlices(body['slices']);
    if (!slicesCheck.ok) {
      res.status(400).json({ error: slicesCheck.error });
      return;
    }
    const stopsCheck = validateAndSanitizeStops(body['stops'], false);
    if (!stopsCheck.ok) {
      res.status(400).json({ error: stopsCheck.error });
      return;
    }
    const rawTitle = typeof body['title'] === 'string' ? scrubFreeTextPii(body['title']) : '';
    if (rawTitle.length > 160) {
      res.status(400).json({ error: 'title must be <= 160 characters.' });
      return;
    }
    const title = rawTitle.length > 0 ? rawTitle : 'Sonic DNA Passport';

    const earliestRootName =
      typeof body['earliestRootName'] === 'string'
        ? scrubFreeTextPii(body['earliestRootName']).slice(0, 120)
        : stopsCheck.stops[0]?.name ?? '';
    if (earliestRootName.length === 0) {
      res.status(400).json({ error: 'earliestRootName is required for Sonic DNA.' });
      return;
    }

    let earliestRootYear: number | null = null;
    if (body['earliestRootYear'] !== undefined && body['earliestRootYear'] !== null) {
      if (
        typeof body['earliestRootYear'] !== 'number' ||
        !Number.isInteger(body['earliestRootYear']) ||
        body['earliestRootYear'] < MIN_MUSIC_YEAR ||
        body['earliestRootYear'] > CURRENT_OR_FUTURE_MAX_YEAR
      ) {
        res.status(400).json({ error: 'earliestRootYear is out of valid range.' });
        return;
      }
      earliestRootYear = body['earliestRootYear'];
    }

    const primaryRegion =
      typeof body['primaryRegion'] === 'string' && body['primaryRegion'].trim().length > 0
        ? scrubFreeTextPii(body['primaryRegion']).slice(0, 100)
        : 'United States';
    const artistCount =
      typeof body['artistCount'] === 'number' &&
      Number.isInteger(body['artistCount']) &&
      body['artistCount'] >= 1 &&
      body['artistCount'] <= 500
        ? body['artistCount']
        : Math.max(stopsCheck.stops.length, slicesCheck.slices.length);
    const summaryLine =
      typeof body['summaryLine'] === 'string' && body['summaryLine'].trim().length > 0
        ? scrubFreeTextPii(body['summaryLine']).slice(0, 240)
        : formatDnaSummaryLine(slicesCheck.slices);

    const id = `dna_${now.getTime().toString(36)}_${crypto.randomBytes(4).toString('hex')}`;
    await db.collection('roots_dna').doc(id).set({
      id,
      slug: id,
      isPublic,
      isEditorial: false,
      creatorHash,
      title,
      slices: slicesCheck.slices,
      earliestRootName,
      earliestRootYear,
      primaryRegion,
      artistCount,
      summaryLine,
      stops: stopsCheck.stops,
      shareCount: 0,
      createdAt: now,
      updatedAt: now,
    });

    res.status(201).json({
      ok: true,
      id,
      kind: 'dna',
      shareUrl: `${hiphopOrigin}/r/dna/${id}`,
      ogImageUrl: `${hiphopOrigin}/api/og/roots/dna/${id}.png`,
    });
    return;
  }

  // kind === 'trail'
  const rawTitle = typeof body['title'] === 'string' ? scrubFreeTextPii(body['title']) : '';
  if (rawTitle.length === 0 || rawTitle.length > 160) {
    res.status(400).json({ error: 'title must be 1-160 characters.' });
    return;
  }

  const description =
    typeof body['description'] === 'string' && body['description'].trim().length > 0
      ? scrubFreeTextPii(body['description']).slice(0, 600)
      : null;
  if (typeof body['description'] === 'string' && body['description'].length > 600) {
    res.status(400).json({ error: 'description must be <= 600 characters.' });
    return;
  }

  const stopsCheck = validateAndSanitizeStops(body['stops'], true);
  if (!stopsCheck.ok) {
    res.status(400).json({ error: stopsCheck.error });
    return;
  }

  const years = stopsCheck.stops.map((s) => s.year).filter((y): y is number => y !== null);
  const derivedEra =
    years.length >= 2
      ? `${Math.min(...years)} - ${Math.max(...years)}`
      : years.length === 1
        ? `${years[0]}`
        : null;
  const eraSpan =
    typeof body['eraSpan'] === 'string' && body['eraSpan'].trim().length > 0
      ? scrubFreeTextPii(body['eraSpan']).slice(0, 40)
      : derivedEra;

  const trackCount = stopsCheck.stops.filter(
    (s) => s.previewUrl !== null || s.trackId !== null,
  ).length;
  const id = `tr_${now.getTime().toString(36)}_${crypto.randomBytes(4).toString('hex')}`;

  await db.collection('roots_trails').doc(id).set({
    id,
    slug: id,
    isPublic,
    isEditorial: false,
    creatorHash,
    title: rawTitle,
    description,
    eraSpan,
    stops: stopsCheck.stops,
    stopCount: stopsCheck.stops.length,
    trackCount,
    shareCount: 0,
    likeCount: 0,
    createdAt: now,
    updatedAt: now,
  });

  res.status(201).json({
    ok: true,
    id,
    kind: 'trail',
    shareUrl: `${hiphopOrigin}/trail/${id}`,
    ogImageUrl: `${hiphopOrigin}/api/og/roots/trail/${id}.png`,
  });
}
