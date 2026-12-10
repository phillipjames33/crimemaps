import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/hive_interest_storage.dart';
import '../domain/map_interest.dart';
import 'map_controller.dart';

part 'interest_preferences_controller.g.dart';

/// State exposed by [InterestPreferencesController].
class InterestPreferencesState {
  const InterestPreferencesState({
    required this.selectedInterests,
    required this.hasCompletedOnboarding,
    required this.shouldPromptFirstLaunch,
    required this.isHydrated,
  });

  factory InterestPreferencesState.initial() {
    return InterestPreferencesState(
      selectedInterests: MapInterest.values.toSet(),
      hasCompletedOnboarding: false,
      shouldPromptFirstLaunch: false,
      isHydrated: false,
    );
  }

  final Set<MapInterest> selectedInterests;
  final bool hasCompletedOnboarding;
  final bool shouldPromptFirstLaunch;
  final bool isHydrated;

  InterestPreferencesState copyWith({
    Set<MapInterest>? selectedInterests,
    bool? hasCompletedOnboarding,
    bool? shouldPromptFirstLaunch,
    bool? isHydrated,
  }) {
    return InterestPreferencesState(
      selectedInterests: selectedInterests ?? this.selectedInterests,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      shouldPromptFirstLaunch:
          shouldPromptFirstLaunch ?? this.shouldPromptFirstLaunch,
      isHydrated: isHydrated ?? this.isHydrated,
    );
  }
}

/// Injectable local storage provider for curated map interests (Hive CE by
/// default; override in tests with an in-memory implementation).
@Riverpod(keepAlive: true)
InterestStorage interestStorage(Ref ref) {
  return const HiveInterestStorage();
}

/// Manages first-launch Interest Onboarding and "Customize My Map" preferences.
@Riverpod(keepAlive: true)
class InterestPreferencesController extends _$InterestPreferencesController {
  bool _disposed = false;

  @override
  InterestPreferencesState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    unawaited(_hydrate());
    return InterestPreferencesState.initial();
  }

  Future<void> _hydrate() async {
    final storage = ref.read(interestStorageProvider);
    final loaded = await storage.load();
    if (_disposed) return;

    if (loaded == null) {
      // Storage unavailable (e.g., headless test without Hive init): stay
      // unobtrusive with all layers enabled and no blocking modal.
      state = state.copyWith(
        selectedInterests: MapInterest.values.toSet(),
        hasCompletedOnboarding: true,
        shouldPromptFirstLaunch: false,
        isHydrated: true,
      );
      return;
    }

    if (loaded.hasCompletedOnboarding) {
      state = state.copyWith(
        selectedInterests: Set<MapInterest>.of(loaded.selectedInterests),
        hasCompletedOnboarding: true,
        shouldPromptFirstLaunch: false,
        isHydrated: true,
      );
      _applyToMap(loaded);
    } else {
      state = state.copyWith(
        selectedInterests: Set<MapInterest>.of(loaded.selectedInterests),
        hasCompletedOnboarding: false,
        shouldPromptFirstLaunch: true,
        isHydrated: true,
      );
    }
  }

  void _applyToMap(MapInterestPreferences prefs) {
    ref.read(mapControllerProvider.notifier).applyInterestSelections(
          showIncidents: prefs.showIncidents,
          showCameras: prefs.showCameras,
          showMemorials: prefs.showMemorials,
          showCreatorPins: prefs.showCreatorPins,
          showLivePins: prefs.showLivePins,
          showTerritories: prefs.showTerritories,
        );
  }

  /// Marks the automatic first-launch prompt as consumed so it does not open
  /// twice during the same session.
  void markPromptShown() {
    if (!state.shouldPromptFirstLaunch) return;
    state = state.copyWith(shouldPromptFirstLaunch: false);
  }

  /// Saves curated [selected] interests locally and immediately updates
  /// [MapController] layer visibility.
  Future<void> saveInterests(Set<MapInterest> selected) async {
    final normalized = Set<MapInterest>.of(selected);
    final prefs = MapInterestPreferences(
      selectedInterests: normalized,
      hasCompletedOnboarding: true,
    );

    state = state.copyWith(
      selectedInterests: normalized,
      hasCompletedOnboarding: true,
      shouldPromptFirstLaunch: false,
      isHydrated: true,
    );
    _applyToMap(prefs);
    await ref.read(interestStorageProvider).save(prefs);
  }

  /// Dismisses first-launch onboarding while keeping current selections.
  Future<void> dismissOnboarding() async {
    await saveInterests(state.selectedInterests);
  }
}
