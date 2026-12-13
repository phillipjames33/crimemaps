import { HttpsError } from 'firebase-functions/v2/https';
import { runOnTrackUploaded, StorageQuarantineOps } from '../handlers/onTrackUploaded';
import {
  evaluateSafeSearchAnnotation,
  NO_NUDITY_REJECTION_REASON,
  runScreenCoverImage,
  SafeSearchAnnotation,
  screenImageBytesWithVision,
} from '../services/imageSafetyService';
import { GENERIC_TRACK_COVER_URL, MAX_COVER_IMAGE_BYTES } from '../utils/compliance';
import { InMemoryFirestore } from './mockFirestore';

const silentLogger = {
  info: jest.fn(),
  warn: jest.fn(),
  error: jest.fn(),
};

class QueryableMockFirestore extends InMemoryFirestore {
  override collection(name: string) {
    const base = super.collection(name);
    return {
      ...base,
      where: (field: string, op: string, value: unknown) => ({
        get: async () => {
          const docsMap = this.getCollectionMap(name);
          const docs: Array<{
            id: string;
            ref: ReturnType<typeof base.doc>;
            data: () => Record<string, unknown>;
          }> = [];
          for (const [docId, docData] of docsMap.entries()) {
            if (op === '==' && docData[field] === value) {
              docs.push({
                id: docId,
                ref: base.doc(docId),
                data: () => docData,
              });
            }
          }
          return { docs, empty: docs.length === 0, size: docs.length };
        },
      }),
    };
  }
}

describe('imageSafetyService (No-Nudity Policy & SafeSearch)', () => {
  test('allows clean artwork and blocks adult (POSSIBLE+) or racy (LIKELY+)', () => {
    const clean: SafeSearchAnnotation = {
      adult: 'VERY_UNLIKELY',
      racy: 'UNLIKELY',
      violence: 'VERY_UNLIKELY',
      spoof: 'VERY_UNLIKELY',
      medical: 'VERY_UNLIKELY',
    };
    expect(evaluateSafeSearchAnnotation(clean).safe).toBe(true);

    const adultPossible: SafeSearchAnnotation = { ...clean, adult: 'POSSIBLE' };
    const adultRes = evaluateSafeSearchAnnotation(adultPossible);
    expect(adultRes.safe).toBe(false);
    expect(adultRes.reason).toBe(NO_NUDITY_REJECTION_REASON);

    const racyLikely: SafeSearchAnnotation = { ...clean, racy: 'LIKELY' };
    const racyRes = evaluateSafeSearchAnnotation(racyLikely);
    expect(racyRes.safe).toBe(false);
    expect(racyRes.reason).toBe(NO_NUDITY_REJECTION_REASON);

    const racyVeryLikely: SafeSearchAnnotation = { ...clean, racy: 'VERY_LIKELY' };
    expect(evaluateSafeSearchAnnotation(racyVeryLikely).safe).toBe(false);
  });

  test('screenImageBytesWithVision calls Cloud Vision SafeSearch and blocks explicit images', async () => {
    const samplePng = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);

    const blockedResult = await screenImageBytesWithVision({
      imageBytes: samplePng,
      mimeType: 'image/png',
      getAccessToken: async () => 'test-gcp-token',
      fetchFn: async () => ({
        ok: true,
        status: 200,
        text: async () =>
          JSON.stringify({
            responses: [
              {
                safeSearchAnnotation: {
                  adult: 'VERY_LIKELY',
                  racy: 'VERY_LIKELY',
                  violence: 'VERY_UNLIKELY',
                  spoof: 'VERY_UNLIKELY',
                  medical: 'VERY_UNLIKELY',
                },
              },
            ],
          }),
      }),
      logger: silentLogger,
    });

    expect(blockedResult.safe).toBe(false);
    expect(blockedResult.provider).toBe('cloud_vision_safesearch');
    expect(blockedResult.annotation?.adult).toBe('VERY_LIKELY');

    const safeResult = await screenImageBytesWithVision({
      imageBytes: samplePng,
      mimeType: 'image/png',
      getAccessToken: async () => 'test-gcp-token',
      fetchFn: async () => ({
        ok: true,
        status: 200,
        text: async () =>
          JSON.stringify({
            responses: [
              {
                safeSearchAnnotation: {
                  adult: 'VERY_UNLIKELY',
                  racy: 'VERY_UNLIKELY',
                  violence: 'VERY_UNLIKELY',
                  spoof: 'VERY_UNLIKELY',
                  medical: 'VERY_UNLIKELY',
                },
              },
            ],
          }),
      }),
      logger: silentLogger,
    });

    expect(safeResult.safe).toBe(true);
    expect(safeResult.reason).toBeNull();
  });

  test('screenImageBytesWithVision fails closed on API error or oversized image', async () => {
    const sampleJpg = Buffer.from([0xff, 0xd8, 0xff, 0xe0]);

    const apiFail = await screenImageBytesWithVision({
      imageBytes: sampleJpg,
      mimeType: 'image/jpeg',
      getAccessToken: async () => 'test-gcp-token',
      fetchFn: async () => ({
        ok: false,
        status: 503,
        text: async () => 'Service Unavailable',
      }),
      logger: silentLogger,
    });
    expect(apiFail.safe).toBe(false);
    expect(apiFail.provider).toBe('policy_guard');

    const oversized = await screenImageBytesWithVision({
      imageBytes: Buffer.alloc(MAX_COVER_IMAGE_BYTES + 1, 1),
      mimeType: 'image/jpeg',
      getAccessToken: async () => 'test-gcp-token',
      logger: silentLogger,
    });
    expect(oversized.safe).toBe(false);
    expect(oversized.reason).toContain('5 MB');
  });

  test('runScreenCoverImage enforces auth, MIME, and returns fallback cover URL when blocked', async () => {
    await expect(
      runScreenCoverImage({
        data: { imageBase64: 'iVBORw0KGgo=', mimeType: 'image/png' },
        uid: null,
        logger: silentLogger,
      }),
    ).rejects.toThrow(HttpsError);

    await expect(
      runScreenCoverImage({
        data: { imageBase64: 'iVBORw0KGgo=', mimeType: 'image/gif' },
        uid: 'creator_1',
        logger: silentLogger,
      }),
    ).rejects.toThrow(HttpsError);

    const blocked = await runScreenCoverImage({
      data: {
        imageBase64: 'data:image/jpeg;base64,/9j/4AAQSkZJRg==',
        mimeType: 'image/jpeg',
      },
      uid: 'creator_1',
      screener: async () => ({
        safe: false,
        reason: NO_NUDITY_REJECTION_REASON,
        annotation: {
          adult: 'LIKELY',
          racy: 'VERY_LIKELY',
          violence: 'VERY_UNLIKELY',
          spoof: 'VERY_UNLIKELY',
          medical: 'VERY_UNLIKELY',
        },
        provider: 'cloud_vision_safesearch',
      }),
      logger: silentLogger,
    });

    expect(blocked.allowed).toBe(false);
    expect(blocked.reason).toBe(NO_NUDITY_REJECTION_REASON);
    expect(blocked.fallbackCoverUrl).toBe(GENERIC_TRACK_COVER_URL);
  });

  test('onTrackUploaded quarantines explicit or uncertified cover photos and replaces with generic cover', async () => {
    const db = new QueryableMockFirestore();
    db.seedDoc('tracks/trk_nsfw', {
      id: 'trk_nsfw',
      artistId: 'artist_9',
      status: 'active',
      coverArtUrl: '',
    });
    db.seedDoc('live_pins/pin_trk_nsfw', {
      id: 'pin_trk_nsfw',
      targetType: 'track',
      targetId: 'trk_nsfw',
      previewImageUrl: 'https://firebasestorage.googleapis.com/bad-cover.jpg',
    });

    const moved: Array<[string, string]> = [];
    const storageOps: StorageQuarantineOps = {
      moveToQuarantine: async (_bucket, src, dest) => {
        moved.push([src, dest]);
      },
      downloadBytes: async () => Buffer.from([0xff, 0xd8, 0xff, 0xe0]),
    };

    // 1. Uncertified cover upload (missing cleanArtworkCertified) -> quarantined + generic cover
    const uncertified = await runOnTrackUploaded({
      object: {
        bucket: 'crimemaps-515702.firebasestorage.app',
        name: 'tracks/artist_9/trk_nsfw/cover.jpg',
        contentType: 'image/jpeg',
        size: 120_000,
        metadata: undefined,
      },
      db: db.asFirestore(),
      storageOps,
      logger: silentLogger,
    });
    expect(uncertified.action).toBe('rejected');
    expect(db.getDoc('tracks/trk_nsfw')?.['coverArtUrl']).toBe(GENERIC_TRACK_COVER_URL);
    expect(db.getDoc('tracks/trk_nsfw')?.['coverModerationStatus']).toBe('rejected_uncertified');

    // 2. Certified upload that fails Cloud Vision SafeSearch -> quarantined + generic cover + live_pins scrubbed
    const nsfwRes = await runOnTrackUploaded({
      object: {
        bucket: 'crimemaps-515702.firebasestorage.app',
        name: 'tracks/artist_9/trk_nsfw/cover_nude.jpg',
        contentType: 'image/jpeg',
        size: 180_000,
        metadata: { cleanArtworkCertified: 'true' },
      },
      db: db.asFirestore(),
      storageOps,
      imageSafetyScreener: async () => ({
        safe: false,
        reason: NO_NUDITY_REJECTION_REASON,
        annotation: {
          adult: 'VERY_LIKELY',
          racy: 'VERY_LIKELY',
          violence: 'VERY_UNLIKELY',
          spoof: 'VERY_UNLIKELY',
          medical: 'VERY_UNLIKELY',
        },
        provider: 'cloud_vision_safesearch',
      }),
      logger: silentLogger,
    });

    expect(nsfwRes.action).toBe('rejected');
    expect(moved).toContainEqual([
      'tracks/artist_9/trk_nsfw/cover_nude.jpg',
      'quarantine/artist_9/trk_nsfw/cover_nude.jpg',
    ]);
    expect(db.getDoc('tracks/trk_nsfw')?.['coverArtUrl']).toBe(GENERIC_TRACK_COVER_URL);
    expect(db.getDoc('tracks/trk_nsfw')?.['coverModerationStatus']).toBe('rejected_nsfw');
    expect(db.getDoc('live_pins/pin_trk_nsfw')?.['previewImageUrl']).toBe(GENERIC_TRACK_COVER_URL);
  });
});
