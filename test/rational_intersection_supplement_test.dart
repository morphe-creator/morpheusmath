import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_sources.g.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';

import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';

import 'elementary_upper_kit.dart';

ElemLessonPlan _plan() =>
    ElemConceptMarkdown.parseDocument(elemConceptSources['h1-fn']!)
        .map((s) => s.plan!)
        .singleWhere((p) => p.treeId == '고1-함수-11');

void main() {
  test('유리함수 교점 보강은 기존 마지막 단계 뒤의 선택 학습이다', () {
    final plan = _plan();
    expect(plan.steps.last.title, '직선과 만나는 점');
    expect(plan.supplementAfter, 5);
    expect(plan.supplements, hasLength(4));
    final first = plan.supplements.first.beats;
    final worked = first.indexWhere((b) => b.speech.contains('(2, 4)'));
    expect(worked, greaterThanOrEqualTo(0));
    expect(first.indexWhere((b) => b.prompt != null), greaterThan(worked));
    final answers = <String>[];
    for (final step in plan.supplements) {
      final prompt = step.beats.map((b) => b.prompt).nonNulls.single;
      expect(prompt.choices, hasLength(5));
      expect(prompt.choices.where(prompt.accepts), [prompt.answer]);
      expect(prompt.reactions.keys.toSet(), prompt.choices.toSet());
      answers.add(prompt.answer);
    }
    expect(answers, [
      '(0, 1, 0, 1)',
      '(0, 무수히 많다)',
      'k = −1에서 (−1, 0), k = 7에서 (3, 4)',
      'a, b 또는 0',
    ]);
  });

  testWidgets('유리함수 보충학습 열기와 기존 단계로 복귀', (tester) async {
    await setLandscape(tester);
    final plan = _plan();
    await tester.pumpWidget(elemTestApp(ElemStepConceptView(
      title: plan.title,
      plan: plan,
      accumulateDialogue: true,
    )));
    await tester.pumpAndSettle();
    final open = find.byKey(const ValueKey('elem-concept-supplement'));
    expect(open, findsNothing);
    final lastStep = find.byKey(ValueKey('elem-step-chip-${plan.steps.length - 1}'));
    await tester.ensureVisible(lastStep);
    await tester.tap(lastStep);
    await tester.pumpAndSettle();
    expect(open, findsOneWidget);
    await tester.tap(open);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-page-supplement')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('elem-concept-main')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-page-supplement')), findsNothing);
    expect(open, findsOneWidget);
  });

  testWidgets('함수 원고는 분자·분모와 근호 윗줄을 별도 위젯으로 그린다', (tester) async {
    final prompt = _plan().supplements.last.beats
        .map((b) => b.prompt)
        .nonNulls
        .single;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            elemMathText(prompt.question),
            elemMathText('y = √{x + 2} − 1'),
          ],
        ),
      ),
    ));
    expect(find.byKey(const ValueKey('elem-frac-x + 2-x − 1')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-frac-√{3}-2')), findsNWidgets(2));
    expect(find.byKey(const ValueKey('elem-radical-3')), findsNWidgets(2));
    expect(find.byKey(const ValueKey('elem-radical-x + 2')), findsOneWidget);
  });
}
