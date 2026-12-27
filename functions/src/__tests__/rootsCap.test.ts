import {
  buildRootsDnaSvg,
  buildRootsTrailSvg,
  parseRootsOgRoute,
  parseRootsPageRoute,
  renderRootsDnaPng,
  renderRootsTrailPng,
  ROOTS_CAP_CSP,
  runCreateRootsTrail,
  runRenderRootsCardImage,
  runRenderRootsTrailPage,
} from '../handlers/rootsTrailAndDna';
import {
  buildMusicianLineageSparql,
  fetchItunesPreviewTracks,
  isEraLineagePlausible,
  parseMusicBrainzArtistPayload,
  resolveSafeActiveStartYear,
  verifyCommonsLicense,
  WIKIDATA_CROSS_GENRE_SPINE_SPARQL,
  writeRootsEtlBatch,
} from '../scripts/wikidataRootsEtl';
import { InMemoryFirestore } from './mockFirestore';

function readPngDimensions(png: Buffer): { width: number; height: number } {
  return {
    width: png.readUInt32BE(16),
    height: png.readUInt32BE(20),
  };
}

describe('Roots & Streams CAP — Sonic DNA 1080x1080 & Trail 1200x630 PNGs, SSR & API', () => {
  test('renders 1080x1080 Sonic DNA Passport PNG with magic bytes, slices, Earliest Root, shortlink & QR', async () => {
    expect(parseRootsOgRoute('/api/og/roots/dna/dna_test1-v2.png', {})).toEqual({
      kind: 'dna',
      id: 'dna_test1',
    });

    const svg = buildRootsDnaSvg({
      id: 'dna_test1',
      title: 'Georgia-Delta Heritage',
      slices: [
        { label: 'Delta Blues', percent: 42, originRegion: 'Mississippi Delta' },
        { label: 'Memphis Soul', percent: 28, originRegion: 'Memphis, TN' },
        { label: '90s Boom-Bap', percent: 19, originRegion: 'New York, NY' },
      ],
      earliestRootName: 'Ma Rainey',
      earliestRootYear: 1923,
      primaryRegion: 'Southern Roots',
      artistCount: 9,
      summaryLine: '42% Delta Blues • 28% Memphis Soul • 19% 90s Boom-Bap',
      shortUrl: 'hiphopmaps.com/r/dna/dna_test1',
    });

    expect(svg).toContain('HIPHOP MAPS • SONIC DNA PASSPORT');
    expect(svg).toContain('42% Delta Blues');
    expect(svg).toContain('28% Memphis Soul');
    expect(svg).toContain('19% 90s Boom-Bap');
    expect(svg).toContain('EARLIEST ROOT IN LINEAGE');
    expect(svg).toContain('Ma Rainey (1923)');
    expect(svg).toContain('hiphopmaps.com/r/dna/dna_test1');
    expect(svg).toContain('DISTRIBUTED VIA 411 APPSTORE • 411APPSTORE.COM');

    const png = await renderRootsDnaPng({
      id: 'dna_test1',
      title: 'Georgia-Delta Heritage',
      slices: [
        { label: 'Delta Blues', percent: 42, originRegion: 'Mississippi Delta' },
        { label: 'Memphis Soul', percent: 28, originRegion: 'Memphis, TN' },
        { label: '90s Boom-Bap', percent: 19, originRegion: 'New York, NY' },
      ],
      earliestRootName: 'Ma Rainey',
      earliestRootYear: 1923,
      primaryRegion: 'Southern Roots',
      artistCount: 9,
      summaryLine: '42% Delta Blues • 28% Memphis Soul • 19% 90s Boom-Bap',
      shortUrl: 'hiphopmaps.com/r/dna/dna_test1',
    });

    expect(png.subarray(0, 8).toString('hex')).toBe('89504e470d0a1a0a');
    expect(readPngDimensions(png)).toEqual({ width: 1080, height: 1080 });

    const db = new InMemoryFirestore();
    db.seedDoc('roots_dna/dna_live_1', {
      title: 'My Sonic DNA',
      slices: [
        { label: 'Delta Blues', percent: 42 },
        { label: 'Memphis Soul', percent: 28 },
        { label: '90s Boom-Bap', percent: 19 },
      ],
      earliestRootName: 'Ma Rainey',
      earliestRootYear: 1923,
      primaryRegion: 'South & East Coast',
      artistCount: 7,
    });

    const headers: Record<string, string> = {};
    let status = 0;
    let body: Buffer | string = Buffer.alloc(0);
    await runRenderRootsCardImage({
      db: db.asFirestore(),
      req: { method: 'GET', path: '/api/og/roots/dna/dna_live_1.png', query: {} },
      res: {
        status(code: number) {
          status = code;
          return this;
        },
        setHeader(name: string, value: string) {
          headers[name.toLowerCase()] = value;
        },
        send(payload: Buffer | string) {
          body = payload;
        },
      },
    });

    expect(status).toBe(200);
    expect(headers['content-type']).toBe('image/png');
    expect(headers['x-content-type-options']).toBe('nosniff');
    expect(Buffer.isBuffer(body)).toBe(true);
    const buf = body as Buffer;
    expect(buf.subarray(0, 4).toString('hex')).toBe('89504e47');
    expect(readPngDimensions(buf)).toEqual({ width: 1080, height: 1080 });
  });

  test('renders 1200x630 Musical Trail OG PNG with magic bytes, lineage chain, track count & QR', async () => {
    expect(parseRootsOgRoute('/api/og/roots/trail/tr_99-v3.png', {})).toEqual({
      kind: 'trail',
      id: 'tr_99',
    });

    const svg = buildRootsTrailSvg({
      id: 'tr_99',
      title: 'Mother of Blues to Compton',
      subtitle: 'Tracing Southern blues vocal phrasing into West Coast hip-hop.',
      eraSpan: '1923 - 2024',
      artistChain: ['Ma Rainey', 'Tupac Shakur', 'Kendrick Lamar'],
      trackCount: 3,
      stopCount: 3,
      shortUrl: 'hiphopmaps.com/trail/tr_99',
    });

    expect(svg).toContain('HIPHOP MAPS • MUSICAL TRAIL');
    expect(svg).toContain('Ma Rainey -&gt; Tupac Shakur -&gt; Kendrick Lamar');
    expect(svg).toContain('3 TRACKS');
    expect(svg).toContain('hiphopmaps.com/trail/tr_99');
    expect(svg).toContain('DISTRIBUTED VIA 411 APPSTORE • 411APPSTORE.COM');

    const png = await renderRootsTrailPng({
      id: 'tr_99',
      title: 'Mother of Blues to Compton',
      subtitle: 'Tracing Southern blues vocal phrasing into West Coast hip-hop.',
      eraSpan: '1923 - 2024',
      artistChain: ['Ma Rainey', 'Tupac Shakur', 'Kendrick Lamar'],
      trackCount: 3,
      stopCount: 3,
      shortUrl: 'hiphopmaps.com/trail/tr_99',
    });
    expect(png.subarray(0, 8).toString('hex')).toBe('89504e470d0a1a0a');
    expect(readPngDimensions(png)).toEqual({ width: 1200, height: 630 });

    const db = new InMemoryFirestore();
    db.seedDoc('roots_trails/tr_hero', {
      title: 'Blues to Hip-Hop',
      description: 'Three generations of lineage.',
      eraSpan: '1923 - 2024',
      trackCount: 3,
      stops: [
        { mbid: 'm1', name: 'Ma Rainey', year: 1923 },
        { mbid: 'm2', name: 'Tupac', year: 1991 },
        { mbid: 'm3', name: 'Kendrick Lamar', year: 2012 },
      ],
    });

    let status = 0;
    let body: Buffer | string = Buffer.alloc(0);
    await runRenderRootsCardImage({
      db: db.asFirestore(),
      req: { method: 'GET', path: '/api/og/roots/trail/tr_hero.png', query: {} },
      res: {
        status(code: number) {
          status = code;
          return this;
        },
        setHeader() {},
        send(payload: Buffer | string) {
          body = payload;
        },
      },
    });
    expect(status).toBe(200);
    expect(readPngDimensions(body as Buffer)).toEqual({ width: 1200, height: 630 });
  });

  test('renderRootsTrailPage serves <50 KB SSR HTML with dynamic OG tags, CSP, iTunes previews & shares', async () => {
    expect(parseRootsPageRoute('/trail/tr_demo_1', {})).toEqual({ kind: 'trail', id: 'tr_demo_1' });
    expect(parseRootsPageRoute('/r/dna/dna_demo_1', {})).toEqual({ kind: 'dna', id: 'dna_demo_1' });

    const db = new InMemoryFirestore();
    db.seedDoc('roots_trails/tr_demo_1', {
      title: 'Atlanta to Delta',
      description: 'Verified 30s Apple iTunes previews.',
      eraSpan: '1923 - 2014',
      trackCount: 2,
      stops: [
        {
          mbid: 'mb_rainey',
          name: 'Ma Rainey',
          year: 1923,
          trackTitle: 'See See Rider Blues',
          previewUrl: 'https://audio-ssl.itunes.apple.com/itunes-assets/sample1.m4a',
          storeUrl: 'https://music.apple.com/us/album/see-see-rider/1?i=2',
          provider: 'itunes',
          note: 'Pioneer of Classic Blues',
        },
        {
          mbid: 'mb_outkast',
          name: 'OutKast',
          year: 1994,
          edgeTypeFromPrev: 'INFLUENCED_BY',
          trackTitle: 'Elevators',
          previewUrl: 'https://audio-ssl.itunes.apple.com/itunes-assets/sample2.m4a',
          storeUrl: 'https://music.apple.com/us/album/elevators/3?i=4',
          provider: 'itunes',
        },
      ],
    });
    db.seedDoc('roots_dna/dna_demo_1', {
      title: 'Southern DNA Passport',
      slices: [
        { label: 'Delta Blues', percent: 42, originRegion: 'Mississippi Delta' },
        { label: 'Memphis Soul', percent: 28, originRegion: 'Memphis, TN' },
        { label: '90s Boom-Bap', percent: 19, originRegion: 'New York, NY' },
      ],
      earliestRootName: 'Ma Rainey',
      earliestRootYear: 1923,
      primaryRegion: 'Southern Roots',
      artistCount: 6,
    });

    // 1. Verify /trail/:id
    const trailHeaders: Record<string, string> = {};
    let trailStatus = 0;
    let trailHtml = '';
    await runRenderRootsTrailPage({
      db: db.asFirestore(),
      req: { method: 'GET', path: '/trail/tr_demo_1', query: {} },
      res: {
        status(code: number) {
          trailStatus = code;
          return this;
        },
        setHeader(name: string, value: string) {
          trailHeaders[name.toLowerCase()] = value;
        },
        send(html: string) {
          trailHtml = html;
        },
      },
    });

    expect(trailStatus).toBe(200);
    expect(Buffer.byteLength(trailHtml, 'utf8')).toBeLessThan(50 * 1024);
    expect(trailHeaders['content-security-policy']).toBe(ROOTS_CAP_CSP);
    expect(trailHtml).toContain('https://hiphopmaps.com/api/og/roots/trail/tr_demo_1.png');
    expect(trailHtml).toContain('<meta property="og:url" content="https://hiphopmaps.com/trail/tr_demo_1">');
    expect(trailHtml).toContain('<link rel="canonical" href="https://hiphopmaps.com/trail/tr_demo_1">');
    expect(trailHtml).toContain('Distributed via 411 AppStore &bull; 411appstore.com');
    expect(trailHtml).toContain('<meta property="og:image:width" content="1200">');
    expect(trailHtml).toContain('https://audio-ssl.itunes.apple.com/itunes-assets/sample1.m4a');
    expect(trailHtml).toContain('Preview &bull; Apple Music');
    expect(trailHtml).toContain('Export to Apple Music');
    expect(trailHtml).toContain('Export to Spotify');
    expect(trailHtml).toContain('https://wa.me/?text=');
    expect(trailHtml).toContain('https://t.me/share/url?url=');
    expect(trailHtml).toContain('sms:?&amp;body=');

    // 2. Verify /r/dna/:id
    const dnaHeaders: Record<string, string> = {};
    let dnaStatus = 0;
    let dnaHtml = '';
    await runRenderRootsTrailPage({
      db: db.asFirestore(),
      req: { method: 'GET', path: '/r/dna/dna_demo_1', query: {} },
      res: {
        status(code: number) {
          dnaStatus = code;
          return this;
        },
        setHeader(name: string, value: string) {
          dnaHeaders[name.toLowerCase()] = value;
        },
        send(html: string) {
          dnaHtml = html;
        },
      },
    });

    expect(dnaStatus).toBe(200);
    expect(Buffer.byteLength(dnaHtml, 'utf8')).toBeLessThan(50 * 1024);
    expect(dnaHeaders['content-security-policy']).toBe(ROOTS_CAP_CSP);
    expect(dnaHtml).toContain('https://hiphopmaps.com/api/og/roots/dna/dna_demo_1.png');
    expect(dnaHtml).toContain('<meta property="og:url" content="https://hiphopmaps.com/r/dna/dna_demo_1">');
    expect(dnaHtml).toContain('<link rel="canonical" href="https://hiphopmaps.com/r/dna/dna_demo_1">');
    expect(dnaHtml).toContain('Distributed via 411 AppStore &bull; 411appstore.com');
    expect(dnaHtml).toContain('<meta property="og:image:width" content="1080">');
    expect(dnaHtml).toContain('42% Delta Blues');
    expect(dnaHtml).toContain('Ma Rainey (1923)');
  });

  test('createRootsTrail enforces strict validation (max 30 stops, zero PII, https URLs) & persists cleanly', async () => {
    const db = new InMemoryFirestore();
    const invoke = async (method: string, body: unknown) => {
      const headers: Record<string, string> = {};
      let status = 0;
      let jsonOut: Record<string, unknown> = {};
      await runCreateRootsTrail({
        db: db.asFirestore(),
        req: { method, body, headers: {} },
        res: {
          status(code: number) {
            status = code;
            return this;
          },
          setHeader(name: string, value: string) {
            headers[name.toLowerCase()] = value;
          },
          json(payload: unknown) {
            jsonOut = payload as Record<string, unknown>;
          },
          send() {},
        },
        now: new Date('2026-12-21T03:00:00Z'),
      });
      return { status, headers, jsonOut };
    };

    // Preflight CORS
    const opt = await invoke('OPTIONS', {});
    expect(opt.status).toBe(204);
    expect(opt.headers['access-control-allow-origin']).toBe('*');

    // Reject PII field
    const piiReject = await invoke('POST', {
      kind: 'trail',
      title: 'My Trail',
      email: 'private@example.com',
      stops: [{ mbid: 'm1', name: 'Ma Rainey' }],
    });
    expect(piiReject.status).toBe(400);

    // Reject > 30 stops
    const tooManyStops = Array.from({ length: 31 }, (_, idx) => ({
      mbid: `m_${idx + 1}`,
      name: `Artist ${idx + 1}`,
    }));
    const capReject = await invoke('POST', {
      kind: 'trail',
      title: 'Oversized Trail',
      stops: tooManyStops,
    });
    expect(capReject.status).toBe(400);

    // Reject non-https previewUrl
    const badUrlReject = await invoke('POST', {
      kind: 'trail',
      title: 'Bad URL Trail',
      stops: [{ mbid: 'm1', name: 'Ma Rainey', previewUrl: 'http://insecure.example/a.m4a' }],
    });
    expect(badUrlReject.status).toBe(400);

    // Valid guest trail creation
    const trailOk = await invoke('POST', {
      kind: 'trail',
      title: 'Blues to Hip-Hop',
      description: 'Tracing Southern vocal lineage.',
      guestId: 'guest_987654321',
      stops: [
        {
          mbid: '041d2e84-e57e-48e0-a6a8-221a97630a0b',
          name: 'Ma Rainey',
          year: 1923,
          trackId: 'itunes_1',
          trackTitle: 'See See Rider Blues',
          previewUrl: 'https://audio-ssl.itunes.apple.com/itunes-assets/r.m4a',
          storeUrl: 'https://music.apple.com/us/album/r/1?i=1',
          provider: 'itunes',
        },
        {
          mbid: '382f1005-e9ab-4684-afd4-0bdae4ee37f2',
          name: 'Tupac Shakur',
          year: 1991,
          edgeTypeFromPrev: 'INFLUENCED_BY',
        },
      ],
    });

    expect(trailOk.status).toBe(201);
    expect(trailOk.jsonOut['ok']).toBe(true);
    const trailId = String(trailOk.jsonOut['id']);
    expect(trailOk.jsonOut['shareUrl']).toBe(`https://hiphopmaps.com/trail/${trailId}`);
    expect(trailOk.jsonOut['ogImageUrl']).toBe(
      `https://hiphopmaps.com/api/og/roots/trail/${trailId}.png`,
    );
    const storedTrail = db.getDoc(`roots_trails/${trailId}`);
    expect(storedTrail?.['isEditorial']).toBe(false);
    expect(storedTrail?.['stopCount']).toBe(2);

    // Valid Sonic DNA creation
    const dnaOk = await invoke('POST', {
      kind: 'dna',
      title: 'My Southern DNA',
      slices: [
        { label: 'Delta Blues', percent: 42, originRegion: 'Mississippi Delta' },
        { label: 'Memphis Soul', percent: 28, originRegion: 'Memphis, TN' },
        { label: '90s Boom-Bap', percent: 19, originRegion: 'New York, NY' },
      ],
      earliestRootName: 'Ma Rainey',
      earliestRootYear: 1923,
      primaryRegion: 'Southern Roots',
      artistCount: 6,
    });
    expect(dnaOk.status).toBe(201);
    const dnaId = String(dnaOk.jsonOut['id']);
    expect(dnaOk.jsonOut['shareUrl']).toBe(`https://hiphopmaps.com/r/dna/${dnaId}`);
    expect(dnaOk.jsonOut['ogImageUrl']).toBe(
      `https://hiphopmaps.com/api/og/roots/dna/${dnaId}.png`,
    );
    expect(db.getDoc(`roots_dna/${dnaId}`)?.['earliestRootName']).toBe('Ma Rainey');
  });

  test('wikidataRootsEtl validates SPARQL queries, Commons licenses, safe P2031 years, MusicBrainz rels, iTunes & etlRunId batching', async () => {
    const sparql = buildMusicianLineageSparql(20);
    expect(sparql).toContain('wdt:P737 wdt:P1066');
    expect(sparql).toContain('SAMPLE(?artistMbidRaw)');
    expect(sparql).toContain('?mentor wdt:P434 ?mentorMbidRaw');
    expect(sparql).toContain('wdt:P136 ?anyMentorGenre');
    expect(WIKIDATA_CROSS_GENRE_SPINE_SPARQL).toContain('wd:Q239533');

    // Bobby Parker P2031=2013 death-year sanity check
    expect(
      resolveSafeActiveStartYear({
        workStartYear: 2013,
        inceptionYear: null,
        birthYear: 1937,
        deathYear: 2013,
      }),
    ).toBe(1953);
    expect(isEraLineagePlausible(1923, 1991)).toBe(true);
    expect(isEraLineagePlausible(2015, 1950)).toBe(false);

    // Commons license gate
    expect(
      verifyCommonsLicense({
        LicenseShortName: { value: 'CC BY-SA 4.0' },
        Artist: { value: '<a href="https://commons.wikimedia.org">Jane Doe</a>' },
      }),
    ).toMatchObject({ approved: true, licenseCode: 'CC-BY-SA-4.0', credit: 'Jane Doe (CC-BY-SA-4.0)' });

    expect(
      verifyCommonsLicense({
        LicenseShortName: { value: 'Fair use' },
      }).approved,
    ).toBe(false);

    // MusicBrainz url-rels parsing
    const mbParsed = parseMusicBrainzArtistPayload('73fdb566-a9b1-494c-9f32-51768ec9fd27', {
      relations: [
        { 'target-type': 'url', url: { resource: 'https://www.wikidata.org/wiki/Q472595' } },
        { 'target-type': 'url', url: { resource: 'https://music.apple.com/us/artist/outkast/460287' } },
        { 'target-type': 'url', url: { resource: 'https://www.discogs.com/artist/38561' } },
      ],
    });
    expect(mbParsed.wikidataQid).toBe('Q472595');
    expect(mbParsed.itunesArtistId).toBe(460287);
    expect(mbParsed.discogsId).toBe(38561);

    // iTunes deterministic /lookup cacher
    const tracks = await fetchItunesPreviewTracks({
      mbid: '73fdb566-a9b1-494c-9f32-51768ec9fd27',
      artistName: 'OutKast',
      itunesArtistId: 460287,
      etlRunId: 'etl_test_1',
      now: new Date('2026-12-21T00:00:00Z'),
      limiter: { waitTurn: async () => {} },
      fetcher: async (url) => {
        expect(url).toContain('/lookup?id=460287');
        return {
          ok: true,
          status: 200,
          json: async () => ({
            results: [
              {
                wrapperType: 'track',
                trackId: 255336951,
                trackName: 'Hey Ya!',
                artistName: 'OutKast',
                collectionName: 'Speakerboxxx',
                releaseDate: '2003-09-23T07:00:00Z',
                previewUrl: 'https://audio-ssl.itunes.apple.com/itunes-assets/hey.m4a',
                trackViewUrl: 'https://music.apple.com/us/album/hey-ya/255?i=255336951',
                artworkUrl100: 'https://is1-ssl.mzstatic.com/image/thumb/100x100bb.jpg',
              },
            ],
          }),
        };
      },
    });
    expect(tracks).toHaveLength(1);
    expect(tracks[0]?.id).toBe('itunes_255336951');
    expect(tracks[0]?.etlRunId).toBe('etl_test_1');

    // etlRunId batch writer & inverted followers materialization
    const db = new InMemoryFirestore();
    const res = await writeRootsEtlBatch({
      db: db.asFirestore(),
      etlRunId: 'etl_run_42',
      now: new Date('2026-12-21T00:00:00Z'),
      artists: [
        {
          mbid: 'mb_rainey',
          wikidataQid: 'Q239533',
          discogsId: null,
          amgArtistId: null,
          itunesArtistId: null,
          deezerArtistId: null,
          spotifyArtistId: null,
          aliasMbids: [],
          name: 'Ma Rainey',
          artistType: 'person',
          primaryGenres: ['Blues'],
          activeStartYear: 1923,
          activeEndYear: 1939,
          birthYear: 1886,
          deathYear: 1939,
          originCity: 'Columbus, GA',
          citySlug: null,
          stateCode: 'GA',
          countryCode: 'US',
          lat: null,
          lng: null,
          memorialIds: [],
          bioSummary: null,
          wikipediaUrl: null,
          thumbUrl: null,
          imageUrl: null,
          imageLicense: 'PD',
          imageCredit: 'Public Domain',
          popularityScore: 80,
          topTracks: [],
        },
        {
          mbid: 'mb_outkast',
          wikidataQid: 'Q472595',
          discogsId: 38561,
          amgArtistId: null,
          itunesArtistId: 460287,
          deezerArtistId: null,
          spotifyArtistId: null,
          aliasMbids: [],
          name: 'OutKast',
          artistType: 'group',
          primaryGenres: ['Southern Hip-Hop'],
          activeStartYear: 1992,
          activeEndYear: 2014,
          birthYear: null,
          deathYear: null,
          originCity: 'Atlanta, GA',
          citySlug: 'atlanta',
          stateCode: 'GA',
          countryCode: 'US',
          lat: 33.749,
          lng: -84.388,
          memorialIds: [],
          bioSummary: null,
          wikipediaUrl: null,
          thumbUrl: null,
          imageUrl: null,
          imageLicense: null,
          imageCredit: null,
          popularityScore: 95,
          topTracks: tracks.map((t) => ({ ...t, mbid: 'mb_outkast' })),
        },
      ],
      edges: [
        {
          srcMbid: 'mb_outkast',
          dstMbid: 'mb_rainey',
          type: 'INFLUENCED_BY',
          confidence: 0.9,
          isAlgorithmic: false,
          citations: [
            {
              source: 'wikidata',
              quote: 'Cited blues lineage',
              url: 'https://www.wikidata.org/wiki/Q472595',
              retrievedAt: new Date('2026-12-21T00:00:00Z'),
              verifiedByHuman: false,
            },
          ],
        },
      ],
    });

    expect(res).toEqual({ artistsWritten: 2, edgesWritten: 1, tracksWritten: 1 });
    const raineyDoc = db.getDoc('roots_artists/mb_rainey');
    expect(raineyDoc?.['etlRunId']).toBe('etl_run_42');
    expect(raineyDoc?.['followerTotal']).toBe(1);
    expect(db.getDoc('roots_tracks/itunes_255336951')?.['etlRunId']).toBe('etl_run_42');
  });
});
