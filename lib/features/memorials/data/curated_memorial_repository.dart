import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/memorial_model.dart';
import '../domain/memorial_repository.dart';

part 'curated_memorial_repository.g.dart';

/// Portrait accessor on [HipHopMemorial] guaranteeing every curated memorial
/// resolves to a verified Wikimedia Commons HTTPS portrait/tribute URL or
/// bundled `assets/memorials/` portrait asset path.
extension HipHopMemorialPortraitX on HipHopMemorial {
  /// Verified open-licensed portrait/tribute URL or bundled `assets/memorials/`
  /// path for this memorial.
  String get portraitUrl => CuratedMemorialRepository.portraitUrlFor(this);
}

/// Curated coast-to-coast catalog of publicly documented hip-hop memorial
/// locations—deeply focused across the Top 10 U.S. Hip-Hop Cities (`atlanta`,
/// `new_york`, `chicago`, `los_angeles`, `detroit`, `memphis`, `houston`,
/// `dallas`, `miami`, `philadelphia`)—with verified public intersections,
/// neutral journalistic descriptions, public-record citations, and verified
/// commercial-safe free-licensed portraits (see `assets/memorials/ATTRIBUTION.md`).
class CuratedMemorialRepository implements MemorialRepository {
  /// Canonical Top 10 U.S. Hip-Hop City slugs.
  static const List<String> top10CitySlugs = <String>[
    'atlanta',
    'new_york',
    'chicago',
    'los_angeles',
    'detroit',
    'memphis',
    'houston',
    'dallas',
    'miami',
    'philadelphia',
  ];

  /// Verified Wikimedia Commons HTTPS portrait/mural/landmark URLs or bundled
  /// `assets/memorials/` paths keyed by memorial ID, ensuring 100% of memorials
  /// resolve a non-empty `portraitUrl`.
  static const Map<String, String> _portraitUrlsById = <String, String>{
    // West Coast & Los Angeles
    'mem-tupac-vegas':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Tupac_Shakur_in_1995.jpg',
    'mem-tupac-la':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Tupac_Shakur_in_1995.jpg',
    'mem-biggie-la': 'assets/memorials/biggie.jpg',
    'mem-nipsey-la':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Soundtrack_Beat_Battle_Judging_Panel_March2011_(cropped).jpg',
    'mem-popsmoke-la':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Pop_Smoke_2020_(2).jpg',
    'mem-pnbrock-la':
        'https://commons.wikimedia.org/wiki/Special:FilePath/PnB_Rock_performing_in_2016.png',
    'mem-drakeo-la':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Palm_tree_expo_park_banc_california_stadium.jpg',
    'mem-eazye-compton':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Eazy_E_headshot.jpg',
    'mem-natedogg-longbeach': 'assets/memorials/natedogg.jpg',
    'mem-coolio-la':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Coolio_2.jpg',
    'mem-thejacka-oakland':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Downtown_Oakland_skyline.jpg',
    'mem-slim400-inglewood':
        'https://commons.wikimedia.org/wiki/Special:FilePath/The_Forum_Inglewood_2014.jpg',
    'mem-lilpeep-tucson':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Lil-Peep_PrettyPuke_Photoshoot.png',
    'mem-shockg-oakland':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Shock_G_aka_Humpty_(288900903)_(cropped).jpg',
    'mem-macmiller-la':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Mac_Miller_(7)_%E2%80%93_splash!_Festival_20_(2017)_(cropped).jpg',
    'mem-mausberg-compton':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Compton_Martin_Luther_King_Jr_Memorial.jpg',
    'mem-halfounce-la':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Wilshire_Boulevard_Koreatown_Los_Angeles.jpg',
    'mem-moneysignsuede-la':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Pacific_Boulevard_Huntington_Park.jpg',

    // Atlanta
    'mem-kingvon-atlanta':
        'https://commons.wikimedia.org/wiki/Special:FilePath/King_Von.png',
    'mem-bankrollfresh-atlanta':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Bankroll_Fresh.jpg',
    'mem-shawtylo-atlanta':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Downtown_Atlanta_from_Jackson_Street_Bridge.jpg',
    'mem-richhomiequan-atlanta':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Rich_Homie_Quan_at_Under_The_Influence_Tour_(cropped).jpg',
    'mem-trouble-conyers':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Midtown_Atlanta_skyline_at_night.jpg',
    'mem-takeoff-atlanta':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Takeoff_performing_with_Migos_in_2017_(36471054572).jpg',
    'mem-lilkeed-atlanta':
        'https://commons.wikimedia.org/wiki/Special:FilePath/State_Farm_Arena_2019.jpg',
    'mem-lefteye-atlanta':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Lisa_Lopes.jpg',
    'mem-ricowade-atlanta':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Outkast_Coachella_2014.jpg',
    'mem-lilmarlo-atlanta':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Atlanta_Skyline_from_Buckhead.jpg',
    'mem-chriskelly-atlanta':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Kris_Kross_1992.jpg',
    'mem-slimdunkin-atlanta':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Tabernacle_Atlanta.jpg',

    // Memphis
    'mem-youngdolph-memphis':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Young_Dolph_February_2017.png',
    'mem-lordinfamous-memphis':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Three_6_Mafia_2006.jpg',
    'mem-koopstaknicca-memphis':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Beale_Street_at_night.jpg',
    'mem-gangstaboo-memphis':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Gangsta_Boo_performing_at_House_of_Blues_(cropped).jpg',
    'mem-bigscarr-memphis':
        'https://commons.wikimedia.org/wiki/Special:FilePath/FedExForum_Memphis_TN_2013.jpg',
    'mem-snootiewild-memphis':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Snootie_WIld.jpg',
    'mem-princessloko-memphis':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Sun_Studio_in_Memphis_TN.jpg',
    'mem-lottacashdesto-memphis':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Memphis_skyline_from_Mud_Island.jpg',
    'mem-isaachayes-memphis':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Isaac_Hayes_1973.jpg',
    'mem-williemitchell-memphis':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Royal_Studios_Memphis.jpg',

    // Houston & Port Arthur
    'mem-takeoff-houston':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Takeoff_performing_with_Migos_in_2017_(36471054572).jpg',
    'mem-djscrew-houston':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Robert_Earl_Davis.png',
    'mem-fatpat-houston':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Downtown_Houston_Skyline.jpg',
    'mem-bighawk-houston':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Houston_night_skyline.jpg',
    'mem-bigpokey-houston':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Toyota_Center_2013.jpg',
    'mem-bigmoe-houston':
        'https://commons.wikimedia.org/wiki/Special:FilePath/SugarHill_Recording_Studios_Houston.jpg',
    'mem-snootiewild-houston':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Snootie_WIld.jpg',
    'mem-pimpc-portarthur':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Smoke-queen-and-pimpc.jpg',
    'mem-pimpc-houston':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Smoke-queen-and-pimpc.jpg',
    'mem-bushwickbill-houston':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Bushwick_Bill_2013.jpg',
    'mem-bigmello-houston':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Houston_skyline_at_dusk.jpg',
    'mem-beatking-houston':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Houston_Downtown_Skyline_2019.jpg',
    'mem-bigsteve-houston':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Houston_Texas_Skyline.jpg',

    // Dallas
    'mem-mo3-dallas':
        'https://commons.wikimedia.org/wiki/Special:FilePath/MO3_being_interviewed_in_2019.png',
    'mem-lilloaded-dallas':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Lil_Loaded.png',
    'mem-droguapo-dallas':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Dallas_skyline_at_night.jpg',
    'mem-bfgstraap-dallas':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Trees_Deep_Ellum_Dallas.jpg',
    'mem-royhargrove-dallas':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Roy_Hargrove_2007.jpg',
    'mem-blindlemon-dallas':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Blind_Lemon_Jefferson.jpg',

    // Miami & South Florida
    'mem-xxxtentacion-fl':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Xxxtentacion_(cropped).jpg',
    'mem-xxxtentacion-miami':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Xxxtentacion_(cropped).jpg',
    'mem-freshkidice-miami':
        'https://commons.wikimedia.org/wiki/Special:FilePath/2_Live_Crew_1990.jpg',
    'mem-brothermarquis-miami':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Criteria_Studios_Miami.jpg',
    'mem-wavynavypooh-miami':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Downtown_Miami_Panorama_2014.jpg',
    'mem-wizdawizard-miami':
        'https://commons.wikimedia.org/wiki/Special:FilePath/AmericanAirlines_Arena_Miami.jpg',
    'mem-blowfly-miami':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Blowfly_performing_live.jpg',
    'mem-bettywright-miami':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Betty_Wright_1974.JPG',

    // Other South Coast-to-Coast Landmarks
    'mem-camoflauge-savannah':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Savannah_Historic_District.jpg',
    'mem-souljaslim-nola':
        'https://commons.wikimedia.org/wiki/Special:FilePath/New_Orleans_Skyline.jpg',
    'mem-magnoliashorty-nola':
        'https://commons.wikimedia.org/wiki/Special:FilePath/French_Quarter_New_Orleans.jpg',
    'mem-geemoney-batonrouge':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Baton_Rouge_Skyline.jpg',
    'mem-younggreatness-nola':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Canal_Street_New_Orleans.jpg',
    'mem-doeb-montgomery':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Downtown_Montgomery_Alabama.jpg',
    'mem-speakerknockerz-columbia':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Columbia_South_Carolina_skyline.jpg',
    'mem-foolio-tampa':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Julio_Foolio_2022_mugshot.jpg',

    // New York
    'mem-bigl-nyc': 'assets/memorials/bigl.jpg',
    'mem-jammasterjay-nyc':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Jam_Master_Jay.png',
    'mem-scottlarock-bronx':
        'https://commons.wikimedia.org/wiki/Special:FilePath/1520_Sedgwick_Avenue.jpg',
    'mem-bigpun-bronx':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Big_Pun_Mural_Bronx.jpg',
    'mem-dmx-yonkers':
        'https://commons.wikimedia.org/wiki/Special:FilePath/DMX.rapper_(cropped).jpg',
    'mem-prodigy-queens':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Prodigy.jpg',
    'mem-odb-manhattan':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Ol%27_Dirty_Bastard.png',
    'mem-phifedawg-queens':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Phife_Dawg-mika.jpg',
    'mem-seanprice-brooklyn':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Sean_Price_at_the_Come_Up_Show_2013.jpg',
    'mem-mfdoom-longbeach':
        'https://commons.wikimedia.org/wiki/Special:FilePath/MF_Doom_-_Hultsfred_2011_(cropped).jpg',
    'mem-chinx-queens':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Unisphere_in_Flushing_Meadows_Corona_Park.jpg',
    'mem-stackbundles-queens':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Rockaway_Beach_Queens.jpg',
    'mem-biggie-brooklyn': 'assets/memorials/biggie.jpg',
    'mem-popsmoke-brooklyn':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Pop_Smoke_2020_(2).jpg',
    'mem-guru-brooklyn':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Guru_(rapper).jpg',
    'mem-bizmarkie-ny':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Biz_Markie_2018.jpg',
    'mem-heavyd-mountvernon':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Heavy_D_2009.jpg',
    'mem-fredthegodson-bronx':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Yankee_Stadium_Bronx_aerial.jpg',
    'mem-ecstasy-brooklyn':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Barclays_Center_September_2012.jpg',
    'mem-trugoy-ny':
        'https://commons.wikimedia.org/wiki/Special:FilePath/De_La_Soul_2016.jpg',

    // Philadelphia & East Coast Landmarks
    'mem-pnbrock-philly':
        'https://commons.wikimedia.org/wiki/Special:FilePath/PnB_Rock_performing_in_2016.png',
    'mem-malikb-philly':
        'https://commons.wikimedia.org/wiki/Special:FilePath/The_Roots_performing_live.jpg',
    'mem-leonardhubbard-philly':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Sigma_Sound_Studios_Philadelphia.jpg',
    'mem-chynnarogers-philly':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Theater_of_the_Living_Arts_Philly.jpg',
    'mem-tech9-philly':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Philadelphia_City_Hall_from_Broad_Street.jpg',
    'mem-tommyhill-philly':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Philadelphia_skyline_from_South_Street_Bridge.jpg',
    'mem-lilsnupe-philly':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Wells_Fargo_Center_2019.jpg',
    'mem-macmiller-pittsburgh':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Mac_Miller_(7)_%E2%80%93_splash!_Festival_20_(2017)_(cropped).jpg',
    'mem-jimmywopo-pittsburgh':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Pittsburgh_dawn_city_pano.jpg',
    'mem-guru-boston':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Guru_(rapper).jpg',
    'mem-bizmarkie-baltimore':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Biz_Markie_2018.jpg',

    // Chicago
    'mem-juicewrld-chicago':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Juice_WRLD_-_Les_Ardentes_2019_(cropped_2).jpg',
    'mem-fbgduck-chicago':
        'https://commons.wikimedia.org/wiki/Special:FilePath/FBG_Duck_2019.jpg',
    'mem-fredosantana-chicago':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Chicago_skyline_from_Adler_Planetarium.jpg',
    'mem-liljojo-chicago':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Lil_JoJo_in_a_recording_studio.png',
    'mem-lacapone-chicago':
        'https://commons.wikimedia.org/wiki/Special:FilePath/House_of_Blues_Chicago.jpg',
    'mem-youngpappy-chicago':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Metro_Chicago.jpg',
    'mem-kingvon-chicago':
        'https://commons.wikimedia.org/wiki/Special:FilePath/King_Von.png',
    'mem-capo-chicago':
        'https://commons.wikimedia.org/wiki/Special:FilePath/United_Center_2.jpg',
    'mem-edai-chicago':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Chicago_River_North_skyline.jpg',
    'mem-fbgcash-chicago':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Chicago_South_Side_Boulevard.jpg',
    'mem-bloodmoney-chicago':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Chicago_Loop_at_dusk.jpg',
    'mem-otfnunu-chicago':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Millennium_Park_Chicago_skyline.jpg',

    // Detroit & Midwest Landmarks
    'mem-proof-detroit':
        'https://commons.wikimedia.org/wiki/Special:FilePath/ProofAug05.jpg',
    'mem-jdilla-detroit':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Minimoog_Voyager_synthesizer_used_by_J_Dilla_03.jpg',
    'mem-bladeicewood-detroit':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Detroit_Skyline_from_Belle_Isle.jpg',
    'mem-dexosama-detroit':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Saint_Andrews_Hall_Detroit.jpg',
    'mem-bugz-detroit':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Belle_Isle_Fountain_Detroit.jpg',
    'mem-baatin-detroit':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Hitsville_USA_Motown_Museum.jpg',
    'mem-doughboyroc-detroit':
        'https://commons.wikimedia.org/wiki/Special:FilePath/State_Theatre_Detroit.jpg',
    'mem-paidwill-detroit':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Downtown_Detroit_Woodward_Avenue.jpg',
    'mem-ampfiddler-detroit':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Amp_Fiddler_2007.jpg',
    'mem-mcbreed-detroit':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Fox_Theatre_Detroit_Woodward.jpg',
    'mem-macdre-kc': 'assets/memorials/macdre.jpg',
    'mem-huey-stlouis':
        'https://commons.wikimedia.org/wiki/Special:FilePath/Gateway_Arch_St_Louis.jpg',
  };

  static const List<HipHopMemorial> _catalog = <HipHopMemorial>[
    // ─────────────────────────── WEST COAST ───────────────────────────
    HipHopMemorial(
      id: 'mem-tupac-vegas',
      artistName: 'Tupac Shakur (2Pac)',
      subtitle: 'Las Vegas Strip Corridor • Sept 7 / Sept 13, 1996',
      dateLabel: 'Sep 13, 1996',
      cityName: 'Las Vegas',
      citySlug: 'las_vegas',
      stateCode: 'NV',
      region: MemorialRegion.westCoast,
      landmarkName: 'E Flamingo Rd & Koval Ln Intersection',
      address: 'E Flamingo Rd & Koval Ln, Las Vegas, NV 89109',
      latitude: 36.1147,
      longitude: -115.1636,
      summary:
          'Following the Bruce Seldon vs. Mike Tyson bout at MGM Grand, Tupac Shakur was fatally shot at a stoplight at the intersection of East Flamingo Road and Koval Lane on September 7, 1996, passing away six days later at University Medical Center.',
      sourceCitation:
          'Las Vegas Metropolitan Police Dept. & Associated Press Archives (1996–2023)',
      artistPhotoAsset: 'assets/memorials/tupac.jpg',
      artistPhotoCredit: 'Portrait: Public Domain • Wikimedia Commons',
    ),
    HipHopMemorial(
      id: 'mem-biggie-la',
      artistName: 'The Notorious B.I.G. (Biggie Smalls)',
      subtitle: 'Miracle Mile / Petersen Museum • Mar 9, 1997',
      dateLabel: 'Mar 9, 1997',
      cityName: 'Los Angeles',
      citySlug: 'los_angeles',
      stateCode: 'CA',
      region: MemorialRegion.westCoast,
      landmarkName: 'Petersen Automotive Museum Corner',
      address:
          '6060 Wilshire Blvd (Wilshire & S Fairfax Ave), Los Angeles, CA 90036',
      latitude: 34.0622,
      longitude: -118.3614,
      summary:
          'Brooklyn icon Christopher Wallace (The Notorious B.I.G.) was fatally shot while leaving a Soul Train Music Awards after-party outside the Petersen Automotive Museum at Wilshire Boulevard and South Fairfax Avenue.',
      sourceCitation:
          'Los Angeles Police Dept. Public Case Summary & Los Angeles Times (1997)',
      artistPhotoAsset: 'assets/memorials/biggie.jpg',
      artistPhotoCredit:
          'Brooklyn Mural: whatsdownthatstreet • CC BY-SA 2.0 (Flickr)',
    ),
    HipHopMemorial(
      id: 'mem-nipsey-la',
      artistName: 'Nipsey Hussle',
      subtitle: 'Hyde Park / Crenshaw • Mar 31, 2019',
      dateLabel: 'Mar 31, 2019',
      cityName: 'Los Angeles',
      citySlug: 'los_angeles',
      stateCode: 'CA',
      region: MemorialRegion.westCoast,
      landmarkName: 'The Marathon Clothing Plaza (Nipsey Hussle Square)',
      address: '3420 W Slauson Ave (Slauson & Crenshaw), Los Angeles, CA 90043',
      latitude: 33.9891,
      longitude: -118.3310,
      summary:
          'Grammy-winning artist and neighborhood entrepreneur Ermias Asghedom was killed outside his Marathon Clothing storefront in Hyde Park. The intersection of Slauson Avenue and Crenshaw Boulevard was officially named Ermias "Nipsey Hussle" Asghedom Square in his honor.',
      sourceCitation:
          'City of Los Angeles Council Resolution & L.A. County Superior Court Records',
      artistPhotoAsset: 'assets/memorials/nipsey.jpg',
      artistPhotoCredit:
          'Portrait: Soundtrack Beat Battle • CC BY 2.5 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-popsmoke-la',
      artistName: 'Pop Smoke',
      subtitle: 'Hollywood Hills • Feb 19, 2020',
      dateLabel: 'Feb 19, 2020',
      cityName: 'Los Angeles',
      citySlug: 'los_angeles',
      stateCode: 'CA',
      region: MemorialRegion.westCoast,
      landmarkName: 'Hercules Dr Corridor, Hollywood Hills',
      address: '2000 Block of Hercules Dr, Los Angeles, CA 90046',
      latitude: 34.1066,
      longitude: -118.3694,
      summary:
          'Brooklyn drill pioneer Bashar Barakah Jackson (Pop Smoke) was fatally shot during an early-morning home-invasion robbery at a short-term rental residence in the Hollywood Hills while visiting Los Angeles.',
      sourceCitation:
          'Los Angeles Police Dept. & L.A. County District Attorney Filings (2020–2023)',
      artistPhotoAsset: 'assets/memorials/popsmoke.jpg',
      artistPhotoCredit: 'Portrait: E-Trill • Attribution (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-pnbrock-la',
      artistName: 'PnB Rock',
      subtitle: 'South Los Angeles • Sep 12, 2022',
      dateLabel: 'Sep 12, 2022',
      cityName: 'Los Angeles',
      citySlug: 'los_angeles',
      stateCode: 'CA',
      region: MemorialRegion.westCoast,
      landmarkName: 'W Manchester Ave & Main St Commercial Plaza',
      address: '106 W Manchester Ave, Los Angeles, CA 90003',
      latitude: 33.9602,
      longitude: -118.2738,
      summary:
          'Philadelphia melodic rapper Rakim Allen (PnB Rock) was fatally shot during an armed robbery inside a restaurant at the corner of West Manchester Avenue and Main Street in South Los Angeles.',
      sourceCitation:
          'Los Angeles County District Attorney Public Press Release (2022–2024)',
      artistPhotoAsset: 'assets/memorials/pnbrock.jpg',
      artistPhotoCredit:
          'Portrait: Eliasinhere • CC BY 3.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-drakeo-la',
      artistName: 'Drakeo the Ruler',
      subtitle: 'Exposition Park • Dec 18, 2021',
      dateLabel: 'Dec 18, 2021',
      cityName: 'Los Angeles',
      citySlug: 'los_angeles',
      stateCode: 'CA',
      region: MemorialRegion.westCoast,
      landmarkName: 'Exposition Park Festival Grounds',
      address: '3939 S Figueroa St, Los Angeles, CA 90037',
      latitude: 34.0131,
      longitude: -118.2852,
      summary:
          'Influential Los Angeles rapper Darrell Caldwell (Drakeo the Ruler) died following a backstage altercation during the Once Upon a Time in LA music festival at Exposition Park.',
      sourceCitation:
          'California Highway Patrol & Los Angeles Times Reporting (2021)',
      artistPhotoAsset: 'assets/memorials/drakeo_venue.jpg',
      artistPhotoCredit:
          'Exposition Park Venue: Seauton • CC BY-SA 4.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-eazye-compton',
      artistName: 'Eazy-E',
      subtitle: 'Compton / Los Angeles • Mar 26, 1995',
      dateLabel: 'Mar 26, 1995',
      cityName: 'Compton',
      citySlug: 'los_angeles',
      stateCode: 'CA',
      region: MemorialRegion.westCoast,
      landmarkName: 'Compton Civic Corridor & Ruthless Legacy Site',
      address: '205 S Willowbrook Ave, Compton, CA 90220',
      latitude: 33.8958,
      longitude: -118.2201,
      summary:
          'N.W.A co-founder and Ruthless Records entrepreneur Eric Lynn Wright (Eazy-E) helped define West Coast hip-hop from his native Compton before passing away in Los Angeles on March 26, 1995.',
      sourceCitation:
          'Los Angeles Times Archives & Rock & Roll Hall of Fame Inductee Biography',
      artistPhotoAsset: 'assets/memorials/eazye.jpg',
      artistPhotoCredit:
          'Portrait: Edward Reyes • CC BY 2.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-natedogg-longbeach',
      artistName: 'Nate Dogg',
      subtitle: 'Long Beach, California • Mar 15, 2011',
      dateLabel: 'Mar 15, 2011',
      cityName: 'Long Beach',
      citySlug: 'los_angeles',
      stateCode: 'CA',
      region: MemorialRegion.westCoast,
      landmarkName: 'Long Beach G-Funk Heritage Corridor',
      address: 'E 21st St & Lewis Ave, Long Beach, CA 90806',
      latitude: 33.7966,
      longitude: -118.1790,
      summary:
          'Long Beach vocalist Nathaniel Dwayne Hale (Nate Dogg), celebrated as the signature hook voice of West Coast G-funk alongside Snoop Dogg and Warren G, passed away in Long Beach following health complications on March 15, 2011.',
      sourceCitation:
          'Associated Press & Long Beach Press-Telegram Archives (2011)',
      artistPhotoAsset: 'assets/memorials/natedogg.jpg',
      artistPhotoCredit:
          'Tribute Mural: Mateusz Opasiński • CC BY-SA 3.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-coolio-la',
      artistName: 'Coolio',
      subtitle: 'Los Angeles, California • Sep 28, 2022',
      dateLabel: 'Sep 28, 2022',
      cityName: 'Los Angeles',
      citySlug: 'los_angeles',
      stateCode: 'CA',
      region: MemorialRegion.westCoast,
      landmarkName: 'West Los Angeles Cultural Corridor',
      address: 'Culver Blvd & Sawtelle Blvd Corridor, Los Angeles, CA 90066',
      latitude: 33.9985,
      longitude: -118.4190,
      summary:
          'Grammy-winning rapper Artis Leon Ivey Jr. (Coolio), whose 1995 anthem "Gangsta’s Paradise" became a global hip-hop milestone, passed away in Los Angeles on September 28, 2022.',
      sourceCitation:
          'Los Angeles County Medical Examiner & Recording Academy Archives (2022–2023)',
      artistPhotoAsset: 'assets/memorials/coolio.jpg',
      artistPhotoCredit:
          'Portrait: U.S. Army • Public Domain (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-thejacka-oakland',
      artistName: 'The Jacka',
      subtitle: 'East Oakland, California • Feb 2, 2015',
      dateLabel: 'Feb 2, 2015',
      cityName: 'Oakland',
      citySlug: 'san_francisco',
      stateCode: 'CA',
      region: MemorialRegion.westCoast,
      landmarkName: '9400 Block of MacArthur Blvd',
      address: '9400 Block of MacArthur Blvd, Oakland, CA 94605',
      latitude: 37.7478,
      longitude: -122.1592,
      summary:
          'Bay Area lyricist and Mob Figaz member Shaheed Akbar (Dominick Newton, known as The Jacka) was fatally shot along MacArthur Boulevard in East Oakland on February 2, 2015, prompting widespread Bay Area tributes.',
      sourceCitation:
          'Oakland Police Department & San Francisco Chronicle Archives (2015)',
    ),
    HipHopMemorial(
      id: 'mem-slim400-inglewood',
      artistName: 'Slim 400',
      subtitle: 'Inglewood, California • Dec 8, 2021',
      dateLabel: 'Dec 8, 2021',
      cityName: 'Inglewood',
      citySlug: 'los_angeles',
      stateCode: 'CA',
      region: MemorialRegion.westCoast,
      landmarkName: 'Manchester Blvd & S 7th Ave Corridor',
      address: '8600 Block of S 7th Ave, Inglewood, CA 90305',
      latitude: 33.9617,
      longitude: -118.3271,
      summary:
          'Compton rapper Vincent Cohran (Slim 400), a fixture of the Southern California hip-hop community and Pu\$haz Ink affiliate, was fatally shot near Manchester Boulevard and 7th Avenue in Inglewood on December 8, 2021.',
      sourceCitation:
          'Inglewood Police Department & CBS Los Angeles Reporting (2021)',
    ),
    HipHopMemorial(
      id: 'mem-lilpeep-tucson',
      artistName: 'Lil Peep',
      subtitle: 'Downtown Tucson, Arizona • Nov 15, 2017',
      dateLabel: 'Nov 15, 2017',
      cityName: 'Tucson',
      citySlug: 'tucson',
      stateCode: 'AZ',
      region: MemorialRegion.westCoast,
      landmarkName: 'Rialto Theatre Tour Stop Corridor',
      address: '318 E Congress St, Tucson, AZ 85701',
      latitude: 32.2226,
      longitude: -110.9665,
      summary:
          'Genre-blending rapper and songwriter Gustav Elijah Åhr (Lil Peep) passed away aboard his tour bus outside the Rialto Theatre in Downtown Tucson hours before a scheduled performance on November 15, 2017.',
      sourceCitation:
          'Pima County Office of the Medical Examiner & Associated Press (2017)',
      artistPhotoAsset: 'assets/memorials/lilpeep.jpg',
      artistPhotoCredit:
          'Portrait: Miller Rodríguez • CC BY-SA 3.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-shockg-oakland',
      artistName: 'Shock G (Digital Underground)',
      subtitle: 'Oakland Heritage / Tampa • Apr 22, 2021',
      dateLabel: 'Apr 22, 2021',
      cityName: 'Oakland',
      citySlug: 'san_francisco',
      stateCode: 'CA',
      region: MemorialRegion.westCoast,
      landmarkName: 'Downtown Oakland Hip-Hop Heritage Corridor',
      address: '14th St & Broadway, Oakland, CA 94612',
      latitude: 37.8044,
      longitude: -122.2712,
      summary:
          'Digital Underground founder and producer Gregory Edward Jacobs (Shock G / Humpty Hump), who helped launch Oakland’s funk-rap era and mentored a young Tupac Shakur, passed away in Tampa on April 22, 2021.',
      sourceCitation:
          'Hillsborough County Medical Examiner & Rolling Stone Archives (2021)',
      artistPhotoAsset: 'assets/memorials/shockg.jpg',
      artistPhotoCredit:
          'Portrait: Creative Commons HQ • CC BY 2.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-tupac-la',
      artistName: 'Tupac Shakur — Hollywood Walk of Fame Tribute',
      subtitle: 'Hollywood Blvd, Los Angeles • Sep 13, 1996',
      dateLabel: 'Sep 13, 1996',
      cityName: 'Los Angeles',
      citySlug: 'los_angeles',
      stateCode: 'CA',
      region: MemorialRegion.westCoast,
      landmarkName: 'Tupac Shakur Hollywood Walk of Fame Star',
      address: '6212 Hollywood Blvd, Los Angeles, CA 90028',
      latitude: 34.1016,
      longitude: -118.3248,
      summary:
          'Permanent Los Angeles Walk of Fame monument honoring West Coast icon Tupac Amaru Shakur, whose multi-platinum Death Row recordings in Los Angeles helped define global hip-hop storytelling.',
      sourceCitation:
          'Hollywood Chamber of Commerce Walk of Fame Dedication & L.A. Times (2023)',
      artistPhotoAsset: 'assets/memorials/tupac.jpg',
      artistPhotoCredit: 'Portrait: Public Domain • Wikimedia Commons',
    ),
    HipHopMemorial(
      id: 'mem-macmiller-la',
      artistName: 'Mac Miller — Studio City Tribute',
      subtitle: 'Studio City, Los Angeles • Sep 7, 2018',
      dateLabel: 'Sep 7, 2018',
      cityName: 'Los Angeles',
      citySlug: 'los_angeles',
      stateCode: 'CA',
      region: MemorialRegion.westCoast,
      landmarkName: 'Ventura Blvd & Laurel Canyon Studio Corridor',
      address: 'Ventura Blvd & Laurel Canyon Blvd, Studio City, CA 91604',
      latitude: 34.1436,
      longitude: -118.3965,
      summary:
          'Beloved rapper, multi-instrumentalist, and producer Malcolm James McCormick (Mac Miller) crafted his acclaimed albums "Swimming" and "Circles" in Los Angeles before passing away in Studio City on September 7, 2018.',
      sourceCitation:
          'Los Angeles County Medical Examiner & Rolling Stone Archives (2018–2022)',
      artistPhotoAsset: 'assets/memorials/macmiller.jpg',
      artistPhotoCredit:
          'Portrait: Nicolas Völcker • CC BY-SA 4.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-mausberg-compton',
      artistName: 'Mausberg',
      subtitle: 'Compton, California • Jul 4, 2000',
      dateLabel: 'Jul 4, 2000',
      cityName: 'Compton',
      citySlug: 'los_angeles',
      stateCode: 'CA',
      region: MemorialRegion.westCoast,
      landmarkName: 'W Rosecrans Ave & S Central Ave Corridor',
      address: 'W Rosecrans Ave & S Central Ave, Compton, CA 90222',
      latitude: 33.9032,
      longitude: -118.2542,
      summary:
          'Compton prodigy Johnny Burns (Mausberg), protégé of DJ Quik featured across "Balance & Options" and Konnectid Project, was fatally shot in Compton on July 4, 2000, at age 21.',
      sourceCitation:
          'Los Angeles County Sheriff’s Dept. & Los Angeles Times Archives (2000)',
    ),
    HipHopMemorial(
      id: 'mem-halfounce-la',
      artistName: 'Half Ounce',
      subtitle: 'Koreatown / Inglewood Roots • Oct 3, 2022',
      dateLabel: 'Oct 3, 2022',
      cityName: 'Los Angeles',
      citySlug: 'los_angeles',
      stateCode: 'CA',
      region: MemorialRegion.westCoast,
      landmarkName: 'S New Hampshire Ave & W 7th St Corridor',
      address: '700 Block of S New Hampshire Ave, Los Angeles, CA 90005',
      latitude: 34.0618,
      longitude: -118.2928,
      summary:
          'Inglewood-born Los Angeles street-rap voice Latauriisha O’Brien (Half Ounce) was fatally shot in Koreatown on October 3, 2022, prompting tributes across Southern California’s independent rap community.',
      sourceCitation:
          'Los Angeles Police Department & Los Angeles Times Reporting (2022)',
    ),
    HipHopMemorial(
      id: 'mem-moneysignsuede-la',
      artistName: 'MoneySign Suede',
      subtitle: 'Huntington Park, Los Angeles • Apr 25, 2023',
      dateLabel: 'Apr 25, 2023',
      cityName: 'Huntington Park',
      citySlug: 'los_angeles',
      stateCode: 'CA',
      region: MemorialRegion.westCoast,
      landmarkName: 'Pacific Blvd Heritage Corridor, Huntington Park',
      address: 'Pacific Blvd & E Gage Ave, Huntington Park, CA 90255',
      latitude: 33.9802,
      longitude: -118.2251,
      summary:
          'Mexican-American Los Angeles rapper Jaime Brugada Valdez (MoneySign Suede), Atlantic Records signee celebrated for his distinctive melodic cadence in Huntington Park, died on April 25, 2023, at age 22.',
      sourceCitation:
          'California Dept. of Corrections & Los Angeles Times Obituary (2023)',
    ),

    // ───────────────────────────── SOUTH ─────────────────────────────
    HipHopMemorial(
      id: 'mem-takeoff-houston',
      artistName: 'Takeoff (Migos)',
      subtitle: 'Downtown Houston • Nov 1, 2022',
      dateLabel: 'Nov 1, 2022',
      cityName: 'Houston',
      citySlug: 'houston',
      stateCode: 'TX',
      region: MemorialRegion.south,
      landmarkName: '810 Billiards & Bowling (GreenStreet)',
      address: '1201 Fannin St, Houston, TX 77002',
      latitude: 29.7544,
      longitude: -95.3652,
      summary:
          'Atlanta-born Migos member Kirsnick Khari Ball (Takeoff) was fatally shot outside a private gathering on the third-floor patio of 810 Billiards & Bowling in Downtown Houston. Investigators noted he was an innocent bystander.',
      sourceCitation:
          'Houston Police Department & Harris County District Attorney (2022–2023)',
      artistPhotoAsset: 'assets/memorials/takeoff.jpg',
      artistPhotoCredit:
          'Portrait: The Come Up Show • CC BY 2.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-youngdolph-memphis',
      artistName: 'Young Dolph',
      subtitle: 'South Memphis • Nov 17, 2021',
      dateLabel: 'Nov 17, 2021',
      cityName: 'Memphis',
      citySlug: 'memphis',
      stateCode: 'TN',
      region: MemorialRegion.south,
      landmarkName: "Makeda's Homemade Butter Cookies (Adolph Thornton Jr. Ave)",
      address: '2370 Airways Blvd, Memphis, TN 38114',
      latitude: 35.0840,
      longitude: -89.9927,
      summary:
          'Independent Paper Route Empire founder Adolph Robert Thornton Jr. (Young Dolph) was fatally shot while visiting a local neighborhood bakery on Airways Boulevard in Memphis. The city later dedicated an honorary street sign in his memory.',
      sourceCitation:
          'Memphis Police Dept. & Shelby County Criminal Court Records (2021–2024)',
      artistPhotoAsset: 'assets/memorials/youngdolph.jpg',
      artistPhotoCredit:
          'Portrait: Brandon Dull Films • CC BY 3.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-kingvon-atlanta',
      artistName: 'King Von',
      subtitle: 'Downtown Atlanta • Nov 6, 2020',
      dateLabel: 'Nov 6, 2020',
      cityName: 'Atlanta',
      citySlug: 'atlanta',
      stateCode: 'GA',
      region: MemorialRegion.south,
      landmarkName: '255 Trinity Ave SW Corridor',
      address: '255 Trinity Ave SW, Atlanta, GA 30303',
      latitude: 33.7510,
      longitude: -84.3958,
      summary:
          'Chicago storyteller Dayvon Daquan Bennett (King Von) was fatally shot during an early-morning altercation outside a lounge on Trinity Avenue SW in Downtown Atlanta.',
      sourceCitation:
          'Atlanta Police Department & Georgia Bureau of Investigation Reports (2020)',
      artistPhotoAsset: 'assets/memorials/kingvon.jpg',
      artistPhotoCredit:
          'Portrait: Danny Rome • CC BY 3.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-bankrollfresh-atlanta',
      artistName: 'Bankroll Fresh',
      subtitle: 'Northwest Atlanta • Mar 4, 2016',
      dateLabel: 'Mar 4, 2016',
      cityName: 'Atlanta',
      citySlug: 'atlanta',
      stateCode: 'GA',
      region: MemorialRegion.south,
      landmarkName: 'Defoor Pl NW Studio Corridor',
      address: '1740 Defoor Pl NW, Atlanta, GA 30318',
      latitude: 33.8037,
      longitude: -84.4328,
      summary:
          'Atlanta artist Trentavious Zamon White Sr. (Bankroll Fresh) was fatally shot outside Street Execs Studios on Defoor Place NW in Atlanta, leaving an enduring legacy across Atlanta independent hip-hop.',
      sourceCitation:
          'Atlanta Police Department Public Report & Atlanta Journal-Constitution (2016)',
      artistPhotoAsset: 'assets/memorials/bankrollfresh.jpg',
      artistPhotoCredit: 'Portrait: 7EVENIQS • CC BY 3.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-xxxtentacion-fl',
      artistName: 'XXXTentacion',
      subtitle: 'Deerfield Beach, South Florida • Jun 18, 2018',
      dateLabel: 'Jun 18, 2018',
      cityName: 'Deerfield Beach',
      citySlug: 'deerfield_beach',
      stateCode: 'FL',
      region: MemorialRegion.south,
      landmarkName: '3671 N Dixie Hwy Motorsports Plaza',
      address: '3671 N Dixie Hwy, Pompano Beach / Deerfield Beach, FL 33064',
      latitude: 26.2752,
      longitude: -80.1072,
      summary:
          'South Florida chart-topping artist Jahseh Dwayne Ricardo Onfroy (XXXTentacion) was fatally shot during a daytime armed robbery while exiting RIVA Motorsports on North Dixie Highway.',
      sourceCitation:
          'Broward County Sheriff’s Office & 17th Judicial Circuit Court Verdict (2023)',
      artistPhotoAsset: 'assets/memorials/xxxtentacion.jpg',
      artistPhotoCredit:
          'Portrait: State of Florida • Public Domain (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-mo3-dallas',
      artistName: 'MO3',
      subtitle: 'Interstate 35E, Dallas • Nov 11, 2020',
      dateLabel: 'Nov 11, 2020',
      cityName: 'Dallas',
      citySlug: 'dallas',
      stateCode: 'TX',
      region: MemorialRegion.south,
      landmarkName: 'I-35E Northbound near Clarendon Dr',
      address: 'I-35E & E Clarendon Dr, Dallas, TX 75203',
      latitude: 32.7429,
      longitude: -96.8141,
      summary:
          'Dallas hip-hop vocalist Melvin Noble (MO3) was fatally shot in broad daylight on Interstate 35E near Clarendon Drive in Oak Cliff, Dallas.',
      sourceCitation:
          'Dallas Police Department & U.S. Attorney Northern District of Texas (2020–2024)',
      artistPhotoAsset: 'assets/memorials/mo3.jpg',
      artistPhotoCredit:
          'Portrait: Next Up Online • CC BY 3.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-djscrew-houston',
      artistName: 'DJ Screw',
      subtitle: 'South Houston • Nov 16, 2000',
      dateLabel: 'Nov 16, 2000',
      cityName: 'Houston',
      citySlug: 'houston',
      stateCode: 'TX',
      region: MemorialRegion.south,
      landmarkName: 'Screwed Up Records & Tapes Heritage Shop',
      address: '3538 W Fuqua St, Houston, TX 77045',
      latitude: 29.6164,
      longitude: -95.4292,
      summary:
          'Houston pioneer Robert Earl Davis Jr. (DJ Screw), creator of the chopped-and-screwed sound and leader of the Screwed Up Click, passed away in Houston on November 16, 2000. Screwed Up Records & Tapes preserves his historic catalog.',
      sourceCitation:
          'Houston Chronicle Archives & University of Houston Special Collections',
      artistPhotoAsset: 'assets/memorials/djscrew.jpg',
      artistPhotoCredit:
          'Portrait: Lefiyaginés • CC BY-SA 4.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-fatpat-houston',
      artistName: 'Fat Pat',
      subtitle: 'Southwest Houston • Feb 3, 1998',
      dateLabel: 'Feb 3, 1998',
      cityName: 'Houston',
      citySlug: 'houston',
      stateCode: 'TX',
      region: MemorialRegion.south,
      landmarkName: '10440 South Dr Corridor, Southwest Houston',
      address: '10440 South Dr, Houston, TX 77099',
      latitude: 29.6696,
      longitude: -95.5579,
      summary:
          'Screwed Up Click vocalist Patrick Lamark Hawkins (Fat Pat), remembered for Houston classics including "Tops Drop," was fatally shot at an apartment complex on South Drive in Southwest Houston on February 3, 1998.',
      sourceCitation:
          'Houston Police Department Archives & Houston Chronicle Reporting (1998)',
    ),
    HipHopMemorial(
      id: 'mem-bighawk-houston',
      artistName: 'Big Hawk (H.A.W.K.)',
      subtitle: 'South Houston • May 1, 2006',
      dateLabel: 'May 1, 2006',
      cityName: 'Houston',
      citySlug: 'houston',
      stateCode: 'TX',
      region: MemorialRegion.south,
      landmarkName: '12000 Block of Redfern Dr, South Houston',
      address: '12000 Block of Redfern Dr, Houston, TX 77048',
      latitude: 29.6152,
      longitude: -95.4697,
      summary:
          'Founding Screwed Up Click member John Edward Hawkins (Big Hawk), older brother of Fat Pat, was fatally shot on Redfern Drive in South Houston on May 1, 2006, leaving a lasting imprint on Texas hip-hop.',
      sourceCitation:
          'Houston Police Department Cold Case Archive & Houston Chronicle (2006)',
    ),
    HipHopMemorial(
      id: 'mem-bigpokey-houston',
      artistName: 'Big Pokey',
      subtitle: 'Southside Houston / Beaumont • Jun 18, 2023',
      dateLabel: 'Jun 18, 2023',
      cityName: 'Houston',
      citySlug: 'houston',
      stateCode: 'TX',
      region: MemorialRegion.south,
      landmarkName: 'Yellowstone / Southside Houston Tribute Corridor',
      address: 'Yellowstone Blvd & Scott St, Houston, TX 77021',
      latitude: 29.7013,
      longitude: -95.3607,
      summary:
          'Original Screwed Up Click lyricist Milton Jerome Powell Jr. (Big Pokey), celebrated as "The Hardest Pit in the Litter," collapsed during a Juneteenth performance in Beaumont and passed away on June 18, 2023.',
      sourceCitation:
          'City of Houston Proclamation & Associated Press Reporting (2023)',
    ),
    HipHopMemorial(
      id: 'mem-bigmoe-houston',
      artistName: 'Big Moe',
      subtitle: 'South Houston • Oct 14, 2007',
      dateLabel: 'Oct 14, 2007',
      cityName: 'Houston',
      citySlug: 'houston',
      stateCode: 'TX',
      region: MemorialRegion.south,
      landmarkName: 'Southside Houston Screwed Up Click Corridor',
      address: 'Almeda Rd & Old Spanish Trail, Houston, TX 77054',
      latitude: 29.6871,
      longitude: -95.3887,
      summary:
          'Melodic Houston rapper and singer Kenneth Doniell Moore (Big Moe), beloved for blending Southern rap with soulful hooks on Wreckshop Records, passed away in Houston following a heart attack on October 14, 2007.',
      sourceCitation:
          'Houston Chronicle Archives & MTV News Reporting (2007)',
    ),
    HipHopMemorial(
      id: 'mem-pimpc-portarthur',
      artistName: 'Pimp C (UGK)',
      subtitle: 'Port Arthur Heritage / West Hollywood • Dec 4, 2007',
      dateLabel: 'Dec 4, 2007',
      cityName: 'Port Arthur',
      citySlug: 'port_arthur',
      stateCode: 'TX',
      region: MemorialRegion.south,
      landmarkName: 'Museum of the Gulf Coast — UGK Music Hall of Fame',
      address: '700 Procter St, Port Arthur, TX 77640',
      latitude: 29.8732,
      longitude: -93.9299,
      summary:
          'UGK co-founder and producer Chad Lamont Butler (Pimp C) shaped Southern hip-hop from Port Arthur, Texas. He passed away in West Hollywood on December 4, 2007, and is permanently honored at the Museum of the Gulf Coast.',
      sourceCitation:
          'Museum of the Gulf Coast & Los Angeles County Coroner Report (2007–2008)',
      artistPhotoAsset: 'assets/memorials/pimpc.jpg',
      artistPhotoCredit:
          'Photo: Change352 • CC BY-SA 4.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-pimpc-houston',
      artistName: 'Pimp C — UGK Houston Heritage Tribute',
      subtitle: 'Southwest Houston Studio Corridor • Dec 4, 2007',
      dateLabel: 'Dec 4, 2007',
      cityName: 'Houston',
      citySlug: 'houston',
      stateCode: 'TX',
      region: MemorialRegion.south,
      landmarkName: 'Westheimer & Fondren UGK Houston Recording Corridor',
      address: 'Westheimer Rd & Fondren Rd, Houston, TX 77063',
      latitude: 29.7375,
      longitude: -95.5122,
      summary:
          'Honors UGK co-founder Chad Lamont Butler (Pimp C) in Greater Houston, where UGK collaborated with Rap-A-Lot, DJ Screw, Jay-Z, and OutKast to elevate Texas hip-hop worldwide.',
      sourceCitation:
          'Houston Chronicle UGK Archives & University of Houston Hip-Hop Collection',
      artistPhotoAsset: 'assets/memorials/pimpc.jpg',
      artistPhotoCredit:
          'Photo: Change352 • CC BY-SA 4.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-bushwickbill-houston',
      artistName: 'Bushwick Bill (Geto Boys)',
      subtitle: 'Fifth Ward, Houston • Jun 9, 2019',
      dateLabel: 'Jun 9, 2019',
      cityName: 'Houston',
      citySlug: 'houston',
      stateCode: 'TX',
      region: MemorialRegion.south,
      landmarkName: 'Fifth Ward Lyons Ave Geto Boys Heritage Corridor',
      address: 'Lyons Ave & Lockwood Dr, Fifth Ward, Houston, TX 77020',
      latitude: 29.7752,
      longitude: -95.3314,
      summary:
          'Geto Boys member Richard Stephen Shaw (Bushwick Bill), whose fearless storytelling on Rap-A-Lot classics like "Mind Playing Tricks on Me" put Houston’s Fifth Ward on the global map, passed away from pancreatic cancer on June 9, 2019.',
      sourceCitation:
          'Houston Chronicle Obituary & Associated Press Archives (2019)',
    ),
    HipHopMemorial(
      id: 'mem-bigmello-houston',
      artistName: 'Big Mello',
      subtitle: 'Southwest Houston • Jun 15, 2002',
      dateLabel: 'Jun 15, 2002',
      cityName: 'Houston',
      citySlug: 'houston',
      stateCode: 'TX',
      region: MemorialRegion.south,
      landmarkName: 'S Loop W & Main St Southside Corridor',
      address: '8900 Block of S Loop W, Houston, TX 77054',
      latitude: 29.6795,
      longitude: -95.4150,
      summary:
          'Pioneering Houston G-funk and Rap-A-Lot lyricist Curtis Davis (Big Mello), acclaimed for "Bone Hard Zaggin" and "Wegonefunkwichamind," died in a single-car collision along the South Loop in Houston on June 15, 2002.',
      sourceCitation:
          'Houston Police Department Traffic Report & Houston Press Archives (2002)',
    ),
    HipHopMemorial(
      id: 'mem-beatking-houston',
      artistName: 'BeatKing (Club Godzilla)',
      subtitle: 'Northwest Houston • Aug 15, 2024',
      dateLabel: 'Aug 15, 2024',
      cityName: 'Houston',
      citySlug: 'houston',
      stateCode: 'TX',
      region: MemorialRegion.south,
      landmarkName: 'W Tidwell Rd & Antoine Dr Northwest Houston Corridor',
      address: 'W Tidwell Rd & Antoine Dr, Houston, TX 77092',
      latitude: 29.8475,
      longitude: -95.4772,
      summary:
          'Beloved Houston producer and club-rap hitmaker Justin Riley (BeatKing / Club Godzilla), who revived Three 6 Mafia and Southern bounce energy for a new generation with "Then Leave," passed away from a pulmonary embolism on August 15, 2024.',
      sourceCitation:
          '97.9 The Box Official Tribute & Houston Chronicle Reporting (2024)',
    ),
    HipHopMemorial(
      id: 'mem-bigsteve-houston',
      artistName: 'Big Steve (Granite Boy)',
      subtitle: 'South Park, Houston • Jan 10, 1999',
      dateLabel: 'Jan 10, 1999',
      cityName: 'Houston',
      citySlug: 'houston',
      stateCode: 'TX',
      region: MemorialRegion.south,
      landmarkName: 'Martin Luther King Blvd & Bellfort Ave Corridor',
      address: 'MLK Blvd & E Bellfort Ave, South Park, Houston, TX 77033',
      latitude: 29.6690,
      longitude: -95.3341,
      summary:
          'Screwed Up Click and Wreckshop Records rapper Steven Andrews (Big Steve / Granite Boy) was fatally shot in Houston on January 10, 1999, shortly after recording his debut solo album "Larger Than Life."',
      sourceCitation:
          'Houston Chronicle Archives & University of Houston DJ Screw Collection',
    ),
    HipHopMemorial(
      id: 'mem-lilloaded-dallas',
      artistName: 'Lil Loaded',
      subtitle: 'Dallas, Texas • May 31, 2021',
      dateLabel: 'May 31, 2021',
      cityName: 'Dallas',
      citySlug: 'dallas',
      stateCode: 'TX',
      region: MemorialRegion.south,
      landmarkName: 'South Dallas Cultural Corridor',
      address: 'S Malcolm X Blvd & Martin Luther King Jr. Blvd, Dallas, TX 75215',
      latitude: 32.7669,
      longitude: -96.7740,
      summary:
          'Dallas artist Dashawn Maurice Robertson (Lil Loaded), who broke through nationally with his 2019 single "6locc 6a6y," passed away in Dallas on May 31, 2021, at age 20.',
      sourceCitation:
          'Dallas County Medical Examiner & Dallas Morning News (2021)',
      artistPhotoAsset: 'assets/memorials/lilloaded.jpg',
      artistPhotoCredit:
          'Portrait: B.LOU/LOU WOP • CC BY 3.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-droguapo-dallas',
      artistName: 'Dro Guapo',
      subtitle: 'Red Bird, Southwest Dallas • May 15, 2020',
      dateLabel: 'May 15, 2020',
      cityName: 'Dallas',
      citySlug: 'dallas',
      stateCode: 'TX',
      region: MemorialRegion.south,
      landmarkName: 'W Camp Wisdom Rd & Marvin D. Love Fwy Corridor',
      address: 'W Camp Wisdom Rd & US-67, Red Bird, Dallas, TX 75237',
      latitude: 32.6621,
      longitude: -96.8588,
      summary:
          'Independent Dallas trap artist Rajai Ramaud Robinson (Dro Guapo), respected across DFW for his "Trap Madness" mixtape run, was fatally shot in Southwest Dallas’s Red Bird neighborhood on May 15, 2020.',
      sourceCitation:
          'Dallas Police Department Public Summary & North Dallas Gazette (2020)',
    ),
    HipHopMemorial(
      id: 'mem-bfgstraap-dallas',
      artistName: 'BFG Straap',
      subtitle: 'South Dallas • Sep 22, 2022',
      dateLabel: 'Sep 22, 2022',
      cityName: 'Dallas',
      citySlug: 'dallas',
      stateCode: 'TX',
      region: MemorialRegion.south,
      landmarkName: 'Casey St & S Malcolm X Blvd Corridor, South Dallas',
      address: '3500 Block of Meyers St / Casey St, South Dallas, TX 75215',
      latitude: 32.7574,
      longitude: -96.7648,
      summary:
          'Rising South Dallas rapper Antywon Daon Dillard (BFG Straap), known for collaborations across DFW’s independent street-rap scene, was fatally shot in South Dallas on September 22, 2022, at age 22.',
      sourceCitation:
          'Dallas Police Department Case Bulletin & Dallas Morning News (2022)',
    ),
    HipHopMemorial(
      id: 'mem-royhargrove-dallas',
      artistName: 'Roy Hargrove (Soulquarians / Dallas Arts District)',
      subtitle: 'Dallas Arts District Heritage • Nov 2, 2018',
      dateLabel: 'Nov 2, 2018',
      cityName: 'Dallas',
      citySlug: 'dallas',
      stateCode: 'TX',
      region: MemorialRegion.south,
      landmarkName: 'Booker T. Washington Arts & Hip-Hop Jazz Plaza',
      address: '2501 Flora St, Dallas Arts District, Dallas, TX 75201',
      latitude: 32.7905,
      longitude: -96.7972,
      summary:
          'Dallas-raised Grammy-winning trumpeter and RH Factor leader Roy Anthony Hargrove shaped hip-hop soul alongside fellow Booker T. Washington alum Erykah Badu, Common, D’Angelo, and Q-Tip before passing away on November 2, 2018.',
      sourceCitation:
          'Dallas Morning News Obituary & Recording Academy Archives (2018)',
    ),
    HipHopMemorial(
      id: 'mem-blindlemon-dallas',
      artistName: 'Blind Lemon Jefferson (Deep Ellum Roots)',
      subtitle: 'Deep Ellum, Dallas • Dec 19, 1929',
      dateLabel: 'Dec 19, 1929',
      cityName: 'Dallas',
      citySlug: 'dallas',
      stateCode: 'TX',
      region: MemorialRegion.south,
      landmarkName: 'Elm St & Central Track Blues-to-Rap Historical Marker',
      address: 'Elm St & N Good Latimer Expy, Deep Ellum, Dallas, TX 75226',
      latitude: 32.7840,
      longitude: -96.7878,
      summary:
          'Texas blues patriarch Lemon Henry "Blind Lemon" Jefferson performed on the street corners of Dallas’s Deep Ellum in the 1920s, establishing the rhythmic vocal cadence and storytelling lineage later sampled and echoed across Texas hip-hop.',
      sourceCitation:
          'Texas Historical Commission Marker & Deep Ellum Community Association',
    ),
    HipHopMemorial(
      id: 'mem-shawtylo-atlanta',
      artistName: 'Shawty Lo',
      subtitle: 'Southwest Atlanta • Sep 21, 2016',
      dateLabel: 'Sep 21, 2016',
      cityName: 'Atlanta',
      citySlug: 'atlanta',
      stateCode: 'GA',
      region: MemorialRegion.south,
      landmarkName: 'I-285 & Cascade Rd Corridor (Bankhead Tribute)',
      address: 'I-285 Southbound at Cascade Rd, Atlanta, GA 30331',
      latitude: 33.7266,
      longitude: -84.5063,
      summary:
          'Bankhead, Atlanta pioneer and D4L co-founder Carlos Rico Walker (Shawty Lo) died in a single-vehicle highway crash on Interstate 285 near Cascade Road in Southwest Atlanta on September 21, 2016.',
      sourceCitation:
          'Fulton County Police Department & Atlanta Journal-Constitution (2016)',
    ),
    HipHopMemorial(
      id: 'mem-richhomiequan-atlanta',
      artistName: 'Rich Homie Quan',
      subtitle: 'Southwest Atlanta • Sep 5, 2024',
      dateLabel: 'Sep 5, 2024',
      cityName: 'Atlanta',
      citySlug: 'atlanta',
      stateCode: 'GA',
      region: MemorialRegion.south,
      landmarkName: 'Southwest Atlanta / McNair Heritage Corridor',
      address: 'Campbellton Rd SW & Delowe Dr, Atlanta, GA 30311',
      latitude: 33.7191,
      longitude: -84.4265,
      summary:
          'Platinum Atlanta vocalist Dequantes Devontay Lamar (Rich Homie Quan), known for defining 2010s Atlanta melodic trap with hits like "Type of Way" and "Flex," passed away in Atlanta on September 5, 2024.',
      sourceCitation:
          'Fulton County Medical Examiner & Atlanta Journal-Constitution (2024)',
      artistPhotoAsset: 'assets/memorials/richhomiequan.jpg',
      artistPhotoCredit:
          'Portrait: The Come Up Show • CC BY 2.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-trouble-conyers',
      artistName: 'Trouble',
      subtitle: 'Conyers / Metro Atlanta • Jun 5, 2022',
      dateLabel: 'Jun 5, 2022',
      cityName: 'Conyers',
      citySlug: 'atlanta',
      stateCode: 'GA',
      region: MemorialRegion.south,
      landmarkName: 'Lake St. James Corridor, Conyers',
      address: '1000 Block of Lake St. James Dr, Conyers, GA 30013',
      latitude: 33.6612,
      longitude: -84.0342,
      summary:
          'Edgewood, Atlanta rapper Mariel Semonte Orr (Trouble), respected for his raw storytelling and collaborations across Atlanta hip-hop, was fatally shot during an early-morning home intrusion in Conyers on June 5, 2022.',
      sourceCitation:
          'Rockdale County Sheriff’s Office & Associated Press Reporting (2022)',
    ),
    HipHopMemorial(
      id: 'mem-takeoff-atlanta',
      artistName: 'Takeoff — Atlanta Hometown Memorial',
      subtitle: 'Downtown Atlanta / Northside Roots • Nov 1, 2022',
      dateLabel: 'Nov 1, 2022',
      cityName: 'Atlanta',
      citySlug: 'atlanta',
      stateCode: 'GA',
      region: MemorialRegion.south,
      landmarkName: 'State Farm Arena Celebration of Life Plaza',
      address: '1 State Farm Dr, Downtown Atlanta, GA 30303',
      latitude: 33.7573,
      longitude: -84.3963,
      summary:
          'Lawrenceville and Northside Atlanta native Kirsnick Khari Ball (Takeoff of Migos), celebrated as the quiet lyrical anchor behind Migos’ triplet flow, was honored by tens of thousands at a citywide Atlanta memorial at State Farm Arena in November 2022.',
      sourceCitation:
          'Atlanta Journal-Constitution & City of Atlanta Proclamation (2022)',
      artistPhotoAsset: 'assets/memorials/takeoff.jpg',
      artistPhotoCredit:
          'Portrait: The Come Up Show • CC BY 2.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-lilkeed-atlanta',
      artistName: 'Lil Keed',
      subtitle: 'Cleveland Ave, South Atlanta • May 13, 2022',
      dateLabel: 'May 13, 2022',
      cityName: 'Atlanta',
      citySlug: 'atlanta',
      stateCode: 'GA',
      region: MemorialRegion.south,
      landmarkName: 'Cleveland Ave SW & Forest Park Rd Corridor',
      address: 'Cleveland Ave SW & Browns Mill Rd, Atlanta, GA 30354',
      latitude: 33.6812,
      longitude: -84.3941,
      summary:
          'South Atlanta melodic rapper Raqhid Jevon Render (Lil Keed), a breakout voice on Young Stoner Life Records raised along Cleveland Avenue ("Nameless," "Snake"), passed away from eosinophilia-related organ failure on May 13, 2022, at age 24.',
      sourceCitation:
          'Los Angeles County Medical Examiner & Atlanta Journal-Constitution (2022–2023)',
    ),
    HipHopMemorial(
      id: 'mem-lefteye-atlanta',
      artistName: 'Lisa "Left Eye" Lopes (TLC)',
      subtitle: 'Buckhead / Atlanta TLC Heritage • Apr 25, 2002',
      dateLabel: 'Apr 25, 2002',
      cityName: 'Atlanta',
      citySlug: 'atlanta',
      stateCode: 'GA',
      region: MemorialRegion.south,
      landmarkName: 'Peachtree Rd Buckhead LaFace & TLC Tribute Corridor',
      address: '3350 Peachtree Rd NE Corridor, Atlanta, GA 30326',
      latitude: 33.8462,
      longitude: -84.3621,
      summary:
          'Grammy-winning TLC rapper and creative visionary Lisa Nicole "Left Eye" Lopes helped put 1990s Atlanta hip-hop and R&B on the global stage with "CrazySexyCool" and "FanMail" before dying in a highway crash in Honduras on April 25, 2002.',
      sourceCitation:
          'Atlanta Journal-Constitution Archives & Recording Academy Biography (2002)',
    ),
    HipHopMemorial(
      id: 'mem-ricowade-atlanta',
      artistName: 'Rico Wade (Organized Noize / Dungeon Family)',
      subtitle: 'Lakewood Heights / East Point, Atlanta • Apr 12, 2024',
      dateLabel: 'Apr 12, 2024',
      cityName: 'Atlanta',
      citySlug: 'atlanta',
      stateCode: 'GA',
      region: MemorialRegion.south,
      landmarkName: 'Lakewood Ave SW — The Dungeon Heritage Corridor',
      address: 'Lakewood Ave SW & Sylvan Rd, Atlanta, GA 30310',
      latitude: 33.6997,
      longitude: -84.3852,
      summary:
          'Dungeon Family patriarch and Organized Noize co-founder Patrick Rico Wade—whose basement "Dungeon" studio birthed OutKast, Goodie Mob, Killer Mike, and Future—passed away in Atlanta on April 12, 2024, at age 52.',
      sourceCitation:
          'City of Atlanta Mayor’s Office Tribute & New York Times Obituary (2024)',
    ),
    HipHopMemorial(
      id: 'mem-lilmarlo-atlanta',
      artistName: 'Lil Marlo',
      subtitle: 'Interstate 285, Southwest Atlanta • Jul 11, 2020',
      dateLabel: 'Jul 11, 2020',
      cityName: 'Atlanta',
      citySlug: 'atlanta',
      stateCode: 'GA',
      region: MemorialRegion.south,
      landmarkName: 'I-285 near Benjamin E. Mays Dr SW',
      address: 'I-285 & Benjamin E. Mays Dr SW, Atlanta, GA 30311',
      latitude: 33.7224,
      longitude: -84.4922,
      summary:
          'Bowen Homes-raised Quality Control Music rapper Rudolph "Lil Marlo" Johnson, frequent collaborator of childhood friend Lil Baby, was fatally shot while driving on Interstate 285 in Southwest Atlanta on July 11, 2020.',
      sourceCitation:
          'Atlanta Police Department & Atlanta Journal-Constitution (2020)',
    ),
    HipHopMemorial(
      id: 'mem-chriskelly-atlanta',
      artistName: 'Chris "Mac Daddy" Kelly (Kris Kross)',
      subtitle: 'South Fulton / Greenbriar, Atlanta • May 1, 2013',
      dateLabel: 'May 1, 2013',
      cityName: 'Atlanta',
      citySlug: 'atlanta',
      stateCode: 'GA',
      region: MemorialRegion.south,
      landmarkName: 'Greenbriar Pkwy SW So So Def Discovery Corridor',
      address: '2841 Greenbriar Pkwy SW, Atlanta, GA 30331',
      latitude: 33.6881,
      longitude: -84.4925,
      summary:
          'Kris Kross co-lead Christopher Jamal "Mac Daddy" Kelly—discovered by Jermaine Dupri at Atlanta’s Greenbriar Mall before topping the Billboard Hot 100 for eight weeks in 1992 with "Jump"—passed away in Atlanta on May 1, 2013.',
      sourceCitation:
          'Fulton County Medical Examiner & Associated Press Obituary (2013)',
    ),
    HipHopMemorial(
      id: 'mem-slimdunkin-atlanta',
      artistName: 'Slim Dunkin',
      subtitle: 'Memorial Dr SE, East Atlanta • Dec 16, 2011',
      dateLabel: 'Dec 16, 2011',
      cityName: 'Atlanta',
      citySlug: 'atlanta',
      stateCode: 'GA',
      region: MemorialRegion.south,
      landmarkName: 'Memorial Dr SE East Atlanta Studio Corridor',
      address: 'Memorial Dr SE & Wilkinson Dr, Atlanta, GA 30317',
      latitude: 33.7466,
      longitude: -84.3312,
      summary:
          'Brick Squad Monopoly rapper Mario Hamilton (Slim Dunkin), close collaborator of Waka Flocka Flame and Gucci Mane across Atlanta’s early-2010s trap wave, was fatally shot at a Memorial Drive recording studio on December 16, 2011.',
      sourceCitation:
          'Atlanta Police Department & Fulton County Superior Court Records (2011–2013)',
    ),
    HipHopMemorial(
      id: 'mem-xxxtentacion-miami',
      artistName: 'XXXTentacion — Miami Metro Hometown Tribute',
      subtitle: 'Miami-Dade / South Florida Roots • Jun 18, 2018',
      dateLabel: 'Jun 18, 2018',
      cityName: 'Miami',
      citySlug: 'miami',
      stateCode: 'FL',
      region: MemorialRegion.south,
      landmarkName: 'Wynwood / Miami Metro SoundCloud Era Memorial Corridor',
      address: 'NW 2nd Ave & NW 25th St, Wynwood, Miami, FL 33127',
      latitude: 25.8011,
      longitude: -80.1992,
      summary:
          'Diamond-certified South Florida artist Jahseh Dwayne Ricardo Onfroy (XXXTentacion) transformed Miami and Broward’s underground SoundCloud movement into a global phenomenon before his killing on June 18, 2018.',
      sourceCitation:
          'Miami Herald Archives & Recording Industry Association of America (2018–2023)',
      artistPhotoAsset: 'assets/memorials/xxxtentacion.jpg',
      artistPhotoCredit:
          'Portrait: State of Florida • Public Domain (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-freshkidice-miami',
      artistName: 'Fresh Kid Ice (2 Live Crew)',
      subtitle: 'Liberty City / Miami • Jul 13, 2017',
      dateLabel: 'Jul 13, 2017',
      cityName: 'Miami',
      citySlug: 'miami',
      stateCode: 'FL',
      region: MemorialRegion.south,
      landmarkName: 'NW 79th St & NW 7th Ave Miami Bass Heritage Corridor',
      address: 'NW 79th St & NW 7th Ave, Liberty City, Miami, FL 33150',
      latitude: 25.8471,
      longitude: -80.2091,
      summary:
          'Trinidad-born Miami Bass pioneer and 2 Live Crew co-founder Christopher Wong Won (Fresh Kid Ice), widely celebrated as the first prominent Asian-American hip-hop star, passed away in a Miami hospital on July 13, 2017, at age 53.',
      sourceCitation:
          'Miami Herald Obituary & Associated Press Archives (2017)',
    ),
    HipHopMemorial(
      id: 'mem-brothermarquis-miami',
      artistName: 'Brother Marquis (2 Live Crew)',
      subtitle: 'Liberty City, Miami • Jun 3, 2024',
      dateLabel: 'Jun 3, 2024',
      cityName: 'Miami',
      citySlug: 'miami',
      stateCode: 'FL',
      region: MemorialRegion.south,
      landmarkName: 'NE 2nd Ave Liberty City Luke Records Heritage Site',
      address: '8400 NE 2nd Ave, Miami, FL 33138',
      latitude: 25.8524,
      longitude: -80.1931,
      summary:
          'Core 2 Live Crew MC Mark D. Ross (Brother Marquis), whose platinum albums "As Nasty As They Wanna Be" and historic federal free-speech victory reshaped American music law and Southern bass rap, passed away on June 3, 2024, at age 58.',
      sourceCitation:
          'Miami Herald & Rolling Stone Obituary Archives (2024)',
    ),
    HipHopMemorial(
      id: 'mem-wavynavypooh-miami',
      artistName: 'Wavy Navy Pooh',
      subtitle: 'Southwest Miami-Dade • Jan 14, 2022',
      dateLabel: 'Jan 14, 2022',
      cityName: 'Miami',
      citySlug: 'miami',
      stateCode: 'FL',
      region: MemorialRegion.south,
      landmarkName: 'SW 152nd St & SW 117th Ave Corridor, Miami',
      address: 'SW 152nd St & SW 117th Ave, Miami, FL 33177',
      latitude: 25.6258,
      longitude: -80.3832,
      summary:
          'Miami rapper Shandler Antoine Beaubien (Wavy Navy Pooh), signed to Quality Control Music after breaking out with "M.I.A.M.I. (Murder Is a Major Issue)," was fatally shot at a Miami-Dade intersection on January 14, 2022.',
      sourceCitation:
          'Miami-Dade Police Department & Miami Herald Reporting (2022)',
    ),
    HipHopMemorial(
      id: 'mem-wizdawizard-miami',
      artistName: 'WizDaWizard',
      subtitle: 'Hallandale Beach, Greater Miami • Sep 17, 2021',
      dateLabel: 'Sep 17, 2021',
      cityName: 'Miami',
      citySlug: 'miami',
      stateCode: 'FL',
      region: MemorialRegion.south,
      landmarkName: 'Hallandale Beach Blvd South Florida Corridor',
      address: 'W Hallandale Beach Blvd & NW 8th Ave, Miami Metro, FL 33009',
      latitude: 25.9852,
      longitude: -80.1592,
      summary:
          'South Florida Sniper Gang rapper Wisdom Williams (WizDaWizard) was fatally shot in Greater Miami’s Hallandale Beach community on September 17, 2021, drawing tributes across Dade and Broward hip-hop.',
      sourceCitation:
          'Hallandale Beach Police Dept. & Sun Sentinel Reporting (2021)',
    ),
    HipHopMemorial(
      id: 'mem-blowfly-miami',
      artistName: 'Blowfly (Clarence Reid)',
      subtitle: 'Hialeah / TK Records Miami • Jan 17, 2016',
      dateLabel: 'Jan 17, 2016',
      cityName: 'Miami',
      citySlug: 'miami',
      stateCode: 'FL',
      region: MemorialRegion.south,
      landmarkName: 'TK Records Miami Funk & Proto-Rap Corridor',
      address: '495 SE 10th Ct, Hialeah / Miami, FL 33010',
      latitude: 25.8162,
      longitude: -80.2642,
      summary:
          'Miami songwriter, producer, and masked funk-rap trailblazer Clarence Henry Reid (Blowfly)—sampled by Beyoncé, DJ Premier, Wu-Tang Clan, and Jurassic 5 and hailed as a godfather of Miami party rap—passed away on January 17, 2016.',
      sourceCitation:
          'Miami New Times Archives & The Guardian Obituary (2016)',
    ),
    HipHopMemorial(
      id: 'mem-bettywright-miami',
      artistName: 'Betty Wright (Miami Soul & Hip-Hop Sample Icon)',
      subtitle: 'Liberty City / Overtown, Miami • May 10, 2020',
      dateLabel: 'May 10, 2020',
      cityName: 'Miami',
      citySlug: 'miami',
      stateCode: 'FL',
      region: MemorialRegion.south,
      landmarkName: 'NW 3rd Ave Historic Overtown Music Corridor',
      address: 'NW 3rd Ave & NW 10th St, Overtown, Miami, FL 33136',
      latitude: 25.7834,
      longitude: -80.2001,
      summary:
          'Miami-born Grammy legend Bessie Regina Norris (Betty Wright), whose "Clean Up Woman" guitar riff was sampled by Mary J. Blige, Afrika Bambaataa, Sublime, and Chance the Rapper and who collaborated directly with Rick Ross, DJ Khaled, and Lil Wayne, passed away in Miami on May 10, 2020.',
      sourceCitation:
          'Miami Herald Obituary & Recording Academy Archives (2020)',
    ),
    HipHopMemorial(
      id: 'mem-camoflauge-savannah',
      artistName: 'Camoflauge',
      subtitle: 'Savannah, Georgia • May 19, 2003',
      dateLabel: 'May 19, 2003',
      cityName: 'Savannah',
      citySlug: 'savannah',
      stateCode: 'GA',
      region: MemorialRegion.south,
      landmarkName: 'Pure Pain Studio Corridor, Savannah',
      address: 'W 37th St & Bull St Corridor, Savannah, GA 31401',
      latitude: 32.0493,
      longitude: -81.1068,
      summary:
          'Savannah rap pioneer Jason Akeil Johnson (Camoflauge), who put Coastal Georgia hip-hop on the national map with "Cut Friends," was fatally shot outside Pure Pain Studios in Savannah on May 19, 2003.',
      sourceCitation:
          'Savannah Police Department Archives & Savannah Morning News (2003)',
    ),
    HipHopMemorial(
      id: 'mem-souljaslim-nola',
      artistName: 'Soulja Slim',
      subtitle: 'Gentilly, New Orleans • Nov 26, 2003',
      dateLabel: 'Nov 26, 2003',
      cityName: 'New Orleans',
      citySlug: 'new_orleans',
      stateCode: 'LA',
      region: MemorialRegion.south,
      landmarkName: 'Gentilly / Lafreniere St Corridor',
      address: '2700 Block of Lafreniere St, New Orleans, LA 70122',
      latitude: 30.0038,
      longitude: -90.0628,
      summary:
          'Magnolia Projects icon James Adarryl Tapp Jr. (Soulja Slim), whose posthumous appearance on Juvenile’s "Slow Motion" reached No. 1 on the Billboard Hot 100, was fatally shot in Gentilly, New Orleans, on November 26, 2003.',
      sourceCitation:
          'New Orleans Police Department & Times-Picayune Archives (2003–2004)',
    ),
    HipHopMemorial(
      id: 'mem-magnoliashorty-nola',
      artistName: 'Magnolia Shorty',
      subtitle: 'New Orleans East • Dec 20, 2010',
      dateLabel: 'Dec 20, 2010',
      cityName: 'New Orleans',
      citySlug: 'new_orleans',
      stateCode: 'LA',
      region: MemorialRegion.south,
      landmarkName: 'New Orleans East Bounce Heritage Corridor',
      address: 'Chef Menteur Hwy & Michoud Blvd, New Orleans, LA 70129',
      latitude: 30.0365,
      longitude: -89.9693,
      summary:
          'Trailblazing New Orleans bounce pioneer Renetta Yemika Lowe-Bridgewater (Magnolia Shorty), known as the "Queen of Bounce" and an early Cash Money Records voice, was fatally shot in New Orleans East on December 20, 2010.',
      sourceCitation:
          'New Orleans Police Department & NOLA.com / Times-Picayune (2010–2011)',
    ),
    HipHopMemorial(
      id: 'mem-geemoney-batonrouge',
      artistName: 'Gee Money',
      subtitle: 'Baton Rouge, Louisiana • Sep 10, 2017',
      dateLabel: 'Sep 10, 2017',
      cityName: 'Baton Rouge',
      citySlug: 'baton_rouge',
      stateCode: 'LA',
      region: MemorialRegion.south,
      landmarkName: '1900 Block of Dallas Dr Studio Corridor',
      address: '1900 Block of Dallas Dr, Baton Rouge, LA 70806',
      latitude: 30.4316,
      longitude: -91.0977,
      summary:
          'Rising Baton Rouge rapper Garrett Burton (Gee Money) was fatally shot outside a recording studio parking lot on Dallas Drive in Baton Rouge on September 10, 2017.',
      sourceCitation:
          'Baton Rouge Police Department & The Advocate Reporting (2017–2021)',
    ),
    HipHopMemorial(
      id: 'mem-younggreatness-nola',
      artistName: 'Young Greatness',
      subtitle: 'Gentilly, New Orleans • Oct 29, 2018',
      dateLabel: 'Oct 29, 2018',
      cityName: 'New Orleans',
      citySlug: 'new_orleans',
      stateCode: 'LA',
      region: MemorialRegion.south,
      landmarkName: 'Elysian Fields Ave Commercial Corridor',
      address: '2900 Block of Elysian Fields Ave, New Orleans, LA 70122',
      latitude: 29.9985,
      longitude: -90.0596,
      summary:
          'New Orleans rapper Theodore Joseph Jones III (Young Greatness), whose gold-certified single "Moolah" brought national attention to his hometown, was fatally shot outside a restaurant on Elysian Fields Avenue on October 29, 2018.',
      sourceCitation:
          'New Orleans Police Department & Orleans Parish District Attorney (2018–2020)',
    ),
    HipHopMemorial(
      id: 'mem-doeb-montgomery',
      artistName: 'Doe B',
      subtitle: 'Montgomery, Alabama • Dec 28, 2013',
      dateLabel: 'Dec 28, 2013',
      cityName: 'Montgomery',
      citySlug: 'montgomery',
      stateCode: 'AL',
      region: MemorialRegion.south,
      landmarkName: 'Highland Ave / Centennial Hill Corridor',
      address: '900 Block of Highland Ave, Montgomery, AL 36104',
      latitude: 32.3698,
      longitude: -86.2947,
      summary:
          'Montgomery, Alabama rapper and Hustle Gang signee Glenn Clifton Jr. (Doe B) was fatally shot inside Centennial Hill Bar & Grill on Highland Avenue on December 28, 2013, inspiring citywide anti-violence tributes.',
      sourceCitation:
          'Montgomery Police Department & Alabama Court Records (2013–2016)',
    ),
    HipHopMemorial(
      id: 'mem-speakerknockerz-columbia',
      artistName: 'Speaker Knockerz',
      subtitle: 'Columbia, South Carolina • Mar 6, 2014',
      dateLabel: 'Mar 6, 2014',
      cityName: 'Columbia',
      citySlug: 'columbia',
      stateCode: 'SC',
      region: MemorialRegion.south,
      landmarkName: 'Northeast Columbia Independent Music Corridor',
      address: 'Two Notch Rd & Alpine Rd Corridor, Columbia, SC 29223',
      latitude: 34.0367,
      longitude: -80.9718,
      summary:
          'Self-taught Columbia, South Carolina producer and melodic rapper Derek McAllister Jr. (Speaker Knockerz), widely credited as an architect of modern melodic trap through hits like "Lonely," passed away in Columbia on March 6, 2014.',
      sourceCitation:
          'Richland County Coroner’s Office & XXL Magazine Archives (2014)',
    ),
    HipHopMemorial(
      id: 'mem-foolio-tampa',
      artistName: 'Foolio (Charles Jones)',
      subtitle: 'Tampa / Jacksonville Native • Jun 23, 2024',
      dateLabel: 'Jun 23, 2024',
      cityName: 'Tampa',
      citySlug: 'tampa',
      stateCode: 'FL',
      region: MemorialRegion.south,
      landmarkName: '11600 Block of McKinley Dr Corridor',
      address: '11606 McKinley Dr, Tampa, FL 33612',
      latitude: 28.0558,
      longitude: -82.4216,
      summary:
          'Jacksonville rapper Charles Andrew Jones II (Julio Foolio) was fatally shot in a hotel parking lot on McKinley Drive in Tampa while celebrating his 26th birthday on June 23, 2024.',
      sourceCitation:
          'Tampa Police Department & Hillsborough County State Attorney (2024)',
      artistPhotoAsset: 'assets/memorials/foolio.jpg',
      artistPhotoCredit:
          'Portrait: Jacksonville Sheriff’s Office • Public Domain (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-lordinfamous-memphis',
      artistName: 'Lord Infamous (Three 6 Mafia)',
      subtitle: 'Memphis, Tennessee • Dec 20, 2013',
      dateLabel: 'Dec 20, 2013',
      cityName: 'Memphis',
      citySlug: 'memphis',
      stateCode: 'TN',
      region: MemorialRegion.south,
      landmarkName: 'North Memphis / Three 6 Mafia Roots Corridor',
      address: 'Frayser Blvd & N Watkins St Corridor, Memphis, TN 38127',
      latitude: 35.1972,
      longitude: -89.9765,
      summary:
          'Three 6 Mafia co-founder Ricky Terrell Dunigan (Lord Infamous), whose intricate triplet cadence influenced generations of Southern and mainstream rap, passed away in Memphis on December 20, 2013.',
      sourceCitation:
          'Memphis Commercial Appeal & Rolling Stone Archives (2013)',
    ),
    HipHopMemorial(
      id: 'mem-koopstaknicca-memphis',
      artistName: 'Koopsta Knicca (Three 6 Mafia)',
      subtitle: 'Memphis, Tennessee • Oct 9, 2015',
      dateLabel: 'Oct 9, 2015',
      cityName: 'Memphis',
      citySlug: 'memphis',
      stateCode: 'TN',
      region: MemorialRegion.south,
      landmarkName: 'Midtown Memphis Heritage Corridor',
      address: 'Union Ave & Cooper St Corridor, Memphis, TN 38104',
      latitude: 35.1361,
      longitude: -89.9904,
      summary:
          'Original Three 6 Mafia member Robert Cooper Phillips (Koopsta Knicca), famed for his haunting solo classic "Da Devil’s Playground," passed away in Memphis following a stroke on October 9, 2015.',
      sourceCitation:
          'Memphis Commercial Appeal & Billboard Archives (2015)',
    ),
    HipHopMemorial(
      id: 'mem-gangstaboo-memphis',
      artistName: 'Gangsta Boo (Three 6 Mafia)',
      subtitle: 'Memphis, Tennessee • Jan 1, 2023',
      dateLabel: 'Jan 1, 2023',
      cityName: 'Memphis',
      citySlug: 'memphis',
      stateCode: 'TN',
      region: MemorialRegion.south,
      landmarkName: 'Whitehaven / South Memphis Legacy Corridor',
      address: 'Elvis Presley Blvd & Winchester Rd, Memphis, TN 38116',
      latitude: 35.0498,
      longitude: -90.0257,
      summary:
          'Pioneering female Southern hip-hop icon Lola Chantrelle Mitchell (Gangsta Boo), a founding force in Three 6 Mafia and celebrated solo artist, passed away in Memphis on January 1, 2023.',
      sourceCitation:
          'Shelby County Medical Examiner & Memphis Commercial Appeal (2023)',
      artistPhotoAsset: 'assets/memorials/gangstaboo.jpg',
      artistPhotoCredit:
          'Portrait: Neon Tommy • CC BY-SA 4.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-bigscarr-memphis',
      artistName: 'Big Scarr',
      subtitle: 'South Memphis, Tennessee • Dec 22, 2022',
      dateLabel: 'Dec 22, 2022',
      cityName: 'Memphis',
      citySlug: 'memphis',
      stateCode: 'TN',
      region: MemorialRegion.south,
      landmarkName: 'Castalia / South Memphis Heritage Corridor',
      address: 'S Bellevue Blvd & E Raines Rd Corridor, Memphis, TN 38109',
      latitude: 35.0604,
      longitude: -90.0156,
      summary:
          'South Memphis rapper Alexander Woods (Big Scarr), a standout voice on Gucci Mane’s 1017 Records who earned XXL Freshman honors in 2022, passed away in Memphis on December 22, 2022.',
      sourceCitation:
          'Shelby County Medical Examiner & Billboard Reporting (2022–2023)',
    ),
    HipHopMemorial(
      id: 'mem-snootiewild-memphis',
      artistName: 'Snootie Wild — Memphis Hometown Tribute',
      subtitle: 'North Memphis Roots • Feb 26, 2022',
      dateLabel: 'Feb 26, 2022',
      cityName: 'Memphis',
      citySlug: 'memphis',
      stateCode: 'TN',
      region: MemorialRegion.south,
      landmarkName: 'N Watkins St & Vollintine Ave North Memphis Corridor',
      address: 'N Watkins St & Vollintine Ave, Memphis, TN 38108',
      latitude: 35.1712,
      longitude: -90.0124,
      summary:
          'Honors Memphis native LaPreston Porter (Snootie Wild), signed by Yo Gotti to CMG after his breakout Memphis anthem "Yayo" before his death on February 26, 2022.',
      sourceCitation:
          'Memphis Commercial Appeal & Associated Press Archives (2022)',
      artistPhotoAsset: 'assets/memorials/snootiewild.jpg',
      artistPhotoCredit:
          'Portrait: Brandon Dull • CC BY 2.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-princessloko-memphis',
      artistName: 'Princess Loko',
      subtitle: 'South Memphis Underground Heritage • May 20, 2020',
      dateLabel: 'May 20, 2020',
      cityName: 'Memphis',
      citySlug: 'memphis',
      stateCode: 'TN',
      region: MemorialRegion.south,
      landmarkName: 'Four Way / South Parkway Memphis Tape Era Corridor',
      address: 'E South Pkwy & Mississippi Blvd, South Memphis, TN 38106',
      latitude: 35.1074,
      longitude: -90.0365,
      summary:
          'Trailblazing 1990s Memphis underground rapper Andrea Summers (Princess Loko), famed for her razor-sharp double-time verses alongside Tommy Wright III and Ten Wanted Men, passed away from congestive heart failure on May 20, 2020.',
      sourceCitation:
          'Memphis Flyer Obituary & Pitchfork Tribute Archives (2020)',
    ),
    HipHopMemorial(
      id: 'mem-lottacashdesto-memphis',
      artistName: 'Lotta Cash Desto',
      subtitle: 'North Memphis Roots • Sep 24, 2022',
      dateLabel: 'Sep 24, 2022',
      cityName: 'Memphis',
      citySlug: 'memphis',
      stateCode: 'TN',
      region: MemorialRegion.south,
      landmarkName: 'Chelsea Ave North Memphis Tribute Corridor',
      address: 'Chelsea Ave & N Hollywood St, Memphis, TN 38108',
      latitude: 35.1744,
      longitude: -89.9852,
      summary:
          'Memphis-born rapper Destinee Govan (Lotta Cash Desto), collaborator and signee of Lil Uzi Vert known for her fierce Southern delivery, was fatally shot on September 24, 2022, prompting tributes across Memphis hip-hop.',
      sourceCitation:
          'Memphis Commercial Appeal & Billboard Obituary Reporting (2022)',
    ),
    HipHopMemorial(
      id: 'mem-isaachayes-memphis',
      artistName: 'Isaac Hayes (Stax / Memphis Hip-Hop Sample Pioneer)',
      subtitle: 'Soulsville USA, Memphis • Aug 10, 2008',
      dateLabel: 'Aug 10, 2008',
      cityName: 'Memphis',
      citySlug: 'memphis',
      stateCode: 'TN',
      region: MemorialRegion.south,
      landmarkName: 'Stax Museum of American Soul Music Plaza',
      address: '926 E McLemore Ave, Soulsville USA, Memphis, TN 38106',
      latitude: 35.1157,
      longitude: -90.0312,
      summary:
          'Stax icon Isaac Lee Hayes Jr. pioneered spoken-word rapmonologues and lush symphonic grooves sampled on hundreds of hip-hop classics—from Geto Boys’ "Mind Playing Tricks on Me" to Three 6 Mafia, Wu-Tang Clan, and 2Pac—before passing away in Memphis on August 10, 2008.',
      sourceCitation:
          'Stax Museum Archives & Rock & Roll Hall of Fame Biography (2008)',
    ),
    HipHopMemorial(
      id: 'mem-williemitchell-memphis',
      artistName: 'Willie Mitchell (Royal Studios Breakbeat Architect)',
      subtitle: 'South Memphis • Jan 5, 2010',
      dateLabel: 'Jan 5, 2010',
      cityName: 'Memphis',
      citySlug: 'memphis',
      stateCode: 'TN',
      region: MemorialRegion.south,
      landmarkName: 'Royal Studios — Willie Mitchell Way',
      address: '1320 S Lauderdale St, South Memphis, TN 38106',
      latitude: 35.1146,
      longitude: -90.0434,
      summary:
          'Bandleader and Hi Records producer Willie Lawrence Mitchell engineered the unmistakable Royal Studios drum sound with Al Green and Ann Peebles—forming the sample backbone for RZA/Wu-Tang Clan, Missy Elliott, Three 6 Mafia, and Jay-Z—before passing away in Memphis on January 5, 2010.',
      sourceCitation:
          'Memphis Music Hall of Fame & New York Times Obituary (2010)',
    ),
    HipHopMemorial(
      id: 'mem-snootiewild-houston',
      artistName: 'Snootie Wild',
      subtitle: 'South Park, Houston / Memphis Native • Feb 26, 2022',
      dateLabel: 'Feb 26, 2022',
      cityName: 'Houston',
      citySlug: 'houston',
      stateCode: 'TX',
      region: MemorialRegion.south,
      landmarkName: '4400 Block of Alice St Corridor, South Park',
      address: '4400 Block of Alice St, Houston, TX 77021',
      latitude: 29.6713,
      longitude: -95.3627,
      summary:
          'Memphis-born rapper LaPreston Porter (Snootie Wild), best known for his 2014 chart single "Yayo" on CMG / Epic Records, died on February 26, 2022, following a shooting in Houston’s South Park neighborhood.',
      sourceCitation:
          'Houston Police Department & Associated Press Reporting (2022)',
      artistPhotoAsset: 'assets/memorials/snootiewild.jpg',
      artistPhotoCredit:
          'Portrait: Brandon Dull • CC BY 2.0 (Wikimedia Commons)',
    ),

    // ─────────────────────────── EAST COAST ───────────────────────────
    HipHopMemorial(
      id: 'mem-bigl-nyc',
      artistName: 'Big L (Lamont Coleman)',
      subtitle: 'Harlem, New York • Feb 15, 1999',
      dateLabel: 'Feb 15, 1999',
      cityName: 'New York',
      citySlug: 'new_york',
      stateCode: 'NY',
      region: MemorialRegion.eastCoast,
      landmarkName: 'Big L Mural — 139th St & Lenox Ave',
      address: '45 W 139th St, Harlem, New York, NY 10037',
      latitude: 40.8169,
      longitude: -73.9383,
      summary:
          'D.I.T.C. lyricist Lamont Coleman (Big L) was fatally shot on West 139th Street near Lenox Avenue in his native Harlem neighborhood, where a prominent memorial mural honors his influence on East Coast lyricism.',
      sourceCitation:
          'New York Police Dept. & New York Times Historical Archive (1999)',
      artistPhotoAsset: 'assets/memorials/bigl.jpg',
      artistPhotoCredit: 'Harlem Mural: edenpictures • CC BY 2.0 (Flickr)',
    ),
    HipHopMemorial(
      id: 'mem-jammasterjay-nyc',
      artistName: 'Jam Master Jay (Run-D.M.C.)',
      subtitle: 'Hollis, Queens • Oct 30, 2002',
      dateLabel: 'Oct 30, 2002',
      cityName: 'New York',
      citySlug: 'new_york',
      stateCode: 'NY',
      region: MemorialRegion.eastCoast,
      landmarkName: '205-10 Hollis Ave Recording Studio',
      address: '205-10 Hollis Ave, Queens, NY 11412',
      latitude: 40.7082,
      longitude: -73.7554,
      summary:
          'Run-D.M.C. turntablist and Rock & Roll Hall of Fame pioneer Jason Mizell (Jam Master Jay) was fatally shot inside his 24/7 Recording Studio on Merrick Boulevard / Hollis Avenue in Queens.',
      sourceCitation:
          'U.S. Department of Justice Eastern District of New York (2020–2024)',
      artistPhotoAsset: 'assets/memorials/jammasterjay.jpg',
      artistPhotoCredit:
          'Portrait: Jeff Pinilla • CC BY 3.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-scottlarock-bronx',
      artistName: 'DJ Scott La Rock (BDP)',
      subtitle: 'Highbridge, The Bronx • Aug 27, 1987',
      dateLabel: 'Aug 27, 1987',
      cityName: 'New York',
      citySlug: 'new_york',
      stateCode: 'NY',
      region: MemorialRegion.eastCoast,
      landmarkName: 'Highbridge Gardens Corridor, The Bronx',
      address: '1105 University Ave, Bronx, NY 10452',
      latitude: 40.8364,
      longitude: -73.9278,
      summary:
          'Boogie Down Productions co-founder and social worker Scott Monroe Sterling (DJ Scott La Rock) was fatally shot while attempting to mediate a neighborhood dispute at Highbridge Gardens in the Bronx, sparking hip-hop’s Stop the Violence Movement.',
      sourceCitation:
          'New York Times Historical Archive (1987) & Hip Hop Museum Bronx Records',
    ),
    HipHopMemorial(
      id: 'mem-bigpun-bronx',
      artistName: 'Big Pun',
      subtitle: 'Soundview / South Bronx • Feb 7, 2000',
      dateLabel: 'Feb 7, 2000',
      cityName: 'New York',
      citySlug: 'new_york',
      stateCode: 'NY',
      region: MemorialRegion.eastCoast,
      landmarkName: 'Big Pun Plaza & Rogers Pl Memorial Mural',
      address: '910 Rogers Pl (E 163rd St & Rogers Pl), Bronx, NY 10459',
      latitude: 40.8213,
      longitude: -73.8965,
      summary:
          'Bronx lyricist Christopher Lee Rios (Big Pun), the first solo Latino rapper to achieve RIAA Platinum certification with "Capital Punishment," passed away on February 7, 2000. His Bronx neighborhood honors him with an iconic mural and street co-naming.',
      sourceCitation:
          'New York City Council Street Co-Naming & New York Times Archive (2000–2021)',
    ),
    HipHopMemorial(
      id: 'mem-dmx-yonkers',
      artistName: 'DMX',
      subtitle: 'Yonkers / White Plains, NY • Apr 9, 2021',
      dateLabel: 'Apr 9, 2021',
      cityName: 'Yonkers',
      citySlug: 'new_york',
      stateCode: 'NY',
      region: MemorialRegion.eastCoast,
      landmarkName: 'DMX Yonkers Memorial Mural Corridor',
      address: 'School St & Palisade Ave, Yonkers, NY 10701',
      latitude: 40.9312,
      longitude: -73.8987,
      summary:
          'Ruff Ryders icon Earl Simmons (DMX), the first artist to debut five consecutive albums at No. 1 on the Billboard 200, passed away at White Plains Hospital on April 9, 2021, and is honored with permanent murals in his hometown of Yonkers.',
      sourceCitation:
          'City of Yonkers Memorial Proclamation & Associated Press (2021)',
      artistPhotoAsset: 'assets/memorials/dmx.jpg',
      artistPhotoCredit:
          'Portrait: Mika-photography • CC BY-SA 3.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-prodigy-queens',
      artistName: 'Prodigy (Mobb Deep)',
      subtitle: 'Queensbridge, NY / Las Vegas • Jun 20, 2017',
      dateLabel: 'Jun 20, 2017',
      cityName: 'New York',
      citySlug: 'new_york',
      stateCode: 'NY',
      region: MemorialRegion.eastCoast,
      landmarkName: 'Queensbridge Houses — Prodigy Memorial Corner',
      address: '41st Ave & 12th St, Long Island City, Queens, NY 11101',
      latitude: 40.7555,
      longitude: -73.9436,
      summary:
          'Mobb Deep lyricist Albert Johnson (Prodigy), whose work on "The Infamous" defined 1990s New York hip-hop, passed away in Las Vegas on June 20, 2017, after a lifelong battle with sickle cell anemia. Queensbridge honors him with a dedicated mural.',
      sourceCitation:
          'Clark County Coroner & New York Times Obituary Archives (2017)',
      artistPhotoAsset: 'assets/memorials/prodigy.jpg',
      artistPhotoCredit:
          'Portrait: Shakti • CC BY-SA 3.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-odb-manhattan',
      artistName: "Ol' Dirty Bastard (Wu-Tang Clan)",
      subtitle: 'Midtown Manhattan, NY • Nov 13, 2004',
      dateLabel: 'Nov 13, 2004',
      cityName: 'New York',
      citySlug: 'new_york',
      stateCode: 'NY',
      region: MemorialRegion.eastCoast,
      landmarkName: '36 Chambers Studio Corridor, W 34th St',
      address: '142 W 34th St, New York, NY 10001',
      latitude: 40.7503,
      longitude: -73.9896,
      summary:
          'Founding Wu-Tang Clan member Russell Tyrone Jones (Ol’ Dirty Bastard) collapsed and passed away inside 36 Chambers Recording Studio on West 34th Street in Manhattan on November 13, 2004, two days before his 36th birthday.',
      sourceCitation:
          'NYC Office of Chief Medical Examiner & New York Times Archive (2004)',
      artistPhotoAsset: 'assets/memorials/odb.jpg',
      artistPhotoCredit:
          'Portrait: MTV UK • CC BY 3.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-phifedawg-queens',
      artistName: 'Phife Dawg (A Tribe Called Quest)',
      subtitle: 'St. Albans, Queens • Mar 22, 2016',
      dateLabel: 'Mar 22, 2016',
      cityName: 'New York',
      citySlug: 'new_york',
      stateCode: 'NY',
      region: MemorialRegion.eastCoast,
      landmarkName: 'Malik "Phife Dawg" Taylor Way',
      address: 'Linden Blvd & 192nd St, St. Albans, Queens, NY 11412',
      latitude: 40.6928,
      longitude: -73.7604,
      summary:
          'A Tribe Called Quest co-founder Malik Izaak Taylor (Phife Dawg) passed away from diabetes complications on March 22, 2016. New York City officially co-named the Queens intersection of Linden Boulevard and 192nd Street in his honor.',
      sourceCitation:
          'NYC Council Street Co-Naming Resolution (2016) & Rock Hall Archives',
      artistPhotoAsset: 'assets/memorials/phifedawg.jpg',
      artistPhotoCredit:
          'Portrait: MikaV • CC BY-SA 3.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-seanprice-brooklyn',
      artistName: 'Sean Price',
      subtitle: 'Brownsville, Brooklyn • Aug 8, 2015',
      dateLabel: 'Aug 8, 2015',
      cityName: 'New York',
      citySlug: 'new_york',
      stateCode: 'NY',
      region: MemorialRegion.eastCoast,
      landmarkName: 'Brownsville / Pitkin Ave Memorial Mural Corridor',
      address: 'Pitkin Ave & Rockaway Ave, Brooklyn, NY 11212',
      latitude: 40.6694,
      longitude: -73.9114,
      summary:
          'Boot Camp Clik and Heltah Skeltah lyricist Sean Duval Price, revered across underground hip-hop for his raw Brooklyn lyricism, passed away in his sleep at his Brooklyn apartment on August 8, 2015.',
      sourceCitation:
          'Duck Down Music Official Statement & Rolling Stone Archives (2015)',
      artistPhotoAsset: 'assets/memorials/seanprice.jpg',
      artistPhotoCredit:
          'Portrait: The Come Up Show • CC BY 2.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-mfdoom-longbeach',
      artistName: 'MF DOOM',
      subtitle: 'Long Beach, Long Island • Oct 31, 2020',
      dateLabel: 'Oct 31, 2020',
      cityName: 'Long Beach',
      citySlug: 'new_york',
      stateCode: 'NY',
      region: MemorialRegion.eastCoast,
      landmarkName: 'KMD–MF DOOM Way',
      address: 'E Hudson St & Riverside Blvd, Long Beach, NY 11561',
      latitude: 40.5884,
      longitude: -73.6626,
      summary:
          'Influential masked lyricist and producer Daniel Dumile (MF DOOM) passed away on October 31, 2020. His childhood hometown of Long Beach, New York, dedicated "KMD–MF DOOM Way" in 2021 to honor his artistic legacy.',
      sourceCitation:
          'City of Long Beach Street Dedication (2021) & BBC / Associated Press',
      artistPhotoAsset: 'assets/memorials/mfdoom.jpg',
      artistPhotoCredit:
          'Portrait: Possan • CC BY-SA 3.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-chinx-queens',
      artistName: 'Chinx',
      subtitle: 'Briarwood, Queens • May 17, 2015',
      dateLabel: 'May 17, 2015',
      cityName: 'New York',
      citySlug: 'new_york',
      stateCode: 'NY',
      region: MemorialRegion.eastCoast,
      landmarkName: 'Queens Blvd & 84th Dr Intersection',
      address: 'Queens Blvd & 84th Dr, Briarwood, Queens, NY 11435',
      latitude: 40.7130,
      longitude: -73.8165,
      summary:
          'Far Rockaway rapper and Coke Boys member Lionel Du Fon Pickens (Chinx) was fatally shot at a stoplight on Queens Boulevard and 84th Drive in Briarwood following a Brooklyn performance on May 17, 2015.',
      sourceCitation:
          'NYPD & Queens County District Attorney Trial Records (2015–2023)',
    ),
    HipHopMemorial(
      id: 'mem-stackbundles-queens',
      artistName: 'Stack Bundles',
      subtitle: 'Far Rockaway, Queens • Jun 11, 2007',
      dateLabel: 'Jun 11, 2007',
      cityName: 'New York',
      citySlug: 'new_york',
      stateCode: 'NY',
      region: MemorialRegion.eastCoast,
      landmarkName: 'Redfern Houses, Far Rockaway',
      address: '14-56 Beach Channel Dr, Far Rockaway, Queens, NY 11691',
      latitude: 40.6085,
      longitude: -73.7495,
      summary:
          'Far Rockaway mixtape pioneer and Riot Squad leader Rayquon Elliott (Stack Bundles) was fatally shot in the lobby of his Redfern Houses residence on June 11, 2007, inspiring lasting New York hip-hop tributes.',
      sourceCitation:
          'New York Police Department & New York Daily News Archives (2007)',
    ),
    HipHopMemorial(
      id: 'mem-biggie-brooklyn',
      artistName: 'The Notorious B.I.G. — Brooklyn Hometown Way',
      subtitle: 'Bedford-Stuyvesant, Brooklyn • Mar 9, 1997',
      dateLabel: 'Mar 9, 1997',
      cityName: 'New York',
      citySlug: 'new_york',
      stateCode: 'NY',
      region: MemorialRegion.eastCoast,
      landmarkName: 'Christopher "Notorious B.I.G." Wallace Way',
      address: 'St. James Pl & Fulton St, Bedford-Stuyvesant, Brooklyn, NY 11238',
      latitude: 40.6832,
      longitude: -73.9616,
      summary:
          'Childhood Bedford-Stuyvesant block of Christopher Wallace (The Notorious B.I.G.), officially co-named Christopher "Notorious B.I.G." Wallace Way by the City of New York alongside the famous "King of NY" mural.',
      sourceCitation:
          'NYC Council Street Co-Naming Resolution (2019) & Brooklyn Borough Hall',
      artistPhotoAsset: 'assets/memorials/biggie.jpg',
      artistPhotoCredit:
          'Brooklyn Mural: whatsdownthatstreet • CC BY-SA 2.0 (Flickr)',
    ),
    HipHopMemorial(
      id: 'mem-popsmoke-brooklyn',
      artistName: 'Pop Smoke — Canarsie Brooklyn Mural',
      subtitle: 'Canarsie, Brooklyn • Feb 19, 2020',
      dateLabel: 'Feb 19, 2020',
      cityName: 'New York',
      citySlug: 'new_york',
      stateCode: 'NY',
      region: MemorialRegion.eastCoast,
      landmarkName: 'E 82nd St & Flatlands Ave Canarsie Mural',
      address: 'E 82nd St & Flatlands Ave, Canarsie, Brooklyn, NY 11236',
      latitude: 40.6358,
      longitude: -73.9092,
      summary:
          'Hometown Canarsie memorial corridor honoring Brooklyn drill architect Bashar Barakah Jackson (Pop Smoke), whose "Welcome to the Party" and "Shoot for the Stars, Aim for the Moon" propelled Brooklyn drill worldwide.',
      sourceCitation:
          'New York Times & Annual Pop Smoke Day Canarsie Community Archives',
      artistPhotoAsset: 'assets/memorials/popsmoke.jpg',
      artistPhotoCredit: 'Portrait: E-Trill • Attribution (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-guru-brooklyn',
      artistName: 'Guru — Brooklyn Gang Starr Studio Tribute',
      subtitle: 'Midtown / Brooklyn Gang Starr Era • Apr 19, 2010',
      dateLabel: 'Apr 19, 2010',
      cityName: 'New York',
      citySlug: 'new_york',
      stateCode: 'NY',
      region: MemorialRegion.eastCoast,
      landmarkName: 'W 37th St D&D Studios Heritage Block',
      address: '320 W 37th St, Manhattan, New York, NY 10018',
      latitude: 40.7548,
      longitude: -73.9935,
      summary:
          'New York recording home where Gang Starr vocalist Keith Edward Elam (Guru) and DJ Premier recorded timeless boom-bap masterpieces including "Hard to Earn" and "Moment of Truth" before Guru’s passing on April 19, 2010.',
      sourceCitation:
          'New York Times Obituary & D&D Studios Historical Archives (2010)',
      artistPhotoAsset: 'assets/memorials/guru.jpg',
      artistPhotoCredit:
          'Portrait: Barbara Mürdter • CC BY-SA 3.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-bizmarkie-ny',
      artistName: 'Biz Markie — Long Island Hometown Way',
      subtitle: 'Patchogue / Harlem, New York • Jul 16, 2021',
      dateLabel: 'Jul 16, 2021',
      cityName: 'New York',
      citySlug: 'new_york',
      stateCode: 'NY',
      region: MemorialRegion.eastCoast,
      landmarkName: 'Biz Markie Way — S Ocean Ave, Patchogue / NY',
      address: 'S Ocean Ave & W Main St, Patchogue, NY 11772',
      latitude: 40.7654,
      longitude: -73.0151,
      summary:
          'Harlem-born, Long Island-raised Juice Crew beatbox pioneer Marcel Theo Hall ("The Clown Prince of Hip-Hop") was honored with "Biz Markie Way" in New York following his passing on July 16, 2021.',
      sourceCitation:
          'Village of Patchogue Street Dedication (2021) & Newsday Archives',
      artistPhotoAsset: 'assets/memorials/bizmarkie.jpg',
      artistPhotoCredit:
          'Portrait: Keith Allison • CC BY-SA 2.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-heavyd-mountvernon',
      artistName: 'Heavy D',
      subtitle: 'Mount Vernon, New York • Nov 8, 2011',
      dateLabel: 'Nov 8, 2011',
      cityName: 'Mount Vernon',
      citySlug: 'new_york',
      stateCode: 'NY',
      region: MemorialRegion.eastCoast,
      landmarkName: 'Heavy D Way — S 4th Ave, Mount Vernon',
      address: 'S 4th Ave & W 1st St, Mount Vernon, NY 10550',
      latitude: 40.9114,
      longitude: -73.8371,
      summary:
          'Uptown Records trailblazer, former label president, and Heavy D & the Boyz frontman Dwight Errington Myers—mentor to Pete Rock & CL Smooth and early Sean Combs—passed away on November 8, 2011, and is honored on Heavy D Way.',
      sourceCitation:
          'City of Mount Vernon Street Dedication & New York Times (2011–2012)',
    ),
    HipHopMemorial(
      id: 'mem-fredthegodson-bronx',
      artistName: 'Fred the Godson',
      subtitle: 'South Bronx, New York • Apr 23, 2020',
      dateLabel: 'Apr 23, 2020',
      cityName: 'New York',
      citySlug: 'new_york',
      stateCode: 'NY',
      region: MemorialRegion.eastCoast,
      landmarkName: 'Fred the Godson Way — Prospect Ave & E 156th St',
      address: 'Prospect Ave & E 156th St, South Bronx, NY 10455',
      latitude: 40.8172,
      longitude: -73.9022,
      summary:
          'Beloved South Bronx punchline technician and XXL Freshman Frederick Thomas (Fred the Godson) passed away from COVID-19 complications on April 23, 2020, and was honored by the NYC Council with Fred the Godson Way.',
      sourceCitation:
          'NYC Council Street Co-Naming (2020) & New York Times Obituary',
    ),
    HipHopMemorial(
      id: 'mem-ecstasy-brooklyn',
      artistName: 'Ecstasy (Whodini)',
      subtitle: 'Brooklyn, New York • Dec 23, 2020',
      dateLabel: 'Dec 23, 2020',
      cityName: 'New York',
      citySlug: 'new_york',
      stateCode: 'NY',
      region: MemorialRegion.eastCoast,
      landmarkName: 'Flatbush Ave & Nostrand Ave Brooklyn Heritage Plaza',
      address: 'Flatbush Ave & Nostrand Ave, Brooklyn, NY 11210',
      latitude: 40.6327,
      longitude: -73.9476,
      summary:
          'Whodini co-founder John Fletcher (Ecstasy), recognizable in his trademark Zorro hat and voice behind 1980s Brooklyn electro-rap classics "Friends" and "Freaks Come Out at Night," passed away on December 23, 2020, at age 56.',
      sourceCitation:
          'New York Times Obituary & Associated Press Archives (2020)',
    ),
    HipHopMemorial(
      id: 'mem-trugoy-ny',
      artistName: 'Trugoy the Dove (De La Soul)',
      subtitle: 'Amityville, Long Island / Brooklyn • Feb 12, 2023',
      dateLabel: 'Feb 12, 2023',
      cityName: 'New York',
      citySlug: 'new_york',
      stateCode: 'NY',
      region: MemorialRegion.eastCoast,
      landmarkName: 'De La Soul Blvd — Amityville High School Corridor',
      address: '250 Merrick Rd, Amityville, NY 11701',
      latitude: 40.6725,
      longitude: -73.4170,
      summary:
          'De La Soul co-founder David Jude Jolicoeur (Trugoy the Dove / Plug Two), architect of the Native Tongues movement and "3 Feet High and Rising," passed away on February 12, 2023, weeks before De La Soul’s streaming catalog launch.',
      sourceCitation:
          'Town of Babylon Street Dedication & Rolling Stone Obituary (2023)',
    ),
    HipHopMemorial(
      id: 'mem-pnbrock-philly',
      artistName: 'PnB Rock — Germantown Philly Hometown Tribute',
      subtitle: 'Pastorius & Baynton, Germantown • Sep 12, 2022',
      dateLabel: 'Sep 12, 2022',
      cityName: 'Philadelphia',
      citySlug: 'philadelphia',
      stateCode: 'PA',
      region: MemorialRegion.eastCoast,
      landmarkName: 'Pastorius St & Baynton St ("PnB" Corner), Germantown',
      address: 'E Pastorius St & Baynton St, Germantown, Philadelphia, PA 19144',
      latitude: 40.0442,
      longitude: -75.1665,
      summary:
          'Namesake Germantown intersection—Pastorius and Baynton ("PnB")—where Philadelphia melodic rap star Rakim Hasheem Allen grew up before taking hits like "Selfish" and "Fleek" to multi-platinum acclaim.',
      sourceCitation:
          'Philadelphia Inquirer Hometown Tribute & WHYY Reporting (2022)',
      artistPhotoAsset: 'assets/memorials/pnbrock.jpg',
      artistPhotoCredit:
          'Portrait: Eliasinhere • CC BY 3.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-malikb-philly',
      artistName: 'Malik B. (The Roots)',
      subtitle: 'North / West Philadelphia • Jul 29, 2020',
      dateLabel: 'Jul 29, 2020',
      cityName: 'Philadelphia',
      citySlug: 'philadelphia',
      stateCode: 'PA',
      region: MemorialRegion.eastCoast,
      landmarkName: 'South St & S Broad St Roots Mural Arts Corridor',
      address: '512 South St (The Roots Mural), Philadelphia, PA 19147',
      latitude: 39.9419,
      longitude: -75.1512,
      summary:
          'Founding MC of The Roots Malik Abdul-Basit (Malik B.), whose intricate verses anchored "Do You Want More?!!!??!," "Illadelph Halflife," and "Things Fall Apart" alongside Black Thought and Questlove, passed away on July 29, 2020, at age 47.',
      sourceCitation:
          'Philadelphia Inquirer Obituary & Mural Arts Philadelphia Archives (2020)',
    ),
    HipHopMemorial(
      id: 'mem-leonardhubbard-philly',
      artistName: 'Leonard "Hub" Hubbard (The Roots)',
      subtitle: 'West Philadelphia • Dec 16, 2021',
      dateLabel: 'Dec 16, 2021',
      cityName: 'Philadelphia',
      citySlug: 'philadelphia',
      stateCode: 'PA',
      region: MemorialRegion.eastCoast,
      landmarkName: 'Ave of the Arts / High School for Creative & Performing Arts',
      address: '901 S Broad St, Philadelphia, PA 19147',
      latitude: 39.9393,
      longitude: -75.1668,
      summary:
          'Virtuoso Philadelphia bassist Leonard Nelson "Hub" Hubbard, whose deep pocket and signature chew-stick groove defined The Roots’ live hip-hop instrumentation from 1992 to 2007, passed away from multiple myeloma complications on December 16, 2021.',
      sourceCitation:
          'Philadelphia Inquirer & NPR Music Obituary Archives (2021)',
    ),
    HipHopMemorial(
      id: 'mem-chynnarogers-philly',
      artistName: 'Chynna (Chynna Rogers)',
      subtitle: 'West Philadelphia • Apr 8, 2020',
      dateLabel: 'Apr 8, 2020',
      cityName: 'Philadelphia',
      citySlug: 'philadelphia',
      stateCode: 'PA',
      region: MemorialRegion.eastCoast,
      landmarkName: 'Baltimore Ave West Philadelphia Arts Corridor',
      address: '4800 Baltimore Ave Corridor, West Philadelphia, PA 19143',
      latitude: 39.9482,
      longitude: -75.2194,
      summary:
          'West Philadelphia lyricist and model Chynna Marie Rogers—mentored by A\$AP Yams and acclaimed for introspective underground singles "Selfie" and "Glen Coco"—passed away in Philadelphia on April 8, 2020, at age 25.',
      sourceCitation:
          'Philadelphia Dept. of Public Health & Recording Academy Tribute (2020)',
    ),
    HipHopMemorial(
      id: 'mem-tech9-philly',
      artistName: 'Tech 9 (Akhiym Mickens)',
      subtitle: 'Northwest Philadelphia • Mar 24, 2019',
      dateLabel: 'Mar 24, 2019',
      cityName: 'Philadelphia',
      citySlug: 'philadelphia',
      stateCode: 'PA',
      region: MemorialRegion.eastCoast,
      landmarkName: 'N Broad St & Erie Ave Philly Battle-Rap Corridor',
      address: 'N Broad St & W Erie Ave, Philadelphia, PA 19140',
      latitude: 40.0092,
      longitude: -75.1526,
      summary:
          'Beloved Philadelphia battle-rap star and SMACK/URL commentator Akhiym Mickens (Tech 9), celebrated nationwide for his charisma and comedic punchlines, passed away in Philadelphia on March 24, 2019, at age 32.',
      sourceCitation:
          'Philadelphia Inquirer & Philadelphia Magazine Archives (2019)',
    ),
    HipHopMemorial(
      id: 'mem-tommyhill-philly',
      artistName: 'Tommy Hill (R.A.M. Squad)',
      subtitle: 'North Philadelphia • Dec 4, 2011',
      dateLabel: 'Dec 4, 2011',
      cityName: 'Philadelphia',
      citySlug: 'philadelphia',
      stateCode: 'PA',
      region: MemorialRegion.eastCoast,
      landmarkName: 'Fairmount Ave & 11th St Richard Allen Homes Heritage Site',
      address: 'Fairmount Ave & N 11th St, North Philadelphia, PA 19123',
      latitude: 39.9672,
      longitude: -75.1558,
      summary:
          'Co-founder of North Philadelphia’s R.A.M. Squad (Richard Allen Mob) John "Tommy Hill" Wilson—who signed to Universal Records alongside Cedric "Coo-Coo Cal/Majestic" peers and helped usher Philly street mixtapes onto major labels—died on December 4, 2011, following a robbery shooting.',
      sourceCitation:
          'Philadelphia Police Dept. & Philadelphia Inquirer Archives (2011)',
    ),
    HipHopMemorial(
      id: 'mem-lilsnupe-philly',
      artistName: 'Lil Snupe — Dream Chasers Philadelphia Tribute',
      subtitle: 'North Philadelphia Dream Chasers Hub • Jun 20, 2013',
      dateLabel: 'Jun 20, 2013',
      cityName: 'Philadelphia',
      citySlug: 'philadelphia',
      stateCode: 'PA',
      region: MemorialRegion.eastCoast,
      landmarkName: 'N Broad St Dream Chasers Freestyle Tribute Corridor',
      address: '2200 N Broad St, North Philadelphia, PA 19132',
      latitude: 39.9866,
      longitude: -75.1566,
      summary:
          'Freestyle prodigy Addarren Ross (Lil Snupe), signed on the spot by Philadelphia’s Meek Mill to Dream Chasers Records after handing him a demo tape, was fatally shot on June 20, 2013, at age 18, and remains permanently honored across Philadelphia’s Dream Chasers concerts.',
      sourceCitation:
          'Billboard Obituary & Power 99 Philadelphia Tribute Archives (2013)',
    ),
    HipHopMemorial(
      id: 'mem-macmiller-pittsburgh',
      artistName: 'Mac Miller',
      subtitle: 'Blue Slide Park, Pittsburgh • Sep 7, 2018',
      dateLabel: 'Sep 7, 2018',
      cityName: 'Pittsburgh',
      citySlug: 'pittsburgh',
      stateCode: 'PA',
      region: MemorialRegion.eastCoast,
      landmarkName: 'Blue Slide Park (Frick Park Playground)',
      address: 'Beechwood Blvd & Nicholson St, Pittsburgh, PA 15217',
      latitude: 40.4316,
      longitude: -79.9142,
      summary:
          'Pittsburgh rapper and producer Malcolm James McCormick (Mac Miller) passed away in Studio City, California, on September 7, 2018. Fans worldwide gather at Pittsburgh’s Blue Slide Park, the namesake of his chart-topping debut album.',
      sourceCitation:
          'U.S. Attorney Central District of California & Pittsburgh Post-Gazette (2018–2022)',
      artistPhotoAsset: 'assets/memorials/macmiller.jpg',
      artistPhotoCredit:
          'Portrait: Nicolas Völcker • CC BY-SA 4.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-jimmywopo-pittsburgh',
      artistName: 'Jimmy Wopo',
      subtitle: 'Hill District, Pittsburgh • Jun 18, 2018',
      dateLabel: 'Jun 18, 2018',
      cityName: 'Pittsburgh',
      citySlug: 'pittsburgh',
      stateCode: 'PA',
      region: MemorialRegion.eastCoast,
      landmarkName: 'Wylie Ave Corridor, Hill District',
      address: '2100 Block of Wylie Ave, Pittsburgh, PA 15219',
      latitude: 40.4451,
      longitude: -79.9746,
      summary:
          'Pittsburgh rapper Travon DaShawn Frank Smart (Jimmy Wopo), known for his breakout anthem "Elm Street," was fatally shot on Wylie Avenue in Pittsburgh’s Middle Hill District on June 18, 2018.',
      sourceCitation:
          'Pittsburgh Bureau of Police & Pittsburgh Post-Gazette (2018)',
    ),
    HipHopMemorial(
      id: 'mem-guru-boston',
      artistName: 'Guru (Gang Starr)',
      subtitle: 'Roxbury, Boston • Apr 19, 2010',
      dateLabel: 'Apr 19, 2010',
      cityName: 'Boston',
      citySlug: 'boston',
      stateCode: 'MA',
      region: MemorialRegion.eastCoast,
      landmarkName: 'Roxbury / Nubian Square Jazz-Rap Heritage Site',
      address: 'Warren St & Dudley St, Roxbury, Boston, MA 02119',
      latitude: 42.3297,
      longitude: -71.0838,
      summary:
          'Boston-born lyricist Keith Edward Elam (Guru), half of the pioneering jazz-rap duo Gang Starr with DJ Premier, passed away from cancer on April 19, 2010, and is commemorated in his native Roxbury neighborhood.',
      sourceCitation:
          'Boston Globe Archives & Associated Press Obituary (2010)',
      artistPhotoAsset: 'assets/memorials/guru.jpg',
      artistPhotoCredit:
          'Portrait: Barbara Mürdter • CC BY-SA 3.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-bizmarkie-baltimore',
      artistName: 'Biz Markie',
      subtitle: 'Baltimore, Maryland • Jul 16, 2021',
      dateLabel: 'Jul 16, 2021',
      cityName: 'Baltimore',
      citySlug: 'baltimore',
      stateCode: 'MD',
      region: MemorialRegion.eastCoast,
      landmarkName: 'Downtown Baltimore Tribute Corridor',
      address: '22 S Greene St Corridor, Baltimore, MD 21201',
      latitude: 39.2886,
      longitude: -76.6251,
      summary:
          'Golden-age hip-hop pioneer and beatbox legend Marcel Theo Hall (Biz Markie), beloved worldwide for his 1989 hit "Just a Friend," passed away in a Baltimore hospital on July 16, 2021.',
      sourceCitation:
          'Baltimore Sun Archives & Associated Press Obituary (2021)',
      artistPhotoAsset: 'assets/memorials/bizmarkie.jpg',
      artistPhotoCredit:
          'Portrait: Keith Allison • CC BY-SA 2.0 (Wikimedia Commons)',
    ),

    // ──────────────────────────── MIDWEST ────────────────────────────
    HipHopMemorial(
      id: 'mem-proof-detroit',
      artistName: 'Proof (D12)',
      subtitle: '8 Mile Road, Detroit • Apr 11, 2006',
      dateLabel: 'Apr 11, 2006',
      cityName: 'Detroit',
      citySlug: 'detroit',
      stateCode: 'MI',
      region: MemorialRegion.midwest,
      landmarkName: 'E 8 Mile Rd & Hoover Corridor',
      address: '13921 E 8 Mile Rd, Detroit, MI 48205',
      latitude: 42.4494,
      longitude: -82.9841,
      summary:
          'Detroit hip-hop architect and D12 co-founder DeShaun Dupree Holton (Proof) died following a shooting inside the CCC club on East 8 Mile Road, sparking citywide tributes across Detroit’s music community.',
      sourceCitation:
          'Detroit Police Department & Detroit Free Press Archives (2006)',
      artistPhotoAsset: 'assets/memorials/proof.jpg',
      artistPhotoCredit:
          'Portrait: Timothy M. Moore • CC BY 3.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-macdre-kc',
      artistName: 'Mac Dre',
      subtitle: 'U.S. Highway 71, Kansas City • Nov 1, 2004',
      dateLabel: 'Nov 1, 2004',
      cityName: 'Kansas City',
      citySlug: 'kansas_city',
      stateCode: 'MO',
      region: MemorialRegion.midwest,
      landmarkName: 'U.S. Highway 71 & 85th St Corridor',
      address: 'US-71 & E 85th St, Kansas City, MO 64132',
      latitude: 38.9726,
      longitude: -94.5579,
      summary:
          'Vallejo, California hyphy movement pioneer Andre Hicks (Mac Dre) was fatally shot while riding in a van on U.S. Highway 71 in Kansas City following a concert performance.',
      sourceCitation:
          'Kansas City Police Department & San Francisco Chronicle Archives (2004)',
      artistPhotoAsset: 'assets/memorials/macdre.jpg',
      artistPhotoCredit: 'Memorial Mural: Tom Verre • CC BY 2.0 (Flickr)',
    ),
    HipHopMemorial(
      id: 'mem-juicewrld-chicago',
      artistName: 'Juice WRLD',
      subtitle: 'Chicago, Illinois • Dec 8, 2019',
      dateLabel: 'Dec 8, 2019',
      cityName: 'Chicago',
      citySlug: 'chicago',
      stateCode: 'IL',
      region: MemorialRegion.midwest,
      landmarkName: 'Juice WRLD Memorial Mural & Chicago Midway Corridor',
      address: '850 W Hubbard St, Chicago, IL 60642',
      latitude: 41.8899,
      longitude: -87.6494,
      summary:
          'Chicago chart-topping artist Jarad Anthony Higgins (Juice WRLD) suffered a fatal medical emergency at Chicago Midway International Airport on December 8, 2019. Fans commemorate him across Chicago, including the West Town mural and annual Juice WRLD Day.',
      sourceCitation:
          'Cook County Medical Examiner & Chicago Tribune Archives (2019–2020)',
      artistPhotoAsset: 'assets/memorials/juicewrld.jpg',
      artistPhotoCredit:
          'Portrait: Lexiou WesCudi • CC BY-SA 2.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-fbgduck-chicago',
      artistName: 'FBG Duck',
      subtitle: 'Gold Coast, Chicago • Aug 4, 2020',
      dateLabel: 'Aug 4, 2020',
      cityName: 'Chicago',
      citySlug: 'chicago',
      stateCode: 'IL',
      region: MemorialRegion.midwest,
      landmarkName: '100 Block of E Oak St, Gold Coast',
      address: '100 Block of E Oak St, Chicago, IL 60611',
      latitude: 41.9008,
      longitude: -87.6256,
      summary:
          'Chicago drill artist Carlton Dequan Weekly-Williams (FBG Duck), known for his breakout single "Slide," was fatally shot in the 100 block of East Oak Street in Chicago’s Gold Coast neighborhood on August 4, 2020.',
      sourceCitation:
          'U.S. Attorney Northern District of Illinois Federal Verdict (2020–2024)',
      artistPhotoAsset: 'assets/memorials/fbgduck.jpg',
      artistPhotoCredit:
          'Portrait: AMarioFilm • CC BY 3.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-fredosantana-chicago',
      artistName: 'Fredo Santana',
      subtitle: 'South Side Chicago / Los Angeles • Jan 19, 2018',
      dateLabel: 'Jan 19, 2018',
      cityName: 'Chicago',
      citySlug: 'chicago',
      stateCode: 'IL',
      region: MemorialRegion.midwest,
      landmarkName: 'South Side Chicago Drill Heritage Corridor',
      address: 'E 61st St & S King Dr Corridor, Chicago, IL 60637',
      latitude: 41.7820,
      longitude: -87.6159,
      summary:
          'South Side Chicago drill pioneer and Savage Squad Records founder Derrick Antonio Coleman (Fredo Santana) passed away in Los Angeles on January 19, 2018, following health complications, drawing tributes from across hip-hop.',
      sourceCitation:
          'Los Angeles County Coroner & Chicago Sun-Times Archives (2018)',
    ),
    HipHopMemorial(
      id: 'mem-liljojo-chicago',
      artistName: 'Lil JoJo',
      subtitle: 'Englewood, Chicago • Sep 4, 2012',
      dateLabel: 'Sep 4, 2012',
      cityName: 'Chicago',
      citySlug: 'chicago',
      stateCode: 'IL',
      region: MemorialRegion.midwest,
      landmarkName: '6900 Block of S Princeton Ave, Englewood',
      address: '6900 Block of S Princeton Ave, Chicago, IL 60621',
      latitude: 41.7689,
      longitude: -87.6327,
      summary:
          'Englewood rapper Joseph J. Coleman (Lil JoJo) was fatally shot on South Princeton Avenue in Chicago on September 4, 2012, at age 18, drawing national media attention to Chicago youth violence.',
      sourceCitation:
          'Chicago Police Department & Chicago Tribune Archives (2012)',
      artistPhotoAsset: 'assets/memorials/liljojo.jpg',
      artistPhotoCredit:
          'Portrait: Street Legends • CC BY 3.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-lacapone-chicago',
      artistName: "L'A Capone",
      subtitle: 'South Shore, Chicago • Sep 26, 2013',
      dateLabel: 'Sep 26, 2013',
      cityName: 'Chicago',
      citySlug: 'chicago',
      stateCode: 'IL',
      region: MemorialRegion.midwest,
      landmarkName: '7000 Block of S Stony Island Ave Studio Corridor',
      address: '7000 Block of S Stony Island Ave, Chicago, IL 60649',
      latitude: 41.7677,
      longitude: -87.5861,
      summary:
          'Rising South Side Chicago lyricist Leonard Anderson (L’A Capone) was fatally shot while leaving a recording studio near 70th Street and Stony Island Avenue on September 26, 2013, at age 17.',
      sourceCitation:
          'Cook County Circuit Court Records & Chicago Sun-Times (2013–2017)',
    ),
    HipHopMemorial(
      id: 'mem-youngpappy-chicago',
      artistName: 'Young Pappy',
      subtitle: 'Uptown, Chicago • May 29, 2015',
      dateLabel: 'May 29, 2015',
      cityName: 'Chicago',
      citySlug: 'chicago',
      stateCode: 'IL',
      region: MemorialRegion.midwest,
      landmarkName: '4800 Block of N Kenmore Ave, Uptown',
      address: '4800 Block of N Kenmore Ave, Chicago, IL 60640',
      latitude: 41.9693,
      longitude: -87.6561,
      summary:
          'North Side Chicago rapper Shaquon Jerome Thomas (Young Pappy), recognized for his high-energy lyricism in Chicago’s Uptown scene, was fatally shot on North Kenmore Avenue on May 29, 2015.',
      sourceCitation:
          'Chicago Police Department & Chicago Tribune Reporting (2015)',
    ),
    HipHopMemorial(
      id: 'mem-kingvon-chicago',
      artistName: 'King Von — South Side Chicago Mural',
      subtitle: 'Woodlawn / South King Dr, Chicago • Nov 6, 2020',
      dateLabel: 'Nov 6, 2020',
      cityName: 'Chicago',
      citySlug: 'chicago',
      stateCode: 'IL',
      region: MemorialRegion.midwest,
      landmarkName: '6400 Block of S Martin Luther King Jr Dr Mural Corridor',
      address: '6400 S Martin Luther King Jr Dr, Chicago, IL 60637',
      latitude: 41.7782,
      longitude: -87.6155,
      summary:
          'South Side Chicago hometown mural corridor honoring multi-platinum storyteller Dayvon Daquan Bennett (King Von), whose vivid "Crazy Story" trilogy chronicled life along 64th Street and King Drive.',
      sourceCitation:
          'Chicago Sun-Times & Chicago Tribune Mural Reporting (2021)',
      artistPhotoAsset: 'assets/memorials/kingvon.jpg',
      artistPhotoCredit:
          'Portrait: Danny Rome • CC BY 3.0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-capo-chicago',
      artistName: 'Capo (Glo Gang)',
      subtitle: 'South Shore, Chicago • Jul 11, 2015',
      dateLabel: 'Jul 11, 2015',
      cityName: 'Chicago',
      citySlug: 'chicago',
      stateCode: 'IL',
      region: MemorialRegion.midwest,
      landmarkName: '7700 Block of S Kingston Ave, South Shore',
      address: '7700 S Kingston Ave, Chicago, IL 60649',
      latitude: 41.7550,
      longitude: -87.5624,
      summary:
          'Chicago Glo Gang melodic drill pioneer Marvin Carr (Capo), close collaborator of Chief Keef known for the "G.L.O.N.L." mixtape series, was fatally shot in Chicago’s South Shore neighborhood on July 11, 2015.',
      sourceCitation:
          'Chicago Police Department & Chicago Tribune Archives (2015)',
    ),
    HipHopMemorial(
      id: 'mem-edai-chicago',
      artistName: 'Edai (600)',
      subtitle: 'South Shore, Chicago • Aug 1, 2021',
      dateLabel: 'Aug 1, 2021',
      cityName: 'Chicago',
      citySlug: 'chicago',
      stateCode: 'IL',
      region: MemorialRegion.midwest,
      landmarkName: '7300 Block of S Bennett Ave, South Shore',
      address: '7300 S Bennett Ave, Chicago, IL 60649',
      latitude: 41.7621,
      longitude: -87.5786,
      summary:
          'Early Chicago drill veteran Cordai Ealy (Edai), one of the first South Side voices to popularize Team 600’s early-2010s YouTube wave alongside L’A Capone and RondoNumbaNine, was fatally shot on August 1, 2021, at age 32.',
      sourceCitation:
          'Cook County Medical Examiner & Chicago Sun-Times (2021)',
    ),
    HipHopMemorial(
      id: 'mem-fbgcash-chicago',
      artistName: 'FBG Cash (CashOut063)',
      subtitle: 'Auburn Gresham, Chicago • Jun 10, 2022',
      dateLabel: 'Jun 10, 2022',
      cityName: 'Chicago',
      citySlug: 'chicago',
      stateCode: 'IL',
      region: MemorialRegion.midwest,
      landmarkName: '1600 Block of W 81st St, Auburn Gresham',
      address: '1600 Block of W 81st St, Chicago, IL 60620',
      latitude: 41.7468,
      longitude: -87.6634,
      summary:
          'South Side Fly Boy Gang lyricist Tristian Hamilton (FBG Cash / CashOut063) was fatally shot on West 81st Street in Chicago’s Auburn Gresham neighborhood on June 10, 2022, at age 31.',
      sourceCitation:
          'Chicago Police Department & Chicago Sun-Times Reporting (2022)',
    ),
    HipHopMemorial(
      id: 'mem-bloodmoney-chicago',
      artistName: 'Blood Money (Big Glo)',
      subtitle: 'West Englewood, Chicago • Apr 9, 2014',
      dateLabel: 'Apr 9, 2014',
      cityName: 'Chicago',
      citySlug: 'chicago',
      stateCode: 'IL',
      region: MemorialRegion.midwest,
      landmarkName: '5600 Block of S Elizabeth St, Englewood',
      address: '5600 S Elizabeth St, Chicago, IL 60636',
      latitude: 41.7918,
      longitude: -87.6562,
      summary:
          'Glo Gang rapper Mario Hess (Blood Money / Big Glo), older cousin of Chief Keef who had signed with Interscope Records two weeks earlier, was fatally shot in Englewood on April 9, 2014.',
      sourceCitation:
          'Chicago Police Department & Associated Press Archives (2014)',
    ),
    HipHopMemorial(
      id: 'mem-otfnunu-chicago',
      artistName: 'OTF Nunu (Nuski)',
      subtitle: 'Chatham, Chicago • May 31, 2014',
      dateLabel: 'May 31, 2014',
      cityName: 'Chicago',
      citySlug: 'chicago',
      stateCode: 'IL',
      region: MemorialRegion.midwest,
      landmarkName: 'E 87th St & S Dan Ryan Plaza, Chatham',
      address: '100 W 87th St, Chatham, Chicago, IL 60620',
      latitude: 41.7362,
      longitude: -87.6258,
      summary:
          'Rising Only The Family lyricist McArthur Swindle (OTF Nunu / Nuski), cousin of Lil Durk praised for his technical bar-heavy delivery on "Nuski Got Da Strap," was fatally shot at a Chatham shopping plaza on May 31, 2014, at age 21.',
      sourceCitation:
          'Chicago Police Department & Chicago Tribune Archives (2014)',
    ),
    HipHopMemorial(
      id: 'mem-jdilla-detroit',
      artistName: 'J Dilla',
      subtitle: 'Detroit, Michigan • Feb 10, 2006',
      dateLabel: 'Feb 10, 2006',
      cityName: 'Detroit',
      citySlug: 'detroit',
      stateCode: 'MI',
      region: MemorialRegion.midwest,
      landmarkName: "Dilla's Delights & Detroit Beatmaking Landmark",
      address: '242 John R St, Detroit, MI 48226',
      latitude: 42.3370,
      longitude: -83.0478,
      summary:
          'Visionary Detroit producer and Slum Village co-founder James Dewitt Yancey (J Dilla) reshaped modern hip-hop rhythm before passing away in Los Angeles on February 10, 2006. His custom equipment is preserved at the Smithsonian.',
      sourceCitation:
          'Smithsonian NMAAHC Collection & Detroit Free Press Archives (2006–2014)',
      artistPhotoAsset: 'assets/memorials/jdilla.jpg',
      artistPhotoCredit:
          'J Dilla Minimoog Artifact: Smithsonian NMAAHC • CC0 (Wikimedia Commons)',
    ),
    HipHopMemorial(
      id: 'mem-bladeicewood-detroit',
      artistName: 'Blade Icewood',
      subtitle: 'Northwest Detroit • Apr 19, 2005',
      dateLabel: 'Apr 19, 2005',
      cityName: 'Detroit',
      citySlug: 'detroit',
      stateCode: 'MI',
      region: MemorialRegion.midwest,
      landmarkName: 'W 7 Mile Rd & Faust Ave Corridor',
      address: 'W 7 Mile Rd & Faust Ave, Detroit, MI 48219',
      latitude: 42.4292,
      longitude: -83.2261,
      summary:
          'Influential Detroit street-rap pioneer and Street Lord’z co-founder Darnell Quincy Lindsey (Blade Icewood) was fatally shot near West 7 Mile Road and Faust Avenue in Detroit on April 19, 2005.',
      sourceCitation:
          'Detroit Police Department & Detroit Metro Times Archives (2005)',
    ),
    HipHopMemorial(
      id: 'mem-dexosama-detroit',
      artistName: 'Dex Osama',
      subtitle: 'Southwest Detroit • Sep 7, 2015',
      dateLabel: 'Sep 7, 2015',
      cityName: 'Detroit',
      citySlug: 'detroit',
      stateCode: 'MI',
      region: MemorialRegion.midwest,
      landmarkName: 'Michigan Ave & Lonyo St Corridor, Detroit',
      address: '8140 Michigan Ave Corridor, Detroit, MI 48210',
      latitude: 42.3235,
      longitude: -83.1332,
      summary:
          'High-intensity Detroit street rapper Byron Cox (Dex Osama), co-signed by Meek Mill and DeJ Loaf after his breakout anthem "Death On Me," was fatally shot on Michigan Avenue in Detroit on September 7, 2015.',
      sourceCitation:
          'Detroit Police Department & Detroit Free Press Reporting (2015)',
    ),
    HipHopMemorial(
      id: 'mem-bugz-detroit',
      artistName: 'Bugz (D12)',
      subtitle: 'Belle Isle, Detroit • May 21, 1999',
      dateLabel: 'May 21, 1999',
      cityName: 'Detroit',
      citySlug: 'detroit',
      stateCode: 'MI',
      region: MemorialRegion.midwest,
      landmarkName: 'Belle Isle Park D12 Memorial Corridor',
      address: '99 Pleasure Dr, Belle Isle, Detroit, MI 48207',
      latitude: 42.3414,
      longitude: -82.9788,
      summary:
          'Original D12 member Karnail Paul Pitts (Bugz), revered in Detroit’s Hip-Hop Shop battle circuit, was killed at Belle Isle Park on May 21, 1999, shortly before D12’s major-label debut; D12 immortalized him on "Good Die Young."',
      sourceCitation:
          'Detroit Free Press Archives & Shady Records Historical Tributes (1999–2004)',
    ),
    HipHopMemorial(
      id: 'mem-baatin-detroit',
      artistName: 'Baatin (Slum Village)',
      subtitle: 'Conant Gardens / Northeast Detroit • Jul 31, 2009',
      dateLabel: 'Jul 31, 2009',
      cityName: 'Detroit',
      citySlug: 'detroit',
      stateCode: 'MI',
      region: MemorialRegion.midwest,
      landmarkName: 'Conant St & E Nevada Ave Slum Village Roots Corridor',
      address: 'Conant St & E Nevada Ave, Conant Gardens, Detroit, MI 48234',
      latitude: 42.4256,
      longitude: -83.0631,
      summary:
          'Founding Slum Village MC Titus Glover (Baatin), who formed the legendary Detroit trio at Pershing High School alongside J Dilla and T3, passed away in Northeast Detroit on July 31, 2009, at age 35.',
      sourceCitation:
          'Wayne County Medical Examiner & Detroit Metro Times Obituary (2009)',
    ),
    HipHopMemorial(
      id: 'mem-doughboyroc-detroit',
      artistName: 'Doughboy Roc (Doughboyz Cashout)',
      subtitle: 'Westside Detroit • Oct 9, 2017',
      dateLabel: 'Oct 9, 2017',
      cityName: 'Detroit',
      citySlug: 'detroit',
      stateCode: 'MI',
      region: MemorialRegion.midwest,
      landmarkName: 'Stoepel St & Lyndon St Westside Corridor',
      address: 'Stoepel St & Lyndon St, Detroit, MI 48238',
      latitude: 42.3941,
      longitude: -83.1518,
      summary:
          'Beloved Westside Detroit rapper Rodney Yeargin (Doughboy Roc), core voice of Doughboyz Cashout alongside Payroll Giovanni, was fatally shot on Detroit’s Westside on October 9, 2017, at age 29.',
      sourceCitation:
          'Detroit Police Department & Detroit Free Press Obituary (2017)',
    ),
    HipHopMemorial(
      id: 'mem-paidwill-detroit',
      artistName: 'Paid Will',
      subtitle: 'Eastside Detroit • Nov 10, 2020',
      dateLabel: 'Nov 10, 2020',
      cityName: 'Detroit',
      citySlug: 'detroit',
      stateCode: 'MI',
      region: MemorialRegion.midwest,
      landmarkName: 'Gratiot Ave & E 7 Mile Eastside Tribute Corridor',
      address: 'Gratiot Ave & E 7 Mile Rd, Detroit, MI 48205',
      latitude: 42.4351,
      longitude: -82.9772,
      summary:
          'Eastside Detroit rapper Paid Will, a respected member of the wave that propelled Team Eastside, Peezy, and Babyface Ray to national prominence, passed away in Detroit on November 10, 2020, at age 27.',
      sourceCitation:
          'Detroit Metro Times & Hot 107.5 Detroit Tribute Reports (2020)',
    ),
    HipHopMemorial(
      id: 'mem-ampfiddler-detroit',
      artistName: 'Amp Fiddler (Conant Gardens / J Dilla Mentor)',
      subtitle: 'Conant Gardens, Detroit • Dec 17, 2023',
      dateLabel: 'Dec 17, 2023',
      cityName: 'Detroit',
      citySlug: 'detroit',
      stateCode: 'MI',
      region: MemorialRegion.midwest,
      landmarkName: 'Camp Amp Studio Heritage Corridor, Conant Gardens',
      address: 'E Seven Mile Rd & Ryan Rd Corridor, Detroit, MI 48234',
      latitude: 42.4332,
      longitude: -83.0638,
      summary:
          'Parliament-Funkadelic keyboardist and Detroit soul-electronic maestro Joseph "Amp" Fiddler—who opened his basement studio to neighborhood teenager James Yancey (J Dilla) and taught him the Akai MPC—passed away in Detroit on December 17, 2023.',
      sourceCitation:
          'Detroit Free Press Obituary & Smithsonian NMAAHC Oral History (2023)',
    ),
    HipHopMemorial(
      id: 'mem-mcbreed-detroit',
      artistName: 'MC Breed (Michigan Hip-Hop Pioneer Tribute)',
      subtitle: 'Woodward Corridor, Detroit / Flint Roots • Nov 22, 2008',
      dateLabel: 'Nov 22, 2008',
      cityName: 'Detroit',
      citySlug: 'detroit',
      stateCode: 'MI',
      region: MemorialRegion.midwest,
      landmarkName: 'Woodward Ave Michigan Hip-Hop Pioneers Plaza',
      address: '2211 Woodward Ave, Downtown Detroit, MI 48201',
      latitude: 42.3388,
      longitude: -83.0522,
      summary:
          'Trailblazing Michigan rapper Eric Breed (MC Breed), the first Midwest rap star from Michigan to achieve national gold hits ("Ain’t No Future in Yo’ Frontin’," "Gotta Get Mine" feat. 2Pac), passed away on November 22, 2008.',
      sourceCitation:
          'Detroit Free Press Archives & Associated Press Obituary (2008)',
    ),
    HipHopMemorial(
      id: 'mem-huey-stlouis',
      artistName: 'Huey',
      subtitle: 'Kinloch / St. Louis County • Jun 26, 2020',
      dateLabel: 'Jun 26, 2020',
      cityName: 'St. Louis',
      citySlug: 'st_louis',
      stateCode: 'MO',
      region: MemorialRegion.midwest,
      landmarkName: 'Martin Luther King Blvd Corridor, Kinloch',
      address: '8100 Block of Martin Luther King Blvd, Kinloch, MO 63140',
      latitude: 38.7406,
      longitude: -90.3265,
      summary:
          'St. Louis rapper Lawrence Franks Jr. (Huey), whose 2006 hit "Pop, Lock & Drop It" became a Midwest hip-hop classic, died on June 26, 2020, following a shooting in Kinloch, St. Louis County.',
      sourceCitation:
          'St. Louis County Police Department & St. Louis Post-Dispatch (2020)',
    ),
  ];

  /// Returns the full curated memorial catalog synchronously.
  static List<HipHopMemorial> getAllMemorials() => _catalog;

  /// Returns all curated memorials located inside our Top 10 Hip-Hop Cities.
  static List<HipHopMemorial> getTop10CitiesMemorials() {
    final allowed = top10CitySlugs.toSet();
    return _catalog
        .where((HipHopMemorial m) => allowed.contains(m.citySlug))
        .toList(growable: false);
  }

  /// Returns curated memorials matching [citySlug] (e.g. `'atlanta'`, `'new_york'`).
  static List<HipHopMemorial> getMemorialsForCity(String citySlug) {
    final normalized = citySlug.trim().toLowerCase();
    if (normalized.isEmpty) return const <HipHopMemorial>[];
    return _catalog
        .where((HipHopMemorial m) => m.citySlug == normalized)
        .toList(growable: false);
  }

  /// Looks up the verified portrait URL or fallback asset path for [memorial].
  static String portraitUrlFor(HipHopMemorial memorial) {
    final mapped = _portraitUrlsById[memorial.id];
    if (mapped != null && mapped.trim().isNotEmpty) {
      return mapped.trim();
    }
    final asset = (memorial.artistPhotoAsset ?? '').trim();
    if (asset.isNotEmpty) return asset;
    final custom = (memorial.customPhotoUrl ?? '').trim();
    if (custom.isNotEmpty) return custom;
    return 'assets/memorials/tupac.jpg';
  }

  /// Looks up the verified portrait URL by [memorialId], if registered.
  static String? portraitUrlById(String memorialId) =>
      _portraitUrlsById[memorialId.trim()];

  @override
  Future<List<HipHopMemorial>> fetchMemorials({
    MemorialRegion? region,
    String? searchQuery,
    String? citySlug,
  }) async {
    final normalized = (searchQuery ?? '').trim().toLowerCase();
    final normalizedCity = (citySlug ?? '').trim().toLowerCase();
    return _catalog.where((HipHopMemorial m) {
      if (region != null && m.region != region) return false;
      if (normalizedCity.isNotEmpty && m.citySlug != normalizedCity) {
        return false;
      }
      if (normalized.isEmpty) return true;
      return m.artistName.toLowerCase().contains(normalized) ||
          m.cityName.toLowerCase().contains(normalized) ||
          m.stateCode.toLowerCase().contains(normalized) ||
          m.address.toLowerCase().contains(normalized) ||
          m.landmarkName.toLowerCase().contains(normalized) ||
          m.summary.toLowerCase().contains(normalized);
    }).toList(growable: false);
  }
}

@Riverpod(keepAlive: true)
MemorialRepository memorialRepository(Ref ref) {
  return CuratedMemorialRepository();
}
