import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:crime_maps/core/config/compliance_constants.dart';
import 'package:crime_maps/core/geo/location_service.dart';
import 'package:crime_maps/core/mock/seed_data.dart';
import 'package:crime_maps/core/theme/app_theme.dart';
import 'package:crime_maps/features/incidents/domain/incident_model.dart';
import 'package:crime_maps/features/incidents/presentation/widgets/incident_detail_sheet.dart';
import 'package:crime_maps/features/map/data/google_navigation_service.dart';
import 'package:crime_maps/features/map/domain/navigation_route_model.dart';
import 'package:crime_maps/features/map/presentation/crime_map_screen.dart';
import 'package:crime_maps/features/map/presentation/navigation_controller.dart';
import 'package:crime_maps/features/map/presentation/widgets/free_navigation_choice_sheet.dart';
import 'package:crime_maps/features/map/presentation/widgets/free_street_view_location_card.dart';
import 'package:crime_maps/features/memorials/domain/memorial_model.dart';
import 'package:crime_maps/features/memorials/presentation/widgets/memorial_detail_sheet.dart';
import 'package:crime_maps/features/monetization/domain/subscription_tier.dart';
import 'package:crime_maps/features/monetization/presentation/monetization_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _FixedMonetizationController extends MonetizationController {
  _FixedMonetizationController({required this.isPro});

  final bool isPro;

  @override
  Future<EntitlementState> build() async => EntitlementState(
        isPro: isPro,
        activePlan: isPro ? SubscriptionPlan.proMonthly : SubscriptionPlan.free,
      );
}

class _StaticLocationGateway implements LocationGateway {
  @override
  Future<UserLocationFix> getCurrentLocation() async => const UserLocationFix(
        latitude: 33.7756,
        longitude: -84.3963,
      );

  @override
  Stream<UserLocationFix> watchLocation() => const Stream.empty();
}

http.Response _buildMockRoutesV2Response() {
  return http.Response(
    jsonEncode(<String, Object?>{
      'routes': <Object?>[
        <String, Object?>{
          'distanceMeters': 3200,
          'duration': '360s',
          'description': 'I-40 E',
          'polyline': <String, Object?>{
            'encodedPolyline': '_p~iF~ps|U_ulLnnqC_mqNvxq`@',
          },
          'legs': <Object?>[
            <String, Object?>{
              'steps': <Object?>[
                <String, Object?>{
                  'distanceMeters': 3200,
                  'staticDuration': '360s',
                  'navigationInstruction': <String, Object?>{
                    'maneuver': 'STRAIGHT',
                    'instructions': 'Head north toward destination',
                  },
                  'startLocation': <String, Object?>{
                    'latLng': <String, double>{
                      'latitude': 35.4676,
                      'longitude': -97.5164,
                    },
                  },
                  'endLocation': <String, Object?>{
                    'latLng': <String, double>{
                      'latitude': 35.4850,
                      'longitude': -97.5200,
                    },
                  },
                },
              ],
            },
          ],
        },
      ],
    }),
    200,
  );
}

void main() {
  const paidStreetViewUrl =
      'https://maps.googleapis.com/maps/api/streetview?size=640x320&location=33.7756,-84.3963&fov=85&pitch=5&key=test_key';

  const sampleMemorial = HipHopMemorial(
    id: 'mem-cost-guard-test',
    artistName: 'Tupac Shakur (2Pac)',
    subtitle: 'Las Vegas Strip Corridor • Sept 7 / Sept 13, 1996',
    dateLabel: 'Sep 13, 1996',
    cityName: 'Las Vegas',
    citySlug: 'las_vegas',
    stateCode: 'NV',
    region: MemorialRegion.westCoast,
    landmarkName: 'E Flamingo Rd & Koval Ln Intersection',
    address: 'E Flamingo Rd & Koval Ln, Las Vegas, NV 89109',
    latitude: 36.1147,
    longitude: -115.1636,
    summary: 'Verified historical public landmark.',
    sourceCitation: 'Public Archives',
    customPhotoUrl: paidStreetViewUrl,
  );

  group('Street View Static API Pro-gating (\$7/1k COGS guard)', () {
    test('resolveStreetViewUrl strips paid Street View URL for free users and preserves for Pro', () {
      expect(
        FreeStreetViewLocationCard.isPaidStreetViewUrl(paidStreetViewUrl),
        isTrue,
      );
      expect(
        FreeStreetViewLocationCard.isPaidStreetViewUrl(
          'https://example.com/custom-landmark.jpg',
        ),
        isFalse,
      );

      // Free users NEVER get a paid Street View Static API URL
      expect(
        FreeStreetViewLocationCard.resolveStreetViewUrl(
          isPro: false,
          latitude: 33.7756,
          longitude: -84.3963,
          explicitUrl: paidStreetViewUrl,
        ),
        isNull,
      );

      // Non-paid custom URLs remain allowed for free users
      expect(
        FreeStreetViewLocationCard.resolveStreetViewUrl(
          isPro: false,
          latitude: 33.7756,
          longitude: -84.3963,
          explicitUrl: 'https://example.com/custom-landmark.jpg',
        ),
        equals('https://example.com/custom-landmark.jpg'),
      );

      // Pro users receive the Street View Static API URL
      expect(
        FreeStreetViewLocationCard.resolveStreetViewUrl(
          isPro: true,
          latitude: 33.7756,
          longitude: -84.3963,
          explicitUrl: paidStreetViewUrl,
        ),
        equals(paidStreetViewUrl),
      );
    });

    testWidgets(
        'IncidentDetailSheet blocks paid Street View image for free users while keeping AllegedOffenderCard & Free Record Removal intact',
        (WidgetTester tester) async {
      final baseIncident = SeedData.buildSeedIncidents().firstWhere(
        (Incident i) => i.allegedOffender != null,
      );
      final incidentWithStreetView =
          baseIncident.copyWith(streetViewUrl: paidStreetViewUrl);
      var upgradeTapped = false;
      var removalTapped = false;

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            monetizationControllerProvider.overrideWith(
              () => _FixedMonetizationController(isPro: false),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: IncidentDetailSheet(
                incident: incidentWithStreetView,
                onUpgradeToPro: () => upgradeTapped = true,
                onRequestRemoval: (_) => removalTapped = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Zero paid Street View Static API image widget rendered for free users
      expect(
        find.byKey(const Key('incident_pro_street_view_image')),
        findsNothing,
      );
      expect(find.byType(CachedNetworkImage), findsNothing);

      // Free dark car-nav location header card rendered instead
      expect(
        find.byKey(const Key('incident_free_street_view_card')),
        findsOneWidget,
      );
      expect(
        find.text('Open in Google Street View (Free)'),
        findsOneWidget,
      );
      expect(
        find.text('Pro: In-App Street View & 3D Flyover'),
        findsOneWidget,
      );

      // Gold Pro badge triggers paywall callback
      final proBadge = find.byKey(const Key('incident_street_view_pro_badge'));
      await tester.ensureVisible(proBadge);
      await tester.tap(proBadge);
      await tester.pumpAndSettle();
      expect(upgradeTapped, isTrue);

      // AllegedOffenderCard, Presumed Innocent disclaimer & 100% Free Record Removal remain free
      expect(
        find.text(ComplianceConstants.presumedInnocentDisclaimer),
        findsOneWidget,
      );
      final removalBtn = find.text('Request Record Removal / Expungement');
      await tester.ensureVisible(removalBtn);
      await tester.tap(removalBtn);
      await tester.pumpAndSettle();
      expect(removalTapped, isTrue);
    });

    testWidgets(
        'IncidentDetailSheet loads paid Street View Static image for Pro users',
        (WidgetTester tester) async {
      final incidentWithStreetView = SeedData.buildSeedIncidents()
          .first
          .copyWith(streetViewUrl: paidStreetViewUrl);

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            monetizationControllerProvider.overrideWith(
              () => _FixedMonetizationController(isPro: true),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: IncidentDetailSheet(incident: incidentWithStreetView),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        find.byKey(const Key('incident_pro_street_view_image')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('incident_free_street_view_card')),
        findsNothing,
      );
    });

    testWidgets(
        'MemorialDetailSheet blocks paid Street View Static URL for free users and enables it for Pro users',
        (WidgetTester tester) async {
      var upgradeTapped = false;

      // 1. Free user
      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            monetizationControllerProvider.overrideWith(
              () => _FixedMonetizationController(isPro: false),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: MemorialDetailSheet(
                memorial: sampleMemorial,
                onUpgradeToPro: () => upgradeTapped = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(Key('memorial_pro_street_view_${sampleMemorial.id}')),
        findsNothing,
      );
      expect(find.byType(CachedNetworkImage), findsNothing);
      expect(
        find.byKey(Key('memorial_free_street_view_card_${sampleMemorial.id}')),
        findsOneWidget,
      );
      expect(
        find.text('Open in Google Street View (Free)'),
        findsOneWidget,
      );

      final proBadge = find.byKey(
        Key('memorial_street_view_pro_badge_${sampleMemorial.id}'),
      );
      await tester.ensureVisible(proBadge);
      await tester.tap(proBadge);
      await tester.pumpAndSettle();
      expect(upgradeTapped, isTrue);

      // 2. Pro user (fresh ProviderScope key so Riverpod mounts a new container)
      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey<String>('memorial_pro_scope'),
          overrides: <Override>[
            monetizationControllerProvider.overrideWith(
              () => _FixedMonetizationController(isPro: true),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Scaffold(
              body: MemorialDetailSheet(memorial: sampleMemorial),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        find.byKey(Key('memorial_pro_street_view_${sampleMemorial.id}')),
        findsOneWidget,
      );
      expect(
        find.byKey(Key('memorial_free_street_view_card_${sampleMemorial.id}')),
        findsNothing,
      );
    });
  });

  group('Routes API v2 Pro-gating (\$10/1k COGS guard)', () {
    test(
        'GoogleNavigationService.computeRoute makes ZERO HTTP calls when allowPaidRouting is false',
        () async {
      var httpCallCount = 0;
      final spyClient = MockClient((http.Request request) async {
        httpCallCount++;
        return _buildMockRoutesV2Response();
      });

      final service = GoogleNavigationService(
        httpClient: spyClient,
        apiKeyOverride: 'valid-test-key',
      );

      final route = await service.computeRoute(
        origin: const GeoPoint(latitude: 35.4676, longitude: -97.5164),
        destination: const GeoPoint(latitude: 35.4850, longitude: -97.5200),
        destinationLabel: 'Midtown OKC',
        allowPaidRouting: false,
      );

      expect(httpCallCount, equals(0));
      expect(route.isFallbackEstimate, isTrue);
      expect(route.providerSource, equals('haversine_fallback'));
    });

    test(
        'NavigationController.previewRoute blocks paid Routes API v2 for free users and invokes it for Pro users',
        () async {
      // Free tier: zero paid routing network calls
      var freeHttpCalls = 0;
      final freeContainer = ProviderContainer(
        overrides: <Override>[
          monetizationControllerProvider.overrideWith(
            () => _FixedMonetizationController(isPro: false),
          ),
          googleNavigationServiceProvider.overrideWithValue(
            GoogleNavigationService(
              httpClient: MockClient((http.Request request) async {
                freeHttpCalls++;
                return _buildMockRoutesV2Response();
              }),
              apiKeyOverride: 'valid-test-key',
            ),
          ),
        ],
      );
      addTearDown(freeContainer.dispose);

      final freeRoute = await freeContainer
          .read(navigationControllerProvider.notifier)
          .previewRoute(
            origin: const GeoPoint(latitude: 35.4676, longitude: -97.5164),
            destination: const GeoPoint(latitude: 35.4850, longitude: -97.5200),
            destinationLabel: 'Midtown OKC',
          );

      expect(freeHttpCalls, equals(0));
      expect(freeRoute?.providerSource, equals('haversine_fallback'));

      // Pro tier: invokes paid Routes API v2
      var proRoutesV2Calls = 0;
      final proContainer = ProviderContainer(
        overrides: <Override>[
          monetizationControllerProvider.overrideWith(
            () => _FixedMonetizationController(isPro: true),
          ),
          googleNavigationServiceProvider.overrideWithValue(
            GoogleNavigationService(
              httpClient: MockClient((http.Request request) async {
                if (request.url.toString() ==
                    'https://routes.googleapis.com/directions/v2:computeRoutes') {
                  proRoutesV2Calls++;
                }
                return _buildMockRoutesV2Response();
              }),
              apiKeyOverride: 'valid-test-key',
            ),
          ),
        ],
      );
      addTearDown(proContainer.dispose);

      final proRoute = await proContainer
          .read(navigationControllerProvider.notifier)
          .previewRoute(
            origin: const GeoPoint(latitude: 35.4676, longitude: -97.5164),
            destination: const GeoPoint(latitude: 35.4850, longitude: -97.5200),
            destinationLabel: 'Midtown OKC',
          );

      expect(proRoutesV2Calls, equals(1));
      expect(proRoute?.providerSource, equals('routes_v2'));
      expect(proRoute?.isFallbackEstimate, isFalse);
    });

    testWidgets(
        'FreeNavigationChoiceSheet launches free Google Maps URI and routes Pro CTA to paywall',
        (WidgetTester tester) async {
      Uri? launchedUri;
      var proUpgraded = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: FreeNavigationChoiceSheet(
              destinationLabel: 'Bricktown OKC',
              destinationAddress: '100 E Sheridan Ave, Oklahoma City, OK',
              destinationLat: 35.4659,
              destinationLng: -97.5110,
              originLat: 35.4676,
              originLng: -97.5164,
              onLaunchExternalMaps: (Uri uri) async {
                launchedUri = uri;
                return true;
              },
              onUpgradeToPro: () => proUpgraded = true,
            ),
          ),
        ),
      );

      expect(
        find.text('Open Free Turn-by-Turn in Google Maps (\$0)'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Unlock In-App 3D Car-Nav & Traffic Routing (Crime Maps Pro)',
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('free_nav_google_maps_button')));
      await tester.pumpAndSettle();

      expect(launchedUri, isNotNull);
      expect(launchedUri!.host, equals('www.google.com'));
      expect(launchedUri!.path, equals('/maps/dir/'));
      expect(
        launchedUri!.queryParameters['destination'],
        equals('35.4659,-97.511'),
      );

      await tester.tap(find.byKey(const Key('free_nav_pro_upgrade_button')));
      await tester.pumpAndSettle();
      expect(proUpgraded, isTrue);
    });

    testWidgets(
        'CrimeMapScreen search Navigate opens FreeNavigationChoiceSheet for free users with ZERO Routes API v2 calls',
        (WidgetTester tester) async {
      var routesApiCalls = 0;
      var paywallOpened = false;

      final container = ProviderContainer(
        overrides: <Override>[
          locationGatewayProvider.overrideWithValue(_StaticLocationGateway()),
          monetizationControllerProvider.overrideWith(
            () => _FixedMonetizationController(isPro: false),
          ),
          googleNavigationServiceProvider.overrideWithValue(
            GoogleNavigationService(
              httpClient: MockClient((http.Request request) async {
                routesApiCalls++;
                return _buildMockRoutesV2Response();
              }),
              apiKeyOverride: 'valid-test-key',
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: CrimeMapScreen(
              onUpgradeToPro: () => paywallOpened = true,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Enter a city preset and tap Navigate in the search bar
      await tester.enterText(
        find.byKey(const Key('map_search_field')),
        'Oklahoma City',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('map_search_navigate_button')));
      await tester.pumpAndSettle();

      // Zero paid Routes API v2 calls; choice sheet is displayed instead
      expect(routesApiCalls, equals(0));
      expect(
        container.read(navigationControllerProvider).status,
        equals(NavigationStatus.idle),
      );
      expect(
        find.byKey(const Key('free_navigation_choice_sheet')),
        findsOneWidget,
      );
      expect(
        find.text('Open Free Turn-by-Turn in Google Maps (\$0)'),
        findsOneWidget,
      );

      // Tapping Pro Upgrade CTA routes to paywall
      await tester.tap(find.byKey(const Key('free_nav_pro_upgrade_button')));
      await tester.pumpAndSettle();
      expect(paywallOpened, isTrue);
    });

    testWidgets(
        'CrimeMapScreen search Navigate invokes Routes API v2 for Pro users seamlessly',
        (WidgetTester tester) async {
      var routesApiCalls = 0;

      final container = ProviderContainer(
        overrides: <Override>[
          locationGatewayProvider.overrideWithValue(_StaticLocationGateway()),
          monetizationControllerProvider.overrideWith(
            () => _FixedMonetizationController(isPro: true),
          ),
          googleNavigationServiceProvider.overrideWithValue(
            GoogleNavigationService(
              httpClient: MockClient((http.Request request) async {
                if (request.url.toString() ==
                    'https://routes.googleapis.com/directions/v2:computeRoutes') {
                  routesApiCalls++;
                }
                return _buildMockRoutesV2Response();
              }),
              apiKeyOverride: 'valid-test-key',
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const CrimeMapScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.enterText(
        find.byKey(const Key('map_search_field')),
        'Oklahoma City',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('map_search_navigate_button')));
      await tester.pumpAndSettle();

      expect(routesApiCalls, equals(1));
      expect(
        find.byKey(const Key('free_navigation_choice_sheet')),
        findsNothing,
      );
      final navState = container.read(navigationControllerProvider);
      expect(navState.status, equals(NavigationStatus.preview));
      expect(navState.route?.providerSource, equals('routes_v2'));
    });

    testWidgets(
        'Standalone IncidentDetailSheet Navigate button opens FreeNavigationChoiceSheet for free users',
        (WidgetTester tester) async {
      final incident = SeedData.buildSeedIncidents().first;
      var paywallOpened = false;

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            monetizationControllerProvider.overrideWith(
              () => _FixedMonetizationController(isPro: false),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: IncidentDetailSheet(
                incident: incident,
                onUpgradeToPro: () => paywallOpened = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final navBtn = find.byKey(const Key('incident_navigate_button'));
      await tester.ensureVisible(navBtn);
      await tester.tap(navBtn);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('free_navigation_choice_sheet')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('free_nav_pro_upgrade_button')));
      await tester.pumpAndSettle();
      expect(paywallOpened, isTrue);
    });
  });
}
