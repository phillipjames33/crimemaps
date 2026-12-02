// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memorials_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$filteredMemorialsHash() => r'6631d839186095aa8a8586b01d4ba129b1f94814';

/// See also [filteredMemorials].
@ProviderFor(filteredMemorials)
final filteredMemorialsProvider =
    AutoDisposeFutureProvider<List<HipHopMemorial>>.internal(
      filteredMemorials,
      name: r'filteredMemorialsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$filteredMemorialsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FilteredMemorialsRef =
    AutoDisposeFutureProviderRef<List<HipHopMemorial>>;
String _$memorialsFilterControllerHash() =>
    r'5c7d5127aba2511bfa504447ee4a87a302cd988a';

/// See also [MemorialsFilterController].
@ProviderFor(MemorialsFilterController)
final memorialsFilterControllerProvider =
    NotifierProvider<MemorialsFilterController, MemorialsFilterState>.internal(
      MemorialsFilterController.new,
      name: r'memorialsFilterControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$memorialsFilterControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$MemorialsFilterController = Notifier<MemorialsFilterState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
