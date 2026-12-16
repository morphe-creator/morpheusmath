import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_range_launcher.dart';

void main() {
  for (final size in const [Size(320, 560), Size(720, 300)]) {
    testWidgets(
      'middle science mock exam opens a scrollable centered dialog at $size',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: WorksheetRangeButton(
                  adapterId: WorksheetAdapterIds.midSciV2,
                  initialCourseId: 'mid_sci_v2/g1',
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('모의시험 보기'));
        await tester.pumpAndSettle();
        final popup = find.byKey(const ValueKey('rangeCenteredDialog'));
        expect(popup, findsOneWidget);
        expect(find.byType(BottomSheet), findsNothing);
        final scroll = find.byKey(const ValueKey('rangeDialogScroll'));
        expect(scroll, findsOneWidget);
        expect(tester.getCenter(popup).dy, closeTo(size.height / 2, 1));

        final all = find.byKey(const ValueKey('rangeAll'));
        await tester.ensureVisible(all);
        await tester.tap(all);
        await tester.pumpAndSettle();

        final count = find.byKey(const ValueKey('rangeTotal10'));
        await tester.ensureVisible(count);
        await tester.tap(count);
        await tester.pumpAndSettle();
        expect(tester.widget<ChoiceChip>(count).selected, isTrue);

        final ready = find.byKey(const ValueKey('rangeApp'));
        await tester.ensureVisible(ready);
        expect(ready.hitTestable(), findsOneWidget);
        expect(tester.widget<FilledButton>(ready).onPressed, isNotNull);
        expect(tester.takeException(), isNull);

        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        expect(popup, findsNothing);
      },
    );
  }
}
