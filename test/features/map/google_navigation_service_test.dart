import 'dart:convert';

import 'package:crime_maps/features/map/data/google_navigation_service.dart';
import 'package:crime_maps/features/map/domain/navigation_route_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('GoogleNavigationService', () {
    test('decodePolyline decodes standard Google encoded polyline accurately',
        () {
      // Classic Google Polyline reference example:
      // (38.5, -120.2), (40.7, -120.95), (43.252, -126.453)
      const encoded = '_p~iF~ps|U_ulLnnqC_mqNvxq`@';
      final points = GoogleNavigationService.decodePolyline(encoded);

      expect(points.length, equals(3));
      expect(points[0].latitude, closeTo(38.5, 0.0001));
      expect(points[0].longitude, closeTo(-120.2, 0.0001));
      expect(points[1].latitude, closeTo(40.7, 0.0001));
      expect(points[1].longitude, closeTo(-120.95, 0.0001));
      expect(points[2].latitude, closeTo(43.252, 0.0001));
      expect(points[2].longitude, closeTo(-126.453, 0.0001));

      expect(GoogleNavigationService.decodePolyline(''), isEmpty);
    });

    test('parses Google Routes API v2 response into NavigationRoute', () async {
      final mockClient = MockClient((http.Request request) async {
        expect(
          request.url.toString(),
          equals('https://routes.googleapis.com/directions/v2:computeRoutes'),
        );
        expect(request.headers['X-Goog-Api-Key'], equals('test-key-value'));

        return http.Response(
          jsonEncode(<String, Object?>{
            'routes': <Object?>[
              <String, Object?>{
                'distanceMeters': 4828,
                'duration': '540s',
                'description': 'I-40 E',
                'polyline': <String, Object?>{
                  'encodedPolyline': '_p~iF~ps|U_ulLnnqC_mqNvxq`@',
                },
                'legs': <Object?>[
                  <String, Object?>{
                    'steps': <Object?>[
                      <String, Object?>{
                        'distanceMeters': 2400,
                        'staticDuration': '240s',
                        'navigationInstruction': <String, Object?>{
                          'maneuver': 'TURN_RIGHT',
                          'instructions': 'Turn right onto N Robinson Ave',
                        },
                        'startLocation': <String, Object?>{
                          'latLng': <String, double>{
                            'latitude': 35.4676,
                            'longitude': -97.5164,
                          },
                        },
                        'endLocation': <String, Object?>{
                          'latLng': <String, double>{
                            'latitude': 35.4750,
                            'longitude': -97.5164,
                          },
                        },
                      },
                      <String, Object?>{
                        'distanceMeters': 2428,
                        'staticDuration': '300s',
                        'navigationInstruction': <String, Object?>{
                          'maneuver': 'ARRIVE',
                          'instructions': 'Destination will be on the left',
                        },
                        'startLocation': <String, Object?>{
                          'latLng': <String, double>{
                            'latitude': 35.4750,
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
      });

      final service = GoogleNavigationService(
        httpClient: mockClient,
        apiKeyOverride: 'test-key-value',
      );

      final route = await service.computeRoute(
        origin: const GeoPoint(latitude: 35.4676, longitude: -97.5164),
        destination: const GeoPoint(latitude: 35.4850, longitude: -97.5200),
        destinationLabel: 'Oklahoma City Landmark',
        destinationAddress: '201 N Robinson Ave, Oklahoma City, OK',
      );

      expect(route.providerSource, equals('routes_v2'));
      expect(route.isFallbackEstimate, isFalse);
      expect(route.totalDistanceMeters, equals(4828));
      expect(route.totalDurationSeconds, equals(540));
      expect(route.polylinePoints.length, equals(3));
      expect(route.steps.length, equals(2));
      expect(route.steps.first.maneuver, equals('TURN_RIGHT'));
      expect(
        route.steps.first.instruction,
        equals('Turn right onto N Robinson Ave'),
      );
    });

    test('falls back to Directions API if Routes API v2 returns 403', () async {
      final mockClient = MockClient((http.Request request) async {
        if (request.url.host == 'routes.googleapis.com') {
          return http.Response('{"error":{"code":403}}', 403);
        }
        return http.Response(
          jsonEncode(<String, Object?>{
            'status': 'OK',
            'routes': <Object?>[
              <String, Object?>{
                'summary': 'Peachtree St NE',
                'overview_polyline': <String, String>{
                  'points': '_p~iF~ps|U_ulLnnqC',
                },
                'legs': <Object?>[
                  <String, Object?>{
                    'distance': <String, int>{'value': 3200},
                    'duration': <String, int>{'value': 420},
                    'end_address': '254 Trinity Ave SW, Atlanta, GA',
                    'steps': <Object?>[
                      <String, Object?>{
                        'html_instructions':
                            'Turn <b>left</b> onto <b>Trinity Ave SW</b>',
                        'maneuver': 'turn-left',
                        'distance': <String, int>{'value': 3200},
                        'duration': <String, int>{'value': 420},
                        'start_location': <String, double>{
                          'lat': 33.7756,
                          'lng': -84.3963,
                        },
                        'end_location': <String, double>{
                          'lat': 33.7510,
                          'lng': -84.3959,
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
      });

      final service = GoogleNavigationService(
        httpClient: mockClient,
        apiKeyOverride: 'test-key-value',
      );

      final route = await service.computeRoute(
        origin: const GeoPoint(latitude: 33.7756, longitude: -84.3963),
        destination: const GeoPoint(latitude: 33.7510, longitude: -84.3959),
        destinationLabel: 'Trinity Ave',
      );

      expect(route.providerSource, equals('directions_v1'));
      expect(route.isFallbackEstimate, isFalse);
      expect(route.steps.first.maneuver, equals('TURN_LEFT'));
      expect(
        route.steps.first.instruction,
        equals('Turn left onto Trinity Ave SW'),
      );
    });

    test(
        'falls back cleanly to Haversine ETA & interpolated polyline when offline or key missing',
        () async {
      final service = GoogleNavigationService(
        apiKeyOverride: '',
      );

      final route = await service.computeRoute(
        origin: const GeoPoint(latitude: 35.4676, longitude: -97.5164),
        destination: const GeoPoint(latitude: 35.5000, longitude: -97.5164),
        destinationLabel: 'North OKC',
      );

      expect(route.isFallbackEstimate, isTrue);
      expect(route.providerSource, equals('haversine_fallback'));
      expect(route.totalDistanceMeters, greaterThan(3000));
      expect(route.totalDurationSeconds, greaterThanOrEqualTo(60));
      expect(route.polylinePoints.length, greaterThanOrEqualTo(2));
      expect(route.steps.length, equals(2));
      expect(route.steps.first.instruction, contains('north'));
    });

    test('geocodeAddress parses direct coordinates and Google Geocoding JSON',
        () async {
      final mockClient = MockClient((http.Request request) async {
        return http.Response(
          jsonEncode(<String, Object?>{
            'status': 'OK',
            'results': <Object?>[
              <String, Object?>{
                'formatted_address': '200 N Walker Ave, Oklahoma City, OK 73102',
                'geometry': <String, Object?>{
                  'location': <String, double>{
                    'lat': 35.4689,
                    'lng': -97.5211,
                  },
                },
              },
            ],
          }),
          200,
        );
      });

      final service = GoogleNavigationService(
        httpClient: mockClient,
        apiKeyOverride: 'test-key-value',
      );

      final coordPlace = await service.geocodeAddress('35.4676, -97.5164');
      expect(coordPlace, isNotNull);
      expect(coordPlace!.location.latitude, closeTo(35.4676, 0.0001));

      final addressPlace =
          await service.geocodeAddress('200 N Walker Ave, Oklahoma City');
      expect(addressPlace, isNotNull);
      expect(addressPlace!.location.latitude, closeTo(35.4689, 0.0001));
      expect(addressPlace.formattedAddress, contains('Oklahoma City'));
    });

    test('buildExternalGoogleMapsUri builds compliant driving directions URL',
        () {
      final uri = GoogleNavigationService.buildExternalGoogleMapsUri(
        destinationLat: 35.4676,
        destinationLng: -97.5164,
        originLat: 35.4800,
        originLng: -97.5100,
      );

      expect(uri.host, equals('www.google.com'));
      expect(uri.path, equals('/maps/dir/'));
      expect(uri.queryParameters['api'], equals('1'));
      expect(uri.queryParameters['destination'], equals('35.4676,-97.5164'));
      expect(uri.queryParameters['origin'], equals('35.48,-97.51'));
      expect(uri.queryParameters['travelmode'], equals('driving'));
    });
  });
}
