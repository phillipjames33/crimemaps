/// Official government / public open-data source entry for Google Play
/// Misleading Claims transparency and attribution.
class OfficialDataSource {
  const OfficialDataSource({
    required this.name,
    required this.url,
  });

  final String name;
  final String url;
}

/// Mandatory legal, App Store, and civic transparency compliance constants.
class ComplianceConstants {
  const ComplianceConstants._();

  /// Mandatory non-government entity disclaimer (Google Play Misleading Claims
  /// policy parity in-app and in store listings).
  static const String nonGovernmentDisclaimer =
      'Crime Maps is an independent private application and is not affiliated '
      'with, endorsed by, or representing any government entity or law '
      'enforcement agency.';

  /// Official public open-data portals & civic data sources aggregated by the app.
  static const List<OfficialDataSource> officialDataSources =
      <OfficialDataSource>[
    OfficialDataSource(
      name: 'Chicago PD Open Data',
      url: 'https://data.cityofchicago.org/',
    ),
    OfficialDataSource(
      name: 'NYPD Arrests Open Data',
      url: 'https://data.cityofnewyork.us/',
    ),
    OfficialDataSource(
      name: 'LAPD Open Data',
      url: 'https://data.lacity.org/',
    ),
    OfficialDataSource(
      name: 'Philadelphia PD Open Data',
      url: 'https://www.opendataphilly.org/',
    ),
    OfficialDataSource(
      name: 'Atlanta PD Open Data',
      url: 'https://opendata.atlantapd.org/',
    ),
    OfficialDataSource(
      name: 'Houston PD NIBRS Open Data',
      url: 'https://www.houstontx.gov/police/cs/index-2.htm',
    ),
    OfficialDataSource(
      name: 'CrimeStoppers Memphis & Shelby County Warrants',
      url: 'https://www.memphismostwanted.org/',
    ),
    OfficialDataSource(
      name: 'San Francisco PD Open Data',
      url: 'https://data.sfgov.org/',
    ),
    OfficialDataSource(
      name: 'Dallas PD Open Data',
      url: 'https://www.dallasopendata.com/',
    ),
    OfficialDataSource(
      name: 'Detroit PD Open Data',
      url: 'https://data.detroitmi.gov/',
    ),
    OfficialDataSource(
      name: 'Memphis PD Open Data',
      url: 'https://data.memphistn.gov/',
    ),
    OfficialDataSource(
      name: 'Miami-Dade Corrections Open Data',
      url: 'https://gis-mdc.opendata.arcgis.com/',
    ),
    OfficialDataSource(
      name: 'FBI Wanted Public API',
      url: 'https://www.fbi.gov/wanted',
    ),
    OfficialDataSource(
      name: 'Texas Department of Public Safety (DPS) Most Wanted',
      url: 'https://www.dps.texas.gov/Texas10MostWanted/MostWanted/StillWanted',
    ),
    OfficialDataSource(
      name: 'Oklahoma Attorney General Most Wanted',
      url: 'https://oklahoma.gov/oag/news/okmostwanted.html',
    ),
    OfficialDataSource(
      name: 'Oklahoma City PD Open Data',
      url: 'https://data.okc.gov/',
    ),
    OfficialDataSource(
      name: "Canadian County Sheriff's Office (OKC Metro)",
      url: 'https://www.ccsheriff.net/inmate-search',
    ),
    OfficialDataSource(
      name: "Lee County Sheriff's Office (FL) Public Bookings & Mugshots",
      url: 'https://www.sheriffleefl.org/booking-search/',
    ),
    OfficialDataSource(
      name: "Fulton County Sheriff's Office Jail Roster",
      url: 'https://sharefulton.fultoncountyga.gov/',
    ),
    OfficialDataSource(
      name: 'King County Adult Jail Bookings',
      url: 'https://data.kingcounty.gov/',
    ),
    OfficialDataSource(
      name: 'Charlotte-Mecklenburg PD Open Data',
      url: 'https://data.charlottenc.gov/',
    ),
    OfficialDataSource(
      name: 'Metro Nashville PD Open Data',
      url: 'https://data.nashville.gov/',
    ),
    OfficialDataSource(
      name: 'Las Vegas Metro PD Open Data',
      url: 'https://opendataportal-lasvegas.opendata.arcgis.com/',
    ),
    OfficialDataSource(
      name: 'Columbus Division of Police Open Data',
      url: 'https://opendata.columbus.gov/',
    ),
    OfficialDataSource(
      name: 'Kansas City MO PD Open Data',
      url: 'https://data.kcmo.org/',
    ),
    OfficialDataSource(
      name: 'Baton Rouge PD Open Data',
      url: 'https://data.brla.gov/',
    ),
    OfficialDataSource(
      name: 'Gainesville PD Open Data',
      url: 'https://data.cityofgainesville.org/',
    ),
    OfficialDataSource(
      name: 'INTERPOL Public Red Notices',
      url:
          'https://www.interpol.int/How-we-work/Notices/Red-Notices/View-Red-Notices',
    ),
    OfficialDataSource(
      name: 'JailBase U.S. County Jail API',
      url: 'https://www.jailbase.com/api/',
    ),
    OfficialDataSource(
      name: 'OpenStreetMap Public Civic Data',
      url: 'https://www.openstreetmap.org/',
    ),
  ];

  /// Required disclaimer displayed on every alleged offender / booking card.
  static const String presumedInnocentDisclaimer =
      'Alleged / Public Arrest Record — All individuals are presumed innocent until proven guilty.';

  /// Automatic Firestore TTL window for alleged offender booking records.
  static const int bookingTtlDays = 45;

  /// Mandatory label for every historical territory overlay & context sheet.
  static const String historicalTerritoryLabel =
      'Historical / Publicly Documented Neighborhood Context';

  /// Apple Guideline 1.4.4 compliant framing for public camera transparency.
  static const String cameraRadarTitle = 'Civic Camera Transparency';
  static const String cameraRadarSubtitle =
      'Public Data Mapping & Privacy Awareness';
  static const String cameraZoneBannerPrefix =
      'Entering ALPR / Public Camera Zone';

  /// Current version identifier for the 100% indie music ownership attestation.
  static const String rightsAttestationVersion = '2026-v1.0';

  /// Canonical HipHop Maps web root, live web app, and Creator Portal URLs.
  static const String webRootUrl = 'https://hiphopmaps.com/';
  static const String webAppUrl = 'https://hiphopmaps.com/app/';
  static const String creatorPortalUrl = 'https://hiphopmaps.com/creators';

  /// Hosted legal & compliance URLs (deployed on Firebase Hosting).
  static const String privacyPolicyUrl = 'https://hiphopmaps.com/privacy.html';
  static const String termsOfServiceUrl = 'https://hiphopmaps.com/terms.html';
  static const String freeRemovalPortalUrl =
      'https://hiphopmaps.com/removal.html';

  /// Maximum allowed audio file size (25 MB) for creator uploads.
  static const int maxAudioUploadBytes = 25 * 1024 * 1024;

  /// Maximum allowed cover art image size (5 MB) for creator uploads.
  static const int maxCoverImageUploadBytes = 5 * 1024 * 1024;

  /// Official generic HipHop Maps cover artwork used when no custom photo is
  /// provided or when automated no-nudity screening blocks an explicit image.
  static const String genericTrackCoverUrl =
      'https://hiphopmaps.com/generic-cover.png';

  /// Policy version identifier for Creator Portal no-nudity artwork enforcement.
  static const String noNudityPolicyVersion = '2026-v1.0';

  /// Computes the mandatory 45-day expiration timestamp from a booking date.
  static DateTime computeBookingExpiry(DateTime bookingDate) {
    return bookingDate.toUtc().add(const Duration(days: bookingTtlDays));
  }
}
