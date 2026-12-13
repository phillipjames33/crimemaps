/**
 * Cloud Storage trigger handler (`onTrackUploaded`).
 *
 * Enforces 100% indie music ownership metadata + MIME/size checks on
 * `tracks/{artistId}/{trackId}/{fileName}` uploads, activating valid tracks
 * and quarantining + rejecting non-compliant uploads.
 */
import { UploadedObjectInfo } from '../types';
import { ImageSafetyScreener } from '../services/imageSafetyService';
import {
  GENERIC_TRACK_COVER_URL,
  isAllowedAudioMime,
  isAllowedImageMime,
  MAX_COVER_IMAGE_BYTES,
  MAX_UPLOAD_BYTES,
  RIGHTS_ATTESTATION_VERSION,
  validateCleanArtworkMetadata,
  validateRightsMetadata,
  validateRightsWarranty,
} from '../utils/compliance';
import { asRecord } from '../utils/json';
import { LoggerLike } from './ingestCrimeFeeds';

export interface ParsedTrackPath {
  artistId: string;
  trackId: string;
  fileName: string;
}

const TRACK_PATH_REGEX = /^tracks\/([^/]+)\/([^/]+)\/([^/]+)$/;

const EXTENDED_ALLOWED_AUDIO_MIMES = new Set<string>([
  'audio/mpeg',
  'audio/mp3',
  'audio/wav',
  'audio/x-wav',
  'audio/wave',
  'audio/mp4',
  'audio/x-m4a',
  'audio/m4a',
  'audio/aac',
  'audio/mp4a-latm',
]);

const M4A_VARIANT_MIMES = new Set<string>([
  'audio/mp4',
  'audio/x-m4a',
  'audio/m4a',
  'audio/aac',
  'audio/mp4a-latm',
]);

const M4A_FALLBACK_MIMES = new Set<string>([
  'application/octet-stream',
  'video/mp4',
]);

function stripMimeParameters(contentType: string | undefined): string {
  return (contentType ?? '').split(';')[0]?.trim().toLowerCase() ?? '';
}

/**
 * Validates and normalizes an uploaded audio object's MIME type.
 *
 * Accepts all standard MP3, WAV, M4A, and AAC MIME variants (`audio/mpeg`,
 * `audio/mp3`, `audio/wav`, `audio/x-wav`, `audio/wave`, `audio/mp4`,
 * `audio/x-m4a`, `audio/m4a`, `audio/aac`, `audio/mp4a-latm`), plus a safe
 * fallback for audio-only `.m4a` files uploaded by OS/browsers as
 * `application/octet-stream` or `video/mp4`.
 */
export function resolveAcceptedAudioMime(
  contentType: string | undefined,
  fileName: string,
): string | null {
  const baseMime = stripMimeParameters(contentType);
  const lowerName = fileName.trim().toLowerCase();

  if (isAllowedAudioMime(baseMime) || EXTENDED_ALLOWED_AUDIO_MIMES.has(baseMime)) {
    if (lowerName.endsWith('.m4a') && M4A_VARIANT_MIMES.has(baseMime)) {
      return 'audio/mp4';
    }
    if (baseMime === 'audio/x-m4a' || baseMime === 'audio/m4a') {
      return 'audio/mp4';
    }
    return baseMime;
  }

  // Fallback for audio-only `.m4a` files whose uploader/OS sent generic binary
  // or MP4 container MIME types. Rejects non-.m4a files (e.g. `.mp4` videos, `.exe`).
  if (lowerName.endsWith('.m4a') && (baseMime === '' || M4A_FALLBACK_MIMES.has(baseMime))) {
    return 'audio/mp4';
  }

  return null;
}

export function parseTrackObjectPath(objectName: string): ParsedTrackPath | null {
  const match = TRACK_PATH_REGEX.exec(objectName);
  if (match === null) return null;
  const [, artistId, trackId, fileName] = match;
  return { artistId, trackId, fileName };
}

export function buildPublicMediaUrl(
  bucket: string,
  objectName: string,
  metadata?: Readonly<Record<string, string>>,
): string {
  const encodedPath = encodeURIComponent(objectName);
  const token = metadata?.['firebaseStorageDownloadTokens']?.split(',')[0]?.trim();
  const base = `https://firebasestorage.googleapis.com/v0/b/${bucket}/o/${encodedPath}?alt=media`;
  return token !== undefined && token.length > 0 ? `${base}&token=${encodeURIComponent(token)}` : base;
}

export interface StorageQuarantineOps {
  moveToQuarantine(bucket: string, sourceName: string, destName: string): Promise<void>;
  downloadBytes?(bucket: string, sourceName: string): Promise<Buffer>;
}

export interface OnTrackUploadedDeps {
  object: UploadedObjectInfo;
  db: FirebaseFirestore.Firestore;
  storageOps: StorageQuarantineOps;
  imageSafetyScreener?: ImageSafetyScreener;
  now?: Date;
  logger?: LoggerLike;
}

export type OnTrackUploadedResult =
  | { action: 'ignored'; reason: string }
  | { action: 'cover_updated'; trackId: string; artistId: string; coverArtUrl: string }
  | { action: 'activated'; trackId: string; artistId: string; audioUrl: string }
  | { action: 'rejected'; trackId: string; artistId: string; reasons: string[]; quarantinedPath: string };

async function quarantineFile(
  ops: StorageQuarantineOps,
  bucket: string,
  sourceName: string,
  parsed: ParsedTrackPath,
  logger: LoggerLike,
): Promise<string> {
  const quarantinePath = `quarantine/${parsed.artistId}/${parsed.trackId}/${parsed.fileName}`;
  try {
    await ops.moveToQuarantine(bucket, sourceName, quarantinePath);
  } catch (err) {
    logger.warn('Failed to move rejected upload to quarantine', {
      sourceName,
      quarantinePath,
      error: err instanceof Error ? err.message : String(err),
    });
  }
  return quarantinePath;
}

export async function runOnTrackUploaded(
  deps: OnTrackUploadedDeps,
): Promise<OnTrackUploadedResult> {
  const now = deps.now ?? new Date();
  const log = deps.logger ?? console;
  const { object, db, storageOps } = deps;

  const parsed = parseTrackObjectPath(object.name);
  if (parsed === null) {
    return { action: 'ignored', reason: 'unrelated_path' };
  }

  const { artistId, trackId } = parsed;
  const trackRef = db.collection('tracks').doc(trackId);

  const baseContentType = stripMimeParameters(object.contentType);

  // Cover art uploads enforce 5 MB cap, mandatory no-nudity cleanArtworkCertified
  // metadata, and automated Cloud Vision SafeSearch screening before publishing.
  if (isAllowedImageMime(baseContentType)) {
    const rejectCover = async (
      reasons: string[],
      moderationStatus: 'rejected_size' | 'rejected_uncertified' | 'rejected_nsfw',
    ): Promise<OnTrackUploadedResult> => {
      const quarantinedPath = await quarantineFile(
        storageOps,
        object.bucket,
        object.name,
        parsed,
        log,
      );
      const rejectionReason = reasons.join(' ');
      await trackRef.set(
        {
          coverArtUrl: GENERIC_TRACK_COVER_URL,
          coverModerationStatus: moderationStatus,
          coverRejectionReason: rejectionReason,
          updatedAt: now,
        },
        { merge: true },
      );

      // Keep any Live Pins pointing at this track free of rejected imagery.
      try {
        const pinSnap = await db
          .collection('live_pins')
          .where('targetId', '==', trackId)
          .get();
        const updates: Array<Promise<unknown>> = [];
        for (const doc of pinSnap.docs) {
          const pinData = asRecord(doc.data());
          if (pinData?.['targetType'] === 'track') {
            updates.push(
              doc.ref.set(
                {
                  previewImageUrl: GENERIC_TRACK_COVER_URL,
                  updatedAt: now,
                },
                { merge: true },
              ),
            );
          }
        }
        if (updates.length > 0) {
          await Promise.all(updates);
        }
      } catch (err) {
        log.warn('Failed to scrub rejected cover art from live_pins', {
          trackId,
          error: err instanceof Error ? err.message : String(err),
        });
      }

      log.warn('Rejected cover image upload and substituted generic cover art', {
        trackId,
        artistId,
        moderationStatus,
        reasons,
      });
      return {
        action: 'rejected',
        trackId,
        artistId,
        reasons,
        quarantinedPath,
      };
    };

    if (!Number.isFinite(object.size) || object.size <= 0 || object.size > MAX_COVER_IMAGE_BYTES) {
      return rejectCover(
        [`Cover image exceeds ${MAX_COVER_IMAGE_BYTES} byte (5 MB) limit or is empty.`],
        'rejected_size',
      );
    }

    const cleanMetaCheck = validateCleanArtworkMetadata(object.metadata);
    if (!cleanMetaCheck.valid) {
      return rejectCover(cleanMetaCheck.reasons, 'rejected_uncertified');
    }

    if (deps.imageSafetyScreener !== undefined && storageOps.downloadBytes !== undefined) {
      let imageBytes: Buffer;
      try {
        imageBytes = await storageOps.downloadBytes(object.bucket, object.name);
      } catch (err) {
        return rejectCover(
          [
            `Cover image could not be read for automated safety screening (${
              err instanceof Error ? err.message : String(err)
            }).`,
          ],
          'rejected_nsfw',
        );
      }

      const safety = await deps.imageSafetyScreener({
        imageBytes,
        mimeType: baseContentType,
      });
      if (!safety.safe) {
        return rejectCover(
          [
            safety.reason ??
              'Cover photo blocked by Crime Maps No-Nudity Policy. Clean generic artwork has been applied.',
          ],
          'rejected_nsfw',
        );
      }
    }

    const coverArtUrl = buildPublicMediaUrl(object.bucket, object.name, object.metadata);
    await trackRef.set(
      {
        coverArtUrl,
        coverModerationStatus: 'approved',
        coverRejectionReason: null,
        updatedAt: now,
      },
      { merge: true },
    );
    return { action: 'cover_updated', trackId, artistId, coverArtUrl };
  }

  // Audio upload validation
  const reasons: string[] = [];
  const resolvedAudioMime = resolveAcceptedAudioMime(object.contentType, parsed.fileName);

  if (resolvedAudioMime === null) {
    reasons.push(`Unsupported audio MIME type "${String(object.contentType)}".`);
  }
  if (!Number.isFinite(object.size) || object.size <= 0 || object.size > MAX_UPLOAD_BYTES) {
    reasons.push(`Audio file size (${object.size} bytes) must be between 1 and ${MAX_UPLOAD_BYTES} bytes.`);
  }

  const metaCheck = validateRightsMetadata(object.metadata);
  if (!metaCheck.valid) {
    reasons.push(...metaCheck.reasons);
  }

  const existingSnap = await trackRef.get();
  const existingData = existingSnap.exists ? asRecord(existingSnap.data()) : null;

  if (existingData !== null) {
    const docArtistId = existingData['artistId'];
    if (typeof docArtistId === 'string' && docArtistId !== artistId) {
      reasons.push('Track document artistId does not match upload path artistId.');
    }
    const docWarranty = asRecord(existingData['rightsWarranty']);
    if (docWarranty !== null) {
      const warrantyCheck = validateRightsWarranty(docWarranty, now);
      if (!warrantyCheck.valid) {
        reasons.push(...warrantyCheck.reasons);
      }
    }
  }

  if (reasons.length > 0) {
    const quarantinedPath = await quarantineFile(storageOps, object.bucket, object.name, parsed, log);
    const rejectionReason = reasons.join(' ');
    await trackRef.set(
      {
        status: 'rejected',
        rejectionReason,
        rejectedAt: now,
      },
      { merge: true },
    );
    log.warn('Rejected track upload', { trackId, artistId, reasons });
    return { action: 'rejected', trackId, artistId, reasons, quarantinedPath };
  }

  const audioUrl = buildPublicMediaUrl(object.bucket, object.name, object.metadata);
  const updatePayload: Record<string, unknown> = {
    artistId,
    status: 'active',
    audioUrl,
    audioMimeType: resolvedAudioMime ?? object.contentType,
    audioSizeBytes: object.size,
    verifiedAt: now,
  };

  if (existingData === null || existingData['rightsWarranty'] === undefined) {
    const signedName = object.metadata?.['signedName']?.trim() ?? '';
    const signedAtRaw = object.metadata?.['signedAt'];
    const signedAtParsed = signedAtRaw !== undefined ? new Date(signedAtRaw) : now;
    const signedAt = Number.isNaN(signedAtParsed.getTime()) ? now : signedAtParsed;
    updatePayload['rightsWarranty'] = {
      owns100Percent: true,
      signedName,
      signedAt,
      version: object.metadata?.['attestationVersion'] ?? RIGHTS_ATTESTATION_VERSION,
    };
  }

  await trackRef.set(updatePayload, { merge: true });
  log.info('Activated indie track upload', { trackId, artistId, audioUrl });

  return { action: 'activated', trackId, artistId, audioUrl };
}
