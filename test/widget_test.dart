import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:crime_maps/app.dart';
import 'package:crime_maps/core/config/compliance_constants.dart';
import 'package:crime_maps/core/geo/location_service.dart';
import 'package:crime_maps/features/geo_radio/presentation/widgets/persistent_mini_player.dart';
import 'package:crime_maps/features/map/presentation/widgets/map_layer_controls.dart';
import 'package:crime_maps/features/monetization/presentation/ad_service.dart';

class _FakeLocationGateway implements LocationGateway {
  @override
  Future<UserLocationFix> getCurrentLocation() async =>
      UserLocationFix.atlantaDefault;

  @override
  Stream<UserLocationFix> watchLocation() =>
      Stream<UserLocationFix>.value(UserLocationFix.atlantaDefault);
}

void main() {
  testWidgets(
    'CrimeMapsApp opens directly to minimalist full-screen Map with search bar & ☰ drawer',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            locationGatewayProvider.overrideWithValue(_FakeLocationGateway()),
          ],
          child: const CrimeMapsApp(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Opens directly to the full-screen map with a single floating search pill.
      expect(find.byType(GoogleMap), findsOneWidget);
      expect(find.byKey(const Key('map_search_pill')), findsOneWidget);
      expect(find.byKey(const Key('map_nav_menu_button')), findsOneWidget);
      expect(find.byKey(const Key('map_filter_toggle_button')), findsOneWidget);

      // Zero bottom NavigationBar, zero sponsor ad banner, zero floating layer
      // controls overlay, and idle mini-player stays hidden on launch.
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(FreeTierAdBanner), findsNothing);
      expect(find.byType(MapLayerControls), findsNothing);
      expect(
        find.descendant(
          of: find.byType(PersistentMiniPlayer),
          matching: find.byType(Material),
        ),
        findsNothing,
      );

      // Expand Filter Control Panel from the search pill (HipHop tab default).
      await tester.tap(find.byKey(const Key('map_filter_toggle_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map_filter_control_panel')), findsOneWidget);
      expect(find.text('My Area (5 mi)'), findsOneWidget);
      expect(find.text('Memorials'), findsOneWidget);
      expect(find.text('Indie Streams'), findsOneWidget);
      expect(find.text('3D Tilt'), findsOneWidget);

      // Switch to Crime tab to confirm crime-scoped filters (e.g. Mugshots Only).
      await tester.tap(find.byKey(const Key('map_tab_crime')));
      await tester.pumpAndSettle();
      expect(find.text('Mugshots Only'), findsOneWidget);

      // Collapse panel back before opening navigation drawer.
      await tester.tap(find.byKey(const Key('map_filter_toggle_button')));
      await tester.pumpAndSettle();

      // Open upper-left ☰ navigation drawer and verify all destinations +
      // Google Play Non-Government Disclaimer & Data Sources entry.
      await tester.tap(find.byKey(const Key('map_nav_menu_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('crime_maps_nav_drawer')), findsOneWidget);
      expect(find.text('HipHop Maps'), findsOneWidget);
      expect(find.text('Live Crime Map'), findsOneWidget);
      expect(find.text('Hip-Hop Memorials'), findsOneWidget);
      expect(find.text('Indie Stream/Podcast'), findsOneWidget);
      expect(find.text('HipHop Family Tree'), findsOneWidget);

      // Scroll drawer list so lower items & disclaimer tile are built in viewport.
      final drawerList = find.descendant(
        of: find.byKey(const Key('crime_maps_nav_drawer')),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Creator Portal (Upload)'),
        150,
        scrollable: drawerList,
      );
      expect(find.text('Creator Portal (Upload)'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Data Sources & Disclaimer'),
        150,
        scrollable: drawerList,
      );
      await tester.pumpAndSettle();

      expect(find.text('Civic Camera Radar'), findsOneWidget);
      expect(find.text('Crime Maps Pro'), findsOneWidget);
      expect(find.text('Data Sources & Disclaimer'), findsOneWidget);

      // Open the Data Sources & Disclaimer dialog from the drawer.
      final dataSourcesTile =
          find.byKey(const Key('nav_drawer_item_data_sources'));
      await tester.tap(dataSourcesTile);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('data_sources_disclaimer_dialog')),
        findsOneWidget,
      );
      expect(
        find.text(ComplianceConstants.nonGovernmentDisclaimer),
        findsOneWidget,
      );
      expect(find.text('Chicago PD Open Data'), findsOneWidget);
    },
  );
}
