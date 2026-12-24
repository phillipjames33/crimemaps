/**
 * Scheduled crime feed ingestion logic (`ingestCrimeFeeds`).
 */
import { GeoPoint } from 'firebase-admin/firestore';
import { CrimeFeedAdapter } from '../adapters/crimeFeedAdapter';
import { createTenCityCrimeAdapters } from '../adapters/tenCityBookingAdapters';
import {
  Incident,
  IncidentCategory,
  IncidentSeverity,
  RawCrimeRecord,
} from '../types';
import { buildCompliantOffender } from '../utils/compliance';
import { computeBookingExpiry, deterministicId, encodeGeohash, isValidCoordinate, slugify } from '../utils/geohash';
import { HttpFetcher } from '../utils/json';

export interface LoggerLike {
  info(message: string, meta?: Record<string, unknown>): void;
  warn(message: string, meta?: Record<string, unknown>): void;
  error(message: string, meta?: Record<string, unknown>): void;
}

export function classifyIncidentCategory(title: string, description?: string): IncidentCategory {
  const text = `${title} ${description ?? ''}`.toLowerCase();
  if (/(homicide|murder|shooting|assault|robbery|battery|kidnap|arson|weapon|stabbing|rape|carjack)/.test(text)) {
    return 'violent';
  }
  if (/(dui|dwi|traffic|hit and run|reckless driving|speeding|suspended license)/.test(text)) {
    return 'trafficDui';
  }
  if (/(burglary|theft|larceny|shoplifting|entering auto|vandalism|trespass|fraud|stolen)/.test(text)) {
    return 'property';
  }
  return 'other';
}

export function classifyIncidentSeverity(
  title: string,
  category: IncidentCategory,
  description?: string,
): IncidentSeverity {
  const text = `${title} ${description ?? ''}`.toLowerCase();
  if (/(homicide|murder|shooting|fatal|kidnap|armed robbery|deadly weapon)/.test(text)) {
    return 'critical';
  }
  if (category === 'violent' || /(aggravated|arson|carjack|felony|burglary)/.test(text)) {
    return 'high';
  }
  if (category === 'property' || category === 'trafficDui') {
    return 'medium';
  }
  return 'low';
}

export interface NormalizedIncidentDoc extends Omit<Incident, 'geo'> {
  geo: Incident['geo'] & { geopoint: GeoPoint };
}

/**
 * Normalizes a raw crime record into a compliance-enforced Incident document.
 * Returns `null` if coordinates are missing or invalid.
 */
export function normalizeCrimeRecord(
  raw: RawCrimeRecord,
  now: Date = new Date(),
): NormalizedIncidentDoc | null {
  if (
    raw.latitude === null ||
    raw.longitude === null ||
    !isValidCoordinate(raw.latitude, raw.longitude)
  ) {
    return null;
  }

  const category = raw.category ?? classifyIncidentCategory(raw.title, raw.description);
  const severity = raw.severity ?? classifyIncidentSeverity(raw.title, category, raw.description);
  const geohash = encodeGeohash(raw.latitude, raw.longitude);
  const citySlug = slugify(raw.citySlug ?? raw.cityName);
  const stateCode = raw.stateCode.trim().toUpperCase();
  const id = deterministicId('inc', raw.provider, raw.externalId);

  const allegedOffender =
    raw.booking !== undefined && raw.booking !== null
      ? buildCompliantOffender(raw.booking)
      : null;

  const expireAt =
    raw.booking !== undefined && raw.booking !== null
      ? computeBookingExpiry(raw.booking.bookingDate)
      : null;

  const hasMugshot = Boolean(
    allegedOffender !== null &&
      !allegedOffender.redacted &&
      allegedOffender.bookingPhotoUrl !== null &&
      allegedOffender.bookingPhotoUrl.trim().length > 0,
  );

  return {
    id,
    title: raw.title.trim(),
    category,
    severity,
    address: raw.address.trim(),
    placeName: (raw.placeName ?? raw.address).trim(),
    placeType: (raw.placeType ?? 'street').trim(),
    geo: {
      latitude: raw.latitude,
      longitude: raw.longitude,
      geohash,
      geopoint: new GeoPoint(raw.latitude, raw.longitude),
    },
    citySlug,
    cityName: raw.cityName.trim(),
    stateCode,
    occurredAt: raw.occurredAt,
    streetViewUrl: raw.streetViewUrl ?? null,
    sourceAgency: raw.sourceAgency.trim(),
    allegedOffender,
    hasMugshot,
    expireAt,
    source: {
      provider: raw.provider,
      externalId: raw.externalId,
    },
    ingestedAt: now,
  };
}

export interface IngestCrimeFeedsDeps {
  db: FirebaseFirestore.Firestore;
  adapters: readonly CrimeFeedAdapter[];
  since: Date;
  now?: Date;
  logger?: LoggerLike;
  /** Maximum adapters fetched concurrently per batch (default: 6). */
  concurrency?: number;
  /** Per-adapter timeout in ms so slow upstreams never stall the 15-min sync (default: 8000). */
  perAdapterTimeoutMs?: number;
  /**
   * When true, appends any missing curated Top 10 Hip-Hop City arrest, booking,
   * and official mugshot adapters. When omitted, automatically attaches during
   * live production ingestion runs (`fbi_wanted_us` present in `adapters`).
   */
  includeTenCityAdapters?: boolean;
  /** Optional HTTP fetcher override for auto-attached 10-city adapters (unit testing). */
  tenCityFetcher?: HttpFetcher;
}

export interface CityIngestSummary {
  total: number;
  mugshots: number;
}

export interface IngestCrimeFeedsResult {
  fetched: number;
  written: number;
  skippedInvalidCoords: number;
  preservedRedactions: number;
  failedAdapters: string[];
  cityCounts?: Record<string, CityIngestSummary>;
}

const FIRESTORE_BATCH_LIMIT = 400;
const DEFAULT_ADAPTER_CONCURRENCY = 6;
const DEFAULT_ADAPTER_TIMEOUT_MS = 8_000;

function resolveEffectiveAdapters(
  deps: IngestCrimeFeedsDeps,
  now: Date,
): readonly CrimeFeedAdapter[] {
  const isLiveProdRun = deps.adapters.some((a) => a.id === 'fbi_wanted_us');
  const shouldAttachTenCity =
    deps.includeTenCityAdapters === true ||
    (deps.includeTenCityAdapters !== false && isLiveProdRun);

  if (!shouldAttachTenCity) return deps.adapters;

  const existingIds = new Set(deps.adapters.map((a) => a.id));
  const extras = createTenCityCrimeAdapters({
    fetcher: deps.tenCityFetcher,
    clock: () => now,
  }).filter((adapter) => !existingIds.has(adapter.id));

  return [...deps.adapters, ...extras];
}

async function fetchAdapterWithTimeout(
  adapter: CrimeFeedAdapter,
  since: Date,
  timeoutMs: number,
): Promise<RawCrimeRecord[]> {
  if (timeoutMs <= 0) {
    return adapter.fetchRecords(since);
  }
  let timer: ReturnType<typeof setTimeout> | undefined;
  try {
    return await Promise.race([
      adapter.fetchRecords(since),
      new Promise<never>((_resolve, reject) => {
        timer = setTimeout(() => {
          reject(new Error(`Adapter "${adapter.id}" timed out after ${timeoutMs}ms`));
        }, timeoutMs);
      }),
    ]);
  } finally {
    if (timer !== undefined) clearTimeout(timer);
  }
}

export async function runIngestCrimeFeeds(
  deps: IngestCrimeFeedsDeps,
): Promise<IngestCrimeFeedsResult> {
  const now = deps.now ?? new Date();
  const log = deps.logger ?? console;
  const adapters = resolveEffectiveAdapters(deps, now);
  const concurrency = Math.max(1, deps.concurrency ?? DEFAULT_ADAPTER_CONCURRENCY);
  const timeoutMs = deps.perAdapterTimeoutMs ?? DEFAULT_ADAPTER_TIMEOUT_MS;

  const byId = new Map<string, NormalizedIncidentDoc>();
  const failedAdapters: string[] = [];
  let fetched = 0;
  let skippedInvalidCoords = 0;

  for (let i = 0; i < adapters.length; i += concurrency) {
    const slice = adapters.slice(i, i + concurrency);
    const settled = await Promise.allSettled(
      slice.map(async (adapter) => ({
        adapterId: adapter.id,
        records: await fetchAdapterWithTimeout(adapter, deps.since, timeoutMs),
      })),
    );

    settled.forEach((result, index) => {
      const adapter = slice[index];
      if (result.status === 'rejected') {
        failedAdapters.push(adapter.id);
        log.error('Crime feed adapter failed', {
          adapterId: adapter.id,
          error: result.reason instanceof Error ? result.reason.message : String(result.reason),
        });
        return;
      }

      for (const raw of result.value.records) {
        fetched += 1;
        const normalized = normalizeCrimeRecord(raw, now);
        if (normalized === null) {
          skippedInvalidCoords += 1;
          continue;
        }
        byId.set(normalized.id, normalized);
      }
    });
  }

  const docs = Array.from(byId.values());
  let preservedRedactions = 0;
  const cityCounts: Record<string, CityIngestSummary> = {};

  for (let i = 0; i < docs.length; i += FIRESTORE_BATCH_LIMIT) {
    const chunk = docs.slice(i, i + FIRESTORE_BATCH_LIMIT);
    const refs = chunk.map((doc) => deps.db.collection('incidents').doc(doc.id));
    const tombstoneRefs = chunk.map((doc) => deps.db.collection('redacted_records').doc(doc.id));

    // Never undo an active mugshot/record redaction when re-ingesting feeds.
    const [existingSnaps, tombstoneSnaps] =
      refs.length > 0
        ? await Promise.all([deps.db.getAll(...refs), deps.db.getAll(...tombstoneRefs)])
        : [[], []];

    const existingById = new Map<string, FirebaseFirestore.DocumentData>();
    for (const snap of existingSnaps) {
      if (snap.exists) {
        const data = snap.data();
        if (data !== undefined) existingById.set(snap.id, data);
      }
    }
    const tombstonedIds = new Set<string>();
    for (const snap of tombstoneSnaps) {
      if (snap.exists) tombstonedIds.add(snap.id);
    }

    const batch = deps.db.batch();
    for (let idx = 0; idx < chunk.length; idx += 1) {
      const incident = chunk[idx];
      const existing = existingById.get(incident.id);
      const existingOffender = existing?.['allegedOffender'] as
        | { redacted?: boolean }
        | null
        | undefined;
      const isRedacted = existingOffender?.redacted === true || tombstonedIds.has(incident.id);

      const cityEntry = cityCounts[incident.citySlug] ?? { total: 0, mugshots: 0 };
      cityEntry.total += 1;

      if (isRedacted) {
        preservedRedactions += 1;
        const { allegedOffender: _omit, ...withoutOffender } = incident;
        if (existingOffender?.redacted === true) {
          batch.set(refs[idx], { ...withoutOffender, hasMugshot: false }, { merge: true });
        } else {
          // Tombstoned record whose original doc expired: never re-create PII or mugshot.
          batch.set(
            refs[idx],
            { ...withoutOffender, allegedOffender: null, expireAt: null, hasMugshot: false },
            { merge: true },
          );
        }
      } else {
        if (incident.hasMugshot === true) cityEntry.mugshots += 1;
        batch.set(refs[idx], incident, { merge: true });
      }

      cityCounts[incident.citySlug] = cityEntry;
    }
    await batch.commit();
  }

  log.info('ingestCrimeFeeds completed', {
    fetched,
    written: docs.length,
    skippedInvalidCoords,
    preservedRedactions,
    failedAdapters,
    cityCounts,
  });

  return {
    fetched,
    written: docs.length,
    skippedInvalidCoords,
    preservedRedactions,
    failedAdapters,
    cityCounts,
  };
}
