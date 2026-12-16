import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/exam/range_mock.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h3_ai_core_exam.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_choice_order.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_unit_exam.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/math_mock_sampler.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';

void main() {
  const ids = ['h3-ai-intro', 'h3-ai-data', 'h3-ai-pred', 'h3-ai-opt'];
  final course = ElemCourses.forGrade(12)!;
  for (final id in ids) {
    final unit = course.units.singleWhere((u) => u.id == id);
    final ladder = ElemAdvancedRegistry.forUnit(id)!;
    final base = course.treeById(ladder.treeId)!;

    test('$id: 20 unique core items, separate from the existing track', () {
      final core = H3AiCoreExam.treeFor(unit, base).stages.single;
      final first = core.buildSet(Random(12), count: 10);
      final second = core.buildSet(Random(42), count: 30);
      expect(first, hasLength(20));
      expect(second.map((p) => p.sessionKey).toSet(), first.map((p) => p.sessionKey).toSet());
      expect(second.map((p) => p.prompt).toSet(), hasLength(20));
      final longestOnly = second.where((p) =>
        p.choices!.where((c) => c != p.answer).every((c) => c.length < p.answer.length),
      );
      expect(longestOnly.length, lessThanOrEqualTo(4));
      for (final p in second) {
        final choices = p.choices!;
        expect(choices.toSet(), hasLength(5), reason: p.prompt);
        expect(choices, contains(p.answer), reason: p.prompt);
        expect(p.explanation.length, greaterThan(12));
        final nums = elemSortedChoices(choices);
        if (nums != null) expect(choices, nums);
      }
      expect(ElemUnitExam.parseStageId(core.id), isNull);
      for (final level in ElemExamDifficulty.values) {
        final legacy = ElemUnitExam.treeFor(unit, ladder, base, level).stages.single;
        expect(legacy.id, isNot(core.id));
        expect(legacy.buildSet(Random(1)), hasLength(20));
      }
    });

    test('$id: mock low uses only core items', () {
      final pool = MathMockPool.sample(units: [unit], unitIds: {id}, random: Random(1));
      final core = H3AiCoreExam.build(id, Random(2)).map((p) => p.sessionKey).toSet();
      expect(pool.available(MockBand.low), 20);
      final low = pool.pick({MockBand.low: 20});
      expect(low!.map((p) => p.sessionKey).toSet(), core);
      expect(pool.available(MockBand.high), greaterThan(0));
    });
  }

  testWidgets('실제 고3 맵에서 분리된 평가에 진입하고 기존 통과 기록을 그대로 본다', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1600, 900);
    addTearDown(tester.view.reset);
    final ladder = ElemAdvancedRegistry.forUnit('h3-ai-intro')!;
    final old = ElemUnitExam.stageId(ladder.treeId, ElemExamDifficulty.mid);
    final core = H3AiCoreExam.stageId(ladder.treeId);
    SharedPreferences.setMockInitialValues({'elem_course_v1:stage:$old': '1|19|1.0'});
    final prefs = await SharedPreferences.getInstance();
    final store = ElemProgressStore(prefs);
    await tester.pumpWidget(ProviderScope(child: MaterialApp(
      home: ElemCourseScreen(grade: 12, store: store, enableSound: false),
    )));
    await tester.pumpAndSettle();
    final node = find.byKey(const ValueKey('elem-unit-exam-node-h3-ai-intro'));
    await tester.ensureVisible(node);
    await tester.pumpAndSettle();
    await tester.tap(node);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('h3-ai-assessment-picker')), findsOneWidget);
    expect(find.text('내신 필수 · 20문제'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('h3-ai-pick-core')));
    await tester.pumpAndSettle();
    final route = tester.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));
    expect(route.tree.stages.single.id, core);
    expect(route.onRunReward, isNull);
    expect(find.textContaining('1 / 20'), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-choice-4')), findsOneWidget);
    final firstChoice = find.byKey(const ValueKey('elem-choice-0'));
    await tester.tap(firstChoice);
    await tester.pumpAndSettle();
    await tester.tap(firstChoice);
    await tester.pumpAndSettle();
    expect(find.text('다음 문제'), findsOneWidget);
    await tester.tap(find.byTooltip('뒤로'));
    await tester.pumpAndSettle();
    await store.saveRun(core, passed: true, correct: 20, averageSeconds: 1);
    expect(store.stage(old)?.bestCorrect, 19);
    expect(store.stage(core)?.bestCorrect, 20);
    await tester.tap(node);
    await tester.pumpAndSettle();
    expect(find.text('내신 필수 · 통과'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('h3-ai-pick-enrichment')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-unit-exam-picker')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('elem-exam-pick-mid')));
    await tester.pumpAndSettle();
    final extension = tester.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));
    expect(extension.tree.stages.single.id, old);
    expect(extension.onRunReward, isNotNull);
    expect(tester.takeException(), isNull);
  });
}
