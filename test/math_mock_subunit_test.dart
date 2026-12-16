import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/exam/range_mock.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h3_ai_core_exam.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/math_mock_sampler.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/math_range_mock_setup.dart';

ElemStage _stage(String stem, {bool written = false}) => ElemStage(
  id: stem,
  typeId: stem,
  kind: ElemStageKind.compute,
  title: stem,
  seconds: 30,
  gen: (_, i) => ElemProblem(
    prompt: '$stem: ${i + 1} + 2의 값은?',
    answer: '${i + 3}',
    explanation: '두 수를 더한다.',
    choices: written ? null : [for (var j = 1; j < 6; j++) '${i + j}'],
  ),
);

ElemTree _tree(String id, List<ElemStage> stages) => ElemTree(
  id: id,
  title: id,
  cycle: ElemCycle.foundation,
  achievementCodes: const [],
  summary: '',
  screens: const [],
  stages: stages,
);

void main() {
  test('소단원 한 개를 고르면 형제 소단원과 대단원 통합 단계는 배제', () {
    final unit = ElemUnit(
      id: 'U',
      grade: 10,
      term: 1,
      title: '기본',
      achievementCodes: const [],
      trees: [
        _tree('a', [_stage('a-low'), _stage('a-mid')]),
        _tree('b', [_stage('b-low')]),
      ],
      applied: _tree('applied', const []),
    );
    final pool = MathMockPool.sample(
      units: [unit],
      unitIds: {'U'},
      treeIds: {'a'},
      random: Random(1),
    );
    expect(pool.available(MockBand.high), 0);
    expect(pool.available(MockBand.low), 10);
    expect(pool.available(MockBand.middle), 10);
    final exam = pool.pick({MockBand.low: 2, MockBand.middle: 3})!;
    expect(exam.where((q) => q.prompt.startsWith('a-low')), hasLength(2));
    expect(exam.where((q) => q.prompt.startsWith('a-mid')), hasLength(3));
    expect(exam.any((q) => q.prompt.startsWith('b-')), isFalse);
  });

  test('실제 AI 수학에서도 좁은 소단원 조건이 필수 문제은행에 반영', () {
    final c = ElemCourses.forGrade(12)!;
    final unit = c.units.singleWhere((u) => u.id == 'h3-ai-data');
    final tree = unit.trees.first;
    final pool = MathMockPool.sample(
      units: [unit],
      unitIds: {unit.id},
      treeIds: {tree.id},
      random: Random(7),
    );
    final local = H3AiCoreExam.buildForTree(unit.id, tree.id, Random(3));
    expect(local, hasLength(8));
    expect(pool.available(MockBand.low), 8);
    expect(
      pool.pick({MockBand.low: 8})!.map((q) => q.prompt).toSet(),
      local.map((q) => q.prompt).toSet(),
    );
    expect(pool.available(MockBand.high), 0);
    final all = MathMockPool.sample(
      units: [unit],
      unitIds: {unit.id},
      treeIds: unit.trees.map((t) => t.id).toSet(),
      random: Random(7),
    );
    expect(all.available(MockBand.low), 20);
    expect(all.available(MockBand.high), greaterThan(0));
  });

  testWidgets('수학 맵에서 소단원 하나만 선택해 실제 객관식 시험 진입', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1500, 930);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final store = ElemProgressStore(await SharedPreferences.getInstance());
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: ElemCourseScreen(grade: 10, store: store, enableSound: false),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('math-range-mock-open')));
    await tester.pumpAndSettle();
    expect(find.byType(MathRangeMockSetup), findsOneWidget);
    final unit = ElemCourses.forGrade(
      10,
    )!.units.firstWhere((u) => u.trees.length > 1);
    final sub = unit.trees.first;
    final group = find.byKey(PageStorageKey('math-mock-group-${unit.id}'));
    await tester.ensureVisible(group);
    await tester.tap(group);
    await tester.pumpAndSettle();
    final cell = find.byKey(ValueKey('range-mock-unit-${sub.id}'));
    await tester.ensureVisible(cell);
    await tester.tap(cell);
    await tester.pumpAndSettle();
    expect(find.text('시험 범위 · 소단원 1개 선택'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('range-mock-start')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    final route = tester.widget<ElemPracticeScreen>(
      find.byType(ElemPracticeScreen),
    );
    final items = route.tree.stages.single.buildSet(Random(1));
    expect(items, isNotEmpty);
    expect(items.every((p) => p.choices != null && !p.isOx), isTrue);
    expect(route.questionCount, items.length);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
