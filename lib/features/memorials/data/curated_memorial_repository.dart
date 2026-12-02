import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/memorial_model.dart';
import '../domain/memorial_repository.dart';

part 'curated_memorial_repository.g.dart';

/// Curated coast-to-coast catalog of publicly documented hip-hop memorial
/// locations with verified public intersections/addresses, neutral journalistic
/// descriptions, public-record / press citations, and verified commercial-safe
/// free-licensed artist/mural/venue photographs (see assets/memorials/ATTRIBUTION.md).
class CuratedMemorialRepository implements MemorialRepository {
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
  ];

  @override
  Future<List<HipHopMemorial>> fetchMemorials({
    MemorialRegion? region,
    String? searchQuery,
  }) async {
    final normalized = (searchQuery ?? '').trim().toLowerCase();
    return _catalog.where((HipHopMemorial m) {
      if (region != null && m.region != region) return false;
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
