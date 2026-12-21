import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_ink.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quiz_left_pane.dart';

void main() {
  for (final size in [const Size(180, 430), const Size(500, 530)]) {
    testWidgets(
      'reference notes survive tabs and clear per question at ${size.width}',
      (tester) async {
        Widget build(int question) => MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox.fromSize(
                size: size,
                child: QuizLeftPane(
                  header: const Text('진행'),
                  questionSession: question,
                  question: Column(
                    children: [for (var i = 0; i < 40; i++) Text('긴 문제 줄 $i')],
                  ),
                  reference: const ColoredBox(
                    color: Colors.white,
                    child: Center(child: Text('그래프 그림')),
                  ),
                  referenceLabel: '그래프',
                ),
              ),
            ),
          ),
        );
        Finder key(String s) => find.byKey(ValueKey(s));
        final ref = key('quiz-reference-tab');
        final stem = key('quiz-question-tab');
        final toggle = key('quiz-reference-ink-toggle');
        final surface = key('quiz-reference-ink-surface');
        ElemInkController ink() => tester
            .widget<ElemInkSurface>(
              find.byType(ElemInkSurface, skipOffstage: false),
            )
            .controller;
        await tester.pumpWidget(build(1));
        expect(find.text('긴 문제 줄 0').hitTestable(), findsOneWidget);
        await tester.tap(ref);
        await tester.pumpAndSettle();
        expect(find.text('그래프 그림').hitTestable(), findsOneWidget);
        final before = tester.getRect(surface);
        await tester.dragFrom(before.center, const Offset(20, 20));
        expect(ink().strokeCount, 0);
        await tester.tap(toggle);
        await tester.pumpAndSettle();
        expect(tester.getRect(surface), before);
        await tester.dragFrom(before.center, const Offset(24, 30));
        expect(ink().strokeCount, 1);
        await tester.tap(stem);
        await tester.pumpAndSettle();
        expect(find.text('긴 문제 줄 0').hitTestable(), findsOneWidget);
        await tester.tap(ref);
        await tester.pumpAndSettle();
        expect(ink().strokeCount, 1);
        await tester.tap(key('elem-scratch-undo'));
        await tester.pumpAndSettle();
        expect(ink().strokeCount, 0);
        await tester.tap(key('elem-scratch-redo'));
        await tester.pumpAndSettle();
        expect(ink().strokeCount, 1);
        await tester.pumpWidget(build(2));
        await tester.pumpAndSettle();
        expect(ink().strokeCount, 0);
        expect(find.text('긴 문제 줄 0').hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
