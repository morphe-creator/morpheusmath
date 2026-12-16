import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('도형의 이동 5차시 원고를 공통수학2 과정에서 모두 연다', () {
    final course = ElemCourses.forGrade(10)!;
    final term = course.unitsForTerm(2);
    expect(
      term.map((u) => u.id),
      containsAllInOrder([
        'h1-line',
        'h1-circle',
        'h1-movement',
        'h1-set',
        'h1-prop',
        'h1-fn',
      ]),
    );
    final unit = term.singleWhere((u) => u.id == 'h1-movement');
    expect(unit.achievementCodes, ['10공수2-01-06', '10공수2-01-07']);
    expect(unit.trees, hasLength(5));
    final docs = File(
      'docs/elementary_concepts/h1-movement.md',
    ).readAsStringSync();
    final assets = File(
      'assets/elementary_concepts/h1-movement.md',
    ).readAsStringSync();
    expect(assets.trim(), docs.trim());
    final lessons = ElemConceptMarkdown.parseDocument(docs);
    expect(
      lessons.map((lesson) => lesson.treeId),
      unit.trees.map((tree) => tree.id),
    );
    var choices = 0;
    for (final tree in unit.trees) {
      final plan = tree.screens.first.lessonPlan! as ElemLessonPlan;
      expect(plan.steps.where((step) => !step.isIntro), hasLength(3));
      final prompts = plan.steps
          .expand((s) => s.beats)
          .map((b) => b.prompt)
          .nonNulls;
      expect(prompts, hasLength(3));
      for (final prompt in prompts) {
        expect(prompt.choices, hasLength(3));
        expect(prompt.choices.where((c) => c == prompt.answer), hasLength(1));
        expect(prompt.reactions.keys.toSet(), prompt.choices.toSet());
        choices++;
      }
    }
    expect(choices, 15);
  });

  test('기초·응용 15개 단계가 서로 다른 문항 30개씩 안정적으로 생성한다', () {
    final unit = ElemCourses.forGrade(
      10,
    )!.units.singleWhere((u) => u.id == 'h1-movement');
    final stages = unit.allTrees.expand((t) => t.stages).toList();
    expect(stages, hasLength(15));
    for (final stage in stages) {
      for (var seed = 0; seed < 3; seed++) {
        final problems = stage.buildSet(Random(seed), count: 30);
        expect(problems, hasLength(30), reason: stage.id);
        expect(
          problems.map((p) => p.key).toSet(),
          hasLength(30),
          reason: stage.id,
        );
        for (final p in problems) {
          expect(p.choices, hasLength(5), reason: p.prompt);
          expect(p.choices!.toSet(), hasLength(5), reason: p.prompt);
          expect(
            p.choices!.where((c) => c == p.answer),
            hasLength(1),
            reason: p.prompt,
          );
          expect(p.explanation, isNotEmpty, reason: p.prompt);
        }
      }
    }
  });

  test('순서가 있는 이동은 순서 비교와 역추적을 함께 낸다', () {
    final unit = ElemCourses.forGrade(
      10,
    )!.units.singleWhere((u) => u.id == 'h1-movement');
    final stage = unit.allTrees
        .expand((tree) => tree.stages)
        .singleWhere((s) => s.title == '순서가 있는 이동');
    final questions = stage.buildSet(Random(12), count: 30);
    expect(questions.any((p) => p.prompt.contains('결과를 빼세요')), isTrue);
    expect(questions.any((p) => p.prompt.contains('출발점은?')), isTrue);
    final condition = questions.firstWhere((p) => p.prompt.contains('조건은?'));
    expect(condition.answer, '세로 이동량이 0이다.');
    expect(questions.any((p) => p.prompt.contains('이동 벡터는?')), isTrue);
  });

  testWidgets('고1 2학기 화면에서 도형의 이동 단원과 첫 차시가 열린다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1080, 800);
    addTearDown(tester.view.reset);
    final store = ElemProgressStore(await SharedPreferences.getInstance());

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: ElemCourseScreen(
            grade: 10,
            initialUnitId: 'h1-movement',
            store: store,
            enableSound: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final launch = find.byKey(const ValueKey('elem-open-concept-고1-이동-01'));
    expect(launch, findsOneWidget);
    await tester.ensureVisible(launch);
    await tester.tap(launch);
    await tester.pumpAndSettle();
    expect(find.byType(ElemStepConceptView), findsOneWidget);
    final choice = find.byKey(const ValueKey('elem-step-choice-1'));
    final next = find.byKey(const ValueKey('elem-concept-next'));
    for (var i = 0; i < 16 && choice.evaluate().isEmpty; i++) {
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
    }
    expect(choice, findsOneWidget);
    await tester.ensureVisible(choice);
    await tester.tap(choice);
    await tester.pumpAndSettle();
    expect(find.textContaining('1 + 3, 3 − 2'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
