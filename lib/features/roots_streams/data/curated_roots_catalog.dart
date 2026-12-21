import '../domain/roots_models.dart';

/// Hand-curated, commercially safe cultural lineage catalog for Roots & Streams.
///
/// Covers:
/// - **All 35 `MapController.cityPresets` U.S. metros**, each anchored with at
///   least one iconic Hip-Hop legend (`isHipHopLegend: true`), accurate
///   coordinates, curated historical bios, and deterministic `memorialIds[]`
///   matching `CuratedMemorialRepository`.
/// - **27 Foundational Cross-Genre Pioneers** spanning 1920s blues, gospel,
///   early jazz, swing, soul, funk, rock, and Bronx hip-hop origins.
/// - **Directed influence/sample edges** (`src` = newer -> `dst` = mentor)
///   whose inverted `followers[]` buckets and symmetric `peers[]` buckets are
///   automatically computed at build time with zero duplication.
/// - **4 Hand-Curated Museum Trails**.
///
/// Note on MBIDs: Flagship icons carry verified MusicBrainz UUIDs; remaining
/// seed UUIDs use deterministic canonical lowercase UUIDs reconciled against
/// live MusicBrainz dumps by the offline ETL (`docs/ROOTS_AND_STREAMS_PLAN.md`).
class CuratedRootsCatalog {
  CuratedRootsCatalog._();

  // ────────────────────────── Pioneer MBIDs ──────────────────────────
  static const String maRainey = 'e1deae56-c8f0-4e73-8264-f4b02dfc051c';
  static const String bessieSmith = '9545c1c3-4320-45f3-9f9d-100000000002';
  static const String blindLemonJefferson =
      '9545c1c3-4320-45f3-9f9d-100000000003';
  static const String kingOliver = '9545c1c3-4320-45f3-9f9d-100000000004';
  static const String louisArmstrong = '9545c1c3-4320-45f3-9f9d-100000000005';
  static const String chickWebb = '9545c1c3-4320-45f3-9f9d-100000000006';
  static const String tBoneWalker = '9545c1c3-4320-45f3-9f9d-100000000007';
  static const String robertJohnson = '9545c1c3-4320-45f3-9f9d-100000000008';
  static const String muddyWaters = '9545c1c3-4320-45f3-9f9d-100000000009';
  static const String sisterRosettaTharpe =
      '9545c1c3-4320-45f3-9f9d-100000000010';
  static const String mahaliaJackson = '9545c1c3-4320-45f3-9f9d-100000000011';
  static const String fatsDomino = '9545c1c3-4320-45f3-9f9d-100000000012';
  static const String rayCharles = '9545c1c3-4320-45f3-9f9d-100000000013';
  static const String bbKing = '9545c1c3-4320-45f3-9f9d-100000000014';
  static const String chuckBerry = '9545c1c3-4320-45f3-9f9d-100000000015';
  static const String samCooke = '9545c1c3-4320-45f3-9f9d-100000000016';
  static const String jamesBrown = 'ff74f323-edff-4e6f-8e3a-14d25cbb467e';
  static const String arethaFranklin = '9545c1c3-4320-45f3-9f9d-100000000018';
  static const String otisRedding = '9545c1c3-4320-45f3-9f9d-100000000019';
  static const String marvinGaye = '9545c1c3-4320-45f3-9f9d-100000000020';
  static const String stevieWonder = '9545c1c3-4320-45f3-9f9d-100000000021';
  static const String isaacHayes = '9545c1c3-4320-45f3-9f9d-100000000022';
  static const String jimiHendrix = '9545c1c3-4320-45f3-9f9d-100000000023';
  static const String alGreen = '9545c1c3-4320-45f3-9f9d-100000000024';
  static const String parliamentFunkadelic =
      '83c8c028-4a34-4e89-9307-b73e41103e50';
  static const String koolHerc = '9545c1c3-4320-45f3-9f9d-100000000026';
  static const String grandmasterFlash = '9545c1c3-4320-45f3-9f9d-100000000027';

  // ─────────────────────── Hip-Hop Legend MBIDs ──────────────────────
  // Flagship verified MBIDs
  static const String tupacShakur = 'e263a1d8-8228-4ede-9e17-7acf8470165a';
  static const String notoriousBig = '12c5b364-c2c0-410a-84fb-38d0ef8f0bce';
  static const String kendrickLamar = 'f82e77b0-4b46-44bf-87c8-3569727402cc';
  static const String outkast = '73fdb566-a9b1-494c-9f32-51768ec9fd27';
  static const String nipseyHussle = '410bbb19-8309-4a0b-9f87-3d65bde4a826';
  static const String jDilla = '66fce392-0b73-4019-8d6f-8aadd92f733e';
  static const String three6Mafia = 'a8754ac4-a85e-4f48-a81f-eecd482570ef';
  static const String drDre = '5f6ab597-f57a-40da-be9e-adad48708203';

  // Atlanta, GA
  static const String takeoff = 'a0000001-0000-4000-8000-000000000001';
  static const String future = 'a0000001-0000-4000-8000-000000000002';
  static const String gucciMane = 'a0000001-0000-4000-8000-000000000003';
  static const String killerMike = 'a0000001-0000-4000-8000-000000000004';
  static const String youngThug = 'a0000001-0000-4000-8000-000000000005';

  // Oklahoma City & Tulsa, OK
  static const String jabee = 'a0000002-0000-4000-8000-000000000001';
  static const String litefoot = 'a0000003-0000-4000-8000-000000000001';
  static const String gapBand = 'a0000003-0000-4000-8000-000000000002';

  // Dallas, Houston & Austin, TX
  static const String erykahBadu = 'a0000004-0000-4000-8000-000000000001';
  static const String mo3 = 'a0000004-0000-4000-8000-000000000002';
  static const String lilLoaded = 'a0000004-0000-4000-8000-000000000003';
  static const String theDoc = 'a0000004-0000-4000-8000-000000000004';
  static const String djScrew = 'a0000005-0000-4000-8000-000000000001';
  static const String ugk = 'a0000005-0000-4000-8000-000000000002';
  static const String scarface = 'a0000005-0000-4000-8000-000000000003';
  static const String meganTheeStallion =
      'a0000005-0000-4000-8000-000000000004';
  static const String travisScott = 'a0000005-0000-4000-8000-000000000005';
  static const String magnaCarda = 'a0000006-0000-4000-8000-000000000001';
  static const String nelly = 'a0000006-0000-4000-8000-000000000002';

  // Miami, Jacksonville, Orlando & Tampa, FL
  static const String rickRoss = 'a0000007-0000-4000-8000-000000000001';
  static const String twoLiveCrew = 'a0000007-0000-4000-8000-000000000002';
  static const String denzelCurry = 'a0000007-0000-4000-8000-000000000003';
  static const String xxxtentacion = 'a0000007-0000-4000-8000-000000000004';
  static const String foolio = 'a0000008-0000-4000-8000-000000000001';
  static const String ninetyFiveSouth = 'a0000008-0000-4000-8000-000000000002';
  static const String djMagicMike = 'a0000009-0000-4000-8000-000000000001';
  static const String sixtyNineBoyz = 'a0000009-0000-4000-8000-000000000002';
  static const String rodWave = 'a0000010-0000-4000-8000-000000000001';

  // Chicago, IL & Detroit, MI
  static const String kanyeWest = 'a0000011-0000-4000-8000-000000000001';
  static const String common = 'a0000011-0000-4000-8000-000000000002';
  static const String chiefKeef = 'a0000011-0000-4000-8000-000000000003';
  static const String juiceWrld = 'a0000011-0000-4000-8000-000000000004';
  static const String kingVon = 'a0000011-0000-4000-8000-000000000005';
  static const String chanceTheRapper = 'a0000011-0000-4000-8000-000000000006';
  static const String eminem = 'a0000012-0000-4000-8000-000000000001';
  static const String proof = 'a0000012-0000-4000-8000-000000000002';
  static const String bigSean = 'a0000012-0000-4000-8000-000000000003';

  // Memphis & Nashville, TN
  static const String youngDolph = 'a0000013-0000-4000-8000-000000000001';
  static const String eightBallMjg = 'a0000013-0000-4000-8000-000000000002';
  static const String yoGotti = 'a0000013-0000-4000-8000-000000000003';
  static const String glorilla = 'a0000013-0000-4000-8000-000000000004';
  static const String youngBuck = 'a0000014-0000-4000-8000-000000000001';
  static const String starlito = 'a0000014-0000-4000-8000-000000000002';

  // Phoenix, AZ | Little Rock, AR | Denver, CO | Indianapolis, IN
  static const String injuryReserve = 'a0000015-0000-4000-8000-000000000001';
  static const String futuristic = 'a0000015-0000-4000-8000-000000000002';
  static const String kariFaux = 'a0000016-0000-4000-8000-000000000001';
  static const String bankrollFreddie = 'a0000016-0000-4000-8000-000000000002';
  static const String flobots = 'a0000017-0000-4000-8000-000000000001';
  static const String trevRich = 'a0000017-0000-4000-8000-000000000002';
  static const String freddieGibbs = 'a0000018-0000-4000-8000-000000000001';
  static const String markBattles = 'a0000018-0000-4000-8000-000000000002';

  // Des Moines, IA | Wichita, KS | Louisville, KY
  static const String tBoz = 'a0000019-0000-4000-8000-000000000001';
  static const String youngFyre = 'a0000019-0000-4000-8000-000000000002';
  static const String xv = 'a0000020-0000-4000-8000-000000000001';
  static const String jackHarlow = 'a0000021-0000-4000-8000-000000000001';
  static const String brysonTiller = 'a0000021-0000-4000-8000-000000000002';
  static const String estGee = 'a0000021-0000-4000-8000-000000000003';

  // New Orleans, LA | Kansas City, MO | Las Vegas, NV
  static const String lilWayne = 'a0000022-0000-4000-8000-000000000001';
  static const String masterP = 'a0000022-0000-4000-8000-000000000002';
  static const String juvenile = 'a0000022-0000-4000-8000-000000000003';
  static const String souljaSlim = 'a0000022-0000-4000-8000-000000000004';
  static const String magnoliaShorty = 'a0000022-0000-4000-8000-000000000005';
  static const String techN9ne = 'a0000023-0000-4000-8000-000000000001';
  static const String macDre = 'a0000023-0000-4000-8000-000000000002';
  static const String dizzyWright = 'a0000024-0000-4000-8000-000000000001';

  // Charlotte, NC | Columbus, OH | Philadelphia, PA | Columbia, SC
  static const String dababy = 'a0000025-0000-4000-8000-000000000001';
  static const String jCole = 'a0000025-0000-4000-8000-000000000002';
  static const String rapsody = 'a0000025-0000-4000-8000-000000000003';
  static const String blueprint = 'a0000026-0000-4000-8000-000000000001';
  static const String boneThugs = 'a0000026-0000-4000-8000-000000000002';
  static const String theRoots = 'a0000027-0000-4000-8000-000000000001';
  static const String meekMill = 'a0000027-0000-4000-8000-000000000002';
  static const String lilUziVert = 'a0000027-0000-4000-8000-000000000003';
  static const String pnbRock = 'a0000027-0000-4000-8000-000000000004';
  static const String speakerKnockerz = 'a0000028-0000-4000-8000-000000000001';
  static const String youngJeezy = 'a0000028-0000-4000-8000-000000000002';

  // Birmingham, AL | Milwaukee, WI | Seattle, WA | Savannah, GA
  static const String ybnNahmir = 'a0000029-0000-4000-8000-000000000001';
  static const String doeB = 'a0000029-0000-4000-8000-000000000002';
  static const String ishdarr = 'a0000030-0000-4000-8000-000000000001';
  static const String arrestedDevelopment =
      'a0000030-0000-4000-8000-000000000002';
  static const String sirMixALot = 'a0000031-0000-4000-8000-000000000001';
  static const String macklemore = 'a0000031-0000-4000-8000-000000000002';
  static const String camoflauge = 'a0000032-0000-4000-8000-000000000001';
  static const String quandoRondo = 'a0000032-0000-4000-8000-000000000002';

  // Los Angeles, CA | San Francisco Bay, CA
  static const String snoopDogg = 'a0000033-0000-4000-8000-000000000001';
  static const String iceCube = 'a0000033-0000-4000-8000-000000000002';
  static const String eazyE = 'a0000033-0000-4000-8000-000000000003';
  static const String nateDogg = 'a0000033-0000-4000-8000-000000000004';
  static const String e40 = 'a0000034-0000-4000-8000-000000000001';
  static const String tooShort = 'a0000034-0000-4000-8000-000000000002';
  static const String shockG = 'a0000034-0000-4000-8000-000000000003';
  static const String theJacka = 'a0000034-0000-4000-8000-000000000004';

  // New York, NY
  static const String nas = 'a0000035-0000-4000-8000-000000000001';
  static const String jayZ = 'a0000035-0000-4000-8000-000000000002';
  static const String rakim = 'a0000035-0000-4000-8000-000000000003';
  static const String wuTangClan = 'a0000035-0000-4000-8000-000000000004';
  static const String runDmc = 'a0000035-0000-4000-8000-000000000005';
  static const String bigL = 'a0000035-0000-4000-8000-000000000006';
  static const String tribeCalledQuest = 'a0000035-0000-4000-8000-000000000007';
  static const String mobbDeep = 'a0000035-0000-4000-8000-000000000008';
  static const String dmx = 'a0000035-0000-4000-8000-000000000009';
  static const String popSmoke = 'a0000035-0000-4000-8000-000000000010';
  static const String bigPun = 'a0000035-0000-4000-8000-000000000011';
  static const String mfDoom = 'a0000035-0000-4000-8000-000000000012';

  static _CatalogIndex? _cachedIndex;

  static _CatalogIndex get _index => _cachedIndex ??= _buildIndex();

  /// All hydrated artists with computed `mentors`, `peers`, and inverted
  /// `followers` buckets.
  static List<RootsArtist> get artists => _index.artists;

  /// Lookup map keyed by lowercase MBID.
  static Map<String, RootsArtist> get artistsByMbid => _index.artistsByMbid;

  /// Lookup map keyed by Crime Maps memorial ID (`mem-*`).
  static Map<String, RootsArtist> get artistsByMemorialId =>
      _index.artistsByMemorialId;

  /// Lazy edge provenance records keyed by `edgeId`.
  static Map<String, RootsEdgeEvidence> get evidenceByEdgeId =>
      _index.evidenceByEdgeId;

  /// Four hand-curated cultural Museum Trails.
  static const List<MuseumTrail> museumTrails = <MuseumTrail>[
    MuseumTrail(
      id: 'trail-gospel-hiphop',
      title: 'Gospel-to-Hip-Hop Highway',
      subtitle: 'Sanctified chord progressions & vocal fervor',
      description:
          'Trace how church shouts, Hammond organs, and spiritual resilience traveled from 1930s gospel revivals into golden-age boom-bap and modern stadium hip-hop.',
      eraSpan: '1937–2024',
      artistMbids: <String>[
        sisterRosettaTharpe,
        mahaliaJackson,
        samCooke,
        rayCharles,
        arethaFranklin,
        kanyeWest,
        chanceTheRapper,
        kendrickLamar,
      ],
      accentHex: '#F59E0B',
    ),
    MuseumTrail(
      id: 'trail-memphis-blues-phonk',
      title: 'Memphis: Blues to Phonk',
      subtitle: 'Beale Street grit to triple-time horrorcore',
      description:
          'Follow the Mississippi Delta current north along Highway 61 into Beale Street, Stax soul orchestration, cassette-era Three 6 Mafia, and today’s Memphis superstars.',
      eraSpan: '1936–2024',
      artistMbids: <String>[
        robertJohnson,
        bbKing,
        isaacHayes,
        alGreen,
        eightBallMjg,
        three6Mafia,
        youngDolph,
        glorilla,
      ],
      accentHex: '#A855F7',
    ),
    MuseumTrail(
      id: 'trail-queens-of-the-mic',
      title: 'Queens of the Mic',
      subtitle: 'Ma Rainey → Megan Thee Stallion',
      description:
          'A century of fearless command, razor wit, and sonic authorship linking the Mother of the Blues through gospel-rock pioneers to today’s reigning lyricists.',
      eraSpan: '1923–2024',
      artistMbids: <String>[
        maRainey,
        bessieSmith,
        sisterRosettaTharpe,
        arethaFranklin,
        erykahBadu,
        magnoliaShorty,
        rapsody,
        meganTheeStallion,
        glorilla,
      ],
      accentHex: '#F472B6',
    ),
    MuseumTrail(
      id: 'trail-atlanta-dna',
      title: "Atlanta's Musical DNA",
      subtitle: 'Georgia soul, P-Funk & the Southern empire',
      description:
          'Discover how Georgia soul architects and cosmic funk collided in East Point basements to forge the blueprint for modern global hip-hop.',
      eraSpan: '1947–2024',
      artistMbids: <String>[
        rayCharles,
        jamesBrown,
        otisRedding,
        parliamentFunkadelic,
        outkast,
        youngJeezy,
        gucciMane,
        future,
        killerMike,
        takeoff,
        youngThug,
      ],
      accentHex: '#38BDF8',
    ),
  ];

  // ────────────────────── Raw Seed Artist List ───────────────────────

  static const List<RootsArtist> _seedArtists = <RootsArtist>[
    // ═══════════ 27 FOUNDATIONAL CROSS-GENRE PIONEERS ═══════════
    RootsArtist(
      mbid: maRainey,
      wikidataQid: 'Q239533',
      name: 'Ma Rainey',
      primaryGenres: <String>['Classic Female Blues', 'Georgia Blues', 'Blues'],
      originCity: 'Columbus',
      originCitySlug: null,
      originStateCode: 'GA',
      originLat: 32.4610,
      originLng: -84.9877,
      activeStartYear: 1923,
      deathYear: 1939,
      bioSummary:
          'Gertrude "Ma" Rainey, honored as the "Mother of the Blues," pioneered recorded blues storytelling with commanding vocals and bold Southern womanhood.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Ma_Rainey',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: bessieSmith,
      wikidataQid: 'Q93349',
      name: 'Bessie Smith',
      primaryGenres: <String>['Classic Female Blues', 'Blues', 'Jazz Blues'],
      originCity: 'Chattanooga',
      originCitySlug: null,
      originStateCode: 'TN',
      originLat: 35.0456,
      originLng: -85.3097,
      activeStartYear: 1923,
      deathYear: 1937,
      bioSummary:
          'Known as the "Empress of the Blues," Bessie Smith toured alongside Ma Rainey and became the highest-paid Black entertainer of the 1920s, shaping jazz and soul phrasing.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Bessie_Smith',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: blindLemonJefferson,
      wikidataQid: 'Q45001',
      name: 'Blind Lemon Jefferson',
      primaryGenres: <String>['Country Blues', 'Texas Blues', 'Blues'],
      originCity: 'Dallas',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7767,
      originLng: -96.7970,
      activeStartYear: 1926,
      deathYear: 1929,
      bioSummary:
          'Deep Ellum street icon Blind Lemon Jefferson was the first commercially successful male country bluesman, mentoring Dallas guitarists including T-Bone Walker.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Blind_Lemon_Jefferson',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: kingOliver,
      wikidataQid: 'Q313368',
      name: 'King Oliver',
      primaryGenres: <String>['New Orleans Jazz', 'Early Jazz', 'Jazz'],
      originCity: 'New Orleans',
      originCitySlug: 'new_orleans',
      originStateCode: 'LA',
      originLat: 29.9511,
      originLng: -90.0715,
      activeStartYear: 1918,
      deathYear: 1938,
      bioSummary:
          'Cornetist and bandleader Joe "King" Oliver carried New Orleans collective improvisation north to Chicago and directly mentored a young Louis Armstrong.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/King_Oliver',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: louisArmstrong,
      wikidataQid: 'Q1779',
      name: 'Louis Armstrong',
      primaryGenres: <String>['Jazz', 'Swing', 'Vocal Jazz'],
      originCity: 'New Orleans',
      originCitySlug: 'new_orleans',
      originStateCode: 'LA',
      originLat: 29.9511,
      originLng: -90.0715,
      activeStartYear: 1919,
      deathYear: 1971,
      bioSummary:
          'Louis "Satchmo" Armstrong transformed popular music through virtuosic solo improvisation, rhythmic swing, and gravel-voiced scat phrasing that echoes across hip-hop cadence.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Louis_Armstrong',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: chickWebb,
      wikidataQid: 'Q504540',
      name: 'Chick Webb',
      primaryGenres: <String>['Swing', 'Big Band Jazz', 'Jazz'],
      originCity: 'Baltimore',
      originCitySlug: null,
      originStateCode: 'MD',
      originLat: 39.2904,
      originLng: -76.6122,
      activeStartYear: 1926,
      deathYear: 1939,
      bioSummary:
          'Savoy Ballroom king Chick Webb redefined modern drumming and syncopated breakbeats, laying rhythmic foundations later echoed by funk drummers and hip-hop turntablists.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Chick_Webb',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: tBoneWalker,
      wikidataQid: 'Q358538',
      name: 'T-Bone Walker',
      primaryGenres: <String>['Electric Blues', 'Texas Blues', 'Jump Blues'],
      originCity: 'Dallas',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7767,
      originLng: -96.7970,
      activeStartYear: 1929,
      deathYear: 1975,
      bioSummary:
          'Led through Deep Ellum by Blind Lemon Jefferson, T-Bone Walker electrified the blues guitar and pioneered showmanship that directly shaped B.B. King, Chuck Berry, and Jimi Hendrix.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/T-Bone_Walker',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: robertJohnson,
      wikidataQid: 'Q43360',
      name: 'Robert Johnson',
      primaryGenres: <String>['Delta Blues', 'Blues'],
      originCity: 'Clarksdale',
      originCitySlug: null,
      originStateCode: 'MS',
      originLat: 34.2001,
      originLng: -90.5709,
      activeStartYear: 1936,
      deathYear: 1938,
      bioSummary:
          'In just 29 recorded masters, Mississippi Delta genius Robert Johnson fused boogie basslines, haunted poetry, and slide guitar that rewrote blues, rock, and Southern storytelling.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Robert_Johnson',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: muddyWaters,
      wikidataQid: 'Q220707',
      name: 'Muddy Waters',
      primaryGenres: <String>['Chicago Blues', 'Electric Blues', 'Delta Blues'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.8858,
      originLng: -87.6279,
      activeStartYear: 1941,
      deathYear: 1983,
      bioSummary:
          'McKinley Morganfield brought raw Delta blues up the Great Migration highway to Chicago’s South Side, electrifying it into the booming blueprint for modern urban music.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Muddy_Waters',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: sisterRosettaTharpe,
      wikidataQid: 'Q454203',
      name: 'Sister Rosetta Tharpe',
      primaryGenres: <String>['Gospel', 'Electric Blues', 'Early Rock'],
      originCity: 'Philadelphia',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 39.9526,
      originLng: -75.1652,
      activeStartYear: 1938,
      deathYear: 1973,
      bioSummary:
          'The "Godmother of Rock and Roll" wedded sanctified Arkansas gospel fervor with distorted electric guitar picking, igniting Chuck Berry, Little Richard, and gospel-rap.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Sister_Rosetta_Tharpe',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: mahaliaJackson,
      wikidataQid: 'Q232257',
      name: 'Mahalia Jackson',
      primaryGenres: <String>['Gospel', 'Traditional Gospel', 'Spiritual'],
      originCity: 'New Orleans',
      originCitySlug: 'new_orleans',
      originStateCode: 'LA',
      originLat: 29.9511,
      originLng: -90.0715,
      activeStartYear: 1937,
      deathYear: 1972,
      bioSummary:
          'Born in New Orleans and celebrated in Chicago, the "Queen of Gospel" carried Bessie Smith’s blues phrasing into civil-rights anthems that echo in soul and hip-hop choirs.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Mahalia_Jackson',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: fatsDomino,
      wikidataQid: 'Q180758',
      name: 'Fats Domino',
      primaryGenres: <String>['New Orleans R&B', 'Rock and Roll', 'Boogie'],
      originCity: 'New Orleans',
      originCitySlug: 'new_orleans',
      originStateCode: 'LA',
      originLat: 29.9511,
      originLng: -90.0715,
      activeStartYear: 1949,
      deathYear: 2017,
      bioSummary:
          'Lower Ninth Ward legend Antoine "Fats" Domino fused rolling boogie-woogie piano with New Orleans R&B triplets, paving the city’s rhythmic road toward bounce and Cash Money.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Fats_Domino',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: rayCharles,
      wikidataQid: 'Q544387',
      name: 'Ray Charles',
      primaryGenres: <String>['Soul', 'R&B', 'Jazz', 'Gospel'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.7756,
      originLng: -84.3963,
      activeStartYear: 1947,
      deathYear: 2004,
      bioSummary:
          'Raised in the rural South, Ray Charles merged sacred gospel ecstasy with secular blues and jazz swing to invent modern soul music—later immortalized by Kanye West’s "Gold Digger."',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Ray_Charles',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: bbKing,
      wikidataQid: 'Q188969',
      name: 'B.B. King',
      primaryGenres: <String>['Memphis Blues', 'Electric Blues', 'Blues'],
      originCity: 'Memphis',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.1495,
      originLng: -90.0490,
      activeStartYear: 1949,
      deathYear: 2015,
      bioSummary:
          'The "King of the Blues" distilled Delta sorrow and T-Bone Walker phrasing into singing vibrato on Beale Street, turning Memphis into a global blues capital.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/B.B._King',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: chuckBerry,
      wikidataQid: 'Q5921',
      name: 'Chuck Berry',
      primaryGenres: <String>['Rock and Roll', 'Rhythm and Blues'],
      originCity: 'St. Louis',
      originCitySlug: null,
      originStateCode: 'MO',
      originLat: 38.6270,
      originLng: -90.1994,
      activeStartYear: 1953,
      deathYear: 2017,
      bioSummary:
          'A master storyteller of American youth, St. Louis pioneer Chuck Berry married sharp lyrical cadence to driving double-stop guitar riffs that shaped rock and rap storytelling alike.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Chuck_Berry',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: samCooke,
      wikidataQid: 'Q295919',
      name: 'Sam Cooke',
      primaryGenres: <String>['Soul', 'Gospel', 'R&B'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.8858,
      originLng: -87.6279,
      activeStartYear: 1950,
      deathYear: 1964,
      bioSummary:
          'Crossing from the Soul Stirrers into chart-topping pop and independent master ownership, Sam Cooke pioneered the blueprint for Black artist entrepreneurship in music.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Sam_Cooke',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: jamesBrown,
      wikidataQid: 'Q5950',
      name: 'James Brown',
      primaryGenres: <String>['Funk', 'Soul', 'R&B'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.7756,
      originLng: -84.3963,
      activeStartYear: 1953,
      deathYear: 2006,
      bioSummary:
          'The "Godfather of Soul" weaponized "The One" downbeat and drum breaks like "Funky Drummer," becoming the single most sampled foundational artist in hip-hop history.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/James_Brown',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: arethaFranklin,
      wikidataQid: 'Q125121',
      name: 'Aretha Franklin',
      primaryGenres: <String>['Soul', 'Gospel', 'R&B'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.3314,
      originLng: -83.0458,
      activeStartYear: 1956,
      deathYear: 2018,
      bioSummary:
          'Raised in Detroit’s New Bethel Baptist Church, the "Queen of Soul" fused gospel fire, piano command, and fearless lyricism that echoes across R&B, soul, and hip-hop.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Aretha_Franklin',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: otisRedding,
      wikidataQid: 'Q215760',
      name: 'Otis Redding',
      primaryGenres: <String>['Memphis Soul', 'Southern Soul', 'R&B'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.7756,
      originLng: -84.3963,
      activeStartYear: 1958,
      deathYear: 1967,
      bioSummary:
          'Macon, Georgia’s Otis Redding teamed with Stax Records in Memphis to forge raw Southern soul classics later sampled into generational hip-hop anthems by Jay-Z and Kanye West.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Otis_Redding',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: marvinGaye,
      wikidataQid: 'Q189758',
      name: 'Marvin Gaye',
      primaryGenres: <String>['Soul', 'Motown', 'R&B'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.3314,
      originLng: -83.0458,
      activeStartYear: 1957,
      deathYear: 1984,
      bioSummary:
          'Through Motown elegance and socially conscious masterpieces like "What’s Going On," Marvin Gaye expanded soul into intimate, album-length storytelling.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Marvin_Gaye',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: stevieWonder,
      wikidataQid: 'Q714',
      name: 'Stevie Wonder',
      primaryGenres: <String>['Soul', 'Funk', 'R&B'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.3314,
      originLng: -83.0458,
      activeStartYear: 1961,
      bioSummary:
          'Detroit multi-instrumentalist Stevie Wonder pioneered analog synthesizers, harmonic depth, and civic commentary, directly inspiring Coolio, J Dilla, and modern West/Midwest rap.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Stevie_Wonder',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: isaacHayes,
      wikidataQid: 'Q193700',
      name: 'Isaac Hayes',
      primaryGenres: <String>['Memphis Soul', 'Funk', 'Cinematic Soul'],
      originCity: 'Memphis',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.1495,
      originLng: -90.0490,
      activeStartYear: 1962,
      deathYear: 2008,
      bioSummary:
          'Memphis icon Isaac Hayes built widescreen orchestral soul, spoken-word intros, and deep basslines sampled extensively by Three 6 Mafia, Geto Boys, and Wu-Tang Clan.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Isaac_Hayes',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: jimiHendrix,
      wikidataQid: 'Q5928',
      name: 'Jimi Hendrix',
      primaryGenres: <String>['Psychedelic Rock', 'Electric Blues', 'Funk Rock'],
      originCity: 'Seattle',
      originCitySlug: 'seattle',
      originStateCode: 'WA',
      originLat: 47.6062,
      originLng: -122.3321,
      activeStartYear: 1963,
      deathYear: 1970,
      bioSummary:
          'Born in Seattle and steeped in blues guitar from Muddy Waters and T-Bone Walker, Jimi Hendrix turned electric sound design into cosmic Afrofuturism that fueled OutKast and Travis Scott.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Jimi_Hendrix',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: alGreen,
      wikidataQid: 'Q180756',
      name: 'Al Green',
      primaryGenres: <String>['Memphis Soul', 'Southern Soul', 'Gospel'],
      originCity: 'Memphis',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.1495,
      originLng: -90.0490,
      activeStartYear: 1967,
      bioSummary:
          'Working with Willie Mitchell at Royal Studios in Memphis, Al Green forged velvety falsetto grooves whose crisp drums became timeless gold for hip-hop producers.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Al_Green',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: parliamentFunkadelic,
      wikidataQid: 'Q591952',
      name: 'Parliament-Funkadelic',
      primaryGenres: <String>['Funk', 'P-Funk', 'Psychedelic Soul'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.3314,
      originLng: -83.0458,
      activeStartYear: 1968,
      bioSummary:
          'Led by George Clinton out of Detroit and New Jersey, P-Funk supplied the squelchy Moog basslines and sci-fi mythology behind West Coast G-funk and OutKast’s Southern cosmos.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Parliament-Funkadelic',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: koolHerc,
      wikidataQid: 'Q313175',
      name: 'DJ Kool Herc',
      primaryGenres: <String>['Hip-Hop', 'Breakbeat', 'Turntablism'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.8448,
      originLng: -73.9044,
      activeStartYear: 1973,
      bioSummary:
          'At 1520 Sedgwick Avenue in the Bronx on August 11, 1973, Clive "Kool Herc" Campbell isolated funk drum breaks using two turntables—inventing the "Merry-Go-Round" and igniting hip-hop.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/DJ_Kool_Herc',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: grandmasterFlash,
      wikidataQid: 'Q215810',
      name: 'Grandmaster Flash',
      primaryGenres: <String>['Old-School Hip-Hop', 'Turntablism', 'Electro'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.8224,
      originLng: -73.9012,
      activeStartYear: 1975,
      bioSummary:
          'Bronx engineer and DJ Grandmaster Flash formalized Quick Mix Theory, backspinning, and social commentary on "The Message," elevating the turntable into a lead instrument.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Grandmaster_Flash',
      isHipHopLegend: true,
    ),

    // ═══════════ 35-CITY HIP-HOP LEGENDS CATALOG ═══════════

    // 1. Atlanta, GA
    RootsArtist(
      mbid: outkast,
      wikidataQid: 'Q472595',
      name: 'OutKast',
      primaryGenres: <String>['Southern Hip-Hop', 'Funk', 'Psychedelic Soul'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.7756,
      originLng: -84.3963,
      activeStartYear: 1992,
      bioSummary:
          'André 3000 and Big Boi met at Tri-Cities High School in East Point, fusing live funk, gospel choirs, and psychedelic soul to place Atlanta at the center of global hip-hop.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/OutKast',
      itunesArtistId: 460287,
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: takeoff,
      name: 'Takeoff (Migos)',
      primaryGenres: <String>['Trap', 'Southern Hip-Hop', 'Hip-Hop'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.7756,
      originLng: -84.3963,
      activeStartYear: 2008,
      deathYear: 2022,
      bioSummary:
          'Gwinnett County lyricist Kirsnick Khari Ball (Takeoff) anchored Migos with razor-precise triplet cadences that transformed modern Atlanta trap across the world.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Takeoff_(rapper)',
      memorialIds: <String>['mem-takeoff-houston'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: future,
      name: 'Future',
      primaryGenres: <String>['Trap', 'Southern Hip-Hop', 'Melodic Rap'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.7490,
      originLng: -84.3880,
      activeStartYear: 2005,
      bioSummary:
          'Raised in Atlanta’s Kirkwood neighborhood and mentored inside Dungeon Family, Nayvadius Wilburn pioneered Auto-Tuned croon-rap melancholy that defined 2010s–2020s trap.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Future_(rapper)',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: gucciMane,
      name: 'Gucci Mane',
      primaryGenres: <String>['Trap', 'Southern Hip-Hop'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.7290,
      originLng: -84.3540,
      activeStartYear: 2001,
      bioSummary:
          'Born in Bessemer, Alabama and forged in East Atlanta’s Zone 6, Gucci Mane built 1017 Records into an indie incubator launching Future, Young Thug, and Migos.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Gucci_Mane',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: killerMike,
      name: 'Killer Mike',
      primaryGenres: <String>['Southern Hip-Hop', 'Conscious Hip-Hop'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.7600,
      originLng: -84.4200,
      activeStartYear: 1995,
      bioSummary:
          'Discovered by OutKast in Atlanta’s West End, Killer Mike merges blistering civic commentary, gospel weight, and classic Southern bounce solo and in Run the Jewels.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Killer_Mike',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: youngThug,
      name: 'Young Thug',
      primaryGenres: <String>['Trap', 'Experimental Hip-Hop', 'Melodic Rap'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.7200,
      originLng: -84.4050,
      activeStartYear: 2010,
      bioSummary:
          'Atlanta’s Young Thug pushed rap vocals into elastic, melodic instrumentation, reshaping songwriting across pop, Atlanta trap, and global hip-hop.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Young_Thug',
      isHipHopLegend: true,
    ),

    // 2. Oklahoma City, OK
    RootsArtist(
      mbid: jabee,
      name: 'Jabee',
      primaryGenres: <String>['Midwest Hip-Hop', 'Conscious Hip-Hop'],
      originCity: 'Oklahoma City',
      originCitySlug: 'oklahoma_city',
      originStateCode: 'OK',
      originLat: 35.4676,
      originLng: -97.5164,
      activeStartYear: 2002,
      bioSummary:
          'Emmy-winning Oklahoma City rapper and community organizer Jabee earned praise from Chuck D for vivid storytelling rooted in OKC’s Eastside cultural heritage.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Jabee',
      isHipHopLegend: true,
    ),

    // 3. Tulsa, OK
    RootsArtist(
      mbid: litefoot,
      name: 'Litefoot',
      primaryGenres: <String>['Hip-Hop', 'Native American Hip-Hop'],
      originCity: 'Tulsa',
      originCitySlug: 'tulsa',
      originStateCode: 'OK',
      originLat: 36.1540,
      originLng: -95.9928,
      activeStartYear: 1992,
      bioSummary:
          'Raised in Tulsa, Gary "Litefoot" Davis broke barriers as a foundational pioneer of Native American hip-hop and independent distribution across the Plains.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Litefoot',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: gapBand,
      name: 'The Gap Band',
      primaryGenres: <String>['Funk', 'R&B', 'Soul'],
      originCity: 'Tulsa',
      originCitySlug: 'tulsa',
      originStateCode: 'OK',
      originLat: 36.1592,
      originLng: -95.9866,
      activeStartYear: 1967,
      bioSummary:
          'Named for Greenwood, Archer, and Pine streets in Historic Black Wall Street, Tulsa’s Wilson brothers crafted funk grooves heavily sampled by Snoop Dogg, Nas, and Kanye West.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/The_Gap_Band',
      isHipHopLegend: true,
    ),

    // 4. Dallas, TX
    RootsArtist(
      mbid: erykahBadu,
      name: 'Erykah Badu',
      primaryGenres: <String>['Neo-Soul', 'Hip-Hop Soul', 'Southern Soul'],
      originCity: 'Dallas',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7767,
      originLng: -96.7970,
      activeStartYear: 1994,
      bioSummary:
          'Dallas icon Erykah Badu fused Billie Holiday phrasing, jazz warmth, and J Dilla / OutKast hip-hop bounce into the crown jewel of the neo-soul movement.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Erykah_Badu',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: mo3,
      name: 'MO3',
      primaryGenres: <String>['Southern Hip-Hop', 'Melodic Rap'],
      originCity: 'Dallas',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7429,
      originLng: -96.8141,
      activeStartYear: 2013,
      deathYear: 2020,
      bioSummary:
          'Oak Cliff vocalist Melvin "MO3" Noble blended church-honed singing with raw Texas street testimony before his passing in Dallas in November 2020.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/MO3_(rapper)',
      memorialIds: <String>['mem-mo3-dallas'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: lilLoaded,
      name: 'Lil Loaded',
      primaryGenres: <String>['Hip-Hop', 'Texas Rap'],
      originCity: 'Dallas',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7669,
      originLng: -96.7740,
      activeStartYear: 2018,
      deathYear: 2021,
      bioSummary:
          'Dallas breakout artist Dashawn Robertson (Lil Loaded) earned national acclaim with "6locc 6a6y" before passing away in Dallas at age 20.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Lil_Loaded',
      memorialIds: <String>['mem-lilloaded-dallas'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: theDoc,
      name: 'The D.O.C.',
      primaryGenres: <String>['West Coast Hip-Hop', 'Southern Hip-Hop'],
      originCity: 'Dallas',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7830,
      originLng: -96.8067,
      activeStartYear: 1987,
      bioSummary:
          'Dallas-born lyricist Tracy Curry (The D.O.C.) bridged Texas precision with Ruthless Records and Dr. Dre’s classic West Coast era.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/The_D.O.C.',
      isHipHopLegend: true,
    ),

    // 5. Houston, TX
    RootsArtist(
      mbid: djScrew,
      name: 'DJ Screw',
      primaryGenres: <String>['Chopped and Screwed', 'Southern Hip-Hop'],
      originCity: 'Houston',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.6164,
      originLng: -95.4292,
      activeStartYear: 1990,
      deathYear: 2000,
      bioSummary:
          'Robert Earl Davis Jr. slowed vinyl records to hypnotic, syrup-thick tempos in South Houston, inventing chopped-and-screwed culture and leading the Screwed Up Click.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/DJ_Screw',
      memorialIds: <String>['mem-djscrew-houston'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: ugk,
      name: 'UGK',
      primaryGenres: <String>['Southern Hip-Hop', 'Country Rap', 'Soul Rap'],
      originCity: 'Houston',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.7418,
      originLng: -95.4581,
      activeStartYear: 1987,
      bioSummary:
          'Port Arthur’s Pimp C and Bun B fused church organ chords, Willie Hutch soul, and deep Gulf Coast blues storytelling into one of the South’s most revered catalogs.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/UGK',
      memorialIds: <String>['mem-pimpc-portarthur'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: scarface,
      name: 'Scarface',
      primaryGenres: <String>['Southern Hip-Hop', 'Gangsta Rap'],
      originCity: 'Houston',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.7604,
      originLng: -95.3698,
      activeStartYear: 1989,
      bioSummary:
          'Anchoring Houston’s Geto Boys and solo classics like "The Diary," Brad "Scarface" Jordan elevated Southern rap introspection to literary heights.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Scarface_(rapper)',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: meganTheeStallion,
      name: 'Megan Thee Stallion',
      primaryGenres: <String>['Southern Hip-Hop', 'Houston Rap', 'Trap'],
      originCity: 'Houston',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.7580,
      originLng: -95.3900,
      activeStartYear: 2016,
      bioSummary:
          'Channeling Pimp C’s candor and classic Houston bounce alongside fierce freestyling, Megan Thee Stallion commands mainstream rap with unmistakable Texas swagger.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Megan_Thee_Stallion',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: travisScott,
      name: 'Travis Scott',
      primaryGenres: <String>['Trap', 'Psychedelic Rap', 'Southern Hip-Hop'],
      originCity: 'Houston',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.7100,
      originLng: -95.4800,
      activeStartYear: 2008,
      bioSummary:
          'Mixing Houston’s DJ Screw haze with Hendrix-inspired psychedelic distortion and arena energy, Travis Scott reshaped 2010s–2020s hip-hop sonic staging.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Travis_Scott',
      isHipHopLegend: true,
    ),

    // 6. Austin, TX
    RootsArtist(
      mbid: magnaCarda,
      name: 'Magna Carda',
      primaryGenres: <String>['Jazz Rap', 'Neo-Soul', 'Hip-Hop'],
      originCity: 'Austin',
      originCitySlug: 'austin',
      originStateCode: 'TX',
      originLat: 30.2672,
      originLng: -97.7431,
      activeStartYear: 2012,
      bioSummary:
          'Austin Music Award-winning collective led by Megz Kelli and Dougie Do, carrying live instrumentation, neo-soul, and conscious hip-hop forward in Texas’s capital.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Austin,_Texas',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: nelly,
      name: 'Nelly',
      primaryGenres: <String>['Pop Rap', 'Midwest Hip-Hop', 'Southern Hip-Hop'],
      originCity: 'Austin',
      originCitySlug: 'austin',
      originStateCode: 'TX',
      originLat: 30.2672,
      originLng: -97.7431,
      activeStartYear: 1993,
      bioSummary:
          'Born in Austin, Texas and raised in St. Louis, Nelly turned sing-song Midwestern cadences and Diamond-selling hooks into early-2000s cultural ubiquity.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Nelly',
      isHipHopLegend: true,
    ),

    // 7. Miami, FL
    RootsArtist(
      mbid: rickRoss,
      name: 'Rick Ross',
      primaryGenres: <String>['Southern Hip-Hop', 'Miami Rap', 'Trap'],
      originCity: 'Miami',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 25.7617,
      originLng: -80.1918,
      activeStartYear: 2000,
      bioSummary:
          'Carol City’s Rick Ross built Maybach Music Group on luxury orchestral soul beats and booming Miami bravado.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Rick_Ross',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: twoLiveCrew,
      name: '2 Live Crew',
      primaryGenres: <String>['Miami Bass', 'Southern Hip-Hop', 'Electro'],
      originCity: 'Miami',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 25.7900,
      originLng: -80.2000,
      activeStartYear: 1984,
      bioSummary:
          'Fronted by Uncle Luke, 2 Live Crew popularized booming 808 Miami bass across America and won landmark First Amendment battles protecting hip-hop free expression.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/2_Live_Crew',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: denzelCurry,
      name: 'Denzel Curry',
      primaryGenres: <String>['Southern Hip-Hop', 'Hardcore Hip-Hop', 'Trap'],
      originCity: 'Miami',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 25.9420,
      originLng: -80.2456,
      activeStartYear: 2011,
      bioSummary:
          'Emerging from Carol City’s Raider Klan underground, Denzel Curry fuses Three 6 Mafia bounce, punk ferocity, and intricate Floridian lyricism.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Denzel_Curry',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: xxxtentacion,
      name: 'XXXTentacion',
      primaryGenres: <String>['Emo Rap', 'SoundCloud Rap', 'Trap'],
      originCity: 'Miami',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 26.2752,
      originLng: -80.1072,
      activeStartYear: 2013,
      deathYear: 2018,
      bioSummary:
          'South Florida genre-bender Jahseh Onfroy bridged raw distorted bass, acoustic vulnerability, and punk angst to define the SoundCloud rap era.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/XXXTentacion',
      memorialIds: <String>['mem-xxxtentacion-fl'],
      isHipHopLegend: true,
    ),

    // 8. Jacksonville, FL
    RootsArtist(
      mbid: foolio,
      name: 'Foolio',
      primaryGenres: <String>['Florida Rap', 'Drill', 'Southern Hip-Hop'],
      originCity: 'Jacksonville',
      originCitySlug: 'jacksonville',
      originStateCode: 'FL',
      originLat: 30.3322,
      originLng: -81.6557,
      activeStartYear: 2015,
      deathYear: 2024,
      bioSummary:
          'Jacksonville rapper Charles "Julio Foolio" Jones brought raw North Florida storytelling to national attention before his passing in Tampa in June 2024.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Foolio',
      memorialIds: <String>['mem-foolio-tampa'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: ninetyFiveSouth,
      name: '95 South',
      primaryGenres: <String>['Miami Bass', 'Southern Hip-Hop', 'Florida Bass'],
      originCity: 'Jacksonville',
      originCitySlug: 'jacksonville',
      originStateCode: 'FL',
      originLat: 30.3200,
      originLng: -81.6600,
      activeStartYear: 1992,
      bioSummary:
          'Jacksonville’s 95 South electrified dancefloors nationwide with "Whoot, There It Is," spreading Florida’s trunk-rattling 808 bass sound coast to coast.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/95_South',
      isHipHopLegend: true,
    ),

    // 9. Orlando, FL
    RootsArtist(
      mbid: djMagicMike,
      name: 'DJ Magic Mike',
      primaryGenres: <String>['Orlando Bass', 'Miami Bass', 'Electro'],
      originCity: 'Orlando',
      originCitySlug: 'orlando',
      originStateCode: 'FL',
      originLat: 28.5383,
      originLng: -81.3792,
      activeStartYear: 1988,
      bioSummary:
          'Hailed as the "King of Bass," Orlando’s DJ Magic Mike helped engineer car-audio bass culture across the American South during hip-hop’s golden decade.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/DJ_Magic_Mike',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: sixtyNineBoyz,
      name: '69 Boyz',
      primaryGenres: <String>['Orlando Bass', 'Miami Bass', 'Southern Hip-Hop'],
      originCity: 'Orlando',
      originCitySlug: 'orlando',
      originStateCode: 'FL',
      originLat: 28.5450,
      originLng: -81.3850,
      activeStartYear: 1993,
      bioSummary:
          'With the multi-platinum anthem "Tootsee Roll," 69 Boyz carried Orlando’s high-tempo party bass sound to mainstream charts.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/69_Boyz',
      isHipHopLegend: true,
    ),

    // 10. Tampa, FL
    RootsArtist(
      mbid: rodWave,
      name: 'Rod Wave',
      primaryGenres: <String>['Melodic Rap', 'Soul Trap', 'Southern Hip-Hop'],
      originCity: 'Tampa',
      originCitySlug: 'tampa',
      originStateCode: 'FL',
      originLat: 27.9506,
      originLng: -82.4572,
      activeStartYear: 2016,
      bioSummary:
          'Tampa Bay / St. Petersburg powerhouse Rod Wave pours gospel-inflected sorrow and soaring vocal runs over trap percussion, topping Billboard with raw vulnerability.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Rod_Wave',
      isHipHopLegend: true,
    ),

    // 11. Chicago, IL
    RootsArtist(
      mbid: kanyeWest,
      name: 'Kanye West',
      primaryGenres: <String>['Chipmunk Soul', 'Hip-Hop', 'Midwest Hip-Hop'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.8858,
      originLng: -87.6279,
      activeStartYear: 1996,
      bioSummary:
          'Chicago producer and rapper Kanye West reshaped 21st-century hip-hop by pitching up classic soul and gospel samples from Ray Charles, Aretha Franklin, and Otis Redding.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Kanye_West',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: common,
      name: 'Common',
      primaryGenres: <String>['Conscious Hip-Hop', 'Jazz Rap', 'Chicago Rap'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.8400,
      originLng: -87.6200,
      activeStartYear: 1991,
      bioSummary:
          'South Side lyricist Common partnered with No I.D., J Dilla, and Kanye West to deliver poetic, jazz-drenched Chicago classics anchored in warmth and social insight.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Common_(rapper)',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: chiefKeef,
      name: 'Chief Keef',
      primaryGenres: <String>['Chicago Drill', 'Trap', 'Hip-Hop'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.7800,
      originLng: -87.6200,
      activeStartYear: 2009,
      bioSummary:
          'Recording from Parkway Gardens on Chicago’s South Side, Chief Keef launched global drill music, directly shaping Brooklyn, London, and Midwest youth scenes.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Chief_Keef',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: juiceWrld,
      name: 'Juice WRLD',
      primaryGenres: <String>['Emo Rap', 'Melodic Rap', 'Chicago Rap'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.8899,
      originLng: -87.6494,
      activeStartYear: 2015,
      deathYear: 2019,
      bioSummary:
          'Chicago’s Jarad "Juice WRLD" Higgins turned effortless off-the-dome freestyles into stadium emo-rap anthems before passing away at Midway Airport in 2019.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Juice_Wrld',
      memorialIds: <String>['mem-juicewrld-chicago'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: kingVon,
      name: 'King Von',
      primaryGenres: <String>['Chicago Drill', 'Storytelling Rap'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.7780,
      originLng: -87.6190,
      activeStartYear: 2018,
      deathYear: 2020,
      bioSummary:
          'Chicago narrative rapper Dayvon Bennett (King Von) drew acclaim for vivid cinematic storytelling before losing his life in Atlanta in November 2020.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/King_Von',
      memorialIds: <String>['mem-kingvon-atlanta'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: chanceTheRapper,
      name: 'Chance the Rapper',
      primaryGenres: <String>['Gospel Rap', 'Chicago Rap', 'Indie Hip-Hop'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.7600,
      originLng: -87.6300,
      activeStartYear: 2011,
      bioSummary:
          'Winning Grammy history independently with "Coloring Book," Chance the Rapper fused Chicago church choirs, brass, and civic activism into joyful modern hip-hop.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Chance_the_Rapper',
      isHipHopLegend: true,
    ),

    // 12. Detroit, MI
    RootsArtist(
      mbid: jDilla,
      name: 'J Dilla',
      primaryGenres: <String>['Instrumental Hip-Hop', 'Soul Rap', 'Detroit'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.3370,
      originLng: -83.0478,
      activeStartYear: 1992,
      deathYear: 2006,
      bioSummary:
          'Detroit visionary James Dewitt Yancey revolutionized unquantized "drunk" drum swing on the MPC3000; his custom equipment resides in the Smithsonian NMAAHC.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/J_Dilla',
      memorialIds: <String>['mem-jdilla-detroit'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: eminem,
      name: 'Eminem',
      primaryGenres: <String>['Midwest Hip-Hop', 'Hardcore Hip-Hop', 'Detroit'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.3314,
      originLng: -83.0458,
      activeStartYear: 1988,
      bioSummary:
          'Sharpened on Detroit’s 8 Mile battle circuit alongside Proof and signed by Dr. Dre, Eminem became the best-selling rapper in history through multisyllabic ferocity.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Eminem',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: proof,
      name: 'Proof (D12)',
      primaryGenres: <String>['Midwest Hip-Hop', 'Detroit Rap'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.4494,
      originLng: -82.9841,
      activeStartYear: 1992,
      deathYear: 2006,
      bioSummary:
          'The Hip-Hop Shop host and D12 co-founder DeShaun "Proof" Holton mentored Detroit’s golden battle-rap generation before his passing in 2006.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Proof_(rapper)',
      memorialIds: <String>['mem-proof-detroit'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: bigSean,
      name: 'Big Sean',
      primaryGenres: <String>['Midwest Hip-Hop', 'Detroit Rap'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.3800,
      originLng: -83.1000,
      activeStartYear: 2005,
      bioSummary:
          'Discovered outside a Detroit radio station by Kanye West, Big Sean carried Westside Detroit ambition and sharp punchlines to multi-platinum chart success.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Big_Sean',
      isHipHopLegend: true,
    ),

    // 13. Memphis, TN
    RootsArtist(
      mbid: three6Mafia,
      name: 'Three 6 Mafia',
      primaryGenres: <String>['Memphis Rap', 'Horrorcore', 'Crunk', 'Phonk'],
      originCity: 'Memphis',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.1495,
      originLng: -90.0490,
      activeStartYear: 1991,
      bioSummary:
          'Academy Award-winning Memphis legends DJ Paul, Juicy J, Lord Infamous, Koopsta Knicca, Gangsta Boo, and Crunchy Black invented the triplet hi-hat blueprints behind trap and phonk.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Three_6_Mafia',
      memorialIds: <String>[
        'mem-lordinfamous-memphis',
        'mem-koopstaknicca-memphis',
        'mem-gangstaboo-memphis',
      ],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: youngDolph,
      name: 'Young Dolph',
      primaryGenres: <String>['Memphis Rap', 'Trap', 'Southern Hip-Hop'],
      originCity: 'Memphis',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.0840,
      originLng: -89.9927,
      activeStartYear: 2008,
      deathYear: 2021,
      bioSummary:
          'Independent Paper Route Empire founder Adolph Thornton Jr. (Young Dolph) embodied Castalia hustle and mentorship before his tragic passing in South Memphis.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Young_Dolph',
      memorialIds: <String>['mem-youngdolph-memphis'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: eightBallMjg,
      name: '8Ball & MJG',
      primaryGenres: <String>['Memphis Rap', 'Southern Hip-Hop'],
      originCity: 'Memphis',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.1300,
      originLng: -90.0200,
      activeStartYear: 1991,
      bioSummary:
          'Orange Mound icons 8Ball & MJG laid the smooth, bass-heavy Southern duo blueprint alongside UGK and OutKast during the early 1990s.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/8Ball_%26_MJG',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: yoGotti,
      name: 'Yo Gotti',
      primaryGenres: <String>['Memphis Rap', 'Trap', 'Southern Hip-Hop'],
      originCity: 'Memphis',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.1600,
      originLng: -89.9800,
      activeStartYear: 1996,
      bioSummary:
          'North Memphis veteran Yo Gotti turned grassroots mixtape persistence into the powerhouse CMG label amplifying GloRilla, Moneybagg Yo, and EST Gee.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Yo_Gotti',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: glorilla,
      name: 'GloRilla',
      primaryGenres: <String>['Memphis Rap', 'Crunk', 'Southern Hip-Hop'],
      originCity: 'Memphis',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.2000,
      originLng: -89.9700,
      activeStartYear: 2019,
      bioSummary:
          'Frayser’s GloRilla revived bold Memphis bass cadence and Gangsta Boo’s fearless spirit, breaking globally with anthemic modern Southern energy.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/GloRilla',
      isHipHopLegend: true,
    ),

    // 14. Nashville, TN
    RootsArtist(
      mbid: youngBuck,
      name: 'Young Buck',
      primaryGenres: <String>['Southern Hip-Hop', 'Tennessee Rap'],
      originCity: 'Nashville',
      originCitySlug: 'nashville',
      originStateCode: 'TN',
      originLat: 36.1627,
      originLng: -86.7816,
      activeStartYear: 1995,
      bioSummary:
          'Representing "Cashville," Young Buck bridged Nashville grit with Cash Money roots and multi-platinum G-Unit anthems.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Young_Buck',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: starlito,
      name: 'Starlito',
      primaryGenres: <String>['Southern Hip-Hop', 'Nashville Rap'],
      originCity: 'Nashville',
      originCitySlug: 'nashville',
      originStateCode: 'TN',
      originLat: 36.1500,
      originLng: -86.7900,
      activeStartYear: 2005,
      bioSummary:
          'Nashville lyricist Starlito built a fierce independent following across the South with candid introspection and prolific Grind Hard collaborations.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Starlito',
      isHipHopLegend: true,
    ),

    // 15. Phoenix, AZ
    RootsArtist(
      mbid: injuryReserve,
      name: 'Injury Reserve',
      primaryGenres: <String>['Experimental Hip-Hop', 'Jazz Rap'],
      originCity: 'Phoenix',
      originCitySlug: 'phoenix',
      originStateCode: 'AZ',
      originLat: 33.4484,
      originLng: -112.0740,
      activeStartYear: 2013,
      bioSummary:
          'Acclaimed Phoenix/Tempe trio pushing avant-garde jazz rap and boundary-breaking sound design out of the American Southwest.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Injury_Reserve',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: futuristic,
      name: 'Futuristic',
      primaryGenres: <String>['Hip-Hop', 'Pop Rap'],
      originCity: 'Phoenix',
      originCitySlug: 'phoenix',
      originStateCode: 'AZ',
      originLat: 33.4255,
      originLng: -111.9400,
      activeStartYear: 2009,
      bioSummary:
          'Tempe/Phoenix independent powerhouse Futuristic turned rapid-fire Midwest-meets-Southwest flows into millions of direct-to-fan streams.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Futuristic_(rapper)',
      isHipHopLegend: true,
    ),

    // 16. Little Rock, AR
    RootsArtist(
      mbid: kariFaux,
      name: 'Kari Faux',
      primaryGenres: <String>['Southern Hip-Hop', 'Alternative R&B', 'Funk'],
      originCity: 'Little Rock',
      originCitySlug: 'little_rock',
      originStateCode: 'AR',
      originLat: 34.7465,
      originLng: -92.2896,
      activeStartYear: 2012,
      bioSummary:
          'Little Rock artist and producer Kari Faux merges Southern rap confidence with sharp funk grooves, earning praise from Childish Gambino and HBO’s Insecure.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Kari_Faux',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: bankrollFreddie,
      name: 'Bankroll Freddie',
      primaryGenres: <String>['Southern Hip-Hop', 'Trap'],
      originCity: 'Little Rock',
      originCitySlug: 'little_rock',
      originStateCode: 'AR',
      originLat: 34.7300,
      originLng: -92.2800,
      activeStartYear: 2017,
      bioSummary:
          'Arkansas standout Bankroll Freddie brought Helena and Little Rock cadence onto the national Quality Control roster.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Bankroll_Freddie',
      isHipHopLegend: true,
    ),

    // 17. Denver, CO
    RootsArtist(
      mbid: flobots,
      name: 'Flobots',
      primaryGenres: <String>['Alternative Hip-Hop', 'Conscious Hip-Hop'],
      originCity: 'Denver',
      originCitySlug: 'denver',
      originStateCode: 'CO',
      originLat: 39.7392,
      originLng: -104.9903,
      activeStartYear: 2000,
      bioSummary:
          'Formed in Denver, Flobots paired sharp civic storytelling with live viola and brass on the chart-topping anthem "Handlebars."',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Flobots',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: trevRich,
      name: 'Trev Rich',
      primaryGenres: <String>['Hip-Hop', 'Melodic Rap'],
      originCity: 'Denver',
      originCitySlug: 'denver',
      originStateCode: 'CO',
      originLat: 39.7500,
      originLng: -104.9800,
      activeStartYear: 2010,
      bioSummary:
          'Denver-born vocalist and rapper Trev Rich put Mile High lyricism on major stages through Cash Money collaborations and soulful regional releases.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Denver',
      isHipHopLegend: true,
    ),

    // 18. Indianapolis, IN
    RootsArtist(
      mbid: freddieGibbs,
      name: 'Freddie Gibbs',
      primaryGenres: <String>['Gangsta Rap', 'Midwest Hip-Hop', 'Soul Rap'],
      originCity: 'Indianapolis',
      originCitySlug: 'indianapolis',
      originStateCode: 'IN',
      originLat: 39.7684,
      originLng: -86.1581,
      activeStartYear: 2004,
      bioSummary:
          'Gary, Indiana powerhouse Freddie Gibbs represents Indiana hip-hop globally, pairing razor-sharp technical cadence with Madlib and The Alchemist soul loops.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Freddie_Gibbs',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: markBattles,
      name: 'Mark Battles',
      primaryGenres: <String>['Midwest Hip-Hop', 'Indie Hip-Hop'],
      originCity: 'Indianapolis',
      originCitySlug: 'indianapolis',
      originStateCode: 'IN',
      originLat: 39.7700,
      originLng: -86.1600,
      activeStartYear: 2010,
      bioSummary:
          'Indianapolis Fly America founder Mark Battles built an independent Midwest movement anchored by melodic honesty and national collaborations.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Mark_Battles',
      isHipHopLegend: true,
    ),

    // 19. Des Moines, IA
    RootsArtist(
      mbid: tBoz,
      name: 'T-Boz (TLC)',
      primaryGenres: <String>['Hip-Hop Soul', 'R&B', 'New Jack Swing'],
      originCity: 'Des Moines',
      originCitySlug: 'des_moines',
      originStateCode: 'IA',
      originLat: 41.5868,
      originLng: -93.6250,
      activeStartYear: 1990,
      bioSummary:
          'Born in Des Moines, Iowa before anchoring TLC in Atlanta, Tionne "T-Boz" Watkins helped turn hip-hop soul into the defining voice of 1990s global pop.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/T-Boz',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: youngFyre,
      name: 'Young Fyre',
      primaryGenres: <String>['Hip-Hop Production', 'R&B', 'Midwest Hip-Hop'],
      originCity: 'Des Moines',
      originCitySlug: 'des_moines',
      originStateCode: 'IA',
      originLat: 41.5900,
      originLng: -93.6100,
      activeStartYear: 2005,
      bioSummary:
          'Des Moines-born Grammy-winning producer Tramaine Winfrey crafted smash beats for Lil Wayne, Tech N9ne, T-Pain, and Britney Spears.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Young_Fyre',
      isHipHopLegend: true,
    ),

    // 20. Wichita, KS
    RootsArtist(
      mbid: xv,
      name: 'XV',
      primaryGenres: <String>['Midwest Hip-Hop', 'Alternative Hip-Hop'],
      originCity: 'Wichita',
      originCitySlug: 'wichita',
      originStateCode: 'KS',
      originLat: 37.6872,
      originLng: -97.3301,
      activeStartYear: 2006,
      bioSummary:
          'Wichita lyricist Donavan "XV" LaNier put Kansas on the national mixtape map with "Zero Heroes" and acclaimed collaborations alongside J. Cole and Wiz Khalifa.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/XV_(rapper)',
      isHipHopLegend: true,
    ),

    // 21. Louisville, KY
    RootsArtist(
      mbid: jackHarlow,
      name: 'Jack Harlow',
      primaryGenres: <String>['Pop Rap', 'Southern Hip-Hop'],
      originCity: 'Louisville',
      originCitySlug: 'louisville',
      originStateCode: 'KY',
      originLat: 38.2527,
      originLng: -85.7585,
      activeStartYear: 2015,
      bioSummary:
          'Louisville chart-topper Jack Harlow rose through Private Garden collective roots to spotlight Kentucky hip-hop worldwide with effortless charisma.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Jack_Harlow',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: brysonTiller,
      name: 'Bryson Tiller',
      primaryGenres: <String>['Trap Soul', 'R&B', 'Hip-Hop Soul'],
      originCity: 'Louisville',
      originCitySlug: 'louisville',
      originStateCode: 'KY',
      originLat: 38.2400,
      originLng: -85.7600,
      activeStartYear: 2011,
      bioSummary:
          'With "Trapsoul," Louisville’s Bryson Tiller codified the modern fusion of moody R&B falsetto and crisp 808 trap percussion.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Bryson_Tiller',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: estGee,
      name: 'EST Gee',
      primaryGenres: <String>['Southern Hip-Hop', 'Street Rap'],
      originCity: 'Louisville',
      originCitySlug: 'louisville',
      originStateCode: 'KY',
      originLat: 38.2600,
      originLng: -85.7900,
      activeStartYear: 2018,
      bioSummary:
          'Backed by Yo Gotti’s CMG, Louisville’s EST Gee cemented Kentucky’s raw, urgent voice on contemporary Billboard rap charts.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/EST_Gee',
      isHipHopLegend: true,
    ),

    // 22. New Orleans, LA
    RootsArtist(
      mbid: lilWayne,
      name: 'Lil Wayne',
      primaryGenres: <String>['Southern Hip-Hop', 'New Orleans Rap', 'Mixtape'],
      originCity: 'New Orleans',
      originCitySlug: 'new_orleans',
      originStateCode: 'LA',
      originLat: 29.9511,
      originLng: -90.0715,
      activeStartYear: 1995,
      bioSummary:
          'From Hollygrove Hot Boy to global architect of Young Money, Lil Wayne’s punchline density and Auto-Tuned experimentation shaped virtually every modern rapper.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Lil_Wayne',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: masterP,
      name: 'Master P',
      primaryGenres: <String>['Southern Hip-Hop', 'New Orleans Rap'],
      originCity: 'New Orleans',
      originCitySlug: 'new_orleans',
      originStateCode: 'LA',
      originLat: 29.9600,
      originLng: -90.0800,
      activeStartYear: 1990,
      bioSummary:
          'Calliope Projects mogul Percy "Master P" Miller built No Limit Records into an unprecedented independent ownership empire retaining 100% of his masters.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Master_P',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: juvenile,
      name: 'Juvenile',
      primaryGenres: <String>['New Orleans Bounce', 'Southern Hip-Hop'],
      originCity: 'New Orleans',
      originCitySlug: 'new_orleans',
      originStateCode: 'LA',
      originLat: 29.9400,
      originLng: -90.0900,
      activeStartYear: 1991,
      bioSummary:
          'Magnolia Projects legend Juvenile took New Orleans bounce cadences global over Mannie Fresh beats with the timeless classic "Back That Azz Up."',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Juvenile_(rapper)',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: souljaSlim,
      name: 'Soulja Slim',
      primaryGenres: <String>['New Orleans Rap', 'Southern Hip-Hop'],
      originCity: 'New Orleans',
      originCitySlug: 'new_orleans',
      originStateCode: 'LA',
      originLat: 30.0038,
      originLng: -90.0628,
      activeStartYear: 1994,
      deathYear: 2003,
      bioSummary:
          'Magnolia Projects voice James "Soulja Slim" Tapp Jr. penned enduring New Orleans classics including the No. 1 hit "Slow Motion" before passing away in Gentilly.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Soulja_Slim',
      memorialIds: <String>['mem-souljaslim-nola'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: magnoliaShorty,
      name: 'Magnolia Shorty',
      primaryGenres: <String>['New Orleans Bounce', 'Southern Hip-Hop'],
      originCity: 'New Orleans',
      originCitySlug: 'new_orleans',
      originStateCode: 'LA',
      originLat: 30.0365,
      originLng: -89.9693,
      activeStartYear: 1993,
      deathYear: 2010,
      bioSummary:
          'Revered as the "Queen of Bounce," Renetta Lowe-Bridgewater helped ignite early Cash Money Records and New Orleans call-and-response club culture.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Magnolia_Shorty',
      memorialIds: <String>['mem-magnoliashorty-nola'],
      isHipHopLegend: true,
    ),

    // 23. Kansas City, MO
    RootsArtist(
      mbid: techN9ne,
      name: 'Tech N9ne',
      primaryGenres: <String>['Midwest Hip-Hop', 'Chopper', 'Horrorcore'],
      originCity: 'Kansas City',
      originCitySlug: 'kansas_city',
      originStateCode: 'MO',
      originLat: 39.0997,
      originLng: -94.5786,
      activeStartYear: 1991,
      bioSummary:
          'Co-founder of Strange Music, Kansas City’s Tech N9ne pioneered rapid-fire chopper flows and one of the most lucrative independent touring empires in hip-hop.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Tech_N9ne',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: macDre,
      name: 'Mac Dre',
      primaryGenres: <String>['Hyphy', 'West Coast Hip-Hop', 'Bay Area'],
      originCity: 'Kansas City',
      originCitySlug: 'kansas_city',
      originStateCode: 'MO',
      originLat: 38.9726,
      originLng: -94.5579,
      activeStartYear: 1989,
      deathYear: 2004,
      bioSummary:
          'Vallejo, California hyphy architect Andre "Mac Dre" Hicks transformed Bay Area funk slang and independence; he is memorialized along US-71 in Kansas City.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Mac_Dre',
      memorialIds: <String>['mem-macdre-kc'],
      isHipHopLegend: true,
    ),

    // 24. Las Vegas, NV
    RootsArtist(
      mbid: tupacShakur,
      wikidataQid: 'Q6107',
      name: 'Tupac Shakur (2Pac)',
      primaryGenres: <String>['West Coast Hip-Hop', 'Conscious Hip-Hop'],
      originCity: 'Las Vegas',
      originCitySlug: 'las_vegas',
      originStateCode: 'NV',
      originLat: 36.1147,
      originLng: -115.1636,
      activeStartYear: 1989,
      deathYear: 1996,
      bioSummary:
          'Poet, actor, and revolutionary lyricist, Tupac Shakur rose from Harlem, Baltimore, and Oakland’s Digital Underground to become hip-hop’s enduring global symbol of truth and compassion.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Tupac_Shakur',
      memorialIds: <String>['mem-tupac-vegas'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: dizzyWright,
      name: 'Dizzy Wright',
      primaryGenres: <String>['West Coast Hip-Hop', 'Conscious Hip-Hop'],
      originCity: 'Las Vegas',
      originCitySlug: 'las_vegas',
      originStateCode: 'NV',
      originLat: 36.1699,
      originLng: -115.1398,
      activeStartYear: 2010,
      bioSummary:
          'Las Vegas-raised XXL Freshman Dizzy Wright championed Bone Thugs-inspired melody and positive independent hip-hop throughout the 2010s.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Dizzy_Wright',
      isHipHopLegend: true,
    ),

    // 25. Charlotte, NC
    RootsArtist(
      mbid: dababy,
      name: 'DaBaby',
      primaryGenres: <String>['Southern Hip-Hop', 'Charlotte Rap'],
      originCity: 'Charlotte',
      originCitySlug: 'charlotte',
      originStateCode: 'NC',
      originLat: 35.2271,
      originLng: -80.8431,
      activeStartYear: 2014,
      bioSummary:
          'Charlotte’s DaBaby exploded from Queen City grassroots marketing to command multiple Billboard No. 1 hits with razor-dry comic delivery.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/DaBaby',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: jCole,
      name: 'J. Cole',
      primaryGenres: <String>['Conscious Hip-Hop', 'Southern Hip-Hop'],
      originCity: 'Charlotte',
      originCitySlug: 'charlotte',
      originStateCode: 'NC',
      originLat: 35.0527,
      originLng: -78.8784,
      activeStartYear: 2007,
      bioSummary:
          'Raised in Fayetteville, North Carolina, Dreamville founder J. Cole honors Tupac, Nas, and OutKast through soulful, self-produced platinum storytelling.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/J._Cole',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: rapsody,
      name: 'Rapsody',
      primaryGenres: <String>['Conscious Hip-Hop', 'Boom-Bap', 'Soul Rap'],
      originCity: 'Charlotte',
      originCitySlug: 'charlotte',
      originStateCode: 'NC',
      originLat: 35.4518,
      originLng: -77.6811,
      activeStartYear: 2008,
      bioSummary:
          'North Carolina’s Grammy-nominated lyricist Rapsody channels 9th Wonder soul chops, MC Lyte precision, and Nina Simone truth into modern classic albums.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Rapsody',
      isHipHopLegend: true,
    ),

    // 26. Columbus, OH
    RootsArtist(
      mbid: blueprint,
      name: 'Blueprint',
      primaryGenres: <String>['Underground Hip-Hop', 'Midwest Hip-Hop'],
      originCity: 'Columbus',
      originCitySlug: 'columbus',
      originStateCode: 'OH',
      originLat: 39.9612,
      originLng: -82.9988,
      activeStartYear: 1998,
      bioSummary:
          'Columbus producer-MC Blueprint (Soul Position / Weightless Recordings) helped build Ohio’s vibrant independent hip-hop infrastructure.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Blueprint_(rapper)',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: boneThugs,
      name: 'Bone Thugs-n-Harmony',
      primaryGenres: <String>['Midwest Hip-Hop', 'G-Funk', 'Harmonic Rap'],
      originCity: 'Columbus',
      originCitySlug: 'columbus',
      originStateCode: 'OH',
      originLat: 41.4993,
      originLng: -81.6944,
      activeStartYear: 1991,
      bioSummary:
          'Discovered by Eazy-E out of Ohio, Bone Thugs-n-Harmony invented fast melodic singing-rapping harmony that echoed through Tupac, Migos, and Juice WRLD.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Bone_Thugs-n-Harmony',
      isHipHopLegend: true,
    ),

    // 27. Philadelphia, PA
    RootsArtist(
      mbid: theRoots,
      name: 'The Roots',
      primaryGenres: <String>['Jazz Rap', 'Live Hip-Hop', 'Neo-Soul'],
      originCity: 'Philadelphia',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 39.9526,
      originLng: -75.1652,
      activeStartYear: 1987,
      bioSummary:
          'Anchored by Questlove and Black Thought, Philadelphia’s The Roots turned live soul-jazz musicianship into hip-hop’s most durable ensemble legacy.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/The_Roots',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: meekMill,
      name: 'Meek Mill',
      primaryGenres: <String>['East Coast Hip-Hop', 'Philly Rap', 'Trap'],
      originCity: 'Philadelphia',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 39.9800,
      originLng: -75.1700,
      activeStartYear: 2003,
      bioSummary:
          'North Philly’s Meek Mill carried high-octane street battle passion into stadium anthems like "Dreams and Nightmares" and criminal-justice reform.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Meek_Mill',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: lilUziVert,
      name: 'Lil Uzi Vert',
      primaryGenres: <String>['Emo Rap', 'Melodic Rap', 'Trap'],
      originCity: 'Philadelphia',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 39.9600,
      originLng: -75.1600,
      activeStartYear: 2010,
      bioSummary:
          'Philadelphia’s Lil Uzi Vert fused rockstar energy, hyper-melodic synth hooks, and Atlanta trap influence to define a generation.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Lil_Uzi_Vert',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: pnbRock,
      name: 'PnB Rock',
      primaryGenres: <String>['Melodic Rap', 'Philly Rap', 'R&B'],
      originCity: 'Philadelphia',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 34.0350,
      originLng: -118.2738,
      activeStartYear: 2014,
      deathYear: 2022,
      bioSummary:
          'Germantown, Philadelphia melodic artist Rakim Allen (PnB Rock) fused vulnerable R&B hooks with East Coast street rap before his tragic passing in South Los Angeles.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/PnB_Rock',
      memorialIds: <String>['mem-pnbrock-la'],
      isHipHopLegend: true,
    ),

    // 28. Columbia, SC
    RootsArtist(
      mbid: speakerKnockerz,
      name: 'Speaker Knockerz',
      primaryGenres: <String>['Melodic Trap', 'Southern Hip-Hop'],
      originCity: 'Columbia',
      originCitySlug: 'columbia',
      originStateCode: 'SC',
      originLat: 34.0007,
      originLng: -81.0348,
      activeStartYear: 2010,
      deathYear: 2014,
      bioSummary:
          'Self-taught Columbia producer-vocalist Derek McAllister Jr. crafted the glistening Auto-Tune melodic trap grammar echoed by A Boogie, Lil Tecca, and global rap.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Speaker_Knockerz',
      memorialIds: <String>['mem-speakerknockerz-columbia'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: youngJeezy,
      name: 'Jeezy',
      primaryGenres: <String>['Trap', 'Southern Hip-Hop'],
      originCity: 'Columbia',
      originCitySlug: 'columbia',
      originStateCode: 'SC',
      originLat: 34.0100,
      originLng: -81.0200,
      activeStartYear: 1998,
      bioSummary:
          'Born in Columbia, South Carolina before conquering Atlanta, Jeezy pioneered anthemic motivational trap with "Let’s Get It: Thug Motivation 101."',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Jeezy',
      isHipHopLegend: true,
    ),

    // 29. Birmingham, AL
    RootsArtist(
      mbid: ybnNahmir,
      name: 'YBN Nahmir',
      primaryGenres: <String>['Southern Hip-Hop', 'Viral Rap'],
      originCity: 'Birmingham',
      originCitySlug: 'birmingham',
      originStateCode: 'AL',
      originLat: 33.5186,
      originLng: -86.8104,
      activeStartYear: 2015,
      bioSummary:
          'Birmingham’s YBN Nahmir fused West Coast bounce with Alabama youth energy on the breakthrough platinum hit "Rubbin Off the Paint."',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/YBN_Nahmir',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: doeB,
      name: 'Doe B',
      primaryGenres: <String>['Southern Hip-Hop', 'Alabama Rap'],
      originCity: 'Birmingham',
      originCitySlug: 'birmingham',
      originStateCode: 'AL',
      originLat: 32.3698,
      originLng: -86.2947,
      activeStartYear: 2009,
      deathYear: 2013,
      bioSummary:
          'Alabama Hustle Gang standout Glenn "Doe B" Clifton Jr. rallied statewide pride before passing away in Montgomery in December 2013.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Doe_B',
      memorialIds: <String>['mem-doeb-montgomery'],
      isHipHopLegend: true,
    ),

    // 30. Milwaukee, WI
    RootsArtist(
      mbid: ishdarr,
      name: 'IshDARR',
      primaryGenres: <String>['Midwest Hip-Hop', 'Alternative Hip-Hop'],
      originCity: 'Milwaukee',
      originCitySlug: 'milwaukee',
      originStateCode: 'WI',
      originLat: 43.0389,
      originLng: -87.9065,
      activeStartYear: 2014,
      bioSummary:
          'Milwaukee lyricist IshDARR earned global acclaim blending jazzy introspection, soulful melodies, and Cream City grit.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/IshDARR',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: arrestedDevelopment,
      name: 'Arrested Development',
      primaryGenres: <String>['Alternative Hip-Hop', 'Conscious Hip-Hop'],
      originCity: 'Milwaukee',
      originCitySlug: 'milwaukee',
      originStateCode: 'WI',
      originLat: 43.0500,
      originLng: -87.9100,
      activeStartYear: 1988,
      bioSummary:
          'Co-founded by Milwaukee-born Speech and thriving in Atlanta, Arrested Development won Grammy history with "Tennessee" blending Southern blues and joyful uplift.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Arrested_Development_(group)',
      isHipHopLegend: true,
    ),

    // 31. Seattle, WA
    RootsArtist(
      mbid: sirMixALot,
      name: 'Sir Mix-a-Lot',
      primaryGenres: <String>['West Coast Hip-Hop', 'Bass Rap', 'Seattle'],
      originCity: 'Seattle',
      originCitySlug: 'seattle',
      originStateCode: 'WA',
      originLat: 47.6062,
      originLng: -122.3321,
      activeStartYear: 1983,
      bioSummary:
          'Pacific Northwest legend Sir Mix-a-Lot put Seattle bass rap atop the Billboard Hot 100 while championing independent production out of the Rainier Valley.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Sir_Mix-a-Lot',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: macklemore,
      name: 'Macklemore',
      primaryGenres: <String>['Seattle Hip-Hop', 'Pop Rap', 'Indie Hip-Hop'],
      originCity: 'Seattle',
      originCitySlug: 'seattle',
      originStateCode: 'WA',
      originLat: 47.6100,
      originLng: -122.3400,
      activeStartYear: 2000,
      bioSummary:
          'Alongside Ryan Lewis, Seattle’s Macklemore notched unprecedented independent No. 1 chart runs anchored by Northwest horn hooks and social storytelling.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Macklemore',
      isHipHopLegend: true,
    ),

    // 32. Savannah, GA
    RootsArtist(
      mbid: camoflauge,
      name: 'Camoflauge',
      primaryGenres: <String>['Southern Hip-Hop', 'Savannah Rap'],
      originCity: 'Savannah',
      originCitySlug: 'savannah',
      originStateCode: 'GA',
      originLat: 32.0493,
      originLng: -81.1068,
      activeStartYear: 1998,
      deathYear: 2003,
      bioSummary:
          'Savannah pioneer Jason "Camoflauge" Johnson carried Coastal Georgia onto national hip-hop charts with "Cut Friends" before his passing in 2003.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Camoflauge',
      memorialIds: <String>['mem-camoflauge-savannah'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: quandoRondo,
      name: 'Quando Rondo',
      primaryGenres: <String>['Melodic Rap', 'Southern Hip-Hop'],
      originCity: 'Savannah',
      originCitySlug: 'savannah',
      originStateCode: 'GA',
      originLat: 32.0809,
      originLng: -81.0912,
      activeStartYear: 2017,
      bioSummary:
          'Savannah’s Quando Rondo merges raw emotional melodies with Southern trap testimony, carrying Coastal Georgia’s sound worldwide.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Quando_Rondo',
      isHipHopLegend: true,
    ),

    // 33. Los Angeles, CA
    RootsArtist(
      mbid: kendrickLamar,
      wikidataQid: 'Q130798',
      name: 'Kendrick Lamar',
      primaryGenres: <String>['West Coast Hip-Hop', 'Conscious Hip-Hop', 'Jazz'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.8958,
      originLng: -118.2201,
      activeStartYear: 2003,
      bioSummary:
          'The first non-classical/jazz artist awarded the Pulitzer Prize for Music, Compton’s Kendrick Lamar weaves Tupac, OutKast, and Black jazz history into modern epic albums.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Kendrick_Lamar',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: drDre,
      name: 'Dr. Dre',
      primaryGenres: <String>['G-Funk', 'West Coast Hip-Hop', 'Gangsta Rap'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.8958,
      originLng: -118.2201,
      activeStartYear: 1984,
      bioSummary:
          'From N.W.A to Death Row and Aftermath, Dr. Dre synthesized P-Funk grooves into G-funk and launched Snoop Dogg, Eminem, 50 Cent, and Kendrick Lamar.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Dr._Dre',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: snoopDogg,
      name: 'Snoop Dogg',
      primaryGenres: <String>['G-Funk', 'West Coast Hip-Hop'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.7701,
      originLng: -118.1937,
      activeStartYear: 1991,
      bioSummary:
          'Long Beach cultural ambassador Snoop Dogg brought laid-back melodic charisma over Dr. Dre’s P-Funk synths to become one of music’s most recognizable icons.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Snoop_Dogg',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: iceCube,
      name: 'Ice Cube',
      primaryGenres: <String>['West Coast Hip-Hop', 'Gangsta Rap'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.9600,
      originLng: -118.3000,
      activeStartYear: 1986,
      bioSummary:
          'South Central’s primary pen behind N.W.A and "AmeriKKKa’s Most Wanted," Ice Cube sharpened political fury into enduring West Coast cinema and music.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Ice_Cube',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: eazyE,
      name: 'Eazy-E',
      primaryGenres: <String>['West Coast Hip-Hop', 'Gangsta Rap'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.8958,
      originLng: -118.2201,
      activeStartYear: 1986,
      deathYear: 1995,
      bioSummary:
          'Ruthless Records founder and N.W.A spark plug Eric "Eazy-E" Wright bankrolled West Coast hip-hop’s independence from Compton before his passing in 1995.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Eazy-E',
      memorialIds: <String>['mem-eazye-compton'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: nateDogg,
      name: 'Nate Dogg',
      primaryGenres: <String>['G-Funk', 'West Coast Hip-Hop', 'R&B'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.7966,
      originLng: -118.1790,
      activeStartYear: 1990,
      deathYear: 2011,
      bioSummary:
          'With church-trained baritone poise, Long Beach’s Nate Dogg gave G-funk its unmistakable melodic hook signature across classics like "Regulate."',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Nate_Dogg',
      memorialIds: <String>['mem-natedogg-longbeach'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: nipseyHussle,
      name: 'Nipsey Hussle',
      primaryGenres: <String>['West Coast Hip-Hop', 'Entrepreneurial Rap'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.9891,
      originLng: -118.3310,
      activeStartYear: 2005,
      deathYear: 2019,
      bioSummary:
          'Crenshaw icon Ermias "Nipsey Hussle" Asghedom turned independent ownership and neighborhood investment into a living legacy commemorated at Nipsey Hussle Square.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Nipsey_Hussle',
      memorialIds: <String>['mem-nipsey-la'],
      isHipHopLegend: true,
    ),

    // 34. San Francisco Bay Area, CA
    RootsArtist(
      mbid: e40,
      name: 'E-40',
      primaryGenres: <String>['Hyphy', 'Bay Area Rap', 'West Coast Hip-Hop'],
      originCity: 'San Francisco',
      originCitySlug: 'san_francisco',
      originStateCode: 'CA',
      originLat: 38.1041,
      originLng: -122.2566,
      activeStartYear: 1986,
      bioSummary:
          'Vallejo innovator Earl "E-40" Stevens enriched hip-hop’s dictionary with inventive slang, eccentric cadences, and fierce Bay Area independent business savvy.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/E-40',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: tooShort,
      name: 'Too \$hort',
      primaryGenres: <String>['Bay Area Rap', 'Funk Rap', 'West Coast Hip-Hop'],
      originCity: 'San Francisco',
      originCitySlug: 'san_francisco',
      originStateCode: 'CA',
      originLat: 37.8044,
      originLng: -122.2712,
      activeStartYear: 1983,
      bioSummary:
          'Selling trunk-load cassettes in East Oakland before pioneering Bay Area basslines, Too \$hort inspired Southern and West Coast indie legends alike.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Too_Short',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: shockG,
      name: 'Shock G (Digital Underground)',
      primaryGenres: <String>['Bay Area Rap', 'P-Funk Rap', 'Hip-Hop'],
      originCity: 'San Francisco',
      originCitySlug: 'san_francisco',
      originStateCode: 'CA',
      originLat: 37.8044,
      originLng: -122.2712,
      activeStartYear: 1987,
      deathYear: 2021,
      bioSummary:
          'Oakland funk-rap architect Gregory "Shock G" Jacobs founded Digital Underground, flipped Parliament-Funkadelic grooves, and gave Tupac Shakur his first national break.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Shock_G',
      memorialIds: <String>['mem-shockg-oakland'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: theJacka,
      name: 'The Jacka',
      primaryGenres: <String>['Bay Area Rap', 'Mob Music'],
      originCity: 'San Francisco',
      originCitySlug: 'san_francisco',
      originStateCode: 'CA',
      originLat: 37.7478,
      originLng: -122.1592,
      activeStartYear: 1995,
      deathYear: 2015,
      bioSummary:
          'East Bay Mob Figaz lyricist Dominick "The Jacka" Newton earned beloved cult status for soulful, reflective street anthems before his passing in Oakland.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/The_Jacka',
      memorialIds: <String>['mem-thejacka-oakland'],
      isHipHopLegend: true,
    ),

    // 35. New York, NY
    RootsArtist(
      mbid: notoriousBig,
      name: 'The Notorious B.I.G.',
      primaryGenres: <String>['East Coast Hip-Hop', 'Gangsta Rap', 'Boom-Bap'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.6895,
      originLng: -73.9442,
      activeStartYear: 1992,
      deathYear: 1997,
      bioSummary:
          'Brooklyn storyteller Christopher Wallace paired buttery cadence, effortless internal rhymes, and cinematic soul samples to stand among hip-hop’s greatest MCs.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/The_Notorious_B.I.G.',
      memorialIds: <String>['mem-biggie-la'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: nas,
      name: 'Nas',
      primaryGenres: <String>['East Coast Hip-Hop', 'Boom-Bap', 'Conscious'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.7555,
      originLng: -73.9436,
      activeStartYear: 1991,
      bioSummary:
          'Raised in Queensbridge by jazz trumpeter Olu Dara, Nas penned "Illmatic"—widely hailed as hip-hop’s lyrical gold standard.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Nas',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: jayZ,
      name: 'Jay-Z',
      primaryGenres: <String>['East Coast Hip-Hop', 'Soul Rap'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.6970,
      originLng: -73.9495,
      activeStartYear: 1986,
      bioSummary:
          'From Brooklyn’s Marcy Houses to hip-hop’s first billionaire mogul, Jay-Z built Roc-A-Fella and Roc Nation on sharp double-entendres and soulful production.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Jay-Z',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: rakim,
      name: 'Rakim',
      primaryGenres: <String>['Golden Age Hip-Hop', 'East Coast Hip-Hop'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.7128,
      originLng: -74.0060,
      activeStartYear: 1985,
      bioSummary:
          'Channeling John Coltrane’s saxophone phrasing, Rakim revolutionized MCing with cool internal rhymes and jazz-synced pocket flows.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Rakim',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: wuTangClan,
      name: 'Wu-Tang Clan',
      primaryGenres: <String>['East Coast Hip-Hop', 'Hardcore Hip-Hop'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.6400,
      originLng: -74.0800,
      activeStartYear: 1992,
      bioSummary:
          'Staten Island’s nine-member collective blended gritty soul loops, Isaac Hayes warmth, and martial-arts lore, including the unforgettable Ol’ Dirty Bastard.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Wu-Tang_Clan',
      memorialIds: <String>['mem-odb-manhattan'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: runDmc,
      name: 'Run-D.M.C.',
      primaryGenres: <String>['Old-School Hip-Hop', 'Rap Rock'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.7082,
      originLng: -73.7554,
      activeStartYear: 1981,
      bioSummary:
          'Hollis, Queens pioneers Run, D.M.C., and Jam Master Jay broke hip-hop onto MTV, arena stages, and the Rock & Roll Hall of Fame.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Run-DMC',
      memorialIds: <String>['mem-jammasterjay-nyc'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: bigL,
      name: 'Big L',
      primaryGenres: <String>['East Coast Hip-Hop', 'Boom-Bap'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.8169,
      originLng: -73.9383,
      activeStartYear: 1990,
      deathYear: 1999,
      bioSummary:
          'Harlem D.I.T.C. prodigy Lamont Coleman perfected razor-sharp punchline lyricism honored by a beloved mural on 139th Street and Lenox Avenue.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Big_L',
      memorialIds: <String>['mem-bigl-nyc'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: tribeCalledQuest,
      name: 'A Tribe Called Quest',
      primaryGenres: <String>['Jazz Rap', 'East Coast Hip-Hop'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.6928,
      originLng: -73.7604,
      activeStartYear: 1985,
      bioSummary:
          'St. Albans, Queens visionaries Q-Tip, Phife Dawg, Ali Shaheed Muhammad, and Jarobi fused jazz basslines with soulful chemistry that birthed J Dilla and Kanye West’s ear.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/A_Tribe_Called_Quest',
      memorialIds: <String>['mem-phifedawg-queens'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: mobbDeep,
      name: 'Mobb Deep',
      primaryGenres: <String>['East Coast Hip-Hop', 'Hardcore Hip-Hop'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.7555,
      originLng: -73.9436,
      activeStartYear: 1991,
      bioSummary:
          'Queensbridge duo Prodigy and Havoc crafted stark, atmospheric boom-bap classics like "Shook Ones, Pt. II" anchored by icy piano loops.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Mobb_Deep',
      memorialIds: <String>['mem-prodigy-queens'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: dmx,
      name: 'DMX',
      primaryGenres: <String>['East Coast Hip-Hop', 'Hardcore Hip-Hop'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.9312,
      originLng: -73.8987,
      activeStartYear: 1991,
      deathYear: 2021,
      bioSummary:
          'Yonkers legend Earl "DMX" Simmons debuted five consecutive albums at No. 1 with raw prayerful honesty and electrifying Ruff Ryders energy.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/DMX',
      memorialIds: <String>['mem-dmx-yonkers'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: popSmoke,
      name: 'Pop Smoke',
      primaryGenres: <String>['Brooklyn Drill', 'East Coast Hip-Hop'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.6350,
      originLng: -73.9000,
      activeStartYear: 2018,
      deathYear: 2020,
      bioSummary:
          'Canarsie’s booming baritone voice Bashar Jackson (Pop Smoke) fused UK drill sliding bass with New York swagger, sparking a global drill explosion.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Pop_Smoke',
      memorialIds: <String>['mem-popsmoke-la'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: bigPun,
      name: 'Big Pun',
      primaryGenres: <String>['East Coast Hip-Hop', 'Boom-Bap'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.8213,
      originLng: -73.8965,
      activeStartYear: 1995,
      deathYear: 2000,
      bioSummary:
          'Soundview, Bronx icon Christopher "Big Pun" Rios became the first solo Latino rapper to achieve Platinum certification through jaw-dropping breath control and wordplay.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Big_Pun',
      memorialIds: <String>['mem-bigpun-bronx'],
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: mfDoom,
      name: 'MF DOOM',
      primaryGenres: <String>['Abstract Hip-Hop', 'Underground Hip-Hop'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.5884,
      originLng: -73.6626,
      activeStartYear: 1988,
      deathYear: 2020,
      bioSummary:
          'Masked Long Island-raised genius Daniel Dumile wove intricate comic-book internal rhymes and crate-dug funk loops honored on KMD–MF DOOM Way.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/MF_Doom',
      memorialIds: <String>['mem-mfdoom-longbeach'],
      isHipHopLegend: true,
    ),
  ];

  // ─────────────── Canonical Directed & Symmetric Edges ───────────────
  // Directed invariant: src = newer/child/derivative -> dst = older/mentor/source.
  static const List<_RawEdge> _seedEdges = <_RawEdge>[
    // ── 1920s–1960s Cross-Genre Spine (Ma Rainey -> Blues/Jazz/Gospel/Soul/Rock)
    _RawEdge(
      bessieSmith,
      maRainey,
      RootsEdgeType.studentOf,
      confidence: 0.98,
      quote:
          'Bessie Smith toured and studied vocal staging under Ma Rainey in the Rabbit’s Foot Minstrels.',
      url: 'https://en.wikipedia.org/wiki/Bessie_Smith',
      verified: true,
    ),
    _RawEdge(
      louisArmstrong,
      kingOliver,
      RootsEdgeType.studentOf,
      confidence: 0.99,
      quote:
          'King Oliver personally mentored Louis Armstrong on cornet in New Orleans and brought him to Chicago.',
      url: 'https://en.wikipedia.org/wiki/Louis_Armstrong',
      verified: true,
    ),
    _RawEdge(
      tBoneWalker,
      blindLemonJefferson,
      RootsEdgeType.studentOf,
      confidence: 0.97,
      quote:
          'A young T-Bone Walker guided Blind Lemon Jefferson around Dallas streets and absorbed his guitar phrasing.',
      url: 'https://en.wikipedia.org/wiki/T-Bone_Walker',
      verified: true,
    ),
    _RawEdge(
      muddyWaters,
      robertJohnson,
      RootsEdgeType.influencedBy,
      confidence: 0.96,
      quote:
          'Muddy Waters absorbed Delta slide guitar and vocal intensity shaped by Robert Johnson.',
      url: 'https://en.wikipedia.org/wiki/Muddy_Waters',
      verified: true,
    ),
    _RawEdge(
      mahaliaJackson,
      bessieSmith,
      RootsEdgeType.influencedBy,
      confidence: 0.95,
      quote:
          'Mahalia Jackson credited Bessie Smith’s expressive blues phrasing as foundational to her gospel delivery.',
      url: 'https://en.wikipedia.org/wiki/Mahalia_Jackson',
      verified: true,
    ),
    _RawEdge(
      sisterRosettaTharpe,
      maRainey,
      RootsEdgeType.influencedBy,
      confidence: 0.90,
      quote:
          'Sister Rosetta Tharpe bridged classic Southern blues swagger forged by Ma Rainey with electric church guitar.',
      url: 'https://en.wikipedia.org/wiki/Sister_Rosetta_Tharpe',
      verified: true,
    ),
    _RawEdge(
      fatsDomino,
      louisArmstrong,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'New Orleans rhythmic swing established by Louis Armstrong underpinned Fats Domino’s boogie-woogie R&B.',
      url: 'https://en.wikipedia.org/wiki/Fats_Domino',
    ),
    _RawEdge(
      bbKing,
      tBoneWalker,
      RootsEdgeType.influencedBy,
      confidence: 0.98,
      quote:
          'B.B. King named T-Bone Walker’s "Call It Stormy Monday" as the catalyst that inspired him to play electric guitar.',
      url: 'https://en.wikipedia.org/wiki/B.B._King',
      verified: true,
    ),
    _RawEdge(
      chuckBerry,
      tBoneWalker,
      RootsEdgeType.influencedBy,
      confidence: 0.95,
      quote:
          'Chuck Berry adapted T-Bone Walker’s single-string electric blues leads and stage flair into rock and roll.',
      url: 'https://en.wikipedia.org/wiki/Chuck_Berry',
      verified: true,
    ),
    _RawEdge(
      chuckBerry,
      sisterRosettaTharpe,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'Tharpe’s driving electric gospel riffs directly prefigured Chuck Berry’s signature rock guitar style.',
      url: 'https://en.wikipedia.org/wiki/Sister_Rosetta_Tharpe',
      verified: true,
    ),
    _RawEdge(
      rayCharles,
      bessieSmith,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Ray Charles merged blues vocal authority pioneered by Bessie Smith with church harmonies to invent soul.',
      url: 'https://en.wikipedia.org/wiki/Ray_Charles',
    ),
    _RawEdge(
      samCooke,
      mahaliaJackson,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Sam Cooke brought the ecstatic gospel phrasing perfected by Mahalia Jackson into secular soul recordings.',
      url: 'https://en.wikipedia.org/wiki/Sam_Cooke',
    ),
    _RawEdge(
      jamesBrown,
      louisArmstrong,
      RootsEdgeType.influencedBy,
      confidence: 0.86,
      quote:
          'James Brown’s horn-section syncopation traces straight back to early jazz bandleaders like Louis Armstrong.',
      url: 'https://en.wikipedia.org/wiki/James_Brown',
    ),
    _RawEdge(
      jamesBrown,
      chickWebb,
      RootsEdgeType.influencedBy,
      confidence: 0.87,
      quote:
          'Chick Webb’s explosive swing breakbeats prefigured James Brown’s percussive "On the One" funk architecture.',
      url: 'https://en.wikipedia.org/wiki/Chick_Webb',
    ),
    _RawEdge(
      arethaFranklin,
      mahaliaJackson,
      RootsEdgeType.studentOf,
      confidence: 0.98,
      quote:
          'Mahalia Jackson visited the Franklin family home and mentored young Aretha’s gospel vocal command.',
      url: 'https://en.wikipedia.org/wiki/Aretha_Franklin',
      verified: true,
    ),
    _RawEdge(
      arethaFranklin,
      bessieSmith,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Aretha Franklin carried Bessie Smith’s blues authority directly into modern soul anthems.',
      url: 'https://en.wikipedia.org/wiki/Aretha_Franklin',
    ),
    _RawEdge(
      otisRedding,
      samCooke,
      RootsEdgeType.influencedBy,
      confidence: 0.97,
      quote:
          'Otis Redding modeled his soul phrasing and emotional delivery directly after Sam Cooke.',
      url: 'https://en.wikipedia.org/wiki/Otis_Redding',
      verified: true,
    ),
    _RawEdge(
      marvinGaye,
      samCooke,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'Marvin Gaye acknowledged Sam Cooke as a defining guide for his vocal grace and album-scale conscience.',
      url: 'https://en.wikipedia.org/wiki/Marvin_Gaye',
    ),
    _RawEdge(
      stevieWonder,
      rayCharles,
      RootsEdgeType.influencedBy,
      confidence: 0.97,
      quote:
          'Ray Charles’s gospel-jazz keyboard mastery served as Stevie Wonder’s foundational blueprint.',
      url: 'https://en.wikipedia.org/wiki/Stevie_Wonder',
      verified: true,
    ),
    _RawEdge(
      jimiHendrix,
      muddyWaters,
      RootsEdgeType.influencedBy,
      confidence: 0.97,
      quote:
          'Jimi Hendrix cited Muddy Waters’s electrified Chicago blues as a formative revelation.',
      url: 'https://en.wikipedia.org/wiki/Jimi_Hendrix',
      verified: true,
    ),
    _RawEdge(
      jimiHendrix,
      chuckBerry,
      RootsEdgeType.influencedBy,
      confidence: 0.95,
      quote:
          'Hendrix expanded Chuck Berry’s fiery guitar vocabulary into psychedelic rock frontiers.',
      url: 'https://en.wikipedia.org/wiki/Jimi_Hendrix',
      verified: true,
    ),
    _RawEdge(
      jimiHendrix,
      tBoneWalker,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'Hendrix adopted T-Bone Walker’s behind-the-head guitar showmanship and electric blues bends.',
      url: 'https://en.wikipedia.org/wiki/T-Bone_Walker',
      verified: true,
    ),
    _RawEdge(
      isaacHayes,
      otisRedding,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'At Stax Records, Isaac Hayes built symphonic Memphis soul atop Otis Redding’s emotional foundation.',
      url: 'https://en.wikipedia.org/wiki/Isaac_Hayes',
    ),
    _RawEdge(
      alGreen,
      samCooke,
      RootsEdgeType.influencedBy,
      confidence: 0.96,
      quote:
          'Al Green’s velvety Memphis falsetto carried forward the lineage of Sam Cooke.',
      url: 'https://en.wikipedia.org/wiki/Al_Green',
      verified: true,
    ),
    _RawEdge(
      parliamentFunkadelic,
      jamesBrown,
      RootsEdgeType.influencedBy,
      confidence: 0.98,
      quote:
          'George Clinton absorbed James Brown’s rhythmic pocket and former J.B.’s horn stars to ignite P-Funk.',
      url: 'https://en.wikipedia.org/wiki/Parliament-Funkadelic',
      verified: true,
    ),
    _RawEdge(
      parliamentFunkadelic,
      jimiHendrix,
      RootsEdgeType.influencedBy,
      confidence: 0.96,
      quote:
          'Funkadelic harnessed Jimi Hendrix’s psychedelic guitar fuzz into Afrofuturist funk epics.',
      url: 'https://en.wikipedia.org/wiki/Parliament-Funkadelic',
      verified: true,
    ),
    _RawEdge(
      gapBand,
      parliamentFunkadelic,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'Tulsa’s Wilson brothers brought P-Funk synthesizer bounce into chart-topping R&B classics.',
      url: 'https://en.wikipedia.org/wiki/The_Gap_Band',
    ),
    _RawEdge(
      koolHerc,
      jamesBrown,
      RootsEdgeType.sampled,
      confidence: 0.99,
      workTitle: 'Give It Up or Turnit a Loose',
      quote:
          'DJ Kool Herc looped James Brown funk drum breaks on dual turntables in the Bronx to spark hip-hop.',
      url: 'https://en.wikipedia.org/wiki/DJ_Kool_Herc',
      verified: true,
      sampleOffsetSec: 12,
    ),
    _RawEdge(
      grandmasterFlash,
      koolHerc,
      RootsEdgeType.studentOf,
      confidence: 0.98,
      quote:
          'Grandmaster Flash studied Kool Herc’s Bronx breakbeat blocks and engineered precise Quick Mix Theory.',
      url: 'https://en.wikipedia.org/wiki/Grandmaster_Flash',
      verified: true,
    ),

    // ── East Coast Pillars
    _RawEdge(
      runDmc,
      grandmasterFlash,
      RootsEdgeType.influencedBy,
      confidence: 0.96,
      quote:
          'Run-D.M.C. expanded Grandmaster Flash’s Bronx turntable sound into stadium rap-rock.',
      url: 'https://en.wikipedia.org/wiki/Run-DMC',
      verified: true,
    ),
    _RawEdge(
      rakim,
      grandmasterFlash,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'Rakim fused golden-age DJ breaks with jazz-inspired internal rhyme structures.',
      url: 'https://en.wikipedia.org/wiki/Rakim',
    ),
    _RawEdge(
      tribeCalledQuest,
      louisArmstrong,
      RootsEdgeType.influencedBy,
      confidence: 0.90,
      quote:
          'A Tribe Called Quest built hip-hop’s jazz-rap canon atop rhythmic swing rooted in Louis Armstrong’s era.',
      url: 'https://en.wikipedia.org/wiki/A_Tribe_Called_Quest',
    ),
    _RawEdge(
      wuTangClan,
      isaacHayes,
      RootsEdgeType.sampled,
      confidence: 0.95,
      workTitle: 'Walk On By / C.R.E.A.M. lineage',
      quote:
          'RZA’s gritty Staten Island soundscapes draw deeply from Memphis soul orchestration like Isaac Hayes.',
      url: 'https://en.wikipedia.org/wiki/Wu-Tang_Clan',
    ),
    _RawEdge(
      nas,
      rakim,
      RootsEdgeType.influencedBy,
      confidence: 0.98,
      quote:
          'Nas built Illmatic’s cinematic multi-syllabic lyricism directly upon Rakim’s blueprint.',
      url: 'https://en.wikipedia.org/wiki/Nas',
      verified: true,
    ),
    _RawEdge(
      notoriousBig,
      jamesBrown,
      RootsEdgeType.sampled,
      confidence: 0.92,
      workTitle: 'Juicy / Unbelievable grooves',
      quote:
          'Biggie’s rhythmic poise glides atop classic soul and funk breakbeat architecture rooted in James Brown.',
      url: 'https://en.wikipedia.org/wiki/The_Notorious_B.I.G.',
    ),
    _RawEdge(
      notoriousBig,
      rakim,
      RootsEdgeType.influencedBy,
      confidence: 0.95,
      quote:
          'The Notorious B.I.G. credited Rakim’s effortless pocket and narrative clarity among his top influences.',
      url: 'https://en.wikipedia.org/wiki/The_Notorious_B.I.G.',
    ),
    _RawEdge(
      jayZ,
      notoriousBig,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: "Brooklyn's Finest",
      quote:
          'Brooklyn peers Jay-Z and The Notorious B.I.G. sharpened each other’s craft on "Brooklyn’s Finest."',
      url: 'https://en.wikipedia.org/wiki/Jay-Z',
      verified: true,
    ),
    _RawEdge(
      jayZ,
      otisRedding,
      RootsEdgeType.sampled,
      confidence: 0.98,
      workTitle: 'Otis',
      quote:
          'Jay-Z and Kanye West flipped Otis Redding’s "Try a Little Tenderness" into the Grammy-winning anthem "Otis."',
      url: 'https://en.wikipedia.org/wiki/Otis_(song)',
      verified: true,
      sampleOffsetSec: 8,
    ),
    _RawEdge(
      bigL,
      rakim,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'Big L extended golden-age New York multisyllabic lyricism into razor-sharp punchline mastery.',
      url: 'https://en.wikipedia.org/wiki/Big_L',
    ),
    _RawEdge(
      mobbDeep,
      nas,
      RootsEdgeType.collaboratedWith,
      confidence: 0.96,
      workTitle: 'Eye for a Eye',
      quote:
          'Queensbridge peers Mobb Deep and Nas forged 1990s New York’s stark poetic centerpiece together.',
      url: 'https://en.wikipedia.org/wiki/Mobb_Deep',
    ),
    _RawEdge(
      dmx,
      rakim,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'DMX paired Rakim-era NY cadence with gospel-fueled confession and Yonkers street fire.',
      url: 'https://en.wikipedia.org/wiki/DMX',
    ),
    _RawEdge(
      bigPun,
      notoriousBig,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'Big Pun elevated East Coast rapid-fire storytelling inspired by Biggie’s melodic breath control.',
      url: 'https://en.wikipedia.org/wiki/Big_Pun',
    ),
    _RawEdge(
      mfDoom,
      tribeCalledQuest,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'MF DOOM carried Q-Tip’s crate-digging ethos and playful jazz-loop freedom into underground legend.',
      url: 'https://en.wikipedia.org/wiki/MF_Doom',
    ),
    _RawEdge(
      popSmoke,
      chiefKeef,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'Pop Smoke fused Chicago drill lineage pioneered by Chief Keef with booming Brooklyn bravado.',
      url: 'https://en.wikipedia.org/wiki/Pop_Smoke',
    ),

    // ── West Coast & Bay Area Pillars
    _RawEdge(
      drDre,
      parliamentFunkadelic,
      RootsEdgeType.sampled,
      confidence: 0.99,
      workTitle: 'Let Me Ride / Mothership Connection',
      quote:
          'Dr. Dre built West Coast G-funk directly atop P-Funk synthesizer basslines and George Clinton harmonies.',
      url: 'https://en.wikipedia.org/wiki/Dr._Dre',
      verified: true,
      sampleOffsetSec: 5,
    ),
    _RawEdge(
      eazyE,
      drDre,
      RootsEdgeType.collaboratedWith,
      confidence: 0.98,
      workTitle: 'Straight Outta Compton',
      quote:
          'N.W.A co-founders Eazy-E and Dr. Dre launched Compton’s global hip-hop revolution together.',
      url: 'https://en.wikipedia.org/wiki/Eazy-E',
      verified: true,
    ),
    _RawEdge(
      iceCube,
      drDre,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: 'Straight Outta Compton',
      quote:
          'Ice Cube’s incendiary lyricism propelled N.W.A’s historic debut alongside Dr. Dre.',
      url: 'https://en.wikipedia.org/wiki/Ice_Cube',
    ),
    _RawEdge(
      snoopDogg,
      drDre,
      RootsEdgeType.studentOf,
      confidence: 0.98,
      quote:
          'Dr. Dre discovered Snoop Dogg and introduced his silky Long Beach flow on "The Chronic."',
      url: 'https://en.wikipedia.org/wiki/Snoop_Dogg',
      verified: true,
    ),
    _RawEdge(
      snoopDogg,
      gapBand,
      RootsEdgeType.sampled,
      confidence: 0.95,
      workTitle: 'Oops Upside Your Head / You Dropped a Bomb',
      quote:
          'Snoop Dogg frequently drew from Tulsa’s Gap Band funk grooves and collaborated with Charlie Wilson.',
      url: 'https://en.wikipedia.org/wiki/Snoop_Dogg',
      verified: true,
    ),
    _RawEdge(
      nateDogg,
      snoopDogg,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: "Ain't No Fun / 213",
      quote:
          'Long Beach trio mates Nate Dogg and Snoop Dogg defined melodic West Coast G-funk hooks.',
      url: 'https://en.wikipedia.org/wiki/Nate_Dogg',
    ),
    _RawEdge(
      shockG,
      parliamentFunkadelic,
      RootsEdgeType.sampled,
      confidence: 0.97,
      workTitle: 'The Humpty Dance',
      quote:
          'Digital Underground flipped Parliament’s "Let’s Play House" to anchor Bay Area funk-rap.',
      url: 'https://en.wikipedia.org/wiki/Digital_Underground',
      verified: true,
      sampleOffsetSec: 15,
    ),
    _RawEdge(
      tupacShakur,
      shockG,
      RootsEdgeType.studentOf,
      confidence: 0.98,
      quote:
          'Shock G brought a young Tupac Shakur into Digital Underground, launching his recorded career.',
      url: 'https://en.wikipedia.org/wiki/Tupac_Shakur',
      verified: true,
    ),
    _RawEdge(
      tupacShakur,
      marvinGaye,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Tupac echoed Marvin Gaye’s unflinching empathy and social awareness throughout his poetic catalog.',
      url: 'https://en.wikipedia.org/wiki/Tupac_Shakur',
    ),
    _RawEdge(
      tooShort,
      jamesBrown,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Too \$hort built East Oakland basslines on raw funk cadence derived from James Brown.',
      url: 'https://en.wikipedia.org/wiki/Too_Short',
    ),
    _RawEdge(
      e40,
      tooShort,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'E-40 followed Too \$hort’s Bay Area independent cassette model while inventing new rhythmic slang.',
      url: 'https://en.wikipedia.org/wiki/E-40',
    ),
    _RawEdge(
      macDre,
      e40,
      RootsEdgeType.collaboratedWith,
      confidence: 0.92,
      quote:
          'Vallejo icons Mac Dre and E-40 propelled the Bay Area’s hyphy movement together.',
      url: 'https://en.wikipedia.org/wiki/Mac_Dre',
    ),
    _RawEdge(
      theJacka,
      macDre,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'The Jacka honored Mac Dre’s fiercely independent Bay Area blueprint across Mob Figaz releases.',
      url: 'https://en.wikipedia.org/wiki/The_Jacka',
    ),
    _RawEdge(
      nipseyHussle,
      tupacShakur,
      RootsEdgeType.influencedBy,
      confidence: 0.97,
      quote:
          'Nipsey Hussle repeatedly cited Tupac Shakur’s activism and entrepreneurial spirit as his north star.',
      url: 'https://en.wikipedia.org/wiki/Nipsey_Hussle',
      verified: true,
    ),
    _RawEdge(
      nipseyHussle,
      snoopDogg,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Nipsey Hussle honored Long Beach and LA icons like Snoop Dogg while pushing ownership forward.',
      url: 'https://en.wikipedia.org/wiki/Nipsey_Hussle',
    ),
    _RawEdge(
      kendrickLamar,
      tupacShakur,
      RootsEdgeType.influencedBy,
      confidence: 0.99,
      quote:
          'Kendrick Lamar framed "To Pimp a Butterfly" around a conversation with Tupac Shakur, citing him as his defining inspiration.',
      url: 'https://en.wikipedia.org/wiki/Kendrick_Lamar',
      verified: true,
    ),
    _RawEdge(
      kendrickLamar,
      drDre,
      RootsEdgeType.studentOf,
      confidence: 0.98,
      quote:
          'Dr. Dre mentored Kendrick Lamar at Aftermath Entertainment through his breakthrough Compton masterpieces.',
      url: 'https://en.wikipedia.org/wiki/Kendrick_Lamar',
      verified: true,
    ),
    _RawEdge(
      kendrickLamar,
      outkast,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'Kendrick Lamar absorbed OutKast’s conceptual ambition and elastic vocal personas.',
      url: 'https://en.wikipedia.org/wiki/Kendrick_Lamar',
    ),
    _RawEdge(
      dizzyWright,
      boneThugs,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Dizzy Wright credited Bone Thugs-n-Harmony’s rapid melodic cadence as foundational to his Las Vegas style.',
      url: 'https://en.wikipedia.org/wiki/Dizzy_Wright',
    ),

    // ── Southern Hip-Hop, Atlanta, Memphis, Houston, NOLA & Texas
    _RawEdge(
      outkast,
      parliamentFunkadelic,
      RootsEdgeType.sampled,
      confidence: 0.97,
      workTitle: 'West Savannah',
      quote:
          'OutKast interpolated P-Funk synthesizer basslines and George Clinton’s cosmic funk arrangements.',
      url: 'https://en.wikipedia.org/wiki/OutKast',
      verified: true,
      sampleOffsetSec: 22,
    ),
    _RawEdge(
      outkast,
      jimiHendrix,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'André 3000’s genre-blurring sonic imagination draws deeply from Jimi Hendrix’s electric freedom.',
      url: 'https://en.wikipedia.org/wiki/OutKast',
    ),
    _RawEdge(
      outkast,
      jamesBrown,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'Georgia funk rhythms laid down by James Brown anchor OutKast’s brass-driven Atlanta bounce.',
      url: 'https://en.wikipedia.org/wiki/OutKast',
    ),
    _RawEdge(
      killerMike,
      outkast,
      RootsEdgeType.studentOf,
      confidence: 0.98,
      quote:
          'OutKast introduced Killer Mike to the world on "Snappin’ & Trappin’" and "The Whole World."',
      url: 'https://en.wikipedia.org/wiki/Killer_Mike',
      verified: true,
    ),
    _RawEdge(
      gucciMane,
      outkast,
      RootsEdgeType.influencedBy,
      confidence: 0.90,
      quote:
          'Gucci Mane carried forward Atlanta’s fiercely regional storytelling trail blazed by OutKast.',
      url: 'https://en.wikipedia.org/wiki/Gucci_Mane',
    ),
    _RawEdge(
      youngJeezy,
      outkast,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Jeezy stood on Atlanta’s Southern rap foundation elevated by OutKast and Goodie Mob.',
      url: 'https://en.wikipedia.org/wiki/Jeezy',
    ),
    _RawEdge(
      future,
      outkast,
      RootsEdgeType.studentOf,
      confidence: 0.96,
      quote:
          'Future cut his teeth inside Atlanta’s Dungeon Family circle alongside OutKast and Rico Wade.',
      url: 'https://en.wikipedia.org/wiki/Future_(rapper)',
      verified: true,
    ),
    _RawEdge(
      future,
      gucciMane,
      RootsEdgeType.collaboratedWith,
      confidence: 0.95,
      workTitle: 'Free Bricks',
      quote:
          'East Atlanta allies Future and Gucci Mane reshaped modern trap through the "Free Bricks" series.',
      url: 'https://en.wikipedia.org/wiki/Future_(rapper)',
    ),
    _RawEdge(
      youngThug,
      gucciMane,
      RootsEdgeType.studentOf,
      confidence: 0.97,
      quote:
          'Gucci Mane signed and mentored Young Thug on 1017 Records before his solo breakthrough.',
      url: 'https://en.wikipedia.org/wiki/Young_Thug',
      verified: true,
    ),
    _RawEdge(
      youngThug,
      lilWayne,
      RootsEdgeType.influencedBy,
      confidence: 0.98,
      quote:
          'Young Thug openly modeled his elastic vocal leaps and fearlessness after Lil Wayne.',
      url: 'https://en.wikipedia.org/wiki/Young_Thug',
      verified: true,
    ),
    _RawEdge(
      takeoff,
      gucciMane,
      RootsEdgeType.influencedBy,
      confidence: 0.95,
      quote:
          'Migos and Takeoff credited East Atlanta’s Gucci Mane and Three 6 Mafia as direct rhythmic blueprints.',
      url: 'https://en.wikipedia.org/wiki/Takeoff_(rapper)',
    ),
    _RawEdge(
      takeoff,
      three6Mafia,
      RootsEdgeType.influencedBy,
      confidence: 0.96,
      quote:
          'Takeoff’s razor-sharp triplet cadence traces directly back to Memphis pioneers Three 6 Mafia.',
      url: 'https://en.wikipedia.org/wiki/Three_6_Mafia',
      verified: true,
    ),
    _RawEdge(
      three6Mafia,
      isaacHayes,
      RootsEdgeType.sampled,
      confidence: 0.96,
      workTitle: 'Stay Fly / Memphis Soul Lineage',
      quote:
          'Three 6 Mafia built ominous Memphis soundscapes over Stax soul textures shaped by Isaac Hayes.',
      url: 'https://en.wikipedia.org/wiki/Three_6_Mafia',
      verified: true,
    ),
    _RawEdge(
      eightBallMjg,
      alGreen,
      RootsEdgeType.influencedBy,
      confidence: 0.90,
      quote:
          '8Ball & MJG infused Memphis’s soulful warmth forged by Al Green and Stax into Southern rap.',
      url: 'https://en.wikipedia.org/wiki/8Ball_%26_MJG',
    ),
    _RawEdge(
      yoGotti,
      three6Mafia,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'Yo Gotti built CMG atop the independent North Memphis hustle pioneered by Three 6 Mafia.',
      url: 'https://en.wikipedia.org/wiki/Yo_Gotti',
    ),
    _RawEdge(
      youngDolph,
      three6Mafia,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'Young Dolph carried Memphis cassette-era grit and independent ownership established by Three 6 Mafia.',
      url: 'https://en.wikipedia.org/wiki/Young_Dolph',
    ),
    _RawEdge(
      glorilla,
      three6Mafia,
      RootsEdgeType.influencedBy,
      confidence: 0.97,
      quote:
          'GloRilla channels Gangsta Boo and Three 6 Mafia’s fearless Memphis bounce for a new era.',
      url: 'https://en.wikipedia.org/wiki/GloRilla',
      verified: true,
    ),
    _RawEdge(
      scarface,
      bbKing,
      RootsEdgeType.influencedBy,
      confidence: 0.90,
      quote:
          'Scarface’s blues-soaked fatalism and guitar-backed storytelling honor Southern blues giants like B.B. King.',
      url: 'https://en.wikipedia.org/wiki/Scarface_(rapper)',
    ),
    _RawEdge(
      ugk,
      alGreen,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Pimp C layered UGK productions with rich Southern soul chords indebted to Al Green and Willie Hutch.',
      url: 'https://en.wikipedia.org/wiki/UGK',
    ),
    _RawEdge(
      ugk,
      outkast,
      RootsEdgeType.collaboratedWith,
      confidence: 0.99,
      workTitle: "Int'l Players Anthem",
      quote:
          'UGK and OutKast united on "Int’l Players Anthem," crowning Southern hip-hop’s golden alliance.',
      url: 'https://en.wikipedia.org/wiki/Int%27l_Players_Anthem_(I_Choose_You)',
      verified: true,
    ),
    _RawEdge(
      djScrew,
      ugk,
      RootsEdgeType.collaboratedWith,
      confidence: 0.95,
      workTitle: 'June 27 / Gulf Coast Screw Tapes',
      quote:
          'DJ Screw and UGK defined Texas Gulf Coast sound through slowed-down soul anthems.',
      url: 'https://en.wikipedia.org/wiki/DJ_Screw',
    ),
    _RawEdge(
      meganTheeStallion,
      ugk,
      RootsEdgeType.influencedBy,
      confidence: 0.98,
      quote:
          'Megan Thee Stallion credits Pimp C and UGK for her unapologetic Houston cadence and persona.',
      url: 'https://en.wikipedia.org/wiki/Megan_Thee_Stallion',
      verified: true,
    ),
    _RawEdge(
      meganTheeStallion,
      erykahBadu,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Texas queens span from Erykah Badu’s neo-soul sovereignty to Megan Thee Stallion’s modern rap command.',
      url: 'https://en.wikipedia.org/wiki/Megan_Thee_Stallion',
    ),
    _RawEdge(
      travisScott,
      djScrew,
      RootsEdgeType.influencedBy,
      confidence: 0.96,
      quote:
          'Travis Scott named "Astroworld" after Houston landmarks and built woozy tempo shifts on DJ Screw’s legacy.',
      url: 'https://en.wikipedia.org/wiki/Travis_Scott',
      verified: true,
    ),
    _RawEdge(
      travisScott,
      jimiHendrix,
      RootsEdgeType.influencedBy,
      confidence: 0.90,
      quote:
          'Travis Scott channels psychedelic guitar distortion and explosive stagecraft rooted in Jimi Hendrix.',
      url: 'https://en.wikipedia.org/wiki/Travis_Scott',
    ),
    _RawEdge(
      erykahBadu,
      arethaFranklin,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'Erykah Badu carries forward Aretha Franklin’s fearless vocal command and jazz-soul artistry.',
      url: 'https://en.wikipedia.org/wiki/Erykah_Badu',
      verified: true,
    ),
    _RawEdge(
      erykahBadu,
      jDilla,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: "Didn't Cha Know",
      quote:
          'Soulquarians collaborators Erykah Badu and J Dilla redefined neo-soul groove on "Mama’s Gun."',
      url: 'https://en.wikipedia.org/wiki/Erykah_Badu',
      verified: true,
    ),
    _RawEdge(
      theDoc,
      drDre,
      RootsEdgeType.collaboratedWith,
      confidence: 0.96,
      workTitle: 'No One Can Do It Better',
      quote:
          'Dallas-born The D.O.C. teamed with Dr. Dre to sculpt landmark West Coast lyricism.',
      url: 'https://en.wikipedia.org/wiki/The_D.O.C.',
    ),
    _RawEdge(
      mo3,
      rayCharles,
      RootsEdgeType.influencedBy,
      confidence: 0.86,
      quote:
          'MO3 brought church-honed vocal soul traditions rooted in Texas blues and Ray Charles into street rap.',
      url: 'https://en.wikipedia.org/wiki/MO3_(rapper)',
    ),
    _RawEdge(
      lilLoaded,
      mo3,
      RootsEdgeType.influencedBy,
      confidence: 0.85,
      quote:
          'Dallas’s next wave including Lil Loaded followed MO3’s raw hometown spotlight.',
      url: 'https://en.wikipedia.org/wiki/Lil_Loaded',
    ),
    _RawEdge(
      magnaCarda,
      erykahBadu,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Austin’s Magna Carda cites Texas neo-soul icon Erykah Badu and The Roots among key influences.',
      url: 'https://en.wikipedia.org/wiki/Erykah_Badu',
    ),
    _RawEdge(
      nelly,
      twoLiveCrew,
      RootsEdgeType.influencedBy,
      confidence: 0.84,
      quote:
          'Nelly fused hooky Southern party cadence with upbeat Midwest storytelling.',
      url: 'https://en.wikipedia.org/wiki/Nelly',
    ),

    // ── New Orleans & Florida
    _RawEdge(
      magnoliaShorty,
      fatsDomino,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'New Orleans bounce inherited the rolling rhythmic bounce pioneered by Fats Domino.',
      url: 'https://en.wikipedia.org/wiki/Magnolia_Shorty',
    ),
    _RawEdge(
      masterP,
      tooShort,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Master P honed his direct-to-trunk indie label blueprint while working in the Bay Area alongside Too \$hort’s peers.',
      url: 'https://en.wikipedia.org/wiki/Master_P',
    ),
    _RawEdge(
      juvenile,
      magnoliaShorty,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Magnolia Shorty helped establish the Magnolia bounce rhythm Juvenile carried worldwide.',
      url: 'https://en.wikipedia.org/wiki/Juvenile_(rapper)',
    ),
    _RawEdge(
      souljaSlim,
      juvenile,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: 'Slow Motion',
      quote:
          'New Orleans icons Soulja Slim and Juvenile topped the Billboard Hot 100 together on "Slow Motion."',
      url: 'https://en.wikipedia.org/wiki/Slow_Motion_(Juvenile_song)',
      verified: true,
    ),
    _RawEdge(
      lilWayne,
      juvenile,
      RootsEdgeType.collaboratedWith,
      confidence: 0.96,
      workTitle: 'Back That Azz Up',
      quote:
          'Hot Boys bandmates Lil Wayne and Juvenile launched Cash Money’s nationwide dominance.',
      url: 'https://en.wikipedia.org/wiki/Lil_Wayne',
    ),
    _RawEdge(
      twoLiveCrew,
      jamesBrown,
      RootsEdgeType.sampled,
      confidence: 0.92,
      workTitle: 'Miami Bass breaks',
      quote:
          'Miami bass transformed crisp funk percussion and call-and-response hooks into trunk-rattling 808 anthems.',
      url: 'https://en.wikipedia.org/wiki/2_Live_Crew',
    ),
    _RawEdge(
      rickRoss,
      notoriousBig,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'Rick Ross built Maybach Music’s lavish orchestral storytelling atop Biggie’s luxurious poise.',
      url: 'https://en.wikipedia.org/wiki/Rick_Ross',
    ),
    _RawEdge(
      denzelCurry,
      three6Mafia,
      RootsEdgeType.influencedBy,
      confidence: 0.95,
      quote:
          'Denzel Curry merged classic Memphis horrorcore cadence with aggressive South Florida energy.',
      url: 'https://en.wikipedia.org/wiki/Denzel_Curry',
    ),
    _RawEdge(
      xxxtentacion,
      denzelCurry,
      RootsEdgeType.collaboratedWith,
      confidence: 0.93,
      workTitle: 'SpaceGhostPussy / Ultimate remix',
      quote:
          'South Florida peers XXXTentacion and Denzel Curry sparked the volatile SoundCloud era.',
      url: 'https://en.wikipedia.org/wiki/XXXTentacion',
    ),
    _RawEdge(
      ninetyFiveSouth,
      twoLiveCrew,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Jacksonville’s 95 South spread Florida’s 808 bass blueprint pioneered by 2 Live Crew.',
      url: 'https://en.wikipedia.org/wiki/95_South',
    ),
    _RawEdge(
      foolio,
      chiefKeef,
      RootsEdgeType.influencedBy,
      confidence: 0.90,
      quote:
          'Jacksonville drill adapted raw street storytelling shaped by Chicago’s Chief Keef.',
      url: 'https://en.wikipedia.org/wiki/Foolio',
    ),
    _RawEdge(
      djMagicMike,
      twoLiveCrew,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'DJ Magic Mike expanded Florida’s booming bass movement out of Orlando.',
      url: 'https://en.wikipedia.org/wiki/DJ_Magic_Mike',
    ),
    _RawEdge(
      sixtyNineBoyz,
      djMagicMike,
      RootsEdgeType.influencedBy,
      confidence: 0.90,
      quote:
          'Orlando’s 69 Boyz rode the regional car-bass boom ignited by DJ Magic Mike.',
      url: 'https://en.wikipedia.org/wiki/69_Boyz',
    ),
    _RawEdge(
      rodWave,
      alGreen,
      RootsEdgeType.influencedBy,
      confidence: 0.87,
      quote:
          'Rod Wave pours gospel-soul aching melodies rooted in Al Green and Otis Redding over Florida trap drums.',
      url: 'https://en.wikipedia.org/wiki/Rod_Wave',
    ),

    // ── Chicago, Detroit, Midwest & Regional Cities
    _RawEdge(
      common,
      tribeCalledQuest,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'Common’s warm jazz-rap poeticism owes directly to A Tribe Called Quest’s Chicago/NY kinship.',
      url: 'https://en.wikipedia.org/wiki/Common_(rapper)',
    ),
    _RawEdge(
      jDilla,
      tribeCalledQuest,
      RootsEdgeType.influencedBy,
      confidence: 0.97,
      quote:
          'Q-Tip recognized J Dilla’s genius early, welcoming him into The Ummah to reshape golden-age beats.',
      url: 'https://en.wikipedia.org/wiki/J_Dilla',
      verified: true,
    ),
    _RawEdge(
      jDilla,
      stevieWonder,
      RootsEdgeType.influencedBy,
      confidence: 0.95,
      quote:
          'J Dilla drew lush Detroit keyboard harmony and unquantized groove from Stevie Wonder.',
      url: 'https://en.wikipedia.org/wiki/J_Dilla',
    ),
    _RawEdge(
      kanyeWest,
      rayCharles,
      RootsEdgeType.sampled,
      confidence: 0.99,
      workTitle: 'Gold Digger',
      quote:
          'Kanye West sampled Ray Charles’s "I Got a Woman" for the Grammy-winning No. 1 hit "Gold Digger."',
      url: 'https://en.wikipedia.org/wiki/Gold_Digger_(Kanye_West_song)',
      verified: true,
      sampleOffsetSec: 2,
    ),
    _RawEdge(
      kanyeWest,
      arethaFranklin,
      RootsEdgeType.sampled,
      confidence: 0.96,
      workTitle: 'School Spirit',
      quote:
          'Kanye West’s sped-up soul chops draw directly from Aretha Franklin and Chicago gospel records.',
      url: 'https://en.wikipedia.org/wiki/Kanye_West',
      verified: true,
    ),
    _RawEdge(
      kanyeWest,
      jDilla,
      RootsEdgeType.influencedBy,
      confidence: 0.96,
      quote:
          'Kanye West credited J Dilla’s warm soul percussion as pivotal to his early drum architecture.',
      url: 'https://en.wikipedia.org/wiki/Kanye_West',
      verified: true,
    ),
    _RawEdge(
      chanceTheRapper,
      kanyeWest,
      RootsEdgeType.influencedBy,
      confidence: 0.98,
      quote:
          'Chicago’s Chance the Rapper credits Kanye West’s "The College Dropout" and church choirs as his spark.',
      url: 'https://en.wikipedia.org/wiki/Chance_the_Rapper',
      verified: true,
    ),
    _RawEdge(
      chanceTheRapper,
      samCooke,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Chance’s gospel-infused independence honors Chicago’s sacred soul lineage anchored by Sam Cooke.',
      url: 'https://en.wikipedia.org/wiki/Chance_the_Rapper',
    ),
    _RawEdge(
      chiefKeef,
      gucciMane,
      RootsEdgeType.influencedBy,
      confidence: 0.95,
      quote:
          'Chief Keef bridged East Atlanta trap minimalism from Gucci Mane into South Side Chicago drill.',
      url: 'https://en.wikipedia.org/wiki/Chief_Keef',
    ),
    _RawEdge(
      kingVon,
      chiefKeef,
      RootsEdgeType.influencedBy,
      confidence: 0.96,
      quote:
          'Growing up alongside Parkway Gardens pioneers, King Von extended Chicago drill into vivid storytelling.',
      url: 'https://en.wikipedia.org/wiki/King_Von',
    ),
    _RawEdge(
      juiceWrld,
      chiefKeef,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'Juice WRLD blended Chicago drill roots with emo melodies and Kanye West’s "808s" vulnerability.',
      url: 'https://en.wikipedia.org/wiki/Juice_Wrld',
    ),
    _RawEdge(
      juiceWrld,
      kanyeWest,
      RootsEdgeType.influencedBy,
      confidence: 0.95,
      quote:
          'Juice WRLD hailed Kanye West’s "808s & Heartbreak" as a cornerstone of his melodic vulnerability.',
      url: 'https://en.wikipedia.org/wiki/Juice_Wrld',
      verified: true,
    ),
    _RawEdge(
      eminem,
      drDre,
      RootsEdgeType.studentOf,
      confidence: 0.99,
      quote:
          'Dr. Dre signed Eminem and co-crafted the sonic palette behind "The Slim Shady LP" and "The Marshall Mathers LP."',
      url: 'https://en.wikipedia.org/wiki/Eminem',
      verified: true,
    ),
    _RawEdge(
      proof,
      eminem,
      RootsEdgeType.collaboratedWith,
      confidence: 0.99,
      workTitle: 'D12 / Devil’s Night',
      quote:
          'Lifelong Detroit brothers Proof and Eminem built D12 and Detroit’s 8 Mile battle-rap legacy together.',
      url: 'https://en.wikipedia.org/wiki/Proof_(rapper)',
      verified: true,
    ),
    _RawEdge(
      bigSean,
      kanyeWest,
      RootsEdgeType.studentOf,
      confidence: 0.97,
      quote:
          'Kanye West signed Big Sean to GOOD Music after hearing his freestyle outside a Detroit radio station.',
      url: 'https://en.wikipedia.org/wiki/Big_Sean',
      verified: true,
    ),
    _RawEdge(
      boneThugs,
      eazyE,
      RootsEdgeType.studentOf,
      confidence: 0.98,
      quote:
          'Eazy-E championed Bone Thugs-n-Harmony on Ruthless Records, launching Ohio’s harmonic rap sound globally.',
      url: 'https://en.wikipedia.org/wiki/Bone_Thugs-n-Harmony',
      verified: true,
    ),
    _RawEdge(
      blueprint,
      tribeCalledQuest,
      RootsEdgeType.influencedBy,
      confidence: 0.90,
      quote:
          'Columbus indie veteran Blueprint carries golden-age boom-bap storytelling across Ohio.',
      url: 'https://en.wikipedia.org/wiki/Blueprint_(rapper)',
    ),
    _RawEdge(
      freddieGibbs,
      tupacShakur,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'Freddie Gibbs cites Tupac Shakur and UGK among core voices behind his candid Indiana delivery.',
      url: 'https://en.wikipedia.org/wiki/Freddie_Gibbs',
    ),
    _RawEdge(
      markBattles,
      freddieGibbs,
      RootsEdgeType.influencedBy,
      confidence: 0.86,
      quote:
          'Indianapolis’s independent scene draws momentum from Indiana trailblazer Freddie Gibbs.',
      url: 'https://en.wikipedia.org/wiki/Mark_Battles',
    ),
    _RawEdge(
      tBoz,
      arethaFranklin,
      RootsEdgeType.influencedBy,
      confidence: 0.90,
      quote:
          'Des Moines-born T-Boz brought husky blues-soul poise echoing classic female soul pioneers into TLC.',
      url: 'https://en.wikipedia.org/wiki/T-Boz',
    ),
    _RawEdge(
      youngFyre,
      jDilla,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Des Moines Grammy-winning producer Young Fyre draws groove sensibilities from Midwest beat icons like J Dilla.',
      url: 'https://en.wikipedia.org/wiki/Young_Fyre',
    ),
    _RawEdge(
      techN9ne,
      boneThugs,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Kansas City’s Tech N9ne expanded Midwest rapid-fire chopper cadence into an independent empire.',
      url: 'https://en.wikipedia.org/wiki/Tech_N9ne',
    ),
    _RawEdge(
      xv,
      kanyeWest,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Wichita’s XV fused Midwest cinematic optimism inspired by Kanye West and Kid Cudi.',
      url: 'https://en.wikipedia.org/wiki/XV_(rapper)',
    ),
    _RawEdge(
      jabee,
      chuckBerry,
      RootsEdgeType.influencedBy,
      confidence: 0.84,
      quote:
          'Plains storytelling traditions link Chuck Berry’s American commentary to Oklahoma City conscious rap.',
      url: 'https://en.wikipedia.org/wiki/Jabee',
    ),
    _RawEdge(
      litefoot,
      runDmc,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'Tulsa pioneer Litefoot harnessed golden-age Run-D.M.C. cadence to ignite Indigenous hip-hop.',
      url: 'https://en.wikipedia.org/wiki/Litefoot',
    ),
    _RawEdge(
      jackHarlow,
      lilWayne,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Louisville’s Jack Harlow credits Lil Wayne’s Southern wit and punchlines as formative.',
      url: 'https://en.wikipedia.org/wiki/Jack_Harlow',
    ),
    _RawEdge(
      brysonTiller,
      marvinGaye,
      RootsEdgeType.influencedBy,
      confidence: 0.90,
      quote:
          'Bryson Tiller bridges classic intimate R&B warmth from Marvin Gaye with Louisville trap percussion.',
      url: 'https://en.wikipedia.org/wiki/Bryson_Tiller',
    ),
    _RawEdge(
      estGee,
      yoGotti,
      RootsEdgeType.studentOf,
      confidence: 0.95,
      quote:
          'Yo Gotti mentored EST Gee on CMG, linking Memphis and Louisville street rap.',
      url: 'https://en.wikipedia.org/wiki/EST_Gee',
    ),
    _RawEdge(
      youngBuck,
      eightBallMjg,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Nashville’s Young Buck carried Tennessee grit popularized by 8Ball & MJG onto G-Unit records.',
      url: 'https://en.wikipedia.org/wiki/Young_Buck',
    ),
    _RawEdge(
      starlito,
      youngBuck,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Starlito built Nashville’s independent wave following Young Buck’s national breakthrough.',
      url: 'https://en.wikipedia.org/wiki/Starlito',
    ),

    // ── Carolinas, Philly, AL, GA Coast, WI, WA, AR, AZ, CO
    _RawEdge(
      theRoots,
      chickWebb,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Questlove’s encyclopedic pocket drumming traces rhythmic precision back to swing pioneers like Chick Webb.',
      url: 'https://en.wikipedia.org/wiki/The_Roots',
    ),
    _RawEdge(
      theRoots,
      jDilla,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: 'Dynamite! / Soulquarians',
      quote:
          'Questlove and J Dilla shaped the revolutionary unquantized groove of the Soulquarians era.',
      url: 'https://en.wikipedia.org/wiki/The_Roots',
      verified: true,
    ),
    _RawEdge(
      meekMill,
      rickRoss,
      RootsEdgeType.studentOf,
      confidence: 0.96,
      quote:
          'Rick Ross signed Meek Mill to Maybach Music Group, catapulting North Philly energy worldwide.',
      url: 'https://en.wikipedia.org/wiki/Meek_Mill',
    ),
    _RawEdge(
      lilUziVert,
      youngThug,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'Lil Uzi Vert adapted Young Thug’s melodic elasticity into rock-infused Philadelphia anthems.',
      url: 'https://en.wikipedia.org/wiki/Lil_Uzi_Vert',
    ),
    _RawEdge(
      pnbRock,
      meekMill,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'PnB Rock blended Philly street honesty shaped by Meek Mill with soaring R&B hooks.',
      url: 'https://en.wikipedia.org/wiki/PnB_Rock',
    ),
    _RawEdge(
      jCole,
      tupacShakur,
      RootsEdgeType.influencedBy,
      confidence: 0.96,
      quote:
          'J. Cole’s emotional storytelling and independent poise owe deeply to Tupac Shakur and Nas.',
      url: 'https://en.wikipedia.org/wiki/J._Cole',
      verified: true,
    ),
    _RawEdge(
      jCole,
      nas,
      RootsEdgeType.influencedBy,
      confidence: 0.96,
      quote:
          'J. Cole honored Nas on "Let Nas Down," crediting him as his lyrical compass.',
      url: 'https://en.wikipedia.org/wiki/J._Cole',
      verified: true,
    ),
    _RawEdge(
      rapsody,
      erykahBadu,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'Rapsody channels Erykah Badu’s cultural poise and lyrical bravery on Grammy-nominated albums.',
      url: 'https://en.wikipedia.org/wiki/Rapsody',
    ),
    _RawEdge(
      dababy,
      youngJeezy,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'DaBaby carried Carolina-to-Atlanta trap hustle echoed by Jeezy into crisp viral hits.',
      url: 'https://en.wikipedia.org/wiki/DaBaby',
    ),
    _RawEdge(
      speakerKnockerz,
      gucciMane,
      RootsEdgeType.influencedBy,
      confidence: 0.90,
      quote:
          'Speaker Knockerz fused Southern trap percussion with shimmering self-produced Auto-Tune hooks.',
      url: 'https://en.wikipedia.org/wiki/Speaker_Knockerz',
    ),
    _RawEdge(
      doeB,
      youngJeezy,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Doe B delivered anthemic Alabama motivation rooted in the Southern trap era.',
      url: 'https://en.wikipedia.org/wiki/Doe_B',
    ),
    _RawEdge(
      ybnNahmir,
      e40,
      RootsEdgeType.influencedBy,
      confidence: 0.87,
      quote:
          'Birmingham’s YBN Nahmir fused energetic West Coast bounce with modern Alabama youth culture.',
      url: 'https://en.wikipedia.org/wiki/YBN_Nahmir',
    ),
    _RawEdge(
      camoflauge,
      masterP,
      RootsEdgeType.influencedBy,
      confidence: 0.90,
      quote:
          'Savannah’s Camoflauge built Pure Pain Records on the fearless Southern indie model of Master P.',
      url: 'https://en.wikipedia.org/wiki/Camoflauge',
    ),
    _RawEdge(
      quandoRondo,
      camoflauge,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Quando Rondo carries Savannah’s melodic street torch lit by pioneer Camoflauge.',
      url: 'https://en.wikipedia.org/wiki/Quando_Rondo',
    ),
    _RawEdge(
      arrestedDevelopment,
      maRainey,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'Arrested Development’s "Tennessee" reconnected hip-hop directly to rural Southern blues roots.',
      url: 'https://en.wikipedia.org/wiki/Arrested_Development_(group)',
    ),
    _RawEdge(
      ishdarr,
      kanyeWest,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'Milwaukee’s IshDARR channels soulful Midwestern warmth inspired by Kanye West and Common.',
      url: 'https://en.wikipedia.org/wiki/IshDARR',
    ),
    _RawEdge(
      sirMixALot,
      twoLiveCrew,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Sir Mix-a-Lot matched booming Florida 808 energy with independent Seattle engineering.',
      url: 'https://en.wikipedia.org/wiki/Sir_Mix-a-Lot',
    ),
    _RawEdge(
      macklemore,
      sirMixALot,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Macklemore followed Sir Mix-a-Lot’s independent Northwest blueprint to global No. 1 success.',
      url: 'https://en.wikipedia.org/wiki/Macklemore',
    ),
    _RawEdge(
      kariFaux,
      outkast,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'Little Rock’s Kari Faux fuses funk hooks and playful Southern charm inspired by OutKast.',
      url: 'https://en.wikipedia.org/wiki/Kari_Faux',
    ),
    _RawEdge(
      bankrollFreddie,
      gucciMane,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Bankroll Freddie carries East Atlanta-influenced Southern trap hustle out of Arkansas.',
      url: 'https://en.wikipedia.org/wiki/Bankroll_Freddie',
    ),
    _RawEdge(
      injuryReserve,
      jDilla,
      RootsEdgeType.influencedBy,
      confidence: 0.90,
      quote:
          'Phoenix’s Injury Reserve bends experimental rhythm and jazz texture in J Dilla’s daring spirit.',
      url: 'https://en.wikipedia.org/wiki/Injury_Reserve',
    ),
    _RawEdge(
      futuristic,
      eminem,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'Tempe’s Futuristic sharpens rapid-fire syllable patterns rooted in Eminem and Tech N9ne.',
      url: 'https://en.wikipedia.org/wiki/Futuristic_(rapper)',
    ),
    _RawEdge(
      flobots,
      theRoots,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Denver’s Flobots pair live orchestration and civic consciousness modeled after The Roots.',
      url: 'https://en.wikipedia.org/wiki/Flobots',
    ),
    _RawEdge(
      trevRich,
      jCole,
      RootsEdgeType.influencedBy,
      confidence: 0.87,
      quote:
          'Denver’s Trev Rich blends introspective songwriting echoing J. Cole with sleek melody.',
      url: 'https://en.wikipedia.org/wiki/Denver',
    ),
  ];

  // ─────────────── Graph Build & Automatic Inversion ─────────────────

  static _CatalogIndex _buildIndex() {
    final seedByMbid = <String, RootsArtist>{};
    for (final artist in _seedArtists) {
      assert(
        !seedByMbid.containsKey(artist.mbid),
        'Duplicate seed MBID: ${artist.mbid}',
      );
      seedByMbid[artist.mbid] = artist;
    }

    final mentorsMap = <String, List<EgoNeighbor>>{};
    final peersMap = <String, List<EgoNeighbor>>{};
    final followersMap = <String, List<EgoNeighbor>>{};
    final evidenceMap = <String, RootsEdgeEvidence>{};

    for (final edge in _seedEdges) {
      final srcArtist = seedByMbid[edge.srcMbid];
      final dstArtist = seedByMbid[edge.dstMbid];
      if (srcArtist == null || dstArtist == null) {
        throw StateError(
          'Seed edge references unknown MBID: ${edge.srcMbid} -> ${edge.dstMbid}',
        );
      }
      if (edge.srcMbid == edge.dstMbid) {
        throw StateError('Self-loop detected on ${edge.srcMbid}');
      }

      if (edge.type.isSymmetric) {
        final pair = edge.srcMbid.compareTo(edge.dstMbid) < 0
            ? (edge.srcMbid, edge.dstMbid)
            : (edge.dstMbid, edge.srcMbid);
        final a = seedByMbid[pair.$1]!;
        final b = seedByMbid[pair.$2]!;
        final edgeId = '${_short(pair.$1)}__${edge.type.wireValue}__${_short(pair.$2)}';

        evidenceMap[edgeId] = _toEvidence(edgeId, pair.$1, pair.$2, edge);
        peersMap.putIfAbsent(a.mbid, () => <EgoNeighbor>[]).add(
              EgoNeighbor(
                mbid: b.mbid,
                name: b.name,
                thumbUrl: b.imageUrl,
                activeStartYear: b.activeStartYear,
                eraLabel: b.eraLabel,
                edgeId: edgeId,
                type: edge.type,
                confidence: edge.confidence,
                source: 'editorial',
                isAlgorithmic: edge.type == RootsEdgeType.similarTo,
                evidenceCount: 1,
                workTitle: edge.workTitle,
                evidenceQuoteShort: _shortQuote(edge.quote),
              ),
            );
        peersMap.putIfAbsent(b.mbid, () => <EgoNeighbor>[]).add(
              EgoNeighbor(
                mbid: a.mbid,
                name: a.name,
                thumbUrl: a.imageUrl,
                activeStartYear: a.activeStartYear,
                eraLabel: a.eraLabel,
                edgeId: edgeId,
                type: edge.type,
                confidence: edge.confidence,
                source: 'editorial',
                isAlgorithmic: edge.type == RootsEdgeType.similarTo,
                evidenceCount: 1,
                workTitle: edge.workTitle,
                evidenceQuoteShort: _shortQuote(edge.quote),
              ),
            );
      } else {
        final edgeId =
            '${_short(srcArtist.mbid)}__${edge.type.wireValue}__${_short(dstArtist.mbid)}';
        evidenceMap[edgeId] =
            _toEvidence(edgeId, srcArtist.mbid, dstArtist.mbid, edge);

        // Upstream mentor bucket on child (`src` -> `dst`).
        mentorsMap.putIfAbsent(srcArtist.mbid, () => <EgoNeighbor>[]).add(
              EgoNeighbor(
                mbid: dstArtist.mbid,
                name: dstArtist.name,
                thumbUrl: dstArtist.imageUrl,
                activeStartYear: dstArtist.activeStartYear,
                eraLabel: dstArtist.eraLabel,
                edgeId: edgeId,
                type: edge.type,
                confidence: edge.confidence,
                source: 'editorial',
                isAlgorithmic: false,
                evidenceCount: 1,
                workTitle: edge.workTitle,
                evidenceQuoteShort: _shortQuote(edge.quote),
              ),
            );

        // Automatically inverted downstream follower bucket on mentor (`dst` <- `src`).
        followersMap.putIfAbsent(dstArtist.mbid, () => <EgoNeighbor>[]).add(
              EgoNeighbor(
                mbid: srcArtist.mbid,
                name: srcArtist.name,
                thumbUrl: srcArtist.imageUrl,
                activeStartYear: srcArtist.activeStartYear,
                eraLabel: srcArtist.eraLabel,
                edgeId: edgeId,
                type: edge.type,
                confidence: edge.confidence,
                source: 'editorial',
                isAlgorithmic: false,
                evidenceCount: 1,
                workTitle: edge.workTitle,
                evidenceQuoteShort: _shortQuote(edge.quote),
              ),
            );
      }
    }

    final hydrated = <RootsArtist>[];
    final byMbid = <String, RootsArtist>{};
    final byMemorial = <String, RootsArtist>{};

    for (final seed in _seedArtists) {
      final mentors = List<EgoNeighbor>.from(
        mentorsMap[seed.mbid] ?? const <EgoNeighbor>[],
      )..sort(_compareMentors);
      final peers = List<EgoNeighbor>.from(
        peersMap[seed.mbid] ?? const <EgoNeighbor>[],
      )..sort(_comparePeers);
      final followers = List<EgoNeighbor>.from(
        followersMap[seed.mbid] ?? const <EgoNeighbor>[],
      )..sort(_compareFollowers);

      final artist = seed.copyWith(
        mentors: List<EgoNeighbor>.unmodifiable(mentors),
        peers: List<EgoNeighbor>.unmodifiable(peers),
        followers: List<EgoNeighbor>.unmodifiable(followers),
        mentorTotal: mentors.length,
        peerTotal: peers.length,
        followerTotal: followers.length,
      );
      hydrated.add(artist);
      byMbid[artist.mbid.toLowerCase()] = artist;
      for (final memId in artist.memorialIds) {
        byMemorial[memId] = artist;
      }
    }

    return _CatalogIndex(
      artists: List<RootsArtist>.unmodifiable(hydrated),
      artistsByMbid: Map<String, RootsArtist>.unmodifiable(byMbid),
      artistsByMemorialId: Map<String, RootsArtist>.unmodifiable(byMemorial),
      evidenceByEdgeId: Map<String, RootsEdgeEvidence>.unmodifiable(
        evidenceMap,
      ),
    );
  }

  static RootsEdgeEvidence _toEvidence(
    String edgeId,
    String srcMbid,
    String dstMbid,
    _RawEdge edge,
  ) {
    return RootsEdgeEvidence(
      edgeId: edgeId,
      srcMbid: srcMbid,
      dstMbid: dstMbid,
      type: edge.type,
      workTitle: edge.workTitle,
      citations: <RootsCitation>[
        RootsCitation(
          source: 'Crime Maps Editorial & Wikipedia Archive',
          quote: edge.quote,
          url: edge.url,
          verifiedByHuman: edge.verified,
        ),
      ],
      srcIsrc: null,
      dstIsrc: null,
      sampleOffsetSec: edge.sampleOffsetSec,
    );
  }

  static String _short(String mbid) =>
      mbid.length >= 8 ? mbid.substring(0, 8) : mbid;

  static String _shortQuote(String quote) {
    final trimmed = quote.trim();
    if (trimmed.length <= 140) return trimmed;
    return '${trimmed.substring(0, 137)}...';
  }

  static int _compareMentors(EgoNeighbor a, EgoNeighbor b) {
    final conf = b.confidence.compareTo(a.confidence);
    if (conf != 0) return conf;
    return (a.activeStartYear ?? 9999).compareTo(b.activeStartYear ?? 9999);
  }

  static int _compareFollowers(EgoNeighbor a, EgoNeighbor b) {
    final conf = b.confidence.compareTo(a.confidence);
    if (conf != 0) return conf;
    return (a.activeStartYear ?? 9999).compareTo(b.activeStartYear ?? 9999);
  }

  static int _comparePeers(EgoNeighbor a, EgoNeighbor b) {
    final conf = b.confidence.compareTo(a.confidence);
    if (conf != 0) return conf;
    return a.name.compareTo(b.name);
  }
}

class _RawEdge {
  const _RawEdge(
    this.srcMbid,
    this.dstMbid,
    this.type, {
    required this.confidence,
    this.workTitle,
    required this.quote,
    required this.url,
    this.verified = false,
    this.sampleOffsetSec,
  });

  final String srcMbid;
  final String dstMbid;
  final RootsEdgeType type;
  final double confidence;
  final String? workTitle;
  final String quote;
  final String url;
  final bool verified;
  final int? sampleOffsetSec;
}

class _CatalogIndex {
  const _CatalogIndex({
    required this.artists,
    required this.artistsByMbid,
    required this.artistsByMemorialId,
    required this.evidenceByEdgeId,
  });

  final List<RootsArtist> artists;
  final Map<String, RootsArtist> artistsByMbid;
  final Map<String, RootsArtist> artistsByMemorialId;
  final Map<String, RootsEdgeEvidence> evidenceByEdgeId;
}
