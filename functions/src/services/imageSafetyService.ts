/**
 * Automated No-Nudity / Explicit Image Moderation Service (`imageSafetyService`).
 *
 * Uses Google Cloud Vision SafeSearch Detection via Application Default Credentials
 * (bundled in `firebase-admin/app`, zero external API keys) to block nudity, adult,
 * or sexually explicit photos before or immediately upon upload to Creator Portal.
 */
import { applicationDefault } from 'firebase-admin/app';
import { HttpsError } from 'firebase-functions/v2/https';
import { LoggerLike } from '../handlers/ingestCrimeFeeds';
import {
  GENERIC_TRACK_COVER_URL,
  isAllowedImageMime,
  MAX_COVER_IMAGE_BYTES,
} from '../utils/compliance';
import { asRecord } from '../utils/json';

export type SafeSearchLikelihood =
  | 'UNKNOWN'
  | 'VERY_UNLIKELY'
  | 'UNLIKELY'
  | 'POSSIBLE'
  | 'LIKELY'
  | 'VERY_LIKELY';

export interface SafeSearchAnnotation {
  adult: SafeSearchLikelihood;
  racy: SafeSearchLikelihood;
  violence: SafeSearchLikelihood;
  spoof: SafeSearchLikelihood;
  medical: SafeSearchLikelihood;
}

export interface ImageSafetyResult {
  safe: boolean;
  reason: string | null;
  annotation: SafeSearchAnnotation | null;
  provider: 'cloud_vision_safesearch' | 'policy_guard';
}

export interface ImageSafetyScreenerInput {
  imageBytes: Buffer;
  mimeType: string;
}

export type ImageSafetyScreener = (
  input: ImageSafetyScreenerInput,
) => Promise<ImageSafetyResult>;

export interface FetchResponseLike {
  ok: boolean;
  status: number;
  text(): Promise<string>;
}

export type FetchLike = (
  url: string,
  init?: {
    method?: string;
    headers?: Record<string, string>;
    body?: string;
  },
) => Promise<FetchResponseLike>;

const VALID_LIKELIHOODS = new Set<SafeSearchLikelihood>([
  'UNKNOWN',
  'VERY_UNLIKELY',
  'UNLIKELY',
  'POSSIBLE',
  'LIKELY',
  'VERY_LIKELY',
]);

// Strict No-Nudity Policy thresholds:
// - Any `adult` score of POSSIBLE, LIKELY, or VERY_LIKELY is blocked immediately.
// - Any `racy` score of LIKELY or VERY_LIKELY (partial nudity / sexually suggestive) is blocked.
const BLOCKED_ADULT_LEVELS = new Set<SafeSearchLikelihood>([
  'POSSIBLE',
  'LIKELY',
  'VERY_LIKELY',
]);

const BLOCKED_RACY_LEVELS = new Set<SafeSearchLikelihood>([
  'LIKELY',
  'VERY_LIKELY',
]);

export const NO_NUDITY_REJECTION_REASON =
  'Photo blocked by Crime Maps No-Nudity Policy: nude, adult, or sexually explicit images cannot be uploaded. Clean generic artwork will be used instead.';

const VISION_ANNOTATE_URL = 'https://vision.googleapis.com/v1/images:annotate';

function parseLikelihood(raw: unknown): SafeSearchLikelihood {
  if (typeof raw === 'string' && VALID_LIKELIHOODS.has(raw as SafeSearchLikelihood)) {
    return raw as SafeSearchLikelihood;
  }
  return 'UNKNOWN';
}

export function parseSafeSearchAnnotation(raw: unknown): SafeSearchAnnotation | null {
  const rec = asRecord(raw);
  if (rec === null) return null;
  return {
    adult: parseLikelihood(rec['adult']),
    racy: parseLikelihood(rec['racy']),
    violence: parseLikelihood(rec['violence']),
    spoof: parseLikelihood(rec['spoof']),
    medical: parseLikelihood(rec['medical']),
  };
}

/**
 * Evaluates a Cloud Vision SafeSearch annotation against Crime Maps' strict
 * No-Nudity Policy for Creator Portal cover art.
 */
export function evaluateSafeSearchAnnotation(
  annotation: SafeSearchAnnotation,
): ImageSafetyResult {
  if (
    BLOCKED_ADULT_LEVELS.has(annotation.adult) ||
    BLOCKED_RACY_LEVELS.has(annotation.racy)
  ) {
    return {
      safe: false,
      reason: NO_NUDITY_REJECTION_REASON,
      annotation,
      provider: 'cloud_vision_safesearch',
    };
  }
  return {
    safe: true,
    reason: null,
    annotation,
    provider: 'cloud_vision_safesearch',
  };
}

export async function getDefaultGcpAccessToken(): Promise<string> {
  const credential = applicationDefault();
  const token = await credential.getAccessToken();
  if (typeof token.access_token !== 'string' || token.access_token.trim().length === 0) {
    throw new Error('Empty GCP access token returned for Vision SafeSearch.');
  }
  return token.access_token;
}

export interface ScreenImageWithVisionDeps {
  imageBytes: Buffer;
  mimeType: string;
  fetchFn?: FetchLike;
  getAccessToken?: () => Promise<string>;
  logger?: LoggerLike;
}

/**
 * Screens an image buffer with Google Cloud Vision SafeSearch Detection.
 * Fails closed if the image is invalid or SafeSearch reports adult/racy content.
 */
export async function screenImageBytesWithVision(
  deps: ScreenImageWithVisionDeps,
): Promise<ImageSafetyResult> {
  const log = deps.logger ?? console;
  const normalizedMime = deps.mimeType.split(';')[0]?.trim().toLowerCase() ?? '';

  if (!isAllowedImageMime(normalizedMime)) {
    return {
      safe: false,
      reason: 'Unsupported cover image format. Only JPG, PNG, and WEBP are allowed.',
      annotation: null,
      provider: 'policy_guard',
    };
  }

  if (deps.imageBytes.length <= 0 || deps.imageBytes.length > MAX_COVER_IMAGE_BYTES) {
    return {
      safe: false,
      reason: `Cover image must be between 1 byte and ${MAX_COVER_IMAGE_BYTES} bytes (5 MB).`,
      annotation: null,
      provider: 'policy_guard',
    };
  }

  const getToken = deps.getAccessToken ?? getDefaultGcpAccessToken;
  const doFetch: FetchLike =
    deps.fetchFn ??
    (async (url, init) => {
      const response = await fetch(url, init);
      return {
        ok: response.ok,
        status: response.status,
        text: () => response.text(),
      };
    });

  let accessToken: string;
  try {
    accessToken = await getToken();
  } catch (err) {
    log.error('Failed to obtain GCP access token for SafeSearch screening', {
      error: err instanceof Error ? err.message : String(err),
    });
    return {
      safe: false,
      reason:
        'Automated photo safety screening is temporarily unavailable. Please retry or use Generic Crime Maps Artwork.',
      annotation: null,
      provider: 'policy_guard',
    };
  }

  const requestBody = JSON.stringify({
    requests: [
      {
        image: { content: deps.imageBytes.toString('base64') },
        features: [{ type: 'SAFE_SEARCH_DETECTION' }],
      },
    ],
  });

  let response: FetchResponseLike;
  try {
    response = await doFetch(VISION_ANNOTATE_URL, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${accessToken}`,
        'Content-Type': 'application/json',
      },
      body: requestBody,
    });
  } catch (err) {
    log.error('Cloud Vision SafeSearch network request failed', {
      error: err instanceof Error ? err.message : String(err),
    });
    return {
      safe: false,
      reason:
        'Automated photo safety screening could not be reached. Please retry or use Generic Crime Maps Artwork.',
      annotation: null,
      provider: 'policy_guard',
    };
  }

  const rawText = await response.text();
  if (!response.ok) {
    log.error('Cloud Vision SafeSearch API returned non-2xx status', {
      status: response.status,
      bodySnippet: rawText.slice(0, 300),
    });
    return {
      safe: false,
      reason:
        'Automated photo safety screening failed to verify this image. Please retry or use Generic Crime Maps Artwork.',
      annotation: null,
      provider: 'policy_guard',
    };
  }

  let parsedBody: unknown;
  try {
    parsedBody = JSON.parse(rawText);
  } catch {
    log.error('Cloud Vision SafeSearch API returned malformed JSON');
    return {
      safe: false,
      reason:
        'Automated photo safety screening returned an unreadable response. Please retry or use Generic Crime Maps Artwork.',
      annotation: null,
      provider: 'policy_guard',
    };
  }

  const root = asRecord(parsedBody);
  const responses = root !== null && Array.isArray(root['responses']) ? root['responses'] : [];
  const firstResponse = responses.length > 0 ? asRecord(responses[0]) : null;
  const apiError = firstResponse !== null ? asRecord(firstResponse['error']) : null;
  if (apiError !== null) {
    log.warn('Cloud Vision SafeSearch reported image decode/processing error', {
      code: apiError['code'],
      message: apiError['message'],
    });
    return {
      safe: false,
      reason:
        'Image could not be verified as a valid safe photo. Please pick a standard JPG, PNG, or WEBP image.',
      annotation: null,
      provider: 'policy_guard',
    };
  }

  const annotation = parseSafeSearchAnnotation(firstResponse?.['safeSearchAnnotation']);
  if (annotation === null) {
    log.warn('Cloud Vision SafeSearch response missing safeSearchAnnotation');
    return {
      safe: false,
      reason:
        'Automated photo safety screening could not classify this image. Please retry or use Generic Crime Maps Artwork.',
      annotation: null,
      provider: 'policy_guard',
    };
  }

  return evaluateSafeSearchAnnotation(annotation);
}

export interface ScreenCoverImageCallableDeps {
  data: unknown;
  uid: string | null;
  screener?: ImageSafetyScreener;
  logger?: LoggerLike;
}

export interface ScreenCoverImageResponse {
  allowed: boolean;
  reason: string | null;
  fallbackCoverUrl: string;
  annotation: SafeSearchAnnotation | null;
}

/**
 * Synchronous pre-upload callable handler (`screenCoverImage`).
 *
 * Called by Creator Portal right when a creator picks a custom cover photo
 * so nude or sexually explicit images are rejected immediately before upload.
 */
export async function runScreenCoverImage(
  deps: ScreenCoverImageCallableDeps,
): Promise<ScreenCoverImageResponse> {
  const log = deps.logger ?? console;

  if (deps.uid === null || deps.uid.trim().length === 0) {
    throw new HttpsError(
      'unauthenticated',
      'Sign in is required to screen Creator Portal cover artwork.',
    );
  }

  const payload = asRecord(deps.data);
  if (payload === null) {
    throw new HttpsError('invalid-argument', 'Request payload must be an object.');
  }

  const imageBase64Raw = payload['imageBase64'];
  const mimeTypeRaw = payload['mimeType'];

  if (typeof imageBase64Raw !== 'string' || imageBase64Raw.trim().length === 0) {
    throw new HttpsError('invalid-argument', 'imageBase64 is required.');
  }

  const mimeType =
    typeof mimeTypeRaw === 'string' && mimeTypeRaw.trim().length > 0
      ? mimeTypeRaw.split(';')[0]?.trim().toLowerCase() ?? ''
      : '';

  if (!isAllowedImageMime(mimeType)) {
    throw new HttpsError(
      'invalid-argument',
      'Cover photo must be a JPG, PNG, or WEBP image.',
    );
  }

  // Strip optional data URI prefix if sent by web clients.
  const strippedBase64 = imageBase64Raw.replace(/^data:image\/[a-zA-Z0-9+.-]+;base64,/, '').trim();
  const imageBytes = Buffer.from(strippedBase64, 'base64');

  if (imageBytes.length <= 0 || imageBytes.length > MAX_COVER_IMAGE_BYTES) {
    throw new HttpsError(
      'invalid-argument',
      `Cover photo must be under ${Math.round(MAX_COVER_IMAGE_BYTES / (1024 * 1024))} MB.`,
    );
  }

  const screener: ImageSafetyScreener =
    deps.screener ??
    ((input) =>
      screenImageBytesWithVision({
        imageBytes: input.imageBytes,
        mimeType: input.mimeType,
        logger: log,
      }));

  const result = await screener({ imageBytes, mimeType });
  if (!result.safe) {
    log.warn('Blocked unsafe cover photo during pre-upload screening', {
      uid: deps.uid,
      provider: result.provider,
      adult: result.annotation?.adult ?? null,
      racy: result.annotation?.racy ?? null,
    });
  }

  return {
    allowed: result.safe,
    reason: result.reason,
    fallbackCoverUrl: GENERIC_TRACK_COVER_URL,
    annotation: result.annotation,
  };
}
