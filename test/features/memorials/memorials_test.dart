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
      expect(all.length, greaterThanOrEqualTo(45));

      // All IDs must be unique and all 16 original memorial IDs must remain intact.
      final ids = all.map((HipHopMemorial m) => m.id).toSet();
      expect(ids.length, equals(all.length));
      const originalIds = <String>[
        'mem-tupac-vegas',
        'mem-biggie-la',
        'mem-nipsey-la',
        'mem-popsmoke-la',
        'mem-pnbrock-la',
        'mem-drakeo-la',
        'mem-takeoff-houston',
        'mem-youngdolph-memphis',
        'mem-kingvon-atlanta',
        'mem-bankrollfresh-atlanta',
        'mem-xxxtentacion-fl',
        'mem-mo3-dallas',
        'mem-bigl-nyc',
        'mem-jammasterjay-nyc',
        'mem-proof-detroit',
        'mem-macdre-kc',
      ];
      for (final originalId in originalIds) {
        expect(ids, contains(originalId));
      }

      for (final region in MemorialRegion.values) {
        final byRegion = await repo.fetchMemorials(region: region);
        expect(byRegion, isNotEmpty);
        expect(byRegion.every((HipHopMemorial m) => m.region == region), isTrue);
      }

      final nipsey = await repo.fetchMemorials(searchQuery: 'Slauson');
      expect(nipsey, hasLength(1));
      expect(nipsey.first.artistName, contains('Nipsey Hussle'));

      final screw = await repo.fetchMemorials(searchQuery: 'DJ Screw');
      expect(screw, isNotEmpty);
      expect(screw.first.citySlug, equals('houston'));

      final attributionText =
          File('assets/memorials/ATTRIBUTION.md').readAsStringSync();
      final referencedAssets = <String>{};

      // Every memorial entry must have valid metadata, and every bundled photo
      // must exist on disk with valid JPEG/PNG bytes, credits, and attribution.
      for (final memorial in all) {
        expect(memorial.artistName.trim(), isNotEmpty);
        expect(memorial.dateLabel.trim(), isNotEmpty);
        expect(memorial.address.trim(), isNotEmpty);
        expect(memorial.summary.trim(), isNotEmpty);
        expect(memorial.sourceCitation.trim(), isNotEmpty);
        expect(memorial.photoAttribution.trim(), isNotEmpty);
        expect(memorial.latitude, inInclusiveRange(24.0, 50.0));
        expect(memorial.longitude, inInclusiveRange(-125.0, -66.0));

        final asset = memorial.artistPhotoAsset;
        if (asset != null) {
          expect(asset, startsWith('assets/memorials/'));
          final file = File(asset);
          expect(file.existsSync(), isTrue, reason: 'Missing asset $asset');
          final bytes = file.readAsBytesSync();
          expect(bytes.length, greaterThan(1024), reason: 'Too small: $asset');
          final isJpeg = bytes.length >= 3 &&
              bytes[0] == 0xFF &&
              bytes[1] == 0xD8 &&
              bytes[2] == 0xFF;
          final isPng = bytes.length >= 4 &&
              bytes[0] == 0x89 &&
              bytes[1] == 0x50 &&
              bytes[2] == 0x4E &&
              bytes[3] == 0x47;
          expect(isJpeg || isPng, isTrue, reason: 'Invalid image bytes: $asset');
          expect(
            memorial.artistPhotoCredit.trim(),
            isNotEmpty,
            reason: 'Missing artistPhotoCredit for ${memorial.id}',
          );
          final basename = asset.split('/').last;
          expect(
            attributionText,
            contains('`$basename`'),
            reason: 'Missing ATTRIBUTION.md entry for $basename',
          );
          referencedAssets.add(basename);
        }
      }

      // Ensure at least 40 bundled free-licensed photos are present and no orphan images exist.
      expect(referencedAssets.length, greaterThanOrEqualTo(40));
      final diskImages = Directory('assets/memorials')
          .listSync()
          .whereType<File>()
          .map((File f) => f.uri.pathSegments.last)
          .where((String name) => name.endsWith('.jpg') || name.endsWith('.png'))
          .toSet();
      expect(diskImages, equals(referencedAssets));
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
