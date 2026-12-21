import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_study_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced_study.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_concept_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';

import 'elementary_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_high_subject.dart';

void main() {
  testWidgets('제출 전에는 해설을 감추고, 제출 뒤에는 평가 기록과 문항별 풀이를 연다', (tester) async {
    await setLandscape(tester);
    SharedPreferences.setMockInitialValues({});
    final store = await ElemProgressStore.open();
    final l = ElemAdvancedRegistry.forUnit('h3-prob')!;
    final base = ElemCourses.forGrade(12)!.treeById(l.treeId)!;
    final tree = ElemAdvancedStudy.assessment(base, l.steps.first);
    await tester.pumpWidget(
      elemTestApp(
        ElemPracticeScreen(
          tree: tree,
          stageIndex: 0,
          store: store,
          enableSound: false,
          contentGrade: 12,
          problemSet: (_) => const [
            ElemProblem(
              prompt: '1 + 1의 값을 구하시오.',
              answer: '2',
              choices: ['2', '3'],
              explanation: '하나에 하나를 더하면 둘입니다.',
            ),
          ],
          skipTypeGuidance: true,
        ),
      ),
    );
    final wrong = find.byKey(const ValueKey('elem-choice-1'));
    await tester.ensureVisible(wrong);
    await tester.tap(wrong);
    await tester.pump();
    expect(find.text('하나에 하나를 더하면 둘입니다.'), findsNothing);
    expect(store.bestGrade(tree.id), isNull);
    await tester.tap(find.byKey(const ValueKey('elem-next')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(store.bestGrade(tree.id), isNotNull);
    expect(store.bestGrade('고3-확률-01/adv2'), isNull);
    final review = find.byKey(const ValueKey('elem-advanced-review'));
    await tester.ensureVisible(review);
    await tester.tap(review);
    await tester.pumpAndSettle();
    await tester.tap(find.text('1번 · 오답'));
    await tester.pumpAndSettle();
    expect(find.text('하나에 하나를 더하면 둘입니다.', findRichText: true), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  const scopes = {
    'h3-comb': 12,
    'h3-prob': 12,
    'h3-stat': 12,
    'h2-limit': 11,
    'm2-prob': 8,
    'h2-diff': 11,
    'h2-integ': 11,
    'h2-absfn': 11,
    'h3-conic': 12,
    'h3-vec': 12,
    'h3-space': 12,
    'h3-seqlim': 12,
    'h3-diff2': 12,
    'h3-integ2': 12,
    'h1-set': 10,
  };
  for (final scope in scopes.entries) {
    test(
      '${scope.key}: every type has a guide and the assessment has at least ten items',
      () {
        final ladder = ElemAdvancedRegistry.forUnit(scope.key)!;
        final base = ElemCourses.forGrade(
          scope.value,
        )!.treeById(ladder.treeId)!;
        for (final step in ladder.steps) {
          final plans = ElemAdvancedStudyCatalog.plans(scope.key, step)!;
          expect(plans.length, step.typeTitles.length);
          expect(plans.every((p) => p.guide.isNotEmpty), isTrue);
          final legacy = ElemAdvanced.treeFor(base, step).stages.single.id;
          final exam = ElemAdvancedStudy.assessment(base, step).stages.single;
          final practice = [
            for (final (i, p) in plans.indexed)
              ElemAdvancedStudy.practice(base, step, i, p).stages.single,
          ];
          expect(
            {legacy, exam.id, ...practice.map((s) => s.id)}.length,
            plans.length + 2,
          );
          for (var seed = 0; seed < 24; seed++) {
            for (final (i, p) in plans.indexed) {
              expect(
                practice[i].gen(Random(seed), 7).prompt,
                step.gen(Random(seed), p.slots.single).problem.prompt,
              );
            }
            final problems = ElemAdvancedStudy.assessmentSet(
              Random(seed),
              step,
              plans,
            );
            expect(problems.length, max(10, plans.length * 2));
            expect(exam.questionCount, problems.length);
            expect(
              problems.map((p) => p.prompt).toSet().length,
              problems.length,
              reason: '${scope.key} ${step.level} seed $seed',
            );
            for (final p in problems) {
              expect(p.isCorrect(p.answer), isTrue);
              if (p.choices != null) {
                expect(
                  p.choices!.where(p.isCorrect).length,
                  1,
                  reason: p.prompt,
                );
              }
            }
          }
        }
      },
    );
  }

  test('assessment balances types even when their variants overlap', () {
    final visited = <int, int>{};
    final step = ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: 'T',
      summary: '',
      typeTitles: ['A', 'B', 'C'],
      seconds: 100,
      gen: (random, slot) {
        visited.update(slot, (n) => n + 1, ifAbsent: () => 1);
        return ElemAdvancedItem(
          ElemProblem(
            prompt: '$slot:${visited[slot]}',
            answer: '1',
            explanation: 'test',
          ),
        );
      },
    );
    const plans = [
      ElemAdvancedTypePlan([0], []),
      ElemAdvancedTypePlan([1], []),
      ElemAdvancedTypePlan([2], []),
    ];
    final set = ElemAdvancedStudy.assessmentSet(Random(4), step, plans);
    expect(visited.keys, unorderedEquals([0, 1, 2]));
    expect(visited.values, unorderedEquals([3, 3, 4]));
    expect(set.length, 10);
    expect(ElemAdvancedStudy.assessmentQuestionCount(4), 10);
    expect(ElemAdvancedStudy.assessmentQuestionCount(5), 10);
    expect(ElemAdvancedStudy.assessmentQuestionCount(6), 12);
  });

  testWidgets('고3 수학 지도에서 확률 안내·바로 풀기·소단원 평가 진입', (tester) async {
    await setLandscape(tester);
    SharedPreferences.setMockInitialValues({});
    final store = await ElemProgressStore.open();
    await tester.pumpWidget(
      elemTestApp(
        ElemCourseScreen(
          grade: 12,
          store: store,
          enableSound: false,
          subject: ElemHighSubject.probability,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final node = find.byKey(const ValueKey('elem-adv-node-h3-prob-2'));
    await tester.ensureVisible(node);
    await tester.pumpAndSettle();
    await tester.tap(node);
    await tester.pumpAndSettle();
    final study = find.byKey(const ValueKey('elem-adv-type-study-2'));
    await tester.ensureVisible(study);
    await tester.tap(study);
    await tester.pumpAndSettle();
    final guideButton = find.byKey(
      const ValueKey('elem-advanced-study-guide-0'),
    );
    await tester.tap(guideButton);
    await tester.pumpAndSettle();
    final concept = tester.widget<ElemConceptScreen>(
      find.byType(ElemConceptScreen),
    );
    expect(concept.finishLabel, '이 유형 문제 풀기');
    final finish = find.byKey(const ValueKey('elem-concept-finish'));
    await tester.ensureVisible(finish);
    await tester.tap(finish);
    await tester.pumpAndSettle();
    final p1 = tester.widget<ElemPracticeScreen>(
      find.byType(ElemPracticeScreen),
    );
    expect(p1.tree.id, '고3-확률-01/adv2/type-1');
    Navigator.of(tester.element(find.byType(ElemPracticeScreen))).pop();
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('elem-advanced-study-direct-1')),
    );
    await tester.pumpAndSettle();
    final p2 = tester.widget<ElemPracticeScreen>(
      find.byType(ElemPracticeScreen),
    );
    expect(p2.tree.id, '고3-확률-01/adv2/type-2');
    expect(p2.skipTypeGuidance, isTrue);
    Navigator.of(tester.element(find.byType(ElemPracticeScreen))).pop();
    await tester.pumpAndSettle();
    final exam = find.byKey(const ValueKey('elem-advanced-study-assessment'));
    await tester.scrollUntilVisible(exam, 140);
    await tester.pumpAndSettle();
    await tester.tap(exam);
    await tester.pumpAndSettle();
    final p3 = tester.widget<ElemPracticeScreen>(
      find.byType(ElemPracticeScreen),
    );
    expect(p3.tree.id, '고3-확률-01/adv2/type-final');
    expect(p3.problemSet!(Random(1)).length, 10);
    expect(store.bestGrade('고3-확률-01/adv2'), isNull);
    expect(tester.takeException(), isNull);
  });
}
