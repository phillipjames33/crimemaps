// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'monetization_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$proPricingOfferHash() => r'2116dd6c6a57199c66bcdbb4cdd9c6da7aa10eea';

/// Live RevenueCat Pro subscription pricing (falls back to Play Console defaults
/// when offline, on Web, or in mock mode).
///
/// Copied from [proPricingOffer].
@ProviderFor(proPricingOffer)
final proPricingOfferProvider =
    AutoDisposeFutureProvider<ProPricingOffer>.internal(
      proPricingOffer,
      name: r'proPricingOfferProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$proPricingOfferHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ProPricingOfferRef = AutoDisposeFutureProviderRef<ProPricingOffer>;
String _$boostPackagesHash() => r'b8609bb52e591283e6ad08d90abdd56bcf73b1ac';

/// Live RevenueCat consumable Artist Boost packages (falls back to Play Console
/// defaults when offline, on Web, or in mock mode).
///
/// Copied from [boostPackages].
@ProviderFor(boostPackages)
final boostPackagesProvider =
    AutoDisposeFutureProvider<List<ArtistBoostPackage>>.internal(
      boostPackages,
      name: r'boostPackagesProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$boostPackagesHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BoostPackagesRef =
    AutoDisposeFutureProviderRef<List<ArtistBoostPackage>>;
String _$monetizationControllerHash() =>
    r'4309450b83901722c754244da1995643e7602acb';

/// See also [MonetizationController].
@ProviderFor(MonetizationController)
final monetizationControllerProvider =
    AsyncNotifierProvider<MonetizationController, EntitlementState>.internal(
      MonetizationController.new,
      name: r'monetizationControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$monetizationControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$MonetizationController = AsyncNotifier<EntitlementState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
