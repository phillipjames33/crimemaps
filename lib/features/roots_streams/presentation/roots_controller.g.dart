// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'roots_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$rootsRepositoryHash() => r'b6f8cfc5b6724a91325a5c916758e0c3a6296a02';

/// See also [rootsRepository].
@ProviderFor(rootsRepository)
final rootsRepositoryProvider = Provider<RootsRepository>.internal(
  rootsRepository,
  name: r'rootsRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$rootsRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef RootsRepositoryRef = ProviderRef<RootsRepository>;
String _$rootsShareHttpClientHash() =>
    r'5a1e50bd12954d7504c307c9ad7d332d3179f1d8';

/// Optional injectable HTTP client for CAP `/api/roots/trail` sharing calls.
///
/// Copied from [rootsShareHttpClient].
@ProviderFor(rootsShareHttpClient)
final rootsShareHttpClientProvider = Provider<http.Client?>.internal(
  rootsShareHttpClient,
  name: r'rootsShareHttpClientProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$rootsShareHttpClientHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef RootsShareHttpClientRef = ProviderRef<http.Client?>;
String _$rootsPreviewPlaybackHash() =>
    r'1c99715a626e945e1bcff92ebbf6e430b9827772';

/// Manages 30-second Apple iTunes / Deezer preview playback independently of
/// [GeoRadioController] so finishing a preview NEVER advances Indie Radio.
///
/// Copied from [RootsPreviewPlayback].
@ProviderFor(RootsPreviewPlayback)
final rootsPreviewPlaybackProvider =
    NotifierProvider<RootsPreviewPlayback, PreviewPlaybackState>.internal(
      RootsPreviewPlayback.new,
      name: r'rootsPreviewPlaybackProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$rootsPreviewPlaybackHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$RootsPreviewPlayback = Notifier<PreviewPlaybackState>;
String _$rootsControllerHash() => r'aab536a8f88b326b37775305eab2b50fbb09a0bb';

/// See also [RootsController].
@ProviderFor(RootsController)
final rootsControllerProvider =
    NotifierProvider<RootsController, RootsState>.internal(
      RootsController.new,
      name: r'rootsControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$rootsControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$RootsController = Notifier<RootsState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
