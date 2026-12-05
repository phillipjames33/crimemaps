/**
 * Secure, allowlisted HTTPS Mugshot Photo Proxy (`mugshotPhotoProxy`).
 *
 * Solves browser Web CORS (`Access-Control-Allow-Origin`) and strict User-Agent
 * rejections on official `.gov`, INTERPOL, and JailBase public mugshot URLs so
 * circular mugshot map pins and `AllegedOffenderCard` portraits render reliably
 * across Web, Android, and iOS.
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
    signal: AbortSignal.timeout(12_000),
  });

const MAX_IMAGE_BYTES = 5 * 1024 * 1024; // 5 MiB

const EXACT_ALLOWED_HOSTS: ReadonlySet<string> = new Set([
  'www.fbi.gov',
  'fbi.gov',
  'oklahoma.gov',
  'www.oklahoma.gov',
  'ws-public.interpol.int',
  'www.interpol.int',
  'jailbase.com',
  'www.jailbase.com',
  'imgstore.jailbase.com',
  'www.sheriffleefl.org',
  'sheriffleefl.org',
  'www.ccsheriff.net',
  'ccsheriff.net',
]);

/**
 * Validates that [rawUrl] is an HTTPS URL pointing strictly to an allowlisted
 * official government, INTERPOL, or JailBase image host (SSRF-safe).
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

  if (EXACT_ALLOWED_HOSTS.has(host)) return true;
  if (host.endsWith('.gov')) return true;
  if (host.endsWith('.jailbase.com')) return true;
  if (host.startsWith('jailbase') && host.endsWith('.s3.amazonaws.com')) return true;
  return false;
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

  const rawParam = req.query['url'];
  const targetUrl = typeof rawParam === 'string' ? rawParam.trim() : '';
  if (targetUrl.length === 0 || !isAllowedMugshotImageUrl(targetUrl)) {
    res.status(400).send('Invalid or disallowed image URL.');
    return;
  }

  // Try official app User-Agent first (works cleanly with fbi.gov & oklahoma.gov),
  // falling back to a standard browser User-Agent if an upstream CDN prefers it.
  const userAgents = [
    'CrimeMapsCivicSafety/1.0 (+https://crimemaps-515702.web.app)',
    'Mozilla/5.0 (compatible; CrimeMaps/1.0)',
  ];

  let lastStatus = 502;
  for (const ua of userAgents) {
    try {
      const upstream = await fetcher(targetUrl, {
        headers: {
          Accept: 'image/avif,image/webp,image/apng,image/jpeg,image/png,image/*,*/*;q=0.8',
          'User-Agent': ua,
        },
      });
      lastStatus = upstream.status;
      if (!upstream.ok) {
        if (upstream.status === 404) break;
        continue;
      }

      const contentType = (upstream.headers.get('content-type') ?? 'image/jpeg').split(';')[0].trim();
      if (!contentType.toLowerCase().startsWith('image/')) {
        res.status(415).send('Upstream response is not an image.');
        return;
      }

      const buf = Buffer.from(await upstream.arrayBuffer());
      if (buf.byteLength === 0 || buf.byteLength > MAX_IMAGE_BYTES) {
        res.status(502).send('Image size out of allowed bounds.');
        return;
      }

      res.setHeader('Content-Type', contentType);
      res.setHeader('Cache-Control', 'public, max-age=86400, s-maxage=86400');
      res.status(200).send(buf);
      return;
    } catch {
      lastStatus = 504;
    }
  }

  res.status(lastStatus >= 400 && lastStatus < 600 ? lastStatus : 502).send('Upstream image unavailable.');
}
