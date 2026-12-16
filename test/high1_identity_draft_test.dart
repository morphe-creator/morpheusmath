import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

final source = ElemConceptMarkdown.parseDocument(
  File('docs/math/공통수학1_항등식과_미정계수_호롱이_개념정리.txt').readAsStringSync(),
).single.plan!;

void main() {
  test(
    'five distinct choices and three fresh problems after demonstrations',
    () {
      expect(source.steps, hasLength(8));
      final prompts = source.steps
          .expand((s) => s.beats)
          .map((b) => b.prompt)
          .nonNulls;
      expect(prompts.map((p) => p.answer), [
        'x = 0에서 두 값이 다르다',
        '5',
        '−3',
        '4',
        '틀리다. x = 2를 확인할 수 있다',
      ]);
      for (final p in prompts) {
        expect(p.choices.where(p.accepts), [p.answer]);
        expect(p.reactions.keys.toSet(), p.choices.toSet());
      }
      for (final x in [-2, 0, 1, 4, 7]) {
        expect(3 * (x + 2) + 1, 3 * x + 7);
        expect(4 * (x - 2) + 5, 4 * x - 3);
        expect(3 * (x - 1) + 2 * (x + 2), 5 * x + 1);
        expect(3 * (x + 3) + 4 * (x - 2), 7 * x + 1);
      }
    },
  );
  testWidgets('only successful elimination adds the one-variable equation', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final step = source.steps.firstWhere((s) => s.title.contains('방해되는 항'));
    await tester.pumpWidget(
      MaterialApp(
        home: ElemStepConceptView(
          title: source.title,
          wrapChoices: true,
          showRightScale: false,
          accumulateDialogue: true,
          plan: ElemLessonPlan(
            unitId: source.unitId,
            treeId: source.treeId,
            title: source.title,
            steps: [step],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final board = find.byKey(const ValueKey('elem-chalkboard'));
    final equation = find.descendant(
      of: board,
      matching: find.textContaining('−5q = −20'),
    );
    Future<void> select(int i) async {
      final btn = find.byKey(ValueKey('elem-step-choice-$i'));
      await tester.ensureVisible(btn);
      await tester.tap(btn);
      await tester.pumpAndSettle();
    }

    expect(equation, findsNothing);
    await select(0);
    expect(find.textContaining('지금 남기고 싶은 문자는 q'), findsWidgets);
    expect(equation, findsNothing);
    await select(1);
    expect(equation, findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
