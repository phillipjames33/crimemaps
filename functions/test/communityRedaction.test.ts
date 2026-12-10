import * as fs from 'node:fs';
import * as path from 'node:path';
import { InMemoryFirestore } from '../src/__tests__/mockFirestore';
import {
  REDACTED_LIVE_PIN_SUBTITLE,
  redactLivePinsForIncident,
  runSubmitMugshotRemoval,
} from '../src/handlers/submitMugshotRemoval';
import {
  PRESUMED_INNOCENT_DISCLAIMER,
  REDACTED_OFFENDER_NAME,
  REMOVAL_REQUEST_FEE,
} from '../src/utils/compliance';

const silentLogger = {
  info: jest.fn(),
  warn: jest.fn(),
  error: jest.fn(),
};

interface WhereClause {
  field: string;
  op: string;
  value: unknown;
}

/**
 * Extends InMemoryFirestore with chained `.where(field, '==', value).get()`
 * query support so Live Pin redaction sync is verified end-to-end.
 */
class QueryableInMemoryFirestore extends InMemoryFirestore {
  override collection(name: string) {
    const base = super.collection(name);
    const buildQuery = (clauses: WhereClause[]) => ({
      where: (field: string, op: string, value: unknown) =>
        buildQuery([...clauses, { field, op, value }]),
      get: async () => {
        const docsMap = this.getCollectionMap(name);
        const matched: Array<{
          id: string;
          ref: { id: string; path: string };
          data: () => Record<string, unknown>;
        }> = [];

        for (const [docId, docData] of docsMap.entries()) {
          const passes = clauses.every((clause) => {
            if (clause.op !== '==') {
              throw new Error(`Unsupported test query operator: ${clause.op}`);
            }
            return docData[clause.field] === clause.value;
          });
          if (passes) {
            matched.push({
              id: docId,
              ref: base.doc(docId),
              data: () => docData,
            });
          }
        }

        return {
          empty: matched.length === 0,
          size: matched.length,
          docs: matched,
        };
      },
    });

    return {
      ...base,
      where: (field: string, op: string, value: unknown) =>
        buildQuery([{ field, op, value }]),
    };
  }
}

describe('Community Live Pins Redaction Sync (submitMugshotRemoval)', () => {
  const now = new Date('2026-12-10T16:00:00.000Z');
  const bookingDate = new Date('2026-12-09T12:00:00.000Z');

  function seedBookingIncident(db: QueryableInMemoryFirestore, incidentId: string): void {
    db.seedDoc(`incidents/${incidentId}`, {
      id: incidentId,
      title: 'Public Booking Record',
      sourceAgency: 'County Sheriff',
      hasMugshot: true,
      allegedOffender: {
        name: 'John Doe',
        bookingPhotoUrl: 'https://crimemaps-515702.web.app/api/mugshot-proxy?leeBookingId=12345',
        charges: ['Trespassing'],
        bookingDate,
        sourceAgency: 'County Sheriff',
        disclaimer: PRESUMED_INNOCENT_DISCLAIMER,
        expiresAt: new Date(bookingDate.getTime() + 45 * 24 * 60 * 60 * 1000),
        redacted: false,
      },
    });
  }

  test('redacts all matching incident live_pins while leaving other incidents, tracks, and memorials untouched', async () => {
    const db = new QueryableInMemoryFirestore();
    seedBookingIncident(db, 'inc_42');

    // Two matching Live Pins for incident inc_42
    db.seedDoc('live_pins/pin_match_1', {
      id: 'pin_match_1',
      targetType: 'incident',
      targetId: 'inc_42',
      title: 'Booking near Downtown',
      subtitle: 'County Sheriff Booking',
      cityKey: 'oklahoma_city',
      lat: 35.4676,
      lng: -97.5164,
      previewImageUrl: 'https://crimemaps-515702.web.app/api/mugshot-proxy?leeBookingId=12345',
      creatorUid: 'user_a',
      creatorName: 'CivicWatcher',
      initialComment: 'Check this booking record.',
      commentCount: 3,
      upvotes: 2,
      downvotes: 0,
      isRedacted: false,
      createdAt: bookingDate,
      lastActivityAt: bookingDate,
    });
    db.seedDoc('live_pins/pin_match_2', {
      id: 'pin_match_2',
      targetType: 'incident',
      targetId: 'inc_42',
      title: 'Second thread on inc_42',
      subtitle: 'Booking Alert',
      cityKey: 'oklahoma_city',
      lat: 35.4676,
      lng: -97.5164,
      previewImageUrl: 'https://crimemaps-515702.web.app/api/mugshot-proxy?leeBookingId=12345',
      creatorUid: 'user_b',
      creatorName: 'OKCNeighbor',
      initialComment: 'Sharing with neighbors.',
      commentCount: 1,
      upvotes: 1,
      downvotes: 0,
      isRedacted: false,
      createdAt: bookingDate,
      lastActivityAt: bookingDate,
    });

    // Unrelated Live Pin: different incidentId
    db.seedDoc('live_pins/pin_other_incident', {
      id: 'pin_other_incident',
      targetType: 'incident',
      targetId: 'inc_99',
      title: 'Other Incident',
      subtitle: 'Keep intact',
      cityKey: 'atlanta',
      lat: 33.749,
      lng: -84.388,
      previewImageUrl: 'https://crimemaps-515702.web.app/api/mugshot-proxy?leeBookingId=99999',
      creatorUid: 'user_c',
      creatorName: 'ATLMaps',
      initialComment: 'Unrelated incident.',
      commentCount: 0,
      upvotes: 0,
      downvotes: 0,
      isRedacted: false,
      createdAt: bookingDate,
      lastActivityAt: bookingDate,
    });

    // Unrelated Live Pin: same targetId string, but targetType is 'track'
    db.seedDoc('live_pins/pin_track_same_id', {
      id: 'pin_track_same_id',
      targetType: 'track',
      targetId: 'inc_42',
      title: 'Indie Track Drop',
      subtitle: 'Local Hip-Hop',
      cityKey: 'oklahoma_city',
      lat: 35.4676,
      lng: -97.5164,
      previewImageUrl: 'https://example.com/cover.jpg',
      creatorUid: 'artist_1',
      creatorName: 'DJ Civic',
      initialComment: 'New single live!',
      commentCount: 5,
      upvotes: 12,
      downvotes: 0,
      isRedacted: false,
      createdAt: bookingDate,
      lastActivityAt: bookingDate,
    });

    // Unrelated Live Pin: same targetId string, but targetType is 'memorial'
    db.seedDoc('live_pins/pin_memorial_same_id', {
      id: 'pin_memorial_same_id',
      targetType: 'memorial',
      targetId: 'inc_42',
      title: 'Hip-Hop Cultural Landmark',
      subtitle: 'Historical Site',
      cityKey: 'los_angeles',
      lat: 34.0522,
      lng: -118.2437,
      previewImageUrl: 'https://example.com/memorial.jpg',
      creatorUid: 'user_d',
      creatorName: 'HistoryFan',
      initialComment: 'Iconic mural.',
      commentCount: 2,
      upvotes: 7,
      downvotes: 0,
      isRedacted: false,
      createdAt: bookingDate,
      lastActivityAt: bookingDate,
    });

    // Submit 100% free removal request without requiring login (requesterUid: null)
    const result = await runSubmitMugshotRemoval({
      db: db.asFirestore(),
      data: {
        incidentId: 'inc_42',
        requesterName: 'Jane Legal',
        requesterEmail: 'legal@example.com',
        reason: 'expunged',
        caseNumber: 'CF-2026-001',
      },
      requesterUid: null,
      now,
      logger: silentLogger,
    });

    expect(result.feeCharged).toBe(REMOVAL_REQUEST_FEE);
    expect(result.feeCharged).toBe(0);
    expect(result.redacted).toBe(true);
    expect(result.status).toBe('redacted_pending_verification');

    // Incident is redacted
    const incident = db.getDoc('incidents/inc_42');
    expect(incident?.['hasMugshot']).toBe(false);
    const offender = incident?.['allegedOffender'] as Record<string, unknown>;
    expect(offender['redacted']).toBe(true);
    expect(offender['name']).toBe(REDACTED_OFFENDER_NAME);
    expect(offender['bookingPhotoUrl']).toBeNull();

    // Both matching Live Pins are redacted
    for (const pinId of ['pin_match_1', 'pin_match_2']) {
      const pin = db.getDoc(`live_pins/${pinId}`);
      expect(pin?.['isRedacted']).toBe(true);
      expect(pin?.['previewImageUrl']).toBeNull();
      expect(pin?.['subtitle']).toBe(REDACTED_LIVE_PIN_SUBTITLE);
      expect(pin?.['subtitle']).toBe('Record redacted per free removal request');
      expect(pin?.['redactionRequestId']).toBe(result.requestId);
      expect(pin?.['redactedAt']).toEqual(now);
    }

    // Unrelated Live Pins remain untouched
    const otherIncidentPin = db.getDoc('live_pins/pin_other_incident');
    expect(otherIncidentPin?.['isRedacted']).toBe(false);
    expect(otherIncidentPin?.['previewImageUrl']).toBe(
      'https://crimemaps-515702.web.app/api/mugshot-proxy?leeBookingId=99999',
    );
    expect(otherIncidentPin?.['subtitle']).toBe('Keep intact');

    const trackPin = db.getDoc('live_pins/pin_track_same_id');
    expect(trackPin?.['isRedacted']).toBe(false);
    expect(trackPin?.['previewImageUrl']).toBe('https://example.com/cover.jpg');
    expect(trackPin?.['subtitle']).toBe('Local Hip-Hop');

    const memorialPin = db.getDoc('live_pins/pin_memorial_same_id');
    expect(memorialPin?.['isRedacted']).toBe(false);
    expect(memorialPin?.['previewImageUrl']).toBe('https://example.com/memorial.jpg');
    expect(memorialPin?.['subtitle']).toBe('Historical Site');
  });

  test('succeeds cleanly when no live_pins reference the removed incident', async () => {
    const db = new QueryableInMemoryFirestore();
    seedBookingIncident(db, 'inc_no_pins');

    const result = await runSubmitMugshotRemoval({
      db: db.asFirestore(),
      data: {
        incidentId: 'inc_no_pins',
        requesterName: 'Self Requester',
        reason: 'dismissedOrAcquitted',
      },
      requesterUid: 'uid_self',
      now,
      logger: silentLogger,
    });

    expect(result.redacted).toBe(true);
    expect(result.feeCharged).toBe(0);
    expect(db.getCollectionMap('live_pins').size).toBe(0);
  });

  test('does not touch live_pins if incident does not exist', async () => {
    const db = new QueryableInMemoryFirestore();
    db.seedDoc('live_pins/pin_orphan', {
      id: 'pin_orphan',
      targetType: 'incident',
      targetId: 'inc_missing',
      subtitle: 'Original subtitle',
      previewImageUrl: 'https://example.com/img.jpg',
      isRedacted: false,
    });

    await expect(
      runSubmitMugshotRemoval({
        db: db.asFirestore(),
        data: {
          incidentId: 'inc_missing',
          requesterName: 'Jane Doe',
          reason: 'mistakenIdentity',
        },
        requesterUid: null,
        now,
        logger: silentLogger,
      }),
    ).rejects.toMatchObject({ code: 'not-found' });

    expect(db.getDoc('live_pins/pin_orphan')?.['isRedacted']).toBe(false);
    expect(db.getDoc('live_pins/pin_orphan')?.['previewImageUrl']).toBe(
      'https://example.com/img.jpg',
    );
  });

  test('redactLivePinsForIncident batches large sets (> 400 docs) cleanly', async () => {
    const db = new QueryableInMemoryFirestore();
    const total = 415;
    for (let i = 0; i < total; i += 1) {
      db.seedDoc(`live_pins/pin_bulk_${i}`, {
        id: `pin_bulk_${i}`,
        targetType: 'incident',
        targetId: 'inc_bulk',
        subtitle: 'Original',
        previewImageUrl: `https://example.com/${i}.jpg`,
        isRedacted: false,
      });
    }

    const summary = await redactLivePinsForIncident(
      db.asFirestore(),
      'inc_bulk',
      'req_bulk_1',
      now,
      silentLogger,
    );

    expect(summary.redactedCount).toBe(total);
    expect(db.getDoc('live_pins/pin_bulk_0')?.['isRedacted']).toBe(true);
    expect(db.getDoc('live_pins/pin_bulk_414')?.['isRedacted']).toBe(true);
    expect(db.getDoc('live_pins/pin_bulk_414')?.['previewImageUrl']).toBeNull();
    expect(db.getDoc('live_pins/pin_bulk_414')?.['subtitle']).toBe(REDACTED_LIVE_PIN_SUBTITLE);
  });

  test('firestore.rules and firestore.indexes.json define community schema with strict privacy & valid composite indexes', () => {
    const repoRoot = path.resolve(__dirname, '..', '..');
    const rules = fs.readFileSync(path.join(repoRoot, 'firestore.rules'), 'utf8');
    const indexesRaw = fs.readFileSync(path.join(repoRoot, 'firestore.indexes.json'), 'utf8');
    const indexesJson = JSON.parse(indexesRaw) as {
      indexes: Array<{ collectionGroup: string; fields: Array<{ fieldPath: string }> }>;
    };

    // Rules include all required community collections and privacy guards
    expect(rules).toContain('match /live_pins/{livePinId}');
    expect(rules).toContain('match /pin_comments/{targetKey}');
    expect(rules).toContain('match /creator_follows/{followId}');
    expect(rules).toContain('hasNoPrivateContactFields');
    expect(rules).toContain('value in [-1, 1]');

    // Every composite index has at least 2 fields (required by Firestore CLI)
    for (const idx of indexesJson.indexes) {
      expect(idx.fields.length).toBeGreaterThanOrEqual(2);
    }

    const livePinIndexes = indexesJson.indexes.filter((i) => i.collectionGroup === 'live_pins');
    expect(livePinIndexes.length).toBeGreaterThanOrEqual(3);

    const followIndexes = indexesJson.indexes.filter(
      (i) => i.collectionGroup === 'creator_follows',
    );
    expect(followIndexes.length).toBeGreaterThanOrEqual(1);
  });
});
