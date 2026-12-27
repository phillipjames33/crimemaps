/**
 * 411 AppStore (AppDistro Protocol) Core Service Layer (1 Core Service Layer -> 3 Messenger Surfaces).
 *
 * Generalized neutral platform (`411appstore.com`) for distributing apps and interactive web experiences
 * directly inside Apple Messages (iMessage), Google Messages (RCS), WhatsApp,
 * Telegram, Discord, SMS, and the mobile/desktop Web — with `hiphop-maps` (`hiphopmaps.com`)
 * registered as Live Flagship App #1.
 *
 * Core primitives:
 *  - Registry (`getAppDistroCatalog`, `getAppDistroApp`)
 *  - Progressive Identity (`resolveAppDistroIdentity`: T0 Guest -> T1 Messenger -> T2 Passkey)
 *  - Permissions (`evaluateAppDistroPermission`: scope, rate limit, PII scrub, content policy)
 *  - Billing Router (`resolveAppDistroBillingRail`: Stars / Apple IAP / Discord SKU / Stripe)
 *  - Agent-Callable Actions & Persistent Receipts (`executeAppDistroAction`, `getAppDistroReceipt`)
 */
import * as crypto from 'node:crypto';
import { asArray, asRecord } from '../utils/json';

function resolveCanonicalOrigin(raw: string | undefined, fallback: string): string {
  const trimmed = typeof raw === 'string' ? raw.trim().replace(/\/+$/, '') : '';
  return trimmed.startsWith('https://') || trimmed.startsWith('http://') ? trimmed : fallback;
}

export function getHipHopMapsOrigin(): string {
  return resolveCanonicalOrigin(process.env.HIPHOP_MAPS_ORIGIN, 'https://hiphopmaps.com');
}

export function getAppStore411Origin(): string {
  return resolveCanonicalOrigin(process.env.APPSTORE_411_ORIGIN, 'https://411appstore.com');
}

export function getAppStore411Host(): string {
  try {
    return new URL(getAppStore411Origin()).host;
  } catch {
    return '411appstore.com';
  }
}

export const HIPHOP_MAPS_ORIGIN = getHipHopMapsOrigin();
export const APPSTORE_411_ORIGIN = getAppStore411Origin();
export const APPDISTRO_ORIGIN = APPSTORE_411_ORIGIN;
export const APPSTORE_411_PLATFORM_NAME = '411 AppStore';
export const APPDISTRO_PROTOCOL = 'appdistro/cap/1.0';

export const APPSTORE_411_ALLOWED_ORIGINS: readonly string[] = Array.from(
  new Set([
    HIPHOP_MAPS_ORIGIN,
    APPSTORE_411_ORIGIN,
    'https://hiphopmaps.com',
    'https://411appstore.com',
    'https://appstore-411.web.app',
    'https://crimemaps-515702.web.app',
  ]),
);

export type AppDistroChannel =
  | 'imessage'
  | 'rcs'
  | 'whatsapp'
  | 'telegram'
  | 'discord'
  | 'sms'
  | 'web';

export type AppDistroIdentityTier = 't0_guest' | 't1_messenger' | 't2_passkey';

export type AppDistroBillingRail =
  | 'stripe_payment_element'
  | 'telegram_stars'
  | 'apple_iap'
  | 'discord_sku';

export interface AppDistroDeclaredAction {
  id: string;
  label: string;
  description: string;
  minAuthTier: 0 | 1 | 2;
  paramsSchema: Readonly<Record<string, string>>;
  isDigitalSku?: boolean;
}

export interface AppDistroBillingRule {
  channel: string;
  rail: AppDistroBillingRail;
  notes: string;
}

export interface AppDistroAppManifest {
  appId: string;
  rank: number;
  isFlagship: boolean;
  name: string;
  tagline: string;
  protocol: string;
  supportedMessengers: readonly AppDistroChannel[];
  entryUrl: string;
  microShellUrl: string;
  allowedOrigins: readonly string[];
  declaredActions: readonly AppDistroDeclaredAction[];
  billingRouterRules: readonly AppDistroBillingRule[];
  safety: {
    previewFaces: boolean;
    presumedInnocent: boolean;
    removalUrl: string;
    removalFee: number;
  };
  source: 'builtin' | 'firestore';
}

export interface AppDistroIdentity {
  capUid: string;
  tier: AppDistroIdentityTier;
  tierLevel: 0 | 1 | 2;
  channel: AppDistroChannel;
  verified: boolean;
  signedToken: string;
  linkedUid: string | null;
}

export interface AppDistroIdentityInput {
  channel?: unknown;
  guestId?: unknown;
  capToken?: unknown;
  messengerAuth?: unknown;
  uid?: unknown;
  signingSecret?: string;
}

export interface AppDistroPermissionResult {
  allowed: boolean;
  statusCode: number;
  reason?: string;
  sanitizedParams: Record<string, unknown>;
}

export interface AppDistroReceipt {
  receiptId: string;
  appId: string;
  appName: string;
  action: string;
  title: string;
  subtitle: string;
  cityLabel: string;
  highlights: readonly string[];
  ctaUrl: string;
  shareUrl: string;
  ogImageUrl: string;
  billingRail: AppDistroBillingRail;
  stateRev: number;
  capUid: string;
  identityTier: AppDistroIdentityTier;
  channel: AppDistroChannel;
  isRedacted: boolean;
  presumedInnocentNotice: string | null;
  createdAt: string;
}

export interface ExecuteAppDistroActionInput {
  db: FirebaseFirestore.Firestore;
  appId?: unknown;
  action?: unknown;
  params?: unknown;
  channel?: unknown;
  guestId?: unknown;
  capToken?: unknown;
  messengerAuth?: unknown;
  uid?: unknown;
  now?: Date;
  signingSecret?: string;
}

export type ExecuteAppDistroActionResult =
  | {
      ok: true;
      receipt: AppDistroReceipt;
      identity: AppDistroIdentity;
      app: AppDistroAppManifest;
    }
  | {
      ok: false;
      statusCode: number;
      error: string;
    };

export interface BuildMessengerShareLinksInput {
  url: string;
  text: string;
  telegramBotUsername?: string;
}

export interface MessengerShareLinks {
  whatsappUrl: string;
  telegramShareUrl: string;
  telegramMiniAppUrl: string;
  smsUrl: string;
  copyText: string;
}

export interface SubmitAppDistroListingInput {
  appName?: unknown;
  slug?: unknown;
  webUrl?: unknown;
  developerEmail?: unknown;
  category?: unknown;
  tagline?: unknown;
  actions?: unknown;
  clientIp?: string;
  now?: Date;
}

export interface AppDistroSubmissionActionSpec {
  id: string;
  label: string;
  authTier: 0 | 1 | 2;
  params: readonly string[];
  returnsReceipt: boolean;
}

export interface AppDistroManifestTemplate {
  platform: '411 AppStore';
  protocol: string;
  appId: string;
  name: string;
  tagline: string;
  category: string;
  entryUrl: string;
  microShellUrl: string;
  allowedOrigins: readonly string[];
  supportedMessengers: readonly AppDistroChannel[];
  actions: readonly AppDistroSubmissionActionSpec[];
  billingRouter: Readonly<Record<AppDistroChannel, AppDistroBillingRail>>;
}

export type SubmitAppDistroListingResult =
  | {
      ok: true;
      submissionId: string;
      status: 'pending_review';
      chatAppManifestTemplate: AppDistroManifestTemplate;
      nextSteps: readonly string[];
    }
  | {
      ok: false;
      statusCode: number;
      error: string;
    };

const VALID_ID_PATTERN = /^[a-zA-Z0-9_-]{1,120}$/;
const VALID_SLUG_PATTERN = /^[a-z0-9_-]{1,64}$/;
const SUBMISSION_SLUG_PATTERN = /^[a-z0-9-]{2,32}$/;
const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const RATE_LIMIT_WINDOW_MS = 10 * 60 * 1000;
const MAX_EXECUTIONS_PER_WINDOW = 30;
const MAX_SUBMISSIONS_PER_WINDOW = 5;

const RESERVED_APPDISTRO_SLUGS: ReadonlySet<string> = new Set([
  'hiphop-maps',
  'hiphopmaps',
  'appdistro',
  '411appstore',
  '411-appstore',
  'admin',
  'api',
  'crimemaps',
  'crime-maps',
]);

const SUPPORTED_MESSENGERS: readonly AppDistroChannel[] = [
  'imessage',
  'rcs',
  'whatsapp',
  'telegram',
  'discord',
  'sms',
  'web',
];

const CHANNEL_ALIAS_MAP: Readonly<Record<string, AppDistroChannel>> = {
  imessage: 'imessage',
  apple: 'imessage',
  messages: 'imessage',
  rcs: 'rcs',
  rbm: 'rcs',
  google_messages: 'rcs',
  whatsapp: 'whatsapp',
  wa: 'whatsapp',
  telegram: 'telegram',
  tg: 'telegram',
  discord: 'discord',
  sms: 'sms',
  web: 'web',
  native: 'web',
};

const FORBIDDEN_PII_KEYS: ReadonlySet<string> = new Set([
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

const DISALLOWED_POLICY_PATTERNS: readonly RegExp[] = [
  /\b(?:evade|avoid)\b\W+\b(?:police|cops)\b/i,
  /\bdodge\b\W+\b(?:cameras?|speed\W+traps?)\b/i,
  /\bspeed\W+traps?\b/i,
  /\bhide\b\W+\bfrom\b\W+\bcameras?\b/i,
  /\bbeat\b\W+\bthe\b\W+\bradar\b/i,
];

function buildPresumedInnocentNotice(hiphopOrigin: string): string {
  return `Alleged / Public Arrest Record — All individuals are presumed innocent until proven guilty. Free record removal at ${hiphopOrigin}/removal.html.`;
}

// ───────────────────── Flagship App #1: HipHop Maps ─────────────────────

export const HIPHOP_MAPS_APP_MANIFEST: AppDistroAppManifest = {
  appId: 'hiphop-maps',
  rank: 1,
  isFlagship: true,
  name: 'HipHop Maps',
  tagline:
    'Top 20 Rappers, HipHop Family Tree, Culture Spots & Civic Safety across the Top 10 U.S. Hip-Hop Cities',
  protocol: APPDISTRO_PROTOCOL,
  supportedMessengers: SUPPORTED_MESSENGERS,
  entryUrl: `${HIPHOP_MAPS_ORIGIN}/app/`,
  microShellUrl: `${APPSTORE_411_ORIGIN}/d/hiphop-maps/`,
  allowedOrigins: APPSTORE_411_ALLOWED_ORIGINS,
  declaredActions: [
    {
      id: 'city_top20',
      label: 'Top 20 City Rappers',
      description: 'Generates a ranked Top 20 Hip-Hop Artists receipt for any of the Top 10 U.S. Hip-Hop Cities.',
      minAuthTier: 0,
      paramsSchema: { citySlug: 'string (atlanta|new_york|chicago|los_angeles|detroit|memphis|houston|dallas|miami|philadelphia)' },
    },
    {
      id: 'city_top20_djs',
      label: 'Top 20 City DJs',
      description: 'Generates a ranked Top 20 Hip-Hop DJs receipt for any of the Top 10 U.S. Hip-Hop Cities.',
      minAuthTier: 0,
      paramsSchema: { citySlug: 'string (atlanta|new_york|chicago|los_angeles|detroit|memphis|houston|dallas|miami|philadelphia)' },
    },
    {
      id: 'city_top20_producers',
      label: 'Top 20 City Producers',
      description: 'Generates a ranked Top 20 Hip-Hop Producers receipt for any of the Top 10 U.S. Hip-Hop Cities.',
      minAuthTier: 0,
      paramsSchema: { citySlug: 'string (atlanta|new_york|chicago|los_angeles|detroit|memphis|houston|dallas|miami|philadelphia)' },
    },
    {
      id: 'family_tree',
      label: 'HipHop Family Tree',
      description: 'Generates a cited mentorship, peer & descendant HipHop Family Tree lineage receipt.',
      minAuthTier: 0,
      paramsSchema: { artistName: 'string', citySlug: 'string (optional)' },
    },
    {
      id: 'culture_spots',
      label: 'Culture Spots Guide',
      description: 'Generates a curated city receipt for Studios, Labels, Media/Radio/Podcasts, Venues/Clubs & Streetwear.',
      minAuthTier: 0,
      paramsSchema: { citySlug: 'string', category: 'string (all|studio|label|mediaRadioPodcast|venueClub|streetwear)' },
    },
    {
      id: 'sonic_dna',
      label: 'Sonic DNA Passport',
      description: 'Generates a Sonic DNA ancestry breakdown receipt from a list of influential artists.',
      minAuthTier: 0,
      paramsSchema: { artists: 'string[]' },
    },
    {
      id: 'live_pin_share',
      label: 'Share Live Pin',
      description: 'Generates a real-time community Live Pin receipt with safety & redaction checks.',
      minAuthTier: 0,
      paramsSchema: { pinId: 'string' },
    },
  ],
  billingRouterRules: [
    {
      channel: 'telegram',
      rail: 'telegram_stars',
      notes: 'Digital goods in Telegram Mini App route exclusively via Telegram Stars (XTR) + starRef affiliate.',
    },
    {
      channel: 'imessage',
      rail: 'apple_iap',
      notes: 'Digital goods in iMessage extension, App Clip, or iOS mini-app host route via Apple StoreKit 2 IAP.',
    },
    {
      channel: 'discord',
      rail: 'discord_sku',
      notes: 'Digital goods in Discord Activities route via Discord SKUs & Entitlements.',
    },
    {
      channel: 'whatsapp|rcs|sms|web',
      rail: 'stripe_payment_element',
      notes: 'In-chat webviews & mobile/desktop web route via Stripe Payment Element (85% dev / 10-12% platform / 0-5% sharer).',
    },
  ],
  safety: {
    previewFaces: false,
    presumedInnocent: true,
    removalUrl: `${HIPHOP_MAPS_ORIGIN}/removal.html`,
    removalFee: 0,
  },
  source: 'builtin',
};

// ───────────────────── Top 10 U.S. Hip-Hop Cities Data ─────────────────────

interface CultureSpotSeed {
  name: string;
  category: 'studio' | 'label' | 'mediaRadioPodcast' | 'venueClub' | 'streetwear';
  neighborhood: string;
  note: string;
}

interface TopCityCatalogEntry {
  citySlug: string;
  cityName: string;
  stateCode: string;
  sceneTagline: string;
  top20Rappers: readonly string[];
  top20Djs: readonly string[];
  top20Producers: readonly string[];
  cultureSpots: readonly CultureSpotSeed[];
}

const CITY_SLUG_ALIASES: Readonly<Record<string, string>> = {
  atl: 'atlanta',
  atlanta: 'atlanta',
  nyc: 'new_york',
  ny: 'new_york',
  newyork: 'new_york',
  'new-york': 'new_york',
  new_york: 'new_york',
  chi: 'chicago',
  chicago: 'chicago',
  la: 'los_angeles',
  lax: 'los_angeles',
  losangeles: 'los_angeles',
  'los-angeles': 'los_angeles',
  los_angeles: 'los_angeles',
  det: 'detroit',
  detroit: 'detroit',
  mem: 'memphis',
  memphis: 'memphis',
  hou: 'houston',
  htx: 'houston',
  houston: 'houston',
  dal: 'dallas',
  dfw: 'dallas',
  dallas: 'dallas',
  mia: 'miami',
  miami: 'miami',
  phl: 'philadelphia',
  philly: 'philadelphia',
  philadelphia: 'philadelphia',
};

export const TOP_10_HIPHOP_CITIES: Readonly<Record<string, TopCityCatalogEntry>> = {
  atlanta: {
    citySlug: 'atlanta',
    cityName: 'Atlanta',
    stateCode: 'GA',
    sceneTagline: 'Southern Hip-Hop Capital • Dungeon Family to Trap Blueprint',
    top20Rappers: [
      'OutKast (André 3000 & Big Boi)',
      'T.I.',
      'Future',
      'Gucci Mane',
      'Young Thug',
      'Ludacris',
      'Jeezy',
      'Killer Mike',
      '21 Savage',
      'Lil Baby',
      'Migos (Quavo, Offset & Takeoff)',
      'Goodie Mob',
      'Jermaine Dupri',
      'Gunna',
      'Playboi Carti',
      'Latto',
      'JID',
      '2 Chainz',
      'Waka Flocka Flame',
      'Lil Jon',
    ],
    top20Djs: [
      'DJ Drama',
      'DJ Toomp',
      'DJ Scream',
      'DJ Esco',
      'Greg Street',
      'Frank Ski',
      'Swamp Izzo',
      'DJ Holiday',
      'DJ Infamous',
      'DJ Spinz',
      'DJ Burn One',
      'DJ Mars',
      'DJ Jelly',
      'DJ Nabs',
      'DJ Sense',
      'DJ MLK',
      'DJ Teknikz',
      'DJ Smallz',
      'DJ Blak Boy',
      'DJ Pretty Boy Tank',
    ],
    top20Producers: [
      'Metro Boomin',
      'Organized Noize',
      'Zaytoven',
      'Mike WiLL Made-It',
      'Jermaine Dupri',
      'Southside',
      'Sonny Digital',
      'Shawty Redd',
      'Jazze Pha',
      'London on da Track',
      'Wheezy',
      'TM88',
      'Lex Luger',
      'Lil Jon',
      'DJ Toomp',
      'Nitti Beatz',
      'Polow da Don',
      'ATL Jacob',
      'Turbo',
      'Quay Global',
    ],
    cultureSpots: [
      { name: 'Patchwerk Recording Studios', category: 'studio', neighborhood: 'West Midtown', note: 'Iconic Atlanta studio behind OutKast, T.I. & Future classics' },
      { name: 'Stankonia Recording', category: 'studio', neighborhood: 'Westside', note: 'OutKast & Dungeon Family landmark recording facility' },
      { name: 'Quality Control Music', category: 'label', neighborhood: 'Westside', note: 'Flagship label home of Migos, Lil Baby & Lil Yachty' },
      { name: 'So So Def Recordings', category: 'label', neighborhood: 'Midtown', note: 'Jermaine Dupri legacy powerhouse shaping Atlanta hits' },
      { name: 'Hot 107.9 (WHTA) / V-103', category: 'mediaRadioPodcast', neighborhood: 'Downtown', note: 'Essential Atlanta hip-hop radio & Birthday Bash staple' },
      { name: '85 South Show Studio', category: 'mediaRadioPodcast', neighborhood: 'Atlanta Metro', note: 'Comedy & culture podcast powerhouse rooted in ATL' },
      { name: 'Magic City', category: 'venueClub', neighborhood: 'Downtown', note: 'Historic taste-making venue for breaking Southern anthems' },
      { name: 'The Tabernacle', category: 'venueClub', neighborhood: 'Downtown', note: 'Landmark Atlanta concert hall hosting legendary hip-hop tours' },
      { name: 'Wish ATL', category: 'streetwear', neighborhood: 'Little Five Points', note: 'Premier Atlanta sneaker & streetwear boutique' },
      { name: 'A Ma Maniére Atlanta', category: 'streetwear', neighborhood: 'West Midtown', note: 'Luxury streetwear & Jordan collaboration hub' },
    ],
  },
  new_york: {
    citySlug: 'new_york',
    cityName: 'New York',
    stateCode: 'NY',
    sceneTagline: 'Birthplace of Hip-Hop • Bronx Boom-Bap to Drill',
    top20Rappers: [
      'The Notorious B.I.G.',
      'Nas',
      'Jay-Z',
      'Rakim',
      'Wu-Tang Clan',
      'Big L',
      'Mobb Deep (Prodigy & Havoc)',
      'DMX',
      'A Tribe Called Quest',
      'Run-D.M.C.',
      '50 Cent',
      'Nicki Minaj',
      'Pop Smoke',
      'Joey Bada$$',
      'A$AP Rocky',
      'Big Pun',
      'MF DOOM',
      'Cam’ron',
      'Jadakiss',
      'Cardi B',
    ],
    top20Djs: [
      'DJ Kool Herc',
      'Grandmaster Flash',
      'DJ Premier',
      'Funkmaster Flex',
      'Kid Capri',
      'Jam Master Jay',
      'DJ Red Alert',
      'Pete Rock',
      'DJ Clue',
      'DJ Kay Slay',
      'DJ Mister Cee',
      'DJ Envy',
      'DJ Tony Touch',
      'DJ Clark Kent',
      'DJ Camilo',
      'Statik Selektah',
      'DJ Whoo Kid',
      'DJ Cipha Sounds',
      'DJ Drewski',
      'DJ Self',
    ],
    top20Producers: [
      'RZA',
      'DJ Premier',
      'Pete Rock',
      'Havoc',
      'Just Blaze',
      'Swizz Beatz',
      'Q-Tip',
      'Large Professor',
      'Marley Marl',
      'Easy Mo Bee',
      'The Alchemist',
      'Harry Fraud',
      'Statik Selektah',
      'Trackmasters',
      'El-P',
      'Erick Sermon',
      'Buckwild',
      'Showbiz',
      'Lord Finesse',
      'AraabMUZIK',
    ],
    cultureSpots: [
      { name: 'Jungle City Studios', category: 'studio', neighborhood: 'Chelsea', note: 'Penthouse recording complex used by Jay-Z, Nas & Alicia Keys' },
      { name: 'Quad Recording Studios', category: 'studio', neighborhood: 'Times Square', note: 'Historic 1990s East Coast hip-hop tracking room' },
      { name: 'Def Jam Recordings', category: 'label', neighborhood: 'Times Square / NYC', note: 'Foundational hip-hop label founded by Rick Rubin & Russell Simmons' },
      { name: 'Roc Nation / Mass Appeal', category: 'label', neighborhood: 'Manhattan', note: 'Modern NYC hip-hop & culture powerhouses' },
      { name: 'Hot 97 (WQHT)', category: 'mediaRadioPodcast', neighborhood: 'Hudson Square', note: 'Flagship New York hip-hop radio & Summer Jam institution' },
      { name: 'Power 105.1 / The Breakfast Club', category: 'mediaRadioPodcast', neighborhood: 'Tribeca', note: 'Nationally syndicated NYC hip-hop morning radio & media hub' },
      { name: 'Apollo Theater', category: 'venueClub', neighborhood: 'Harlem', note: 'Historic Harlem stage crowning generations of hip-hop royalty' },
      { name: 'SOB’s (Sounds of Brazil)', category: 'venueClub', neighborhood: 'SoHo', note: 'Intimate Manhattan showcase venue for rising NYC MCs' },
      { name: 'Supreme NYC (Bowery)', category: 'streetwear', neighborhood: 'NoHo / Bowery', note: 'Iconic skate & hip-hop streetwear flagship' },
      { name: 'Kith SoHo', category: 'streetwear', neighborhood: 'SoHo', note: 'Ronnie Fieg flagship footwear & NYC streetwear destination' },
    ],
  },
  chicago: {
    citySlug: 'chicago',
    cityName: 'Chicago',
    stateCode: 'IL',
    sceneTagline: 'Soul-Sample Pioneers to Drill Revolution',
    top20Rappers: [
      'Kanye West',
      'Common',
      'Chief Keef',
      'Juice WRLD',
      'Lupe Fiasco',
      'Twista',
      'Chance the Rapper',
      'Lil Durk',
      'G Herbo',
      'King Von',
      'Polo G',
      'Saba',
      'Noname',
      'Mick Jenkins',
      'Crucial Conflict',
      'Do or Die',
      'Da Brat',
      'Fredo Santana',
      'Bump J',
      'Lucki',
    ],
    top20Djs: [
      'DJ Timbuck2',
      'DJ Pharris',
      'DJ Victoriouz',
      'DJ Rashad',
      'DJ L',
      'DJ Spinn',
      'DJ Kenn',
      'DJ Bandz',
      'DJ Cortez',
      'DJ Nate',
      'DJ Slugo',
      'DJ Twin',
      'DJ MoonDawg',
      'DJ Sean Mac',
      'DJ Oreo',
      'DJ Nehpets',
      'DJ Amaris',
      'DJ Cash Era',
      'DJ Mike P',
      'DJ Mile High',
    ],
    top20Producers: [
      'Kanye West',
      'No I.D.',
      'Young Chop',
      'Traxster',
      'DJ L',
      'Chopsquad DJ',
      'Smylez',
      'Monte Booker',
      'C-Sick',
      'Paris Beuller',
      'Smoko Ono',
      'ICYTWAT',
      'daedaePIVOT',
      'Chase Davis',
      'D. Brooks Exclusive',
      '12Hunna',
      'Leek-e-Leek',
      'Stefan Ponce',
      'Peter Cottontale',
      'DJ Kenn',
    ],
    cultureSpots: [
      { name: 'Classick Studios', category: 'studio', neighborhood: 'West Loop', note: 'Creative hub for Chance the Rapper, Saba & Smino sessions' },
      { name: 'Chicago Recording Company', category: 'studio', neighborhood: 'Streeterville', note: 'Multi-room Chicago landmark recording complex' },
      { name: 'Lyrical Lemonade HQ', category: 'label', neighborhood: 'West Loop', note: 'Cole Bennett music video, label & Summer Smash powerhouse' },
      { name: 'Only The Family (OTF)', category: 'label', neighborhood: 'South Side', note: 'Lil Durk flagship Chicago street-rap imprint' },
      { name: 'WGCI 107.5', category: 'mediaRadioPodcast', neighborhood: 'Downtown Loop', note: 'Chicago legacy hip-hop & R&B station' },
      { name: 'Fake Shore Drive / Power 92.3', category: 'mediaRadioPodcast', neighborhood: 'Chicago', note: 'Essential Midwest hip-hop journalism & radio voice' },
      { name: 'Metro Chicago', category: 'venueClub', neighborhood: 'Wrigleyville', note: 'Storied venue hosting seminal Chicago hip-hop shows' },
      { name: 'House of Blues Chicago', category: 'venueClub', neighborhood: 'River North', note: 'Marina City live music & hip-hop showcase room' },
      { name: 'RSVP Gallery', category: 'streetwear', neighborhood: 'Wicker Park', note: 'Virgil Abloh & Don C founded Chicago luxury streetwear boutique' },
      { name: 'Leaders 1354', category: 'streetwear', neighborhood: 'West Loop', note: 'Historic Chicago streetwear & fitted-cap institution' },
    ],
  },
  los_angeles: {
    citySlug: 'los_angeles',
    cityName: 'Los Angeles',
    stateCode: 'CA',
    sceneTagline: 'N.W.A & G-Funk Roots to TDE & Crenshaw Renaissance',
    top20Rappers: [
      'Kendrick Lamar',
      'Tupac Shakur (West Coast Icon)',
      'Snoop Dogg',
      'Dr. Dre',
      'Ice Cube',
      'Eazy-E',
      'Nipsey Hussle',
      'Nate Dogg',
      'Tyler, the Creator',
      'YG',
      'ScHoolboy Q',
      'The Game',
      'Vince Staples',
      'DJ Quik',
      'Warren G',
      'Roddy Ricch',
      'Dom Kennedy',
      'cypress Hill (B-Real)',
      'BlueBucksClan',
      'Drakeo the Ruler',
    ],
    top20Djs: [
      'Dr. Dre',
      'DJ Quik',
      'DJ Mustard',
      'DJ Yella',
      'The Alchemist',
      'DJ Muggs',
      'DJ Battlecat',
      'DJ Pooh',
      'DJ Felli Fel',
      'DJ Hed',
      'DJ Babu',
      'Cut Chemist',
      'DJ Nu-Mark',
      'DJ Rhettmatic',
      'DJ Carisma',
      'Justin Credible',
      'DJ Sourmilk',
      'DJ Khalil',
      'DJ E-Man',
      'DJ Skee',
    ],
    top20Producers: [
      'Dr. Dre',
      'DJ Quik',
      'Mustard',
      'Hit-Boy',
      'Madlib',
      'Flying Lotus',
      'Terrace Martin',
      'Battlecat',
      'Daz Dillinger',
      'Warren G',
      'DJ Muggs',
      'Sounwave',
      'Scoop DeVille',
      'DJ Khalil',
      "1500 or Nothin'",
      'Mike & Keys',
      'RonRonTheProducer',
      'Dae One',
      'DJ Pooh',
      'Laudiano',
    ],
    cultureSpots: [
      { name: 'Record Plant', category: 'studio', neighborhood: 'Hollywood', note: 'Legendary Los Angeles studio behind West Coast classics' },
      { name: 'Westlake Recording Studios', category: 'studio', neighborhood: 'West Hollywood', note: 'Iconic Sunset/Santa Monica Blvd recording rooms' },
      { name: 'Top Dawg Entertainment (TDE)', category: 'label', neighborhood: 'Carson / Watts', note: 'Home of Kendrick Lamar, SZA, ScHoolboy Q & Jay Rock' },
      { name: 'Death Row / Aftermath Legacy', category: 'label', neighborhood: 'Compton / LA', note: 'Twin cornerstones of West Coast G-funk & hip-hop' },
      { name: 'Power 106 (KPWR)', category: 'mediaRadioPodcast', neighborhood: 'Burbank / LA', note: 'Iconic West Coast hip-hop station & Cali Christmas home' },
      { name: 'Real 92.3 / Big Boy’s Neighborhood', category: 'mediaRadioPodcast', neighborhood: 'Burbank / LA', note: 'Signature Southern California hip-hop broadcast' },
      { name: 'Kia Forum / Intuit Dome', category: 'venueClub', neighborhood: 'Inglewood', note: 'Flagship Inglewood arenas for West Coast cultural moments' },
      { name: 'The Novo / The Roxy', category: 'venueClub', neighborhood: 'DTLA / Sunset', note: 'Cornerstone live showcases for LA & touring rappers' },
      { name: 'The Marathon Clothing (Crenshaw)', category: 'streetwear', neighborhood: 'Hyde Park / Crenshaw', note: 'Nipsey Hussle flagship brand & community plaza' },
      { name: 'Union LA / Undefeated La Brea', category: 'streetwear', neighborhood: 'La Brea', note: 'Foundational Los Angeles streetwear & sneaker temples' },
    ],
  },
  detroit: {
    citySlug: 'detroit',
    cityName: 'Detroit',
    stateCode: 'MI',
    sceneTagline: 'Dilla Donuts & Shady Lyricism to 8 Mile & Flint-Detroit Wave',
    top20Rappers: [
      'Eminem',
      'J Dilla',
      'Big Sean',
      'Danny Brown',
      'Proof',
      'Royce da 5’9"',
      'Tee Grizzley',
      'Boldy James',
      'Slum Village',
      'DeJ Loaf',
      'Kash Doll',
      'Babyface Ray',
      'Veeze',
      'Peezy',
      '42 Dugg',
      'Sada Baby',
      'Icewear Vezzo',
      'Blade Icewood',
      'Trick Trick',
      'Elzhi',
    ],
    top20Djs: [
      'J Dilla',
      'DJ House Shoes',
      'DJ Butter',
      'DJ Dez',
      'DJ Godfather',
      'DJ Assault',
      'DJ Head',
      'DJ BJ 3525',
      'DJ Soko',
      'DJ Los',
      'DJ Mo Beatz',
      'DJ Whip',
      'DJ Stacey Hotwaxx Hale',
      'DJ Psycho',
      'DJ Butcher',
      'DJ Raybone',
      'DJ Tone',
      'DJ C-Minus',
      'DJ Lyve',
      'DJ Chrome',
    ],
    top20Producers: [
      'J Dilla',
      'Eminem',
      'Mr. Porter',
      'Helluva',
      'Black Milk',
      'Enrgy Beats',
      'Apollo Brown',
      'Karriem Riggins',
      'Waajeed',
      'Reuel StopPlaying',
      'Antt Beatz',
      'Mia JayC',
      'RJ Lamont',
      'Rocaine',
      'Danny G',
      'Marc Boomin',
      'Sav',
      'House Shoes',
      'JRoc',
      'Top$ide',
    ],
    cultureSpots: [
      { name: 'Rustbelt Studios', category: 'studio', neighborhood: 'Royal Oak / Metro Detroit', note: 'Premier Metro Detroit tracking room with Eminem & D12 history' },
      { name: 'Assemble Sound', category: 'studio', neighborhood: 'Corktown', note: 'Converted 1870s church turned Detroit music studio collective' },
      { name: 'Shady Records / Motown Heritage', category: 'label', neighborhood: 'Detroit', note: 'From Hitsville U.S.A. soul to modern Detroit hip-hop imprints' },
      { name: 'Wavy Gang / Team Eastside', category: 'label', neighborhood: 'Eastside Detroit', note: 'Independent Detroit street-rap collectives powering the wave' },
      { name: 'WJLB FM 98', category: 'mediaRadioPodcast', neighborhood: 'Downtown Detroit', note: 'Historic Detroit hip-hop & R&B station' },
      { name: 'Hot 107.5 (WGPR)', category: 'mediaRadioPodcast', neighborhood: 'Detroit', note: 'Key local airwaves supporting Detroit & Midwest artists' },
      { name: 'Saint Andrew’s Hall & The Shelter', category: 'venueClub', neighborhood: 'Bricktown', note: 'Legendary basement hip-hop battle venue immortalized in 8 Mile' },
      { name: 'Fillmore Detroit', category: 'venueClub', neighborhood: 'Downtown', note: 'Grand Woodward Ave theater hosting major hip-hop headliners' },
      { name: 'Burn Rubber', category: 'streetwear', neighborhood: 'Royal Oak', note: 'Long-running Metro Detroit sneaker & streetwear institution' },
      { name: 'Detroit Is The New Black', category: 'streetwear', neighborhood: 'Midtown / Downtown', note: 'Iconic Detroit cultural apparel brand' },
    ],
  },
  memphis: {
    citySlug: 'memphis',
    cityName: 'Memphis',
    stateCode: 'TN',
    sceneTagline: 'Beale Street Soul & Crunk Roots to Modern Phonk & Trap',
    top20Rappers: [
      'Three 6 Mafia (Juicy J & DJ Paul)',
      'Young Dolph',
      '8Ball & MJG',
      'Yo Gotti',
      'Project Pat',
      'GloRilla',
      'Key Glock',
      'Moneybagg Yo',
      'Tommy Wright III',
      'Gangsta Boo',
      'Lord Infamous',
      'Koopsta Knicca',
      'Playa Fly',
      'Al Kapone',
      'NLE Choppa',
      'Pooh Shiesty',
      'Blac Youngsta',
      'Big30',
      'Big Scarr',
      'Finesse2tymes',
    ],
    top20Djs: [
      'DJ Paul',
      'Juicy J',
      'DJ Spanish Fly',
      'DJ Squeeky',
      'DJ Zirk',
      'DJ Sound',
      'DJ Blackout',
      'DJ Pinky',
      'DJ Sir Swift',
      'DJ Fela',
      'DJ Livewire',
      'DJ Trick',
      'DJ Devin Steel',
      'DJ Mic Tee',
      'DJ Crumbz',
      'DJ Big Sue',
      'DJ Justin',
      'DJ Q',
      'DJ Epic',
      'DJ B-Lord',
    ],
    top20Producers: [
      'DJ Paul',
      'Juicy J',
      'Tay Keith',
      'Drumma Boy',
      'Hitkidd',
      'BandPlay',
      'DJ Squeeky',
      'DJ Zirk',
      'Sosa 808',
      'TP808',
      'Block On Da Trakk',
      'LilJuMadeDaBeat',
      'DJ Sound',
      'Blackout',
      'Carlos Broady',
      'Yung Dza',
      'Ayoza',
      'Denaro Love',
      'Bankroll Got It',
      'DJ Spanish Fly',
    ],
    cultureSpots: [
      { name: 'Royal Studios', category: 'studio', neighborhood: 'South Memphis', note: 'Historic Willie Mitchell & Al Green studio still cutting hits' },
      { name: 'Memphis Magnetic Recording', category: 'studio', neighborhood: 'Midtown', note: 'Analog-meets-modern Memphis production space' },
      { name: 'Paper Route Empire (PRE)', category: 'label', neighborhood: 'Castalia / South Memphis', note: 'Young Dolph independent empire carrying Key Glock forward' },
      { name: 'CMG (Collective Music Group)', category: 'label', neighborhood: 'Memphis', note: 'Yo Gotti powerhouse home of Moneybagg Yo, GloRilla & 42 Dugg' },
      { name: 'K97 (WHRK 97.1)', category: 'mediaRadioPodcast', neighborhood: 'Memphis', note: 'Iconic Mid-South hip-hop & R&B station' },
      { name: 'Hot 107.1 (KXHT)', category: 'mediaRadioPodcast', neighborhood: 'Memphis', note: 'Local street-rap & Memphis culture broadcast hub' },
      { name: 'Minglewood Hall', category: 'venueClub', neighborhood: 'Midtown', note: 'Premier Memphis concert hall for hip-hop tours' },
      { name: 'FedExForum / Beale Street', category: 'venueClub', neighborhood: 'Downtown', note: 'Heart of Memphis live entertainment & hometown homecoming shows' },
      { name: 'City Gear Memphis', category: 'streetwear', neighborhood: 'Memphis', note: 'Homegrown Memphis sneaker & urban fashion staple' },
      { name: 'Sole Priority Memphis', category: 'streetwear', neighborhood: 'East Memphis', note: 'Curated sneaker & streetwear boutique' },
    ],
  },
  houston: {
    citySlug: 'houston',
    cityName: 'Houston',
    stateCode: 'TX',
    sceneTagline: 'Chopped & Screwed Culture • Fifth Ward to Astroworld',
    top20Rappers: [
      'Scarface / Geto Boys',
      'UGK (Pimp C & Bun B — H-Town/PA)',
      'DJ Screw',
      'Travis Scott',
      'Megan Thee Stallion',
      'Paul Wall',
      'Slim Thug',
      'Mike Jones',
      'Chamillionaire',
      'Z-Ro',
      'Trae tha Truth',
      'Devin the Dude',
      'Lil’ Flip',
      'Lil’ Keke',
      'Fat Pat',
      'Big Moe',
      'Maxo Kream',
      'Don Toliver',
      'Kirko Bangz',
      'Sauce Walka',
    ],
    top20Djs: [
      'DJ Screw',
      'OG Ron C',
      'Michael "5000" Watts',
      'DJ Mr. Rogers',
      'DJ Chose',
      'DJ DMD',
      'DJ Ready Red',
      'DJ Rapid Ric',
      'DJ Candlestick',
      'DJ Chill',
      'DJ Baby Roo',
      'DJ Big Baby',
      'DJ J-Que',
      'DJ Supastar',
      'Go DJ Hi-C',
      'DJ Eric',
      'DJ Kiotti',
      'DJ XO',
      'DJ Young Samm',
      'DJ Hollygrove',
    ],
    top20Producers: [
      'Mike Dean',
      'Pimp C',
      'DJ Screw',
      'Mr. Lee',
      'N.O. Joe',
      'Cory Mo',
      'Travis Scott',
      'June James',
      'Beanz N Kornbread',
      'Salih Williams',
      'Happy Perez',
      'Trakksounds',
      'Rapid Ric',
      'DJ Chose',
      'Big E',
      'Bruce Bang',
      'G-Luck',
      'Domo',
      'Krazy Figz',
      'Scarface',
    ],
    cultureSpots: [
      { name: 'SugarHill Recording Studios', category: 'studio', neighborhood: 'Third Ward', note: 'Oldest continuously operating studio in Texas, Geto Boys to Beyoncé' },
      { name: 'Wire Road Studios', category: 'studio', neighborhood: 'Southwest Houston', note: 'Modern H-Town flagship production complex' },
      { name: 'Rap-A-Lot Records', category: 'label', neighborhood: 'Fifth Ward / Houston', note: 'J. Prince trailblazing independent Southern hip-hop label' },
      { name: 'Swishahouse / Cactus Jack', category: 'label', neighborhood: 'Northside / Houston', note: 'Michael 5000 Watts & Travis Scott Houston imprints' },
      { name: '97.9 The Box (KBXX)', category: 'mediaRadioPodcast', neighborhood: 'Houston', note: 'Houston cornerstone hip-hop radio station' },
      { name: 'Majic 102.1 (KMJQ)', category: 'mediaRadioPodcast', neighborhood: 'Houston', note: 'Gulf Coast urban & throwback culture station' },
      { name: 'Warehouse Live Midtown', category: 'venueClub', neighborhood: 'Midtown', note: 'Essential Houston hip-hop showcase venue' },
      { name: 'Toyota Center / HOB Houston', category: 'venueClub', neighborhood: 'Downtown', note: 'Major H-Town arena & downtown concert stage' },
      { name: 'Screwed Up Records & Tapes', category: 'streetwear', neighborhood: 'Southside', note: 'DJ Screw historic shop for gray tapes & Houston merch' },
      { name: 'Premium Goods Houston', category: 'streetwear', neighborhood: 'Rice Village', note: 'Pioneering Houston sneaker & streetwear boutique' },
    ],
  },
  dallas: {
    citySlug: 'dallas',
    cityName: 'Dallas',
    stateCode: 'TX',
    sceneTagline: 'Oak Cliff & Pleasant Grove • Boogie to New-Era DFW',
    top20Rappers: [
      'Erykah Badu (Soul/Hip-Hop Icon)',
      'The D.O.C.',
      'MO3',
      'Yella Beezy',
      'Post Malone (Grapevine/DFW)',
      'BigXthaPlug',
      'Trapboy Freddy',
      'Dorrough',
      'Big Tuck',
      'Lil Loaded',
      'Tay-K (Arlington/DFW)',
      'G.T. Garza / Tum Tum',
      'Fat Pimp',
      'Headwreckers / DSR',
      'C. Struggles',
      'Go Yayo (Fort Worth)',
      'Asian Doll',
      'Erica Banks',
      'Tobi Lou (DFW roots)',
      'Kaash Paige',
    ],
    top20Djs: [
      'DJ Spinderella',
      'DJ Bay Bay',
      'DJ Drop',
      'DJ Kayotik',
      'DJ Poizon Ivy',
      'DJ Freeze',
      'DJ Phil',
      'DJ Yung Texxus',
      'DJ Hollywood Bay Bay',
      'DJ ASAP',
      'DJ Big J',
      'DJ Red',
      'DJ Trill',
      'DJ K-Sprinter',
      'DJ Sober',
      'DJ Duffey',
      'DJ EZ Eddie D',
      'DJ Merritt',
      'DJ B-Do',
      'DJ Wikked',
    ],
    top20Producers: [
      'S1 (Symbolyc One)',
      'Cardo',
      'Play-N-Skillz',
      'The D.O.C.',
      'Jah Born',
      'Picnictyme',
      'Medasin',
      'DJ B-Do',
      'T-Mix',
      'Sikwitit',
      'J. Rhodes',
      'Caleb Sean',
      'G-Man',
      'Tre Nagella',
      'BoogzDaBeast',
      'John G',
      'Track Bangas',
      'Yung Ladd',
      'Mike Snoddy',
      'D-Roc',
    ],
    cultureSpots: [
      { name: 'Luminous Sound', category: 'studio', neighborhood: 'North Dallas', note: 'Erykah Badu & DFW R&B/hip-hop recording stronghold' },
      { name: 'Modern Electric Sound Recorders', category: 'studio', neighborhood: 'White Rock / East Dallas', note: 'Boutique Dallas studio for indie & major sessions' },
      { name: '600 Entertainment / DSR Legacy', category: 'label', neighborhood: 'South Dallas', note: 'Independent DFW artist & street-rap imprints' },
      { name: '1501 / DFW Indie Hubs', category: 'label', neighborhood: 'Oak Cliff / Dallas', note: 'Regional Texas talent incubators' },
      { name: 'K104 (KKDA 104.5)', category: 'mediaRadioPodcast', neighborhood: 'Dallas / Grand Prairie', note: 'Legendary DFW hip-hop & R&B station' },
      { name: '97.9 The Beat (KBFB)', category: 'mediaRadioPodcast', neighborhood: 'Dallas', note: 'DFW modern hip-hop & culture airwaves' },
      { name: 'Trees Dallas', category: 'venueClub', neighborhood: 'Deep Ellum', note: 'Iconic Deep Ellum concert room hosting touring rappers' },
      { name: 'The Factory in Deep Ellum', category: 'venueClub', neighborhood: 'Deep Ellum', note: 'Large-format Dallas hip-hop concert hall' },
      { name: 'Centre Dallas', category: 'streetwear', neighborhood: 'Mockingbird Station', note: 'DFW premier sneaker & curated streetwear hub' },
      { name: 'Sneaker Politics Dallas', category: 'streetwear', neighborhood: 'Deep Ellum', note: 'South-central sneaker culture & apparel flagship' },
    ],
  },
  miami: {
    citySlug: 'miami',
    cityName: 'Miami',
    stateCode: 'FL',
    sceneTagline: '305 Bass & Liberty City to Broward Trap Wave',
    top20Rappers: [
      'Rick Ross',
      'Trick Daddy',
      'Trina',
      '2 Live Crew (Uncle Luke)',
      'Denzel Curry',
      'XXXTentacion (South FL)',
      'Kodak Black (Pompano/South FL)',
      'Flo Rida',
      'Pitbull',
      'City Girls (Yung Miami & JT)',
      'Ski Mask the Slump God',
      'Gunplay',
      'Brisco',
      'Ace Hood',
      'Ball Greezy',
      'Pouya',
      'Robb Bank$',
      'Zoey Dollaz',
      'Ice Billion Berg',
      'SpaceGhostPurrp',
    ],
    top20Djs: [
      'DJ Khaled',
      'Mr. Mixx',
      'DJ Craze',
      'DJ Laz',
      'DJ Irie',
      'DJ Nasty',
      'DJ Epps',
      'DJ Affect',
      'DJ Griot',
      'DJ Entice',
      'DJ Self Born',
      'DJ Tillery James',
      'DJ Fergie',
      'DJ Tight',
      'DJ EFN',
      'DJ Sam Sneak',
      'DJ Bulletproof',
      'DJ GQ',
      'DJ Zog',
      'DJ Stevie J',
    ],
    top20Producers: [
      'Scott Storch',
      'Cool & Dre',
      'The Runners',
      'Jim Jonsin',
      'Ronny J',
      'StreetRunner',
      'Tarik Azzouz',
      'DJ Nasty',
      'Mr. Mixx',
      'FnZ',
      'Pyrex Whippa',
      'DJ Khaled',
      'Bigg D',
      'J.U.S.T.I.C.E. League',
      'Ben Billions',
      'Schife Karbeen',
      'Blackout Movement',
      'Infamous',
      'BeatsByJBlack',
      'Yung Lan',
    ],
    cultureSpots: [
      { name: 'Criteria Recording Studios', category: 'studio', neighborhood: 'North Miami', note: 'Historic Hit Factory Criteria room behind multi-platinum hits' },
      { name: 'Circle House Studios', category: 'studio', neighborhood: 'North Miami', note: 'Inner Circle founded compound hosting Rick Ross & South FL stars' },
      { name: 'Maybach Music Group (MMG)', category: 'label', neighborhood: 'Carol City / Miami', note: 'Rick Ross flagship Miami hip-hop empire' },
      { name: 'Slip-N-Slide Records', category: 'label', neighborhood: 'Miami', note: 'Historic label launching Trick Daddy, Trina & Rick Ross' },
      { name: '99 Jamz (WEDR)', category: 'mediaRadioPodcast', neighborhood: 'Miami Gardens', note: 'The Voice of South Florida hip-hop radio' },
      { name: 'Drink Champs Studio / 103.5 The Beat', category: 'mediaRadioPodcast', neighborhood: 'Miami', note: 'N.O.R.E. & DJ EFN podcast studio + South FL radio' },
      { name: 'LIV Miami', category: 'venueClub', neighborhood: 'Miami Beach', note: 'Iconic nightlife landmark for hip-hop releases & performances' },
      { name: 'Club Space / E11EVEN', category: 'venueClub', neighborhood: 'Downtown Miami', note: '24-hour downtown cultural & live performance venues' },
      { name: 'Kith Miami Design District', category: 'streetwear', neighborhood: 'Design District', note: 'Flagship Miami sneaker & luxury streetwear destination' },
      { name: 'UNKNWN Wynwood', category: 'streetwear', neighborhood: 'Wynwood', note: 'LeBron James co-founded Miami streetwear & sneaker space' },
    ],
  },
  philadelphia: {
    citySlug: 'philadelphia',
    cityName: 'Philadelphia',
    stateCode: 'PA',
    sceneTagline: 'Illadelph Bars • Live Instrumentation to North Philly Dreams',
    top20Rappers: [
      'Black Thought (The Roots)',
      'Meek Mill',
      'Beanie Sigel',
      'Lil Uzi Vert',
      'Eve',
      'Freeway',
      'Will Smith (DJ Jazzy Jeff & The Fresh Prince)',
      'Cassidy',
      'Schoolly D',
      'Bahamadia',
      'Tierra Whack',
      'PnB Rock',
      'Kur',
      'AR-AB',
      'Gillie Da Kid (Major Figgas)',
      'Peedi Crakk',
      'Vinnie Paz (Jedi Mind Tricks)',
      'Chynna Rogers',
      'OT7 Quanny',
      'Skrilla',
    ],
    top20Djs: [
      'DJ Jazzy Jeff',
      'DJ Cash Money',
      'Questlove',
      'DJ Cosmic Kev',
      'DJ Diamond Kuts',
      'DJ Touchtone',
      'DJ Aktive',
      'DJ Damage',
      'DJ Ran',
      'DJ Spinbad',
      'DJ Sat-One',
      'DJ R-Tistic',
      'DJ RL',
      'DJ Bo Bliz',
      'DJ Gary O',
      'DJ Miz',
      'DJ Revolution',
      'DJ Lean Wit It',
      'DJ Young Sav',
      'DJ Doc B',
    ],
    top20Producers: [
      'Questlove',
      'DJ Jazzy Jeff',
      'Don Cannon',
      'F1LTHY',
      'Jahlil Beats',
      'Oogie Mane',
      'Brandon Finessin',
      'Maaly Raw',
      'Pop Wansel',
      'Carvin & Ivan',
      'Stoupe the Enemy of Mankind',
      'Dougie on the Beat',
      'Nick Papz',
      'Papamitrou',
      'Beat Billionaire',
      'The Heatmakerz',
      "Lil' C",
      'Working on Dying',
      'DJ Drama',
      'Tone the Goat',
    ],
    cultureSpots: [
      { name: 'Sigma Sound Studios Legacy', category: 'studio', neighborhood: 'Center City', note: 'Philly Sound landmark turned hip-hop & neo-soul touchstone' },
      { name: 'MilkBoy the Studio', category: 'studio', neighborhood: 'Center City', note: 'Active Philly recording studio serving local & touring artists' },
      { name: 'Dream Chasers Records', category: 'label', neighborhood: 'North Philadelphia', note: 'Meek Mill flagship Philly label & talent platform' },
      { name: 'State Property / Philly Indie Legacy', category: 'label', neighborhood: 'South & North Philly', note: 'Historic Philly street-lyricism & Roc-A-Fella roots' },
      { name: 'Power 99 (WUSL 98.9)', category: 'mediaRadioPodcast', neighborhood: 'Bala Cynwyd / Philly', note: 'Iconic Philadelphia hip-hop radio & Powerhouse institution' },
      { name: 'Million Dollaz Worth of Game', category: 'mediaRadioPodcast', neighborhood: 'Philadelphia', note: 'Gillie Da Kid & Wallo267 flagship Philly hip-hop podcast' },
      { name: 'The Fillmore Philadelphia', category: 'venueClub', neighborhood: 'Fishtown', note: 'Premier Philly concert room for hip-hop tours' },
      { name: 'Theatre of Living Arts (TLA)', category: 'venueClub', neighborhood: 'South Street', note: 'Historic South Street venue breaking Philly & underground MCs' },
      { name: 'Lapstone & Hammer', category: 'streetwear', neighborhood: 'Center City', note: 'Boutique Philadelphia sneaker & menswear storefront' },
      { name: 'Mitchell & Ness Flagship', category: 'streetwear', neighborhood: 'Center City', note: '1904-founded Philly heritage jerseys & streetwear institution' },
    ],
  },
};

interface FamilyTreeEntry {
  artistName: string;
  citySlug: string;
  era: string;
  mentors: readonly string[];
  peers: readonly string[];
  followers: readonly string[];
  story: string;
}

const CURATED_FAMILY_TREES: Readonly<Record<string, FamilyTreeEntry>> = {
  'outkast': {
    artistName: 'OutKast',
    citySlug: 'atlanta',
    era: '1992–Present',
    mentors: ['James Brown', 'Parliament-Funkadelic', 'Ray Charles', 'Goodie Mob (Dungeon Family)'],
    peers: ['Goodie Mob', 'UGK', 'Eightball & MJG', 'Organized Noize'],
    followers: ['Future', 'Killer Mike', 'JID', 'Young Thug', 'EarthGang'],
    story: 'East Point basements merged Georgia soul and P-Funk into Southern hip-hop’s defining lineage.',
  },
  'future': {
    artistName: 'Future',
    citySlug: 'atlanta',
    era: '2010–Present',
    mentors: ['Rico Wade (Dungeon Family)', 'OutKast', 'Gucci Mane', 'T-Pain'],
    peers: ['Young Thug', 'Migos', '2 Chainz', 'Gucci Mane'],
    followers: ['Lil Baby', 'Gunna', 'Playboi Carti', 'Juice WRLD', 'Don Toliver'],
    story: 'Dungeon Family second-generation melodic trap architect reshaping global rap cadence.',
  },
  'tupac shakur': {
    artistName: 'Tupac Shakur',
    citySlug: 'los_angeles',
    era: '1991–1996',
    mentors: ['Ma Rainey', 'Marvin Gaye', 'Digital Underground', 'Public Enemy'],
    peers: ['Snoop Dogg', 'Dr. Dre', 'Scarface', 'The Notorious B.I.G.'],
    followers: ['Kendrick Lamar', 'Nipsey Hussle', 'Eminem', 'Nas', 'Meek Mill'],
    story: 'Poetic West Coast storyteller bridging soul testimony, activism, and West Coast hip-hop.',
  },
  'kendrick lamar': {
    artistName: 'Kendrick Lamar',
    citySlug: 'los_angeles',
    era: '2004–Present',
    mentors: ['Tupac Shakur', 'Dr. Dre', 'Snoop Dogg', 'Ma Rainey'],
    peers: ['ScHoolboy Q', 'J. Cole', 'Jay Rock', 'Vince Staples'],
    followers: ['Baby Keem', 'JID', 'Rapsody', 'Roddy Ricch'],
    story: 'Compton Pulitzer lyricist fusing West Coast G-funk roots with jazz and conscious storytelling.',
  },
  'nas': {
    artistName: 'Nas',
    citySlug: 'new_york',
    era: '1991–Present',
    mentors: ['Rakim', 'Kool G Rap', 'Olu Dara (Jazz)', 'Large Professor'],
    peers: ['The Notorious B.I.G.', 'Jay-Z', 'Mobb Deep', 'Wu-Tang Clan'],
    followers: ['Joey Bada$$', 'Kendrick Lamar', 'J. Cole', 'Dave East'],
    story: 'Queensbridge poet carrying jazz brass and golden-era Rakim cadence into modern NYC rap.',
  },
  'j dilla': {
    artistName: 'J Dilla',
    citySlug: 'detroit',
    era: '1992–2006',
    mentors: ['Stevie Wonder', 'A Tribe Called Quest', 'Pete Rock', 'Parliament-Funkadelic'],
    peers: ['Slum Village', 'Questlove', 'Madlib', 'Common', 'Erykah Badu'],
    followers: ['Kanye West', 'Danny Brown', 'Joey Bada$$', 'Flying Lotus'],
    story: 'Detroit unquantized beat pioneer whose MPC swing rewired hip-hop production worldwide.',
  },
  'young dolph': {
    artistName: 'Young Dolph',
    citySlug: 'memphis',
    era: '2008–2021',
    mentors: ['8Ball & MJG', 'Three 6 Mafia', 'Project Pat', 'Gucci Mane'],
    peers: ['Yo Gotti', 'Juicy J', 'Moneybagg Yo'],
    followers: ['Key Glock', 'Big Moochie Grape', 'Kenny Muney'],
    story: 'Castalia South Memphis independent blueprint builder behind Paper Route Empire.',
  },
  'dj screw': {
    artistName: 'DJ Screw',
    citySlug: 'houston',
    era: '1990–2000',
    mentors: ['Geto Boys', 'Zapp & Roger', 'Isaac Hayes', 'UGK'],
    peers: ['Fat Pat', 'Big Moe', 'Lil’ Keke', 'Pimp C', 'Bun B'],
    followers: ['Travis Scott', 'Paul Wall', 'A$AP Rocky', 'Megan Thee Stallion'],
    story: 'Southside Houston pioneer of Chopped & Screwed turntablism and Screwed Up Click culture.',
  },
  'kanye west': {
    artistName: 'Kanye West',
    citySlug: 'chicago',
    era: '1996–Present',
    mentors: ['No I.D.', 'J Dilla', 'Common', 'Aretha Franklin'],
    peers: ['Jay-Z', 'Common', 'Twista', 'Lupe Fiasco'],
    followers: ['Chance the Rapper', 'Travis Scott', 'Juice WRLD', 'Playboi Carti'],
    story: 'Chicago chipmunk-soul producer turned stadium auteur bridging gospel choirs and 808s.',
  },
  'meek mill': {
    artistName: 'Meek Mill',
    citySlug: 'philadelphia',
    era: '2008–Present',
    mentors: ['Beanie Sigel', 'Freeway', 'Rick Ross', 'Tupac Shakur'],
    peers: ['Wale', 'Big Sean', 'Nipsey Hussle'],
    followers: ['Lil Uzi Vert', 'Kur', 'OT7 Quanny', 'Lil Snupe'],
    story: 'North Philadelphia battle-bred voice carrying State Property intensity into Dream Chasers.',
  },
  'rick ross': {
    artistName: 'Rick Ross',
    citySlug: 'miami',
    era: '2006–Present',
    mentors: ['Trick Daddy', 'Uncle Luke', 'Scarface', 'The Notorious B.I.G.'],
    peers: ['T.I.', 'Jeezy', 'DJ Khaled', 'Lil Wayne'],
    followers: ['Meek Mill', 'Wale', 'Gunplay', 'Denzel Curry'],
    story: 'Carol City Miami luxury-soul architect uniting South Florida bass with cinematic beats.',
  },
  'mo3': {
    artistName: 'MO3',
    citySlug: 'dallas',
    era: '2014–2020',
    mentors: ['Boosie Badazz', 'Z-Ro', 'Erykah Badu', 'The D.O.C.'],
    peers: ['Yella Beezy', 'Trapboy Freddy', 'Kevin Gates'],
    followers: ['BigXthaPlug', 'Lil Loaded', 'C. Struggles'],
    story: 'North Dallas melodic street-soul voice bridging Texas pain rap and Southern choir hooks.',
  },
};

// ─────────────────────────── Internal Helpers ───────────────────────────

function sha256Hex(raw: string): string {
  return crypto.createHash('sha256').update(raw).digest('hex');
}

function hmacHex(secret: string, payload: string): string {
  return crypto.createHmac('sha256', secret).update(payload).digest('hex');
}

function toIsoString(raw: unknown): string | null {
  if (raw instanceof Date) return raw.toISOString();
  if (typeof raw === 'string' && raw.trim().length > 0) return raw.trim();
  if (typeof raw === 'object' && raw !== null && 'toDate' in raw) {
    const fn = (raw as { toDate: unknown }).toDate;
    if (typeof fn === 'function') {
      const d = fn.call(raw);
      if (d instanceof Date && !Number.isNaN(d.getTime())) {
        return d.toISOString();
      }
    }
  }
  return null;
}

export function scrubFreeTextPii(raw: string): string {
  return raw
    .replace(/\b\d{3}[-.\s]?\d{2}[-.\s]?\d{4}\b/g, '[redacted]')
    .replace(/\b(?:\+?1[-.\s]?)?\(?\d{3}\)?[-.\s]?\d{3}[-.\s]?\d{4}\b/g, '[redacted-phone]')
    .replace(/[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}/g, '[redacted-email]')
    .replace(/https?:\/\/\S+/gi, '[link-removed]')
    .replace(/\s+/g, ' ')
    .trim();
}

function findForbiddenPiiKey(value: unknown, depth: number = 0): string | null {
  if (depth > 5 || value === null || value === undefined) return null;
  if (Array.isArray(value)) {
    for (const item of value) {
      const hit = findForbiddenPiiKey(item, depth + 1);
      if (hit !== null) return hit;
    }
    return null;
  }
  const rec = asRecord(value);
  if (rec === null) return null;
  for (const [k, v] of Object.entries(rec)) {
    if (FORBIDDEN_PII_KEYS.has(k.toLowerCase())) return k;
    const nested = findForbiddenPiiKey(v, depth + 1);
    if (nested !== null) return nested;
  }
  return null;
}

function containsBannedPolicyPhrase(value: unknown, depth: number = 0): boolean {
  if (depth > 5 || value === null || value === undefined) return false;
  if (typeof value === 'string') {
    return DISALLOWED_POLICY_PATTERNS.some((pattern) => pattern.test(value));
  }
  if (Array.isArray(value)) {
    return value.some((item) => containsBannedPolicyPhrase(item, depth + 1));
  }
  const rec = asRecord(value);
  if (rec === null) return false;
  return Object.values(rec).some((v) => containsBannedPolicyPhrase(v, depth + 1));
}

function sanitizeParamValue(value: unknown, depth: number = 0): unknown {
  if (depth > 4) return null;
  if (typeof value === 'string') return scrubFreeTextPii(value).slice(0, 240);
  if (typeof value === 'number' || typeof value === 'boolean') return value;
  if (Array.isArray(value)) {
    return value.slice(0, 25).map((v) => sanitizeParamValue(v, depth + 1));
  }
  const rec = asRecord(value);
  if (rec === null) return null;
  const out: Record<string, unknown> = {};
  for (const [k, v] of Object.entries(rec)) {
    if (!FORBIDDEN_PII_KEYS.has(k.toLowerCase())) {
      out[k] = sanitizeParamValue(v, depth + 1);
    }
  }
  return out;
}

export function normalizeAppDistroChannel(rawChannel: unknown): AppDistroChannel {
  if (typeof rawChannel !== 'string') return 'web';
  const cleaned = rawChannel.trim().toLowerCase();
  return CHANNEL_ALIAS_MAP[cleaned] ?? 'web';
}

export function normalizeCitySlug(rawCitySlug: unknown): string {
  if (typeof rawCitySlug !== 'string') return 'atlanta';
  const cleaned = rawCitySlug.trim().toLowerCase().replace(/\s+/g, '_');
  if (CITY_SLUG_ALIASES[cleaned] !== undefined) {
    return CITY_SLUG_ALIASES[cleaned];
  }
  return VALID_SLUG_PATTERN.test(cleaned) ? cleaned : 'atlanta';
}

// ───────────────────── 1. Registry ─────────────────────

function normalizeDynamicAppDoc(
  docId: string,
  data: Record<string, unknown>,
): AppDistroAppManifest | null {
  if (!VALID_ID_PATTERN.test(docId)) return null;
  const name = typeof data['name'] === 'string' && data['name'].trim().length > 0
    ? data['name'].trim()
    : null;
  if (name === null && docId !== HIPHOP_MAPS_APP_MANIFEST.appId) return null;

  const base = docId === HIPHOP_MAPS_APP_MANIFEST.appId ? HIPHOP_MAPS_APP_MANIFEST : null;
  const rawMessengers = asArray(data['supportedMessengers'])
    .map((m) => (typeof m === 'string' ? CHANNEL_ALIAS_MAP[m.trim().toLowerCase()] : undefined))
    .filter((m): m is AppDistroChannel => m !== undefined);

  const rawActions: AppDistroDeclaredAction[] = [];
  for (const item of asArray(data['declaredActions'])) {
    const rec = asRecord(item);
    if (rec === null) continue;
    const id = typeof rec['id'] === 'string' ? rec['id'].trim() : '';
    const label = typeof rec['label'] === 'string' ? rec['label'].trim() : id;
    if (!VALID_ID_PATTERN.test(id)) continue;
    const tierRaw = rec['minAuthTier'];
    const minAuthTier: 0 | 1 | 2 = tierRaw === 2 ? 2 : tierRaw === 1 ? 1 : 0;
    const schemaRec = asRecord(rec['paramsSchema']) ?? {};
    const paramsSchema: Record<string, string> = {};
    for (const [k, v] of Object.entries(schemaRec)) {
      if (typeof v === 'string') paramsSchema[k] = v;
    }
    rawActions.push({
      id,
      label,
      description: typeof rec['description'] === 'string' ? rec['description'].trim() : label,
      minAuthTier,
      paramsSchema,
      isDigitalSku: rec['isDigitalSku'] === true,
    });
  }

  const rawRules: AppDistroBillingRule[] = [];
  for (const item of asArray(data['billingRouterRules'])) {
    const rec = asRecord(item);
    if (rec === null) continue;
    const channel = typeof rec['channel'] === 'string' ? rec['channel'].trim() : '';
    const railRaw = typeof rec['rail'] === 'string' ? rec['rail'].trim() : '';
    if (
      channel.length > 0 &&
      (railRaw === 'stripe_payment_element' ||
        railRaw === 'telegram_stars' ||
        railRaw === 'apple_iap' ||
        railRaw === 'discord_sku')
    ) {
      rawRules.push({
        channel,
        rail: railRaw,
        notes: typeof rec['notes'] === 'string' ? rec['notes'].trim() : '',
      });
    }
  }

  const appStoreOrigin = getAppStore411Origin();
  const hiphopOrigin = getHipHopMapsOrigin();
  const rankNum =
    typeof data['rank'] === 'number' && Number.isFinite(data['rank'])
      ? Math.max(1, Math.floor(data['rank']))
      : base?.rank ?? 100;

  return {
    appId: docId,
    rank: rankNum,
    isFlagship: docId === HIPHOP_MAPS_APP_MANIFEST.appId || data['isFlagship'] === true,
    name: name ?? base?.name ?? docId,
    tagline:
      typeof data['tagline'] === 'string' && data['tagline'].trim().length > 0
        ? data['tagline'].trim()
        : base?.tagline ?? 'Messenger-native 411 AppStore experience',
    protocol:
      typeof data['protocol'] === 'string' && data['protocol'].trim().length > 0
        ? data['protocol'].trim()
        : APPDISTRO_PROTOCOL,
    supportedMessengers:
      rawMessengers.length > 0 ? rawMessengers : base?.supportedMessengers ?? SUPPORTED_MESSENGERS,
    entryUrl:
      typeof data['entryUrl'] === 'string' && data['entryUrl'].startsWith('https://')
        ? data['entryUrl'].trim()
        : base?.entryUrl ?? `${appStoreOrigin}/d/${docId}/featured`,
    microShellUrl:
      typeof data['microShellUrl'] === 'string' && data['microShellUrl'].startsWith('https://')
        ? data['microShellUrl'].trim()
        : base?.microShellUrl ?? `${appStoreOrigin}/d/${docId}/`,
    allowedOrigins: base?.allowedOrigins ?? APPSTORE_411_ALLOWED_ORIGINS,
    declaredActions:
      rawActions.length > 0
        ? rawActions
        : base?.declaredActions ?? [
            {
              id: 'open_card',
              label: 'Open App Card',
              description: 'Executes default third-party 411 AppStore receipt card.',
              minAuthTier: 0,
              paramsSchema: { itemId: 'string (optional)' },
            },
          ],
    billingRouterRules:
      rawRules.length > 0 ? rawRules : base?.billingRouterRules ?? HIPHOP_MAPS_APP_MANIFEST.billingRouterRules,
    safety: base?.safety ?? {
      previewFaces: false,
      presumedInnocent: false,
      removalUrl: `${hiphopOrigin}/removal.html`,
      removalFee: 0,
    },
    source: base !== null ? 'builtin' : 'firestore',
  };
}

interface QueryableCollectionLike {
  get?: () => Promise<{
    docs: ReadonlyArray<{ id: string; data: () => Record<string, unknown> }>;
  }>;
}

export async function getAppDistroCatalog(
  db: FirebaseFirestore.Firestore,
): Promise<AppDistroAppManifest[]> {
  const appsMap = new Map<string, AppDistroAppManifest>();
  appsMap.set(HIPHOP_MAPS_APP_MANIFEST.appId, HIPHOP_MAPS_APP_MANIFEST);

  try {
    const col = db.collection('appdistro_apps') as unknown as QueryableCollectionLike;
    if (typeof col.get === 'function') {
      const snap = await col.get();
      for (const doc of snap.docs) {
        const normalized = normalizeDynamicAppDoc(doc.id, asRecord(doc.data()) ?? {});
        if (normalized !== null) {
          appsMap.set(normalized.appId, normalized);
        }
      }
    }
  } catch {
    // Graceful fallback: built-in flagship App #1 remains available even if catalog query fails.
  }

  return Array.from(appsMap.values()).sort((a, b) => a.rank - b.rank || a.appId.localeCompare(b.appId));
}

export async function getAppDistroApp(
  db: FirebaseFirestore.Firestore,
  rawAppId: string,
): Promise<AppDistroAppManifest | null> {
  const appId = rawAppId.trim().toLowerCase();
  if (!VALID_SLUG_PATTERN.test(appId)) return null;

  try {
    const snap = await db.collection('appdistro_apps').doc(appId).get();
    if (snap.exists) {
      const normalized = normalizeDynamicAppDoc(appId, asRecord(snap.data()) ?? {});
      if (normalized !== null) return normalized;
    }
  } catch {
    // Fall back to built-in catalog on transient read failure.
  }

  return appId === HIPHOP_MAPS_APP_MANIFEST.appId ? HIPHOP_MAPS_APP_MANIFEST : null;
}

// ───────────────────── 2. Progressive Identity ─────────────────────

export function resolveAppDistroIdentity(input: AppDistroIdentityInput): AppDistroIdentity {
  const channel = normalizeAppDistroChannel(input.channel);
  const signingSecret = input.signingSecret ?? 'appdistro-cap-v1-guest-signer';

  const uid = typeof input.uid === 'string' && VALID_ID_PATTERN.test(input.uid.trim())
    ? input.uid.trim()
    : null;
  if (uid !== null) {
    const capUid = `cap_t2_${sha256Hex(`t2:${uid}`).slice(0, 16)}`;
    return {
      capUid,
      tier: 't2_passkey',
      tierLevel: 2,
      channel,
      verified: true,
      signedToken: `t2.${capUid}.${hmacHex(signingSecret, capUid).slice(0, 24)}`,
      linkedUid: uid,
    };
  }

  const messengerAuthRaw =
    typeof input.messengerAuth === 'string' && input.messengerAuth.trim().length >= 8
      ? input.messengerAuth.trim()
      : null;
  if (messengerAuthRaw !== null) {
    const messengerHash = sha256Hex(`t1:${channel}:${messengerAuthRaw}`).slice(0, 16);
    const capUid = `cap_t1_${channel}_${messengerHash}`;
    return {
      capUid,
      tier: 't1_messenger',
      tierLevel: 1,
      channel,
      verified: true,
      signedToken: `t1.${capUid}.${hmacHex(signingSecret, capUid).slice(0, 24)}`,
      linkedUid: null,
    };
  }

  const rawGuest =
    typeof input.guestId === 'string' && VALID_ID_PATTERN.test(input.guestId.trim())
      ? input.guestId.trim()
      : typeof input.capToken === 'string' && VALID_ID_PATTERN.test(input.capToken.trim())
        ? input.capToken.trim()
        : `anon_${crypto.randomBytes(6).toString('hex')}`;
  const capUid = `cap_t0_${sha256Hex(`t0:${rawGuest}`).slice(0, 16)}`;
  return {
    capUid,
    tier: 't0_guest',
    tierLevel: 0,
    channel,
    verified: false,
    signedToken: `t0.${capUid}.${hmacHex(signingSecret, capUid).slice(0, 24)}`,
    linkedUid: null,
  };
}

// ───────────────────── 3. Billing Router ─────────────────────

export function resolveAppDistroBillingRail(
  channel: AppDistroChannel,
  _isDigitalSku: boolean = true,
): AppDistroBillingRail {
  switch (channel) {
    case 'telegram':
      return 'telegram_stars';
    case 'imessage':
      return 'apple_iap';
    case 'discord':
      return 'discord_sku';
    case 'whatsapp':
    case 'rcs':
    case 'sms':
    case 'web':
    default:
      return 'stripe_payment_element';
  }
}

// ───────────────────── 4. Permissions & Policy Gate ─────────────────────

export async function evaluateAppDistroPermission(deps: {
  db: FirebaseFirestore.Firestore;
  app: AppDistroAppManifest;
  actionId: string;
  identity: AppDistroIdentity;
  rawParams: unknown;
  now: Date;
}): Promise<AppDistroPermissionResult> {
  const { db, app, actionId, identity, rawParams, now } = deps;

  const declared = app.declaredActions.find((a) => a.id === actionId);
  if (declared === undefined) {
    return {
      allowed: false,
      statusCode: 400,
      reason: `Unsupported action "${actionId}" for app "${app.appId}".`,
      sanitizedParams: {},
    };
  }

  if (identity.tierLevel < declared.minAuthTier) {
    return {
      allowed: false,
      statusCode: 403,
      reason: `Action "${actionId}" requires identity tier >= ${declared.minAuthTier}.`,
      sanitizedParams: {},
    };
  }

  const piiKey = findForbiddenPiiKey(rawParams);
  if (piiKey !== null) {
    return {
      allowed: false,
      statusCode: 400,
      reason: `PII field "${piiKey}" is not permitted in 411 AppStore action params.`,
      sanitizedParams: {},
    };
  }

  if (containsBannedPolicyPhrase(rawParams)) {
    return {
      allowed: false,
      statusCode: 400,
      reason: 'Request violates 411 AppStore civic transparency & store compliance policy.',
      sanitizedParams: {},
    };
  }

  const sanitizedRaw = sanitizeParamValue(rawParams);
  const sanitizedParams = asRecord(sanitizedRaw) ?? {};

  // Rate-limit check per capUid (gracefully tolerates mock/transaction state)
  const rateRef = db.collection('appdistro_rate_limits').doc(sha256Hex(`${app.appId}:${identity.capUid}`).slice(0, 24));
  try {
    const rateLimited = await db.runTransaction(async (tx) => {
      const snap = await tx.get(rateRef);
      const existing = snap.exists ? asRecord(snap.data()) : null;
      const windowStartMs =
        typeof existing?.['windowStartMs'] === 'number' ? existing['windowStartMs'] : 0;
      const prevCount = typeof existing?.['count'] === 'number' ? existing['count'] : 0;
      const sameWindow = now.getTime() - windowStartMs < RATE_LIMIT_WINDOW_MS;
      if (sameWindow && prevCount >= MAX_EXECUTIONS_PER_WINDOW) {
        return true;
      }
      tx.set(
        rateRef,
        {
          capUid: identity.capUid,
          appId: app.appId,
          windowStartMs: sameWindow ? windowStartMs : now.getTime(),
          count: sameWindow ? prevCount + 1 : 1,
          updatedAt: now,
        },
        { merge: true },
      );
      return false;
    });
    if (rateLimited) {
      return {
        allowed: false,
        statusCode: 429,
        reason: '411 AppStore action rate limit reached. Please wait a few minutes and try again.',
        sanitizedParams: {},
      };
    }
  } catch {
    // Do not block reads if rate-limit counter transiently fails.
  }

  return {
    allowed: true,
    statusCode: 200,
    sanitizedParams,
  };
}

// ───────────────────── 5. Action Handlers & Receipt Synthesis ─────────────────────

interface ActionBuildSuccess {
  ok: true;
  title: string;
  subtitle: string;
  cityLabel: string;
  highlights: string[];
  ctaUrl: string;
  isRedacted: boolean;
  presumedInnocentNotice: string | null;
}

interface ActionBuildError {
  ok: false;
  statusCode: number;
  error: string;
}

type ActionBuildOutput = ActionBuildSuccess | ActionBuildError;

function buildCityTop20Action(params: Record<string, unknown>): ActionBuildOutput {
  const hiphopOrigin = getHipHopMapsOrigin();
  const citySlug = normalizeCitySlug(params['citySlug'] ?? params['city']);
  const city = TOP_10_HIPHOP_CITIES[citySlug] ?? TOP_10_HIPHOP_CITIES['atlanta'];
  const highlights = city.top20Rappers.map((artist, idx) => `#${idx + 1} ${artist}`);

  return {
    ok: true,
    title: `Top 20 ${city.cityName} Rappers`,
    subtitle: `${city.sceneTagline} • Ranked in HipHop Maps`,
    cityLabel: `${city.cityName}, ${city.stateCode}`,
    highlights,
    ctaUrl: `${hiphopOrigin}/app/#/roots?city=${encodeURIComponent(city.citySlug)}`,
    isRedacted: false,
    presumedInnocentNotice: null,
  };
}

function buildCityTop20DjsAction(params: Record<string, unknown>): ActionBuildOutput {
  const hiphopOrigin = getHipHopMapsOrigin();
  const citySlug = normalizeCitySlug(params['citySlug'] ?? params['city']);
  const city = TOP_10_HIPHOP_CITIES[citySlug] ?? TOP_10_HIPHOP_CITIES['atlanta'];
  const highlights = city.top20Djs.map((dj, idx) => `#${idx + 1} ${dj}`);

  return {
    ok: true,
    title: `Top 20 ${city.cityName} DJs`,
    subtitle: `${city.sceneTagline} • Top 20 DJs Ranked in HipHop Maps`,
    cityLabel: `${city.cityName}, ${city.stateCode}`,
    highlights,
    ctaUrl: `${hiphopOrigin}/app/#/map`,
    isRedacted: false,
    presumedInnocentNotice: null,
  };
}

function buildCityTop20ProducersAction(params: Record<string, unknown>): ActionBuildOutput {
  const hiphopOrigin = getHipHopMapsOrigin();
  const citySlug = normalizeCitySlug(params['citySlug'] ?? params['city']);
  const city = TOP_10_HIPHOP_CITIES[citySlug] ?? TOP_10_HIPHOP_CITIES['atlanta'];
  const highlights = city.top20Producers.map((producer, idx) => `#${idx + 1} ${producer}`);

  return {
    ok: true,
    title: `Top 20 ${city.cityName} Producers`,
    subtitle: `${city.sceneTagline} • Top 20 Producers Ranked in HipHop Maps`,
    cityLabel: `${city.cityName}, ${city.stateCode}`,
    highlights,
    ctaUrl: `${hiphopOrigin}/app/#/map`,
    isRedacted: false,
    presumedInnocentNotice: null,
  };
}

function buildFamilyTreeAction(params: Record<string, unknown>): ActionBuildOutput {
  const hiphopOrigin = getHipHopMapsOrigin();
  const rawArtist =
    typeof params['artistName'] === 'string' && params['artistName'].trim().length > 0
      ? params['artistName'].trim()
      : 'OutKast';
  const requestedCitySlug = normalizeCitySlug(params['citySlug'] ?? params['city']);
  const key = rawArtist.toLowerCase();

  let entry: FamilyTreeEntry | null = CURATED_FAMILY_TREES[key] ?? null;
  if (entry === null) {
    for (const [k, v] of Object.entries(CURATED_FAMILY_TREES)) {
      if (k.includes(key) || key.includes(k)) {
        entry = v;
        break;
      }
    }
  }

  if (entry !== null) {
    const city = TOP_10_HIPHOP_CITIES[entry.citySlug] ?? TOP_10_HIPHOP_CITIES['atlanta'];
    return {
      ok: true,
      title: `${entry.artistName} — HipHop Family Tree`,
      subtitle: `${entry.story} (${entry.era})`,
      cityLabel: `${city.cityName}, ${city.stateCode}`,
      highlights: [
        `Mentors / Roots: ${entry.mentors.join(', ')}`,
        `Era Peers: ${entry.peers.join(', ')}`,
        `Descendants / Followers: ${entry.followers.join(', ')}`,
        `Origin City: ${city.cityName}, ${city.stateCode} (${entry.era})`,
      ],
      ctaUrl: `${hiphopOrigin}/app/#/roots?artist=${encodeURIComponent(entry.artistName)}`,
      isRedacted: false,
      presumedInnocentNotice: null,
    };
  }

  const city = TOP_10_HIPHOP_CITIES[requestedCitySlug] ?? TOP_10_HIPHOP_CITIES['atlanta'];
  const localAnchors = city.top20Rappers.slice(0, 3);
  return {
    ok: true,
    title: `${rawArtist} — HipHop Family Tree`,
    subtitle: `Cited influence lineage & ${city.cityName} cultural roots in HipHop Maps.`,
    cityLabel: `${city.cityName}, ${city.stateCode}`,
    highlights: [
      `City Roots Anchor: ${localAnchors.join(', ')}`,
      `Sound Lineage: Blues & Gospel -> ${city.cityName} Hip-Hop`,
      `Explore interactive mentors, peers & 30s previews inside HipHop Family Tree`,
    ],
    ctaUrl: `${hiphopOrigin}/app/#/roots?artist=${encodeURIComponent(rawArtist)}`,
    isRedacted: false,
    presumedInnocentNotice: null,
  };
}

function normalizeCultureCategory(
  raw: unknown,
): 'all' | 'studio' | 'label' | 'mediaRadioPodcast' | 'venueClub' | 'streetwear' {
  if (typeof raw !== 'string') return 'all';
  const cleaned = raw.trim().toLowerCase();
  if (cleaned === 'studio' || cleaned === 'studios') return 'studio';
  if (cleaned === 'label' || cleaned === 'labels') return 'label';
  if (
    cleaned === 'mediaradiopodcast' ||
    cleaned === 'media' ||
    cleaned === 'radio' ||
    cleaned === 'podcast' ||
    cleaned === 'podcasts'
  ) {
    return 'mediaRadioPodcast';
  }
  if (cleaned === 'venueclub' || cleaned === 'venue' || cleaned === 'venues' || cleaned === 'club') {
    return 'venueClub';
  }
  if (cleaned === 'streetwear' || cleaned === 'fashion' || cleaned === 'sneakers') {
    return 'streetwear';
  }
  return 'all';
}

const CATEGORY_LABELS: Readonly<Record<CultureSpotSeed['category'], string>> = {
  studio: 'Studio',
  label: 'Label',
  mediaRadioPodcast: 'Media / Radio / Podcast',
  venueClub: 'Venue / Club',
  streetwear: 'Streetwear',
};

function buildCultureSpotsAction(params: Record<string, unknown>): ActionBuildOutput {
  const hiphopOrigin = getHipHopMapsOrigin();
  const citySlug = normalizeCitySlug(params['citySlug'] ?? params['city']);
  const category = normalizeCultureCategory(params['category']);
  const city = TOP_10_HIPHOP_CITIES[citySlug] ?? TOP_10_HIPHOP_CITIES['atlanta'];

  const spots =
    category === 'all'
      ? city.cultureSpots
      : city.cultureSpots.filter((s) => s.category === category);
  const categoryTitle = category === 'all' ? 'Culture Spots' : `${CATEGORY_LABELS[category]} Spots`;
  const highlights = spots.map(
    (s) => `${s.name} [${CATEGORY_LABELS[s.category]} • ${s.neighborhood}] — ${s.note}`,
  );

  return {
    ok: true,
    title: `${city.cityName} Hip-Hop ${categoryTitle}`,
    subtitle: `Studios, Labels, Radio/Podcasts, Venues & Streetwear across ${city.cityName}, ${city.stateCode}`,
    cityLabel: `${city.cityName}, ${city.stateCode}`,
    highlights,
    ctaUrl: `${hiphopOrigin}/app/#/culture?city=${encodeURIComponent(city.citySlug)}`,
    isRedacted: false,
    presumedInnocentNotice: null,
  };
}

function buildSonicDnaAction(params: Record<string, unknown>): ActionBuildOutput {
  const rawArtists = asArray(params['artists'])
    .filter((a): a is string => typeof a === 'string' && a.trim().length > 0)
    .map((a) => a.trim())
    .slice(0, 12);

  const artists = rawArtists.length > 0 ? rawArtists : ['Ma Rainey', 'OutKast', 'Kendrick Lamar'];
  const joined = artists.join(' ').toLowerCase();

  let southernPct = 36;
  let eastPct = 24;
  let westPct = 22;
  let midwestPct = 18;

  if (joined.includes('outkast') || joined.includes('future') || joined.includes('dolph') || joined.includes('screw')) {
    southernPct = 44;
    eastPct = 20;
    westPct = 20;
    midwestPct = 16;
  } else if (joined.includes('nas') || joined.includes('biggie') || joined.includes('jay-z')) {
    eastPct = 44;
    southernPct = 24;
    westPct = 18;
    midwestPct = 14;
  } else if (joined.includes('kendrick') || joined.includes('tupac') || joined.includes('nipsey')) {
    westPct = 42;
    southernPct = 26;
    eastPct = 18;
    midwestPct = 14;
  }

  return {
    ok: true,
    title: 'Sonic DNA Passport',
    subtitle: `Lineage genome mapped from ${artists.slice(0, 4).join(', ')}`,
    cityLabel: 'CROSS-COAST LINEAGE',
    highlights: [
      `${southernPct}% Southern Blues, Soul & Trap (Atlanta / Memphis / Houston)`,
      `${eastPct}% East Coast Boom-Bap & Jazz Rap (New York / Philadelphia)`,
      `${westPct}% West Coast G-Funk & Storytelling (Los Angeles)`,
      `${midwestPct}% Midwest Swing & Soul-Sample Craft (Chicago / Detroit)`,
      `Earliest Root: Ma Rainey (1923) -> ${artists[artists.length - 1] ?? 'Kendrick Lamar'}`,
    ],
    ctaUrl: `${getHipHopMapsOrigin()}/app/#/roots`,
    isRedacted: false,
    presumedInnocentNotice: null,
  };
}

async function buildLivePinShareAction(
  db: FirebaseFirestore.Firestore,
  params: Record<string, unknown>,
): Promise<ActionBuildOutput> {
  const hiphopOrigin = getHipHopMapsOrigin();
  const pinId = typeof params['pinId'] === 'string' ? params['pinId'].trim() : '';
  if (!VALID_ID_PATTERN.test(pinId)) {
    return { ok: false, statusCode: 400, error: 'Valid pinId is required for live_pin_share.' };
  }

  const snap = await db.collection('live_pins').doc(pinId).get();
  if (!snap.exists) {
    return { ok: false, statusCode: 404, error: 'Live Pin not found.' };
  }

  const data = asRecord(snap.data()) ?? {};
  const isRedacted = data['isRedacted'] === true;
  const targetType = typeof data['targetType'] === 'string' ? data['targetType'] : 'pin';
  const cityName = typeof data['cityName'] === 'string' ? data['cityName'].trim() : '';
  const stateCode = typeof data['stateCode'] === 'string' ? data['stateCode'].trim() : '';
  const cityLabel = [cityName, stateCode].filter(Boolean).join(', ') || 'HIPHOP MAPS LIVE';

  if (isRedacted) {
    return {
      ok: true,
      title: 'Record Removed Pending Verification',
      subtitle: 'This public record preview was removed under our 100% Free Record Removal policy.',
      cityLabel,
      highlights: [
        'Status: Redacted / Removed at zero cost',
        `Policy: 100% Free Record Removal at ${hiphopOrigin}/removal.html`,
      ],
      ctaUrl: `${hiphopOrigin}/removal.html`,
      isRedacted: true,
      presumedInnocentNotice: buildPresumedInnocentNotice(hiphopOrigin),
    };
  }

  const rawTitle =
    typeof data['title'] === 'string' && data['title'].trim().length > 0
      ? scrubFreeTextPii(data['title'])
      : 'HipHop Maps Live Pin';
  const rawSubtitle =
    typeof data['subtitle'] === 'string' && data['subtitle'].trim().length > 0
      ? scrubFreeTextPii(data['subtitle'])
      : 'Tap to vote & reply live inside any messenger with zero install.';
  const upvotes = typeof data['upvotes'] === 'number' && Number.isFinite(data['upvotes']) ? data['upvotes'] : 0;
  const commentCount =
    typeof data['commentCount'] === 'number' && Number.isFinite(data['commentCount'])
      ? data['commentCount']
      : 0;

  const isIncident = targetType === 'incident';
  const highlights = [
    `Thread Type: ${targetType.toUpperCase()}`,
    `Community Engagement: ${upvotes} upvotes · ${commentCount} live replies`,
    `Direct Thread: ${hiphopOrigin}/p/${pinId}`,
  ];
  if (isIncident) {
    highlights.push('Presumed innocent until proven guilty · 100% Free Record Removal');
  }

  return {
    ok: true,
    title: rawTitle,
    subtitle: rawSubtitle,
    cityLabel,
    highlights,
    ctaUrl: `${hiphopOrigin}/p/${encodeURIComponent(pinId)}`,
    isRedacted: false,
    presumedInnocentNotice: isIncident ? buildPresumedInnocentNotice(hiphopOrigin) : null,
  };
}

function buildThirdPartyAppReceipt(
  app: AppDistroAppManifest,
  actionId: string,
  params: Record<string, unknown>,
): ActionBuildSuccess {
  const cityLabel =
    typeof params['cityLabel'] === 'string' && params['cityLabel'].trim().length > 0
      ? params['cityLabel'].trim()
      : 'UNIVERSAL WEB';
  const paramEntries = Object.entries(params)
    .slice(0, 5)
    .map(([k, v]) => `${k}: ${String(v)}`);
  return {
    ok: true,
    title: `${app.name} — ${actionId}`,
    subtitle: app.tagline,
    cityLabel,
    highlights: paramEntries.length > 0 ? paramEntries : [`Executed ${actionId} via 411 AppStore`],
    ctaUrl: app.entryUrl,
    isRedacted: false,
    presumedInnocentNotice: null,
  };
}

// ───────────────────── 6. Public Execution & Receipt API ─────────────────────

export async function executeAppDistroAction(
  input: ExecuteAppDistroActionInput,
): Promise<ExecuteAppDistroActionResult> {
  const now = input.now ?? new Date();
  const appId =
    typeof input.appId === 'string' && input.appId.trim().length > 0
      ? input.appId.trim().toLowerCase()
      : HIPHOP_MAPS_APP_MANIFEST.appId;
  const actionId = typeof input.action === 'string' ? input.action.trim() : '';

  if (!VALID_SLUG_PATTERN.test(appId)) {
    return { ok: false, statusCode: 400, error: 'Invalid appId.' };
  }
  if (!VALID_ID_PATTERN.test(actionId)) {
    return { ok: false, statusCode: 400, error: 'Valid action is required.' };
  }

  const app = await getAppDistroApp(input.db, appId);
  if (app === null) {
    return { ok: false, statusCode: 404, error: `App "${appId}" is not registered in 411 AppStore.` };
  }

  const identity = resolveAppDistroIdentity({
    channel: input.channel,
    guestId: input.guestId,
    capToken: input.capToken,
    messengerAuth: input.messengerAuth,
    uid: input.uid,
    signingSecret: input.signingSecret,
  });

  const permission = await evaluateAppDistroPermission({
    db: input.db,
    app,
    actionId,
    identity,
    rawParams: input.params ?? {},
    now,
  });
  if (!permission.allowed) {
    return {
      ok: false,
      statusCode: permission.statusCode,
      error: permission.reason ?? 'Action denied by 411 AppStore permission policy.',
    };
  }

  let built: ActionBuildOutput;
  if (app.appId === HIPHOP_MAPS_APP_MANIFEST.appId) {
    switch (actionId) {
      case 'city_top20':
        built = buildCityTop20Action(permission.sanitizedParams);
        break;
      case 'city_top20_djs':
        built = buildCityTop20DjsAction(permission.sanitizedParams);
        break;
      case 'city_top20_producers':
        built = buildCityTop20ProducersAction(permission.sanitizedParams);
        break;
      case 'family_tree':
        built = buildFamilyTreeAction(permission.sanitizedParams);
        break;
      case 'culture_spots':
        built = buildCultureSpotsAction(permission.sanitizedParams);
        break;
      case 'sonic_dna':
        built = buildSonicDnaAction(permission.sanitizedParams);
        break;
      case 'live_pin_share':
        built = await buildLivePinShareAction(input.db, permission.sanitizedParams);
        break;
      default:
        built = { ok: false, statusCode: 400, error: `Unsupported action "${actionId}".` };
    }
  } else {
    built = buildThirdPartyAppReceipt(app, actionId, permission.sanitizedParams);
  }

  if (!built.ok) {
    return { ok: false, statusCode: built.statusCode, error: built.error };
  }

  const appStoreOrigin = getAppStore411Origin();
  const receiptId = `rcpt_${now.getTime().toString(36)}_${crypto.randomBytes(4).toString('hex')}`;
  const shareUrl = `${appStoreOrigin}/d/${encodeURIComponent(app.appId)}/${encodeURIComponent(receiptId)}`;
  const ogImageUrl = `${appStoreOrigin}/api/og/appdistro/${encodeURIComponent(app.appId)}/${encodeURIComponent(receiptId)}.png`;
  const billingRail = resolveAppDistroBillingRail(identity.channel, true);

  const receipt: AppDistroReceipt = {
    receiptId,
    appId: app.appId,
    appName: app.name,
    action: actionId,
    title: built.title,
    subtitle: built.subtitle,
    cityLabel: built.cityLabel,
    highlights: built.highlights,
    ctaUrl: built.ctaUrl,
    shareUrl,
    ogImageUrl,
    billingRail,
    stateRev: 1,
    capUid: identity.capUid,
    identityTier: identity.tier,
    channel: identity.channel,
    isRedacted: built.isRedacted,
    presumedInnocentNotice: built.presumedInnocentNotice,
    createdAt: now.toISOString(),
  };

  await input.db.collection('appdistro_receipts').doc(receiptId).set({
    ...receipt,
    highlights: [...receipt.highlights],
    createdAtTs: now,
  });

  return { ok: true, receipt, identity, app };
}

export function parseProducerDebateCitySlug(rawReceiptId: string): string | null {
  const cleaned = rawReceiptId.trim().toLowerCase();
  if (!cleaned.startsWith('debate-producers-')) return null;
  const rawCityPart = cleaned.slice('debate-producers-'.length);
  if (rawCityPart.length === 0) return 'atlanta';
  return normalizeCitySlug(rawCityPart);
}

export function parseDjDebateCitySlug(rawReceiptId: string): string | null {
  const cleaned = rawReceiptId.trim().toLowerCase();
  if (!cleaned.startsWith('debate-djs-') || cleaned.startsWith('debate-producers-')) return null;
  const rawCityPart = cleaned.slice('debate-djs-'.length);
  if (rawCityPart.length === 0) return 'atlanta';
  return normalizeCitySlug(rawCityPart);
}

export function parseDebateCitySlug(rawReceiptId: string): string | null {
  const cleaned = rawReceiptId.trim().toLowerCase();
  if (
    !cleaned.startsWith('debate-') ||
    cleaned.startsWith('debate-djs-') ||
    cleaned.startsWith('debate-producers-')
  ) {
    return null;
  }
  const rawCityPart = cleaned.slice('debate-'.length);
  if (rawCityPart.length === 0) return 'atlanta';
  return normalizeCitySlug(rawCityPart);
}

export function buildTop20ProducerDebateReceipt(rawCitySlug: string): AppDistroReceipt {
  const hiphopOrigin = getHipHopMapsOrigin();
  const appStoreOrigin = getAppStore411Origin();
  const citySlug = normalizeCitySlug(rawCitySlug);
  const city = TOP_10_HIPHOP_CITIES[citySlug] ?? TOP_10_HIPHOP_CITIES['atlanta'];
  const receiptId = `debate-producers-${city.citySlug}`;
  const shareUrl = `${appStoreOrigin}/d/hiphop-maps/${encodeURIComponent(receiptId)}`;
  const ogImageUrl = `${appStoreOrigin}/api/og/appdistro/hiphop-maps/${encodeURIComponent(receiptId)}.png`;

  return {
    receiptId,
    appId: HIPHOP_MAPS_APP_MANIFEST.appId,
    appName: HIPHOP_MAPS_APP_MANIFEST.name,
    action: 'top20_producers_debate',
    title: `${city.cityName.toUpperCase()} TOP 20 PRODUCERS`,
    subtitle: 'WHO MADE THE HARDEST BEATS? VOTE & DEBATE LIVE',
    cityLabel: `${city.cityName}, ${city.stateCode}`,
    highlights: city.top20Producers.map((producer, idx) => `#${idx + 1} ${producer}`),
    ctaUrl: `${hiphopOrigin}/app/#/map`,
    shareUrl,
    ogImageUrl,
    billingRail: 'stripe_payment_element',
    stateRev: 1,
    capUid: 'cap_t0_debate_producers',
    identityTier: 't0_guest',
    channel: 'web',
    isRedacted: false,
    presumedInnocentNotice: null,
    createdAt: new Date(0).toISOString(),
  };
}

export function buildTop20DjDebateReceipt(rawCitySlug: string): AppDistroReceipt {
  const hiphopOrigin = getHipHopMapsOrigin();
  const appStoreOrigin = getAppStore411Origin();
  const citySlug = normalizeCitySlug(rawCitySlug);
  const city = TOP_10_HIPHOP_CITIES[citySlug] ?? TOP_10_HIPHOP_CITIES['atlanta'];
  const receiptId = `debate-djs-${city.citySlug}`;
  const shareUrl = `${appStoreOrigin}/d/hiphop-maps/${encodeURIComponent(receiptId)}`;
  const ogImageUrl = `${appStoreOrigin}/api/og/appdistro/hiphop-maps/${encodeURIComponent(receiptId)}.png`;

  return {
    receiptId,
    appId: HIPHOP_MAPS_APP_MANIFEST.appId,
    appName: HIPHOP_MAPS_APP_MANIFEST.name,
    action: 'top20_djs_debate',
    title: `${city.cityName.toUpperCase()} TOP 20 DJS`,
    subtitle: 'WHO RUNS THE TURNTABLES? VOTE & DEBATE LIVE',
    cityLabel: `${city.cityName}, ${city.stateCode}`,
    highlights: city.top20Djs.map((dj, idx) => `#${idx + 1} ${dj}`),
    ctaUrl: `${hiphopOrigin}/app/#/map`,
    shareUrl,
    ogImageUrl,
    billingRail: 'stripe_payment_element',
    stateRev: 1,
    capUid: 'cap_t0_debate_djs',
    identityTier: 't0_guest',
    channel: 'web',
    isRedacted: false,
    presumedInnocentNotice: null,
    createdAt: new Date(0).toISOString(),
  };
}

export function buildTop20DebateReceipt(rawCitySlug: string): AppDistroReceipt {
  const hiphopOrigin = getHipHopMapsOrigin();
  const appStoreOrigin = getAppStore411Origin();
  const citySlug = normalizeCitySlug(rawCitySlug);
  const city = TOP_10_HIPHOP_CITIES[citySlug] ?? TOP_10_HIPHOP_CITIES['atlanta'];
  const receiptId = `debate-${city.citySlug}`;
  const shareUrl = `${appStoreOrigin}/d/hiphop-maps/${encodeURIComponent(receiptId)}`;
  const ogImageUrl = `${appStoreOrigin}/api/og/appdistro/hiphop-maps/${encodeURIComponent(receiptId)}.png`;

  return {
    receiptId,
    appId: HIPHOP_MAPS_APP_MANIFEST.appId,
    appName: HIPHOP_MAPS_APP_MANIFEST.name,
    action: 'top20_debate',
    title: `${city.cityName.toUpperCase()} TOP 20 RAPPERS`,
    subtitle: 'WHO DID WE MISS? VOTE & DEBATE LIVE',
    cityLabel: `${city.cityName}, ${city.stateCode}`,
    highlights: city.top20Rappers.map((artist, idx) => `#${idx + 1} ${artist}`),
    ctaUrl: `${hiphopOrigin}/app/#/map`,
    shareUrl,
    ogImageUrl,
    billingRail: 'stripe_payment_element',
    stateRev: 1,
    capUid: 'cap_t0_debate',
    identityTier: 't0_guest',
    channel: 'web',
    isRedacted: false,
    presumedInnocentNotice: null,
    createdAt: new Date(0).toISOString(),
  };
}

export function buildMessengerShareLinks(
  input: BuildMessengerShareLinksInput,
): MessengerShareLinks {
  const cleanUrl = input.url.trim().length > 0 ? input.url.trim() : getAppStore411Origin();
  const cleanText =
    input.text.trim().length > 0 ? input.text.trim() : 'Explore interactive receipts on 411 AppStore';
  const copyText = cleanText.includes(cleanUrl) ? cleanText : `${cleanText} ${cleanUrl}`;

  const whatsappUrl = `https://wa.me/?text=${encodeURIComponent(copyText)}`;
  const telegramShareUrl = `https://t.me/share/url?url=${encodeURIComponent(cleanUrl)}&text=${encodeURIComponent(cleanText)}`;
  const smsUrl = `sms:?&body=${encodeURIComponent(copyText)}`;

  let startParam = '411appstore';
  try {
    const parsed = new URL(cleanUrl);
    const dMatch = /^\/d\/([a-z0-9_-]+)\/([a-zA-Z0-9_-]+)/i.exec(parsed.pathname);
    if (dMatch?.[1] !== undefined && dMatch?.[2] !== undefined) {
      startParam = `${dMatch[1]}__${dMatch[2]}`.replace(/[^a-zA-Z0-9_-]/g, '_').slice(0, 64);
    } else {
      const pathSlug = parsed.pathname.replace(/^\/+|\/+$/g, '').replace(/[^a-zA-Z0-9_-]/g, '_');
      if (pathSlug.length > 0) {
        startParam = pathSlug.slice(0, 64);
      }
    }
  } catch {
    const fallbackSlug = cleanUrl.replace(/[^a-zA-Z0-9_-]/g, '_');
    if (fallbackSlug.length > 0) startParam = fallbackSlug.slice(0, 64);
  }

  const rawBot = typeof input.telegramBotUsername === 'string' ? input.telegramBotUsername : '';
  const sanitizedBot = rawBot.trim().replace(/^@+/, '').replace(/[^a-zA-Z0-9_]/g, '');
  const telegramMiniAppUrl =
    sanitizedBot.length >= 3
      ? `https://t.me/${sanitizedBot}?startapp=${encodeURIComponent(startParam)}`
      : telegramShareUrl;

  return {
    whatsappUrl,
    telegramShareUrl,
    telegramMiniAppUrl,
    smsUrl,
    copyText,
  };
}

function isPrivateOrDisallowedIpv4(host: string): boolean {
  const match = /^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$/.exec(host);
  if (match === null) return false;
  const octets = match.slice(1, 5).map((part) => Number(part));
  if (octets.some((o) => !Number.isInteger(o) || o < 0 || o > 255)) return true;
  const [a, b] = octets;
  if (a === 0 || a === 10 || a === 127) return true;
  if (a === 169 && b === 254) return true;
  if (a === 172 && b >= 16 && b <= 31) return true;
  if (a === 192 && b === 168) return true;
  if (a === 100 && b >= 64 && b <= 127) return true;
  if (a >= 224) return true;
  // Require a public hostname rather than raw IP literal for production web apps.
  return true;
}

export function isSafePublicHttpsUrl(rawUrl: string): boolean {
  if (rawUrl.length > 500) return false;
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
    host.length === 0 ||
    !host.includes('.') ||
    host === 'localhost' ||
    host.endsWith('.localhost') ||
    host.endsWith('.local') ||
    host.endsWith('.internal') ||
    host.endsWith('.arpa') ||
    host.endsWith('.home') ||
    host.endsWith('.lan') ||
    host.includes(':') ||
    host.startsWith('[') ||
    /^0x[0-9a-f]+$/i.test(host) ||
    /^\d+$/.test(host) ||
    isPrivateOrDisallowedIpv4(host)
  ) {
    return false;
  }
  return true;
}

function normalizeSubmissionActions(
  rawActions: unknown,
  appName: string,
): { ok: true; actions: AppDistroSubmissionActionSpec[] } | { ok: false; error: string } {
  if (rawActions === undefined || rawActions === null) {
    return {
      ok: true,
      actions: [
        {
          id: 'open_card',
          label: `Open ${appName}`,
          authTier: 0,
          params: ['itemId'],
          returnsReceipt: true,
        },
      ],
    };
  }
  if (!Array.isArray(rawActions)) {
    return { ok: false, error: 'actions must be an array when provided.' };
  }
  if (rawActions.length === 0) {
    return {
      ok: true,
      actions: [
        {
          id: 'open_card',
          label: `Open ${appName}`,
          authTier: 0,
          params: ['itemId'],
          returnsReceipt: true,
        },
      ],
    };
  }

  const out: AppDistroSubmissionActionSpec[] = [];
  for (const item of rawActions.slice(0, 12)) {
    if (typeof item === 'string') {
      const id = item.trim();
      if (!VALID_ID_PATTERN.test(id)) {
        return { ok: false, error: `Invalid action id "${id}".` };
      }
      if (containsBannedPolicyPhrase(id)) {
        return { ok: false, error: 'Submission violates 411 AppStore civic compliance policy.' };
      }
      out.push({
        id,
        label: id.replace(/[_-]+/g, ' '),
        authTier: 0,
        params: [],
        returnsReceipt: true,
      });
      continue;
    }

    const rec = asRecord(item);
    if (rec === null) {
      return { ok: false, error: 'Each action entry must be an action id string or object.' };
    }
    const id = typeof rec['id'] === 'string' ? rec['id'].trim() : '';
    if (!VALID_ID_PATTERN.test(id)) {
      return { ok: false, error: `Invalid action id "${id}".` };
    }
    const rawLabel = typeof rec['label'] === 'string' ? rec['label'].trim() : id;
    const label = rawLabel.length > 0 ? rawLabel.slice(0, 60) : id;
    const rawTier = rec['authTier'];
    const authTier: 0 | 1 | 2 = rawTier === 2 ? 2 : rawTier === 1 ? 1 : 0;
    const params = asArray(rec['params'])
      .filter((p): p is string => typeof p === 'string' && p.trim().length > 0)
      .map((p) => p.trim().slice(0, 40))
      .slice(0, 12);

    if (containsBannedPolicyPhrase({ id, label, params })) {
      return { ok: false, error: 'Submission violates 411 AppStore civic compliance policy.' };
    }
    out.push({
      id,
      label,
      authTier,
      params,
      returnsReceipt: true,
    });
  }
  return { ok: true, actions: out };
}

export async function submitAppDistroListing(
  input: SubmitAppDistroListingInput,
  db: FirebaseFirestore.Firestore,
): Promise<SubmitAppDistroListingResult> {
  const now = input.now ?? new Date();
  const appName = typeof input.appName === 'string' ? input.appName.trim() : '';
  if (appName.length < 2 || appName.length > 60) {
    return { ok: false, statusCode: 400, error: 'appName must be between 2 and 60 characters.' };
  }

  const slug = typeof input.slug === 'string' ? input.slug.trim() : '';
  if (!SUBMISSION_SLUG_PATTERN.test(slug) || !/[a-z0-9]/.test(slug)) {
    return {
      ok: false,
      statusCode: 400,
      error: 'slug must be 2–32 lowercase characters matching a-z, 0-9, and hyphens.',
    };
  }
  if (RESERVED_APPDISTRO_SLUGS.has(slug)) {
    return {
      ok: false,
      statusCode: 409,
      error: `Slug "${slug}" is reserved on 411 AppStore.`,
    };
  }

  const webUrl = typeof input.webUrl === 'string' ? input.webUrl.trim() : '';
  if (!isSafePublicHttpsUrl(webUrl)) {
    return {
      ok: false,
      statusCode: 400,
      error: 'webUrl must be a valid, public HTTPS URL (localhost and private IPs are blocked).',
    };
  }

  const developerEmail = typeof input.developerEmail === 'string' ? input.developerEmail.trim() : '';
  if (developerEmail.length > 320 || !EMAIL_PATTERN.test(developerEmail)) {
    return { ok: false, statusCode: 400, error: 'Valid developerEmail is required.' };
  }

  const category = typeof input.category === 'string' ? input.category.trim() : '';
  if (category.length < 2 || category.length > 60) {
    return { ok: false, statusCode: 400, error: 'category must be between 2 and 60 characters.' };
  }

  const tagline = typeof input.tagline === 'string' ? input.tagline.trim() : '';
  if (tagline.length < 4 || tagline.length > 160) {
    return { ok: false, statusCode: 400, error: 'tagline must be between 4 and 160 characters.' };
  }

  if (containsBannedPolicyPhrase({ appName, slug, category, tagline })) {
    return {
      ok: false,
      statusCode: 400,
      error: 'Submission violates 411 AppStore civic transparency & store compliance policy.',
    };
  }

  const actionsCheck = normalizeSubmissionActions(input.actions, appName);
  if (!actionsCheck.ok) {
    return { ok: false, statusCode: 400, error: actionsCheck.error };
  }

  // Reject if an active registered app already owns this slug.
  try {
    const existingApp = await db.collection('appdistro_apps').doc(slug).get();
    if (existingApp.exists) {
      return {
        ok: false,
        statusCode: 409,
        error: `Slug "${slug}" is already registered in 411 AppStore.`,
      };
    }
  } catch {
    // Proceed if catalog lookup transiently fails; Admin review still guards duplicates.
  }

  // Rate-limit by email hash and client IP hash.
  const emailLimitRef = db
    .collection('appdistro_submission_rate_limits')
    .doc(`email_${sha256Hex(developerEmail.toLowerCase()).slice(0, 24)}`);
  const cleanIp = typeof input.clientIp === 'string' ? input.clientIp.trim() : '';
  const ipLimitRef =
    cleanIp.length > 0
      ? db
          .collection('appdistro_submission_rate_limits')
          .doc(`ip_${sha256Hex(cleanIp).slice(0, 24)}`)
      : null;

  try {
    const rateLimited = await db.runTransaction(async (tx) => {
      const refs = ipLimitRef !== null ? [emailLimitRef, ipLimitRef] : [emailLimitRef];
      const snaps = await Promise.all(refs.map((ref) => tx.get(ref)));
      const states = snaps.map((snap) => {
        const existing = snap.exists ? asRecord(snap.data()) : null;
        const windowStartMs =
          typeof existing?.['windowStartMs'] === 'number' ? existing['windowStartMs'] : 0;
        const prevCount = typeof existing?.['count'] === 'number' ? existing['count'] : 0;
        const sameWindow = now.getTime() - windowStartMs < RATE_LIMIT_WINDOW_MS;
        return { windowStartMs, prevCount, sameWindow };
      });

      if (states.some((s) => s.sameWindow && s.prevCount >= MAX_SUBMISSIONS_PER_WINDOW)) {
        return true;
      }

      refs.forEach((ref, idx) => {
        const st = states[idx];
        tx.set(
          ref,
          {
            windowStartMs: st.sameWindow ? st.windowStartMs : now.getTime(),
            count: st.sameWindow ? st.prevCount + 1 : 1,
            updatedAt: now,
          },
          { merge: true },
        );
      });
      return false;
    });

    if (rateLimited) {
      return {
        ok: false,
        statusCode: 429,
        error: 'Submission rate limit reached. Please wait a few minutes before submitting again.',
      };
    }
  } catch {
    // Allow submission if rate-limit counter transiently fails.
  }

  const appStoreOrigin = getAppStore411Origin();
  const submissionId = `sub_${now.getTime().toString(36)}_${crypto.randomBytes(4).toString('hex')}`;
  const webOrigin = new URL(webUrl).origin;
  const microShellUrl = `${appStoreOrigin}/d/${encodeURIComponent(slug)}/`;

  const chatAppManifestTemplate: AppDistroManifestTemplate = {
    platform: '411 AppStore',
    protocol: APPDISTRO_PROTOCOL,
    appId: slug,
    name: appName,
    tagline,
    category,
    entryUrl: webUrl,
    microShellUrl,
    allowedOrigins: webOrigin === appStoreOrigin ? [appStoreOrigin] : [webOrigin, appStoreOrigin],
    supportedMessengers: SUPPORTED_MESSENGERS,
    actions: actionsCheck.actions,
    billingRouter: {
      telegram: 'telegram_stars',
      imessage: 'apple_iap',
      discord: 'discord_sku',
      whatsapp: 'stripe_payment_element',
      rcs: 'stripe_payment_element',
      sms: 'stripe_payment_element',
      web: 'stripe_payment_element',
    },
  };

  await db
    .collection('appdistro_submissions')
    .doc(submissionId)
    .set({
      submissionId,
      appName,
      slug,
      webUrl,
      developerEmail,
      category,
      tagline,
      actions: actionsCheck.actions,
      status: 'pending_review',
      submitterIpHash: cleanIp.length > 0 ? sha256Hex(cleanIp).slice(0, 24) : null,
      createdAt: now.toISOString(),
      createdAtTs: now,
    });

  return {
    ok: true,
    submissionId,
    status: 'pending_review',
    chatAppManifestTemplate,
    nextSteps: [
      `1. Host the generated manifest JSON at ${webOrigin}/.well-known/chatapp.json with Access-Control-Allow-Origin: *.`,
      '2. Return OpenGraph meta tags (og:title, og:description, og:image 1200x630) and frame-ancestors CSP for Telegram/Discord embeds.',
      `3. Test your Living Receipt preview route at ${appStoreOrigin}/d/${slug}/featured once approved.`,
      '4. Connect Telegram BotFather Mini App (?startapp=), WhatsApp Cloud API CTA URL, or Apple Messages Universal Links using the returned spec.',
    ],
  };
}

function normalizeReceiptCtaUrl(
  rawCtaUrl: unknown,
  docAppId: string,
  hiphopOrigin: string,
): string {
  if (typeof rawCtaUrl !== 'string' || !rawCtaUrl.startsWith('https://')) {
    return `${hiphopOrigin}/app/`;
  }
  const trimmed = rawCtaUrl.trim();
  if (docAppId === HIPHOP_MAPS_APP_MANIFEST.appId) {
    const legacyWebAppOrigin = ['https://', 'crimemaps-515702', '.web.app'].join('');
    if (trimmed === legacyWebAppOrigin || trimmed.startsWith(`${legacyWebAppOrigin}/`)) {
      return `${hiphopOrigin}${trimmed.slice(legacyWebAppOrigin.length)}`;
    }
  }
  return trimmed;
}

export async function getAppDistroReceipt(
  db: FirebaseFirestore.Firestore,
  rawAppId: string,
  rawReceiptId: string,
): Promise<AppDistroReceipt | null> {
  const hiphopOrigin = getHipHopMapsOrigin();
  const appStoreOrigin = getAppStore411Origin();
  const appId = rawAppId.trim().toLowerCase();
  const receiptId = rawReceiptId.trim();
  if (!VALID_SLUG_PATTERN.test(appId) || !VALID_ID_PATTERN.test(receiptId)) {
    return null;
  }

  const producerDebateCitySlug =
    appId === HIPHOP_MAPS_APP_MANIFEST.appId ? parseProducerDebateCitySlug(receiptId) : null;
  const djDebateCitySlug =
    appId === HIPHOP_MAPS_APP_MANIFEST.appId ? parseDjDebateCitySlug(receiptId) : null;
  const debateCitySlug =
    appId === HIPHOP_MAPS_APP_MANIFEST.appId ? parseDebateCitySlug(receiptId) : null;

  try {
    const snap = await db.collection('appdistro_receipts').doc(receiptId).get();
    if (!snap.exists) {
      if (producerDebateCitySlug !== null) {
        return buildTop20ProducerDebateReceipt(producerDebateCitySlug);
      }
      if (djDebateCitySlug !== null) return buildTop20DjDebateReceipt(djDebateCitySlug);
      return debateCitySlug !== null ? buildTop20DebateReceipt(debateCitySlug) : null;
    }
    const data = asRecord(snap.data());
    if (data === null) return null;
    const docAppId = typeof data['appId'] === 'string' ? data['appId'].trim().toLowerCase() : appId;
    if (docAppId !== appId) return null;

    const highlights = asArray(data['highlights']).filter(
      (h): h is string => typeof h === 'string' && h.trim().length > 0,
    );
    const channel = normalizeAppDistroChannel(data['channel']);
    const rawTier = typeof data['identityTier'] === 'string' ? data['identityTier'] : 't0_guest';
    const identityTier: AppDistroIdentityTier =
      rawTier === 't2_passkey' || rawTier === 't1_messenger' ? rawTier : 't0_guest';
    const rawRail = typeof data['billingRail'] === 'string' ? data['billingRail'] : '';
    const billingRail: AppDistroBillingRail =
      rawRail === 'telegram_stars' ||
      rawRail === 'apple_iap' ||
      rawRail === 'discord_sku' ||
      rawRail === 'stripe_payment_element'
        ? rawRail
        : resolveAppDistroBillingRail(channel, true);

    return {
      receiptId,
      appId: docAppId,
      appName:
        typeof data['appName'] === 'string' && data['appName'].trim().length > 0
          ? data['appName'].trim()
          : docAppId === 'hiphop-maps'
            ? 'HipHop Maps'
            : docAppId,
      action: typeof data['action'] === 'string' ? data['action'] : 'city_top20',
      title: typeof data['title'] === 'string' ? data['title'] : '411 AppStore Living Receipt',
      subtitle:
        typeof data['subtitle'] === 'string'
          ? data['subtitle']
          : 'Zero-install interactive messenger app receipt powered by 411 AppStore.',
      cityLabel: typeof data['cityLabel'] === 'string' ? data['cityLabel'] : 'UNITED STATES',
      highlights,
      ctaUrl: normalizeReceiptCtaUrl(data['ctaUrl'], docAppId, hiphopOrigin),
      shareUrl: `${appStoreOrigin}/d/${encodeURIComponent(docAppId)}/${encodeURIComponent(receiptId)}`,
      ogImageUrl: `${appStoreOrigin}/api/og/appdistro/${encodeURIComponent(docAppId)}/${encodeURIComponent(receiptId)}.png`,
      billingRail,
      stateRev:
        typeof data['stateRev'] === 'number' && Number.isFinite(data['stateRev'])
          ? Math.max(1, Math.floor(data['stateRev']))
          : 1,
      capUid: typeof data['capUid'] === 'string' ? data['capUid'] : 'cap_t0_guest',
      identityTier,
      channel,
      isRedacted: data['isRedacted'] === true,
      presumedInnocentNotice:
        typeof data['presumedInnocentNotice'] === 'string' ? data['presumedInnocentNotice'] : null,
      createdAt: toIsoString(data['createdAt']) ?? toIsoString(data['createdAtTs']) ?? new Date().toISOString(),
    };
  } catch {
    return null;
  }
}

export function buildDefaultAppDistroReceipt(
  app: AppDistroAppManifest | null,
  rawAppId: string,
  rawReceiptId: string,
): AppDistroReceipt {
  const hiphopOrigin = getHipHopMapsOrigin();
  const appStoreOrigin = getAppStore411Origin();
  const appId = VALID_SLUG_PATTERN.test(rawAppId.trim().toLowerCase())
    ? rawAppId.trim().toLowerCase()
    : HIPHOP_MAPS_APP_MANIFEST.appId;
  const receiptId = VALID_ID_PATTERN.test(rawReceiptId.trim()) ? rawReceiptId.trim() : 'featured';
  const appName = app?.name ?? (appId === 'hiphop-maps' ? 'HipHop Maps' : appId);

  if (appId === HIPHOP_MAPS_APP_MANIFEST.appId) {
    const producerDebateCitySlug = parseProducerDebateCitySlug(receiptId);
    if (producerDebateCitySlug !== null) {
      return buildTop20ProducerDebateReceipt(producerDebateCitySlug);
    }
    const djDebateCitySlug = parseDjDebateCitySlug(receiptId);
    if (djDebateCitySlug !== null) {
      return buildTop20DjDebateReceipt(djDebateCitySlug);
    }
    const debateCitySlug = parseDebateCitySlug(receiptId);
    if (debateCitySlug !== null) {
      return buildTop20DebateReceipt(debateCitySlug);
    }
    const atlanta = TOP_10_HIPHOP_CITIES['atlanta'];
    return {
      receiptId,
      appId,
      appName,
      action: 'city_top20',
      title: 'Top 20 Atlanta Rappers',
      subtitle: `${atlanta.sceneTagline} • Distributed via 411 AppStore`,
      cityLabel: 'Atlanta, GA',
      highlights: atlanta.top20Rappers.map((a, idx) => `#${idx + 1} ${a}`),
      ctaUrl: `${hiphopOrigin}/app/#/roots`,
      shareUrl: `${appStoreOrigin}/d/${encodeURIComponent(appId)}/${encodeURIComponent(receiptId)}`,
      ogImageUrl: `${appStoreOrigin}/api/og/appdistro/${encodeURIComponent(appId)}/${encodeURIComponent(receiptId)}.png`,
      billingRail: 'stripe_payment_element',
      stateRev: 1,
      capUid: 'cap_t0_featured',
      identityTier: 't0_guest',
      channel: 'web',
      isRedacted: false,
      presumedInnocentNotice: null,
      createdAt: new Date(0).toISOString(),
    };
  }

  return {
    receiptId,
    appId,
    appName,
    action: 'open_card',
    title: `${appName} — Live 411 AppStore Receipt`,
    subtitle: app?.tagline ?? 'Instant zero-install messenger app receipt.',
    cityLabel: 'UNIVERSAL WEB',
    highlights: [
      `Distributed via 411 AppStore (${APPDISTRO_PROTOCOL})`,
      'Supports iMessage, RCS, WhatsApp, Telegram, Discord & SMS',
    ],
    ctaUrl: app?.entryUrl ?? `${appStoreOrigin}/`,
    shareUrl: `${appStoreOrigin}/d/${encodeURIComponent(appId)}/${encodeURIComponent(receiptId)}`,
    ogImageUrl: `${appStoreOrigin}/api/og/appdistro/${encodeURIComponent(appId)}/${encodeURIComponent(receiptId)}.png`,
    billingRail: 'stripe_payment_element',
    stateRev: 1,
    capUid: 'cap_t0_featured',
    identityTier: 't0_guest',
    channel: 'web',
    isRedacted: false,
    presumedInnocentNotice: null,
    createdAt: new Date(0).toISOString(),
  };
}
