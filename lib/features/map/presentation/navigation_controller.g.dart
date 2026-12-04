// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'navigation_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$googleNavigationServiceHash() =>
    r'75bde0412f21ba768981ad4f4dc3479949715d8e';

/// Provides the shared [GoogleNavigationService] with automatic HTTP client
/// disposal.
///
/// Copied from [googleNavigationService].
@ProviderFor(googleNavigationService)
final googleNavigationServiceProvider =
    Provider<GoogleNavigationService>.internal(
      googleNavigationService,
      name: r'googleNavigationServiceProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$googleNavigationServiceHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef GoogleNavigationServiceRef = ProviderRef<GoogleNavigationService>;
String _$navigationControllerHash() =>
    r'0b093c9fdc647fa61bb572f0663e6318ddb2334f';

/// Manages active turn-by-turn route preview, live car-navigation step
/// progression, proximity-based auto-advancing, and external Google Maps
/// handoff URIs.
///
/// Copied from [NavigationController].
@ProviderFor(NavigationController)
final navigationControllerProvider =
    NotifierProvider<NavigationController, NavigationState>.internal(
      NavigationController.new,
      name: r'navigationControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$navigationControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$NavigationController = Notifier<NavigationState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
