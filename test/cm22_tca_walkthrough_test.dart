import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/presentation/cell_metabolism/tca_walkthrough.dart';

void main() {
  for (final size in const [Size(320, 560), Size(720, 300)]) {
    testWidgets(
      'TCA stage order, prediction, reset, and return to lesson at $size',
      (t) async {
        await t.binding.setSurfaceSize(size);
        addTearDown(() => t.binding.setSurfaceSize(null));
        await t.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => showTcaWalkthrough(context),
                  child: const Text('12차시의 읽던 장면'),
                ),
              ),
            ),
          ),
        );
        final open = find.text('12차시의 읽던 장면');
        final popup = find.byKey(const ValueKey('cm22-tca-dialog'));
        await t.tap(open);
        await t.pumpAndSettle();
        expect(popup, findsOneWidget);
        expect(find.text('두 물질이 만나며 시작'), findsOneWidget);
        expect(
          t
              .widget<ChoiceChip>(find.byKey(const ValueKey('tca-step-2')))
              .onSelected,
          isNull,
        );
        Future<void> tap(String id) async {
          final finder = find.byKey(ValueKey(id));
          await t.ensureVisible(finder);
          await t.pumpAndSettle();
          await t.tap(finder);
          await t.pumpAndSettle();
        }

        await tap('tca-step-1');
        expect(find.text('6탄소 시트르산이 생겨요'), findsOneWidget);
        await tap('tca-next');
        expect(find.text('탄소와 전자는 다른 길로'), findsOneWidget);
        expect(
          t
              .widget<FilledButton>(find.byKey(const ValueKey('tca-next')))
              .onPressed,
          isNull,
        );
        await tap('tca-answer-citrate');
        expect(find.textContaining('처음에 아세틸기를 받은 쪽'), findsOneWidget);
        await tap('tca-answer-oxaloacetate');
        expect(find.textContaining('처음에 아세틸기를 받아 준 물질'), findsOneWidget);
        await tap('tca-next');
        expect(find.text('4탄소 물질로 돌아와요'), findsOneWidget);
        await tap('tca-next');
        expect(find.text('두 물질이 만나며 시작'), findsOneWidget);
        await t.tap(find.byTooltip('수업으로 돌아가기'));
        await t.pumpAndSettle();
        expect(popup, findsNothing);
        expect(open, findsOneWidget);
        expect(t.takeException(), isNull);
      },
    );
  }
}
