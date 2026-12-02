import 'dart:io';

import 'package:crime_maps/core/theme/app_theme.dart';
import 'package:crime_maps/features/memorials/data/curated_memorial_repository.dart';
import 'package:crime_maps/features/memorials/domain/memorial_model.dart';
import 'package:crime_maps/features/memorials/presentation/memorials_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Coast-to-Coast Hip-Hop Memorials', () {
    test('CuratedMemorialRepository covers all 4 U.S. regions and filters cleanly',
        () async {
      final repo = CuratedMemorialRepository();
      final all = await repo.fetchMemorials();
      expect(all.length, greaterThanOrEqualTo(14));

      for (final region in MemorialRegion.values) {
        final byRegion = await repo.fetchMemorials(region: region);
        expect(byRegion, isNotEmpty);
        expect(byRegion.every((HipHopMemorial m) => m.region == region), isTrue);
      }

      final nipsey = await repo.fetchMemorials(searchQuery: 'Slauson');
      expect(nipsey, hasLength(1));
      expect(nipsey.first.artistName, contains('Nipsey Hussle'));

      // Every memorial entry must bundle a verified legal free photo and credit
      for (final memorial in all) {
        expect(memorial.artistPhotoAsset, isNotNull);
        expect(memorial.artistPhotoAsset, startsWith('assets/memorials/'));
        expect(File(memorial.artistPhotoAsset!).existsSync(), isTrue);
        expect(memorial.artistPhotoCredit.trim(), isNotEmpty);
      }
    });

    testWidgets(
      'MemorialsScreen renders coast-to-coast cards, region filters, Jump to Map, and Pro 3D gate',
      (WidgetTester tester) async {
        HipHopMemorial? jumpedMemorial;
        bool upgradeCalled = false;

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: MemorialsScreen(
                onJumpToMap: (HipHopMemorial m) => jumpedMemorial = m,
                onUpgradeToPro: () => upgradeCalled = true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Hip-Hop Memorials'), findsOneWidget);
        expect(find.text('Tupac Shakur (2Pac)'), findsOneWidget);
        expect(
          find.text('E Flamingo Rd & Koval Ln, Las Vegas, NV 89109'),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('memorial_portrait_mem-tupac-vegas')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('memorial_copy_addr_mem-tupac-vegas')),
          findsOneWidget,
        );

        // Tap portrait -> opens full artist photo + license credit dialog
        await tester.tap(
          find.byKey(const Key('memorial_portrait_mem-tupac-vegas')),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Portrait: Public Domain • Wikimedia Commons'),
          findsOneWidget,
        );
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();

        // Scroll down slightly so action buttons are inside the 800x600 test viewport
        final jumpBtn = find.byKey(const Key('memorial_jump_map_mem-tupac-vegas'));
        await tester.scrollUntilVisible(
          jumpBtn,
          120,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.pumpAndSettle();
        await tester.tap(jumpBtn);
        await tester.pumpAndSettle();
        expect(jumpedMemorial?.id, equals('mem-tupac-vegas'));

        // Tap Pro-gated 3D button on Free tier -> triggers upgrade callback
        final btn3d = find.byKey(const Key('memorial_3d_btn_mem-tupac-vegas'));
        await tester.ensureVisible(btn3d);
        await tester.pumpAndSettle();
        await tester.tap(btn3d);
        await tester.pumpAndSettle();
        expect(upgradeCalled, isTrue);

        // Filter to South region -> shows Takeoff & Atlanta/Memphis memorials
        await tester.tap(find.byKey(const Key('memorial_region_south')));
        await tester.pumpAndSettle();
        expect(find.text('Takeoff (Migos)'), findsOneWidget);
        expect(find.text('Tupac Shakur (2Pac)'), findsNothing);
      },
    );
  });
}
