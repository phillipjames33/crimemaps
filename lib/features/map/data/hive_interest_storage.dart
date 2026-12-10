import 'package:hive_ce/hive.dart';

import '../domain/map_interest.dart';

/// Hive CE-backed local persistence for first-launch and custom map interests.
///
/// Falls back gracefully to returning `null` when Hive has not been initialized
/// (such as in headless widget/unit tests).
class HiveInterestStorage implements InterestStorage {
  const HiveInterestStorage({this.boxName = defaultBoxName});

  static const String defaultBoxName = 'user_interests';
  static const String _completedKey = 'has_completed_onboarding';
  static const String _selectedKey = 'selected_interests';

  final String boxName;

  @override
  Future<MapInterestPreferences?> load() async {
    try {
      final Box<dynamic> box = Hive.isBoxOpen(boxName)
          ? Hive.box<dynamic>(boxName)
          : await Hive.openBox<dynamic>(boxName);

      final completed = box.get(_completedKey) == true;
      final dynamic rawSelected = box.get(_selectedKey);
      if (!completed || rawSelected is! List) {
        return MapInterestPreferences.allEnabled(
          hasCompletedOnboarding: completed,
        );
      }

      final parsed = <MapInterest>{};
      for (final item in rawSelected) {
        if (item is String) {
          final interest = MapInterest.fromName(item);
          if (interest != null) parsed.add(interest);
        }
      }

      return MapInterestPreferences(
        selectedInterests: parsed,
        hasCompletedOnboarding: true,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(MapInterestPreferences preferences) async {
    try {
      final Box<dynamic> box = Hive.isBoxOpen(boxName)
          ? Hive.box<dynamic>(boxName)
          : await Hive.openBox<dynamic>(boxName);

      await box.put(_completedKey, preferences.hasCompletedOnboarding);
      await box.put(
        _selectedKey,
        preferences.selectedInterests
            .map((MapInterest interest) => interest.name)
            .toList(growable: false),
      );
    } catch (_) {
      // Non-fatal in headless test environments.
    }
  }
}
