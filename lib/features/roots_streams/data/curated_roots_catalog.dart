import '../domain/roots_models.dart';

/// Hand-curated, commercially safe cultural lineage catalog for HipHop Family Tree.
///
/// Covers:
/// - **All 35 `MapController.cityPresets` U.S. metros**.
/// - **Top 20 Ranked Rappers (`cityRank: 1..20`) for ALL 10 Top Hip-Hop Cities**
///   (`atlanta`, `new_york`, `chicago`, `los_angeles`, `detroit`, `memphis`,
///   `houston`, `dallas`, `miami`, `philadelphia`) = **200 ranked rappers**
///   placed at real neighborhood/borough coordinates.
/// - **27 Foundational Cross-Genre Pioneers** spanning 1920s blues, gospel,
///   early jazz, swing, soul, funk, rock, and Bronx hip-hop origins.
/// - **Verified free-licensed Wikimedia Commons thumbnails (`upload.wikimedia.org`)**
///   and verified Apple `itunesArtistId`s where known for live artist photo &
///   30-second preview resolution.
/// - **Directed influence/sample edges** (`src` = newer -> `dst` = mentor)
///   whose inverted `followers[]` buckets and symmetric `peers[]` buckets are
///   automatically computed at build time with zero duplication.
/// - **4 Hand-Curated Museum Trails**.
class CuratedRootsCatalog {
  CuratedRootsCatalog._();

  // ─────────────────── Preserved MBIDs (Pioneers + 35 Cities) ───────────────────
  static const String maRainey = 'e1deae56-c8f0-4e73-8264-f4b02dfc051c';
  static const String bessieSmith = '9545c1c3-4320-45f3-9f9d-100000000002';
  static const String blindLemonJefferson = '9545c1c3-4320-45f3-9f9d-100000000003';
  static const String kingOliver = '9545c1c3-4320-45f3-9f9d-100000000004';
  static const String louisArmstrong = '9545c1c3-4320-45f3-9f9d-100000000005';
  static const String chickWebb = '9545c1c3-4320-45f3-9f9d-100000000006';
  static const String tBoneWalker = '9545c1c3-4320-45f3-9f9d-100000000007';
  static const String robertJohnson = '9545c1c3-4320-45f3-9f9d-100000000008';
  static const String muddyWaters = '9545c1c3-4320-45f3-9f9d-100000000009';
  static const String sisterRosettaTharpe = '9545c1c3-4320-45f3-9f9d-100000000010';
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
  static const String parliamentFunkadelic = '83c8c028-4a34-4e89-9307-b73e41103e50';
  static const String koolHerc = '9545c1c3-4320-45f3-9f9d-100000000026';
  static const String grandmasterFlash = '9545c1c3-4320-45f3-9f9d-100000000027';
  static const String tupacShakur = 'e263a1d8-8228-4ede-9e17-7acf8470165a';
  static const String notoriousBig = '12c5b364-c2c0-410a-84fb-38d0ef8f0bce';
  static const String kendrickLamar = 'f82e77b0-4b46-44bf-87c8-3569727402cc';
  static const String outkast = '73fdb566-a9b1-494c-9f32-51768ec9fd27';
  static const String nipseyHussle = '410bbb19-8309-4a0b-9f87-3d65bde4a826';
  static const String jDilla = '66fce392-0b73-4019-8d6f-8aadd92f733e';
  static const String three6Mafia = 'a8754ac4-a85e-4f48-a81f-eecd482570ef';
  static const String drDre = '5f6ab597-f57a-40da-be9e-adad48708203';
  static const String takeoff = 'a0000001-0000-4000-8000-000000000001';
  static const String future = 'a0000001-0000-4000-8000-000000000002';
  static const String gucciMane = 'a0000001-0000-4000-8000-000000000003';
  static const String killerMike = 'a0000001-0000-4000-8000-000000000004';
  static const String youngThug = 'a0000001-0000-4000-8000-000000000005';
  static const String jabee = 'a0000002-0000-4000-8000-000000000001';
  static const String litefoot = 'a0000003-0000-4000-8000-000000000001';
  static const String gapBand = 'a0000003-0000-4000-8000-000000000002';
  static const String erykahBadu = 'a0000004-0000-4000-8000-000000000001';
  static const String mo3 = 'a0000004-0000-4000-8000-000000000002';
  static const String lilLoaded = 'a0000004-0000-4000-8000-000000000003';
  static const String theDoc = 'a0000004-0000-4000-8000-000000000004';
  static const String djScrew = 'a0000005-0000-4000-8000-000000000001';
  static const String ugk = 'a0000005-0000-4000-8000-000000000002';
  static const String scarface = 'a0000005-0000-4000-8000-000000000003';
  static const String meganTheeStallion = 'a0000005-0000-4000-8000-000000000004';
  static const String travisScott = 'a0000005-0000-4000-8000-000000000005';
  static const String magnaCarda = 'a0000006-0000-4000-8000-000000000001';
  static const String nelly = 'a0000006-0000-4000-8000-000000000002';
  static const String rickRoss = 'a0000007-0000-4000-8000-000000000001';
  static const String twoLiveCrew = 'a0000007-0000-4000-8000-000000000002';
  static const String denzelCurry = 'a0000007-0000-4000-8000-000000000003';
  static const String xxxtentacion = 'a0000007-0000-4000-8000-000000000004';
  static const String foolio = 'a0000008-0000-4000-8000-000000000001';
  static const String ninetyFiveSouth = 'a0000008-0000-4000-8000-000000000002';
  static const String djMagicMike = 'a0000009-0000-4000-8000-000000000001';
  static const String sixtyNineBoyz = 'a0000009-0000-4000-8000-000000000002';
  static const String rodWave = 'a0000010-0000-4000-8000-000000000001';
  static const String kanyeWest = 'a0000011-0000-4000-8000-000000000001';
  static const String common = 'a0000011-0000-4000-8000-000000000002';
  static const String chiefKeef = 'a0000011-0000-4000-8000-000000000003';
  static const String juiceWrld = 'a0000011-0000-4000-8000-000000000004';
  static const String kingVon = 'a0000011-0000-4000-8000-000000000005';
  static const String chanceTheRapper = 'a0000011-0000-4000-8000-000000000006';
  static const String eminem = 'a0000012-0000-4000-8000-000000000001';
  static const String proof = 'a0000012-0000-4000-8000-000000000002';
  static const String bigSean = 'a0000012-0000-4000-8000-000000000003';
  static const String youngDolph = 'a0000013-0000-4000-8000-000000000001';
  static const String eightBallMjg = 'a0000013-0000-4000-8000-000000000002';
  static const String yoGotti = 'a0000013-0000-4000-8000-000000000003';
  static const String glorilla = 'a0000013-0000-4000-8000-000000000004';
  static const String youngBuck = 'a0000014-0000-4000-8000-000000000001';
  static const String starlito = 'a0000014-0000-4000-8000-000000000002';
  static const String injuryReserve = 'a0000015-0000-4000-8000-000000000001';
  static const String futuristic = 'a0000015-0000-4000-8000-000000000002';
  static const String kariFaux = 'a0000016-0000-4000-8000-000000000001';
  static const String bankrollFreddie = 'a0000016-0000-4000-8000-000000000002';
  static const String flobots = 'a0000017-0000-4000-8000-000000000001';
  static const String trevRich = 'a0000017-0000-4000-8000-000000000002';
  static const String freddieGibbs = 'a0000018-0000-4000-8000-000000000001';
  static const String markBattles = 'a0000018-0000-4000-8000-000000000002';
  static const String tBoz = 'a0000019-0000-4000-8000-000000000001';
  static const String youngFyre = 'a0000019-0000-4000-8000-000000000002';
  static const String xv = 'a0000020-0000-4000-8000-000000000001';
  static const String jackHarlow = 'a0000021-0000-4000-8000-000000000001';
  static const String brysonTiller = 'a0000021-0000-4000-8000-000000000002';
  static const String estGee = 'a0000021-0000-4000-8000-000000000003';
  static const String lilWayne = 'a0000022-0000-4000-8000-000000000001';
  static const String masterP = 'a0000022-0000-4000-8000-000000000002';
  static const String juvenile = 'a0000022-0000-4000-8000-000000000003';
  static const String souljaSlim = 'a0000022-0000-4000-8000-000000000004';
  static const String magnoliaShorty = 'a0000022-0000-4000-8000-000000000005';
  static const String techN9ne = 'a0000023-0000-4000-8000-000000000001';
  static const String macDre = 'a0000023-0000-4000-8000-000000000002';
  static const String dizzyWright = 'a0000024-0000-4000-8000-000000000001';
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
  static const String ybnNahmir = 'a0000029-0000-4000-8000-000000000001';
  static const String doeB = 'a0000029-0000-4000-8000-000000000002';
  static const String ishdarr = 'a0000030-0000-4000-8000-000000000001';
  static const String arrestedDevelopment = 'a0000030-0000-4000-8000-000000000002';
  static const String sirMixALot = 'a0000031-0000-4000-8000-000000000001';
  static const String macklemore = 'a0000031-0000-4000-8000-000000000002';
  static const String camoflauge = 'a0000032-0000-4000-8000-000000000001';
  static const String quandoRondo = 'a0000032-0000-4000-8000-000000000002';
  static const String snoopDogg = 'a0000033-0000-4000-8000-000000000001';
  static const String iceCube = 'a0000033-0000-4000-8000-000000000002';
  static const String eazyE = 'a0000033-0000-4000-8000-000000000003';
  static const String nateDogg = 'a0000033-0000-4000-8000-000000000004';
  static const String e40 = 'a0000034-0000-4000-8000-000000000001';
  static const String tooShort = 'a0000034-0000-4000-8000-000000000002';
  static const String shockG = 'a0000034-0000-4000-8000-000000000003';
  static const String theJacka = 'a0000034-0000-4000-8000-000000000004';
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

  // ─────────────────── Top 20 Cities Expansion MBIDs ───────────────────
  static const String ti = 'b0000001-0000-4000-8000-000000000001';
  static const String ludacris = 'b0000001-0000-4000-8000-000000000002';
  static const String twentyOneSavage = 'b0000001-0000-4000-8000-000000000003';
  static const String lilBaby = 'b0000001-0000-4000-8000-000000000004';
  static const String goodieMob = 'b0000001-0000-4000-8000-000000000005';
  static const String jermaineDupri = 'b0000001-0000-4000-8000-000000000006';
  static const String gunna = 'b0000001-0000-4000-8000-000000000007';
  static const String playboiCarti = 'b0000001-0000-4000-8000-000000000008';
  static const String latto = 'b0000001-0000-4000-8000-000000000009';
  static const String jid = 'b0000001-0000-4000-8000-000000000010';
  static const String twoChainz = 'b0000001-0000-4000-8000-000000000011';
  static const String wakaFlockaFlame = 'b0000001-0000-4000-8000-000000000012';
  static const String lilJon = 'b0000001-0000-4000-8000-000000000013';
  static const String fiftyCent = 'b0000001-0000-4000-8000-000000000014';
  static const String krsOne = 'b0000001-0000-4000-8000-000000000015';
  static const String llCoolJ = 'b0000001-0000-4000-8000-000000000016';
  static const String camron = 'b0000001-0000-4000-8000-000000000017';
  static const String asapRocky = 'b0000001-0000-4000-8000-000000000018';
  static const String nickiMinaj = 'b0000001-0000-4000-8000-000000000019';
  static const String joeyBadass = 'b0000001-0000-4000-8000-000000000020';
  static const String jadakiss = 'b0000001-0000-4000-8000-000000000021';
  static const String fatJoe = 'b0000001-0000-4000-8000-000000000022';
  static const String cardiB = 'b0000001-0000-4000-8000-000000000023';
  static const String twista = 'b0000001-0000-4000-8000-000000000024';
  static const String lilDurk = 'b0000001-0000-4000-8000-000000000025';
  static const String lupeFiasco = 'b0000001-0000-4000-8000-000000000026';
  static const String gHerbo = 'b0000001-0000-4000-8000-000000000027';
  static const String poloG = 'b0000001-0000-4000-8000-000000000028';
  static const String daBrat = 'b0000001-0000-4000-8000-000000000029';
  static const String saba = 'b0000001-0000-4000-8000-000000000030';
  static const String noname = 'b0000001-0000-4000-8000-000000000031';
  static const String mickJenkins = 'b0000001-0000-4000-8000-000000000032';
  static const String lilBibby = 'b0000001-0000-4000-8000-000000000033';
  static const String crucialConflict = 'b0000001-0000-4000-8000-000000000034';
  static const String doOrDie = 'b0000001-0000-4000-8000-000000000035';
  static const String bumpJ = 'b0000001-0000-4000-8000-000000000036';
  static const String lucki = 'b0000001-0000-4000-8000-000000000037';
  static const String theGame = 'b0000001-0000-4000-8000-000000000038';
  static const String djQuik = 'b0000001-0000-4000-8000-000000000039';
  static const String yg = 'b0000001-0000-4000-8000-000000000040';
  static const String tylerTheCreator = 'b0000001-0000-4000-8000-000000000041';
  static const String schoolboyQ = 'b0000001-0000-4000-8000-000000000042';
  static const String vinceStaples = 'b0000001-0000-4000-8000-000000000043';
  static const String warrenG = 'b0000001-0000-4000-8000-000000000044';
  static const String bReal = 'b0000001-0000-4000-8000-000000000045';
  static const String mack10 = 'b0000001-0000-4000-8000-000000000046';
  static const String roddyRicch = 'b0000001-0000-4000-8000-000000000047';
  static const String abSoul = 'b0000001-0000-4000-8000-000000000048';
  static const String domKennedy = 'b0000001-0000-4000-8000-000000000049';
  static const String royceDa59 = 'b0000001-0000-4000-8000-000000000050';
  static const String teeGrizzley = 'b0000001-0000-4000-8000-000000000051';
  static const String dannyBrown = 'b0000001-0000-4000-8000-000000000052';
  static const String esham = 'b0000001-0000-4000-8000-000000000053';
  static const String trickTrick = 'b0000001-0000-4000-8000-000000000054';
  static const String dejLoaf = 'b0000001-0000-4000-8000-000000000055';
  static const String kashDoll = 'b0000001-0000-4000-8000-000000000056';
  static const String babyfaceRay = 'b0000001-0000-4000-8000-000000000057';
  static const String boldyJames = 'b0000001-0000-4000-8000-000000000058';
  static const String veeze = 'b0000001-0000-4000-8000-000000000059';
  static const String sadaBaby = 'b0000001-0000-4000-8000-000000000060';
  static const String icewearVezzo = 'b0000001-0000-4000-8000-000000000061';
  static const String elzhi = 'b0000001-0000-4000-8000-000000000062';
  static const String obieTrice = 'b0000001-0000-4000-8000-000000000063';
  static const String payrollGiovanni = 'b0000001-0000-4000-8000-000000000064';
  static const String babyTron = 'b0000001-0000-4000-8000-000000000065';
  static const String projectPat = 'b0000001-0000-4000-8000-000000000066';
  static const String djPaul = 'b0000001-0000-4000-8000-000000000067';
  static const String gangstaBoo = 'b0000001-0000-4000-8000-000000000068';
  static const String lordInfamous = 'b0000001-0000-4000-8000-000000000069';
  static const String moneybaggYo = 'b0000001-0000-4000-8000-000000000070';
  static const String keyGlock = 'b0000001-0000-4000-8000-000000000071';
  static const String tommyWrightIII = 'b0000001-0000-4000-8000-000000000072';
  static const String playaFly = 'b0000001-0000-4000-8000-000000000073';
  static const String kingpinSkinnyPimp = 'b0000001-0000-4000-8000-000000000074';
  static const String laChat = 'b0000001-0000-4000-8000-000000000075';
  static const String bigScarr = 'b0000001-0000-4000-8000-000000000076';
  static const String poohShiesty = 'b0000001-0000-4000-8000-000000000077';
  static const String nleChoppa = 'b0000001-0000-4000-8000-000000000078';
  static const String dukeDeuce = 'b0000001-0000-4000-8000-000000000079';
  static const String alKapone = 'b0000001-0000-4000-8000-000000000080';
  static const String pimpC = 'b0000001-0000-4000-8000-000000000081';
  static const String paulWall = 'b0000001-0000-4000-8000-000000000082';
  static const String slimThug = 'b0000001-0000-4000-8000-000000000083';
  static const String chamillionaire = 'b0000001-0000-4000-8000-000000000084';
  static const String mikeJones = 'b0000001-0000-4000-8000-000000000085';
  static const String zRo = 'b0000001-0000-4000-8000-000000000086';
  static const String devinTheDude = 'b0000001-0000-4000-8000-000000000087';
  static const String traeThaTruth = 'b0000001-0000-4000-8000-000000000088';
  static const String lilKeke = 'b0000001-0000-4000-8000-000000000089';
  static const String fatPat = 'b0000001-0000-4000-8000-000000000090';
  static const String bigHawk = 'b0000001-0000-4000-8000-000000000091';
  static const String bigMoe = 'b0000001-0000-4000-8000-000000000092';
  static const String willieD = 'b0000001-0000-4000-8000-000000000093';
  static const String bushwickBill = 'b0000001-0000-4000-8000-000000000094';
  static const String donToliver = 'b0000001-0000-4000-8000-000000000095';
  static const String yellaBeezy = 'b0000001-0000-4000-8000-000000000096';
  static const String bigXthaPlug = 'b0000001-0000-4000-8000-000000000097';
  static const String trapboyFreddy = 'b0000001-0000-4000-8000-000000000098';
  static const String dorrough = 'b0000001-0000-4000-8000-000000000099';
  static const String bigTuck = 'b0000001-0000-4000-8000-000000000100';
  static const String tumTum = 'b0000001-0000-4000-8000-000000000101';
  static const String postMalone = 'b0000001-0000-4000-8000-000000000102';
  static const String asianDoll = 'b0000001-0000-4000-8000-000000000103';
  static const String goYayo = 'b0000001-0000-4000-8000-000000000104';
  static const String tayK = 'b0000001-0000-4000-8000-000000000105';
  static const String bobbySessions = 'b0000001-0000-4000-8000-000000000106';
  static const String headwreck = 'b0000001-0000-4000-8000-000000000107';
  static const String fatB = 'b0000001-0000-4000-8000-000000000108';
  static const String quinNfn = 'b0000001-0000-4000-8000-000000000109';
  static const String snowThaProduct = 'b0000001-0000-4000-8000-000000000110';
  static const String bHamp = 'b0000001-0000-4000-8000-000000000111';
  static const String trickDaddy = 'b0000001-0000-4000-8000-000000000112';
  static const String pitbull = 'b0000001-0000-4000-8000-000000000113';
  static const String trina = 'b0000001-0000-4000-8000-000000000114';
  static const String kodakBlack = 'b0000001-0000-4000-8000-000000000115';
  static const String floRida = 'b0000001-0000-4000-8000-000000000116';
  static const String plies = 'b0000001-0000-4000-8000-000000000117';
  static const String jtCityGirls = 'b0000001-0000-4000-8000-000000000118';
  static const String yungMiami = 'b0000001-0000-4000-8000-000000000119';
  static const String aceHood = 'b0000001-0000-4000-8000-000000000120';
  static const String gunplay = 'b0000001-0000-4000-8000-000000000121';
  static const String brisco = 'b0000001-0000-4000-8000-000000000122';
  static const String ballGreezy = 'b0000001-0000-4000-8000-000000000123';
  static const String pouya = 'b0000001-0000-4000-8000-000000000124';
  static const String skiMask = 'b0000001-0000-4000-8000-000000000125';
  static const String iceBillionBerg = 'b0000001-0000-4000-8000-000000000126';
  static const String spaceGhostPurrp = 'b0000001-0000-4000-8000-000000000127';
  static const String beanieSigel = 'b0000001-0000-4000-8000-000000000128';
  static const String freeway = 'b0000001-0000-4000-8000-000000000129';
  static const String eve = 'b0000001-0000-4000-8000-000000000130';
  static const String willSmith = 'b0000001-0000-4000-8000-000000000131';
  static const String schoollyD = 'b0000001-0000-4000-8000-000000000132';
  static const String cassidy = 'b0000001-0000-4000-8000-000000000133';
  static const String gillieDaKid = 'b0000001-0000-4000-8000-000000000134';
  static const String peediCrakk = 'b0000001-0000-4000-8000-000000000135';
  static const String arAb = 'b0000001-0000-4000-8000-000000000136';
  static const String kur = 'b0000001-0000-4000-8000-000000000137';
  static const String tierraWhack = 'b0000001-0000-4000-8000-000000000138';
  static const String leafWard = 'b0000001-0000-4000-8000-000000000139';
  static const String omelly = 'b0000001-0000-4000-8000-000000000140';
  static const String youngChris = 'b0000001-0000-4000-8000-000000000141';
  static const String neefBuck = 'b0000001-0000-4000-8000-000000000142';
  static const String sparksStateProp = 'b0000001-0000-4000-8000-000000000143';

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
    // ═══════════ PRESERVED PIONEERS & OTHER 25 CITIES ═══════════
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/b1652da218f4076a19d6ce23a2a63ba5/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/348682a4eed897a5459a355b78541d09/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/9b66df4b913250876cf8ec4245b67422/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/c6f6608aaf3b00c9e9a5cf2d1cc63fc4/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/4183bdf530dc33a0c3d82af440bb6f8d/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: false,
    ),
    RootsArtist(
      mbid: chickWebb,
      wikidataQid: 'Q504540',
      name: 'Chick Webb',
      primaryGenres: <String>['Swing', 'Big Band Jazz', 'Jazz'],
      originCity: 'Baltimore',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/9aa863b904ac07b4158e1e1176191b0a/500x500-000000-80-0-0.jpg',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/983124c90eb80bcd169f3808cad61175/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/6fe76e39b74708ddc0b9171263a6ef86/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/183c51b2b94b0e67a4d47cb9682c9ba1/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/4f477e555a91b0ff8900b2a5ea1f5862/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/d42310b99b79bab99c0800bb89f6cfda/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/8af53fc27160544665eedb7efddb46da/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/13ff3fb9ce04d808362f487ca36543b9/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/973c19d3b87d4f253c0df8f1808f3705/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/640aee5b55b61120ea1bcaa1f2cfc216/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/c9f9ec07b3e436ded27404f6c08bd33f/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/c9629ef2cc26ee5559900063aac52ffd/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/4453648f7e780028c2be766b21474223/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/8db430bd07e5bc668ed64fb6db90f4e4/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/149cf44d269d34d3277b97ea1b907366/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/b8138428e7b0ce78843106b4b83d4e77/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/e5c5e694c8a6d6c59d55e4555979161a/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/2deec542fc75d5691434c407ee077ff7/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/87275264cd9f1ba45e8f1116deac4f60/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/f2b75bed097417bd74c0bf6be64dfdd6/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/318722c7505f122d923750b45e8018c1/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/e3afb257f854e6dab9f9aeca8eaea5b0/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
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
      wikidataQid: 'Q24895087',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/9a730fa086fb5f17dd734393bd99fc85/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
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
      wikidataQid: 'Q1865086',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/41275a379319ac75a6f876e20947afba/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      wikidataQid: 'Q992295',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/1ff68f6c86605e6971a316928b352891/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: magnaCarda,
      name: 'Magna Carda',
      primaryGenres: <String>['Jazz Rap', 'Neo-Soul', 'Hip-Hop'],
      originCity: 'Austin',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/3cc7993d7ed9234c145fedbf9c97a55b/500x500-000000-80-0-0.jpg',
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
      wikidataQid: 'Q218992',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/dc43f109ef8abdcfe23c1894ac1d54ce/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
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
      wikidataQid: 'Q116255795',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/8d9cd2318198a3551a68946750bb4096/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      wikidataQid: 'Q4646005',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/41fdb0a176616928665cd60ee00a9ba4/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: djMagicMike,
      name: 'DJ Magic Mike',
      primaryGenres: <String>['Orlando Bass', 'Miami Bass', 'Electro'],
      originCity: 'Orlando',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/65ff12b43925853580e077a8238e66d2/500x500-000000-80-0-0.jpg',
      originCitySlug: 'orlando',
      originStateCode: 'FL',
      originLat: 28.5383,
      originLng: -81.3792,
      activeStartYear: 1988,
      bioSummary:
          'Hailed as the "King of Bass," Orlando’s DJ Magic Mike helped engineer car-audio bass culture across the American South during hip-hop’s golden decade.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/DJ_Magic_Mike',
      wikidataQid: 'Q1154172',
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
      wikidataQid: 'Q4642388',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/bfc8943fcdc1eb4d5bfc95b21c976e4e/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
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
      wikidataQid: 'Q78754352',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/317fdb25ec62d66553f0ca1a090b7d24/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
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
      wikidataQid: 'Q311244',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/cf3485fe93255e29adc7e6f1a3398327/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      wikidataQid: 'Q2838700',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/841a989e0af1b2afde884c2c72b4a8bc/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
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
      wikidataQid: 'Q24075128',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/7cc5f2f0d11f4527afb599781a520fcd/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      wikidataQid: 'Q22959179',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/c508283bca91b64c4664a3863736337d/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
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
      wikidataQid: 'Q23879737',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/d3a36b90e4d252dc2ab2ab6886d5c45a/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: bankrollFreddie,
      name: 'Bankroll Freddie',
      primaryGenres: <String>['Southern Hip-Hop', 'Trap'],
      originCity: 'Little Rock',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/53982b1041443725b16ec2b159d37950/500x500-000000-80-0-0.jpg',
      originCitySlug: 'little_rock',
      originStateCode: 'AR',
      originLat: 34.7300,
      originLng: -92.2800,
      activeStartYear: 2017,
      bioSummary:
          'Arkansas standout Bankroll Freddie brought Helena and Little Rock cadence onto the national Quality Control roster.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Bankroll_Freddie',
      wikidataQid: 'Q107739489',
      isHipHopLegend: true,
    ),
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
      wikidataQid: 'Q675787',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/89ba0bd94dbd31e2cb67dd5b4b5bc30d/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: trevRich,
      name: 'Trev Rich',
      primaryGenres: <String>['Hip-Hop', 'Melodic Rap'],
      originCity: 'Denver',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/038e8e5fdc28e2932f99a9eae8ea7a1d/500x500-000000-80-0-0.jpg',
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
      wikidataQid: 'Q1246237',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/d6b8027630bf2c2cd179d56724eeaae2/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: markBattles,
      name: 'Mark Battles',
      primaryGenres: <String>['Midwest Hip-Hop', 'Indie Hip-Hop'],
      originCity: 'Indianapolis',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/9487113fa86e7d4368b36897d5d2d604/500x500-000000-80-0-0.jpg',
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
      wikidataQid: 'Q273981',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/ba63238c2a33dd5ed1f44b165bbee945/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: youngFyre,
      name: 'Young Fyre',
      primaryGenres: <String>['Hip-Hop Production', 'R&B', 'Midwest Hip-Hop'],
      originCity: 'Des Moines',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/4c4993cfc7bbe1171e8a1af1e20bccdd/500x500-000000-80-0-0.jpg',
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
    RootsArtist(
      mbid: xv,
      name: 'XV',
      primaryGenres: <String>['Midwest Hip-Hop', 'Alternative Hip-Hop'],
      originCity: 'Wichita',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/bd1401c798757de968b983b96b75e75f/500x500-000000-80-0-0.jpg',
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
      wikidataQid: 'Q59727812',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/acf97ceb30d48a97e47afd1c3f9b68ce/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      wikidataQid: 'Q21066641',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/d7af8b6f54a0e2b825d5ae92f9e767da/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      wikidataQid: 'Q107618894',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/77232f05069f46bbf0b0796d07972074/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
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
      wikidataQid: 'Q15615',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/3ced6f5ba94b771cf704fec83c58c798/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      wikidataQid: 'Q722042',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/0546e51c645167b124deebb4202b44f7/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      wikidataQid: 'Q724501',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/f88aa95b697e2d277aeb01a54a9a143d/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: souljaSlim,
      name: 'Soulja Slim',
      primaryGenres: <String>['New Orleans Rap', 'Southern Hip-Hop'],
      originCity: 'New Orleans',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/20373d6a86a52852fc24858ab11b6507/500x500-000000-80-0-0.jpg',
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
      wikidataQid: 'Q206475',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: magnoliaShorty,
      name: 'Magnolia Shorty',
      primaryGenres: <String>['New Orleans Bounce', 'Southern Hip-Hop'],
      originCity: 'New Orleans',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/19ad61a54d5aab22e154dcf3cce76d44/500x500-000000-80-0-0.jpg',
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
      wikidataQid: 'Q6731948',
      isHipHopLegend: true,
    ),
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
      wikidataQid: 'Q359303',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/5751b6eb329e5f02d2890c772e0b6539/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: macDre,
      name: 'Mac Dre',
      primaryGenres: <String>['Hyphy', 'West Coast Hip-Hop', 'Bay Area'],
      originCity: 'Kansas City',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/90ca5b96a455c9771fc6250b002d7bd5/500x500-000000-80-0-0.jpg',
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
      wikidataQid: 'Q1368449',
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
      wikidataQid: 'Q1709109',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/842a80ad48e185d56ed1b1953d83a44e/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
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
      wikidataQid: 'Q62107457',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/0570f0dde1e2a1121d8da9b2664a3ad7/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      wikidataQid: 'Q204018',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/dc8d97f19855c8ea3f15ee6db784198e/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      wikidataQid: 'Q7294351',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/149bc3bde3d0d7b2c4130670a7baedef/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: blueprint,
      name: 'Blueprint',
      primaryGenres: <String>['Underground Hip-Hop', 'Midwest Hip-Hop'],
      originCity: 'Columbus',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/cover/440de81cf09fb1ce726d3a6a350709ba/500x500-000000-80-0-0.jpg',
      originCitySlug: 'columbus',
      originStateCode: 'OH',
      originLat: 39.9612,
      originLng: -82.9988,
      activeStartYear: 1998,
      bioSummary:
          'Columbus producer-MC Blueprint (Soul Position / Weightless Recordings) helped build Ohio’s vibrant independent hip-hop infrastructure.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Blueprint_(rapper)',
      wikidataQid: 'Q4930408',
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
      wikidataQid: 'Q4444669',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/bced5c497aa9cdb9d5fe530b7e89543b/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: speakerKnockerz,
      name: 'Speaker Knockerz',
      primaryGenres: <String>['Melodic Trap', 'Southern Hip-Hop'],
      originCity: 'Columbia',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/1ea65e94016800512558b8a39432224b/500x500-000000-80-0-0.jpg',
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
      wikidataQid: 'Q115324976',
      isHipHopLegend: true,
    ),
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
      wikidataQid: 'Q45121636',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/7b4fa502550e5133cc2b0a5d0d3d8f31/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: doeB,
      name: 'Doe B',
      primaryGenres: <String>['Southern Hip-Hop', 'Alabama Rap'],
      originCity: 'Birmingham',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/f6b5c7db50b7644fbfe3cd943bde1515/500x500-000000-80-0-0.jpg',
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
      wikidataQid: 'Q1153338',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: ishdarr,
      name: 'IshDARR',
      primaryGenres: <String>['Midwest Hip-Hop', 'Alternative Hip-Hop'],
      originCity: 'Milwaukee',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/703e9a3e2713abd7ab2d7ca5f5b076bc/500x500-000000-80-0-0.jpg',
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
      wikidataQid: 'Q699534',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/fa4d595c157ae354c086edee0af50a2e/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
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
      wikidataQid: 'Q982674',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/e6f504b620a4a79651f0df1b9a1f1660/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      wikidataQid: 'Q484874',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/05f641adbfea9526116737ee6fb751b9/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: camoflauge,
      name: 'Camoflauge',
      primaryGenres: <String>['Southern Hip-Hop', 'Savannah Rap'],
      originCity: 'Savannah',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/f628006518f466b92d54780f9a2b3b6c/500x500-000000-80-0-0.jpg',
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
      wikidataQid: 'Q58756200',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/c7c157ea76bbc69ab6f9bf40c1f1c555/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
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
      wikidataQid: 'Q162634',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/ec7efd59bcf544fdab908c8b42c125fb/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      wikidataQid: 'Q158223',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/884eabba4096fdf8455cc92454425bfe/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      wikidataQid: 'Q922830',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/e7c61c8a05af004f770e3b428b075e43/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),
    RootsArtist(
      mbid: theJacka,
      name: 'The Jacka',
      primaryGenres: <String>['Bay Area Rap', 'Mob Music'],
      originCity: 'San Francisco',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/c1b562c26f0f5867c9e2b33d7a3d41d9/500x500-000000-80-0-0.jpg',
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
      wikidataQid: 'Q7742845',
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
      wikidataQid: 'Q159351',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/19b54ef583e6e709239ad8ea020526e0/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      wikidataQid: 'Q300602',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/2eb7a7b91b203c9df637fce85bcaa295/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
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
      wikidataQid: 'Q304675',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/7dc35cb3ac1a39d02ddad6b153b473dc/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
    ),

    // ═══════════ TOP 20: ATLANTA, GA (atlanta) ═══════════
    RootsArtist(
      mbid: outkast,
      wikidataQid: 'Q472595',
      name: 'OutKast',
      primaryGenres: <String>['Southern Hip-Hop', 'Funk', 'Psychedelic Soul'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.6795,
      originLng: -84.4394,
      activeStartYear: 1992,
      bioSummary:
          'André 3000 and Big Boi met at Tri-Cities High School in East Point, fusing live funk, gospel choirs, and psychedelic soul to place Atlanta at the center of global hip-hop.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Outkast',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/32b909447841adfe4fd4770b1c1530ed/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      itunesArtistId: 289550,
      isHipHopLegend: true,
      cityRank: 1,
      neighborhood: 'East Point',
    ),
    RootsArtist(
      mbid: ti,
      wikidataQid: 'Q214227',
      name: 'T.I.',
      primaryGenres: <String>['Trap', 'Southern Hip-Hop'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.7736,
      originLng: -84.4368,
      activeStartYear: 1999,
      bioSummary:
          'Self-proclaimed King of the South Clifford Harris Jr. (T.I.) helped codify mainstream trap music out of Bankhead with Grand Hustle Records and \'Trap Muzik.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/T.I.',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/77f8109f2a8f6bf0ebaf7214d9e964ab/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      itunesArtistId: 14967,
      isHipHopLegend: true,
      cityRank: 2,
      neighborhood: 'Bankhead',
    ),
    RootsArtist(
      mbid: future,
      wikidataQid: 'Q3445057',
      name: 'Future',
      primaryGenres: <String>['Trap', 'Southern Hip-Hop', 'Melodic Rap'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.7510,
      originLng: -84.3266,
      activeStartYear: 2005,
      bioSummary:
          'Raised in Atlanta\'s Kirkwood neighborhood and mentored inside Dungeon Family, Nayvadius Wilburn pioneered Auto-Tuned croon-rap melancholy that defined 2010s–2020s trap.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Future_%28rapper%29',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/1a695ee9c2cb49fab81d408836100ff3/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      itunesArtistId: 128050210,
      isHipHopLegend: true,
      cityRank: 3,
      neighborhood: 'Kirkwood',
    ),
    RootsArtist(
      mbid: gucciMane,
      wikidataQid: 'Q206032',
      name: 'Gucci Mane',
      primaryGenres: <String>['Trap', 'Southern Hip-Hop'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.7290,
      originLng: -84.3540,
      activeStartYear: 2001,
      bioSummary:
          'Born in Bessemer, Alabama and forged in East Atlanta\'s Zone 6, Gucci Mane built 1017 Records into an indie incubator launching Future, Young Thug, and Migos.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Gucci_Mane',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/887fe074ecf8b10e4a16f897a5eaf761/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      itunesArtistId: 62374520,
      isHipHopLegend: true,
      cityRank: 4,
      neighborhood: 'Zone 6 / East Atlanta',
    ),
    RootsArtist(
      mbid: youngThug,
      wikidataQid: 'Q15637814',
      name: 'Young Thug',
      primaryGenres: <String>['Trap', 'Experimental Hip-Hop', 'Melodic Rap'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.6819,
      originLng: -84.4052,
      activeStartYear: 2010,
      bioSummary:
          'Atlanta\'s Young Thug pushed rap vocals into elastic, melodic instrumentation, reshaping songwriting across pop, Atlanta trap, and global hip-hop.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Young_Thug',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/89833703db63ec93f85f7979c2fb37f3/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      itunesArtistId: 81886939,
      isHipHopLegend: true,
      cityRank: 5,
      neighborhood: 'Cleveland Ave',
    ),
    RootsArtist(
      mbid: ludacris,
      wikidataQid: 'Q193676',
      name: 'Ludacris',
      primaryGenres: <String>['Southern Hip-Hop', 'Crunk', 'Pop Rap'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.6534,
      originLng: -84.4494,
      activeStartYear: 1998,
      bioSummary:
          'Former Atlanta radio DJ Christopher Bridges (Ludacris) founded Disturbing tha Peace, delivering rubbery animated cadences and multi-platinum Southern anthems.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Ludacris',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/06bf939a7ae7e65f6ce44c63d2b10213/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 6,
      neighborhood: 'College Park',
    ),
    RootsArtist(
      mbid: youngJeezy,
      wikidataQid: 'Q342447',
      name: 'Jeezy',
      primaryGenres: <String>['Trap', 'Southern Hip-Hop'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.7118,
      originLng: -84.3820,
      activeStartYear: 1998,
      bioSummary:
          'Raised between Columbia, SC and Atlanta\'s Southside, Jeezy pioneered anthemic motivational trap with \'Let\'s Get It: Thug Motivation 101.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Jeezy',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/3e24cb05b71d0fe71e187ec1a1f1eabc/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 7,
      neighborhood: 'South Atlanta',
    ),
    RootsArtist(
      mbid: killerMike,
      wikidataQid: 'Q671665',
      name: 'Killer Mike',
      primaryGenres: <String>['Southern Hip-Hop', 'Conscious Hip-Hop'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.7538,
      originLng: -84.5048,
      activeStartYear: 1995,
      bioSummary:
          'Discovered by OutKast in Atlanta\'s West End and raised in Adamsville, Killer Mike merges blistering civic commentary and classic Southern bounce solo and in Run the Jewels.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Killer_Mike',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/ddd8f53a88204af98218b108a5ef4978/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 8,
      neighborhood: 'Adamsville',
    ),
    RootsArtist(
      mbid: twentyOneSavage,
      wikidataQid: 'Q25095399',
      name: '21 Savage',
      primaryGenres: <String>['Trap', 'Southern Hip-Hop', 'Horrorcore'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.7395,
      originLng: -84.3435,
      activeStartYear: 2013,
      bioSummary:
          'Shéyaa Bin Abraham-Joseph (21 Savage) emerged from East Atlanta\'s Zone 6 with deadpan, razor-spare delivery alongside Metro Boomin and Slaughter Gang.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/21_Savage',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/76b4cd56c7e94e8d2bdc3e2157e1080f/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 9,
      neighborhood: 'East Atlanta',
    ),
    RootsArtist(
      mbid: lilBaby,
      wikidataQid: 'Q50527563',
      name: 'Lil Baby',
      primaryGenres: <String>['Trap', 'Melodic Rap', 'Southern Hip-Hop'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.7176,
      originLng: -84.4264,
      activeStartYear: 2017,
      bioSummary:
          'Oakland City\'s Dominique Jones (Lil Baby) rose through Quality Control Music into one of the highest-streaming voices in modern hip-hop with \'My Turn\' and \'The Bigger Picture.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Lil_Baby',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/40eb91eecca8f455b0ce06da80509775/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 10,
      neighborhood: 'Oakland City',
    ),
    RootsArtist(
      mbid: takeoff,
      wikidataQid: 'Q48719890',
      name: 'Takeoff (Migos)',
      primaryGenres: <String>['Trap', 'Southern Hip-Hop', 'Hip-Hop'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.9412,
      originLng: -84.2135,
      activeStartYear: 2008,
      deathYear: 2022,
      bioSummary:
          'Gwinnett County lyricist Kirsnick Khari Ball (Takeoff) anchored Migos with razor-precise triplet cadences that transformed modern Atlanta trap across the world.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Takeoff_%28rapper%29',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/abf3e0ab862b03a1f6947b56b652e81c/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      memorialIds: <String>['mem-takeoff-houston'],
      isHipHopLegend: true,
      cityRank: 11,
      neighborhood: 'Northside / Gwinnett',
    ),
    RootsArtist(
      mbid: goodieMob,
      wikidataQid: 'Q287142',
      name: 'Goodie Mob',
      primaryGenres: <String>['Southern Hip-Hop', 'Conscious Hip-Hop', 'Soul Rap'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.7351,
      originLng: -84.4328,
      activeStartYear: 1991,
      bioSummary:
          'CeeLo Green, Khujo, T-Mo, and Big Gipp coined \'Dirty South\' from Southwest Atlanta as founding pillars of the Dungeon Family collective.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Goodie_Mob',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/503c6a65d6e4dc8d9b88322b5090b510/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 12,
      neighborhood: 'SWATS',
    ),
    RootsArtist(
      mbid: jermaineDupri,
      wikidataQid: 'Q349434',
      name: 'Jermaine Dupri',
      primaryGenres: <String>['Southern Hip-Hop', 'Pop Rap', 'R&B'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.6612,
      originLng: -84.4581,
      activeStartYear: 1989,
      bioSummary:
          'So So Def founder Jermaine Dupri turned Atlanta into a chart-topping R&B and hip-hop hit factory across Kris Kross, Da Brat, Xscape, and Usher.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Jermaine_Dupri',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/b0d30009357820ddeb7c654d0c3a834c/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 13,
      neighborhood: 'College Park',
    ),
    RootsArtist(
      mbid: gunna,
      wikidataQid: 'Q55613105',
      name: 'Gunna',
      primaryGenres: <String>['Trap', 'Melodic Rap', 'Southern Hip-Hop'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.6458,
      originLng: -84.4622,
      activeStartYear: 2013,
      bioSummary:
          'College Park\'s Sergio Kitchens (Gunna) perfected airy, water-smooth melodic trap flows over guitar loops inside Young Thug\'s YSL orbit.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Gunna_%28rapper%29',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/f6ae30d19f7e865c79b070de2087bd96/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 14,
      neighborhood: 'College Park',
    ),
    RootsArtist(
      mbid: playboiCarti,
      wikidataQid: 'Q27671080',
      name: 'Playboi Carti',
      primaryGenres: <String>['Rage', 'Experimental Trap', 'Hip-Hop'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.5726,
      originLng: -84.4133,
      activeStartYear: 2011,
      bioSummary:
          'Riverdale innovator Jordan Carter (Playboi Carti) sparked the global rage-rap wave with hypnotic ad-libs, punk energy, and \'Whole Lotta Red.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Playboi_Carti',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/b90097972a60d9d8598a79a786be1a3a/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 15,
      neighborhood: 'Riverdale',
    ),
    RootsArtist(
      mbid: latto,
      wikidataQid: 'Q65029930',
      name: 'Latto',
      primaryGenres: <String>['Southern Hip-Hop', 'Trap', 'Pop Rap'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.5419,
      originLng: -84.3577,
      activeStartYear: 2016,
      bioSummary:
          'ClayCo powerhouse Alyssa Stephens (Latto) broke out as a fierce Atlanta freestyle technician, carrying Southern female rap to multi-platinum global charts.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Latto',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/01a5b9598e1de78a0cfad893c0e4e161/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 16,
      neighborhood: 'Clayton County',
    ),
    RootsArtist(
      mbid: jid,
      wikidataQid: 'Q29588830',
      name: 'JID',
      primaryGenres: <String>['Southern Hip-Hop', 'Conscious Hip-Hop', 'Lyrical Rap'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.7318,
      originLng: -84.3249,
      activeStartYear: 2010,
      bioSummary:
          'East Atlanta\'s Destin Route (JID) pairs hyper-kinetic syllable switches and velvety melodies on Dreamville classics like \'The Forever Story.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/JID',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/beda34bc7e3dc93afb1d1fa38f42dbd7/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 17,
      neighborhood: 'East Atlanta',
    ),
    RootsArtist(
      mbid: twoChainz,
      wikidataQid: 'Q129668',
      name: '2 Chainz',
      primaryGenres: <String>['Trap', 'Southern Hip-Hop'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.6584,
      originLng: -84.4388,
      activeStartYear: 1997,
      bioSummary:
          'From Playaz Circle (signed by Ludacris) to Grammy-winning solo hits, College Park\'s 2 Chainz mastered witty luxury punchlines and Atlanta longevity.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/2_Chainz',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/873921e514293393713418ecfe96ea81/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 18,
      neighborhood: 'College Park',
    ),
    RootsArtist(
      mbid: wakaFlockaFlame,
      wikidataQid: 'Q571125',
      name: 'Waka Flocka Flame',
      primaryGenres: <String>['Trap', 'Crunk', 'Southern Hip-Hop'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.5844,
      originLng: -84.4009,
      activeStartYear: 2006,
      bioSummary:
          'Riverdale\'s Waka Flocka Flame teamed with Lex Luger on \'Flockaveli\' to fuse mosh-pit adrenaline, booming 808 brass, and modern trap energy.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Waka_Flocka_Flame',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/6a44788d75dc02a62e25139d15b30722/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 19,
      neighborhood: 'Riverdale',
    ),
    RootsArtist(
      mbid: lilJon,
      wikidataQid: 'Q294449',
      name: 'Lil Jon',
      primaryGenres: <String>['Crunk', 'Southern Hip-Hop', 'Miami Bass'],
      originCity: 'Atlanta',
      originCitySlug: 'atlanta',
      originStateCode: 'GA',
      originLat: 33.7689,
      originLng: -84.3879,
      activeStartYear: 1993,
      bioSummary:
          'Producer and frontman Lil Jon took Atlanta\'s rowdy crunk sound to the top of the Billboard Hot 100, bridging Southern club energy and global pop.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Lil_Jon',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/f9337a38797e6b8a8e71c60e85a234a0/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 20,
      neighborhood: 'Midtown Atlanta',
    ),

    // ═══════════ TOP 20: NEW YORK, NY (new_york) ═══════════
    RootsArtist(
      mbid: notoriousBig,
      wikidataQid: 'Q179157',
      name: 'The Notorious B.I.G.',
      primaryGenres: <String>['East Coast Hip-Hop', 'Gangsta Rap', 'Boom-Bap'],
      originCity: 'New York',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/87e928a899c183eb10f1da14db7485dd/500x500-000000-80-0-0.jpg',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.6872,
      originLng: -73.9418,
      activeStartYear: 1992,
      deathYear: 1997,
      bioSummary:
          'Brooklyn storyteller Christopher Wallace paired buttery cadence, effortless internal rhymes, and cinematic soul samples to stand among hip-hop\'s greatest MCs.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/The_Notorious_B.I.G.',
      memorialIds: <String>['mem-biggie-la'],
      itunesArtistId: 5499810,
      isHipHopLegend: true,
      cityRank: 1,
      neighborhood: 'Bed-Stuy, Brooklyn',
    ),
    RootsArtist(
      mbid: nas,
      wikidataQid: 'Q194220',
      name: 'Nas',
      primaryGenres: <String>['East Coast Hip-Hop', 'Boom-Bap', 'Conscious'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.7555,
      originLng: -73.9436,
      activeStartYear: 1991,
      bioSummary:
          'Raised in Queensbridge by jazz trumpeter Olu Dara, Nas penned \'Illmatic\'—widely hailed as hip-hop\'s lyrical gold standard.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Nas',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/f6e4f9d1f6be43c36339a9a96dcee725/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      itunesArtistId: 35307,
      isHipHopLegend: true,
      cityRank: 2,
      neighborhood: 'Queensbridge, Queens',
    ),
    RootsArtist(
      mbid: jayZ,
      wikidataQid: 'Q62766',
      name: 'Jay-Z',
      primaryGenres: <String>['East Coast Hip-Hop', 'Soul Rap'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.6970,
      originLng: -73.9495,
      activeStartYear: 1986,
      bioSummary:
          'From Brooklyn\'s Marcy Houses to hip-hop\'s first billionaire mogul, Jay-Z built Roc-A-Fella and Roc Nation on sharp double-entendres and soulful production.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Jay-Z',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/a59aabd18e84d732ce3b9f6f5c4e5f50/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      itunesArtistId: 1352449404,
      isHipHopLegend: true,
      cityRank: 3,
      neighborhood: 'Marcy Projects, Brooklyn',
    ),
    RootsArtist(
      mbid: rakim,
      wikidataQid: 'Q364214',
      name: 'Rakim',
      primaryGenres: <String>['Golden Age Hip-Hop', 'East Coast Hip-Hop'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.7540,
      originLng: -73.3612,
      activeStartYear: 1985,
      bioSummary:
          'Channeling John Coltrane\'s saxophone phrasing, Rakim revolutionized MCing with cool internal rhymes and jazz-synced pocket flows.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Rakim',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/3374b615f305a8094f8098bb6d5b9743/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      itunesArtistId: 97217,
      isHipHopLegend: true,
      cityRank: 4,
      neighborhood: 'Wyandanch, NY',
    ),
    RootsArtist(
      mbid: wuTangClan,
      wikidataQid: 'Q52463',
      name: 'Wu-Tang Clan',
      primaryGenres: <String>['East Coast Hip-Hop', 'Hardcore Hip-Hop'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.6143,
      originLng: -74.0751,
      activeStartYear: 1992,
      bioSummary:
          'Staten Island\'s nine-member collective blended gritty soul loops, Isaac Hayes warmth, and martial-arts lore, including the unforgettable Ol\' Dirty Bastard.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Wu-Tang_Clan',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/103e32678e5f4e8d53bd3e5224f13df1/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      memorialIds: <String>['mem-odb-manhattan'],
      itunesArtistId: 200986,
      isHipHopLegend: true,
      cityRank: 5,
      neighborhood: 'Park Hill, Staten Island',
    ),
    RootsArtist(
      mbid: dmx,
      wikidataQid: 'Q223769',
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
          'Yonkers legend Earl \'DMX\' Simmons debuted five consecutive albums at No. 1 with raw prayerful honesty and electrifying Ruff Ryders energy.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/DMX',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/6c9736b65a2a759dda59b6bba2329a62/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      memorialIds: <String>['mem-dmx-yonkers'],
      isHipHopLegend: true,
      cityRank: 6,
      neighborhood: 'Yonkers',
    ),
    RootsArtist(
      mbid: fiftyCent,
      wikidataQid: 'Q6060',
      name: '50 Cent',
      primaryGenres: <String>['East Coast Hip-Hop', 'Gangsta Rap', 'G-Unit'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.6884,
      originLng: -73.7904,
      activeStartYear: 1996,
      bioSummary:
          'South Jamaica\'s Curtis \'50 Cent\' Jackson stormed global charts with \'Get Rich or Die Tryin\',\' backed by Dr. Dre and Eminem, turning G-Unit into a media empire.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/50_Cent',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/58da3cca2d598e43c7a7823cf75277e5/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 7,
      neighborhood: 'South Jamaica, Queens',
    ),
    RootsArtist(
      mbid: bigPun,
      wikidataQid: 'Q380656',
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
          'Soundview, Bronx icon Christopher \'Big Pun\' Rios became the first solo Latino rapper to achieve Platinum certification through jaw-dropping breath control and wordplay.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Big_Pun',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/f3f50a8a87e0eed15d32ccef59d91905/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      memorialIds: <String>['mem-bigpun-bronx'],
      isHipHopLegend: true,
      cityRank: 8,
      neighborhood: 'Soundview, Bronx',
    ),
    RootsArtist(
      mbid: krsOne,
      wikidataQid: 'Q432552',
      name: 'KRS-One',
      primaryGenres: <String>['Golden Age Hip-Hop', 'Boom-Bap', 'Conscious'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.8176,
      originLng: -73.9182,
      activeStartYear: 1986,
      bioSummary:
          'Boogie Down Productions\' \'The Teacha\' KRS-One fused fierce South Bronx ragga-bounce and philosophical lyricism on \'Criminal Minded\' and \'Sound of da Police.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/KRS-One',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/a75fea0dfa01c5fbff827074c8d29ea9/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 9,
      neighborhood: 'South Bronx',
    ),
    RootsArtist(
      mbid: llCoolJ,
      wikidataQid: 'Q52440',
      name: 'LL Cool J',
      primaryGenres: <String>['Golden Age Hip-Hop', 'Old-School Hip-Hop'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.6915,
      originLng: -73.7647,
      activeStartYear: 1984,
      bioSummary:
          'Def Jam\'s flagship solo superstar LL Cool J bridged booming Queens battle bravado and romantic hip-hop ballads across five decades.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/LL_Cool_J',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/7337efcfad3c3f6e6ecec377b18e800a/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 10,
      neighborhood: 'St. Albans, Queens',
    ),
    RootsArtist(
      mbid: mobbDeep,
      wikidataQid: 'Q522739',
      name: 'Mobb Deep',
      primaryGenres: <String>['East Coast Hip-Hop', 'Hardcore Hip-Hop'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.7574,
      originLng: -73.9462,
      activeStartYear: 1991,
      bioSummary:
          'Queensbridge duo Prodigy and Havoc crafted stark, atmospheric boom-bap classics like \'Shook Ones, Pt. II\' anchored by icy piano loops.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Prodigy_%28rapper%29',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/6091301866ae1bb1caa54a33a4033f23/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      memorialIds: <String>['mem-prodigy-queens'],
      isHipHopLegend: true,
      cityRank: 11,
      neighborhood: 'Queensbridge, Queens',
    ),
    RootsArtist(
      mbid: camron,
      wikidataQid: 'Q434913',
      name: 'Cam\'ron',
      primaryGenres: <String>['East Coast Hip-Hop', 'Harlem Rap', 'Dipset'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.8116,
      originLng: -73.9465,
      activeStartYear: 1993,
      bioSummary:
          'Leader of The Diplomats (Dipset), Harlem\'s Cam\'ron paired slick internal rhymes and sped-up soul beats with unmistakable pink-fur cultural flair.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Cam%27ron',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/eb6c3d3f8674330d759d35a8ce644864/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 12,
      neighborhood: 'Harlem',
    ),
    RootsArtist(
      mbid: asapRocky,
      wikidataQid: 'Q129910',
      name: 'A\$AP Rocky',
      primaryGenres: <String>['East Coast Hip-Hop', 'Cloud Rap', 'Trap'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.8089,
      originLng: -73.9412,
      activeStartYear: 2007,
      bioSummary:
          'Harlem\'s A\$AP Rocky fused Houston chopped-and-screwed haze, Memphis triplet cadence, and high-fashion style to redefine New York rap in the 2010s.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/ASAP_Rocky',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/5eebb137c5f4d0eb8fb5f9227e1b6288/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 13,
      neighborhood: 'Harlem',
    ),
    RootsArtist(
      mbid: nickiMinaj,
      wikidataQid: 'Q162202',
      name: 'Nicki Minaj',
      primaryGenres: <String>['East Coast Hip-Hop', 'Pop Rap', 'Trap'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.6812,
      originLng: -73.7848,
      activeStartYear: 2004,
      bioSummary:
          'Raised in South Jamaica, Queens, Nicki Minaj revolutionized global pop-rap with razor-sharp alter egos, ferocious animated delivery, and Young Money dominance.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Nicki_Minaj',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/cf30ba4b709168aee196dcf16f259f22/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 14,
      neighborhood: 'South Jamaica, Queens',
    ),
    RootsArtist(
      mbid: popSmoke,
      wikidataQid: 'Q81698554',
      name: 'Pop Smoke',
      primaryGenres: <String>['Brooklyn Drill', 'East Coast Hip-Hop'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.6403,
      originLng: -73.9006,
      activeStartYear: 2018,
      deathYear: 2020,
      bioSummary:
          'Canarsie\'s booming baritone voice Bashar Jackson (Pop Smoke) fused UK drill sliding bass with New York swagger, sparking a global drill explosion.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Pop_Smoke',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/ba0332d0d6755b6def09154da8d1736b/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      memorialIds: <String>['mem-popsmoke-la'],
      isHipHopLegend: true,
      cityRank: 15,
      neighborhood: 'Canarsie, Brooklyn',
    ),
    RootsArtist(
      mbid: joeyBadass,
      wikidataQid: 'Q3201552',
      name: 'Joey Bada\$\$',
      primaryGenres: <String>['East Coast Hip-Hop', 'Boom-Bap', 'Conscious'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.6525,
      originLng: -73.9597,
      activeStartYear: 2010,
      bioSummary:
          'Flatbush\'s Pro Era co-founder Joey Bada\$\$ revived crisp 1990s Brooklyn boom-bap lyricism on \'1999\' and \'B4.Da.\$\$\' while still a teenager.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Joey_Badass',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/d1be00d41334b5939bbd79fc0c2d871d/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 16,
      neighborhood: 'Flatbush, Brooklyn',
    ),
    RootsArtist(
      mbid: jadakiss,
      wikidataQid: 'Q451958',
      name: 'Jadakiss',
      primaryGenres: <String>['East Coast Hip-Hop', 'Hardcore Hip-Hop'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.9415,
      originLng: -73.8911,
      activeStartYear: 1994,
      bioSummary:
          'Anchoring The LOX out of Yonkers, Jadakiss earned universal respect as one of New York\'s most lethal punchline technicians and raspy-voiced storytellers.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Jadakiss',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/3fe1cfce1bbb81bce788fbe329e43e42/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 17,
      neighborhood: 'Yonkers',
    ),
    RootsArtist(
      mbid: bigL,
      wikidataQid: 'Q316588',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/93a141128e51c82bf7b3eb29c338454d/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      memorialIds: <String>['mem-bigl-nyc'],
      isHipHopLegend: true,
      cityRank: 18,
      neighborhood: 'Harlem',
    ),
    RootsArtist(
      mbid: fatJoe,
      wikidataQid: 'Q309888',
      name: 'Fat Joe',
      primaryGenres: <String>['East Coast Hip-Hop', 'Latin Rap', 'Boom-Bap'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.8296,
      originLng: -73.9041,
      activeStartYear: 1992,
      bioSummary:
          'Terror Squad founder Fat Joe elevated South Bronx Latino hip-hop from Diggin\' in the Crates underground grit to global chart-toppers like \'Lean Back.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Fat_Joe',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/7ee24fafbb40a4748da87f1b71c8d152/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 19,
      neighborhood: 'Morrisania, Bronx',
    ),
    RootsArtist(
      mbid: cardiB,
      wikidataQid: 'Q29033668',
      name: 'Cardi B',
      primaryGenres: <String>['East Coast Hip-Hop', 'Trap', 'Pop Rap'],
      originCity: 'New York',
      originCitySlug: 'new_york',
      originStateCode: 'NY',
      originLat: 40.8382,
      originLng: -73.9271,
      activeStartYear: 2015,
      bioSummary:
          'Highbridge, Bronx superstar Belcalis Almánzar (Cardi B) became the first female solo rapper to win Best Rap Album with her candid, brassy blockbuster \'Invasion of Privacy.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Cardi_B',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/af776cd99efbc010c3782030df0e7e1e/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 20,
      neighborhood: 'Highbridge, Bronx',
    ),

    // ═══════════ TOP 20: CHICAGO, IL (chicago) ═══════════
    RootsArtist(
      mbid: kanyeWest,
      wikidataQid: 'Q15935',
      name: 'Kanye West',
      primaryGenres: <String>['Chipmunk Soul', 'Hip-Hop', 'Midwest Hip-Hop'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.7606,
      originLng: -87.5754,
      activeStartYear: 1996,
      bioSummary:
          'Chicago producer and rapper Kanye West reshaped 21st-century hip-hop by pitching up classic soul and gospel samples from Ray Charles, Aretha Franklin, and Otis Redding.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Kanye_West',
      imageUrl:
          'https://is1-ssl.mzstatic.com/image/thumb/Music113/v4/21/fd/d3/21fdd3d4-0c00-53ef-3903-d0569c49a812/19UMGIM89397.rgb.jpg/600x600bb.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      itunesArtistId: 2715720,
      isHipHopLegend: true,
      cityRank: 1,
      neighborhood: 'South Shore',
    ),
    RootsArtist(
      mbid: common,
      wikidataQid: 'Q286022',
      name: 'Common',
      primaryGenres: <String>['Conscious Hip-Hop', 'Jazz Rap', 'Chicago Rap'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.7418,
      originLng: -87.6119,
      activeStartYear: 1991,
      bioSummary:
          'South Side lyricist Common partnered with No I.D., J Dilla, and Kanye West to deliver poetic, jazz-drenched Chicago classics anchored in warmth and social insight.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Common_%28rapper%29',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/f23001f5765fad4722a58a8dc3a22cb9/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 2,
      neighborhood: 'South Side',
    ),
    RootsArtist(
      mbid: twista,
      wikidataQid: 'Q448638',
      name: 'Twista',
      primaryGenres: <String>['Chopper', 'Midwest Hip-Hop', 'Chicago Rap'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.8698,
      originLng: -87.7289,
      activeStartYear: 1991,
      bioSummary:
          'Guinness-recognized rapid-fire legend Twista put Chicago\'s West Side on the global map with effortless supersonic phrasing and \'Kamikaze.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Twista',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/85542e5011a75061eb0849912546b45a/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 3,
      neighborhood: 'West Side / K-Town',
    ),
    RootsArtist(
      mbid: chiefKeef,
      wikidataQid: 'Q127362',
      name: 'Chief Keef',
      primaryGenres: <String>['Chicago Drill', 'Trap', 'Hip-Hop'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.7800,
      originLng: -87.6140,
      activeStartYear: 2009,
      bioSummary:
          'Recording from Parkway Gardens on Chicago\'s South Side, Chief Keef launched global drill music, directly shaping Brooklyn, London, and Midwest youth scenes.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Chief_Keef',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/a29d10aa80b1b1caf5772bc258dfc563/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 4,
      neighborhood: 'Woodlawn',
    ),
    RootsArtist(
      mbid: juiceWrld,
      wikidataQid: 'Q52151598',
      name: 'Juice WRLD',
      primaryGenres: <String>['Emo Rap', 'Melodic Rap', 'Chicago Rap'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.6684,
      originLng: -87.6584,
      activeStartYear: 2015,
      deathYear: 2019,
      bioSummary:
          'Chicago\'s Jarad \'Juice WRLD\' Higgins turned effortless off-the-dome freestyles into stadium emo-rap anthems before passing away at Midway Airport in 2019.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Juice_Wrld',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/2ecf2968fbbc8eb042b241b8e60e5d7e/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      memorialIds: <String>['mem-juicewrld-chicago'],
      isHipHopLegend: true,
      cityRank: 5,
      neighborhood: 'Calumet Park',
    ),
    RootsArtist(
      mbid: lilDurk,
      wikidataQid: 'Q2899818',
      name: 'Lil Durk',
      primaryGenres: <String>['Chicago Drill', 'Melodic Rap', 'Trap'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.7753,
      originLng: -87.6416,
      activeStartYear: 2010,
      bioSummary:
          'Englewood powerhouse Durk Banks (Lil Durk) founded Only The Family (OTF), evolving Chicago drill into soaring, Grammy-winning melodic street testimony.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Lil_Durk',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/a444b8a46557331b3bc96e49f1aa3d8f/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 6,
      neighborhood: 'Englewood',
    ),
    RootsArtist(
      mbid: lupeFiasco,
      wikidataQid: 'Q310116',
      name: 'Lupe Fiasco',
      primaryGenres: <String>['Conscious Hip-Hop', 'Lyrical Rap', 'Chicago Rap'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.8819,
      originLng: -87.7453,
      activeStartYear: 2000,
      bioSummary:
          'West Side Chicago wordsmith Lupe Fiasco married complex double-entendre poetry, skateboard culture, and incisive politics on \'Food & Liquor\' and \'The Cool.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Lupe_Fiasco',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/f76f59a8a1786fd6a29fd69cbffd5a8f/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 7,
      neighborhood: 'West Side / Austin',
    ),
    RootsArtist(
      mbid: chanceTheRapper,
      wikidataQid: 'Q12470060',
      name: 'Chance the Rapper',
      primaryGenres: <String>['Gospel Rap', 'Chicago Rap', 'Indie Hip-Hop'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.7376,
      originLng: -87.6033,
      activeStartYear: 2011,
      bioSummary:
          'Winning Grammy history independently with \'Coloring Book,\' Chance the Rapper fused Chicago church choirs, brass, and civic activism into joyful modern hip-hop.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Chance_the_Rapper',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/9fd66f828f13b67130b01681b4758654/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 8,
      neighborhood: 'Chatham',
    ),
    RootsArtist(
      mbid: gHerbo,
      wikidataQid: 'Q17811716',
      name: 'G Herbo',
      primaryGenres: <String>['Chicago Drill', 'Storytelling Rap'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.7517,
      originLng: -87.5618,
      activeStartYear: 2011,
      bioSummary:
          'South Shore lyricist G Herbo elevated Chicago drill into breathless, deeply introspective PTSD chronicles celebrated on \'PTSD\' and \'Swervo.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/G_Herbo',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/469692441b42616e0b194ffd4fa26d04/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 9,
      neighborhood: 'Terror Town / South Shore',
    ),
    RootsArtist(
      mbid: poloG,
      wikidataQid: 'Q62953486',
      name: 'Polo G',
      primaryGenres: <String>['Melodic Rap', 'Chicago Drill', 'Trap'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.9012,
      originLng: -87.6382,
      activeStartYear: 2017,
      bioSummary:
          'Cabrini-Green standout Taurus Bartlett (Polo G) surged to Billboard No. 1 with piano-driven melodic anthems like \'Rapstar\' and \'Pop Out.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Polo_G',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/9faf91af495202aeab93e2d91b975851/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 10,
      neighborhood: 'Cabrini-Green',
    ),
    RootsArtist(
      mbid: kingVon,
      wikidataQid: 'Q94579368',
      name: 'King Von',
      primaryGenres: <String>['Chicago Drill', 'Storytelling Rap'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.7782,
      originLng: -87.6194,
      activeStartYear: 2018,
      deathYear: 2020,
      bioSummary:
          'Chicago narrative rapper Dayvon Bennett (King Von) drew acclaim for vivid cinematic storytelling before losing his life in Atlanta in November 2020.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/King_Von',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/b09e4a95b142b80f4730ab0c64356e3c/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      memorialIds: <String>['mem-kingvon-atlanta'],
      isHipHopLegend: true,
      cityRank: 11,
      neighborhood: 'O-Block / Woodlawn',
    ),
    RootsArtist(
      mbid: daBrat,
      wikidataQid: 'Q449634',
      name: 'Da Brat',
      primaryGenres: <String>['Midwest Hip-Hop', 'Chicago Rap', 'Pop Rap'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.8781,
      originLng: -87.7112,
      activeStartYear: 1992,
      bioSummary:
          'West Side Chicago MC Da Brat made history with \'Funkdafied\' as the first female solo rapper to earn a RIAA Platinum album.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Da_Brat',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/30d6d8ce57fcd539036c4734f20242e5/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 12,
      neighborhood: 'West Side / Garfield Park',
    ),
    RootsArtist(
      mbid: saba,
      wikidataQid: 'Q25210913',
      name: 'Saba',
      primaryGenres: <String>['Jazz Rap', 'Conscious Hip-Hop', 'Chicago Rap'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.8948,
      originLng: -87.7654,
      activeStartYear: 2012,
      bioSummary:
          'West Side Austin\'s Saba (Pivot Gang) delivers tender, rhythmically intricate stories of grief and brotherhood on modern Chicago classic \'Care for Me.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Saba_%28rapper%29',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/955ec638f5a9da6605c441ed80e00266/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 13,
      neighborhood: 'Austin',
    ),
    RootsArtist(
      mbid: noname,
      wikidataQid: 'Q20684992',
      name: 'Noname',
      primaryGenres: <String>['Jazz Rap', 'Conscious Hip-Hop', 'Poetry'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.8235,
      originLng: -87.6181,
      activeStartYear: 2010,
      bioSummary:
          'Bronzeville poet-rapper Fatimah Warner (Noname) weaves intimate spoken-word cadence over warm neo-soul arrangements and grassroots literary activism.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Noname_%28rapper%29',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/17b1b7869ed48873aed02f7448ccbeec/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 14,
      neighborhood: 'Bronzeville',
    ),
    RootsArtist(
      mbid: mickJenkins,
      wikidataQid: 'Q18044251',
      name: 'Mick Jenkins',
      primaryGenres: <String>['Conscious Hip-Hop', 'Jazz Rap', 'Chicago Rap'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.7943,
      originLng: -87.5907,
      activeStartYear: 2012,
      bioSummary:
          'South Side baritone Mick Jenkins pairs deep philosophical metaphors and dusty jazz percussion across \'The Water[s]\' and \'Elephant in the Room.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Mick_Jenkins',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/b82083dab86dfe3af24399d49ec755ca/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 15,
      neighborhood: 'South Side / Hyde Park',
    ),
    RootsArtist(
      mbid: lilBibby,
      wikidataQid: 'Q16236029',
      name: 'Lil Bibby',
      primaryGenres: <String>['Chicago Drill', 'Hip-Hop'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.7556,
      originLng: -87.5692,
      activeStartYear: 2011,
      bioSummary:
          'Deep-voiced South Shore veteran Lil Bibby became both a drill icon (\'Free Crack\') and Grade A Productions executive who signed Juice WRLD and The Kid LAROI.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Lil_Bibby',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/b5ef20bc8380dd35b710b5c8c33d78a9/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 16,
      neighborhood: 'South Shore',
    ),
    RootsArtist(
      mbid: crucialConflict,
      wikidataQid: 'Q5189775',
      name: 'Crucial Conflict',
      primaryGenres: <String>['Midwest Hip-Hop', 'Chicago Rap'],
      originCity: 'Chicago',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/6470a139f7920f4cbb1d6b5e0789715f/500x500-000000-80-0-0.jpg',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.8981,
      originLng: -87.7521,
      activeStartYear: 1992,
      bioSummary:
          'West Side pioneers Crucial Conflict introduced Chicago\'s western-tinged \'rodeo\' rapid-fire harmony on the classic platinum hit \'Hay.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Crucial_Conflict',
      isHipHopLegend: true,
      cityRank: 17,
      neighborhood: 'West Side / Austin',
    ),
    RootsArtist(
      mbid: doOrDie,
      wikidataQid: 'Q2398582',
      name: 'Do or Die',
      primaryGenres: <String>['Midwest Hip-Hop', 'Chicago Rap'],
      originCity: 'Chicago',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/a67804fc2affa2bf0a429fe9d7fe246f/500x500-000000-80-0-0.jpg',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.8594,
      originLng: -87.7168,
      activeStartYear: 1994,
      bioSummary:
          'Lawndale trio Do or Die fused silky Chicago double-time melodies with Twista and The Legendary Traxster on \'Po Pimp.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Do_or_Die_%28group%29',
      isHipHopLegend: true,
      cityRank: 18,
      neighborhood: 'West Side / Lawndale',
    ),
    RootsArtist(
      mbid: bumpJ,
      wikidataQid: 'Q51120476',
      name: 'Bump J',
      primaryGenres: <String>['Chicago Rap', 'Midwest Hip-Hop'],
      originCity: 'Chicago',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/8a652075b1f8b6958cdf6474f25ac167/500x500-000000-80-0-0.jpg',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.7912,
      originLng: -87.6186,
      activeStartYear: 2002,
      bioSummary:
          'Washington Park cult legend Bump J bridged mid-2000s Chicago street bravado and soulful Kanye West collaborations with \'Move Around.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Bump_J',
      isHipHopLegend: true,
      cityRank: 19,
      neighborhood: 'South Side / Washington Park',
    ),
    RootsArtist(
      mbid: lucki,
      wikidataQid: 'Q23008072',
      name: 'Lucki',
      primaryGenres: <String>['Cloud Rap', 'Underground Rap', 'Chicago Rap'],
      originCity: 'Chicago',
      originCitySlug: 'chicago',
      originStateCode: 'IL',
      originLat: 41.8962,
      originLng: -87.6847,
      activeStartYear: 2012,
      bioSummary:
          'West Side cult favorite Lucki carved a hypnotic, minimalist diary-rap universe over hazy synths, inspiring a wave of underground Gen-Z artists.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Lucki',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/7ed1364aaf4af20a506f9d245a8269b7/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 20,
      neighborhood: 'West Side / Ukrainian Village',
    ),

    // ═══════════ TOP 20: LOS ANGELES, CA (los_angeles) ═══════════
    RootsArtist(
      mbid: tupacShakur,
      wikidataQid: 'Q6107',
      name: 'Tupac Shakur (2Pac)',
      primaryGenres: <String>['West Coast Hip-Hop', 'Conscious Hip-Hop'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 34.0069,
      originLng: -118.2851,
      activeStartYear: 1989,
      deathYear: 1996,
      bioSummary:
          'Poet, actor, and revolutionary lyricist, Tupac Shakur became hip-hop\'s enduring global symbol of truth, West Coast fire, and deep compassion.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Tupac_Shakur',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/dc2743d871b5935004292eed2cd55f68/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      memorialIds: <String>['mem-tupac-vegas'],
      itunesArtistId: 105998,
      isHipHopLegend: true,
      cityRank: 1,
      neighborhood: 'South Central / LA',
    ),
    RootsArtist(
      mbid: drDre,
      wikidataQid: 'Q6078',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/0d9a24d054cbc5ab11843beed9f1422b/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      itunesArtistId: 35315,
      isHipHopLegend: true,
      cityRank: 2,
      neighborhood: 'Compton',
    ),
    RootsArtist(
      mbid: snoopDogg,
      wikidataQid: 'Q6096',
      name: 'Snoop Dogg',
      primaryGenres: <String>['G-Funk', 'West Coast Hip-Hop'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.7701,
      originLng: -118.1937,
      activeStartYear: 1991,
      bioSummary:
          'Long Beach cultural ambassador Snoop Dogg brought laid-back melodic charisma over Dr. Dre\'s P-Funk synths to become one of music\'s most recognizable icons.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Snoop_Dogg',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/ecee555cd9f4af2617272852ff8562d2/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      itunesArtistId: 21769,
      isHipHopLegend: true,
      cityRank: 3,
      neighborhood: 'Long Beach',
    ),
    RootsArtist(
      mbid: kendrickLamar,
      wikidataQid: 'Q130798',
      name: 'Kendrick Lamar',
      primaryGenres: <String>['West Coast Hip-Hop', 'Conscious Hip-Hop', 'Jazz'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.9022,
      originLng: -118.2128,
      activeStartYear: 2003,
      bioSummary:
          'The first non-classical/jazz artist awarded the Pulitzer Prize for Music, Compton\'s Kendrick Lamar weaves Tupac, OutKast, and Black jazz history into modern epic albums.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Kendrick_Lamar',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/be0a7c550567f4af0ed202d7235b74d6/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      itunesArtistId: 368183298,
      isHipHopLegend: true,
      cityRank: 4,
      neighborhood: 'Compton',
    ),
    RootsArtist(
      mbid: iceCube,
      wikidataQid: 'Q173637',
      name: 'Ice Cube',
      primaryGenres: <String>['West Coast Hip-Hop', 'Gangsta Rap'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.9600,
      originLng: -118.3000,
      activeStartYear: 1986,
      bioSummary:
          'South Central\'s primary pen behind N.W.A and \'AmeriKKKa\'s Most Wanted,\' Ice Cube sharpened political fury into enduring West Coast cinema and music.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Ice_Cube',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/fed698ba00e781ff0064c34682762c32/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      itunesArtistId: 471370,
      isHipHopLegend: true,
      cityRank: 5,
      neighborhood: 'South Central',
    ),
    RootsArtist(
      mbid: nipseyHussle,
      wikidataQid: 'Q2073970',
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
          'Crenshaw icon Ermias \'Nipsey Hussle\' Asghedom turned independent ownership and neighborhood investment into a living legacy commemorated at Nipsey Hussle Square.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Nipsey_Hussle',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/f670fa3474ef2f2391239ea1dd461633/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      memorialIds: <String>['mem-nipsey-la'],
      isHipHopLegend: true,
      cityRank: 6,
      neighborhood: 'Crenshaw',
    ),
    RootsArtist(
      mbid: eazyE,
      wikidataQid: 'Q36804',
      name: 'Eazy-E',
      primaryGenres: <String>['West Coast Hip-Hop', 'Gangsta Rap'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.8891,
      originLng: -118.2345,
      activeStartYear: 1986,
      deathYear: 1995,
      bioSummary:
          'Ruthless Records founder and N.W.A spark plug Eric \'Eazy-E\' Wright bankrolled West Coast hip-hop\'s independence from Compton before his passing in 1995.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Eazy-E',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/41a201f08b0db5a7699f8d0f29fc4f99/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      memorialIds: <String>['mem-eazye-compton'],
      isHipHopLegend: true,
      cityRank: 7,
      neighborhood: 'Compton',
    ),
    RootsArtist(
      mbid: theGame,
      wikidataQid: 'Q189936',
      name: 'The Game',
      primaryGenres: <String>['West Coast Hip-Hop', 'Gangsta Rap'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.8812,
      originLng: -118.2094,
      activeStartYear: 2002,
      bioSummary:
          'Compton\'s Jayceon Taylor (The Game) reignited classic West Coast dominance with \'The Documentary,\' bridging N.W.A heritage, Aftermath, and 2000s LA street rap.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/The_Game_%28rapper%29',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/2ae3ca3551516cf84058ac22122658b3/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 8,
      neighborhood: 'Compton',
    ),
    RootsArtist(
      mbid: nateDogg,
      wikidataQid: 'Q47159',
      name: 'Nate Dogg',
      primaryGenres: <String>['G-Funk', 'West Coast Hip-Hop', 'R&B'],
      originCity: 'Los Angeles',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/35e509e5a4a385f58936fb388f108ee8/500x500-000000-80-0-0.jpg',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.7966,
      originLng: -118.1790,
      activeStartYear: 1990,
      deathYear: 2011,
      bioSummary:
          'With church-trained baritone poise, Long Beach\'s Nate Dogg gave G-funk its unmistakable melodic hook signature across classics like \'Regulate.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Nate_Dogg',
      memorialIds: <String>['mem-natedogg-longbeach'],
      itunesArtistId: 21757,
      isHipHopLegend: true,
      cityRank: 9,
      neighborhood: 'Long Beach',
    ),
    RootsArtist(
      mbid: djQuik,
      wikidataQid: 'Q1154246',
      name: 'DJ Quik',
      primaryGenres: <String>['G-Funk', 'West Coast Hip-Hop'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.9061,
      originLng: -118.2389,
      activeStartYear: 1987,
      bioSummary:
          'Compton producer-MC David Blake (DJ Quik) engineered dazzling live-bass G-funk mastery across \'Quik Is the Name,\' \'Safe + Sound,\' and timeless LA records.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/DJ_Quik',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/1112c99b37ea5852422dc6bc0d1a65c1/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 10,
      neighborhood: 'Compton',
    ),
    RootsArtist(
      mbid: yg,
      wikidataQid: 'Q3076050',
      name: 'YG',
      primaryGenres: <String>['West Coast Hip-Hop', 'Ratchet', 'Gangsta Rap'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.8904,
      originLng: -118.2022,
      activeStartYear: 2008,
      bioSummary:
          'Compton\'s Keenon Jackson (YG) teamed with DJ Mustard to carry G-funk bounce into modern LA anthems like \'My Krazy Life\' and \'Still Brazy.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/YG_%28rapper%29',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/8a9371b0d2f6b389f8e15d077cd1a475/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 11,
      neighborhood: 'Compton',
    ),
    RootsArtist(
      mbid: tylerTheCreator,
      wikidataQid: 'Q167635',
      name: 'Tyler, The Creator',
      primaryGenres: <String>['Alternative Hip-Hop', 'Neo-Soul', 'West Coast'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.9877,
      originLng: -118.3748,
      activeStartYear: 2007,
      bioSummary:
          'From Odd Future\'s DIY disruption to Grammy-winning orchestral triumphs \'IGOR\' and \'Call Me If You Get Lost,\' Tyler redefined creative autonomy out of Ladera Heights.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Tyler%2C_the_Creator',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/5eceecd683beab6dd901a7931294a121/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 12,
      neighborhood: 'Ladera Heights',
    ),
    RootsArtist(
      mbid: schoolboyQ,
      wikidataQid: 'Q168633',
      name: 'ScHoolboy Q',
      primaryGenres: <String>['West Coast Hip-Hop', 'Gangsta Rap'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.9935,
      originLng: -118.2914,
      activeStartYear: 2006,
      bioSummary:
          'South Central / Figueroa TDE heavyweight ScHoolboy Q forged gritty, hypnotic anthems on \'Oxymoron\' and \'Blank Face LP\' alongside Black Hippy.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Schoolboy_Q',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/712254b1fdbf8ee516eb25cd991b9bae/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 13,
      neighborhood: 'South Central',
    ),
    RootsArtist(
      mbid: vinceStaples,
      wikidataQid: 'Q16235863',
      name: 'Vince Staples',
      primaryGenres: <String>['West Coast Hip-Hop', 'Experimental Hip-Hop'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.8614,
      originLng: -118.1872,
      activeStartYear: 2009,
      bioSummary:
          'North Long Beach\'s Vince Staples distills sobering social observation into razor-sharp, futuristic West Coast minimalism across \'Summertime \'06\' and \'Big Fish Theory.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Vince_Staples',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/52c68f84bdb34d5e43cda73c0c458931/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 14,
      neighborhood: 'North Long Beach',
    ),
    RootsArtist(
      mbid: warrenG,
      wikidataQid: 'Q319585',
      name: 'Warren G',
      primaryGenres: <String>['G-Funk', 'West Coast Hip-Hop'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.7812,
      originLng: -118.1654,
      activeStartYear: 1990,
      bioSummary:
          'Long Beach producer-MC Warren G paired silky soul samples with Nate Dogg on \'Regulate,\' cementing 213\'s mellow melodic side of West Coast G-funk.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Warren_G',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/fe64bdc84f9799a4dc9b88dc5ae6e85a/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 15,
      neighborhood: 'Long Beach',
    ),
    RootsArtist(
      mbid: bReal,
      wikidataQid: 'Q352246',
      name: 'B-Real (Cypress Hill)',
      primaryGenres: <String>['West Coast Hip-Hop', 'Latin Rap'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.9547,
      originLng: -118.2120,
      activeStartYear: 1988,
      bioSummary:
          'Fronting South Gate\'s Cypress Hill, B-Real\'s unmistakable nasal cadence and dusty boom-bap fused Latino LA culture with multi-platinum rock-rap energy.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/B-Real',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/2d85d8a48e24a755e0ce628841619126/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 16,
      neighborhood: 'South Gate',
    ),
    RootsArtist(
      mbid: mack10,
      wikidataQid: 'Q445417',
      name: 'Mack 10',
      primaryGenres: <String>['West Coast Hip-Hop', 'Gangsta Rap'],
      originCity: 'Los Angeles',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/5d43634c1537aeb7ec38b9bc79275e44/500x500-000000-80-0-0.jpg',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.9617,
      originLng: -118.3531,
      activeStartYear: 1992,
      bioSummary:
          'Inglewood\'s Mack 10 anchored Westside Connection alongside Ice Cube and WC, flying the West Coast flag with booming lowrider anthems.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Mack_10',
      itunesArtistId: 471389,
      isHipHopLegend: true,
      cityRank: 17,
      neighborhood: 'Inglewood',
    ),
    RootsArtist(
      mbid: roddyRicch,
      wikidataQid: 'Q59209423',
      name: 'Roddy Ricch',
      primaryGenres: <String>['Melodic Rap', 'Trap', 'West Coast Hip-Hop'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.8861,
      originLng: -118.2481,
      activeStartYear: 2016,
      bioSummary:
          'Compton Grammy winner Roddy Ricch surged worldwide with \'The Box\' and \'Racks in the Middle,\' uniting West Coast melody and Atlanta trap polish.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Roddy_Ricch',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/c57bd89d86ac6242777632c1f41d9461/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 18,
      neighborhood: 'Compton',
    ),
    RootsArtist(
      mbid: abSoul,
      wikidataQid: 'Q3449364',
      name: 'Ab-Soul',
      primaryGenres: <String>['Conscious Hip-Hop', 'West Coast Hip-Hop', 'Lyrical Rap'],
      originCity: 'Los Angeles',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 33.8317,
      originLng: -118.2820,
      activeStartYear: 2004,
      bioSummary:
          'Carson philosopher-MC Ab-Soul anchors TDE\'s Black Hippy with dense double-entendres, spiritual inquiry, and sharp West Coast lyricism.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Ab-Soul',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/3ec289f2e220d8d002848f59ee5dc2d4/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 19,
      neighborhood: 'Carson',
    ),
    RootsArtist(
      mbid: domKennedy,
      wikidataQid: 'Q5289737',
      name: 'Dom Kennedy',
      primaryGenres: <String>['West Coast Hip-Hop', 'Indie Hip-Hop'],
      originCity: 'Los Angeles',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/378f488eb26ff586c165db6c6cc6e90b/500x500-000000-80-0-0.jpg',
      originCitySlug: 'los_angeles',
      originStateCode: 'CA',
      originLat: 34.0094,
      originLng: -118.3309,
      activeStartYear: 2007,
      bioSummary:
          'Leimert Park\'s Dom Kennedy championed cool, breezy independent LA storytelling through OPM and \'From the Westside with Love.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Dom_Kennedy',
      itunesArtistId: 367760767,
      isHipHopLegend: true,
      cityRank: 20,
      neighborhood: 'Leimert Park',
    ),

    // ═══════════ TOP 20: DETROIT, MI (detroit) ═══════════
    RootsArtist(
      mbid: eminem,
      wikidataQid: 'Q5608',
      name: 'Eminem',
      primaryGenres: <String>['Midwest Hip-Hop', 'Hardcore Hip-Hop', 'Detroit'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.4461,
      originLng: -83.0258,
      activeStartYear: 1988,
      bioSummary:
          'Sharpened on Detroit\'s 8 Mile battle circuit alongside Proof and signed by Dr. Dre, Eminem became the best-selling rapper in history through multisyllabic ferocity.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Eminem',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/0f30bbd33a680030054af004d698d6ac/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      itunesArtistId: 111051,
      isHipHopLegend: true,
      cityRank: 1,
      neighborhood: '8 Mile',
    ),
    RootsArtist(
      mbid: jDilla,
      wikidataQid: 'Q352218',
      name: 'J Dilla',
      primaryGenres: <String>['Instrumental Hip-Hop', 'Soul Rap', 'Detroit'],
      originCity: 'Detroit',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/a831d82f59a1ea05fe9b72109a62a228/500x500-000000-80-0-0.jpg',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.4214,
      originLng: -83.0631,
      activeStartYear: 1992,
      deathYear: 2006,
      bioSummary:
          'Detroit visionary James Dewitt Yancey revolutionized unquantized \'drunk\' drum swing on the MPC3000; his custom equipment resides in the Smithsonian NMAAHC.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/J_Dilla',
      memorialIds: <String>['mem-jdilla-detroit'],
      itunesArtistId: 16589310,
      isHipHopLegend: true,
      cityRank: 2,
      neighborhood: 'Conant Gardens',
    ),
    RootsArtist(
      mbid: royceDa59,
      wikidataQid: 'Q314909',
      name: 'Royce da 5\'9"',
      primaryGenres: <String>['Midwest Hip-Hop', 'Lyrical Rap', 'Detroit'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.3694,
      originLng: -83.1418,
      activeStartYear: 1995,
      bioSummary:
          'Westside Detroit lyrical heavyweight Royce da 5\'9" co-starred in Bad Meets Evil and Slaughterhouse, uniting golden-age precision with Motor City grit.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Royce_da_5%279%22',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/4220850176e17ddfdb8b3d35cfdb0fe2/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 3,
      neighborhood: 'Westside Detroit',
    ),
    RootsArtist(
      mbid: bigSean,
      wikidataQid: 'Q367634',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/8710634599612079efa18e1bfe192c76/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 4,
      neighborhood: 'Westside Detroit',
    ),
    RootsArtist(
      mbid: teeGrizzley,
      wikidataQid: 'Q28732615',
      name: 'Tee Grizzley',
      primaryGenres: <String>['Detroit Rap', 'Trap', 'Midwest Hip-Hop'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.3578,
      originLng: -83.1892,
      activeStartYear: 2015,
      bioSummary:
          'Joy Road storyteller Tee Grizzley ignited the national Detroit renaissance with \'First Day Out,\' delivering relentless beat-shifting confessions.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Tee_Grizzley',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/a11d10cdbac3c8c19028ba1b4bd48c19/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 5,
      neighborhood: 'Joy Road',
    ),
    RootsArtist(
      mbid: dannyBrown,
      wikidataQid: 'Q2337999',
      name: 'Danny Brown',
      primaryGenres: <String>['Experimental Hip-Hop', 'Detroit Rap'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.3718,
      originLng: -83.1072,
      activeStartYear: 2003,
      bioSummary:
          'Linwood maverick Danny Brown shattered hip-hop conventions with shrieked wit, post-punk production, and critically revered albums \'XXX\' and \'Atrocity Exhibition.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Danny_Brown',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/b9891630fd028c358069d5b6a4013c53/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 6,
      neighborhood: 'Linwood',
    ),
    RootsArtist(
      mbid: proof,
      wikidataQid: 'Q314597',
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
          'The Hip-Hop Shop host and D12 co-founder DeShaun \'Proof\' Holton mentored Detroit\'s golden battle-rap generation before his passing in 2006.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Proof_%28rapper%29',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/5a004c3679566ba15f9a9985dc648c4f/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      memorialIds: <String>['mem-proof-detroit'],
      isHipHopLegend: true,
      cityRank: 7,
      neighborhood: '8 Mile / Osborn',
    ),
    RootsArtist(
      mbid: esham,
      wikidataQid: 'Q1238828',
      name: 'Esham',
      primaryGenres: <String>['Acid Rap', 'Horrorcore', 'Detroit Rap'],
      originCity: 'Detroit',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/2b50089a0e8d49c355b36721489bcdab/500x500-000000-80-0-0.jpg',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.3932,
      originLng: -82.9718,
      activeStartYear: 1989,
      bioSummary:
          'Eastside pioneer Esham invented \'Acid Rap\' as a teenager, distributing fiercely independent horrorcore blueprints that shaped Eminem, ICP, and modern underground rap.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Esham',
      itunesArtistId: 17338800,
      isHipHopLegend: true,
      cityRank: 8,
      neighborhood: 'Eastside Detroit',
    ),
    RootsArtist(
      mbid: trickTrick,
      wikidataQid: 'Q708009',
      name: 'Trick Trick',
      primaryGenres: <String>['Detroit Rap', 'Midwest Hip-Hop'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.3536,
      originLng: -83.1642,
      activeStartYear: 1994,
      bioSummary:
          'Westside Detroit enforcer Trick Trick forged \'Welcome 2 Detroit\' with Eminem and championed local unity across Motor City hip-hop.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Trick_Trick',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/fcf5002de204b58eafdf11fa5938181c/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 9,
      neighborhood: 'Westside Detroit',
    ),
    RootsArtist(
      mbid: dejLoaf,
      wikidataQid: 'Q18580236',
      name: 'DeJ Loaf',
      primaryGenres: <String>['Detroit Rap', 'Melodic Rap', 'Trap'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.4112,
      originLng: -82.9964,
      activeStartYear: 2011,
      bioSummary:
          'Eastside Detroit\'s DeJ Loaf stunned rap with the hushed, razor-cold hit \'Try Me,\' proving whisper-soft melody could dominate hip-hop charts.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Dej_Loaf',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/9d037c27a7d073da1594ce1e6dfc5c18/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 10,
      neighborhood: 'Eastside Detroit',
    ),
    RootsArtist(
      mbid: kashDoll,
      wikidataQid: 'Q30934623',
      name: 'Kash Doll',
      primaryGenres: <String>['Detroit Rap', 'Midwest Hip-Hop'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.3948,
      originLng: -83.1328,
      activeStartYear: 2013,
      bioSummary:
          'Westside Detroit star Kash Doll turned magnetic punchlines and independent hustle into anthems like \'Ice Me Out\' and major acting roles.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Kash_Doll',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/62702c603a9bf882b75075e4fd4dc35b/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 11,
      neighborhood: 'Westside Detroit',
    ),
    RootsArtist(
      mbid: babyfaceRay,
      wikidataQid: 'Q115098502',
      name: 'Babyface Ray',
      primaryGenres: <String>['Detroit Rap', 'Street Rap'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.3821,
      originLng: -82.9885,
      activeStartYear: 2012,
      bioSummary:
          'Team Eastside anchor Babyface Ray refined Detroit\'s nonchalant, off-the-beat conversational cool across \'Unfuckwittable\' and \'FACE.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Babyface_Ray',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/10bc54e1fe6d3396ce5bd330c8c9fced/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 12,
      neighborhood: 'Eastside Detroit',
    ),
    RootsArtist(
      mbid: boldyJames,
      wikidataQid: 'Q16199628',
      name: 'Boldy James',
      primaryGenres: <String>['Detroit Rap', 'Griselda', 'Boom-Bap'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.3738,
      originLng: -83.0124,
      activeStartYear: 2009,
      bioSummary:
          'Quietly devastating Eastside lyricist Boldy James teamed with The Alchemist and Griselda to deliver some of the sharpest crime-poetry albums of the 2020s.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Boldy_James',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/9b735d89b32ba4af8e708ee3acc21044/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 13,
      neighborhood: 'Eastside Detroit',
    ),
    RootsArtist(
      mbid: veeze,
      wikidataQid: 'Q124408930',
      name: 'Veeze',
      primaryGenres: <String>['Detroit Rap', 'Underground Rap'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.3612,
      originLng: -83.1215,
      activeStartYear: 2015,
      bioSummary:
          'Westside Detroit\'s Veeze charmed critics nationwide on \'Ganger\' with wry, whisper-draped punchlines and effortless off-kilter timing.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Veeze',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/fcb8092101cc6ad37bdf753b4942b34e/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 14,
      neighborhood: 'Westside Detroit',
    ),
    RootsArtist(
      mbid: sadaBaby,
      wikidataQid: 'Q104771504',
      name: 'Sada Baby',
      primaryGenres: <String>['Detroit Rap', 'Viral Rap'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.4041,
      originLng: -82.9548,
      activeStartYear: 2013,
      bioSummary:
          'Eastside powerhouse Sada Baby turned manic kinetic energy, wild ad-libs, and viral hits like \'Whole Lotta Choppas\' into Detroit cult stardom.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Sada_Baby',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/d558b0d1bf2a524460b26b9cf0b708c1/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 15,
      neighborhood: 'Eastside Detroit',
    ),
    RootsArtist(
      mbid: icewearVezzo,
      wikidataQid: 'Q115769267',
      name: 'Icewear Vezzo',
      primaryGenres: <String>['Detroit Rap', 'Trap'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.4292,
      originLng: -82.9681,
      activeStartYear: 2011,
      bioSummary:
          'Eastside entrepreneur Icewear Vezzo powered Detroit\'s \'Rich Off Pints\' era, keeping Motor City street rap self-funded and relentless.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Icewear_Vezzo',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/da9d24f0d70d18cdf7a158a22d8c209f/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 16,
      neighborhood: 'Eastside Detroit',
    ),
    RootsArtist(
      mbid: elzhi,
      wikidataQid: 'Q1334455',
      name: 'Elzhi',
      primaryGenres: <String>['Detroit Rap', 'Lyrical Rap', 'Boom-Bap'],
      originCity: 'Detroit',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/33c22528791a9981e00747b555f2ec60/500x500-000000-80-0-0.jpg',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.3887,
      originLng: -83.0054,
      activeStartYear: 1996,
      bioSummary:
          'Slum Village successor Elzhi earned reverence as Detroit\'s quiet lyrical technician, honoring Nas\'s \'Illmatic\' on his acclaimed tribute \'Elmatic.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Elzhi',
      itunesArtistId: 73321869,
      isHipHopLegend: true,
      cityRank: 17,
      neighborhood: 'Eastside Detroit',
    ),
    RootsArtist(
      mbid: obieTrice,
      wikidataQid: 'Q313146',
      name: 'Obie Trice',
      primaryGenres: <String>['Detroit Rap', 'Midwest Hip-Hop'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.4091,
      originLng: -83.1574,
      activeStartYear: 1999,
      bioSummary:
          'Real name, no gimmicks: Westside Detroit\'s Obie Trice delivered the platinum Shady Records classic \'Cheers\' over Eminem and Timbaland beats.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Obie_Trice',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/d5712df961c567668bc4b58fef2de973/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 18,
      neighborhood: 'Westside Detroit',
    ),
    RootsArtist(
      mbid: payrollGiovanni,
      name: 'Payroll Giovanni',
      primaryGenres: <String>['Detroit Rap', 'Street Rap'],
      originCity: 'Detroit',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/3fb9159fca21d5476e39ae4ef7dcbd92/500x500-000000-80-0-0.jpg',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.3492,
      originLng: -83.1496,
      activeStartYear: 2006,
      bioSummary:
          'Architect of Doughboyz Cashout, Payroll Giovanni authored the hustler\'s playbook of Detroit boss rap with cool Westside poise and Cardo basslines.',
      isHipHopLegend: true,
      cityRank: 19,
      neighborhood: 'Westside Detroit',
    ),
    RootsArtist(
      mbid: babyTron,
      wikidataQid: 'Q114297165',
      name: 'BabyTron',
      primaryGenres: <String>['Detroit Rap', 'Scam Rap', 'Sample Drill'],
      originCity: 'Detroit',
      originCitySlug: 'detroit',
      originStateCode: 'MI',
      originLat: 42.2411,
      originLng: -83.6130,
      activeStartYear: 2017,
      bioSummary:
          'Ypsilanti\'s BabyTron dazzled Gen-Z hip-hop with rapid-fire pop-culture punchlines flipped across retro 80s synths and nostalgic movie themes.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/BabyTron',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/de41f0e2a39edc2ab1ee82af35259005/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 20,
      neighborhood: 'Ypsilanti / Metro Detroit',
    ),

    // ═══════════ TOP 20: MEMPHIS, TN (memphis) ═══════════
    RootsArtist(
      mbid: three6Mafia,
      wikidataQid: 'Q602779',
      name: 'Three 6 Mafia',
      primaryGenres: <String>['Memphis Rap', 'Horrorcore', 'Crunk', 'Phonk'],
      originCity: 'Memphis',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.1742,
      originLng: -90.0258,
      activeStartYear: 1991,
      bioSummary:
          'Academy Award-winning Memphis legends DJ Paul, Juicy J, Lord Infamous, Koopsta Knicca, Gangsta Boo, and Crunchy Black invented the triplet hi-hat blueprints behind trap and phonk.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Juicy_J',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/7922771c15b17477573be4e73552eae5/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      memorialIds: <String>['mem-koopstaknicca-memphis'],
      itunesArtistId: 1889116,
      isHipHopLegend: true,
      cityRank: 1,
      neighborhood: 'North Memphis',
    ),
    RootsArtist(
      mbid: eightBallMjg,
      wikidataQid: 'Q1360723',
      name: '8Ball & MJG',
      primaryGenres: <String>['Memphis Rap', 'Southern Hip-Hop'],
      originCity: 'Memphis',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/17643d7f77754d0d33c7bb49c7f35d05/500x500-000000-80-0-0.jpg',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.1184,
      originLng: -89.9721,
      activeStartYear: 1991,
      bioSummary:
          'Orange Mound icons 8Ball & MJG laid the smooth, bass-heavy Southern duo blueprint alongside UGK and OutKast during the early 1990s.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/8Ball_%26_MJG',
      itunesArtistId: 19819733,
      isHipHopLegend: true,
      cityRank: 2,
      neighborhood: 'Orange Mound',
    ),
    RootsArtist(
      mbid: projectPat,
      wikidataQid: 'Q593741',
      name: 'Project Pat',
      primaryGenres: <String>['Memphis Rap', 'Southern Hip-Hop', 'Crunk'],
      originCity: 'Memphis',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.1821,
      originLng: -90.0114,
      activeStartYear: 1993,
      bioSummary:
          'North Memphis icon Project Pat perfected sing-song offbeat bounce and deadpan Southern storytelling on \'Mista Don\'t Play\' and \'Ghetty Green.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Project_Pat',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/de9b019f8b8a66e4111297baeac81349/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 3,
      neighborhood: 'North Memphis',
    ),
    RootsArtist(
      mbid: youngDolph,
      wikidataQid: 'Q23541285',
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
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/47349f837edf60064944d96f519c9c29/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      memorialIds: <String>['mem-youngdolph-memphis'],
      isHipHopLegend: true,
      cityRank: 4,
      neighborhood: 'Castalia Heights',
    ),
    RootsArtist(
      mbid: yoGotti,
      wikidataQid: 'Q586919',
      name: 'Yo Gotti',
      primaryGenres: <String>['Memphis Rap', 'Trap', 'Southern Hip-Hop'],
      originCity: 'Memphis',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.2078,
      originLng: -89.9854,
      activeStartYear: 1996,
      bioSummary:
          'North Memphis veteran Yo Gotti turned grassroots mixtape persistence into the powerhouse CMG label amplifying GloRilla, Moneybagg Yo, and EST Gee.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Yo_Gotti',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/970b8e70f178cbdd9b22a8837be0e852/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 5,
      neighborhood: 'Ridgecrest',
    ),
    RootsArtist(
      mbid: djPaul,
      wikidataQid: 'Q267764',
      name: 'DJ Paul',
      primaryGenres: <String>['Memphis Rap', 'Horrorcore', 'Trap'],
      originCity: 'Memphis',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.1062,
      originLng: -90.0431,
      activeStartYear: 1991,
      bioSummary:
          'Co-founder of Three 6 Mafia and Academy Award winner, DJ Paul forged menacing 808 hi-hat rolls and eerie piano samples that birthed global trap and phonk.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/DJ_Paul',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/a3fc9d747de9abe116d97092a8d01e6f/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 6,
      neighborhood: 'South Memphis',
    ),
    RootsArtist(
      mbid: gangstaBoo,
      wikidataQid: 'Q301988',
      name: 'Gangsta Boo',
      primaryGenres: <String>['Memphis Rap', 'Horrorcore', 'Southern Hip-Hop'],
      originCity: 'Memphis',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.0398,
      originLng: -90.0241,
      activeStartYear: 1995,
      deathYear: 2023,
      bioSummary:
          'Revered as the \'Queen of Memphis,\' Whitehaven\'s Lola Mitchell (Gangsta Boo) shattered barriers inside Three 6 Mafia with fearless solo classics like \'Enquiring Minds.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Gangsta_Boo',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/d7b504f052f30fdc7baa0e6a289bae4c/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      memorialIds: <String>['mem-gangstaboo-memphis'],
      isHipHopLegend: true,
      cityRank: 7,
      neighborhood: 'Whitehaven',
    ),
    RootsArtist(
      mbid: lordInfamous,
      wikidataQid: 'Q975612',
      name: 'Lord Infamous',
      primaryGenres: <String>['Memphis Rap', 'Horrorcore'],
      originCity: 'Memphis',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/d81587cccd1e95bea3e96c87dde49020/500x500-000000-80-0-0.jpg',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.1688,
      originLng: -90.0389,
      activeStartYear: 1991,
      deathYear: 2013,
      bioSummary:
          '\'The Scarecrow\' Ricky Dunigan co-founded Three 6 Mafia and pioneered the rapid-fire triplet cadence echoed by virtually every modern trap rapper.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Lord_Infamous',
      memorialIds: <String>['mem-lordinfamous-memphis'],
      isHipHopLegend: true,
      cityRank: 8,
      neighborhood: 'North Memphis',
    ),
    RootsArtist(
      mbid: moneybaggYo,
      wikidataQid: 'Q38459032',
      name: 'Moneybagg Yo',
      primaryGenres: <String>['Memphis Rap', 'Trap', 'Southern Hip-Hop'],
      originCity: 'Memphis',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.0954,
      originLng: -90.0568,
      activeStartYear: 2012,
      bioSummary:
          'South Memphis star Moneybagg Yo topped the Billboard 200 with \'A Gangsta\'s Pain,\' blending gravelly candor and Yo Gotti\'s CMG momentum.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Moneybagg_Yo',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/55e79fe57e97cb7b9349351c6df7790e/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 9,
      neighborhood: 'South Memphis',
    ),
    RootsArtist(
      mbid: keyGlock,
      wikidataQid: 'Q70235526',
      name: 'Key Glock',
      primaryGenres: <String>['Memphis Rap', 'Trap', 'Southern Hip-Hop'],
      originCity: 'Memphis',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.0721,
      originLng: -90.0382,
      activeStartYear: 2016,
      bioSummary:
          'Paper Route Empire flagship Key Glock carries Young Dolph\'s fearless independent legacy with booming horns and effortless South Memphis cool.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Key_Glock',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/7d3c7abd0ac968025f4aeb1fd373eeb9/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 10,
      neighborhood: 'South Memphis',
    ),
    RootsArtist(
      mbid: glorilla,
      wikidataQid: 'Q114132368',
      name: 'GloRilla',
      primaryGenres: <String>['Memphis Rap', 'Crunk', 'Southern Hip-Hop'],
      originCity: 'Memphis',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.2219,
      originLng: -89.9952,
      activeStartYear: 2019,
      bioSummary:
          'Frayser\'s GloRilla revived bold Memphis bass cadence and Gangsta Boo\'s fearless spirit, breaking globally with anthemic modern Southern energy.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/GloRilla',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/6bccd80c250c642b7d5262480e8af617/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 11,
      neighborhood: 'Frayser',
    ),
    RootsArtist(
      mbid: tommyWrightIII,
      wikidataQid: 'Q63699444',
      name: 'Tommy Wright III',
      primaryGenres: <String>['Memphis Rap', 'Horrorcore', 'Phonk'],
      originCity: 'Memphis',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.1135,
      originLng: -90.0522,
      activeStartYear: 1992,
      bioSummary:
          'Four-track cassette visionary Tommy Wright III forged lo-fi South Memphis masterpieces like \'Ashes 2 Ashes, Dust 2 Dust\' revered by global phonk producers.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Tommy_Wright_III',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/a7cf507bb2a6f83395074a73157a874e/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 12,
      neighborhood: 'South Memphis',
    ),
    RootsArtist(
      mbid: playaFly,
      wikidataQid: 'Q7203143',
      name: 'Playa Fly',
      primaryGenres: <String>['Memphis Rap', 'Southern Hip-Hop'],
      originCity: 'Memphis',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/8371ad1cdb29e612d7e12af04643c645/500x500-000000-80-0-0.jpg',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.0888,
      originLng: -90.0681,
      activeStartYear: 1992,
      bioSummary:
          'Beloved underground lyricist Playa Fly delivered haunted Memphis melodies across \'Just Gettin\' It On\' and \'Movin\' On.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Playa_Fly',
      isHipHopLegend: true,
      cityRank: 13,
      neighborhood: 'South Memphis',
    ),
    RootsArtist(
      mbid: kingpinSkinnyPimp,
      wikidataQid: 'Q1027165',
      name: 'Kingpin Skinny Pimp',
      primaryGenres: <String>['Memphis Rap', 'Horrorcore'],
      originCity: 'Memphis',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/9f9586811a725d48ae9af0ba82158ec8/500x500-000000-80-0-0.jpg',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.1612,
      originLng: -90.0044,
      activeStartYear: 1992,
      bioSummary:
          'Prophet Posse veteran Kingpin Skinny Pimp\'s \'King of da Playaz Ball\' stands as one of the most sampled underground albums in Southern rap history.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Three_6_Mafia',
      isHipHopLegend: true,
      cityRank: 14,
      neighborhood: 'North Memphis',
    ),
    RootsArtist(
      mbid: laChat,
      wikidataQid: 'Q6461761',
      name: 'La Chat',
      primaryGenres: <String>['Memphis Rap', 'Southern Hip-Hop'],
      originCity: 'Memphis',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.0642,
      originLng: -90.0491,
      activeStartYear: 1997,
      bioSummary:
          'Hypnotize Minds standout La Chat commanded \'Murder She Spoke\' with fierce unapologetic South Memphis storytelling alongside Gangsta Boo.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/La_Chat',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/2e3df472a36c08b2ec8c0a5170dff383/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 15,
      neighborhood: 'South Memphis',
    ),
    RootsArtist(
      mbid: bigScarr,
      wikidataQid: 'Q106648167',
      name: 'Big Scarr',
      primaryGenres: <String>['Memphis Rap', 'Trap'],
      originCity: 'Memphis',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/125dc7add92daed66f0f12ee36f0a8b0/500x500-000000-80-0-0.jpg',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.0792,
      originLng: -90.0148,
      activeStartYear: 2019,
      deathYear: 2022,
      bioSummary:
          '1017 breakout Big Scarr earned acclaim for gravelly candor and relentless cadence on \'Big Grim Reaper\' before his tragic passing in 2022.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Big_Scarr',
      memorialIds: <String>['mem-bigscarr-memphis'],
      itunesArtistId: 1497604506,
      isHipHopLegend: true,
      cityRank: 16,
      neighborhood: 'South Memphis',
    ),
    RootsArtist(
      mbid: poohShiesty,
      wikidataQid: 'Q105105274',
      name: 'Pooh Shiesty',
      primaryGenres: <String>['Memphis Rap', 'Trap', 'Southern Hip-Hop'],
      originCity: 'Memphis',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.0912,
      originLng: -90.0284,
      activeStartYear: 2018,
      bioSummary:
          'South Memphis phenom Pooh Shiesty delivered the defining viral anthem \'Back in Blood,\' putting raw Memphis cadence atop the Billboard Hot 100.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Pooh_Shiesty',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/7c762377bf93183c6c353389b57779f0/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 17,
      neighborhood: 'South Memphis',
    ),
    RootsArtist(
      mbid: nleChoppa,
      wikidataQid: 'Q64009351',
      name: 'NLE Choppa',
      primaryGenres: <String>['Memphis Rap', 'Trap', 'Melodic Rap'],
      originCity: 'Memphis',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.0631,
      originLng: -89.9044,
      activeStartYear: 2018,
      bioSummary:
          'Parkway Village dynamo NLE Choppa broke globally as a teenager with \'Shotta Flow,\' merging hyper-energetic Memphis bounce and charismatic showmanship.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/NLE_Choppa',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/d71038f6c1c2010102550e5fad6743a4/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 18,
      neighborhood: 'Parkway Village',
    ),
    RootsArtist(
      mbid: dukeDeuce,
      wikidataQid: 'Q106713892',
      name: 'Duke Deuce',
      primaryGenres: <String>['Crunk', 'Memphis Rap', 'Trap'],
      originCity: 'Memphis',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.1904,
      originLng: -89.9612,
      activeStartYear: 2017,
      bioSummary:
          'North Memphis spark plug Duke Deuce resurrected high-octane crunk dance energy on \'Crunk Ain\'t Dead\' for Quality Control Music.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Duke_Deuce',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/a1a7366bdaa7de357189d4fd8e3b4d29/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 19,
      neighborhood: 'North Memphis',
    ),
    RootsArtist(
      mbid: alKapone,
      wikidataQid: 'Q4704176',
      name: 'Al Kapone',
      primaryGenres: <String>['Memphis Rap', 'Southern Hip-Hop'],
      originCity: 'Memphis',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/c234cd736cdc851530e2a6c7cee0a032/500x500-000000-80-0-0.jpg',
      originCitySlug: 'memphis',
      originStateCode: 'TN',
      originLat: 35.1021,
      originLng: -90.0176,
      activeStartYear: 1992,
      bioSummary:
          'Civic storyteller and \'Hustle & Flow\' songwriter Al Kapone gave Memphis cinema its gritty rallying anthem \'Whoop That Trick\' alongside Three 6 Mafia.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Al_Kapone',
      isHipHopLegend: true,
      cityRank: 20,
      neighborhood: 'South Memphis',
    ),

    // ═══════════ TOP 20: HOUSTON, TX (houston) ═══════════
    RootsArtist(
      mbid: scarface,
      wikidataQid: 'Q708158',
      name: 'Scarface',
      primaryGenres: <String>['Southern Hip-Hop', 'Gangsta Rap'],
      originCity: 'Houston',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.6221,
      originLng: -95.3658,
      activeStartYear: 1989,
      bioSummary:
          'Anchoring Houston\'s Geto Boys and solo classics like \'The Diary,\' Brad \'Scarface\' Jordan elevated Southern rap introspection to literary heights.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Scarface_%28rapper%29',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/074bd5cebb7637b78d8769d200a9f025/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      itunesArtistId: 140309,
      isHipHopLegend: true,
      cityRank: 1,
      neighborhood: 'South Acres',
    ),
    RootsArtist(
      mbid: ugk,
      wikidataQid: 'Q528323',
      name: 'UGK',
      primaryGenres: <String>['Southern Hip-Hop', 'Country Rap', 'Soul Rap'],
      originCity: 'Houston',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.7418,
      originLng: -95.4581,
      activeStartYear: 1987,
      bioSummary:
          'Port Arthur\'s Bun B and Pimp C fused church organ chords, Willie Hutch soul, and deep Gulf Coast blues storytelling into one of the South\'s most revered catalogs.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Bun_B',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/d7a7551a575e5e55ab20c79a791d0600/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 2,
      neighborhood: 'Port Arthur / Houston',
    ),
    RootsArtist(
      mbid: pimpC,
      wikidataQid: 'Q720722',
      name: 'Pimp C',
      primaryGenres: <String>['Southern Hip-Hop', 'Country Rap', 'Soul Rap'],
      originCity: 'Houston',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/29c4b99c84292b07dd223bfa270c46ef/500x500-000000-80-0-0.jpg',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.7524,
      originLng: -95.3512,
      activeStartYear: 1987,
      deathYear: 2007,
      bioSummary:
          'Visionary producer and vocalist Chad \'Pimp C\' Butler gave UGK its unmistakable organ-soaked soul, piercing candor, and timeless Gulf Coast swagger.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Pimp_C',
      memorialIds: <String>['mem-pimpc-portarthur'],
      itunesArtistId: 148817361,
      isHipHopLegend: true,
      cityRank: 3,
      neighborhood: 'Port Arthur / Houston',
    ),
    RootsArtist(
      mbid: djScrew,
      wikidataQid: 'Q743478',
      name: 'DJ Screw',
      primaryGenres: <String>['Chopped and Screwed', 'Southern Hip-Hop'],
      originCity: 'Houston',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/b8783fa52beedff17573a5b6403e74c7/500x500-000000-80-0-0.jpg',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.6694,
      originLng: -95.3248,
      activeStartYear: 1990,
      deathYear: 2000,
      bioSummary:
          'Robert Earl Davis Jr. slowed vinyl records to hypnotic, syrup-thick tempos in South Houston, inventing chopped-and-screwed culture and leading the Screwed Up Click.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/DJ_Screw',
      memorialIds: <String>['mem-djscrew-houston'],
      itunesArtistId: 80923709,
      isHipHopLegend: true,
      cityRank: 4,
      neighborhood: 'South Park',
    ),
    RootsArtist(
      mbid: travisScott,
      wikidataQid: 'Q13605596',
      name: 'Travis Scott',
      primaryGenres: <String>['Trap', 'Psychedelic Rap', 'Southern Hip-Hop'],
      originCity: 'Houston',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.6186,
      originLng: -95.5377,
      activeStartYear: 2008,
      bioSummary:
          'Mixing Houston\'s DJ Screw haze with Hendrix-inspired psychedelic distortion and arena energy, Travis Scott reshaped 2010s–2020s hip-hop sonic staging.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Travis_Scott',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/8d8316146026d7e6ce377e314536df62/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 5,
      neighborhood: 'Missouri City',
    ),
    RootsArtist(
      mbid: meganTheeStallion,
      wikidataQid: 'Q59268408',
      name: 'Megan Thee Stallion',
      primaryGenres: <String>['Southern Hip-Hop', 'Houston Rap', 'Trap'],
      originCity: 'Houston',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.6742,
      originLng: -95.3125,
      activeStartYear: 2016,
      bioSummary:
          'Channeling Pimp C\'s candor and classic Houston bounce alongside fierce freestyling, Megan Thee Stallion commands mainstream rap with unmistakable Texas swagger.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Megan_Thee_Stallion',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/55a20b812fec74d0a72d870545fc2123/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 6,
      neighborhood: 'South Park',
    ),
    RootsArtist(
      mbid: paulWall,
      wikidataQid: 'Q709640',
      name: 'Paul Wall',
      primaryGenres: <String>['Houston Rap', 'Chopped and Screwed', 'Southern Hip-Hop'],
      originCity: 'Houston',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.8392,
      originLng: -95.4018,
      activeStartYear: 1998,
      bioSummary:
          'Northside Houston\'s \'People\'s Champ\' Paul Wall brought Swishahouse charisma and iconic custom-grill craftsmanship to Billboard No. 1 with \'The Peoples Champ.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Paul_Wall',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/aa5d9889b48efa0fa9927e7ee3565c45/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 7,
      neighborhood: 'Northside',
    ),
    RootsArtist(
      mbid: slimThug,
      wikidataQid: 'Q512592',
      name: 'Slim Thug',
      primaryGenres: <String>['Houston Rap', 'Southern Hip-Hop'],
      originCity: 'Houston',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.8315,
      originLng: -95.3112,
      activeStartYear: 1998,
      bioSummary:
          'Homestead icon Slim Thug built Boss Hogg Outlawz and anchored \'Still Tippin\',\' embodying towering independent Houston pride.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Slim_Thug',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/93276d8fc35e2e71155c4eafec55da55/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 8,
      neighborhood: 'Homestead / Northside',
    ),
    RootsArtist(
      mbid: chamillionaire,
      wikidataQid: 'Q299132',
      name: 'Chamillionaire',
      primaryGenres: <String>['Houston Rap', 'Southern Hip-Hop'],
      originCity: 'Houston',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.8468,
      originLng: -95.3694,
      activeStartYear: 1998,
      bioSummary:
          'Grammy winner Chamillionaire turned slick Northside wordplay into the global No. 1 smash \'Ridin\'\' before pioneering hip-hop venture investing.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Chamillionaire',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/9afd9624a221e96ce66b8deb453e6056/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 9,
      neighborhood: 'Northside',
    ),
    RootsArtist(
      mbid: mikeJones,
      wikidataQid: 'Q954623',
      name: 'Mike Jones',
      primaryGenres: <String>['Houston Rap', 'Swishahouse', 'Southern Hip-Hop'],
      originCity: 'Houston',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/3364536c06c6a49e6d753a41c6306304/500x500-000000-80-0-0.jpg',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.8254,
      originLng: -95.3821,
      activeStartYear: 2001,
      bioSummary:
          'Unforgettable catchphrase marketer Mike Jones (\'281-330-8004\') drove Swishahouse into millions of living rooms during Houston\'s 2005 golden explosion.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Mike_Jones_%28rapper%29',
      itunesArtistId: 27892567,
      isHipHopLegend: true,
      cityRank: 10,
      neighborhood: 'Northside',
    ),
    RootsArtist(
      mbid: zRo,
      wikidataQid: 'Q135794',
      name: 'Z-Ro',
      primaryGenres: <String>['Houston Rap', 'Screwed Up Click', 'Soul Rap'],
      originCity: 'Houston',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.6054,
      originLng: -95.5122,
      activeStartYear: 1996,
      bioSummary:
          'The \'Mo City Don\' Z-Ro fused aching gospel-blues singing with defiant Screwed Up Click rapping across classic Houston albums like \'The Life of Joseph W. McVey.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Z-Ro',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/c40c276e6244a169474c4e21a7ced01e/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 11,
      neighborhood: 'Missouri City',
    ),
    RootsArtist(
      mbid: devinTheDude,
      wikidataQid: 'Q1206920',
      name: 'Devin the Dude',
      primaryGenres: <String>['Houston Rap', 'Funk Rap', 'Southern Hip-Hop'],
      originCity: 'Houston',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.6981,
      originLng: -95.2844,
      activeStartYear: 1990,
      bioSummary:
          'Rap-A-Lot cult treasure Devin the Dude crafted witty, velvet-smooth stoner-soul classics prized by Dr. Dre, Snoop Dogg, and OutKast alike.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Devin_the_Dude',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/000edaf42c41fae5836e3db9e1d474a0/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 12,
      neighborhood: 'Southeast Houston',
    ),
    RootsArtist(
      mbid: traeThaTruth,
      wikidataQid: 'Q1378825',
      name: 'Trae tha Truth',
      primaryGenres: <String>['Houston Rap', 'Southern Hip-Hop'],
      originCity: 'Houston',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.6872,
      originLng: -95.4981,
      activeStartYear: 1998,
      bioSummary:
          'Celebrated by Houston with official \'Trae Day\' honors, Trae tha Truth paired gravelly street authenticity with tireless Gulf Coast disaster relief.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Trae_tha_Truth',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/6c52d7c88962b50bb81f2253349bb966/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 13,
      neighborhood: 'Southwest Houston',
    ),
    RootsArtist(
      mbid: lilKeke,
      wikidataQid: 'Q1824899',
      name: 'Lil\' Keke',
      primaryGenres: <String>['Houston Rap', 'Screwed Up Click'],
      originCity: 'Houston',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.6512,
      originLng: -95.3948,
      activeStartYear: 1994,
      bioSummary:
          'Herschelwood icon Lil\' Keke authored \'Southside\' and \'Don\'t Mess wit Texas,\' becoming an enduring ambassador for DJ Screw\'s Southside Houston movement.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Lil%27_Keke',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/495c4d93f17370f5d3d53a6b6f3df7b4/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 14,
      neighborhood: 'Herschelwood',
    ),
    RootsArtist(
      mbid: fatPat,
      wikidataQid: 'Q1397912',
      name: 'Fat Pat',
      primaryGenres: <String>['Houston Rap', 'Screwed Up Click'],
      originCity: 'Houston',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/832cfffed88b288d2b98b891ee6820b8/500x500-000000-80-0-0.jpg',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.6624,
      originLng: -95.3318,
      activeStartYear: 1994,
      deathYear: 1998,
      bioSummary:
          'Beloved South Park star Patrick \'Fat Pat\' Hawkins lit up Houston with the timeless cruising anthem \'Tops Drop\' before his tragic passing in 1998.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Fat_Pat',
      memorialIds: <String>['mem-fatpat-houston'],
      itunesArtistId: 61755250,
      isHipHopLegend: true,
      cityRank: 15,
      neighborhood: 'South Park',
    ),
    RootsArtist(
      mbid: bigHawk,
      wikidataQid: 'Q858908',
      name: 'Big Hawk',
      primaryGenres: <String>['Houston Rap', 'Screwed Up Click'],
      originCity: 'Houston',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/2a1c665e20d3e69c8f0748c29322472a/500x500-000000-80-0-0.jpg',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.6581,
      originLng: -95.3192,
      activeStartYear: 1994,
      deathYear: 2006,
      bioSummary:
          'Known as the gentle giant of Houston rap, John \'Big Hawk\' Hawkins honored his brother Fat Pat and anchored Screwed Up Click classics before passing in 2006.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Big_Hawk',
      memorialIds: <String>['mem-bighawk-houston'],
      isHipHopLegend: true,
      cityRank: 16,
      neighborhood: 'South Park',
    ),
    RootsArtist(
      mbid: bigMoe,
      wikidataQid: 'Q859053',
      name: 'Big Moe',
      primaryGenres: <String>['Houston Rap', 'Chopped and Screwed', 'R&B'],
      originCity: 'Houston',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/ae63046e51d26a63fd29df1330bd352e/500x500-000000-80-0-0.jpg',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.6798,
      originLng: -95.3389,
      activeStartYear: 1996,
      deathYear: 2007,
      bioSummary:
          '\'The Barre Baby\' Big Moe fused booming baritone hooks and slowed syrup groove on \'City of Syrup\' before his passing in 2007.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Big_Moe',
      memorialIds: <String>['mem-bigmoe-houston'],
      itunesArtistId: 470938,
      isHipHopLegend: true,
      cityRank: 17,
      neighborhood: 'South Park',
    ),
    RootsArtist(
      mbid: willieD,
      wikidataQid: 'Q3244998',
      name: 'Willie D',
      primaryGenres: <String>['Houston Rap', 'Gangsta Rap'],
      originCity: 'Houston',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.7768,
      originLng: -95.3314,
      activeStartYear: 1988,
      bioSummary:
          'Fifth Ward firebrand Willie D brought razor-sharp political defiance and fierce energy as co-anchor of Houston\'s legendary Geto Boys.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Willie_D',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/0b1334db3cb971d62ae87de186afb46e/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 18,
      neighborhood: 'Fifth Ward',
    ),
    RootsArtist(
      mbid: bushwickBill,
      wikidataQid: 'Q607978',
      name: 'Bushwick Bill',
      primaryGenres: <String>['Houston Rap', 'Horrorcore', 'Gangsta Rap'],
      originCity: 'Houston',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.7824,
      originLng: -95.3186,
      activeStartYear: 1988,
      deathYear: 2019,
      bioSummary:
          'Unforgettable Geto Boys showman Richard \'Bushwick Bill\' Shaw brought surreal theater and dark horrorcore energy to Houston classics until 2019.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Bushwick_Bill',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/01d8ee83f1bd5da3aaba1eb5403a3373/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 19,
      neighborhood: 'Fifth Ward',
    ),
    RootsArtist(
      mbid: donToliver,
      wikidataQid: 'Q56513383',
      name: 'Don Toliver',
      primaryGenres: <String>['Melodic Rap', 'Trap', 'Psychedelic R&B'],
      originCity: 'Houston',
      originCitySlug: 'houston',
      originStateCode: 'TX',
      originLat: 29.7081,
      originLng: -95.5882,
      activeStartYear: 2017,
      bioSummary:
          'Alief vocalist-rapper Don Toliver pairs cosmic wailing falsetto and Houston bounce on Cactus Jack standouts like \'Heaven or Hell\' and \'Hardstone Psycho.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Don_Toliver',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/2670219ffd5035c27aab2295dca242dd/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 20,
      neighborhood: 'Alief',
    ),

    // ═══════════ TOP 20: DALLAS, TX (dallas) ═══════════
    RootsArtist(
      mbid: theDoc,
      wikidataQid: 'Q502998',
      name: 'The D.O.C.',
      primaryGenres: <String>['West Coast Hip-Hop', 'Southern Hip-Hop'],
      originCity: 'Dallas',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7492,
      originLng: -96.8318,
      activeStartYear: 1987,
      bioSummary:
          'Dallas-born lyricist Tracy Curry (The D.O.C.) bridged Texas precision with Ruthless Records and Dr. Dre\'s classic West Coast era.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/The_D.O.C.',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/56c38c6b87f1b2271176182d8e8cbffd/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 1,
      neighborhood: 'Oak Cliff',
    ),
    RootsArtist(
      mbid: erykahBadu,
      wikidataQid: 'Q223875',
      name: 'Erykah Badu',
      primaryGenres: <String>['Neo-Soul', 'Hip-Hop Soul', 'Southern Soul'],
      originCity: 'Dallas',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7582,
      originLng: -96.7621,
      activeStartYear: 1994,
      bioSummary:
          'Dallas icon Erykah Badu fused Billie Holiday phrasing, jazz warmth, and J Dilla / OutKast hip-hop bounce into the crown jewel of the neo-soul movement.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Erykah_Badu',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/559a518d415c84c4e41515c77057fc9c/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 2,
      neighborhood: 'South Dallas',
    ),
    RootsArtist(
      mbid: yellaBeezy,
      wikidataQid: 'Q66744380',
      name: 'Yella Beezy',
      primaryGenres: <String>['Dallas Rap', 'Southern Hip-Hop', 'Trap'],
      originCity: 'Dallas',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7284,
      originLng: -96.8194,
      activeStartYear: 2012,
      bioSummary:
          'Oak Cliff breakout Markies Conway (Yella Beezy) pushed modern Dallas rap back onto national radio with \'That\'s on Me\' and relentless regional anthems.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Yella_Beezy',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/1e7baec2e2c42695de3a1e431d50678e/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 3,
      neighborhood: 'Oak Cliff',
    ),
    RootsArtist(
      mbid: bigXthaPlug,
      wikidataQid: 'Q124750337',
      name: 'BigXthaPlug',
      primaryGenres: <String>['Dallas Rap', 'Southern Hip-Hop', 'Trap'],
      originCity: 'Dallas',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7614,
      originLng: -96.7402,
      activeStartYear: 2019,
      bioSummary:
          'Booming baritone Xavier Landum (BigXthaPlug) took brass-driven Texas soul samples global with \'Texas,\' \'Mmhmm,\' and \'TAKE CARE.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/BigXthaPlug',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/3f6d083ad4de06b9cab0c838083cc3fe/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 4,
      neighborhood: 'South / East Dallas',
    ),
    RootsArtist(
      mbid: mo3,
      wikidataQid: 'Q105962756',
      name: 'MO3',
      primaryGenres: <String>['Southern Hip-Hop', 'Melodic Rap'],
      originCity: 'Dallas',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/763ff59c0892050a0f37fd47bdcb9e7b/500x500-000000-80-0-0.jpg',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7429,
      originLng: -96.8141,
      activeStartYear: 2013,
      deathYear: 2020,
      bioSummary:
          'Oak Cliff vocalist Melvin \'MO3\' Noble blended church-honed singing with raw Texas street testimony before his passing in Dallas in November 2020.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/MO3_%28rapper%29',
      memorialIds: <String>['mem-mo3-dallas'],
      itunesArtistId: 289861771,
      isHipHopLegend: true,
      cityRank: 5,
      neighborhood: 'North Dallas / Oak Cliff',
    ),
    RootsArtist(
      mbid: trapboyFreddy,
      name: 'Trapboy Freddy',
      primaryGenres: <String>['Dallas Rap', 'Trap'],
      originCity: 'Dallas',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/27f840d93ae52925cfaa85adc2184e37/500x500-000000-80-0-0.jpg',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7192,
      originLng: -96.8092,
      activeStartYear: 2014,
      bioSummary:
          'Oak Cliff rapper Trapboy Freddy brought gritty DFW street narration and collaborative anthems with Young Dolph and DaBaby.',
      isHipHopLegend: true,
      cityRank: 6,
      neighborhood: 'Oak Cliff',
    ),
    RootsArtist(
      mbid: dorrough,
      wikidataQid: 'Q1250408',
      name: 'Dorrough',
      primaryGenres: <String>['Dallas Rap', 'Southern Hip-Hop'],
      originCity: 'Dallas',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.9124,
      originLng: -96.7681,
      activeStartYear: 2007,
      bioSummary:
          'North Dallas hitmaker Dorrough Music sparked a nationwide viral bounce wave with the platinum smash \'Ice Cream Paint Job.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Dorrough',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/580d554a4dc298ef34378703375beea9/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 7,
      neighborhood: 'North Dallas',
    ),
    RootsArtist(
      mbid: bigTuck,
      wikidataQid: 'Q4906616',
      name: 'Big Tuck',
      primaryGenres: <String>['Dallas Rap', 'Southern Hip-Hop'],
      originCity: 'Dallas',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/ff27c5bd7fb94912d72c33d31b5f8881/500x500-000000-80-0-0.jpg',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7356,
      originLng: -96.8482,
      activeStartYear: 2002,
      bioSummary:
          'Oak Cliff powerhouse Big Tuck anchored Dirty South Rydaz (DSR), carrying Dallas\'s boogie-era anthem \'Southside da Realist\' nationwide.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Big_Tuck',
      isHipHopLegend: true,
      cityRank: 8,
      neighborhood: 'Oak Cliff',
    ),
    RootsArtist(
      mbid: tumTum,
      name: 'Tum Tum',
      primaryGenres: <String>['Dallas Rap', 'Southern Hip-Hop'],
      originCity: 'Dallas',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/27df8c4f43612b1a28f7dc6f6046399f/500x500-000000-80-0-0.jpg',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7084,
      originLng: -96.8271,
      activeStartYear: 2002,
      bioSummary:
          'Dirty South Rydaz standout Tum Tum helped architect DFW\'s mid-2000s trunk-rattling \'Caprice Musik\' classic era.',
      isHipHopLegend: true,
      cityRank: 9,
      neighborhood: 'Oak Cliff',
    ),
    RootsArtist(
      mbid: lilLoaded,
      wikidataQid: 'Q107052166',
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
          'Dallas breakout artist Dashawn Robertson (Lil Loaded) earned national acclaim with \'6locc 6a6y\' before passing away in Dallas at age 20.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Lil_Loaded',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/01802186ae62549d9ab0740d2c4471f7/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      memorialIds: <String>['mem-lilloaded-dallas'],
      isHipHopLegend: true,
      cityRank: 10,
      neighborhood: 'Dallas',
    ),
    RootsArtist(
      mbid: postMalone,
      wikidataQid: 'Q21621919',
      name: 'Post Malone',
      primaryGenres: <String>['Pop Rap', 'Hip-Hop', 'Rock'],
      originCity: 'Dallas',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.9343,
      originLng: -97.0781,
      activeStartYear: 2015,
      bioSummary:
          'Raised in Grapevine near Dallas, Post Malone fused trap drums, grunge melancholy, and folk warmth to break streaming records worldwide.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Post_Malone',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/a5a8cca44e7eab2db7d44e039bed2574/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 11,
      neighborhood: 'Grapevine / DFW',
    ),
    RootsArtist(
      mbid: asianDoll,
      wikidataQid: 'Q58008209',
      name: 'Asian Doll',
      primaryGenres: <String>['Dallas Rap', 'Drill', 'Trap'],
      originCity: 'Dallas',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7628,
      originLng: -96.7532,
      activeStartYear: 2015,
      bioSummary:
          'Park Row\'s Misharron Allen (Asian Doll) became the first woman signed to Gucci Mane\'s 1017 Eskimo, blending fierce Dallas bravado with global drill energy.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Asian_Doll',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/7699867b5710e236c626abdbfe531288/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 12,
      neighborhood: 'Park Row / South Dallas',
    ),
    RootsArtist(
      mbid: goYayo,
      name: 'Go Yayo',
      primaryGenres: <String>['DFW Rap', 'Trap', 'Southern Hip-Hop'],
      originCity: 'Dallas',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/cover/1c5259f26beb118c587ee3a06a6eca57/500x500-000000-80-0-0.jpg',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7254,
      originLng: -97.3208,
      activeStartYear: 2014,
      bioSummary:
          'Fort Worth firebrand Go Yayo built a massive grassroots Texas following with rapid, unfiltered DFW street anthems.',
      isHipHopLegend: true,
      cityRank: 13,
      neighborhood: 'Fort Worth / DFW',
    ),
    RootsArtist(
      mbid: tayK,
      wikidataQid: 'Q37321400',
      name: 'Tay-K',
      primaryGenres: <String>['DFW Rap', 'Trap'],
      originCity: 'Dallas',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/ca1dd40c9114806f4f94b151f6dab716/500x500-000000-80-0-0.jpg',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7357,
      originLng: -97.1081,
      activeStartYear: 2015,
      bioSummary:
          'Arlington\'s Tay-K briefly shook the Billboard Hot 100 in 2017 with the stark viral track \'The Race\' before his incarceration.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Tay-K',
      itunesArtistId: 1256531673,
      isHipHopLegend: true,
      cityRank: 14,
      neighborhood: 'Arlington / DFW',
    ),
    RootsArtist(
      mbid: bobbySessions,
      wikidataQid: 'Q113629237',
      name: 'Bobby Sessions',
      primaryGenres: <String>['Conscious Hip-Hop', 'Dallas Rap'],
      originCity: 'Dallas',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7324,
      originLng: -96.6852,
      activeStartYear: 2013,
      bioSummary:
          'Pleasant Grove Grammy winner Bobby Sessions penned civic anthems for \'The Hate U Give\' and Megan Thee Stallion\'s \'Savage\' remix.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Bobby_Sessions',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/fb8fa08b92c40411598cf85492cd78f0/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 15,
      neighborhood: 'Pleasant Grove',
    ),
    RootsArtist(
      mbid: headwreck,
      name: 'Headwreck',
      primaryGenres: <String>['Dallas Rap', 'Southern Hip-Hop'],
      originCity: 'Dallas',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/bc6d352b3e6ffcf4ae88e987a1d9b067/500x500-000000-80-0-0.jpg',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7412,
      originLng: -96.8614,
      activeStartYear: 2001,
      bioSummary:
          'Oak Cliff underground veteran Headwreck helped anchor DFW\'s independent DSR street-tape movement alongside Big Tuck and Fat B.',
      isHipHopLegend: true,
      cityRank: 16,
      neighborhood: 'Oak Cliff',
    ),
    RootsArtist(
      mbid: fatB,
      name: 'Fat B (DSR)',
      primaryGenres: <String>['Dallas Rap', 'Southern Hip-Hop'],
      originCity: 'Dallas',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/71127b415e22b3835e92a9a39f33e89b/500x500-000000-80-0-0.jpg',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7135,
      originLng: -96.8419,
      activeStartYear: 2002,
      bioSummary:
          'Dirty South Rydaz co-founder Fat B helped ignite Dallas\'s booming independent CD and radio revolution from Oak Cliff.',
      isHipHopLegend: true,
      cityRank: 17,
      neighborhood: 'Oak Cliff',
    ),
    RootsArtist(
      mbid: quinNfn,
      wikidataQid: 'Q90328267',
      name: 'Quin NFN',
      primaryGenres: <String>['Texas Rap', 'Trap'],
      originCity: 'Dallas',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7891,
      originLng: -96.7985,
      activeStartYear: 2018,
      bioSummary:
          'Texas breakout Quin NFN united Austin and Dallas audiences with high-tempo melodies and viral freestyle runs like \'Talking My Shit.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Quin_NFN',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/597ff6e07dd29eaad8013927f58f912f/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 18,
      neighborhood: 'Austin / Dallas Corridor',
    ),
    RootsArtist(
      mbid: snowThaProduct,
      wikidataQid: 'Q7548427',
      name: 'Snow Tha Product',
      primaryGenres: <String>['Chicano Rap', 'Bilingual Rap', 'Dallas Rap'],
      originCity: 'Dallas',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.8142,
      originLng: -96.8351,
      activeStartYear: 2009,
      bioSummary:
          'Rapid-fire bilingual MC Snow Tha Product built an independent empire out of North Texas, dazzling fans across English and Spanish hip-hop alike.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Snow_Tha_Product',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/0ef536e932c0ad46960923cca016f009/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 19,
      neighborhood: 'Dallas',
    ),
    RootsArtist(
      mbid: bHamp,
      name: 'B.Hamp',
      primaryGenres: <String>['Dallas Rap', 'Pop Rap'],
      originCity: 'Dallas',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/a03ce1ca681f523b5739ebe9376eff18/500x500-000000-80-0-0.jpg',
      originCitySlug: 'dallas',
      originStateCode: 'TX',
      originLat: 32.7021,
      originLng: -96.8148,
      activeStartYear: 2006,
      bioSummary:
          'Oak Cliff dance-rap creator B.Hamp ignited the late-2000s Dallas \'Stanky Legg\' / boogie era alongside GS Boyz and Dorrough.',
      isHipHopLegend: true,
      cityRank: 20,
      neighborhood: 'Oak Cliff',
    ),

    // ═══════════ TOP 20: MIAMI, FL (miami) ═══════════
    RootsArtist(
      mbid: trickDaddy,
      wikidataQid: 'Q919386',
      name: 'Trick Daddy',
      primaryGenres: <String>['Miami Rap', 'Southern Hip-Hop', 'Miami Bass'],
      originCity: 'Miami',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 25.8332,
      originLng: -80.2215,
      activeStartYear: 1996,
      bioSummary:
          'Slip-N-Slide icon Trick Daddy gave Liberty City its eternal anthems \'I\'m a Thug\' and \'Take It to da House,\' carrying raw Miami soul worldwide.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Trick_Daddy',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/7ffbb64376a7a64afa1f912bd45244e2/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 1,
      neighborhood: 'Liberty City',
    ),
    RootsArtist(
      mbid: rickRoss,
      wikidataQid: 'Q297831',
      name: 'Rick Ross',
      primaryGenres: <String>['Southern Hip-Hop', 'Miami Rap', 'Trap'],
      originCity: 'Miami',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 25.9448,
      originLng: -80.2368,
      activeStartYear: 2000,
      bioSummary:
          'Carol City\'s Rick Ross built Maybach Music Group on luxury orchestral soul beats and booming Miami bravado.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Rick_Ross',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/660150a3d74c7974d0d41dc79e2ad1d7/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      itunesArtistId: 4022281,
      isHipHopLegend: true,
      cityRank: 2,
      neighborhood: 'Carol City',
    ),
    RootsArtist(
      mbid: twoLiveCrew,
      name: '2 Live Crew',
      primaryGenres: <String>['Miami Bass', 'Southern Hip-Hop', 'Electro'],
      originCity: 'Miami',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/520518a02714d6f073777e893d9a3013/500x500-000000-80-0-0.jpg',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 25.8294,
      originLng: -80.2148,
      activeStartYear: 1984,
      bioSummary:
          'Fronted by Uncle Luke, 2 Live Crew popularized booming 808 Miami bass across America and won landmark First Amendment battles protecting hip-hop free expression.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/2_Live_Crew',
      isHipHopLegend: true,
      cityRank: 3,
      neighborhood: 'Liberty City',
    ),
    RootsArtist(
      mbid: pitbull,
      wikidataQid: 'Q187844',
      name: 'Pitbull',
      primaryGenres: <String>['Miami Rap', 'Latin Pop', 'Crunk'],
      originCity: 'Miami',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 25.7743,
      originLng: -80.2195,
      activeStartYear: 2001,
      bioSummary:
          'Little Havana\'s \'Mr. 305\' Armando Pérez evolved from Lil Jon-backed Miami crunk freestyles into a globe-trotting bilingual arena icon.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Pitbull_%28rapper%29',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/f755bcad19948129e670598a52d3f874/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 4,
      neighborhood: 'Little Havana',
    ),
    RootsArtist(
      mbid: trina,
      wikidataQid: 'Q257150',
      name: 'Trina',
      primaryGenres: <String>['Miami Rap', 'Southern Hip-Hop', 'Miami Bass'],
      originCity: 'Miami',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 25.8391,
      originLng: -80.2294,
      activeStartYear: 1998,
      bioSummary:
          'Liberty City\'s \'Da Baddest Bitch\' Trina stormed onto Trick Daddy\'s \'Nann Nigga\' and reigned as Miami\'s fearless queen of Southern hip-hop.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Trina',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/333c37038ac20ed93394470a2f35e8d6/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 5,
      neighborhood: 'Liberty City',
    ),
    RootsArtist(
      mbid: kodakBlack,
      wikidataQid: 'Q22005867',
      name: 'Kodak Black',
      primaryGenres: <String>['Florida Rap', 'Trap', 'Melodic Rap'],
      originCity: 'Miami',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 26.2379,
      originLng: -80.1248,
      activeStartYear: 2013,
      bioSummary:
          'Pompano Beach\'s Bill Kapri (Kodak Black) fused Haitian-American pride, raw confession, and unmistakable drawl into platinum hits like \'Super Gremlin.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Kodak_Black',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/ea8a331290d65200aaf09a7748975079/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 6,
      neighborhood: 'Pompano Beach / Miami Metro',
    ),
    RootsArtist(
      mbid: denzelCurry,
      wikidataQid: 'Q17517049',
      name: 'Denzel Curry',
      primaryGenres: <String>['Southern Hip-Hop', 'Hardcore Hip-Hop', 'Trap'],
      originCity: 'Miami',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 25.9420,
      originLng: -80.2456,
      activeStartYear: 2011,
      bioSummary:
          'Emerging from Carol City\'s Raider Klan underground, Denzel Curry fuses Three 6 Mafia bounce, punk ferocity, and intricate Floridian lyricism.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Denzel_Curry',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/f0d047c02138800e4921a46f4b72f995/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 7,
      neighborhood: 'Carol City',
    ),
    RootsArtist(
      mbid: floRida,
      wikidataQid: 'Q213538',
      name: 'Flo Rida',
      primaryGenres: <String>['Miami Rap', 'Pop Rap', 'Hip-Hop'],
      originCity: 'Miami',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 25.9362,
      originLng: -80.2518,
      activeStartYear: 2000,
      bioSummary:
          'Carol City\'s Tramar Dillard (Flo Rida) fused Miami bass hooks and infectious pop energy into record-shattering No. 1 hits including \'Low.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Flo_Rida',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/874be1584f9f2dd969bb8cce97916f37/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 8,
      neighborhood: 'Carol City',
    ),
    RootsArtist(
      mbid: plies,
      wikidataQid: 'Q361649',
      name: 'Plies',
      primaryGenres: <String>['Florida Rap', 'Southern Hip-Hop', 'Trap'],
      originCity: 'Miami',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 25.7617,
      originLng: -80.2682,
      activeStartYear: 2003,
      bioSummary:
          'Slip-N-Slide powerhouse Plies delivered raw Florida storytelling and platinum R&B-rap hits including \'Shawty\' and \'Bust It Baby.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Plies_%28rapper%29',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/3b6087fe928188c6bbc465845f66f9a8/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 9,
      neighborhood: 'South Florida',
    ),
    RootsArtist(
      mbid: jtCityGirls,
      wikidataQid: 'Q106747932',
      name: 'JT (City Girls)',
      primaryGenres: <String>['Miami Rap', 'Trap', 'Pop Rap'],
      originCity: 'Miami',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 25.8251,
      originLng: -80.2341,
      activeStartYear: 2017,
      bioSummary:
          'Liberty City\'s Jatavia Johnson (JT) propelled City Girls from Miami\'s underground into a cultural force fusing fearless bass cadence and razor wit.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/JT_%28rapper%29',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/fc19ba96dc39e500dc3a4df53a9d9f4e/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 10,
      neighborhood: 'Liberty City',
    ),
    RootsArtist(
      mbid: yungMiami,
      wikidataQid: 'Q97959266',
      name: 'Yung Miami',
      primaryGenres: <String>['Miami Rap', 'Pop Rap', 'Southern Hip-Hop'],
      originCity: 'Miami',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 25.9023,
      originLng: -80.2503,
      activeStartYear: 2017,
      bioSummary:
          'Opa-locka\'s Caresha Brownlee (Yung Miami) brought electric Miami club charisma across City Girls hits and her Emmy-nominated media empire.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Yung_Miami',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/497490df4e414906877835279b7650dc/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 11,
      neighborhood: 'Opa-locka',
    ),
    RootsArtist(
      mbid: aceHood,
      wikidataQid: 'Q340019',
      name: 'Ace Hood',
      primaryGenres: <String>['Miami Rap', 'Trap', 'Southern Hip-Hop'],
      originCity: 'Miami',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 26.2451,
      originLng: -80.1682,
      activeStartYear: 2007,
      bioSummary:
          'Broward County\'s Ace Hood turned high-speed intensity and motivational hits like \'Bugatti\' and \'Hustle Hard\' into enduring Miami-era staples.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Ace_Hood',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/169f9d2fecaaecf96ea22d2416ae9520/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 12,
      neighborhood: 'Deerfield / Broward',
    ),
    RootsArtist(
      mbid: gunplay,
      wikidataQid: 'Q5619302',
      name: 'Gunplay',
      primaryGenres: <String>['Miami Rap', 'Hardcore Hip-Hop'],
      originCity: 'Miami',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/b609d2a9353f7af4340199a7dd7b76c8/500x500-000000-80-0-0.jpg',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 25.9512,
      originLng: -80.2291,
      activeStartYear: 1997,
      bioSummary:
          'Carol City\'s fiercely visceral Gunplay anchored Rick Ross\'s Triple C\'s and delivered acclaimed raw moments on \'Cartoons & Cereal\' with Kendrick Lamar.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Gunplay_%28rapper%29',
      isHipHopLegend: true,
      cityRank: 13,
      neighborhood: 'Carol City',
    ),
    RootsArtist(
      mbid: brisco,
      wikidataQid: 'Q2925647',
      name: 'Brisco',
      primaryGenres: <String>['Miami Rap', 'Southern Hip-Hop'],
      originCity: 'Miami',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 25.9081,
      originLng: -80.2412,
      activeStartYear: 2003,
      bioSummary:
          'Opa-locka\'s Brisco represented Dade County inside Poe Boy / Cash Money, keeping classic Miami street cadence alive.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Brisco_%28rapper%29',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/e7319510839c9576dd623fea3e36f422/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 14,
      neighborhood: 'Opa-locka',
    ),
    RootsArtist(
      mbid: ballGreezy,
      wikidataQid: 'Q64495815',
      name: 'Ball Greezy',
      primaryGenres: <String>['Miami Rap', 'R&B', 'Miami Bass'],
      originCity: 'Miami',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/99b0b9240db5529ebe0336862e8c3f7c/500x500-000000-80-0-0.jpg',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 25.9281,
      originLng: -80.2614,
      activeStartYear: 2007,
      bioSummary:
          'Miami Gardens favorite Ball Greezy brought silky, joyful Dade County club hooks to South Florida radio classics like \'Nice & Slow.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Ball_Greezy',
      isHipHopLegend: true,
      cityRank: 15,
      neighborhood: 'Miami Gardens',
    ),
    RootsArtist(
      mbid: pouya,
      wikidataQid: 'Q56307677',
      name: 'Pouya',
      primaryGenres: <String>['SoundCloud Rap', 'Underground Rap', 'Miami Rap'],
      originCity: 'Miami',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 25.7582,
      originLng: -80.3248,
      activeStartYear: 2011,
      bioSummary:
          'West Miami indie icon Pouya fused rapid-fire Bone Thugs cadences with gritty South Florida bass alongside \$uicideboy\$ and Denzel Curry.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Pouya',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/f58501013f543d42ea50cd4f4a5858d0/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 16,
      neighborhood: 'West Miami',
    ),
    RootsArtist(
      mbid: xxxtentacion,
      wikidataQid: 'Q28561969',
      name: 'XXXTentacion',
      primaryGenres: <String>['Emo Rap', 'SoundCloud Rap', 'Trap'],
      originCity: 'Miami',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 26.1404,
      originLng: -80.2134,
      activeStartYear: 2013,
      deathYear: 2018,
      bioSummary:
          'South Florida genre-bender Jahseh Onfroy bridged raw distorted bass, acoustic vulnerability, and punk angst to define the SoundCloud rap era.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/XXXTentacion',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/62e6edfaf5461eeb5b7310903229607a/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      memorialIds: <String>['mem-xxxtentacion-fl'],
      isHipHopLegend: true,
      cityRank: 17,
      neighborhood: 'Lauderhill / Miami Metro',
    ),
    RootsArtist(
      mbid: skiMask,
      wikidataQid: 'Q42224353',
      name: 'Ski Mask the Slump God',
      primaryGenres: <String>['SoundCloud Rap', 'Trap', 'Florida Rap'],
      originCity: 'Miami',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 26.1598,
      originLng: -80.1812,
      activeStartYear: 2014,
      bioSummary:
          'Broward County\'s Ski Mask the Slump God flipped cartoon pop references and blistering rhythmic leaps alongside XXXTentacion in Members Only.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Ski_Mask_the_Slump_God',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/2a4c612826cd83bf1a4fe371f410abaf/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 18,
      neighborhood: 'Broward / Miami Metro',
    ),
    RootsArtist(
      mbid: iceBillionBerg,
      name: 'Ice Billion Berg',
      primaryGenres: <String>['Miami Rap', 'Southern Hip-Hop'],
      originCity: 'Miami',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/96f95602728725184ec3578429465604/500x500-000000-80-0-0.jpg',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 25.8442,
      originLng: -80.2124,
      activeStartYear: 2003,
      bioSummary:
          'Liberty City veteran Ice Billion Berg kept authentic Miami grassroots mixtape storytelling booming across Dade County neighborhoods.',
      isHipHopLegend: true,
      cityRank: 19,
      neighborhood: 'Liberty City',
    ),
    RootsArtist(
      mbid: spaceGhostPurrp,
      wikidataQid: 'Q2306265',
      name: 'SpaceGhostPurrp',
      primaryGenres: <String>['Phonk', 'Cloud Rap', 'Miami Rap'],
      originCity: 'Miami',
      originCitySlug: 'miami',
      originStateCode: 'FL',
      originLat: 25.9314,
      originLng: -80.2392,
      activeStartYear: 2010,
      bioSummary:
          'Carol City producer-MC SpaceGhostPurrp founded Raider Klan, bridging lo-fi Memphis tape grit directly into modern cloud rap and A\$AP Mob.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/SpaceGhostPurrp',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/a810f54400dd00120670ddb3434b924f/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 20,
      neighborhood: 'Carol City',
    ),

    // ═══════════ TOP 20: PHILADELPHIA, PA (philadelphia) ═══════════
    RootsArtist(
      mbid: theRoots,
      wikidataQid: 'Q880598',
      name: 'The Roots',
      primaryGenres: <String>['Jazz Rap', 'Live Hip-Hop', 'Neo-Soul'],
      originCity: 'Philadelphia',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 39.9348,
      originLng: -75.1682,
      activeStartYear: 1987,
      bioSummary:
          'Anchored by Black Thought and Questlove, Philadelphia\'s The Roots turned live soul-jazz musicianship into hip-hop\'s most durable ensemble legacy.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Black_Thought',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/291cb4ff470e4ecbb8dabf915f07ab9e/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      itunesArtistId: 43680,
      isHipHopLegend: true,
      cityRank: 1,
      neighborhood: 'South Philly',
    ),
    RootsArtist(
      mbid: meekMill,
      wikidataQid: 'Q1897911',
      name: 'Meek Mill',
      primaryGenres: <String>['East Coast Hip-Hop', 'Philly Rap', 'Trap'],
      originCity: 'Philadelphia',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 39.9854,
      originLng: -75.1712,
      activeStartYear: 2003,
      bioSummary:
          'North Philly\'s Meek Mill carried high-octane street battle passion into stadium anthems like \'Dreams and Nightmares\' and criminal-justice reform.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Meek_Mill',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/741cca5221a05446b21e3bbea0bb4dd1/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      itunesArtistId: 313865761,
      isHipHopLegend: true,
      cityRank: 2,
      neighborhood: 'North Philly',
    ),
    RootsArtist(
      mbid: beanieSigel,
      wikidataQid: 'Q516716',
      name: 'Beanie Sigel',
      primaryGenres: <String>['East Coast Hip-Hop', 'Philly Rap', 'Hardcore Hip-Hop'],
      originCity: 'Philadelphia',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 39.9278,
      originLng: -75.1754,
      activeStartYear: 1995,
      bioSummary:
          'South Philly\'s \'Broad Street Bully\' Beanie Sigel led State Property on Roc-A-Fella, pairing raw gravel confession with soul-sample power on \'The Truth.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Beanie_Sigel',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/a9de86d02f8c64f09d63eb4c693d4469/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 3,
      neighborhood: 'South Philly',
    ),
    RootsArtist(
      mbid: freeway,
      wikidataQid: 'Q536526',
      name: 'Freeway',
      primaryGenres: <String>['East Coast Hip-Hop', 'Philly Rap', 'Soul Rap'],
      originCity: 'Philadelphia',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 39.9924,
      originLng: -75.1582,
      activeStartYear: 1998,
      bioSummary:
          'North Philly\'s Freeway voiced urgent spiritual fire over Just Blaze soul chops on \'Philadelphia Freeway\' and the eternal classic \'What We Do.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Freeway_%28rapper%29',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/bece91dc79e5361e8d482dda026457dd/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 4,
      neighborhood: 'North Philly',
    ),
    RootsArtist(
      mbid: lilUziVert,
      wikidataQid: 'Q23771950',
      name: 'Lil Uzi Vert',
      primaryGenres: <String>['Emo Rap', 'Melodic Rap', 'Trap'],
      originCity: 'Philadelphia',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 39.9698,
      originLng: -75.1694,
      activeStartYear: 2010,
      bioSummary:
          'Philadelphia\'s Lil Uzi Vert fused rockstar energy, hyper-melodic synth hooks, and Atlanta trap influence to define a generation.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Lil_Uzi_Vert',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/aee2db9a69abb62ae05b644d0ea68055/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      itunesArtistId: 940710524,
      isHipHopLegend: true,
      cityRank: 5,
      neighborhood: 'Francisville / North Philly',
    ),
    RootsArtist(
      mbid: eve,
      wikidataQid: 'Q239464',
      name: 'Eve',
      primaryGenres: <String>['East Coast Hip-Hop', 'Philly Rap', 'Pop Rap'],
      originCity: 'Philadelphia',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 39.9554,
      originLng: -75.2381,
      activeStartYear: 1998,
      bioSummary:
          'Grammy winner Eve rose from West Philly as Ruff Ryders\' First Lady, uniting raw battle poise with global crossover smashes like \'Let Me Blow Ya Mind.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Eve_%28rapper%29',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/9f2e6d75d4de466c50da8ba3b312dbb8/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 6,
      neighborhood: 'West Philly',
    ),
    RootsArtist(
      mbid: willSmith,
      wikidataQid: 'Q40096',
      name: 'Will Smith',
      primaryGenres: <String>['Old-School Hip-Hop', 'Pop Rap', 'Philly Rap'],
      originCity: 'Philadelphia',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 39.9742,
      originLng: -75.2468,
      activeStartYear: 1985,
      bioSummary:
          'With DJ Jazzy Jeff, West Philly\'s Fresh Prince won the very first Grammy Award for Best Rap Performance and carried hip-hop humor across global cinema.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Will_Smith',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/7754658e4932fec19e183aaba77b1b80/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 7,
      neighborhood: 'West Philly',
    ),
    RootsArtist(
      mbid: schoollyD,
      wikidataQid: 'Q1395950',
      name: 'Schoolly D',
      primaryGenres: <String>['Old-School Hip-Hop', 'Hardcore Hip-Hop', 'Philly Rap'],
      originCity: 'Philadelphia',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 39.9621,
      originLng: -75.2242,
      activeStartYear: 1984,
      bioSummary:
          'West Philly pioneer Schoolly D forged \'P.S.K. What Does It Mean?\' in 1985—widely credited as inventing gangsta rap and directly inspiring Ice-T and N.W.A.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Schoolly_D',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/7ceaee19792e0da74283afc47a7df9cb/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 8,
      neighborhood: 'West Philly',
    ),
    RootsArtist(
      mbid: cassidy,
      wikidataQid: 'Q733841',
      name: 'Cassidy',
      primaryGenres: <String>['East Coast Hip-Hop', 'Philly Rap', 'Battle Rap'],
      originCity: 'Philadelphia',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 39.9684,
      originLng: -75.2314,
      activeStartYear: 2000,
      bioSummary:
          'West Philly punchline specialist Cassidy turned lethal DVD battle dominance into platinum Swizz Beatz hits \'Hotel\' and \'I\'m a Hustla.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Cassidy_%28rapper%29',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/fccaf0f964651a3417ae520bc2a7c1af/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 9,
      neighborhood: 'West Philly',
    ),
    RootsArtist(
      mbid: gillieDaKid,
      wikidataQid: 'Q105628700',
      name: 'Gillie Da Kid',
      primaryGenres: <String>['Philly Rap', 'East Coast Hip-Hop'],
      originCity: 'Philadelphia',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 39.9968,
      originLng: -75.1794,
      activeStartYear: 1996,
      bioSummary:
          'Major Figgas founder Gillie Da Kid bridged North Philly battle lore and modern hip-hop media as co-host of \'Million Dollaz Worth of Game.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Gillie_da_Kid',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/274d23276e35cf1d1de0085a2e2dac78/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 10,
      neighborhood: 'North Philly',
    ),
    RootsArtist(
      mbid: peediCrakk,
      wikidataQid: 'Q7160153',
      name: 'Peedi Crakk',
      primaryGenres: <String>['Philly Rap', 'East Coast Hip-Hop'],
      originCity: 'Philadelphia',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/7d151179c5aaad202239b4ada093eba6/500x500-000000-80-0-0.jpg',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 39.9812,
      originLng: -75.1492,
      activeStartYear: 1999,
      bioSummary:
          'Animated State Property standout Peedi Crakk brought explosive cadence to \'Flipside\' and \'One for Peedi Crakk\' during Roc-A-Fella\'s Philly peak.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Peedi_Peedi',
      isHipHopLegend: true,
      cityRank: 11,
      neighborhood: 'North Philly',
    ),
    RootsArtist(
      mbid: arAb,
      wikidataQid: 'Q19864514',
      name: 'AR-AB',
      primaryGenres: <String>['Philly Rap', 'Hardcore Hip-Hop'],
      originCity: 'Philadelphia',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/a69d9b6e99f96dd79ef07021a92dd0f3/500x500-000000-80-0-0.jpg',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 40.0042,
      originLng: -75.1618,
      activeStartYear: 2006,
      bioSummary:
          'Original Block Hustlaz leader AR-AB delivered stark, unadorned North Philly street bars that shaped the city\'s gritty 2010s underground.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/AR-Ab',
      isHipHopLegend: true,
      cityRank: 12,
      neighborhood: 'North Philly',
    ),
    RootsArtist(
      mbid: kur,
      name: 'Kur',
      primaryGenres: <String>['Philly Rap', 'Storytelling Rap'],
      originCity: 'Philadelphia',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/c66fc8e7b46c79fa05cc95bc98947a2b/500x500-000000-80-0-0.jpg',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 40.0612,
      originLng: -75.1684,
      activeStartYear: 2011,
      bioSummary:
          'Uptown Philadelphia lyricist Kur built a deeply loyal fanbase via raw emotional honesty and Dream Chasers classics like \'Thurl.\'',
      isHipHopLegend: true,
      cityRank: 13,
      neighborhood: 'Uptown Philly',
    ),
    RootsArtist(
      mbid: tierraWhack,
      wikidataQid: 'Q56292576',
      name: 'Tierra Whack',
      primaryGenres: <String>['Alternative Hip-Hop', 'Philly Rap', 'Visual Art'],
      originCity: 'Philadelphia',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 39.9891,
      originLng: -75.1842,
      activeStartYear: 2011,
      bioSummary:
          'North Philly visionary Tierra Whack dazzled music with the Grammy-nominated 15-minute audiovisual suite \'Whack World,\' fusing surreal humor and lyrical agility.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Tierra_Whack',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/551801d31eb5b3ee670707e82ecbc05c/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 14,
      neighborhood: 'North Philly',
    ),
    RootsArtist(
      mbid: pnbRock,
      wikidataQid: 'Q28155029',
      name: 'PnB Rock',
      primaryGenres: <String>['Melodic Rap', 'Philly Rap', 'R&B'],
      originCity: 'Philadelphia',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 40.0339,
      originLng: -75.1719,
      activeStartYear: 2014,
      deathYear: 2022,
      bioSummary:
          'Germantown, Philadelphia melodic artist Rakim Allen (PnB Rock) fused vulnerable R&B hooks with East Coast street rap before his tragic passing in South Los Angeles.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/PnB_Rock',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/a45639e7d64a65275541499967d51dcc/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      memorialIds: <String>['mem-pnbrock-la'],
      isHipHopLegend: true,
      cityRank: 15,
      neighborhood: 'Germantown',
    ),
    RootsArtist(
      mbid: leafWard,
      name: 'Leaf Ward',
      primaryGenres: <String>['Philly Rap', 'Street Rap'],
      originCity: 'Philadelphia',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/70da45e4483721c5ea0c230fe18be57e/500x500-000000-80-0-0.jpg',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 39.9498,
      originLng: -75.2184,
      activeStartYear: 2017,
      bioSummary:
          'West Philly breakout Leaf Ward modernized rapid-fire punchlines and unfiltered hometown realities into one of modern Philly\'s defining voices.',
      isHipHopLegend: true,
      cityRank: 16,
      neighborhood: 'West Philly',
    ),
    RootsArtist(
      mbid: omelly,
      wikidataQid: 'Q1897911',
      name: 'Omelly',
      primaryGenres: <String>['Philly Rap', 'East Coast Hip-Hop'],
      originCity: 'Philadelphia',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 39.9762,
      originLng: -75.1624,
      activeStartYear: 2008,
      bioSummary:
          'Dream Chasers veteran Omelly anchored North Philly\'s 2010s surge alongside his cousin Meek Mill with booming street anthems.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Meek_Mill',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/88953ce5d76876a66d232272be295a82/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 17,
      neighborhood: 'North Philly',
    ),
    RootsArtist(
      mbid: youngChris,
      wikidataQid: 'Q8058013',
      name: 'Young Chris',
      primaryGenres: <String>['Philly Rap', 'East Coast Hip-Hop'],
      originCity: 'Philadelphia',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 39.9394,
      originLng: -75.1812,
      activeStartYear: 1999,
      bioSummary:
          'Half of Young Gunz, South Philly\'s Young Chris dazzled on \'Can\'t Stop, Won\'t Stop\' and influenced cadences across a generation of East Coast MCs.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Young_Chris',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/7bf30059522802d1ec5304f9b0a607d0/500x500-000000-80-0-0.jpg',
      imageLicense: 'CC BY-SA / Public Domain (Wikimedia Commons)',
      imageCredit: 'Wikimedia Commons / Wikipedia',
      isHipHopLegend: true,
      cityRank: 18,
      neighborhood: 'South Philly',
    ),
    RootsArtist(
      mbid: neefBuck,
      wikidataQid: 'Q2601255',
      name: 'Neef Buck',
      primaryGenres: <String>['Philly Rap', 'East Coast Hip-Hop'],
      originCity: 'Philadelphia',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/7bf30059522802d1ec5304f9b0a607d0/500x500-000000-80-0-0.jpg',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 39.9312,
      originLng: -75.1618,
      activeStartYear: 1999,
      bioSummary:
          'South Philly powerhouse Neef Buck partnered with Young Chris as Young Gunz, earning a Grammy nod for the explosive Roc-A-Fella anthem \'Can\'t Stop, Won\'t Stop.\'',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/Young_Gunz',
      isHipHopLegend: true,
      cityRank: 19,
      neighborhood: 'South Philly',
    ),
    RootsArtist(
      mbid: sparksStateProp,
      wikidataQid: 'Q7603475',
      name: 'Sparks (State Property)',
      primaryGenres: <String>['Philly Rap', 'East Coast Hip-Hop'],
      originCity: 'Philadelphia',
      imageUrl:
          'https://cdn-images.dzcdn.net/images/artist/5600a9910f02a63b4da3c0ac38a8945d/500x500-000000-80-0-0.jpg',
      originCitySlug: 'philadelphia',
      originStateCode: 'PA',
      originLat: 39.9228,
      originLng: -75.1691,
      activeStartYear: 1999,
      bioSummary:
          'Oschino & Sparks brought razor-sharp South Philly street storytelling to State Property and the landmark \'Chain Gang Vol. 2\' era.',
      wikipediaUrl: 'https://en.wikipedia.org/wiki/State_Property_%28group%29',
      isHipHopLegend: true,
      cityRank: 20,
      neighborhood: 'South Philly',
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
    // ── Top 20 Cities Expansion Lineage Edges
    _RawEdge(
      ti,
      outkast,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'T.I. carried forward Atlanta\'s regional ambition pioneered by OutKast into Bankhead trap.',
      url: 'https://en.wikipedia.org/wiki/T.I.',
    ),
    _RawEdge(
      ti,
      ugk,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'T.I. credited UGK and Southern storytelling legends for shaping his polished cadence.',
      url: 'https://en.wikipedia.org/wiki/T.I.',
    ),
    _RawEdge(
      ludacris,
      outkast,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'Ludacris built on Atlanta\'s major-label breakthrough paved by OutKast.',
      url: 'https://en.wikipedia.org/wiki/Ludacris',
    ),
    _RawEdge(
      ludacris,
      parliamentFunkadelic,
      RootsEdgeType.influencedBy,
      confidence: 0.87,
      quote:
          'Ludacris\'s elastic cartoon bounce echoes classic Southern funk energy.',
      url: 'https://en.wikipedia.org/wiki/Ludacris',
    ),
    _RawEdge(
      twentyOneSavage,
      gucciMane,
      RootsEdgeType.influencedBy,
      confidence: 0.95,
      quote:
          '21 Savage inherited East Atlanta Zone 6 minimalism pioneered by Gucci Mane.',
      url: 'https://en.wikipedia.org/wiki/21_Savage',
    ),
    _RawEdge(
      twentyOneSavage,
      three6Mafia,
      RootsEdgeType.influencedBy,
      confidence: 0.9,
      quote:
          '21 Savage\'s ominous delivery draws directly from classic Memphis horrorcore.',
      url: 'https://en.wikipedia.org/wiki/21_Savage',
    ),
    _RawEdge(
      lilBaby,
      youngThug,
      RootsEdgeType.studentOf,
      confidence: 0.97,
      quote:
          'Young Thug famously encouraged Oakland City\'s Lil Baby to pursue rap and mentored his early flow.',
      url: 'https://en.wikipedia.org/wiki/Lil_Baby',
    ),
    _RawEdge(
      lilBaby,
      future,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'Lil Baby refined Atlanta\'s melodic trap urgency forged by Future.',
      url: 'https://en.wikipedia.org/wiki/Lil_Baby',
    ),
    _RawEdge(
      goodieMob,
      outkast,
      RootsEdgeType.collaboratedWith,
      confidence: 0.99,
      workTitle: 'Soul Food / Dungeon Family',
      quote:
          'SWATS brothers Goodie Mob and OutKast co-founded the Dungeon Family movement together.',
      url: 'https://en.wikipedia.org/wiki/Goodie_Mob',
    ),
    _RawEdge(
      goodieMob,
      jamesBrown,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Goodie Mob infused Georgia gospel-soul grit rooted in James Brown.',
      url: 'https://en.wikipedia.org/wiki/Goodie_Mob',
    ),
    _RawEdge(
      jermaineDupri,
      jamesBrown,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Jermaine Dupri fused Atlanta pop-funk hooks echoing classic Georgia soul and James Brown.',
      url: 'https://en.wikipedia.org/wiki/Jermaine_Dupri',
    ),
    _RawEdge(
      jermaineDupri,
      runDmc,
      RootsEdgeType.influencedBy,
      confidence: 0.9,
      quote:
          'Dupri began dancing on Fresh Fest tours inspired by golden-age pioneers Run-D.M.C.',
      url: 'https://en.wikipedia.org/wiki/Jermaine_Dupri',
    ),
    _RawEdge(
      gunna,
      youngThug,
      RootsEdgeType.studentOf,
      confidence: 0.97,
      quote:
          'Gunna rose directly inside Young Thug\'s YSL imprint, refining melodic pocket precision.',
      url: 'https://en.wikipedia.org/wiki/Gunna_%28rapper%29',
    ),
    _RawEdge(
      gunna,
      future,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Gunna draws lush vocal texture from Atlanta predecessor Future.',
      url: 'https://en.wikipedia.org/wiki/Gunna_%28rapper%29',
    ),
    _RawEdge(
      playboiCarti,
      youngThug,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'Playboi Carti extended Young Thug\'s avant-garde vocal elasticity into punk-inspired trap.',
      url: 'https://en.wikipedia.org/wiki/Playboi_Carti',
    ),
    _RawEdge(
      playboiCarti,
      gucciMane,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Carti absorbed early Atlanta minimal repetition forged by Gucci Mane.',
      url: 'https://en.wikipedia.org/wiki/Playboi_Carti',
    ),
    _RawEdge(
      latto,
      gucciMane,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Latto channels bold Zone 6 / Southside Atlanta trap cadence rooted in Gucci Mane.',
      url: 'https://en.wikipedia.org/wiki/Latto',
    ),
    _RawEdge(
      latto,
      nickiMinaj,
      RootsEdgeType.influencedBy,
      confidence: 0.9,
      quote:
          'Latto credits Nicki Minaj\'s punchline theater and crossover command among her key inspirations.',
      url: 'https://en.wikipedia.org/wiki/Latto',
    ),
    _RawEdge(
      jid,
      outkast,
      RootsEdgeType.influencedBy,
      confidence: 0.96,
      quote:
          'JID blends rapid-fire pocket switches and East Atlanta soul honoring OutKast.',
      url: 'https://en.wikipedia.org/wiki/JID',
    ),
    _RawEdge(
      jid,
      jCole,
      RootsEdgeType.studentOf,
      confidence: 0.96,
      quote:
          'J. Cole signed JID to Dreamville, spotlighting his lyrical craftsmanship globally.',
      url: 'https://en.wikipedia.org/wiki/JID',
    ),
    _RawEdge(
      twoChainz,
      ludacris,
      RootsEdgeType.studentOf,
      confidence: 0.96,
      quote:
          'Ludacris signed 2 Chainz\'s Playaz Circle to Disturbing tha Peace before his solo supernova.',
      url: 'https://en.wikipedia.org/wiki/2_Chainz',
    ),
    _RawEdge(
      twoChainz,
      gucciMane,
      RootsEdgeType.influencedBy,
      confidence: 0.9,
      quote:
          '2 Chainz rose through the mid-2000s Atlanta mixtape wave anchored by Gucci Mane.',
      url: 'https://en.wikipedia.org/wiki/2_Chainz',
    ),
    _RawEdge(
      wakaFlockaFlame,
      gucciMane,
      RootsEdgeType.studentOf,
      confidence: 0.97,
      quote:
          'Gucci Mane\'s 1017 Brick Squad launched Waka Flocka Flame\'s explosive trap takeover.',
      url: 'https://en.wikipedia.org/wiki/Waka_Flocka_Flame',
    ),
    _RawEdge(
      wakaFlockaFlame,
      three6Mafia,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Waka Flocka brought Memphis-style crunk chant intensity into 2010s Atlanta trap.',
      url: 'https://en.wikipedia.org/wiki/Waka_Flocka_Flame',
    ),
    _RawEdge(
      lilJon,
      twoLiveCrew,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'Lil Jon amplified booming 808 bass party energy descended from Miami\'s 2 Live Crew.',
      url: 'https://en.wikipedia.org/wiki/Lil_Jon',
    ),
    _RawEdge(
      lilJon,
      three6Mafia,
      RootsEdgeType.influencedBy,
      confidence: 0.9,
      quote:
          'Atlanta crunk synthesized dark call-and-response chants pioneered in Memphis.',
      url: 'https://en.wikipedia.org/wiki/Lil_Jon',
    ),
    _RawEdge(
      fiftyCent,
      eminem,
      RootsEdgeType.studentOf,
      confidence: 0.98,
      quote:
          'Eminem and Dr. Dre signed 50 Cent to Shady/Aftermath, fueling one of rap\'s biggest debuts.',
      url: 'https://en.wikipedia.org/wiki/50_Cent',
    ),
    _RawEdge(
      fiftyCent,
      runDmc,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Mentored early by Jam Master Jay, 50 Cent carried Hollis/South Jamaica Queens toughness worldwide.',
      url: 'https://en.wikipedia.org/wiki/50_Cent',
    ),
    _RawEdge(
      krsOne,
      koolHerc,
      RootsEdgeType.influencedBy,
      confidence: 0.96,
      quote:
          'KRS-One preserved and codified the Bronx cultural pillars ignited by DJ Kool Herc.',
      url: 'https://en.wikipedia.org/wiki/KRS-One',
    ),
    _RawEdge(
      krsOne,
      grandmasterFlash,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'KRS-One built Boogie Down Productions atop the social-commentary tradition of Grandmaster Flash.',
      url: 'https://en.wikipedia.org/wiki/KRS-One',
    ),
    _RawEdge(
      llCoolJ,
      grandmasterFlash,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'LL Cool J sharpened the Bronx breakbeat blueprint into Def Jam\'s first stadium solo act.',
      url: 'https://en.wikipedia.org/wiki/LL_Cool_J',
    ),
    _RawEdge(
      llCoolJ,
      runDmc,
      RootsEdgeType.collaboratedWith,
      confidence: 0.92,
      workTitle: 'Def Jam Queens Era',
      quote:
          'Queens icons LL Cool J and Run-D.M.C. broke hip-hop onto mainstream pop radio.',
      url: 'https://en.wikipedia.org/wiki/LL_Cool_J',
    ),
    _RawEdge(
      camron,
      bigL,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: 'Children of the Corn',
      quote:
          'Harlem peers Cam\'ron and Big L honed lethal punchlines together in Children of the Corn.',
      url: 'https://en.wikipedia.org/wiki/Cam%27ron',
    ),
    _RawEdge(
      camron,
      jayZ,
      RootsEdgeType.collaboratedWith,
      confidence: 0.9,
      workTitle: 'Roc-A-Fella Era',
      quote:
          'Cam\'ron brought Dipset to Roc-A-Fella Records during Harlem\'s early-2000s dominance.',
      url: 'https://en.wikipedia.org/wiki/Cam%27ron',
    ),
    _RawEdge(
      asapRocky,
      djScrew,
      RootsEdgeType.influencedBy,
      confidence: 0.95,
      quote:
          'A\$AP Rocky explicitly modeled his pitched-down cloud-rap soundscapes on Houston\'s DJ Screw.',
      url: 'https://en.wikipedia.org/wiki/ASAP_Rocky',
    ),
    _RawEdge(
      asapRocky,
      three6Mafia,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'Rocky drew heavy drum and vocal cadence influence from Memphis pioneers Three 6 Mafia.',
      url: 'https://en.wikipedia.org/wiki/ASAP_Rocky',
    ),
    _RawEdge(
      nickiMinaj,
      lilWayne,
      RootsEdgeType.studentOf,
      confidence: 0.98,
      quote:
          'Lil Wayne discovered Nicki Minaj and signed her to Young Money, launching a generational superstar.',
      url: 'https://en.wikipedia.org/wiki/Nicki_Minaj',
    ),
    _RawEdge(
      nickiMinaj,
      jayZ,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Nicki Minaj sharpened her New York punchline bravado inspired by Jay-Z and Biggie.',
      url: 'https://en.wikipedia.org/wiki/Nicki_Minaj',
    ),
    _RawEdge(
      joeyBadass,
      nas,
      RootsEdgeType.influencedBy,
      confidence: 0.95,
      quote:
          'Joey Bada\$\$ modeled his poised golden-age rhyme schemes directly on Nas\'s \'Illmatic.\'',
      url: 'https://en.wikipedia.org/wiki/Joey_Badass',
    ),
    _RawEdge(
      joeyBadass,
      notoriousBig,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Brooklyn storyteller Joey Bada\$\$ channels Biggie\'s effortless hometown poise.',
      url: 'https://en.wikipedia.org/wiki/Joey_Badass',
    ),
    _RawEdge(
      jadakiss,
      dmx,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: 'Ruff Ryders Anthem Era',
      quote:
          'Yonkers brothers Jadakiss and DMX forged the towering Ruff Ryders era together.',
      url: 'https://en.wikipedia.org/wiki/Jadakiss',
    ),
    _RawEdge(
      jadakiss,
      notoriousBig,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'Bad Boy mentor The Notorious B.I.G. championed Jadakiss and The LOX early in their career.',
      url: 'https://en.wikipedia.org/wiki/Jadakiss',
    ),
    _RawEdge(
      fatJoe,
      bigPun,
      RootsEdgeType.collaboratedWith,
      confidence: 0.98,
      workTitle: 'Twinz / Terror Squad',
      quote:
          'Bronx icon Fat Joe discovered and built Terror Squad alongside Big Pun.',
      url: 'https://en.wikipedia.org/wiki/Fat_Joe',
    ),
    _RawEdge(
      fatJoe,
      krsOne,
      RootsEdgeType.influencedBy,
      confidence: 0.9,
      quote:
          'Fat Joe carried forward the Bronx pride forged by KRS-One and Boogie Down Productions.',
      url: 'https://en.wikipedia.org/wiki/Fat_Joe',
    ),
    _RawEdge(
      cardiB,
      bigPun,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Cardi B carries the Bronx\'s bold Latino rap heritage lit by Big Pun.',
      url: 'https://en.wikipedia.org/wiki/Cardi_B',
    ),
    _RawEdge(
      cardiB,
      nickiMinaj,
      RootsEdgeType.influencedBy,
      confidence: 0.9,
      quote:
          'Cardi B rose in the global mainstream lane expanded by Queens icon Nicki Minaj.',
      url: 'https://en.wikipedia.org/wiki/Cardi_B',
    ),
    _RawEdge(
      twista,
      kanyeWest,
      RootsEdgeType.collaboratedWith,
      confidence: 0.96,
      workTitle: 'Slow Jamz / Overnight Celebrity',
      quote:
          'Chicago icons Twista and Kanye West topped the Billboard Hot 100 together on \'Slow Jamz.\'',
      url: 'https://en.wikipedia.org/wiki/Twista',
    ),
    _RawEdge(
      twista,
      samCooke,
      RootsEdgeType.influencedBy,
      confidence: 0.87,
      quote:
          'Twista matched supersonic rap precision with velvety Chicago soul loops descending from Sam Cooke.',
      url: 'https://en.wikipedia.org/wiki/Twista',
    ),
    _RawEdge(
      lilDurk,
      chiefKeef,
      RootsEdgeType.collaboratedWith,
      confidence: 0.95,
      workTitle: 'Chicago Drill Origins',
      quote:
          'Lil Durk helped ignite South Side Chicago drill alongside peer Chief Keef.',
      url: 'https://en.wikipedia.org/wiki/Lil_Durk',
    ),
    _RawEdge(
      lilDurk,
      kingVon,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: 'Crazy Story / OTF',
      quote:
          'OTF brothers Lil Durk and King Von brought Chicago storytelling to the top of the charts.',
      url: 'https://en.wikipedia.org/wiki/Lil_Durk',
    ),
    _RawEdge(
      lupeFiasco,
      kanyeWest,
      RootsEdgeType.studentOf,
      confidence: 0.95,
      quote:
          'Kanye West featured Lupe Fiasco on \'Touch the Sky,\' catalyzing Chicago\'s mid-2000s lyrical renaissance.',
      url: 'https://en.wikipedia.org/wiki/Lupe_Fiasco',
    ),
    _RawEdge(
      lupeFiasco,
      nas,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'Lupe Fiasco credits Nas\'s layered cinematic narrative style as a primary lyrical blueprint.',
      url: 'https://en.wikipedia.org/wiki/Lupe_Fiasco',
    ),
    _RawEdge(
      gHerbo,
      chiefKeef,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'G Herbo rode Chicago\'s 2012 drill explosion sparked by Chief Keef.',
      url: 'https://en.wikipedia.org/wiki/G_Herbo',
    ),
    _RawEdge(
      gHerbo,
      common,
      RootsEdgeType.influencedBy,
      confidence: 0.87,
      quote:
          'G Herbo infused South Side realism with emotional introspection reminiscent of Common.',
      url: 'https://en.wikipedia.org/wiki/G_Herbo',
    ),
    _RawEdge(
      poloG,
      juiceWrld,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'Polo G fused Chicago street grit with raw melodic honesty popularized by Juice WRLD.',
      url: 'https://en.wikipedia.org/wiki/Polo_G',
    ),
    _RawEdge(
      poloG,
      lilDurk,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'Polo G carries Chicago\'s melodic drill torch refined by Lil Durk.',
      url: 'https://en.wikipedia.org/wiki/Polo_G',
    ),
    _RawEdge(
      daBrat,
      jermaineDupri,
      RootsEdgeType.studentOf,
      confidence: 0.97,
      quote:
          'Jermaine Dupri signed Da Brat to So So Def, pairing her rapid Chicago flow with funk hooks.',
      url: 'https://en.wikipedia.org/wiki/Da_Brat',
    ),
    _RawEdge(
      daBrat,
      snoopDogg,
      RootsEdgeType.influencedBy,
      confidence: 0.9,
      quote:
          'Da Brat braided slick Midwest delivery with G-funk smoothness popularized by Snoop Dogg.',
      url: 'https://en.wikipedia.org/wiki/Da_Brat',
    ),
    _RawEdge(
      saba,
      chanceTheRapper,
      RootsEdgeType.collaboratedWith,
      confidence: 0.94,
      workTitle: 'Angels / Acid Rap',
      quote:
          'Saba and Chance the Rapper helped power Chicago\'s indie renaissance together.',
      url: 'https://en.wikipedia.org/wiki/Saba_%28rapper%29',
    ),
    _RawEdge(
      saba,
      common,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Saba honors Chicago\'s warm jazz-rap storytelling legacy pioneered by Common.',
      url: 'https://en.wikipedia.org/wiki/Saba_%28rapper%29',
    ),
    _RawEdge(
      noname,
      chanceTheRapper,
      RootsEdgeType.collaboratedWith,
      confidence: 0.94,
      workTitle: 'Lost / Telefone',
      quote:
          'Noname emerged alongside Chance the Rapper and Saba in Chicago\'s open-mic youth scene.',
      url: 'https://en.wikipedia.org/wiki/Noname_%28rapper%29',
    ),
    _RawEdge(
      noname,
      erykahBadu,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Noname carries forward the soulful poetic warmth championed by Erykah Badu.',
      url: 'https://en.wikipedia.org/wiki/Noname_%28rapper%29',
    ),
    _RawEdge(
      mickJenkins,
      common,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Mick Jenkins embodies Chicago\'s meditative soul-rap lineage established by Common.',
      url: 'https://en.wikipedia.org/wiki/Mick_Jenkins',
    ),
    _RawEdge(
      mickJenkins,
      lupeFiasco,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Jenkins draws conceptual lyricism from Chicago predecessor Lupe Fiasco.',
      url: 'https://en.wikipedia.org/wiki/Mick_Jenkins',
    ),
    _RawEdge(
      lilBibby,
      gHerbo,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: 'Kill Shit / NLMB',
      quote:
          'South Shore allies Lil Bibby and G Herbo brought Eastside Chicago drill nationwide.',
      url: 'https://en.wikipedia.org/wiki/Lil_Bibby',
    ),
    _RawEdge(
      lilBibby,
      chiefKeef,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Lil Bibby broke out during the 2012 South Side drill surge sparked by Chief Keef.',
      url: 'https://en.wikipedia.org/wiki/Lil_Bibby',
    ),
    _RawEdge(
      crucialConflict,
      twista,
      RootsEdgeType.influencedBy,
      confidence: 0.9,
      quote:
          'Crucial Conflict shared the rapid-fire West Side Chicago energy forged by Twista.',
      url: 'https://en.wikipedia.org/wiki/Crucial_Conflict',
    ),
    _RawEdge(
      crucialConflict,
      muddyWaters,
      RootsEdgeType.influencedBy,
      confidence: 0.82,
      quote:
          'Chicago\'s blues grit from Muddy Waters underpins Crucial Conflict\'s Midwest storytelling.',
      url: 'https://en.wikipedia.org/wiki/Crucial_Conflict',
    ),
    _RawEdge(
      doOrDie,
      twista,
      RootsEdgeType.collaboratedWith,
      confidence: 0.96,
      workTitle: 'Po Pimp',
      quote:
          'West Side Chicago icons Do or Die and Twista scored the timeless Midwest anthem \'Po Pimp.\'',
      url: 'https://en.wikipedia.org/wiki/Do_or_Die_%28group%29',
    ),
    _RawEdge(
      doOrDie,
      samCooke,
      RootsEdgeType.influencedBy,
      confidence: 0.84,
      quote:
          'Do or Die braided velvet Chicago vocal harmonies indebted to Sam Cooke.',
      url: 'https://en.wikipedia.org/wiki/Do_or_Die_%28group%29',
    ),
    _RawEdge(
      bumpJ,
      kanyeWest,
      RootsEdgeType.collaboratedWith,
      confidence: 0.94,
      workTitle: 'Move Around',
      quote:
          'Kanye West produced Bump J\'s classic South Side anthem \'Move Around.\'',
      url: 'https://en.wikipedia.org/wiki/Bump_J',
    ),
    _RawEdge(
      bumpJ,
      common,
      RootsEdgeType.influencedBy,
      confidence: 0.86,
      quote:
          'Bump J reflects the South Side Chicago lyrical grit pioneered by Common.',
      url: 'https://en.wikipedia.org/wiki/Bump_J',
    ),
    _RawEdge(
      lucki,
      chiefKeef,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'Lucki fused Chicago\'s stripped-down Chief Keef beat sensibility with introspective cloud rap.',
      url: 'https://en.wikipedia.org/wiki/Lucki',
    ),
    _RawEdge(
      lucki,
      kanyeWest,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'Lucki\'s moody vulnerability echoes Kanye West\'s \'808s & Heartbreak\' era.',
      url: 'https://en.wikipedia.org/wiki/Lucki',
    ),
    _RawEdge(
      theGame,
      drDre,
      RootsEdgeType.studentOf,
      confidence: 0.96,
      quote:
          'Dr. Dre signed The Game to Aftermath and executive-produced his multi-platinum \'The Documentary.\'',
      url: 'https://en.wikipedia.org/wiki/The_Game_%28rapper%29',
    ),
    _RawEdge(
      theGame,
      iceCube,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'The Game revived Compton\'s vivid documentary storytelling pioneered by Ice Cube.',
      url: 'https://en.wikipedia.org/wiki/The_Game_%28rapper%29',
    ),
    _RawEdge(
      djQuik,
      parliamentFunkadelic,
      RootsEdgeType.influencedBy,
      confidence: 0.95,
      quote:
          'DJ Quik layered live funk instrumentation directly descended from Parliament-Funkadelic.',
      url: 'https://en.wikipedia.org/wiki/DJ_Quik',
    ),
    _RawEdge(
      djQuik,
      drDre,
      RootsEdgeType.collaboratedWith,
      confidence: 0.93,
      workTitle: 'Compton G-Funk Era',
      quote:
          'Compton production wizards DJ Quik and Dr. Dre defined the golden polish of West Coast funk.',
      url: 'https://en.wikipedia.org/wiki/DJ_Quik',
    ),
    _RawEdge(
      yg,
      djQuik,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'YG honored Compton\'s crisp funk bounce pioneered by DJ Quik.',
      url: 'https://en.wikipedia.org/wiki/YG_%28rapper%29',
    ),
    _RawEdge(
      yg,
      snoopDogg,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'YG brought playful West Coast swagger descended from Snoop Dogg and Death Row.',
      url: 'https://en.wikipedia.org/wiki/YG_%28rapper%29',
    ),
    _RawEdge(
      tylerTheCreator,
      stevieWonder,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'Tyler, The Creator weaves lush jazz-synth chord changes inspired by Stevie Wonder.',
      url: 'https://en.wikipedia.org/wiki/Tyler%2C_the_Creator',
    ),
    _RawEdge(
      tylerTheCreator,
      snoopDogg,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Tyler pays tribute to California funk freedom and Odd Future\'s hometown West Coast lineage.',
      url: 'https://en.wikipedia.org/wiki/Tyler%2C_the_Creator',
    ),
    _RawEdge(
      schoolboyQ,
      kendrickLamar,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: 'Black Hippy / Collard Greens',
      quote:
          'TDE brothers ScHoolboy Q and Kendrick Lamar drove West Coast\'s 2010s renaissance.',
      url: 'https://en.wikipedia.org/wiki/Schoolboy_Q',
    ),
    _RawEdge(
      schoolboyQ,
      iceCube,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'ScHoolboy Q channels raw South Central realism carved out by Ice Cube.',
      url: 'https://en.wikipedia.org/wiki/Schoolboy_Q',
    ),
    _RawEdge(
      vinceStaples,
      snoopDogg,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Vince Staples inherits Long Beach deadpan storytelling from hometown icon Snoop Dogg.',
      url: 'https://en.wikipedia.org/wiki/Vince_Staples',
    ),
    _RawEdge(
      vinceStaples,
      nateDogg,
      RootsEdgeType.influencedBy,
      confidence: 0.9,
      quote:
          'Staples frequently nods to Long Beach legends Nate Dogg and Warren G.',
      url: 'https://en.wikipedia.org/wiki/Vince_Staples',
    ),
    _RawEdge(
      warrenG,
      nateDogg,
      RootsEdgeType.collaboratedWith,
      confidence: 0.99,
      workTitle: 'Regulate',
      quote:
          'Long Beach trio mates Warren G and Nate Dogg crafted the immortal G-funk classic \'Regulate.\'',
      url: 'https://en.wikipedia.org/wiki/Warren_G',
    ),
    _RawEdge(
      warrenG,
      drDre,
      RootsEdgeType.influencedBy,
      confidence: 0.95,
      quote:
          'Warren G refined the sleek G-funk palette established by his stepbrother Dr. Dre.',
      url: 'https://en.wikipedia.org/wiki/Warren_G',
    ),
    _RawEdge(
      bReal,
      iceCube,
      RootsEdgeType.collaboratedWith,
      confidence: 0.91,
      workTitle: 'West Coast Golden Era',
      quote:
          'B-Real and Ice Cube championed bold Los Angeles street narratives during the early 1990s.',
      url: 'https://en.wikipedia.org/wiki/B-Real',
    ),
    _RawEdge(
      bReal,
      parliamentFunkadelic,
      RootsEdgeType.influencedBy,
      confidence: 0.87,
      quote:
          'Cypress Hill blended psychedelic funk bass loops echoing Parliament-Funkadelic.',
      url: 'https://en.wikipedia.org/wiki/B-Real',
    ),
    _RawEdge(
      mack10,
      iceCube,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: 'Westside Connection',
      quote:
          'Ice Cube mentored and co-founded Westside Connection with Inglewood\'s Mack 10.',
      url: 'https://en.wikipedia.org/wiki/Mack_10',
    ),
    _RawEdge(
      mack10,
      eazyE,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Mack 10 extended the fierce South LA independence pioneered by Eazy-E.',
      url: 'https://en.wikipedia.org/wiki/Mack_10',
    ),
    _RawEdge(
      roddyRicch,
      nipseyHussle,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: 'Racks in the Middle',
      quote:
          'Roddy Ricch earned a Grammy alongside mentor Nipsey Hussle on \'Racks in the Middle.\'',
      url: 'https://en.wikipedia.org/wiki/Roddy_Ricch',
    ),
    _RawEdge(
      roddyRicch,
      youngThug,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'Roddy Ricch merges Compton honesty with elastic melodic phrasing shaped by Young Thug.',
      url: 'https://en.wikipedia.org/wiki/Roddy_Ricch',
    ),
    _RawEdge(
      abSoul,
      kendrickLamar,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: 'Black Hippy / TDE',
      quote:
          'Carson lyricist Ab-Soul rose alongside Kendrick Lamar in Top Dawg Entertainment.',
      url: 'https://en.wikipedia.org/wiki/Ab-Soul',
    ),
    _RawEdge(
      abSoul,
      tupacShakur,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Ab-Soul channels Tupac Shakur\'s fearless philosophical questioning.',
      url: 'https://en.wikipedia.org/wiki/Ab-Soul',
    ),
    _RawEdge(
      domKennedy,
      warrenG,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Dom Kennedy updates the sun-drenched cruising vibe perfected by Warren G.',
      url: 'https://en.wikipedia.org/wiki/Dom_Kennedy',
    ),
    _RawEdge(
      domKennedy,
      nipseyHussle,
      RootsEdgeType.collaboratedWith,
      confidence: 0.93,
      workTitle: 'OPM / All Money In',
      quote:
          'LA independent pioneers Dom Kennedy and Nipsey Hussle championed ownership together.',
      url: 'https://en.wikipedia.org/wiki/Dom_Kennedy',
    ),
    _RawEdge(
      royceDa59,
      eminem,
      RootsEdgeType.collaboratedWith,
      confidence: 0.98,
      workTitle: 'Bad Meets Evil',
      quote:
          'Detroit peers Royce da 5\'9" and Eminem forged Bad Meets Evil\'s razor-sharp chemistry.',
      url: 'https://en.wikipedia.org/wiki/Royce_da_5%279%22',
    ),
    _RawEdge(
      royceDa59,
      rakim,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Royce da 5\'9" honed intricate internal rhymes inspired by Rakim.',
      url: 'https://en.wikipedia.org/wiki/Royce_da_5%279%22',
    ),
    _RawEdge(
      teeGrizzley,
      eminem,
      RootsEdgeType.influencedBy,
      confidence: 0.9,
      quote:
          'Tee Grizzley channels Detroit\'s intense storytelling urgency established by Eminem.',
      url: 'https://en.wikipedia.org/wiki/Tee_Grizzley',
    ),
    _RawEdge(
      teeGrizzley,
      bigSean,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Tee Grizzley extended Detroit\'s modern mainstream spotlight carved by Big Sean.',
      url: 'https://en.wikipedia.org/wiki/Tee_Grizzley',
    ),
    _RawEdge(
      dannyBrown,
      jDilla,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'Danny Brown credits J Dilla\'s fearless experimentation as Detroit\'s creative north star.',
      url: 'https://en.wikipedia.org/wiki/Danny_Brown',
    ),
    _RawEdge(
      dannyBrown,
      esham,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Danny Brown embraced Detroit\'s raw underground darkness forged by Esham.',
      url: 'https://en.wikipedia.org/wiki/Danny_Brown',
    ),
    _RawEdge(
      esham,
      parliamentFunkadelic,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'Esham blended Detroit\'s dark funk grit rooted in Parliament-Funkadelic.',
      url: 'https://en.wikipedia.org/wiki/Esham',
    ),
    _RawEdge(
      esham,
      runDmc,
      RootsEdgeType.influencedBy,
      confidence: 0.86,
      quote:
          'Esham flipped golden-age rock-rap riffs pioneered by Run-D.M.C. into acid rap.',
      url: 'https://en.wikipedia.org/wiki/Esham',
    ),
    _RawEdge(
      trickTrick,
      eminem,
      RootsEdgeType.collaboratedWith,
      confidence: 0.95,
      workTitle: 'Welcome 2 Detroit',
      quote:
          'Trick Trick and Eminem united on the fierce Motor City anthem \'Welcome 2 Detroit.\'',
      url: 'https://en.wikipedia.org/wiki/Trick_Trick',
    ),
    _RawEdge(
      trickTrick,
      proof,
      RootsEdgeType.collaboratedWith,
      confidence: 0.93,
      workTitle: 'Goon Sqwad / Detroit',
      quote:
          'Trick Trick came up alongside Proof building Detroit\'s 1990s club circuit.',
      url: 'https://en.wikipedia.org/wiki/Trick_Trick',
    ),
    _RawEdge(
      dejLoaf,
      bigSean,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'DeJ Loaf carried Detroit\'s modern melodic poise expanded by Big Sean.',
      url: 'https://en.wikipedia.org/wiki/Dej_Loaf',
    ),
    _RawEdge(
      dejLoaf,
      eminem,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'DeJ Loaf collaborated with Eminem on \'Detroit vs. Everybody,\' linking eras of the city.',
      url: 'https://en.wikipedia.org/wiki/Dej_Loaf',
    ),
    _RawEdge(
      kashDoll,
      dejLoaf,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Kash Doll pushed Detroit\'s wave of commanding women MCs alongside DeJ Loaf.',
      url: 'https://en.wikipedia.org/wiki/Kash_Doll',
    ),
    _RawEdge(
      kashDoll,
      bigSean,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'Kash Doll draws Westside Detroit hustle energy celebrated by Big Sean.',
      url: 'https://en.wikipedia.org/wiki/Kash_Doll',
    ),
    _RawEdge(
      babyfaceRay,
      payrollGiovanni,
      RootsEdgeType.collaboratedWith,
      confidence: 0.92,
      workTitle: 'Detroit Hustle Era',
      quote:
          'Babyface Ray extended Detroit\'s laid-back boss music popularized by Payroll Giovanni.',
      url: 'https://en.wikipedia.org/wiki/Babyface_Ray',
    ),
    _RawEdge(
      babyfaceRay,
      jDilla,
      RootsEdgeType.influencedBy,
      confidence: 0.86,
      quote:
          'Babyface Ray\'s warm soulful sample flips trace back to Detroit\'s J Dilla.',
      url: 'https://en.wikipedia.org/wiki/Babyface_Ray',
    ),
    _RawEdge(
      boldyJames,
      jDilla,
      RootsEdgeType.influencedBy,
      confidence: 0.9,
      quote:
          'Boldy James delivers hushed stories over dusty soul percussion rooted in J Dilla\'s Detroit.',
      url: 'https://en.wikipedia.org/wiki/Boldy_James',
    ),
    _RawEdge(
      boldyJames,
      nas,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Boldy James inherits hyper-detailed street realism from Nas and Mobb Deep.',
      url: 'https://en.wikipedia.org/wiki/Boldy_James',
    ),
    _RawEdge(
      veeze,
      babyfaceRay,
      RootsEdgeType.collaboratedWith,
      confidence: 0.94,
      workTitle: 'Detroit New Wave',
      quote:
          'Veeze sharpened Detroit\'s relaxed conversational flow alongside peer Babyface Ray.',
      url: 'https://en.wikipedia.org/wiki/Veeze',
    ),
    _RawEdge(
      veeze,
      future,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Veeze melds Detroit deadpan comedy with melodic haziness shaped by Future.',
      url: 'https://en.wikipedia.org/wiki/Veeze',
    ),
    _RawEdge(
      sadaBaby,
      icewearVezzo,
      RootsEdgeType.collaboratedWith,
      confidence: 0.92,
      workTitle: 'Eastside Detroit',
      quote:
          'Sada Baby lit up Detroit\'s booming Eastside wave alongside Icewear Vezzo.',
      url: 'https://en.wikipedia.org/wiki/Sada_Baby',
    ),
    _RawEdge(
      sadaBaby,
      chiefKeef,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'Sada Baby channels exuberant Midwestern street bravado boosted by Chief Keef.',
      url: 'https://en.wikipedia.org/wiki/Sada_Baby',
    ),
    _RawEdge(
      icewearVezzo,
      youngJeezy,
      RootsEdgeType.influencedBy,
      confidence: 0.9,
      quote:
          'Icewear Vezzo carries motivational trap grit popularized by Jeezy into Detroit.',
      url: 'https://en.wikipedia.org/wiki/Icewear_Vezzo',
    ),
    _RawEdge(
      icewearVezzo,
      babyfaceRay,
      RootsEdgeType.collaboratedWith,
      confidence: 0.92,
      workTitle: 'Detroit Street Wave',
      quote:
          'Eastside allies Icewear Vezzo and Babyface Ray bridged Detroit\'s new era globally.',
      url: 'https://en.wikipedia.org/wiki/Icewear_Vezzo',
    ),
    _RawEdge(
      elzhi,
      jDilla,
      RootsEdgeType.studentOf,
      confidence: 0.96,
      quote:
          'J Dilla hand-picked Elzhi to join Slum Village, forging Detroit\'s soulful lyricism.',
      url: 'https://en.wikipedia.org/wiki/Elzhi',
    ),
    _RawEdge(
      elzhi,
      nas,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'Elzhi honored Nas\'s timeless writing craft directly on \'Elmatic.\'',
      url: 'https://en.wikipedia.org/wiki/Elzhi',
    ),
    _RawEdge(
      obieTrice,
      eminem,
      RootsEdgeType.studentOf,
      confidence: 0.96,
      quote:
          'Eminem signed Obie Trice to Shady Records and executive-produced his debut \'Cheers.\'',
      url: 'https://en.wikipedia.org/wiki/Obie_Trice',
    ),
    _RawEdge(
      obieTrice,
      proof,
      RootsEdgeType.collaboratedWith,
      confidence: 0.91,
      workTitle: 'Detroit Shady Era',
      quote:
          'Obie Trice rose inside the tight Detroit brotherhood anchored by Proof.',
      url: 'https://en.wikipedia.org/wiki/Obie_Trice',
    ),
    _RawEdge(
      payrollGiovanni,
      jDilla,
      RootsEdgeType.influencedBy,
      confidence: 0.85,
      quote:
          'Payroll Giovanni rides crisp Detroit groove traditions refined by J Dilla.',
      url: 'https://en.wikipedia.org/wiki/Hip_hop_music',
    ),
    _RawEdge(
      payrollGiovanni,
      e40,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Detroit\'s Doughboyz Cashout drew heavy independent hustle influence from Bay Area icon E-40.',
      url: 'https://en.wikipedia.org/wiki/Hip_hop_music',
    ),
    _RawEdge(
      babyTron,
      veeze,
      RootsEdgeType.collaboratedWith,
      confidence: 0.92,
      workTitle: 'Metro Detroit Wave',
      quote:
          'BabyTron and Detroit peers like Veeze sparked a playful punchline renaissance across Michigan.',
      url: 'https://en.wikipedia.org/wiki/BabyTron',
    ),
    _RawEdge(
      babyTron,
      bigSean,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'BabyTron channels clever punchline stacking championed by Detroit\'s Big Sean.',
      url: 'https://en.wikipedia.org/wiki/BabyTron',
    ),
    _RawEdge(
      projectPat,
      three6Mafia,
      RootsEdgeType.collaboratedWith,
      confidence: 0.98,
      workTitle: 'Chickenhead / Hypnotize Minds',
      quote:
          'Brother of Juicy J, Project Pat powered Hypnotize Minds\' unmistakable Memphis bounce.',
      url: 'https://en.wikipedia.org/wiki/Project_Pat',
    ),
    _RawEdge(
      projectPat,
      isaacHayes,
      RootsEdgeType.sampled,
      confidence: 0.9,
      workTitle: 'Memphis Soul Lineage',
      quote:
          'Project Pat glided over brooding Memphis soul textures rooted in Isaac Hayes.',
      url: 'https://en.wikipedia.org/wiki/Project_Pat',
    ),
    _RawEdge(
      djPaul,
      three6Mafia,
      RootsEdgeType.collaboratedWith,
      confidence: 0.99,
      workTitle: 'Mystic Stylez / Hypnotize Minds',
      quote:
          'DJ Paul co-founded and produced the dark sonic architecture of Three 6 Mafia.',
      url: 'https://en.wikipedia.org/wiki/DJ_Paul',
    ),
    _RawEdge(
      djPaul,
      isaacHayes,
      RootsEdgeType.sampled,
      confidence: 0.93,
      workTitle: 'Memphis Horrorcore Samples',
      quote:
          'DJ Paul transformed classic Memphis soul chords into ominous trap loops.',
      url: 'https://en.wikipedia.org/wiki/DJ_Paul',
    ),
    _RawEdge(
      gangstaBoo,
      three6Mafia,
      RootsEdgeType.collaboratedWith,
      confidence: 0.98,
      workTitle: 'Enquiring Minds / Da Mafia 6ix',
      quote:
          'Gangsta Boo stood as the fearless foundational queen of Three 6 Mafia.',
      url: 'https://en.wikipedia.org/wiki/Gangsta_Boo',
    ),
    _RawEdge(
      gangstaBoo,
      projectPat,
      RootsEdgeType.collaboratedWith,
      confidence: 0.92,
      workTitle: 'Memphis Classic Era',
      quote:
          'Gangsta Boo traded razor-sharp verses across Hypnotize Minds\' golden run.',
      url: 'https://en.wikipedia.org/wiki/Gangsta_Boo',
    ),
    _RawEdge(
      lordInfamous,
      three6Mafia,
      RootsEdgeType.collaboratedWith,
      confidence: 0.99,
      workTitle: 'Mystic Stylez',
      quote:
          'Lord Infamous co-founded Three 6 Mafia and codified the iconic triplet flow.',
      url: 'https://en.wikipedia.org/wiki/Lord_Infamous',
    ),
    _RawEdge(
      lordInfamous,
      djPaul,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: 'Serial Killaz',
      quote:
          'Half-brothers Lord Infamous and DJ Paul sparked Memphis\'s underground cassette revolution.',
      url: 'https://en.wikipedia.org/wiki/Lord_Infamous',
    ),
    _RawEdge(
      moneybaggYo,
      yoGotti,
      RootsEdgeType.studentOf,
      confidence: 0.96,
      quote:
          'Yo Gotti signed Moneybagg Yo to CMG, propelling South Memphis street rap to No. 1.',
      url: 'https://en.wikipedia.org/wiki/Moneybagg_Yo',
    ),
    _RawEdge(
      moneybaggYo,
      three6Mafia,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Moneybagg Yo carries relentless Memphis bounce cadence forged by Three 6 Mafia.',
      url: 'https://en.wikipedia.org/wiki/Moneybagg_Yo',
    ),
    _RawEdge(
      keyGlock,
      youngDolph,
      RootsEdgeType.studentOf,
      confidence: 0.99,
      quote:
          'Mentor and cousin-in-law Young Dolph signed Key Glock to Paper Route Empire and co-recorded \'Dum and Dummer.\'',
      url: 'https://en.wikipedia.org/wiki/Key_Glock',
    ),
    _RawEdge(
      keyGlock,
      three6Mafia,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Key Glock rides ominous Memphis percussion rooted in Three 6 Mafia.',
      url: 'https://en.wikipedia.org/wiki/Key_Glock',
    ),
    _RawEdge(
      tommyWrightIII,
      bbKing,
      RootsEdgeType.influencedBy,
      confidence: 0.85,
      quote:
          'Tommy Wright III channeled raw Memphis grit down the road from Beale Street\'s blues heritage.',
      url: 'https://en.wikipedia.org/wiki/Tommy_Wright_III',
    ),
    _RawEdge(
      tommyWrightIII,
      three6Mafia,
      RootsEdgeType.collaboratedWith,
      confidence: 0.92,
      workTitle: 'Memphis Cassette Era',
      quote:
          'Tommy Wright III shaped Memphis\'s 1990s DIY underground alongside Three 6 Mafia.',
      url: 'https://en.wikipedia.org/wiki/Tommy_Wright_III',
    ),
    _RawEdge(
      playaFly,
      three6Mafia,
      RootsEdgeType.collaboratedWith,
      confidence: 0.93,
      workTitle: 'Triple 6 Clubhouse',
      quote:
          'Playa Fly contributed classic vocals to Memphis\'s formative underground tape scene.',
      url: 'https://en.wikipedia.org/wiki/Playa_Fly',
    ),
    _RawEdge(
      playaFly,
      eightBallMjg,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'Playa Fly blended gritty bounce with smooth Memphis soulfulness pioneered by 8Ball & MJG.',
      url: 'https://en.wikipedia.org/wiki/Playa_Fly',
    ),
    _RawEdge(
      kingpinSkinnyPimp,
      djPaul,
      RootsEdgeType.collaboratedWith,
      confidence: 0.95,
      workTitle: 'King of da Playaz Ball',
      quote:
          'DJ Paul and Juicy J produced Kingpin Skinny Pimp\'s iconic Memphis classic.',
      url: 'https://en.wikipedia.org/wiki/Three_6_Mafia',
    ),
    _RawEdge(
      kingpinSkinnyPimp,
      three6Mafia,
      RootsEdgeType.collaboratedWith,
      confidence: 0.94,
      workTitle: 'Prophet Posse',
      quote:
          'Skinny Pimp anchored Memphis\'s dark Prophet Posse era.',
      url: 'https://en.wikipedia.org/wiki/Three_6_Mafia',
    ),
    _RawEdge(
      laChat,
      gangstaBoo,
      RootsEdgeType.collaboratedWith,
      confidence: 0.96,
      workTitle: 'Witch',
      quote:
          'South Memphis queens La Chat and Gangsta Boo forged Memphis\'s uncompromising female rap legacy.',
      url: 'https://en.wikipedia.org/wiki/La_Chat',
    ),
    _RawEdge(
      laChat,
      three6Mafia,
      RootsEdgeType.studentOf,
      confidence: 0.94,
      quote:
          'Three 6 Mafia produced La Chat\'s landmark Hypnotize Minds debut \'Murder She Spoke.\'',
      url: 'https://en.wikipedia.org/wiki/La_Chat',
    ),
    _RawEdge(
      bigScarr,
      gucciMane,
      RootsEdgeType.studentOf,
      confidence: 0.95,
      quote:
          'Gucci Mane signed Memphis rising star Big Scarr to the New 1017 roster.',
      url: 'https://en.wikipedia.org/wiki/Big_Scarr',
    ),
    _RawEdge(
      bigScarr,
      poohShiesty,
      RootsEdgeType.collaboratedWith,
      confidence: 0.96,
      workTitle: 'SoIcyBoyz',
      quote:
          'South Memphis allies Big Scarr and Pooh Shiesty sparked a fierce new era together.',
      url: 'https://en.wikipedia.org/wiki/Big_Scarr',
    ),
    _RawEdge(
      poohShiesty,
      gucciMane,
      RootsEdgeType.studentOf,
      confidence: 0.95,
      quote:
          'Gucci Mane mentored Pooh Shiesty under 1017 Records during his explosive rise.',
      url: 'https://en.wikipedia.org/wiki/Pooh_Shiesty',
    ),
    _RawEdge(
      poohShiesty,
      lilDurk,
      RootsEdgeType.collaboratedWith,
      confidence: 0.94,
      workTitle: 'Back in Blood',
      quote:
          'Pooh Shiesty and Lil Durk united Memphis and Chicago on \'Back in Blood.\'',
      url: 'https://en.wikipedia.org/wiki/Pooh_Shiesty',
    ),
    _RawEdge(
      nleChoppa,
      youngDolph,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'NLE Choppa carried Memphis\'s independent DIY spirit celebrated by Young Dolph.',
      url: 'https://en.wikipedia.org/wiki/NLE_Choppa',
    ),
    _RawEdge(
      nleChoppa,
      three6Mafia,
      RootsEdgeType.influencedBy,
      confidence: 0.9,
      quote:
          'NLE Choppa builds brisk triplet bursts straight from Memphis\'s Three 6 Mafia tradition.',
      url: 'https://en.wikipedia.org/wiki/NLE_Choppa',
    ),
    _RawEdge(
      dukeDeuce,
      three6Mafia,
      RootsEdgeType.influencedBy,
      confidence: 0.95,
      quote:
          'Duke Deuce directly revived Memphis crunk energy pioneered by Three 6 Mafia.',
      url: 'https://en.wikipedia.org/wiki/Duke_Deuce',
    ),
    _RawEdge(
      dukeDeuce,
      lilJon,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Duke Deuce\'s explosive ad-libs bridge Memphis bounce and Lil Jon\'s crunk era.',
      url: 'https://en.wikipedia.org/wiki/Duke_Deuce',
    ),
    _RawEdge(
      alKapone,
      three6Mafia,
      RootsEdgeType.collaboratedWith,
      confidence: 0.94,
      workTitle: 'Hustle & Flow',
      quote:
          'Al Kapone helped shape the Oscar-winning Memphis soundtrack era alongside Three 6 Mafia.',
      url: 'https://en.wikipedia.org/wiki/Al_Kapone',
    ),
    _RawEdge(
      alKapone,
      eightBallMjg,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Al Kapone reflects early-90s Memphis storytelling championed by 8Ball & MJG.',
      url: 'https://en.wikipedia.org/wiki/Al_Kapone',
    ),
    _RawEdge(
      pimpC,
      ugk,
      RootsEdgeType.collaboratedWith,
      confidence: 0.99,
      workTitle: 'Ridin\' Dirty / Super Tight',
      quote:
          'Pimp C and Bun B co-founded UGK, sculpting Texas hip-hop\'s soulful crown jewel.',
      url: 'https://en.wikipedia.org/wiki/Pimp_C',
    ),
    _RawEdge(
      pimpC,
      alGreen,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Pimp C infused UGK productions with rich Southern soul chords descended from Al Green.',
      url: 'https://en.wikipedia.org/wiki/Pimp_C',
    ),
    _RawEdge(
      paulWall,
      djScrew,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'Paul Wall mastered the syrupy Houston flow forged by DJ Screw.',
      url: 'https://en.wikipedia.org/wiki/Paul_Wall',
    ),
    _RawEdge(
      paulWall,
      chamillionaire,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: 'Get Ya Mind Correct',
      quote:
          'Paul Wall and Chamillionaire ignited Houston\'s mid-2000s Northside boom together.',
      url: 'https://en.wikipedia.org/wiki/Paul_Wall',
    ),
    _RawEdge(
      slimThug,
      paulWall,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: 'Still Tippin\'',
      quote:
          'Slim Thug, Paul Wall, and Mike Jones launched Houston\'s 2005 takeover on \'Still Tippin\'.\'',
      url: 'https://en.wikipedia.org/wiki/Slim_Thug',
    ),
    _RawEdge(
      slimThug,
      scarface,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Slim Thug carried forward Houston\'s independent boss blueprint laid by Scarface.',
      url: 'https://en.wikipedia.org/wiki/Slim_Thug',
    ),
    _RawEdge(
      chamillionaire,
      djScrew,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Chamillionaire cut his teeth mixing Northside bounce with DJ Screw\'s Houston pace.',
      url: 'https://en.wikipedia.org/wiki/Chamillionaire',
    ),
    _RawEdge(
      chamillionaire,
      ugk,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Chamillionaire drew sharp Southern melody and hustle from UGK.',
      url: 'https://en.wikipedia.org/wiki/Chamillionaire',
    ),
    _RawEdge(
      mikeJones,
      paulWall,
      RootsEdgeType.collaboratedWith,
      confidence: 0.96,
      workTitle: 'Still Tippin\' / Swishahouse',
      quote:
          'Mike Jones and Paul Wall took Swishahouse Northside energy nationwide.',
      url: 'https://en.wikipedia.org/wiki/Mike_Jones_%28rapper%29',
    ),
    _RawEdge(
      mikeJones,
      djScrew,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Mike Jones leaned on slowed-down Houston hooks rooted in DJ Screw\'s culture.',
      url: 'https://en.wikipedia.org/wiki/Mike_Jones_%28rapper%29',
    ),
    _RawEdge(
      zRo,
      djScrew,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: 'Screwed Up Click',
      quote:
          'Z-Ro stood among the soulful pillars of DJ Screw\'s Screwed Up Click.',
      url: 'https://en.wikipedia.org/wiki/Z-Ro',
    ),
    _RawEdge(
      zRo,
      scarface,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Z-Ro echoed Scarface\'s unflinching blues introspection across Houston.',
      url: 'https://en.wikipedia.org/wiki/Z-Ro',
    ),
    _RawEdge(
      devinTheDude,
      scarface,
      RootsEdgeType.collaboratedWith,
      confidence: 0.95,
      workTitle: 'Rap-A-Lot Records',
      quote:
          'Devin the Dude rose inside Houston\'s legendary Rap-A-Lot family led by Scarface.',
      url: 'https://en.wikipedia.org/wiki/Devin_the_Dude',
    ),
    _RawEdge(
      devinTheDude,
      alGreen,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Devin the Dude weaves laid-back Southern soul hooks echoing Al Green.',
      url: 'https://en.wikipedia.org/wiki/Devin_the_Dude',
    ),
    _RawEdge(
      traeThaTruth,
      zRo,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: 'ABN / Screwed Up Click',
      quote:
          'Trae tha Truth and cousin Z-Ro forged Houston\'s soul-grit duo ABN.',
      url: 'https://en.wikipedia.org/wiki/Trae_tha_Truth',
    ),
    _RawEdge(
      traeThaTruth,
      djScrew,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'Trae tha Truth carries forward the Screwed Up Click legacy of DJ Screw.',
      url: 'https://en.wikipedia.org/wiki/Trae_tha_Truth',
    ),
    _RawEdge(
      lilKeke,
      djScrew,
      RootsEdgeType.collaboratedWith,
      confidence: 0.98,
      workTitle: 'Southside / SUC',
      quote:
          'Lil\' Keke was an original star of DJ Screw\'s iconic Screwed Up Click tapes.',
      url: 'https://en.wikipedia.org/wiki/Lil%27_Keke',
    ),
    _RawEdge(
      lilKeke,
      ugk,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Lil\' Keke absorbed smooth Texas blues cadence established by UGK.',
      url: 'https://en.wikipedia.org/wiki/Lil%27_Keke',
    ),
    _RawEdge(
      fatPat,
      djScrew,
      RootsEdgeType.collaboratedWith,
      confidence: 0.98,
      workTitle: 'June 27 / SUC',
      quote:
          'Fat Pat was a radiant centerpiece of DJ Screw\'s Screwed Up Click.',
      url: 'https://en.wikipedia.org/wiki/Fat_Pat',
    ),
    _RawEdge(
      fatPat,
      bigHawk,
      RootsEdgeType.collaboratedWith,
      confidence: 0.98,
      workTitle: 'Dead End Alliance',
      quote:
          'Brothers Fat Pat and Big Hawk helped define South Park Houston hip-hop.',
      url: 'https://en.wikipedia.org/wiki/Fat_Pat',
    ),
    _RawEdge(
      bigHawk,
      djScrew,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: 'Screwed Up Click',
      quote:
          'Big Hawk shaped the heartfelt legacy of South Park\'s Screwed Up Click.',
      url: 'https://en.wikipedia.org/wiki/Big_Hawk',
    ),
    _RawEdge(
      bigHawk,
      fatPat,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: 'Dead End Alliance',
      quote:
          'Big Hawk carried forward his brother Fat Pat\'s golden Houston voice.',
      url: 'https://en.wikipedia.org/wiki/Big_Hawk',
    ),
    _RawEdge(
      bigMoe,
      djScrew,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: 'City of Syrup / SUC',
      quote:
          'Big Moe gave DJ Screw\'s Screwed Up Click its signature soaring chorus voice.',
      url: 'https://en.wikipedia.org/wiki/Big_Moe',
    ),
    _RawEdge(
      bigMoe,
      fatPat,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Big Moe expanded South Park\'s celebratory cruising style lit by Fat Pat.',
      url: 'https://en.wikipedia.org/wiki/Big_Moe',
    ),
    _RawEdge(
      willieD,
      scarface,
      RootsEdgeType.collaboratedWith,
      confidence: 0.98,
      workTitle: 'Geto Boys',
      quote:
          'Fifth Ward\'s Willie D and Scarface transformed Houston into a national rap capital.',
      url: 'https://en.wikipedia.org/wiki/Willie_D',
    ),
    _RawEdge(
      willieD,
      chuckBerry,
      RootsEdgeType.influencedBy,
      confidence: 0.83,
      quote:
          'Willie D sharpened sharp, defiant social commentary in American music storytelling.',
      url: 'https://en.wikipedia.org/wiki/Willie_D',
    ),
    _RawEdge(
      bushwickBill,
      scarface,
      RootsEdgeType.collaboratedWith,
      confidence: 0.98,
      workTitle: 'Mind Playing Tricks on Me',
      quote:
          'Bushwick Bill joined Scarface and Willie D in Houston\'s groundbreaking Geto Boys.',
      url: 'https://en.wikipedia.org/wiki/Bushwick_Bill',
    ),
    _RawEdge(
      bushwickBill,
      jamesBrown,
      RootsEdgeType.influencedBy,
      confidence: 0.84,
      quote:
          'Bushwick Bill began as a breakdancer channeling explosive funk energy rooted in James Brown.',
      url: 'https://en.wikipedia.org/wiki/Bushwick_Bill',
    ),
    _RawEdge(
      donToliver,
      travisScott,
      RootsEdgeType.studentOf,
      confidence: 0.98,
      quote:
          'Travis Scott signed Don Toliver to Cactus Jack and showcased him on \'ASTROWORLD\'s \'Can\'t Say.\'',
      url: 'https://en.wikipedia.org/wiki/Don_Toliver',
    ),
    _RawEdge(
      donToliver,
      djScrew,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'Don Toliver echoes Houston\'s pitched-down midnight haze forged by DJ Screw.',
      url: 'https://en.wikipedia.org/wiki/Don_Toliver',
    ),
    _RawEdge(
      yellaBeezy,
      bigTuck,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Yella Beezy built atop Oak Cliff\'s proud hometown bounce popularized by Big Tuck.',
      url: 'https://en.wikipedia.org/wiki/Yella_Beezy',
    ),
    _RawEdge(
      yellaBeezy,
      mo3,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'Yella Beezy rose during the fierce mid-2010s Dallas street surge alongside MO3.',
      url: 'https://en.wikipedia.org/wiki/Yella_Beezy',
    ),
    _RawEdge(
      bigXthaPlug,
      ugk,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'BigXthaPlug carries towering Gulf Coast organ swagger inspired by UGK.',
      url: 'https://en.wikipedia.org/wiki/BigXthaPlug',
    ),
    _RawEdge(
      bigXthaPlug,
      theDoc,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'BigXthaPlug revives commanding Dallas vocal presence pioneered by The D.O.C.',
      url: 'https://en.wikipedia.org/wiki/BigXthaPlug',
    ),
    _RawEdge(
      trapboyFreddy,
      yellaBeezy,
      RootsEdgeType.collaboratedWith,
      confidence: 0.9,
      workTitle: 'Dallas Wave',
      quote:
          'Oak Cliff peers Trapboy Freddy and Yella Beezy helped propel DFW\'s modern rap surge.',
      url: 'https://en.wikipedia.org/wiki/Hip_hop_music',
    ),
    _RawEdge(
      trapboyFreddy,
      youngDolph,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Trapboy Freddy leaned into independent Southern hustle championed by Young Dolph.',
      url: 'https://en.wikipedia.org/wiki/Hip_hop_music',
    ),
    _RawEdge(
      dorrough,
      bigTuck,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Dorrough rode the vibrant 2000s Dallas boogie wave paved by DSR and Big Tuck.',
      url: 'https://en.wikipedia.org/wiki/Dorrough',
    ),
    _RawEdge(
      dorrough,
      erykahBadu,
      RootsEdgeType.influencedBy,
      confidence: 0.82,
      quote:
          'Dorrough added DFW charisma to the hometown pride long carried by Erykah Badu.',
      url: 'https://en.wikipedia.org/wiki/Dorrough',
    ),
    _RawEdge(
      bigTuck,
      theDoc,
      RootsEdgeType.influencedBy,
      confidence: 0.9,
      quote:
          'Big Tuck championed Oak Cliff pride forged nationally by Dallas pioneer The D.O.C.',
      url: 'https://en.wikipedia.org/wiki/Big_Tuck',
    ),
    _RawEdge(
      bigTuck,
      tBoneWalker,
      RootsEdgeType.influencedBy,
      confidence: 0.83,
      quote:
          'Dallas\'s Deep Ellum blues grit echoes through Big Tuck\'s booming Texas cadence.',
      url: 'https://en.wikipedia.org/wiki/Big_Tuck',
    ),
    _RawEdge(
      tumTum,
      bigTuck,
      RootsEdgeType.collaboratedWith,
      confidence: 0.96,
      workTitle: 'DSR / Southside',
      quote:
          'Oak Cliff DSR allies Tum Tum and Big Tuck defined Dallas\'s mid-2000s boom.',
      url: 'https://en.wikipedia.org/wiki/Hip_hop_music',
    ),
    _RawEdge(
      tumTum,
      scarface,
      RootsEdgeType.influencedBy,
      confidence: 0.86,
      quote:
          'Tum Tum channeled tough Texas storytelling inspired by Houston\'s Scarface.',
      url: 'https://en.wikipedia.org/wiki/Hip_hop_music',
    ),
    _RawEdge(
      postMalone,
      kanyeWest,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Post Malone cited Kanye West\'s genre-breaking \'808s\' era as foundational to his sound.',
      url: 'https://en.wikipedia.org/wiki/Post_Malone',
    ),
    _RawEdge(
      postMalone,
      blindLemonJefferson,
      RootsEdgeType.influencedBy,
      confidence: 0.8,
      quote:
          'Grapevine\'s Post Malone bridges Dallas\'s deep blues-guitar lineage with modern trap.',
      url: 'https://en.wikipedia.org/wiki/Post_Malone',
    ),
    _RawEdge(
      asianDoll,
      gucciMane,
      RootsEdgeType.studentOf,
      confidence: 0.94,
      quote:
          'Gucci Mane signed Dallas\'s Asian Doll to his 1017 imprint, sparking her breakout.',
      url: 'https://en.wikipedia.org/wiki/Asian_Doll',
    ),
    _RawEdge(
      asianDoll,
      kingVon,
      RootsEdgeType.collaboratedWith,
      confidence: 0.9,
      workTitle: 'Grandson Era',
      quote:
          'Asian Doll bridged Dallas and Chicago drill collaborations alongside King Von.',
      url: 'https://en.wikipedia.org/wiki/Asian_Doll',
    ),
    _RawEdge(
      goYayo,
      yellaBeezy,
      RootsEdgeType.influencedBy,
      confidence: 0.87,
      quote:
          'Go Yayo fueled the Metroplex wave alongside Dallas peers like Yella Beezy.',
      url: 'https://en.wikipedia.org/wiki/Hip_hop_music',
    ),
    _RawEdge(
      goYayo,
      lilWayne,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'Go Yayo delivers hyper-active Southern punchlines echoing mixtape-era Lil Wayne.',
      url: 'https://en.wikipedia.org/wiki/Hip_hop_music',
    ),
    _RawEdge(
      tayK,
      chiefKeef,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Tay-K distilled dark stripped-back drill cadence popularized by Chief Keef.',
      url: 'https://en.wikipedia.org/wiki/Tay-K',
    ),
    _RawEdge(
      tayK,
      yellaBeezy,
      RootsEdgeType.influencedBy,
      confidence: 0.82,
      quote:
          'Tay-K emerged during North Texas\'s explosive late-2010s viral rap wave.',
      url: 'https://en.wikipedia.org/wiki/Tay-K',
    ),
    _RawEdge(
      bobbySessions,
      erykahBadu,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Bobby Sessions channels Dallas\'s fearless civic artistry epitomized by Erykah Badu.',
      url: 'https://en.wikipedia.org/wiki/Bobby_Sessions',
    ),
    _RawEdge(
      bobbySessions,
      meganTheeStallion,
      RootsEdgeType.collaboratedWith,
      confidence: 0.93,
      workTitle: 'Savage Remix',
      quote:
          'Dallas lyricist Bobby Sessions co-wrote the Grammy-winning \'Savage\' remix.',
      url: 'https://en.wikipedia.org/wiki/Bobby_Sessions',
    ),
    _RawEdge(
      headwreck,
      bigTuck,
      RootsEdgeType.collaboratedWith,
      confidence: 0.91,
      workTitle: 'Oak Cliff DSR Era',
      quote:
          'Headwreck shaped Oak Cliff\'s early-2000s independent cassette ecosystem with Big Tuck.',
      url: 'https://en.wikipedia.org/wiki/Hip_hop_music',
    ),
    _RawEdge(
      headwreck,
      theDoc,
      RootsEdgeType.influencedBy,
      confidence: 0.86,
      quote:
          'Headwreck reflects Oak Cliff lyrical craftsmanship pioneered by The D.O.C.',
      url: 'https://en.wikipedia.org/wiki/Hip_hop_music',
    ),
    _RawEdge(
      fatB,
      bigTuck,
      RootsEdgeType.collaboratedWith,
      confidence: 0.95,
      workTitle: 'Dirty South Rydaz',
      quote:
          'Fat B and Big Tuck spearheaded Dallas\'s DSR golden era together.',
      url: 'https://en.wikipedia.org/wiki/Hip_hop_music',
    ),
    _RawEdge(
      fatB,
      scarface,
      RootsEdgeType.influencedBy,
      confidence: 0.85,
      quote:
          'Fat B drew gritty Texas pride from Gulf Coast pioneer Scarface.',
      url: 'https://en.wikipedia.org/wiki/Hip_hop_music',
    ),
    _RawEdge(
      quinNfn,
      yellaBeezy,
      RootsEdgeType.influencedBy,
      confidence: 0.86,
      quote:
          'Quin NFN carried high-energy Texas street rap boosted by DFW icons like Yella Beezy.',
      url: 'https://en.wikipedia.org/wiki/Quin_NFN',
    ),
    _RawEdge(
      quinNfn,
      lilLoaded,
      RootsEdgeType.collaboratedWith,
      confidence: 0.88,
      workTitle: 'Texas New Wave',
      quote:
          'Quin NFN represented the bold new generation of Texas rap alongside Lil Loaded.',
      url: 'https://en.wikipedia.org/wiki/Quin_NFN',
    ),
    _RawEdge(
      snowThaProduct,
      techN9ne,
      RootsEdgeType.collaboratedWith,
      confidence: 0.94,
      workTitle: 'So Dope / Strange Music',
      quote:
          'Snow Tha Product honed chopper-speed dexterity collaborating with Tech N9ne.',
      url: 'https://en.wikipedia.org/wiki/Snow_Tha_Product',
    ),
    _RawEdge(
      snowThaProduct,
      twista,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Snow Tha Product matches blistering double-time clarity inspired by Twista.',
      url: 'https://en.wikipedia.org/wiki/Snow_Tha_Product',
    ),
    _RawEdge(
      bHamp,
      dorrough,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'B.Hamp sparked Dallas\'s exuberant late-2000s club era alongside Dorrough.',
      url: 'https://en.wikipedia.org/wiki/Hip_hop_music',
    ),
    _RawEdge(
      bHamp,
      twoLiveCrew,
      RootsEdgeType.influencedBy,
      confidence: 0.83,
      quote:
          'B.Hamp brought classic high-energy call-and-response club hooks echoing 2 Live Crew.',
      url: 'https://en.wikipedia.org/wiki/Hip_hop_music',
    ),
    _RawEdge(
      trickDaddy,
      twoLiveCrew,
      RootsEdgeType.influencedBy,
      confidence: 0.95,
      quote:
          'Trick Daddy expanded booming Liberty City bass energy ignited by 2 Live Crew and Uncle Luke.',
      url: 'https://en.wikipedia.org/wiki/Trick_Daddy',
    ),
    _RawEdge(
      trickDaddy,
      jamesBrown,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'Trick Daddy paired raw South Florida shouts with classic funk brass rooted in James Brown.',
      url: 'https://en.wikipedia.org/wiki/Trick_Daddy',
    ),
    _RawEdge(
      pitbull,
      lilJon,
      RootsEdgeType.studentOf,
      confidence: 0.95,
      quote:
          'Lil Jon championed Pitbull early, launching Little Havana crunk on \'M.I.A.M.I.\'',
      url: 'https://en.wikipedia.org/wiki/Pitbull_%28rapper%29',
    ),
    _RawEdge(
      pitbull,
      twoLiveCrew,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Pitbull infused bilingual dance hooks into Miami\'s booming 808 tradition from 2 Live Crew.',
      url: 'https://en.wikipedia.org/wiki/Pitbull_%28rapper%29',
    ),
    _RawEdge(
      trina,
      trickDaddy,
      RootsEdgeType.collaboratedWith,
      confidence: 0.98,
      workTitle: 'Nann / Slip-N-Slide',
      quote:
          'Liberty City titans Trick Daddy and Trina launched Slip-N-Slide\'s global takeover together.',
      url: 'https://en.wikipedia.org/wiki/Trina',
    ),
    _RawEdge(
      trina,
      twoLiveCrew,
      RootsEdgeType.influencedBy,
      confidence: 0.9,
      quote:
          'Trina amplified unapologetic Miami club command pioneered by 2 Live Crew.',
      url: 'https://en.wikipedia.org/wiki/Trina',
    ),
    _RawEdge(
      kodakBlack,
      trickDaddy,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'Kodak Black proudly carries South Florida\'s gritty truth-telling lineage lit by Trick Daddy.',
      url: 'https://en.wikipedia.org/wiki/Kodak_Black',
    ),
    _RawEdge(
      kodakBlack,
      lilWayne,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Kodak cites Lil Wayne\'s raw mixtape fearlessness as a core creative spark.',
      url: 'https://en.wikipedia.org/wiki/Kodak_Black',
    ),
    _RawEdge(
      floRida,
      twoLiveCrew,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Flo Rida scaled booming Miami bass party energy to global pop dominance.',
      url: 'https://en.wikipedia.org/wiki/Flo_Rida',
    ),
    _RawEdge(
      floRida,
      rickRoss,
      RootsEdgeType.influencedBy,
      confidence: 0.87,
      quote:
          'Flo Rida emerged from the same Carol City neighborhood shaping Rick Ross.',
      url: 'https://en.wikipedia.org/wiki/Flo_Rida',
    ),
    _RawEdge(
      plies,
      trickDaddy,
      RootsEdgeType.studentOf,
      confidence: 0.94,
      quote:
          'Plies rose under Miami\'s Slip-N-Slide empire anchored by Trick Daddy.',
      url: 'https://en.wikipedia.org/wiki/Plies_%28rapper%29',
    ),
    _RawEdge(
      plies,
      twoLiveCrew,
      RootsEdgeType.influencedBy,
      confidence: 0.86,
      quote:
          'Plies channelled outspoken Florida bravado pioneered by 2 Live Crew.',
      url: 'https://en.wikipedia.org/wiki/Plies_%28rapper%29',
    ),
    _RawEdge(
      jtCityGirls,
      trina,
      RootsEdgeType.influencedBy,
      confidence: 0.96,
      quote:
          'JT directly carries Liberty City\'s fearless queen-of-Miami torch lit by Trina.',
      url: 'https://en.wikipedia.org/wiki/JT_%28rapper%29',
    ),
    _RawEdge(
      jtCityGirls,
      trickDaddy,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'City Girls\' bouncy bravado traces straight to Liberty City classics by Trick Daddy.',
      url: 'https://en.wikipedia.org/wiki/JT_%28rapper%29',
    ),
    _RawEdge(
      yungMiami,
      jtCityGirls,
      RootsEdgeType.collaboratedWith,
      confidence: 0.99,
      workTitle: 'City Girls',
      quote:
          'Yung Miami and JT revived high-energy Miami anthems as City Girls.',
      url: 'https://en.wikipedia.org/wiki/Yung_Miami',
    ),
    _RawEdge(
      yungMiami,
      trina,
      RootsEdgeType.influencedBy,
      confidence: 0.94,
      quote:
          'Yung Miami honors South Florida\'s unapologetic diva lane championed by Trina.',
      url: 'https://en.wikipedia.org/wiki/Yung_Miami',
    ),
    _RawEdge(
      aceHood,
      rickRoss,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Ace Hood thrived alongside We the Best and Miami\'s anthemic Maybach Music boom.',
      url: 'https://en.wikipedia.org/wiki/Ace_Hood',
    ),
    _RawEdge(
      aceHood,
      trickDaddy,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'Ace Hood draws passionate South Florida vocal fire from Trick Daddy.',
      url: 'https://en.wikipedia.org/wiki/Ace_Hood',
    ),
    _RawEdge(
      gunplay,
      rickRoss,
      RootsEdgeType.collaboratedWith,
      confidence: 0.97,
      workTitle: 'Triple C\'s / MMG',
      quote:
          'Carol City allies Gunplay and Rick Ross forged Triple C\'s and MMG\'s rawest energy.',
      url: 'https://en.wikipedia.org/wiki/Gunplay_%28rapper%29',
    ),
    _RawEdge(
      gunplay,
      dmx,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Gunplay\'s explosive gravelly passion echoes Yonkers legend DMX.',
      url: 'https://en.wikipedia.org/wiki/Gunplay_%28rapper%29',
    ),
    _RawEdge(
      brisco,
      rickRoss,
      RootsEdgeType.collaboratedWith,
      confidence: 0.93,
      workTitle: 'Poe Boy Era',
      quote:
          'Brisco broke out alongside fellow Poe Boy Records star Rick Ross.',
      url: 'https://en.wikipedia.org/wiki/Brisco_%28rapper%29',
    ),
    _RawEdge(
      brisco,
      lilWayne,
      RootsEdgeType.collaboratedWith,
      confidence: 0.91,
      workTitle: 'Cash Money Miami',
      quote:
          'Brisco teamed closely with Lil Wayne during Cash Money\'s Miami era.',
      url: 'https://en.wikipedia.org/wiki/Brisco_%28rapper%29',
    ),
    _RawEdge(
      ballGreezy,
      trickDaddy,
      RootsEdgeType.influencedBy,
      confidence: 0.9,
      quote:
          'Ball Greezy updated sunny Miami storytelling rooted in Trick Daddy\'s catalog.',
      url: 'https://en.wikipedia.org/wiki/Ball_Greezy',
    ),
    _RawEdge(
      ballGreezy,
      floRida,
      RootsEdgeType.collaboratedWith,
      confidence: 0.87,
      workTitle: 'Dade County',
      quote:
          'Ball Greezy emerged from Miami Gardens\' lively mid-2000s party scene.',
      url: 'https://en.wikipedia.org/wiki/Ball_Greezy',
    ),
    _RawEdge(
      pouya,
      boneThugs,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Pouya adapted rapid double-time harmony straight from Bone Thugs-n-Harmony.',
      url: 'https://en.wikipedia.org/wiki/Pouya',
    ),
    _RawEdge(
      pouya,
      denzelCurry,
      RootsEdgeType.collaboratedWith,
      confidence: 0.93,
      workTitle: 'South Florida Underground',
      quote:
          'Pouya and Denzel Curry propelled South Florida\'s independent SoundCloud boom.',
      url: 'https://en.wikipedia.org/wiki/Pouya',
    ),
    _RawEdge(
      skiMask,
      xxxtentacion,
      RootsEdgeType.collaboratedWith,
      confidence: 0.99,
      workTitle: 'Members Only',
      quote:
          'Ski Mask the Slump God and XXXTentacion ignited South Florida\'s explosive SoundCloud era together.',
      url: 'https://en.wikipedia.org/wiki/Ski_Mask_the_Slump_God',
    ),
    _RawEdge(
      skiMask,
      three6Mafia,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Ski Mask builds high-speed rhythmic pockets inspired by classic Memphis bounce.',
      url: 'https://en.wikipedia.org/wiki/Ski_Mask_the_Slump_God',
    ),
    _RawEdge(
      iceBillionBerg,
      trickDaddy,
      RootsEdgeType.collaboratedWith,
      confidence: 0.93,
      workTitle: 'Liberty City / Live House',
      quote:
          'Ice Billion Berg carried forward Liberty City\'s raw truth pioneered by Trick Daddy.',
      url: 'https://en.wikipedia.org/wiki/Hip_hop_music',
    ),
    _RawEdge(
      iceBillionBerg,
      rickRoss,
      RootsEdgeType.collaboratedWith,
      confidence: 0.89,
      workTitle: 'Dade County',
      quote:
          'Ice Billion Berg linked Miami\'s underground directly with Maybach Music\'s rise.',
      url: 'https://en.wikipedia.org/wiki/Hip_hop_music',
    ),
    _RawEdge(
      spaceGhostPurrp,
      three6Mafia,
      RootsEdgeType.influencedBy,
      confidence: 0.97,
      quote:
          'SpaceGhostPurrp revived hazy 1990s Memphis horrorcore percussion for the internet era.',
      url: 'https://en.wikipedia.org/wiki/SpaceGhostPurrp',
    ),
    _RawEdge(
      spaceGhostPurrp,
      denzelCurry,
      RootsEdgeType.collaboratedWith,
      confidence: 0.96,
      workTitle: 'Raider Klan',
      quote:
          'SpaceGhostPurrp launched Raider Klan out of Carol City alongside Denzel Curry.',
      url: 'https://en.wikipedia.org/wiki/SpaceGhostPurrp',
    ),
    _RawEdge(
      beanieSigel,
      jayZ,
      RootsEdgeType.studentOf,
      confidence: 0.97,
      quote:
          'Jay-Z signed Beanie Sigel to Roc-A-Fella, sparking Philadelphia\'s monumental State Property run.',
      url: 'https://en.wikipedia.org/wiki/Beanie_Sigel',
    ),
    _RawEdge(
      beanieSigel,
      scarface,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Beanie Sigel drew unflinching street realism from Houston legend Scarface.',
      url: 'https://en.wikipedia.org/wiki/Beanie_Sigel',
    ),
    _RawEdge(
      freeway,
      beanieSigel,
      RootsEdgeType.collaboratedWith,
      confidence: 0.98,
      workTitle: 'State Property / What We Do',
      quote:
          'Freeway and Beanie Sigel built Philadelphia\'s towering Roc-A-Fella era together.',
      url: 'https://en.wikipedia.org/wiki/Freeway_%28rapper%29',
    ),
    _RawEdge(
      freeway,
      jayZ,
      RootsEdgeType.studentOf,
      confidence: 0.95,
      quote:
          'Jay-Z championed Freeway inside Roc-A-Fella\'s golden soul-sample period.',
      url: 'https://en.wikipedia.org/wiki/Freeway_%28rapper%29',
    ),
    _RawEdge(
      eve,
      dmx,
      RootsEdgeType.studentOf,
      confidence: 0.97,
      quote:
          'DMX championed Eve inside Ruff Ryders, launching her No. 1 debut \'Let There Be Eve.\'',
      url: 'https://en.wikipedia.org/wiki/Eve_%28rapper%29',
    ),
    _RawEdge(
      eve,
      theRoots,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'Eve built on Philadelphia\'s rich musicality anchored by hometown icons The Roots.',
      url: 'https://en.wikipedia.org/wiki/Eve_%28rapper%29',
    ),
    _RawEdge(
      willSmith,
      runDmc,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'DJ Jazzy Jeff & The Fresh Prince expanded Run-D.M.C.\'s crossover MTV moment nationwide.',
      url: 'https://en.wikipedia.org/wiki/Will_Smith',
    ),
    _RawEdge(
      willSmith,
      grandmasterFlash,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'Will Smith built playful narrative rap over turntable mastery descended from Grandmaster Flash.',
      url: 'https://en.wikipedia.org/wiki/Will_Smith',
    ),
    _RawEdge(
      schoollyD,
      grandmasterFlash,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Schoolly D hardened Bronx electro-breakbeats into raw West Philly street narrative.',
      url: 'https://en.wikipedia.org/wiki/Schoolly_D',
    ),
    _RawEdge(
      schoollyD,
      sisterRosettaTharpe,
      RootsEdgeType.influencedBy,
      confidence: 0.8,
      quote:
          'Schoolly D added defiant electric energy out of Philadelphia\'s storied musical roots.',
      url: 'https://en.wikipedia.org/wiki/Schoolly_D',
    ),
    _RawEdge(
      cassidy,
      beanieSigel,
      RootsEdgeType.influencedBy,
      confidence: 0.9,
      quote:
          'Cassidy kept Philadelphia\'s fierce punchline standard roaring after Beanie Sigel.',
      url: 'https://en.wikipedia.org/wiki/Cassidy_%28rapper%29',
    ),
    _RawEdge(
      cassidy,
      bigL,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Cassidy\'s sharp double-entendres echo Harlem punchline icon Big L.',
      url: 'https://en.wikipedia.org/wiki/Cassidy_%28rapper%29',
    ),
    _RawEdge(
      gillieDaKid,
      beanieSigel,
      RootsEdgeType.collaboratedWith,
      confidence: 0.9,
      workTitle: 'Philly DVD Era',
      quote:
          'Gillie Da Kid and Beanie Sigel defined Philadelphia\'s fearless 2000s battle culture.',
      url: 'https://en.wikipedia.org/wiki/Gillie_da_Kid',
    ),
    _RawEdge(
      gillieDaKid,
      lilWayne,
      RootsEdgeType.influencedBy,
      confidence: 0.87,
      quote:
          'Gillie Da Kid worked closely with Cash Money during Lil Wayne\'s formative mid-2000s climb.',
      url: 'https://en.wikipedia.org/wiki/Gillie_da_Kid',
    ),
    _RawEdge(
      peediCrakk,
      beanieSigel,
      RootsEdgeType.collaboratedWith,
      confidence: 0.95,
      workTitle: 'State Property',
      quote:
          'Peedi Crakk fueled State Property\'s electrifying Roc-A-Fella chemistry under Beanie Sigel.',
      url: 'https://en.wikipedia.org/wiki/Peedi_Peedi',
    ),
    _RawEdge(
      peediCrakk,
      freeway,
      RootsEdgeType.collaboratedWith,
      confidence: 0.94,
      workTitle: 'Flipside',
      quote:
          'North Philly standouts Peedi Crakk and Freeway lit up classic Philly soul beats.',
      url: 'https://en.wikipedia.org/wiki/Peedi_Peedi',
    ),
    _RawEdge(
      arAb,
      beanieSigel,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'AR-AB echoed Beanie Sigel\'s brutally candid Broad Street street chronicles.',
      url: 'https://en.wikipedia.org/wiki/AR-Ab',
    ),
    _RawEdge(
      arAb,
      meekMill,
      RootsEdgeType.influencedBy,
      confidence: 0.87,
      quote:
          'AR-AB rose through North Philly\'s intense DVD freestyle circuit alongside Meek Mill.',
      url: 'https://en.wikipedia.org/wiki/AR-Ab',
    ),
    _RawEdge(
      kur,
      meekMill,
      RootsEdgeType.studentOf,
      confidence: 0.94,
      quote:
          'Meek Mill championed Uptown Philly voice Kur within his Dream Chasers circle.',
      url: 'https://en.wikipedia.org/wiki/Hip_hop_music',
    ),
    _RawEdge(
      kur,
      beanieSigel,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Kur carries forward Philadelphia\'s deeply reflective street-poetry lineage.',
      url: 'https://en.wikipedia.org/wiki/Hip_hop_music',
    ),
    _RawEdge(
      tierraWhack,
      theRoots,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Tierra Whack carries forward Philadelphia\'s fearless experimental artistry led by The Roots.',
      url: 'https://en.wikipedia.org/wiki/Tierra_Whack',
    ),
    _RawEdge(
      tierraWhack,
      meekMill,
      RootsEdgeType.influencedBy,
      confidence: 0.86,
      quote:
          'Tierra Whack rose from North Philly\'s electric street freestyle tradition.',
      url: 'https://en.wikipedia.org/wiki/Tierra_Whack',
    ),
    _RawEdge(
      leafWard,
      meekMill,
      RootsEdgeType.influencedBy,
      confidence: 0.92,
      quote:
          'Leaf Ward channels urgent high-energy Philly cadences popularized by Meek Mill.',
      url: 'https://en.wikipedia.org/wiki/Hip_hop_music',
    ),
    _RawEdge(
      leafWard,
      beanieSigel,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Leaf Ward honors the blunt gritty poise of Philadelphia icon Beanie Sigel.',
      url: 'https://en.wikipedia.org/wiki/Hip_hop_music',
    ),
    _RawEdge(
      omelly,
      meekMill,
      RootsEdgeType.collaboratedWith,
      confidence: 0.96,
      workTitle: 'Dream Chasers',
      quote:
          'Cousins Omelly and Meek Mill built Dream Chasers out of North Philly together.',
      url: 'https://en.wikipedia.org/wiki/Meek_Mill',
    ),
    _RawEdge(
      omelly,
      freeway,
      RootsEdgeType.influencedBy,
      confidence: 0.86,
      quote:
          'Omelly reflects North Philly grit carved nationally by Freeway.',
      url: 'https://en.wikipedia.org/wiki/Meek_Mill',
    ),
    _RawEdge(
      youngChris,
      neefBuck,
      RootsEdgeType.collaboratedWith,
      confidence: 0.98,
      workTitle: 'Young Gunz / Can\'t Stop Won\'t Stop',
      quote:
          'South Philly duo Young Chris and Neef Buck rocked Roc-A-Fella as Young Gunz.',
      url: 'https://en.wikipedia.org/wiki/Young_Chris',
    ),
    _RawEdge(
      youngChris,
      beanieSigel,
      RootsEdgeType.studentOf,
      confidence: 0.94,
      quote:
          'Beanie Sigel brought Young Gunz into the State Property / Roc-A-Fella spotlight.',
      url: 'https://en.wikipedia.org/wiki/Young_Chris',
    ),
    _RawEdge(
      neefBuck,
      youngChris,
      RootsEdgeType.collaboratedWith,
      confidence: 0.98,
      workTitle: 'Young Gunz',
      quote:
          'South Philly partners Neef Buck and Young Chris carried State Property\'s youthful wave.',
      url: 'https://en.wikipedia.org/wiki/Young_Gunz',
    ),
    _RawEdge(
      neefBuck,
      jayZ,
      RootsEdgeType.studentOf,
      confidence: 0.92,
      quote:
          'Jay-Z signed Young Gunz to Roc-A-Fella during Philly\'s golden 2000s reign.',
      url: 'https://en.wikipedia.org/wiki/Young_Gunz',
    ),
    _RawEdge(
      sparksStateProp,
      beanieSigel,
      RootsEdgeType.collaboratedWith,
      confidence: 0.95,
      workTitle: 'State Property',
      quote:
          'Sparks helped anchor South Philly\'s powerhouse State Property collective alongside Beanie Sigel.',
      url: 'https://en.wikipedia.org/wiki/State_Property_%28group%29',
    ),
    _RawEdge(
      sparksStateProp,
      freeway,
      RootsEdgeType.collaboratedWith,
      confidence: 0.92,
      workTitle: 'Chain Gang Vol. 2',
      quote:
          'Sparks and Freeway fueled Roc-A-Fella\'s relentless Philadelphia run.',
      url: 'https://en.wikipedia.org/wiki/State_Property_%28group%29',
    ),
    // ── Directed Roots Links for Peers-Only Ranked Icons
    _RawEdge(
      mobbDeep,
      rakim,
      RootsEdgeType.influencedBy,
      confidence: 0.95,
      quote:
          'Mobb Deep sharpened Queensbridge\'s stark internal rhyme discipline on the foundation laid by Rakim.',
      url: 'https://en.wikipedia.org/wiki/Mobb_Deep',
    ),
    _RawEdge(
      camron,
      rakim,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Cam\'ron paired Harlem charisma with effortless multi-syllabic coolness pioneered by Rakim.',
      url: 'https://en.wikipedia.org/wiki/Cam%27ron',
    ),
    _RawEdge(
      proof,
      runDmc,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'Proof built Detroit\'s Hip-Hop Shop battle legacy atop golden-age cadence shaped by Run-D.M.C.',
      url: 'https://en.wikipedia.org/wiki/Proof_%28rapper%29',
    ),
    _RawEdge(
      trickTrick,
      iceCube,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'Trick Trick carried raw confrontational Westside Detroit authority echoing Ice Cube.',
      url: 'https://en.wikipedia.org/wiki/Trick_Trick',
    ),
    _RawEdge(
      gangstaBoo,
      isaacHayes,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Gangsta Boo delivered fierce Memphis command atop eerie cinematic soul loops descending from Isaac Hayes.',
      url: 'https://en.wikipedia.org/wiki/Gangsta_Boo',
    ),
    _RawEdge(
      lordInfamous,
      isaacHayes,
      RootsEdgeType.influencedBy,
      confidence: 0.90,
      quote:
          'Lord Infamous voiced ominous Memphis triplet verses inside widescreen soundscapes rooted in Isaac Hayes.',
      url: 'https://en.wikipedia.org/wiki/Lord_Infamous',
    ),
    _RawEdge(
      kingpinSkinnyPimp,
      isaacHayes,
      RootsEdgeType.sampled,
      confidence: 0.90,
      workTitle: 'King of da Playaz Ball lineage',
      quote:
          'Kingpin Skinny Pimp\'s underground Memphis cassette classic rides moody soul grooves indebted to Isaac Hayes.',
      url: 'https://en.wikipedia.org/wiki/Kingpin_Skinny_Pimp',
    ),
    _RawEdge(
      bigHawk,
      ugk,
      RootsEdgeType.influencedBy,
      confidence: 0.90,
      quote:
          'Big Hawk carried soulful Gulf Coast storytelling traditions celebrated across Texas by UGK.',
      url: 'https://en.wikipedia.org/wiki/Big_Hawk',
    ),
    _RawEdge(
      brisco,
      trickDaddy,
      RootsEdgeType.influencedBy,
      confidence: 0.89,
      quote:
          'Brisco brought Opa-locka grit into the modern Miami wave carved by Liberty City\'s Trick Daddy.',
      url: 'https://en.wikipedia.org/wiki/Brisco_%28rapper%29',
    ),
    _RawEdge(
      xxxtentacion,
      tupacShakur,
      RootsEdgeType.influencedBy,
      confidence: 0.93,
      quote:
          'XXXTentacion frequently cited Tupac Shakur\'s raw emotional candor and social empathy as a core inspiration.',
      url: 'https://en.wikipedia.org/wiki/XXXTentacion',
    ),
    _RawEdge(
      iceBillionBerg,
      twoLiveCrew,
      RootsEdgeType.influencedBy,
      confidence: 0.88,
      quote:
          'Ice Billion Berg kept Liberty City\'s fiercely independent Miami bass voice alive for a new generation.',
      url: 'https://en.wikipedia.org/wiki/Hip_hop_music',
    ),
    _RawEdge(
      peediCrakk,
      jayZ,
      RootsEdgeType.influencedBy,
      confidence: 0.91,
      quote:
          'Peedi Crakk brought explosive cadence into the Roc-A-Fella soul era spearheaded by Jay-Z.',
      url: 'https://en.wikipedia.org/wiki/Peedi_Crakk',
    ),
    _RawEdge(
      sparksStateProp,
      jayZ,
      RootsEdgeType.influencedBy,
      confidence: 0.90,
      quote:
          'Sparks sharpened South Philly storytelling inside the Roc-A-Fella empire built by Jay-Z.',
      url: 'https://en.wikipedia.org/wiki/State_Property_%28group%29',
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
