import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'elementary_upper_kit.dart';

const _landscape = Size(920, 414);

Future<void> _setSize(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = _landscape;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _app(Widget home) => ProviderScope(child: MaterialApp(home: home));

Iterable<ElemStage> _allStages() sync* {
  for (final g in ElemCourses.readyGrades) {
    for (final u in ElemCourses.forGrade(g)!.units) {
      for (final t in u.allTrees) {
        yield* t.stages;
      }
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('통과 기준은 90%: 10문제 9개, 20문제 18개, 30문제 27개', () {
    expect(ElemStage.countOptions, [10, 20, 30]);
    expect(ElemPassPolicy.needFor(10), 9);
    expect(ElemPassPolicy.needFor(20), 18);
    expect(ElemPassPolicy.needFor(30), 27);
    final s = _allStages().first;
    expect(ElemPassPolicy.judge(correct: 27, total: 30, averageSeconds: 0.5, stage: s), ElemVerdict.passed);
    expect(ElemPassPolicy.judge(correct: 26, total: 30, averageSeconds: 0.5, stage: s), ElemVerdict.retry);
    expect(ElemPassPolicy.judge(correct: 18, total: 20, averageSeconds: 0.5, stage: s), ElemVerdict.passed);
    expect(ElemPassPolicy.judge(correct: 17, total: 20, averageSeconds: 0.5, stage: s), ElemVerdict.retry);
    expect(ElemPassPolicy.judge(correct: 17, total: 30, averageSeconds: 0.5, stage: s, hasLowerStage: true),
        ElemVerdict.stepDown);
  });

  test('모든 단계가 10·20·30문제를 같은 문항 없이 만든다', () {
    for (final s in _allStages()) {
      for (final n in ElemStage.countOptions) {
        for (var seed = 0; seed < 6; seed++) {
          final set = s.buildSet(Random(seed * 31 + n), count: n);
          expect(set.length, n, reason: '${s.id} $n문제');
          expect(set.map((p) => p.key).toSet().length, n, reason: '${s.id} $n문제 중복');
        }
      }
    }
  });

  test('30문제로 늘려도 유형(보기·숫자 입력) 비율이 10문제와 같게 섞인다', () {
    for (final s in _allStages()) {
      var c10 = 0, c30 = 0;
      for (var seed = 0; seed < 10; seed++) {
        c10 += s.buildSet(Random(seed), count: 10).where((p) => p.isChoice).length;
        c30 += s.buildSet(Random(seed + 50), count: 30).where((p) => p.isChoice).length;
      }
      // 한 유형의 고유 문항이 모자라면(예: 도형 5가지) 중복 출제 대신 다른 유형으로 채우므로 비율이 조금 달라질 수 있다.
      expect((c30 / 10 - 3 * c10 / 10).abs(), lessThanOrEqualTo(4.5), reason: s.id);
    }
  });

  testWidgets('과정 화면에서 문제 수를 고르면 저장되고 연습이 그 수로 열린다', (tester) async {
    await _setSize(tester);
    SharedPreferences.setMockInitialValues({});
    final store = await ElemProgressStore.open();
    expect(store.questionCount, 10);
    await tester.pumpWidget(_app(ElemCourseScreen(grade: 1, store: store, enableSound: false)));
    await tester.pump();
    final ys = <double>{
      for (final n in [10, 20, 30]) tester.getCenter(find.byKey(ValueKey('elem-count-$n'))).dy,
    };
    expect(ys.length, 1, reason: '문제 수 버튼은 가로 한 줄');
    await tester.tap(find.byKey(const ValueKey('elem-count-30')));
    await tester.pumpAndSettle();
    expect(store.questionCount, 30);
    expect(tester.widget(find.byKey(const ValueKey('elem-count-30'))), isA<FilledButton>());
    final firstUnit = ElemCourses.forGrade(1)!.units.first;
    final first = firstUnit.trees.first;
    await openElemUnitSheet(tester, firstUnit.id);
    await tester.tap(find.byKey(ValueKey('elem-stage-${first.stages.first.id}')));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 / 30'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('20문제를 다 맞히면 통과, 결과 화면에서 다음 회 문제 수를 바꾼다', (tester) async {
    await _setSize(tester);
    SharedPreferences.setMockInitialValues({});
    final store = await ElemProgressStore.open();
    final tree = ElemCourses.forGrade(2)!.units.first.trees.first;
    final stage = tree.stages.first;
    final expected = stage.buildSet(Random(3), count: 20);
    await tester.pumpWidget(_app(ElemPracticeScreen(
      tree: tree,
      stageIndex: 0,
      random: Random(3),
      store: store,
      enableSound: false,
      questionCount: 20,
      autoAdvance: const Duration(milliseconds: 10),
    )));
    expect(find.textContaining('1 / 20'), findsOneWidget);
    for (final p in expected) {
      if (p.isChoice) {
        final idx = p.choices!.indexOf(p.answer);
        await tester.tap(find.byKey(ValueKey('elem-choice-$idx')));
      } else {
        for (final ch in p.answer.split('')) {
          await tester.tap(find.byKey(ValueKey('elem-key-$ch')));
          await tester.pump();
        }
        await tester.tap(find.byKey(const ValueKey('elem-key-ok')));
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-verdict-passed')), findsOneWidget);
    expect(find.text('통과 기준: 20문제 중 18개 이상'), findsOneWidget);
    expect(store.passed(stage.id), isTrue);
    await tester.tap(find.byKey(const ValueKey('elem-count-10')));
    await tester.pumpAndSettle();
    expect(store.questionCount, 10);
    await tester.tap(find.byKey(const ValueKey('elem-result-retry')));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 / 10'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
