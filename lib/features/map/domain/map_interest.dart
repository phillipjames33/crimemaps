/// User-selectable map layers presented in the first-launch Interest Onboarding
/// sheet and re-openable via "Customize My Map" in the navigation drawer.
enum MapInterest {
  mugshotsArrests(
    title: 'Live Mugshots & Arrests',
    subtitle: 'Public arrest records & booking photo pins',
  ),
  cameraRadar(
    title: 'Civic Camera Radar',
    subtitle: 'Public ALPR, traffic & red-light camera transparency',
  ),
  hipHopMemorials(
    title: 'Hip-Hop Memorials',
    subtitle: 'Coast-to-coast documented cultural memorials',
  ),
  creatorPins(
    title: 'Indie Music & Podcasts (Creator Pins)',
    subtitle: 'Glowing city-uploaded tracks & live creator drops',
  ),
  livePinsCommunity(
    title: 'Live Pins Community',
    subtitle: 'Real-time shared pins, live threads & votes',
  ),
  historicalNeighborhoods(
    title: 'Historical Neighborhood Context',
    subtitle: 'Documented historical neighborhood overlays',
  );

  const MapInterest({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  static MapInterest? fromName(String raw) {
    for (final value in MapInterest.values) {
      if (value.name == raw) return value;
    }
    return null;
  }
}

/// Immutable snapshot of the user's curated map interests.
class MapInterestPreferences {
  const MapInterestPreferences({
    required this.selectedInterests,
    required this.hasCompletedOnboarding,
  });

  factory MapInterestPreferences.allEnabled({
    bool hasCompletedOnboarding = false,
  }) {
    return MapInterestPreferences(
      selectedInterests: MapInterest.values.toSet(),
      hasCompletedOnboarding: hasCompletedOnboarding,
    );
  }

  final Set<MapInterest> selectedInterests;
  final bool hasCompletedOnboarding;

  bool get showIncidents =>
      selectedInterests.contains(MapInterest.mugshotsArrests);
  bool get showCameras => selectedInterests.contains(MapInterest.cameraRadar);
  bool get showMemorials =>
      selectedInterests.contains(MapInterest.hipHopMemorials);
  bool get showCreatorPins =>
      selectedInterests.contains(MapInterest.creatorPins);
  bool get showLivePins =>
      selectedInterests.contains(MapInterest.livePinsCommunity);
  bool get showTerritories =>
      selectedInterests.contains(MapInterest.historicalNeighborhoods);

  MapInterestPreferences copyWith({
    Set<MapInterest>? selectedInterests,
    bool? hasCompletedOnboarding,
  }) {
    return MapInterestPreferences(
      selectedInterests: selectedInterests ?? this.selectedInterests,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
    );
  }
}

/// Storage abstraction for persisting curated map interests locally.
abstract class InterestStorage {
  /// Returns persisted preferences, or `null` if local storage is unavailable
  /// (e.g., headless tests where Hive was not initialized).
  Future<MapInterestPreferences?> load();

  Future<void> save(MapInterestPreferences preferences);
}
