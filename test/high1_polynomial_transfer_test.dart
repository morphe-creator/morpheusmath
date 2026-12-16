import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

final lessons = ElemConceptMarkdown.parseDocument(
  File('docs/math/공통수학1_01_다항식의연산_호롱이_개념정리_4차개정.txt').readAsStringSync(),
);
void main() {
  final steps = lessons[1].plan!.steps;
  final transfers = steps.where((s) => s.title.startsWith('새 문제:')).toList();
  test('two unaided transfer checks, fifteen uniquely answerable prompts', () {
    expect(lessons, hasLength(3));
    expect(transfers, hasLength(2));
    for (final s in transfers) {
      expect(s.beats, hasLength(1));
      final b = s.beats.single, p = s.beats.single.prompt!;
      expect(b.figure, isNull);
      expect(b.boardWork, isEmpty);
      expect(p.hint, isNotEmpty);
    }
    final prompts = lessons
        .expand((l) => l.plan!.steps)
        .expand((s) => s.beats)
        .map((b) => b.prompt)
        .nonNulls
        .toList();
    expect(prompts, hasLength(15));
    for (final p in prompts) {
      expect(p.choices.where(p.accepts), [p.answer]);
      expect(p.reactions.keys.toSet(), p.choices.toSet());
    }
  });

  for (final size in [const Size(640, 360), const Size(1050, 560)]) {
    testWidgets(
      'raw square transfer reveals two products only after answer at $size',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            home: ElemStepConceptView(
              title: '곱셈의 새 문제',
              wrapChoices: true,
              accumulateDialogue: true,
              showRightScale: size.width >= 700,
              plan: ElemLessonPlan(
                unitId: 'h1-polynomial',
                treeId: '고1-다항식-02',
                title: '곱셈의 새 문제',
                steps: [transfers.first],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final board = find.byKey(const ValueKey('elem-chalkboard'));
        final solution = find.descendant(
          of: board,
          matching: find.textContaining('−4ab'),
        );
        expect(solution, findsNothing);
        Future<void> select(int index) async {
          final btn = find.byKey(ValueKey('elem-step-choice-$index'));
          await tester.ensureVisible(btn);
          await tester.tap(btn);
          await tester.pumpAndSettle();
        }

        await select(0);
        expect(solution, findsNothing);
        await select(2);
        expect(solution, findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('compact sign table fits small landscape', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: ElemStepConceptView(
          title: '세제곱의 합과 차',
          wrapChoices: true,
          showRightScale: false,
          plan: ElemLessonPlan(
            unitId: 'h1-polynomial',
            treeId: '고1-다항식-02',
            title: '세제곱의 합과 차',
            steps: [steps.last],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final board = find.byKey(const ValueKey('elem-chalkboard'));
    expect(
      find.descendant(of: board, matching: find.text('끝의 곱')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
