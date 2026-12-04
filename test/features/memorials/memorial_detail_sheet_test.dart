import 'package:crime_maps/core/theme/app_theme.dart';
import 'package:crime_maps/features/memorials/domain/memorial_model.dart';
import 'package:crime_maps/features/memorials/presentation/widgets/memorial_detail_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const sampleMemorial = HipHopMemorial(
    id: 'mem-tupac-vegas',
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
    summary:
        'Following the Bruce Seldon vs. Mike Tyson bout at MGM Grand, Tupac Shakur was fatally shot at a stoplight at the intersection of East Flamingo Road and Koval Lane on September 7, 1996.',
    sourceCitation:
        'Las Vegas Metropolitan Police Dept. & Associated Press Archives (1996–2023)',
    artistPhotoAsset: 'assets/memorials/tupac.jpg',
    artistPhotoCredit: 'Portrait: Public Domain • Wikimedia Commons',
  );

  testWidgets(
    'MemorialDetailSheet.show renders landmark, portrait dialog, copy address, credits, Street View & Pro 3D gate',
    (WidgetTester tester) async {
      bool upgradeTriggered = false;
      String? copiedClipboardText;

      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall call) async {
          if (call.method == 'Clipboard.setData') {
            final args = call.arguments as Map<dynamic, dynamic>;
            copiedClipboardText = args['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: Builder(
                builder: (BuildContext context) => Center(
                  child: ElevatedButton(
                    onPressed: () {
                      MemorialDetailSheet.show(
                        context,
                        memorial: sampleMemorial,
                        onUpgradeToPro: () => upgradeTriggered = true,
                      );
                    },
                    child: const Text('Open Memorial'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Memorial'));
      await tester.pumpAndSettle();

      expect(find.text('Tupac Shakur (2Pac)'), findsOneWidget);
      expect(find.text('WEST COAST'), findsOneWidget);
      expect(find.text('Sep 13, 1996'), findsOneWidget);
      expect(
        find.text('E Flamingo Rd & Koval Ln, Las Vegas, NV 89109'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Portrait: Public Domain • Wikimedia Commons'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Historical / Publicly Documented Cultural Landmark'),
        findsOneWidget,
      );

      // Tap artist portrait -> opens full portrait + license credit dialog.
      await tester.tap(
        find.byKey(const Key('memorial_sheet_portrait_mem-tupac-vegas')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Close'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // Copy address pill -> invokes Clipboard.setData.
      await tester.tap(
        find.byKey(const Key('memorial_sheet_copy_addr_mem-tupac-vegas')),
      );
      await tester.pumpAndSettle();
      expect(
        copiedClipboardText,
        'Tupac Shakur (2Pac) — E Flamingo Rd & Koval Ln, Las Vegas, NV 89109',
      );

      // Free Street View button & Pro-gated 3D button are present.
      expect(
        find.byKey(const Key('memorial_sheet_street_view_mem-tupac-vegas')),
        findsOneWidget,
      );
      final btn3d =
          find.byKey(const Key('memorial_sheet_3d_mem-tupac-vegas'));
      await tester.ensureVisible(btn3d);
      await tester.pumpAndSettle();
      await tester.tap(btn3d);
      await tester.pumpAndSettle();
      expect(upgradeTriggered, isTrue);
    },
  );
}
