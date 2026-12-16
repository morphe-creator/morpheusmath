import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

final lessons = ElemConceptMarkdown.parseDocument(
  File('docs/math/공통수학1_01_다항식의연산_호롱이_개념정리_2차개정.txt').readAsStringSync(),
);

void main() {
  test('every question has per-choice reactions and a gated board fill', () {
    expect(lessons, hasLength(3));
    final prompts = [
      for (final lesson in lessons)
        for (final step in lesson.plan!.steps)
          for (final beat in step.beats)
            if (beat.prompt case final prompt?) prompt,
    ];
    expect(prompts, hasLength(11));
    for (final p in prompts) {
      expect(p.choices.where(p.accepts), [p.answer]);
      expect(p.reactions.keys.toSet(), p.choices.toSet());
      expect(p.boardFill, isNotEmpty);
      expect(p.reactions.values.toSet(), hasLength(p.choices.length));
    }
    final lab = lessons.last.plan!.steps.last;
    expect(lab.beats.where((b) => b.boardWork.contains('나머지 −4')), isEmpty);
    expect(lab.beats.where((b) => b.boardExpr.contains('나머지 −4')), isEmpty);
    expect(lab.beats.last.prompt!.boardFill, '몫 x² − x + 3, 나머지 −4');
  });

  testWidgets(
    'wrong sign leaves board unfilled; student progresses to remainder',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(1050, 560);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final lab = lessons.last.plan!.steps.last;
      await tester.pumpWidget(
        MaterialApp(
          home: ElemStepConceptView(
            title: '조립제법',
            wrapChoices: true,
            accumulateDialogue: true,
            plan: ElemLessonPlan(
              unitId: 'h1-polynomial',
              treeId: '고1-다항식-03',
              title: '조립제법',
              steps: [lab],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> press(Finder target) async {
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      final board = find.byKey(const ValueKey('elem-chalkboard'));
      Finder inBoard(String value) =>
          find.descendant(of: board, matching: find.textContaining(value));
      Finder choice(int i) => find.byKey(ValueKey('elem-step-choice-$i'));
      await press(choice(0));
      expect(find.textContaining('1 + 1은 2예요'), findsWidgets);
      expect(inBoard('첫 입력'), findsNothing);
      await press(choice(1));
      expect(inBoard('첫 입력'), findsWidgets);
      await press(find.text('다음'));
      await press(choice(2));
      expect(inBoard('계수 1, 0, 2, −1'), findsWidgets);
      await press(find.text('다음'));
      expect(inBoard('나머지 −4'), findsNothing);
      await press(choice(2));
      expect(inBoard('나머지 −4'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );
}
