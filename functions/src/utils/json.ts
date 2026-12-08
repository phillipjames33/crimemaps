/**
 * Shared, dependency-free helpers for safely reading untyped JSON payloads
 * from third-party feeds without resorting to `any`.
 */

export type JsonRecord = Record<string, unknown>;

export function asRecord(value: unknown): JsonRecord | null {
  return typeof value === 'object' && value !== null && !Array.isArray(value)
    ? (value as JsonRecord)
    : null;
}

export function asArray(value: unknown): unknown[] {
  return Array.isArray(value) ? value : [];
}

/** Reads a top-level or dot-separated nested field (e.g. "geocoded_column.latitude" or "location.coordinates.1"). */
function readField(obj: JsonRecord, key: string): unknown {
  if (!key.includes('.')) return obj[key];
  let current: unknown = obj;
  for (const segment of key.split('.')) {
    if (Array.isArray(current)) {
      const idx = Number(segment);
      if (!Number.isInteger(idx) || idx < 0 || idx >= current.length) return undefined;
      current = current[idx];
      continue;
    }
    const rec = asRecord(current);
    if (rec === null) return undefined;
    current = rec[segment];
  }
  return current;
}

export function readString(obj: JsonRecord, key: string): string | null {
  const v = readField(obj, key);
  if (typeof v === 'string') return v.trim().length > 0 ? v.trim() : null;
  if (typeof v === 'number' && Number.isFinite(v)) return String(v);
  return null;
}

export function readNumber(obj: JsonRecord, key: string): number | null {
  const v = readField(obj, key);
  if (typeof v === 'number' && Number.isFinite(v)) return v;
  if (typeof v === 'string' && v.trim().length > 0) {
    const n = Number(v);
    return Number.isFinite(n) ? n : null;
  }
  return null;
}

export function readDate(obj: JsonRecord, key: string): Date | null {
  const v = readField(obj, key);
  if (typeof v === 'number' && Number.isFinite(v)) return new Date(v);
  if (typeof v === 'string' && v.trim().length > 0) {
    const d = new Date(v);
    return Number.isNaN(d.getTime()) ? null : d;
  }
  return null;
}

/** Minimal fetch abstraction so adapters are unit-testable without network. */
export interface HttpResponseLike {
  ok: boolean;
  status: number;
  json(): Promise<unknown>;
  text?(): Promise<string>;
}

export type HttpFetcher = (
  url: string,
  init?: { method?: string; headers?: Record<string, string>; body?: string },
) => Promise<HttpResponseLike>;

/** Default fetcher backed by the Node 22 global `fetch` with a 15s request timeout. */
export const defaultFetcher: HttpFetcher = async (url, init) => {
  const res = await fetch(url, {
    ...init,
    signal: AbortSignal.timeout(15000),
  });
  return {
    ok: res.ok,
    status: res.status,
    json: () => res.json() as Promise<unknown>,
    text: () => res.text(),
  };
};

export async function fetchJson(fetcher: HttpFetcher, url: string, headers?: Record<string, string>): Promise<unknown> {
  const res = await fetcher(url, headers === undefined ? undefined : { headers });
  if (!res.ok) {
    throw new Error(`HTTP ${res.status} fetching ${redactUrlSecrets(url)}`);
  }
  return res.json();
}

export async function fetchText(fetcher: HttpFetcher, url: string, headers?: Record<string, string>): Promise<string> {
  const res = await fetcher(url, headers === undefined ? undefined : { headers });
  if (!res.ok) {
    throw new Error(`HTTP ${res.status} fetching ${redactUrlSecrets(url)}`);
  }
  if (typeof res.text === 'function') {
    return res.text();
  }
  const fallback = await res.json();
  return typeof fallback === 'string' ? fallback : JSON.stringify(fallback);
}

/** Strips credential query params from URLs before logging. */
export function redactUrlSecrets(url: string): string {
  return url.replace(/([?&](?:key|token|api_key|apikey|\$\$app_token)=)[^&]*/gi, '$1REDACTED');
}
