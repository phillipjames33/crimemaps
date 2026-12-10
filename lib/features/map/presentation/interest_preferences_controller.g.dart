// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'interest_preferences_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$interestStorageHash() => r'97b7b85d9f012dbae03a5383cf48a5466ad949cc';

/// Injectable local storage provider for curated map interests (Hive CE by
/// default; override in tests with an in-memory implementation).
///
/// Copied from [interestStorage].
@ProviderFor(interestStorage)
final interestStorageProvider = Provider<InterestStorage>.internal(
  interestStorage,
  name: r'interestStorageProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$interestStorageHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef InterestStorageRef = ProviderRef<InterestStorage>;
String _$interestPreferencesControllerHash() =>
    r'4f1c3f548d094f37df7da4bed6f887486e9741f0';

/// Manages first-launch Interest Onboarding and "Customize My Map" preferences.
///
/// Copied from [InterestPreferencesController].
@ProviderFor(InterestPreferencesController)
final interestPreferencesControllerProvider =
    NotifierProvider<
      InterestPreferencesController,
      InterestPreferencesState
    >.internal(
      InterestPreferencesController.new,
      name: r'interestPreferencesControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$interestPreferencesControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$InterestPreferencesController = Notifier<InterestPreferencesState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
