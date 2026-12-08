/**
 * Shared U.S. metropolitan, FBI Field Office, Oklahoma municipal, and Florida
 * ZIP geographic anchors used by public warrant / booking feed adapters.
 */

export interface MetroAnchor {
  citySlug: string;
  cityName: string;
  stateCode: string;
  latitude: number;
  longitude: number;
}

export interface UsMetroAnchor extends MetroAnchor {
  pattern: RegExp;
}

/**
 * Deterministic sub-mile coordinate spread so multiple public warrant / county
 * booking records anchored to the same metro/ZIP never stack on one pixel.
 */
export function deterministicCoordOffset(seed: string): { dLat: number; dLng: number } {
  let hash = 0;
  for (let i = 0; i < seed.length; i++) {
    hash = (hash * 31 + seed.charCodeAt(i)) | 0;
  }
  const normA = ((hash & 0xff) / 255 - 0.5) * 0.028;
  const normB = (((hash >> 8) & 0xff) / 255 - 0.5) * 0.028;
  return { dLat: normA, dLng: normB };
}

/**
 * Major U.S. metro pattern table for INTERPOL Red Notices (`place_of_birth`),
 * FBI Wanted narratives, US Marshals notices, and fallback text geocoding across
 * all 35 preset U.S. cities. Specific cities are ordered BEFORE broad state fallbacks.
 */
export const US_METRO_ANCHORS: readonly UsMetroAnchor[] = [
  // Oklahoma (Tulsa before broad Oklahoma)
  {
    citySlug: 'tulsa',
    cityName: 'Tulsa',
    stateCode: 'OK',
    latitude: 36.1540,
    longitude: -95.9928,
    pattern: /\b(tulsa|broken arrow|jenks|owasso|sapulpa|bixby|muskogee|tahlequah)\b/i,
  },
  {
    citySlug: 'oklahoma_city',
    cityName: 'Oklahoma City',
    stateCode: 'OK',
    latitude: 35.4676,
    longitude: -97.5164,
    pattern: /\b(oklahoma city|okc|edmond|norman|midwest city|moore|yukon|mustang|el reno|lawton|enid|oklahoma)\b/i,
  },
  // Georgia (Savannah / Coastal & South GA before Atlanta)
  {
    citySlug: 'savannah',
    cityName: 'Savannah',
    stateCode: 'GA',
    latitude: 32.0809,
    longitude: -81.0912,
    pattern: /\b(savannah|chatham county|pooler|brunswick,?\s*ga|statesboro|hinesville|valdosta|augusta,?\s*ga|macon,?\s*ga|coastal georgia)\b/i,
  },
  {
    citySlug: 'atlanta',
    cityName: 'Atlanta',
    stateCode: 'GA',
    latitude: 33.7605,
    longitude: -84.3885,
    pattern: /\b(atlanta|decatur,?\s*ga|fulton county|dekalb county|gwinnett|cobb county|marietta,?\s*ga|fort benning|georgia)\b/i,
  },
  // Florida (Jacksonville, Orlando, Tampa, Fort Myers before broad Florida/Miami)
  {
    citySlug: 'jacksonville',
    cityName: 'Jacksonville',
    stateCode: 'FL',
    latitude: 30.3322,
    longitude: -81.6557,
    pattern: /\b(jacksonville,?\s*(?:fl|florida)|duval county|st\.?\s*johns county|st\.?\s*augustine|clay county,?\s*fl|gainesville,?\s*(?:fl|florida)|tallahassee|pensacola|panama city,?\s*fl|north florida)\b/i,
  },
  {
    citySlug: 'orlando',
    cityName: 'Orlando',
    stateCode: 'FL',
    latitude: 28.5383,
    longitude: -81.3792,
    pattern: /\b(orlando|kissimmee|osceola county|seminole county|sanford,?\s*fl|daytona|volusia|brevard|melbourne,?\s*fl|ocala|winter park,?\s*fl|central florida)\b/i,
  },
  {
    citySlug: 'tampa',
    cityName: 'Tampa',
    stateCode: 'FL',
    latitude: 27.9506,
    longitude: -82.4572,
    pattern: /\b(tampa|st\.?\s*petersburg,?\s*fl|clearwater,?\s*fl|hillsborough|pinellas|sarasota|bradenton|lakeland,?\s*fl)\b/i,
  },
  {
    citySlug: 'fort_myers',
    cityName: 'Fort Myers',
    stateCode: 'FL',
    latitude: 26.6406,
    longitude: -81.8723,
    pattern: /\b(fort myers|cape coral|naples,?\s*fl|lee county,?\s*fl)\b/i,
  },
  {
    citySlug: 'miami',
    cityName: 'Miami',
    stateCode: 'FL',
    latitude: 25.7617,
    longitude: -80.1918,
    pattern: /\b(miami|miami-dade|broward|fort lauderdale|deerfield|hialeah|west palm beach|boca raton|pompano|homestead,?\s*fl|florida)\b/i,
  },
  // Texas (Austin & Houston before broad Texas/Dallas)
  {
    citySlug: 'austin',
    cityName: 'Austin',
    stateCode: 'TX',
    latitude: 30.2672,
    longitude: -97.7431,
    pattern: /\b(austin,?\s*(?:tx|texas)|travis county|round rock|pflugerville|san marcos,?\s*tx|cedar park|georgetown,?\s*tx|waco|killeen|central texas|san antonio|bexar county)\b/i,
  },
  {
    citySlug: 'houston',
    cityName: 'Houston',
    stateCode: 'TX',
    latitude: 29.7589,
    longitude: -95.3677,
    pattern: /\b(houston|galveston|pasadena,?\s*tx|harris county|sugar land|baytown|beaumont,?\s*tx|corpus christi|laredo|mcallen|brownsville)\b/i,
  },
  {
    citySlug: 'dallas',
    cityName: 'Dallas',
    stateCode: 'TX',
    latitude: 32.7767,
    longitude: -96.7970,
    pattern: /\b(dallas|fort worth|arlington,?\s*tx|plano|irving,?\s*tx|garland,?\s*tx|denton,?\s*tx|tarrant county|el paso|lubbock|amarillo|texas)\b/i,
  },
  // Arizona
  {
    citySlug: 'phoenix',
    cityName: 'Phoenix',
    stateCode: 'AZ',
    latitude: 33.4484,
    longitude: -112.0740,
    pattern: /\b(phoenix|mesa,?\s*az|scottsdale|glendale,?\s*az|tempe|chandler,?\s*az|maricopa|tucson|flagstaff|arizona)\b/i,
  },
  // Tennessee (Memphis before broad Tennessee/Nashville)
  {
    citySlug: 'memphis',
    cityName: 'Memphis',
    stateCode: 'TN',
    latitude: 35.1495,
    longitude: -90.0490,
    pattern: /\b(memphis|shelby county,?\s*tn|bartlett,?\s*tn|germantown,?\s*tn|collierville|west tennessee|jackson,?\s*tn|dyersburg)\b/i,
  },
  {
    citySlug: 'nashville',
    cityName: 'Nashville',
    stateCode: 'TN',
    latitude: 36.1627,
    longitude: -86.7816,
    pattern: /\b(nashville|davidson county|smyrna,?\s*tn|hendersonville,?\s*tn|murfreesboro|maury county|clarksville,?\s*tn|knoxville|chattanooga|hamilton county,?\s*tn|tennessee)\b/i,
  },
  // North & South Carolina
  {
    citySlug: 'charlotte',
    cityName: 'Charlotte',
    stateCode: 'NC',
    latitude: 35.2271,
    longitude: -80.8431,
    pattern: /\b(charlotte|mecklenburg|raleigh|durham,?\s*nc|greensboro|winston-salem|fayetteville,?\s*nc|asheville|north carolina)\b/i,
  },
  {
    citySlug: 'columbia',
    cityName: 'Columbia',
    stateCode: 'SC',
    latitude: 34.0007,
    longitude: -81.0348,
    pattern: /\b(columbia,?\s*(?:sc|south carolina)|richland county,?\s*sc|charleston,?\s*sc|greenville,?\s*sc|spartanburg|myrtle beach|south carolina)\b/i,
  },
  // Ohio
  {
    citySlug: 'columbus',
    cityName: 'Columbus',
    stateCode: 'OH',
    latitude: 39.9612,
    longitude: -82.9988,
    pattern: /\b(columbus,?\s*(?:oh|ohio)|franklin county,?\s*oh|cincinnati|cleveland,?\s*(?:oh|ohio)|toledo,?\s*oh|akron|dayton,?\s*oh|youngstown|ohio)\b/i,
  },
  // Nevada
  {
    citySlug: 'las_vegas',
    cityName: 'Las Vegas',
    stateCode: 'NV',
    latitude: 36.1699,
    longitude: -115.1398,
    pattern: /\b(las vegas|henderson,?\s*nv|clark county,?\s*nv|reno|sparks,?\s*nv|nevada)\b/i,
  },
  // Louisiana
  {
    citySlug: 'new_orleans',
    cityName: 'New Orleans',
    stateCode: 'LA',
    latitude: 29.9511,
    longitude: -90.0715,
    pattern: /\b(new orleans|orleans parish|jefferson parish|baton rouge|shreveport|lafayette,?\s*la|lake charles|louisiana)\b/i,
  },
  // Iowa (Des Moines — explicit 35-city preset!)
  {
    citySlug: 'des_moines',
    cityName: 'Des Moines',
    stateCode: 'IA',
    latitude: 41.5868,
    longitude: -93.6250,
    pattern: /\b(des moines(?!,?\s*wa)|polk county,?\s*ia|cedar rapids|davenport,?\s*ia|sioux city|council bluffs|iowa city|waterloo,?\s*ia|ames,?\s*ia|iowa)\b/i,
  },
  // Kansas (Wichita — before Kansas City; negative lookahead protects "Kansas City")
  {
    citySlug: 'wichita',
    cityName: 'Wichita',
    stateCode: 'KS',
    latitude: 37.6872,
    longitude: -97.3301,
    pattern: /\b(wichita(?!\s+falls)|sedgwick county|topeka|overland park|olathe|lawrence,?\s*ks|salina,?\s*ks|hutchinson,?\s*ks|kansas(?!\s+city))\b/i,
  },
  // Missouri
  {
    citySlug: 'kansas_city',
    cityName: 'Kansas City',
    stateCode: 'MO',
    latitude: 39.0997,
    longitude: -94.5786,
    pattern: /\b(kansas city|st\.?\s*louis|springfield,?\s*mo|independence,?\s*mo|columbia,?\s*mo|missouri)\b/i,
  },
  // Indiana & Kentucky
  {
    citySlug: 'indianapolis',
    cityName: 'Indianapolis',
    stateCode: 'IN',
    latitude: 39.7684,
    longitude: -86.1581,
    pattern: /\b(indianapolis|marion county,?\s*in|fort wayne|evansville,?\s*in|south bend|indiana)\b/i,
  },
  {
    citySlug: 'louisville',
    cityName: 'Louisville',
    stateCode: 'KY',
    latitude: 38.2527,
    longitude: -85.7585,
    pattern: /\b(louisville|lexington,?\s*ky|bowling green,?\s*ky|covington,?\s*ky|kentucky)\b/i,
  },
  // Alabama & Arkansas
  {
    citySlug: 'birmingham',
    cityName: 'Birmingham',
    stateCode: 'AL',
    latitude: 33.5186,
    longitude: -86.8104,
    pattern: /\b(birmingham,?\s*(?:al|alabama)|mobile,?\s*al|montgomery,?\s*al|huntsville,?\s*al|tuscaloosa|alabama)\b/i,
  },
  {
    citySlug: 'little_rock',
    cityName: 'Little Rock',
    stateCode: 'AR',
    latitude: 34.7465,
    longitude: -92.2896,
    pattern: /\b(little rock|pulaski county,?\s*ar|fort smith|fayetteville,?\s*ar|pine bluff|jonesboro,?\s*ar|arkansas)\b/i,
  },
  // Midwest & Pacific Northwest
  {
    citySlug: 'chicago',
    cityName: 'Chicago',
    stateCode: 'IL',
    latitude: 41.8835,
    longitude: -87.6320,
    pattern: /\b(chicago|cook county|aurora,?\s*il|rockford,?\s*il|peoria,?\s*il|springfield,?\s*il|illinois)\b/i,
  },
  {
    citySlug: 'detroit',
    cityName: 'Detroit',
    stateCode: 'MI',
    latitude: 42.3314,
    longitude: -83.0458,
    pattern: /\b(detroit|wayne county,?\s*mi|grand rapids|flint,?\s*mi|lansing|ann arbor|michigan)\b/i,
  },
  {
    citySlug: 'milwaukee',
    cityName: 'Milwaukee',
    stateCode: 'WI',
    latitude: 43.0389,
    longitude: -87.9065,
    pattern: /\b(milwaukee|madison,?\s*wi|green bay|kenosha|racine|wisconsin)\b/i,
  },
  {
    citySlug: 'seattle',
    cityName: 'Seattle',
    stateCode: 'WA',
    latitude: 47.6062,
    longitude: -122.3321,
    pattern: /\b(seattle|tacoma|spokane|king county|bellevue,?\s*wa|everett,?\s*wa|washington state)\b/i,
  },
  // Colorado, Pennsylvania, California, New York
  {
    citySlug: 'denver',
    cityName: 'Denver',
    stateCode: 'CO',
    latitude: 39.7392,
    longitude: -104.9903,
    pattern: /\b(denver|colorado springs|aurora,?\s*co|pueblo,?\s*co|boulder,?\s*co|colorado)\b/i,
  },
  {
    citySlug: 'philadelphia',
    cityName: 'Philadelphia',
    stateCode: 'PA',
    latitude: 39.9526,
    longitude: -75.1652,
    pattern: /\b(philadelphia|pittsburgh|allentown|harrisburg,?\s*pa|erie,?\s*pa|pennsylvania)\b/i,
  },
  {
    citySlug: 'los_angeles',
    cityName: 'Los Angeles',
    stateCode: 'CA',
    latitude: 34.0522,
    longitude: -118.2437,
    pattern: /\b(los angeles|pasadena,?\s*ca|hollywood,?\s*ca|compton|long beach,?\s*ca|san diego|anaheim|riverside,?\s*ca|san bernardino|orange county,?\s*ca)\b/i,
  },
  {
    citySlug: 'san_francisco',
    cityName: 'San Francisco',
    stateCode: 'CA',
    latitude: 37.7749,
    longitude: -122.4194,
    pattern: /\b(san francisco|oakland,?\s*ca|san jose,?\s*ca|sacramento|fresno|stockton,?\s*ca|bakersfield|california)\b/i,
  },
  {
    citySlug: 'new_york',
    cityName: 'New York',
    stateCode: 'NY',
    latitude: 40.7128,
    longitude: -74.0060,
    pattern: /\b(new york|brooklyn|bronx|queens,?\s*ny|manhattan|staten island|yonkers|rochester,?\s*ny|albany,?\s*ny|buffalo,?\s*ny|syracuse,?\s*ny)\b/i,
  },
];

export function resolveUsMetroAnchor(text: string): UsMetroAnchor | null {
  for (const anchor of US_METRO_ANCHORS) {
    if (anchor.pattern.test(text)) return anchor;
  }
  return null;
}

/**
 * Resolves a U.S. metro anchor constrained to a specific two-letter state code
 * (or related FBI field-office states, e.g. `['IA', 'NE']` for Omaha).
 */
export function resolveUsMetroAnchorForStates(
  text: string,
  stateCodes: readonly string[],
): UsMetroAnchor | null {
  const allowed = new Set(stateCodes.map((s) => s.toUpperCase()));
  for (const anchor of US_METRO_ANCHORS) {
    if (allowed.has(anchor.stateCode) && anchor.pattern.test(text)) {
      return anchor;
    }
  }
  return null;
}

/**
 * Official FBI Field Office identifiers (`field_offices` array from
 * `https://api.fbi.gov/wanted/v1/list`) mapped to U.S. metro coordinates.
 */
export const FBI_FIELD_OFFICE_ANCHORS: Readonly<Record<string, MetroAnchor>> = {
  oklahomacity: { citySlug: 'oklahoma_city', cityName: 'Oklahoma City', stateCode: 'OK', latitude: 35.4676, longitude: -97.5164 },
  atlanta: { citySlug: 'atlanta', cityName: 'Atlanta', stateCode: 'GA', latitude: 33.7605, longitude: -84.3885 },
  miami: { citySlug: 'miami', cityName: 'Miami', stateCode: 'FL', latitude: 25.7617, longitude: -80.1918 },
  tampa: { citySlug: 'tampa', cityName: 'Tampa', stateCode: 'FL', latitude: 27.9506, longitude: -82.4572 },
  jacksonville: { citySlug: 'jacksonville', cityName: 'Jacksonville', stateCode: 'FL', latitude: 30.3322, longitude: -81.6557 },
  dallas: { citySlug: 'dallas', cityName: 'Dallas', stateCode: 'TX', latitude: 32.7767, longitude: -96.7970 },
  houston: { citySlug: 'houston', cityName: 'Houston', stateCode: 'TX', latitude: 29.7589, longitude: -95.3677 },
  sanantonio: { citySlug: 'san_antonio', cityName: 'San Antonio', stateCode: 'TX', latitude: 29.4241, longitude: -98.4936 },
  elpaso: { citySlug: 'el_paso', cityName: 'El Paso', stateCode: 'TX', latitude: 31.7619, longitude: -106.4850 },
  chicago: { citySlug: 'chicago', cityName: 'Chicago', stateCode: 'IL', latitude: 41.8835, longitude: -87.6320 },
  springfield: { citySlug: 'springfield', cityName: 'Springfield', stateCode: 'IL', latitude: 39.7817, longitude: -89.6501 },
  detroit: { citySlug: 'detroit', cityName: 'Detroit', stateCode: 'MI', latitude: 42.3314, longitude: -83.0458 },
  memphis: { citySlug: 'memphis', cityName: 'Memphis', stateCode: 'TN', latitude: 35.1495, longitude: -90.0490 },
  nashville: { citySlug: 'nashville', cityName: 'Nashville', stateCode: 'TN', latitude: 36.1627, longitude: -86.7816 },
  knoxville: { citySlug: 'knoxville', cityName: 'Knoxville', stateCode: 'TN', latitude: 35.9606, longitude: -83.9207 },
  phoenix: { citySlug: 'phoenix', cityName: 'Phoenix', stateCode: 'AZ', latitude: 33.4484, longitude: -112.0740 },
  littlerock: { citySlug: 'little_rock', cityName: 'Little Rock', stateCode: 'AR', latitude: 34.7465, longitude: -92.2896 },
  denver: { citySlug: 'denver', cityName: 'Denver', stateCode: 'CO', latitude: 39.7392, longitude: -104.9903 },
  indianapolis: { citySlug: 'indianapolis', cityName: 'Indianapolis', stateCode: 'IN', latitude: 39.7684, longitude: -86.1581 },
  kansascity: { citySlug: 'kansas_city', cityName: 'Kansas City', stateCode: 'MO', latitude: 39.0997, longitude: -94.5786 },
  stlouis: { citySlug: 'st_louis', cityName: 'St. Louis', stateCode: 'MO', latitude: 38.6270, longitude: -90.1994 },
  louisville: { citySlug: 'louisville', cityName: 'Louisville', stateCode: 'KY', latitude: 38.2527, longitude: -85.7585 },
  neworleans: { citySlug: 'new_orleans', cityName: 'New Orleans', stateCode: 'LA', latitude: 29.9511, longitude: -90.0715 },
  lasvegas: { citySlug: 'las_vegas', cityName: 'Las Vegas', stateCode: 'NV', latitude: 36.1699, longitude: -115.1398 },
  charlotte: { citySlug: 'charlotte', cityName: 'Charlotte', stateCode: 'NC', latitude: 35.2271, longitude: -80.8431 },
  cincinnati: { citySlug: 'cincinnati', cityName: 'Cincinnati', stateCode: 'OH', latitude: 39.1031, longitude: -84.5120 },
  cleveland: { citySlug: 'cleveland', cityName: 'Cleveland', stateCode: 'OH', latitude: 41.4993, longitude: -81.6944 },
  columbus: { citySlug: 'columbus', cityName: 'Columbus', stateCode: 'OH', latitude: 39.9612, longitude: -82.9988 },
  philadelphia: { citySlug: 'philadelphia', cityName: 'Philadelphia', stateCode: 'PA', latitude: 39.9526, longitude: -75.1652 },
  pittsburgh: { citySlug: 'pittsburgh', cityName: 'Pittsburgh', stateCode: 'PA', latitude: 40.4406, longitude: -79.9959 },
  columbia: { citySlug: 'columbia', cityName: 'Columbia', stateCode: 'SC', latitude: 34.0007, longitude: -81.0348 },
  seattle: { citySlug: 'seattle', cityName: 'Seattle', stateCode: 'WA', latitude: 47.6062, longitude: -122.3321 },
  milwaukee: { citySlug: 'milwaukee', cityName: 'Milwaukee', stateCode: 'WI', latitude: 43.0389, longitude: -87.9065 },
  birmingham: { citySlug: 'birmingham', cityName: 'Birmingham', stateCode: 'AL', latitude: 33.5186, longitude: -86.8104 },
  mobile: { citySlug: 'mobile', cityName: 'Mobile', stateCode: 'AL', latitude: 30.6954, longitude: -88.0399 },
  losangeles: { citySlug: 'los_angeles', cityName: 'Los Angeles', stateCode: 'CA', latitude: 34.0522, longitude: -118.2437 },
  sanfrancisco: { citySlug: 'san_francisco', cityName: 'San Francisco', stateCode: 'CA', latitude: 37.7749, longitude: -122.4194 },
  sandiego: { citySlug: 'san_diego', cityName: 'San Diego', stateCode: 'CA', latitude: 32.7157, longitude: -117.1611 },
  sacramento: { citySlug: 'sacramento', cityName: 'Sacramento', stateCode: 'CA', latitude: 38.5816, longitude: -121.4944 },
  newyork: { citySlug: 'new_york', cityName: 'New York', stateCode: 'NY', latitude: 40.7128, longitude: -74.0060 },
  albany: { citySlug: 'albany', cityName: 'Albany', stateCode: 'NY', latitude: 42.6526, longitude: -73.7562 },
  buffalo: { citySlug: 'buffalo', cityName: 'Buffalo', stateCode: 'NY', latitude: 42.8864, longitude: -78.8784 },
  washingtondc: { citySlug: 'washington_dc', cityName: 'Washington', stateCode: 'DC', latitude: 38.9072, longitude: -77.0369 },
  boston: { citySlug: 'boston', cityName: 'Boston', stateCode: 'MA', latitude: 42.3601, longitude: -71.0589 },
  baltimore: { citySlug: 'baltimore', cityName: 'Baltimore', stateCode: 'MD', latitude: 39.2904, longitude: -76.6122 },
  minneapolis: { citySlug: 'minneapolis', cityName: 'Minneapolis', stateCode: 'MN', latitude: 44.9778, longitude: -93.2650 },
  albuquerque: { citySlug: 'albuquerque', cityName: 'Albuquerque', stateCode: 'NM', latitude: 35.0844, longitude: -106.6504 },
  saltlakecity: { citySlug: 'salt_lake_city', cityName: 'Salt Lake City', stateCode: 'UT', latitude: 40.7608, longitude: -111.8910 },
  omaha: { citySlug: 'omaha', cityName: 'Omaha', stateCode: 'NE', latitude: 41.2565, longitude: -95.9345 },
  portland: { citySlug: 'portland', cityName: 'Portland', stateCode: 'OR', latitude: 45.5152, longitude: -122.6784 },
  richmond: { citySlug: 'richmond', cityName: 'Richmond', stateCode: 'VA', latitude: 37.5407, longitude: -77.4360 },
  norfolk: { citySlug: 'norfolk', cityName: 'Norfolk', stateCode: 'VA', latitude: 36.8508, longitude: -76.2859 },
  newark: { citySlug: 'newark', cityName: 'Newark', stateCode: 'NJ', latitude: 40.7357, longitude: -74.1724 },
  newhaven: { citySlug: 'new_haven', cityName: 'New Haven', stateCode: 'CT', latitude: 41.3083, longitude: -72.9279 },
  honolulu: { citySlug: 'honolulu', cityName: 'Honolulu', stateCode: 'HI', latitude: 21.3069, longitude: -157.8583 },
  anchorage: { citySlug: 'anchorage', cityName: 'Anchorage', stateCode: 'AK', latitude: 61.2181, longitude: -149.9003 },
  billings: { citySlug: 'billings', cityName: 'Billings', stateCode: 'MT', latitude: 45.7833, longitude: -108.5007 },
  jackson: { citySlug: 'jackson', cityName: 'Jackson', stateCode: 'MS', latitude: 32.2988, longitude: -90.1848 },
};

/**
 * Oklahoma municipal/county anchors used by the Oklahoma AG Most Wanted
 * adapter to map background narrative locations cleanly to Oklahoma cities.
 */
export const OKLAHOMA_LOCATION_ANCHORS: readonly UsMetroAnchor[] = [
  {
    citySlug: 'oklahoma_city',
    cityName: 'Oklahoma City',
    stateCode: 'OK',
    latitude: 35.4676,
    longitude: -97.5164,
    pattern: /\b(oklahoma city|okc|oklahoma county|edmond|norman|moore|midwest city|del city|yukon)\b/i,
  },
  {
    citySlug: 'tulsa',
    cityName: 'Tulsa',
    stateCode: 'OK',
    latitude: 36.1540,
    longitude: -95.9928,
    pattern: /\b(tulsa|jenks|broken arrow|bixby|owasso|sapulpa)\b/i,
  },
  {
    citySlug: 'enid',
    cityName: 'Enid',
    stateCode: 'OK',
    latitude: 36.3956,
    longitude: -97.8784,
    pattern: /\b(enid|garfield county)\b/i,
  },
  {
    citySlug: 'pryor',
    cityName: 'Pryor',
    stateCode: 'OK',
    latitude: 36.3084,
    longitude: -95.3169,
    pattern: /\b(pryor|mayes county)\b/i,
  },
  {
    citySlug: 'blackwell',
    cityName: 'Blackwell',
    stateCode: 'OK',
    latitude: 36.8045,
    longitude: -97.2828,
    pattern: /\b(blackwell|ponca city|kay county)\b/i,
  },
  {
    citySlug: 'fairview',
    cityName: 'Fairview',
    stateCode: 'OK',
    latitude: 36.2695,
    longitude: -98.4795,
    pattern: /\b(major county|fairview)\b/i,
  },
  {
    citySlug: 'lawton',
    cityName: 'Lawton',
    stateCode: 'OK',
    latitude: 34.6036,
    longitude: -98.3959,
    pattern: /\b(lawton|comanche|randlett|cotton county)\b/i,
  },
  {
    citySlug: 'muskogee',
    cityName: 'Muskogee',
    stateCode: 'OK',
    latitude: 35.7479,
    longitude: -95.3697,
    pattern: /\b(muskogee)\b/i,
  },
];

export const OKLAHOMA_DEFAULT_ANCHOR: MetroAnchor = OKLAHOMA_LOCATION_ANCHORS[0];

/** Lee County, FL ZIP code anchors for Lee County Sheriff public bookings. */
export const LEE_COUNTY_FL_ZIPS: Readonly<Record<string, { cityName: string; citySlug: string; lat: number; lng: number }>> = {
  '33901': { cityName: 'Fort Myers', citySlug: 'fort_myers', lat: 26.6335, lng: -81.8698 },
  '33903': { cityName: 'North Fort Myers', citySlug: 'fort_myers', lat: 26.6789, lng: -81.8942 },
  '33904': { cityName: 'Cape Coral', citySlug: 'cape_coral', lat: 26.5784, lng: -81.9481 },
  '33905': { cityName: 'Fort Myers', citySlug: 'fort_myers', lat: 26.6870, lng: -81.7795 },
  '33907': { cityName: 'Fort Myers', citySlug: 'fort_myers', lat: 26.5746, lng: -81.8685 },
  '33908': { cityName: 'Fort Myers', citySlug: 'fort_myers', lat: 26.5126, lng: -81.9082 },
  '33909': { cityName: 'Cape Coral', citySlug: 'cape_coral', lat: 26.6897, lng: -81.9736 },
  '33912': { cityName: 'Fort Myers', citySlug: 'fort_myers', lat: 26.5359, lng: -81.8058 },
  '33913': { cityName: 'Fort Myers', citySlug: 'fort_myers', lat: 26.5554, lng: -81.7204 },
  '33914': { cityName: 'Cape Coral', citySlug: 'cape_coral', lat: 26.5665, lng: -82.0085 },
  '33916': { cityName: 'Fort Myers', citySlug: 'fort_myers', lat: 26.6368, lng: -81.8427 },
  '33917': { cityName: 'North Fort Myers', citySlug: 'fort_myers', lat: 26.7123, lng: -81.8721 },
  '33919': { cityName: 'Fort Myers', citySlug: 'fort_myers', lat: 26.5653, lng: -81.9022 },
  '33928': { cityName: 'Estero', citySlug: 'fort_myers', lat: 26.4381, lng: -81.8068 },
  '33936': { cityName: 'Lehigh Acres', citySlug: 'fort_myers', lat: 26.6253, lng: -81.6248 },
  '33966': { cityName: 'Fort Myers', citySlug: 'fort_myers', lat: 26.5974, lng: -81.8325 },
  '33971': { cityName: 'Lehigh Acres', citySlug: 'fort_myers', lat: 26.6525, lng: -81.6948 },
  '33972': { cityName: 'Lehigh Acres', citySlug: 'fort_myers', lat: 26.6502, lng: -81.5923 },
  '33973': { cityName: 'Lehigh Acres', citySlug: 'fort_myers', lat: 26.5997, lng: -81.6512 },
  '33974': { cityName: 'Lehigh Acres', citySlug: 'fort_myers', lat: 26.5724, lng: -81.5924 },
  '33990': { cityName: 'Cape Coral', citySlug: 'cape_coral', lat: 26.6395, lng: -81.9690 },
  '33991': { cityName: 'Cape Coral', citySlug: 'cape_coral', lat: 26.6368, lng: -82.0124 },
  '33993': { cityName: 'Cape Coral', citySlug: 'cape_coral', lat: 26.6789, lng: -82.0361 },
};

/**
 * Related states per FBI Field Office slug so multi-state / regional field
 * offices (e.g., Omaha covering Iowa + Nebraska, Kansas City covering Kansas +
 * Missouri, Cincinnati covering Columbus OH) resolve specific preset cities first.
 */
export const FBI_FIELD_OFFICE_RELATED_STATES: Readonly<Record<string, readonly string[]>> = {
  omaha: ['IA', 'NE'],
  kansascity: ['KS', 'MO'],
  stlouis: ['MO', 'IL'],
  tampa: ['FL'],
  miami: ['FL'],
  jacksonville: ['FL'],
  atlanta: ['GA'],
  oklahomacity: ['OK'],
  sanantonio: ['TX'],
  dallas: ['TX'],
  houston: ['TX'],
  elpaso: ['TX'],
  cincinnati: ['OH'],
  cleveland: ['OH'],
  memphis: ['TN'],
  nashville: ['TN'],
  knoxville: ['TN'],
  columbia: ['SC'],
  charlotte: ['NC'],
  philadelphia: ['PA'],
  pittsburgh: ['PA'],
  losangeles: ['CA'],
  sanfrancisco: ['CA'],
  sacramento: ['CA'],
  sandiego: ['CA'],
  newyork: ['NY'],
  albany: ['NY'],
  buffalo: ['NY'],
  newark: ['NY', 'NJ'],
};

/** Texas municipal/regional anchors for Texas DPS Most Wanted records. */
export const TEXAS_LOCATION_ANCHORS: readonly UsMetroAnchor[] = [
  {
    citySlug: 'austin',
    cityName: 'Austin',
    stateCode: 'TX',
    latitude: 30.2672,
    longitude: -97.7431,
    pattern: /\b(austin|travis|round rock|pflugerville|san marcos|cedar park|georgetown|killeen|waco|temple|bryan|college station|new braunfels|san antonio|bexar|del rio|uvalde|kerrville)\b/i,
  },
  {
    citySlug: 'houston',
    cityName: 'Houston',
    stateCode: 'TX',
    latitude: 29.7589,
    longitude: -95.3677,
    pattern: /\b(houston|harris|pasadena|katy|spring|humble|baytown|galveston|sugar land|pearland|conroe|beaumont|port arthur|corpus christi|laredo|mcallen|brownsville|edinburg|harlingen|pharr|mission|victoria)\b/i,
  },
  {
    citySlug: 'dallas',
    cityName: 'Dallas',
    stateCode: 'TX',
    latitude: 32.7767,
    longitude: -96.7970,
    pattern: /\b(dallas|fort worth|arlington|plano|irving|garland|mesquite|grand prairie|denton|mckinney|frisco|carrollton|tarrant|tyler|longview|lubbock|amarillo|abilene|midland|odessa|el paso|wichita falls)\b/i,
  },
];

export const TEXAS_DEFAULT_ANCHOR: MetroAnchor = TEXAS_LOCATION_ANCHORS[0];

/** Tennessee municipal/county anchors for TBI Top 10 Most Wanted records. */
export const TENNESSEE_LOCATION_ANCHORS: readonly UsMetroAnchor[] = [
  {
    citySlug: 'memphis',
    cityName: 'Memphis',
    stateCode: 'TN',
    latitude: 35.1495,
    longitude: -90.0490,
    pattern: /\b(memphis|shelby county|bartlett|germantown|collierville|millington|jackson|madison county|dyersburg|tipton|fayette county|west tennessee)\b/i,
  },
  {
    citySlug: 'nashville',
    cityName: 'Nashville',
    stateCode: 'TN',
    latitude: 36.1627,
    longitude: -86.7816,
    pattern: /\b(nashville|davidson|smyrna|hendersonville|murfreesboro|rutherford|maury|columbia|clarksville|montgomery county|mcminnville|sumner|wilson|tennessee state prison|knoxville|chattanooga|hamilton county|scott county|washington county)\b/i,
  },
];

export const TENNESSEE_DEFAULT_ANCHOR: MetroAnchor = TENNESSEE_LOCATION_ANCHORS[1];
