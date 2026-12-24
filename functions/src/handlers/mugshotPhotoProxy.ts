/**
 * Secure, allowlisted HTTPS Media & Mugshot Photo Proxy (`mugshotPhotoProxy`).
 *
 * Supports three SSRF-safe modes:
 *  1. `?url=<https://...>` — proxies allowlisted official `.gov`, INTERPOL,
 *     county sheriff, JailBase, Wikimedia Commons (`upload.wikimedia.org`,
 *     `commons.wikimedia.org`), and Apple Music/iTunes (`*.mzstatic.com`)
 *     image URLs with browser-compatible headers, Content-Type normalization,
 *     FBI scale fallback, CORS, and 24h caching.
 *  2. `?leeBookingId=<digits>` — fetches a single Lee County Sheriff's Office (FL)
 *     booking JSON record from `sheriffleefl.org/public-api/bookings/<id>` and
 *     streams its official base64 JPEG mugshot as binary `image/jpeg`.
 *  3. `?txDpsPage=<StillWantedDetails|FugitiveDetails|SexOffenderDetails>&txDpsId=<digits>`
 *     — fetches the official Texas DPS Most Wanted detail page from `dps.texas.gov`
 *     and streams its embedded base64 JPEG mugshot as binary `image/jpeg`.
 */
export interface BinaryResponseLike {
  readonly ok: boolean;
  readonly status: number;
  readonly headers: { get(name: string): string | null };
  arrayBuffer(): Promise<ArrayBuffer>;
}

export type BinaryFetcher = (
  url: string,
  init?: { headers?: Record<string, string> },
) => Promise<BinaryResponseLike>;

const defaultBinaryFetcher: BinaryFetcher = (url, init) =>
  fetch(url, {
    method: 'GET',
    headers: init?.headers,
    signal: AbortSignal.timeout(6_000),
  });

const MAX_IMAGE_BYTES = 5 * 1024 * 1024; // 5 MiB

const CHROME_USER_AGENT =
  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';
const APP_USER_AGENT = 'CrimeMapsCivicSafety/1.0 (+https://crimemaps-515702.web.app)';

const ALLOWED_TX_DPS_PAGES: ReadonlySet<string> = new Set([
  'StillWantedDetails',
  'FugitiveDetails',
  'SexOffenderDetails',
]);

export const EXACT_ALLOWED_MUGSHOT_HOSTS: ReadonlySet<string> = new Set([
  'www.fbi.gov',
  'fbi.gov',
  'oklahoma.gov',
  'www.oklahoma.gov',
  'www.dps.texas.gov',
  'dps.texas.gov',
  'www.tn.gov',
  'tn.gov',
  'www.usmarshals.gov',
  'usmarshals.gov',
  'ws-public.interpol.int',
  'www.interpol.int',
  'jailbase.com',
  'www.jailbase.com',
  'imgstore.jailbase.com',
  'www.sheriffleefl.org',
  'sheriffleefl.org',
  'www.ccsheriff.net',
  'ccsheriff.net',
  'www.memphismostwanted.org',
  'memphismostwanted.org',
  'upload.wikimedia.org',
  'commons.wikimedia.org',
  'thumb.wikimedia.org',
  'is1-ssl.mzstatic.com',
  'is2-ssl.mzstatic.com',
  'is3-ssl.mzstatic.com',
  'is4-ssl.mzstatic.com',
  'is5-ssl.mzstatic.com',
  'cdn-images.dzcdn.net',
  'e-cdns-images.dzcdn.net',
]);

/**
 * Validates that [rawUrl] is an HTTPS URL pointing strictly to an allowlisted
 * official government, sheriff, INTERPOL, JailBase, Wikimedia Commons, or
 * Apple Music/iTunes (`*.mzstatic.com`) image host (SSRF-safe).
 */
export function isAllowedMugshotImageUrl(rawUrl: string): boolean {
  let parsed: URL;
  try {
    parsed = new URL(rawUrl);
  } catch {
    return false;
  }
  if (parsed.protocol !== 'https:') return false;
  if (parsed.username.length > 0 || parsed.password.length > 0) return false;

  const host = parsed.hostname.toLowerCase();
  if (
    host === 'localhost' ||
    host.endsWith('.local') ||
    host.endsWith('.internal') ||
    /^\d{1,3}(\.\d{1,3}){3}$/.test(host) ||
    host.includes(':')
  ) {
    return false;
  }

  if (EXACT_ALLOWED_MUGSHOT_HOSTS.has(host)) return true;
  if (host.endsWith('.gov')) return true;
  if (host.endsWith('.jailbase.com')) return true;
  if (host.endsWith('.mzstatic.com') && host.length > '.mzstatic.com'.length) return true;
  if (host.startsWith('jailbase') && host.endsWith('.s3.amazonaws.com')) return true;
  return false;
}

/** Detects image MIME type from binary magic bytes when headers are missing or generic. */
function detectImageMimeType(buf: Buffer): string | null {
  if (buf.byteLength < 12) return null;
  // JPEG: FF D8 FF
  if (buf[0] === 0xff && buf[1] === 0xd8 && buf[2] === 0xff) return 'image/jpeg';
  // PNG: 89 50 4E 47 0D 0A 1A 0A
  if (buf[0] === 0x89 && buf[1] === 0x50 && buf[2] === 0x4e && buf[3] === 0x47) return 'image/png';
  // WebP: RIFF....WEBP
  if (
    buf[0] === 0x52 &&
    buf[1] === 0x49 &&
    buf[2] === 0x46 &&
    buf[3] === 0x46 &&
    buf[8] === 0x57 &&
    buf[9] === 0x45 &&
    buf[10] === 0x42 &&
    buf[11] === 0x50
  ) {
    return 'image/webp';
  }
  // GIF: GIF8
  if (buf[0] === 0x47 && buf[1] === 0x49 && buf[2] === 0x46 && buf[3] === 0x38) return 'image/gif';
  return null;
}

function normalizeImageContentType(rawHeader: string | null, buf: Buffer): string | null {
  const sniffed = detectImageMimeType(buf);
  const raw = (rawHeader ?? '').split(';')[0].trim().toLowerCase();

  if (raw === 'image/jpg') return 'image/jpeg';
  if (raw === 'image/svg+xml') {
    // Reject active XML/SVG payloads unless binary magic bytes prove a raster image.
    return sniffed;
  }
  if (raw.startsWith('image/')) {
    // Trust magic bytes if header claims SVG/HTML/etc. isn't binary, or keep valid raster MIME.
    return sniffed ?? raw;
  }
  // Some county servers send `application/octet-stream` for valid JPEG/PNG files.
  if (sniffed !== null) return sniffed;
  return null;
}

function buildCandidateUrls(targetUrl: string): string[] {
  const urls = [targetUrl];
  // FBI Plone image scale fallback: if `/@@images/image/large` fails, try `/thumb` & `/preview`.
  if (targetUrl.startsWith('https://www.fbi.gov/') && targetUrl.includes('/@@images/image/')) {
    const base = targetUrl.replace(/\/@@images\/image\/[^/?#]+$/, '/@@images/image/');
    for (const variant of ['thumb', 'preview', 'large']) {
      const candidate = `${base}${variant}`;
      if (!urls.includes(candidate)) urls.push(candidate);
    }
  }
  return urls;
}

function sendCachedImage(res: ProxyResponseLike, contentType: string, buf: Buffer): void {
  res.setHeader('Content-Type', contentType);
  res.setHeader('Cache-Control', 'public, max-age=86400, s-maxage=86400');
  res.status(200).send(buf);
}

async function handleLeeBookingPhoto(
  leeBookingId: string,
  fetcher: BinaryFetcher,
  res: ProxyResponseLike,
): Promise<void> {
  if (!/^\d{1,12}$/.test(leeBookingId)) {
    res.status(400).send('Invalid leeBookingId parameter.');
    return;
  }
  const upstreamUrl = `https://www.sheriffleefl.org/public-api/bookings/${leeBookingId}`;
  try {
    const upstream = await fetcher(upstreamUrl, {
      headers: {
        Accept: 'application/json',
        'User-Agent': APP_USER_AGENT,
      },
    });
    if (!upstream.ok) {
      res.status(upstream.status >= 400 && upstream.status < 600 ? upstream.status : 502).send(
        'Lee County booking photo unavailable.',
      );
      return;
    }
    const rawText = Buffer.from(await upstream.arrayBuffer()).toString('utf8');
    const parsed = JSON.parse(rawText) as Record<string, unknown>;
    const rawImage = typeof parsed['image'] === 'string' ? parsed['image'].trim() : '';
    if (rawImage.length === 0) {
      res.status(404).send('No mugshot image for booking.');
      return;
    }
    const base64Body = rawImage.replace(/^data:image\/[a-zA-Z0-9+.-]+;base64,/i, '').replace(/\s+/g, '');
    const buf = Buffer.from(base64Body, 'base64');
    if (buf.byteLength === 0 || buf.byteLength > MAX_IMAGE_BYTES) {
      res.status(502).send('Lee County image size out of allowed bounds.');
      return;
    }
    const mime = detectImageMimeType(buf) ?? 'image/jpeg';
    sendCachedImage(res, mime, buf);
  } catch {
    res.status(504).send('Upstream Lee County booking photo request failed.');
  }
}

async function handleTxDpsPhoto(
  txDpsPage: string,
  txDpsId: string,
  fetcher: BinaryFetcher,
  res: ProxyResponseLike,
): Promise<void> {
  if (!ALLOWED_TX_DPS_PAGES.has(txDpsPage) || !/^\d{1,8}$/.test(txDpsId)) {
    res.status(400).send('Invalid Texas DPS photo parameters.');
    return;
  }
  const upstreamUrl = `https://www.dps.texas.gov/Texas10MostWanted/MostWanted/${txDpsPage}?id=${txDpsId}`;
  try {
    const upstream = await fetcher(upstreamUrl, {
      headers: {
        Accept: 'text/html,application/xhtml+xml,*/*;q=0.8',
        'Accept-Language': 'en-US,en;q=0.9',
        'User-Agent': CHROME_USER_AGENT,
      },
    });
    if (!upstream.ok) {
      res.status(upstream.status >= 400 && upstream.status < 600 ? upstream.status : 502).send(
        'Texas DPS mugshot page unavailable.',
      );
      return;
    }
    const html = Buffer.from(await upstream.arrayBuffer()).toString('utf8');
    const match = /data:image\/(jpeg|jpg|png|webp);base64,([A-Za-z0-9+/=\s]+)/i.exec(html);
    if (match === null) {
      res.status(404).send('No mugshot image found on Texas DPS record.');
      return;
    }
    const base64Body = match[2].replace(/\s+/g, '');
    const buf = Buffer.from(base64Body, 'base64');
    if (buf.byteLength === 0 || buf.byteLength > MAX_IMAGE_BYTES) {
      res.status(502).send('Texas DPS image size out of allowed bounds.');
      return;
    }
    const mime = detectImageMimeType(buf) ?? 'image/jpeg';
    sendCachedImage(res, mime, buf);
  } catch {
    res.status(504).send('Upstream Texas DPS mugshot request failed.');
  }
}

export interface ProxyRequestLike {
  method: string;
  query: Record<string, unknown>;
}

export interface ProxyResponseLike {
  status(code: number): ProxyResponseLike;
  setHeader(name: string, value: string): void;
  send(body: Buffer | string): void;
  end(): void;
}

export interface MugshotProxyDeps {
  req: ProxyRequestLike;
  res: ProxyResponseLike;
  fetcher?: BinaryFetcher;
}

export async function runMugshotPhotoProxy(deps: MugshotProxyDeps): Promise<void> {
  const { req, res } = deps;
  const fetcher = deps.fetcher ?? defaultBinaryFetcher;

  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, OPTIONS');
  res.setHeader('Cross-Origin-Resource-Policy', 'cross-origin');

  if (req.method === 'OPTIONS') {
    res.status(204).end();
    return;
  }
  if (req.method !== 'GET') {
    res.status(405).send('Method Not Allowed');
    return;
  }

  // Mode 1: Lee County FL Sheriff base64 JPEG -> binary JPEG endpoint.
  const rawLeeId = req.query['leeBookingId'];
  if (typeof rawLeeId === 'string' && rawLeeId.trim().length > 0) {
    await handleLeeBookingPhoto(rawLeeId.trim(), fetcher, res);
    return;
  }

  // Mode 2: Texas DPS Most Wanted embedded base64 JPEG -> binary JPEG endpoint.
  const rawTxPage = req.query['txDpsPage'];
  const rawTxId = req.query['txDpsId'];
  if (typeof rawTxId === 'string' && rawTxId.trim().length > 0) {
    const page = typeof rawTxPage === 'string' && rawTxPage.trim().length > 0
      ? rawTxPage.trim()
      : 'StillWantedDetails';
    await handleTxDpsPhoto(page, rawTxId.trim(), fetcher, res);
    return;
  }

  // Mode 3: Allowlisted HTTPS image URL proxy.
  const rawParam = req.query['url'];
  const targetUrl = typeof rawParam === 'string' ? rawParam.trim() : '';
  if (targetUrl.length === 0 || !isAllowedMugshotImageUrl(targetUrl)) {
    res.status(400).send('Invalid or disallowed image URL.');
    return;
  }

  const parsedTarget = new URL(targetUrl);
  // Official app User-Agent FIRST: fbi.gov, oklahoma.gov, interpol.int, and
  // sheriffleefl.org answer in ~200ms without Akamai browser-UA tarpitting.
  const headerProfiles: readonly Record<string, string>[] = [
    {
      Accept: 'image/avif,image/webp,image/apng,image/jpeg,image/png,image/*,*/*;q=0.8',
      'User-Agent': APP_USER_AGENT,
    },
    {
      Accept: 'image/jpeg,image/png,image/webp,image/*,*/*;q=0.8',
      'Accept-Language': 'en-US,en;q=0.9',
      Referer: `${parsedTarget.origin}/`,
      'User-Agent': CHROME_USER_AGENT,
    },
    {
      Accept: '*/*',
      'User-Agent': CHROME_USER_AGENT,
    },
  ];

  const candidateUrls = buildCandidateUrls(targetUrl);
  let lastStatus = 502;

  for (const candidateUrl of candidateUrls) {
    for (const headers of headerProfiles) {
      try {
        const upstream = await fetcher(candidateUrl, { headers });
        lastStatus = upstream.status;
        if (!upstream.ok) {
          if (upstream.status === 404) break;
          continue;
        }

        const buf = Buffer.from(await upstream.arrayBuffer());
        if (buf.byteLength === 0 || buf.byteLength > MAX_IMAGE_BYTES) {
          lastStatus = 502;
          continue;
        }

        const contentType = normalizeImageContentType(upstream.headers.get('content-type'), buf);
        if (contentType === null) {
          lastStatus = 415;
          continue;
        }

        sendCachedImage(res, contentType, buf);
        return;
      } catch {
        lastStatus = 504;
      }
    }
  }

  res.status(lastStatus >= 400 && lastStatus < 600 ? lastStatus : 502).send('Upstream image unavailable.');
}
