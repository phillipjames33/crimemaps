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
