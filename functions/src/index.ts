/**
 * Crime Maps — Firebase Cloud Functions v2 Entrypoint.
 *
 * Exports:
 *  - ingestCrimeFeeds       (onSchedule)
 *  - syncPublicCameras      (onSchedule)
 *  - onHighSeverityIncident (onDocumentCreated)
 *  - onTrackUploaded        (onObjectFinalized)
 *  - submitMugshotRemoval   (onCall — 100% free)
 *  - mugshotPhotoProxy      (onRequest — SSRF-safe allowlisted image proxy)
 *  - activateTrackBoost     (onCall — server-side artist boost persistence)
 *  - revenueCatWebhook      (onRequest — RevenueCat IAP & Pro entitlement webhook)
 *  - screenCoverImage       (onCall — pre-upload Cloud Vision SafeSearch no-nudity check)
 *  - renderPinPage          (onRequest — CAP Week 1 SSR Living Pin Micro-Shell)
 *  - renderPinOgImage       (onRequest — CAP Week 1 Dynamic 1200x630 PNG OG & QR Capsule)
 *  - submitLivePinAction    (onRequest — CAP Week 1 Zero-Login Guest Vote & Reply API)
 *  - logShareHop            (onRequest — CAP Week 1 Cross-Messenger Viral Attribution Logger)
 *  - renderRootsTrailPage   (onRequest — HipHop Family Tree AppDistro SSR Micro-Shell)
 *  - renderRootsCardImage   (onRequest — HipHop Family Tree Sonic DNA & Trail PNG Renderer)
 *  - createRootsTrail       (onRequest — HipHop Family Tree Shareable Trail & DNA Writer)
 *  - appDistroRegistry      (onRequest — AppDistro App Registry JSON API)
 *  - appDistroExecute       (onRequest — AppDistro Agent-Callable Action Executor & Receipt Writer)
 *  - appDistroSubmitApp     (onRequest — AppDistro Multi-App Developer Submission Portal API)
 *  - renderAppDistroReceipt (onRequest — AppDistro <50 KB Receipt Micro-Shell)
 *  - renderAppDistroOg      (onRequest — AppDistro 1200x630 Living Receipt PNG)
 */
import { getApp, getApps, initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { getMessaging } from 'firebase-admin/messaging';
import { getStorage } from 'firebase-admin/storage';
import * as logger from 'firebase-functions/logger';
import { defineBoolean, defineSecret, defineString } from 'firebase-functions/params';
import { onDocumentCreated } from 'firebase-functions/v2/firestore';
import { onCall, onRequest } from 'firebase-functions/v2/https';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { onObjectFinalized } from 'firebase-functions/v2/storage';
import {
  runAppDistroExecute,
  runAppDistroRegistry,
  runAppDistroSubmitApp,
  runRenderAppDistroOg,
  runRenderAppDistroReceipt,
} from './appdistro/appDistroHandlers';
import { createCameraFeedAdapters } from './adapters/cameraFeedAdapter';
import { createCrimeFeedAdapters } from './adapters/crimeFeedAdapter';
import { buildSeedTerritories, buildSeedTracks } from './data/mockSeed';
import { runIngestCrimeFeeds } from './handlers/ingestCrimeFeeds';
import { runMugshotPhotoProxy } from './handlers/mugshotPhotoProxy';
import { runHighSeverityIncident } from './handlers/onHighSeverityIncident';
import { runOnTrackUploaded, StorageQuarantineOps } from './handlers/onTrackUploaded';
import { runRenderPinOgImage } from './handlers/renderPinOgImage';
import { runRenderPinPage } from './handlers/renderPinPage';
import {
  runCreateRootsTrail,
  runRenderRootsCardImage,
  runRenderRootsTrailPage,
} from './handlers/rootsTrailAndDna';
import { runLogShareHop, runSubmitLivePinAction } from './handlers/submitLivePinAction';
import { runSubmitMugshotRemoval } from './handlers/submitMugshotRemoval';
import { runSyncPublicCameras } from './handlers/syncPublicCameras';
import { runActivateTrackBoost, runRevenueCatWebhook } from './services/boostService';
import {
  runScreenCoverImage,
  screenImageBytesWithVision,
} from './services/imageSafetyService';

function ensureAdminApp() {
  return getApps().length === 0 ? initializeApp() : getApp();
}

// ───────────── Runtime Params & Secret Manager Bindings ─────────────
const useMockDataParam = defineBoolean('USE_MOCK_DATA', { default: true });
const crimeFeedSourcesParam = defineString('CRIME_FEED_SOURCES', { default: '' });
const cameraFeedSourcesParam = defineString('CAMERA_FEED_SOURCES', { default: '' });

const spotCrimeApiKeySecret = defineSecret('SPOTCRIME_API_KEY');
const socrataAppTokenSecret = defineSecret('SOCRATA_APP_TOKEN');
const arcgisTokenSecret = defineSecret('ARCGIS_TOKEN');
const deflockApiKeySecret = defineSecret('DEFLOCK_API_KEY');
const jailBaseApiKeySecret = defineSecret('JAILBASE_API_KEY');
const revenueCatWebhookAuthSecret = defineSecret('REVENUECAT_WEBHOOK_AUTH');

function isUsableSecret(val: unknown): val is string {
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

function readSecretOrEnv(
  secret: ReturnType<typeof defineSecret>,
  envKey: string,
): string | undefined {
  try {
    const val = secret.value();
    if (isUsableSecret(val)) return val.trim();
  } catch {
    // Fallback to process.env in local emulator / test environments.
  }
  const envVal = process.env[envKey];
  return isUsableSecret(envVal) ? envVal.trim() : undefined;
}

function readOptionalEnvSecret(envKey: string): string | undefined {
  const envVal = process.env[envKey];
  return isUsableSecret(envVal) ? envVal.trim() : undefined;
}

const gcsQuarantineOps: StorageQuarantineOps = {
  async moveToQuarantine(bucketName: string, sourceName: string, destName: string): Promise<void> {
    const bucket = getStorage(ensureAdminApp()).bucket(bucketName);
    const sourceFile = bucket.file(sourceName);
    await sourceFile.copy(bucket.file(destName));
    await sourceFile.delete();
  },
  async downloadBytes(bucketName: string, sourceName: string): Promise<Buffer> {
    const bucket = getStorage(ensureAdminApp()).bucket(bucketName);
    const [buffer] = await bucket.file(sourceName).download();
    return buffer;
  },
};

// ───────────── 1. Scheduled Crime Feed Ingestion ─────────────
export const ingestCrimeFeeds = onSchedule(
  {
    schedule: 'every 15 minutes',
    region: 'us-central1',
    timeoutSeconds: 300,
    memory: '512MiB',
    secrets: [
      spotCrimeApiKeySecret,
      socrataAppTokenSecret,
      arcgisTokenSecret,
      jailBaseApiKeySecret,
    ],
  },
  async () => {
    const app = ensureAdminApp();
    const db = getFirestore(app);
    const now = new Date();
    // 14-day lookback captures municipal Socrata/ArcGIS portals with 3-10 day reporting lags;
    // deterministic IDs guarantee zero duplicates across overlapping runs.
    const since = new Date(now.getTime() - 14 * 24 * 60 * 60 * 1000);

    const adapters = createCrimeFeedAdapters({
      useMockData: useMockDataParam.value(),
      sourcesJson: crimeFeedSourcesParam.value(),
      secrets: {
        spotCrimeApiKey: readSecretOrEnv(spotCrimeApiKeySecret, 'SPOTCRIME_API_KEY'),
        socrataAppToken: readSecretOrEnv(socrataAppTokenSecret, 'SOCRATA_APP_TOKEN'),
        arcgisToken: readSecretOrEnv(arcgisTokenSecret, 'ARCGIS_TOKEN'),
        jailBaseApiKey: readSecretOrEnv(jailBaseApiKeySecret, 'JAILBASE_API_KEY'),
      },
      clock: () => now,
    });

    await runIngestCrimeFeeds({ db, adapters, since, now, logger });

    // Idempotent first-run bootstrap: ensure historical territories and baseline
    // royalty-free indie tracks exist in Firestore if those collections are empty.
    const [terrSnap, trackSnap] = await Promise.all([
      db.collection('territories').limit(1).get(),
      db.collection('tracks').limit(1).get(),
    ]);
    if (terrSnap.empty) {
      const batch = db.batch();
      for (const territory of buildSeedTerritories(now)) {
        batch.set(db.collection('territories').doc(territory.id), territory, { merge: true });
      }
      await batch.commit();
      logger.info('Bootstrapped baseline historical territories collection.');
    }
    if (trackSnap.empty) {
      const batch = db.batch();
      for (const track of buildSeedTracks(now)) {
        batch.set(db.collection('tracks').doc(track.id), track, { merge: true });
      }
      await batch.commit();
      logger.info('Bootstrapped baseline royalty-free indie tracks collection.');
    }
  },
);

// ───────────── 2. Scheduled Public Civic Camera Sync ─────────────
export const syncPublicCameras = onSchedule(
  {
    schedule: 'every 6 hours',
    region: 'us-central1',
    timeoutSeconds: 300,
    memory: '512MiB',
    secrets: [deflockApiKeySecret],
  },
  async () => {
    const app = ensureAdminApp();
    const db = getFirestore(app);
    const now = new Date();

    const adapters = createCameraFeedAdapters({
      useMockData: useMockDataParam.value(),
      sourcesJson: cameraFeedSourcesParam.value(),
      deflockApiKey: readSecretOrEnv(deflockApiKeySecret, 'DEFLOCK_API_KEY'),
    });

    await runSyncPublicCameras({ db, adapters, now, logger, interAdapterDelayMs: 1200 });
  },
);

// ───────────── 3. High-Severity Incident FCM Alerts ─────────────
export const onHighSeverityIncident = onDocumentCreated(
  {
    document: 'incidents/{incidentId}',
    region: 'us-central1',
  },
  async (event) => {
    const app = ensureAdminApp();
    const messaging = getMessaging(app);
    const incidentId = event.params.incidentId;
    const data = event.data?.data() as Record<string, unknown> | undefined;

    await runHighSeverityIncident({ incidentId, data, messaging, logger });
  },
);

// ───────────── 4. Indie Track Storage Validation ─────────────
export const onTrackUploaded = onObjectFinalized(
  {
    region: 'us-east1',
    memory: '256MiB',
  },
  async (event) => {
    const app = ensureAdminApp();
    const db = getFirestore(app);
    const data = event.data;

    await runOnTrackUploaded({
      object: {
        bucket: data.bucket,
        name: data.name,
        contentType: data.contentType,
        size: Number(data.size ?? 0),
        metadata: data.metadata,
      },
      db,
      storageOps: gcsQuarantineOps,
      imageSafetyScreener: (input) =>
        screenImageBytesWithVision({
          imageBytes: input.imageBytes,
          mimeType: input.mimeType,
          logger,
        }),
      now: new Date(),
      logger,
    });
  },
);

// ───────────── 5. Free Mugshot / Record Removal ─────────────
export const submitMugshotRemoval = onCall(
  {
    region: 'us-central1',
    cors: true,
  },
  async (request) => {
    const app = ensureAdminApp();
    const db = getFirestore(app);
    return runSubmitMugshotRemoval({
      db,
      data: request.data,
      requesterUid: request.auth?.uid ?? null,
      now: new Date(),
      logger,
    });
  },
);

// ───────────── 6. CORS-Safe Allowlisted Mugshot Photo Proxy ─────────────
export const mugshotPhotoProxy = onRequest(
  {
    region: 'us-central1',
    memory: '256MiB',
    timeoutSeconds: 30,
    cors: true,
  },
  async (req, res) => {
    await runMugshotPhotoProxy({
      req: {
        method: req.method,
        query: req.query as Record<string, unknown>,
      },
      res,
    });
  },
);

// ───────────── 7. Server-Side Artist Boost Activation ─────────────
export const activateTrackBoost = onCall(
  {
    region: 'us-central1',
    cors: true,
  },
  async (request) => {
    const app = ensureAdminApp();
    const db = getFirestore(app);
    return runActivateTrackBoost({
      db,
      data: request.data,
      uid: request.auth?.uid ?? null,
      revenueCatSecretApiKey: readOptionalEnvSecret('REVENUECAT_SECRET_API_KEY'),
      now: new Date(),
      logger,
    });
  },
);

// ───────────── 8. RevenueCat Webhook (Boosts + Pro Entitlements) ─────────────
export const revenueCatWebhook = onRequest(
  {
    region: 'us-central1',
    memory: '256MiB',
    timeoutSeconds: 30,
    secrets: [revenueCatWebhookAuthSecret],
  },
  async (req, res) => {
    const app = ensureAdminApp();
    const db = getFirestore(app);
    await runRevenueCatWebhook({
      db,
      req: {
        method: req.method,
        headers: req.headers,
        body: req.body,
      },
      res,
      expectedAuthToken: readSecretOrEnv(
        revenueCatWebhookAuthSecret,
        'REVENUECAT_WEBHOOK_AUTH',
      ),
      now: new Date(),
      logger,
    });
  },
);

// ───────────── 9. Pre-Upload Cover Photo No-Nudity Screening ─────────────
export const screenCoverImage = onCall(
  {
    region: 'us-central1',
    memory: '256MiB',
    timeoutSeconds: 30,
    cors: true,
  },
  async (request) => {
    ensureAdminApp();
    return runScreenCoverImage({
      data: request.data,
      uid: request.auth?.uid ?? null,
      logger,
    });
  },
);

// ───────────── 10. CAP Week 1: SSR Living Pin Micro-Shell ─────────────
export const renderPinPage = onRequest(
  {
    region: 'us-central1',
    memory: '256MiB',
    timeoutSeconds: 30,
  },
  async (req, res) => {
    const app = ensureAdminApp();
    const db = getFirestore(app);
    await runRenderPinPage({
      db,
      req: {
        method: req.method,
        path: req.path,
        url: req.originalUrl ?? req.url,
        query: req.query as Record<string, unknown>,
      },
      res,
    });
  },
);

// ───────────── 11. CAP Week 1: Dynamic Living OG & QR Capsule PNG ─────────────
export const renderPinOgImage = onRequest(
  {
    region: 'us-central1',
    memory: '512MiB',
    timeoutSeconds: 30,
  },
  async (req, res) => {
    const app = ensureAdminApp();
    const db = getFirestore(app);
    await runRenderPinOgImage({
      db,
      req: {
        method: req.method,
        path: req.path,
        url: req.originalUrl ?? req.url,
        query: req.query as Record<string, unknown>,
      },
      res,
    });
  },
);

// ───────────── 12. CAP Week 1: Zero-Login Guest Vote & Comment Action ─────────────
export const submitLivePinAction = onRequest(
  {
    region: 'us-central1',
    memory: '256MiB',
    timeoutSeconds: 30,
  },
  async (req, res) => {
    const app = ensureAdminApp();
    const db = getFirestore(app);
    await runSubmitLivePinAction({
      db,
      req: {
        method: req.method,
        body: req.body,
        headers: req.headers,
      },
      res,
      now: new Date(),
      logger,
    });
  },
);

// ───────────── 13. CAP Week 1: Cross-Messenger Viral Attribution Logger ─────────────
export const logShareHop = onRequest(
  {
    region: 'us-central1',
    memory: '256MiB',
    timeoutSeconds: 15,
  },
  async (req, res) => {
    const app = ensureAdminApp();
    const db = getFirestore(app);
    await runLogShareHop({
      db,
      req: {
        method: req.method,
        body: req.body,
        headers: req.headers,
      },
      res,
      now: new Date(),
    });
  },
);

// ───────────── 14. Roots & Streams: CAP SSR Trail & Sonic DNA Page ─────────────
export const renderRootsTrailPage = onRequest(
  {
    region: 'us-central1',
    memory: '256MiB',
    timeoutSeconds: 30,
  },
  async (req, res) => {
    const app = ensureAdminApp();
    const db = getFirestore(app);
    await runRenderRootsTrailPage({
      db,
      req: {
        method: req.method,
        path: req.path,
        url: req.originalUrl ?? req.url,
        query: req.query as Record<string, unknown>,
      },
      res,
    });
  },
);

// ───────────── 15. Roots & Streams: Sonic DNA (1080x1080) & Trail (1200x630) PNG ─────────────
export const renderRootsCardImage = onRequest(
  {
    region: 'us-central1',
    memory: '512MiB',
    timeoutSeconds: 30,
  },
  async (req, res) => {
    const app = ensureAdminApp();
    const db = getFirestore(app);
    await runRenderRootsCardImage({
      db,
      req: {
        method: req.method,
        path: req.path,
        url: req.originalUrl ?? req.url,
        query: req.query as Record<string, unknown>,
      },
      res,
    });
  },
);

// ───────────── 16. HipHop Family Tree: Shareable Trail & Sonic DNA Creator ─────────────
export const createRootsTrail = onRequest(
  {
    region: 'us-central1',
    memory: '256MiB',
    timeoutSeconds: 30,
    cors: true,
  },
  async (req, res) => {
    const app = ensureAdminApp();
    const db = getFirestore(app);
    await runCreateRootsTrail({
      db,
      req: {
        method: req.method,
        body: req.body,
        headers: req.headers,
      },
      res,
      now: new Date(),
    });
  },
);

// ───────────── 17. AppDistro: App Registry API ─────────────
export const appDistroRegistry = onRequest(
  {
    region: 'us-central1',
    memory: '256MiB',
    timeoutSeconds: 30,
    cors: true,
  },
  async (req, res) => {
    const app = ensureAdminApp();
    const db = getFirestore(app);
    await runAppDistroRegistry({
      db,
      req: {
        method: req.method,
        path: req.path,
        url: req.originalUrl ?? req.url,
        query: req.query as Record<string, unknown>,
      },
      res,
    });
  },
);

// ───────────── 18. AppDistro: Agent-Callable Action Execution & Receipt Writer ─────────────
export const appDistroExecute = onRequest(
  {
    region: 'us-central1',
    memory: '256MiB',
    timeoutSeconds: 30,
    cors: true,
  },
  async (req, res) => {
    const app = ensureAdminApp();
    const db = getFirestore(app);
    await runAppDistroExecute({
      db,
      req: {
        method: req.method,
        path: req.path,
        url: req.originalUrl ?? req.url,
        query: req.query as Record<string, unknown>,
        body: req.body,
        headers: req.headers,
      },
      res,
      now: new Date(),
    });
  },
);

// ───────────── 19. AppDistro: < 50 KB Universal Receipt Micro-Shell ─────────────
export const renderAppDistroReceipt = onRequest(
  {
    region: 'us-central1',
    memory: '256MiB',
    timeoutSeconds: 30,
  },
  async (req, res) => {
    const app = ensureAdminApp();
    const db = getFirestore(app);
    await runRenderAppDistroReceipt({
      db,
      req: {
        method: req.method,
        path: req.path,
        url: req.originalUrl ?? req.url,
        query: req.query as Record<string, unknown>,
      },
      res,
    });
  },
);

// ───────────── 20. AppDistro: 1200x630 Living Receipt OG PNG Renderer ─────────────
export const renderAppDistroOg = onRequest(
  {
    region: 'us-central1',
    memory: '512MiB',
    timeoutSeconds: 30,
  },
  async (req, res) => {
    const app = ensureAdminApp();
    const db = getFirestore(app);
    await runRenderAppDistroOg({
      db,
      req: {
        method: req.method,
        path: req.path,
        url: req.originalUrl ?? req.url,
        query: req.query as Record<string, unknown>,
      },
      res,
    });
  },
);

// ───────────── 21. AppDistro: Developer App Submission Portal API ─────────────
export const appDistroSubmitApp = onRequest(
  {
    region: 'us-central1',
    memory: '256MiB',
    timeoutSeconds: 30,
    cors: true,
  },
  async (req, res) => {
    const app = ensureAdminApp();
    const db = getFirestore(app);
    await runAppDistroSubmitApp({
      db,
      req: {
        method: req.method,
        path: req.path,
        url: req.originalUrl ?? req.url,
        query: req.query as Record<string, unknown>,
        body: req.body,
        headers: req.headers,
        ip: req.ip,
      },
      res,
      now: new Date(),
    });
  },
);
