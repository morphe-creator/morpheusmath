// 수학학습소: 뒤 유형을 먼저 풀어도 등급이 남고, 결과 화면에서 다음(미통과) 유형 · 총괄평가로 이어진다.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_final_assessment.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_stage_flow.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_subunit_popup.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 앞 유형이 있고(번호 > 0) 보기만 나오는 유형(시험용 Random(3) 기준). 가능하면 소단원의 마지막 유형.
({ElemUnit unit, ElemTree tree, int index}) _laterChoiceStage() {
  ({ElemUnit unit, ElemTree tree, int index})? any;
  for (var g = 1; g <= 12; g++) {
    final course = ElemCourses.forGrade(g);
    if (course == null) continue;
    for (final u in course.units) {
      for (final t in u.trees) {
        if (t.stages.length < 2 || !ElemFinalAssessment.exists(t)) continue;
        for (var i = t.stages.length - 1; i > 0; i--) {
          final s = t.stages[i];
          if (s.buildSet(Random(3), count: 10).every((p) => p.isChoice)) {
            if (i == t.stages.length - 1) return (unit: u, tree: t, index: i);
            any ??= (unit: u, tree: t, index: i);
          }
        }
      }
    }
  }
  if (any != null) return any;
  throw StateError('앞 유형이 있는 보기 유형 없음');
}

Future<Widget> _host(Widget Function(BuildContext) open, ValueChanged<Object?> onResult) async {
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    child: MaterialApp(
      home: Builder(
        builder: (ctx) => Scaffold(
          body: Center(
            child: TextButton(
              key: const ValueKey('open'),
              onPressed: () async {
                final r = await Navigator.of(ctx).push<Object?>(MaterialPageRoute<Object?>(builder: open));
                onResult(r);
              },
              child: const Text('열기'),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _size(WidgetTester t) async {
  t.view.physicalSize = const Size(800, 360);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

/// 한 회를 모두 맞히거나(정답) 모두 틀린다. 보기는 두 번 눌러 확정(읽어주기 켬 기준과 같게 두 번).
Future<void> _solve(WidgetTester tester, ElemStage stage, {required bool correct}) async {
  final set = stage.buildSet(Random(3), count: 10);
  for (final p in set) {
    final i = correct ? p.choices!.indexOf(p.answer) : p.choices!.indexWhere((x) => x != p.answer);
    await tester.tap(find.byKey(ValueKey('elem-choice-$i')));
    await tester.pump();
    if (find.byKey(const ValueKey('elem-feedback')).evaluate().isEmpty) {
      await tester.tap(find.byKey(ValueKey('elem-choice-$i')));
      await tester.pump();
    }
    if (correct) {
      await tester.pump(const Duration(milliseconds: 20));
    } else {
      await tester.tap(find.byKey(const ValueKey('elem-next')));
      await tester.pump();
    }
  }
  for (var k = 0; k < 8; k++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

String _stageKey(String id) => 'elem_course_v1:stage:$id';

void main() {
  group('ElemStageFlow', () {
    final c = _laterChoiceStage();
    final stages = c.tree.stages;
    final last = stages.length - 1;

    test('뒤 유형을 먼저 통과하면 다음은 앞에 남은 미통과 유형', () {
      expect(
        ElemStageFlow.nextStage(stages, last, (_) => false, currentPassed: true),
        0,
      );
      expect(
        ElemStageFlow.nextStage(stages, 0, (id) => id == stages[1].id, currentPassed: true),
        stages.length > 2 ? 2 : 1, // 남은 미통과가 없으면 복습용 다음 칸
      );
    });

    test('모두 통과면 복습용 바로 다음 칸, 마지막 칸이면 없음', () {
      expect(ElemStageFlow.nextStage(stages, 0, (_) => true, currentPassed: true), 1);
      expect(ElemStageFlow.nextStage(stages, last, (_) => true, currentPassed: true), isNull);
      expect(ElemStageFlow.allPassed(stages, last, (id) => id != stages[last].id, currentPassed: true), isTrue);
      expect(ElemStageFlow.allPassed(stages, last, (_) => false, currentPassed: true), stages.length == 1);
    });

    test('등급 글자 ↔ 등급, 더 좋은 등급 판정', () {
      for (final g in ElemGrade.values) {
        expect(ElemStageFlow.gradeOf(g.label), g);
      }
      expect(ElemStageFlow.gradeOf('?'), isNull);
      expect(ElemStageFlow.isBetter(ElemGrade.s, ElemGrade.a), isTrue);
      expect(ElemStageFlow.isBetter(ElemGrade.b, ElemGrade.a), isFalse);
      expect(ElemStageFlow.isBetter(ElemGrade.d, null), isTrue);
    });
  });

  group('ElemProgressStore 등급 기록', () {
    test('뒤 유형 등급을 먼저 남기고, 앞 유형을 나중에 풀어도 덮어쓰지 않는다', () async {
      SharedPreferences.setMockInitialValues({});
      final store = await ElemProgressStore.open();
      await store.saveRun('t/3', passed: true, correct: 10, averageSeconds: 2, grade: ElemGrade.s);
      expect(store.bestGrade('t/3'), ElemGrade.s);
      expect(store.passed('t/3'), isTrue);
      await store.saveRun('t/1', passed: false, correct: 3, averageSeconds: 9, grade: ElemGrade.d);
      expect(store.bestGrade('t/1'), ElemGrade.d);
      expect(store.bestGrade('t/3'), ElemGrade.s);
      // 같은 유형을 다시 풀어 낮은 등급이 나와도 최고 등급은 그대로, 더 좋으면 올라간다.
      await store.saveRun('t/3', passed: false, correct: 8, averageSeconds: 3, grade: ElemGrade.b);
      expect(store.bestGrade('t/3'), ElemGrade.s);
      expect(store.passed('t/3'), isTrue);
      await store.saveRun('t/1', passed: true, correct: 10, averageSeconds: 30, grade: ElemGrade.a);
      expect(store.bestGrade('t/1'), ElemGrade.a);
      expect(store.attempted('t/2'), isFalse);
      expect(store.attempted('t/1'), isTrue);
    });
  });

  group('연습 화면(800×360)', () {
    testWidgets('뒤 유형을 먼저 풀어도 등급 저장 → 결과 「다음」이 앞의 미통과 유형으로 이어진다', (tester) async {
      await _size(tester);
      final c = _laterChoiceStage();
      SharedPreferences.setMockInitialValues({});
      final store = await ElemProgressStore.open();
      Object? result;
      await tester.pumpWidget(await _host(
        (_) => ElemPracticeScreen(
          tree: c.tree,
          stageIndex: c.index,
          random: Random(3),
          store: store,
          enableSound: false,
          questionCount: 10,
          autoAdvance: const Duration(milliseconds: 10),
          offerFinalWhenDone: true,
        ),
        (r) => result = r,
      ));
      await tester.tap(find.byKey(const ValueKey('open')));
      await tester.pumpAndSettle();
      await _solve(tester, c.tree.stages[c.index], correct: true);

      final id = c.tree.stages[c.index].id;
      expect(find.byKey(const ValueKey('elem-result')), findsOneWidget);
      expect(store.passed(id), isTrue);
      expect(store.bestGrade(id), anyOf(ElemGrade.s, ElemGrade.a));
      // 앞 유형이 남아 있으니 총괄평가가 아니라 다음 미통과 유형.
      expect(find.byKey(const ValueKey('elem-result-final')), findsNothing);
      final next = find.byKey(const ValueKey('elem-result-next'));
      expect(next, findsOneWidget);
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(result, ElemStageFlow.nextPending(c.tree.stages, c.index, (_) => false, currentPassed: true));
      expect(tester.takeException(), isNull);
    });

    testWidgets('앞 유형을 나중에 풀어(오답) D가 나와도 뒤 유형의 등급은 그대로', (tester) async {
      await _size(tester);
      final c = _laterChoiceStage();
      final later = c.tree.stages[c.index];
      final first = c.tree.stages.first;
      SharedPreferences.setMockInitialValues({
        _stageKey(later.id): '1|10|1.00',
        'elem_course_v1:grade:${later.id}': 'S',
      });
      final store = await ElemProgressStore.open();
      // 첫 유형에 보기 문항이 아닌 것이 있으면 화면 대신 저장소 경로로 확인한다.
      if (!first.buildSet(Random(3), count: 10).every((p) => p.isChoice)) {
        await store.saveRun(first.id, passed: false, correct: 0, averageSeconds: 5, grade: ElemGrade.d);
      } else {
        await tester.pumpWidget(await _host(
          (_) => ElemPracticeScreen(
            tree: c.tree,
            stageIndex: 0,
            random: Random(3),
            store: store,
            enableSound: false,
            questionCount: 10,
            autoAdvance: const Duration(milliseconds: 10),
          ),
          (_) {},
        ));
        await tester.tap(find.byKey(const ValueKey('open')));
        await tester.pumpAndSettle();
        await _solve(tester, first, correct: false);
        expect(find.byKey(const ValueKey('elem-grade-d')), findsOneWidget);
      }
      expect(store.bestGrade(first.id), ElemGrade.d);
      expect(store.bestGrade(later.id), ElemGrade.s);
      expect(store.passed(later.id), isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('마지막 남은 유형까지 통과하면 결과에서 총괄평가로 이어진다', (tester) async {
      await _size(tester);
      final c = _laterChoiceStage();
      SharedPreferences.setMockInitialValues({
        for (final (i, s) in c.tree.stages.indexed)
          if (i != c.index) _stageKey(s.id): '1|10|1.00',
      });
      final store = await ElemProgressStore.open();
      Object? result;
      await tester.pumpWidget(await _host(
        (_) => ElemPracticeScreen(
          tree: c.tree,
          stageIndex: c.index,
          random: Random(3),
          store: store,
          enableSound: false,
          questionCount: 10,
          autoAdvance: const Duration(milliseconds: 10),
          offerFinalWhenDone: true,
        ),
        (r) => result = r,
      ));
      await tester.tap(find.byKey(const ValueKey('open')));
      await tester.pumpAndSettle();
      await _solve(tester, c.tree.stages[c.index], correct: true);
      final go = find.byKey(const ValueKey('elem-result-final'));
      expect(go, findsOneWidget);
      expect(find.byKey(const ValueKey('elem-result-next')), findsNothing);
      await tester.ensureVisible(go);
      await tester.tap(go);
      await tester.pumpAndSettle();
      expect(result, isA<ElemGoFinal>());
      expect(tester.takeException(), isNull);
    });

    testWidgets('심화: 통과하면 「다음 레벨」 버튼이 ElemGoNextLevel을 돌려준다', (tester) async {
      await _size(tester);
      final c = _laterChoiceStage();
      SharedPreferences.setMockInitialValues({});
      final store = await ElemProgressStore.open();
      final single = ElemTree(
        id: '${c.tree.id}/adv-test',
        title: c.tree.title,
        cycle: ElemCycle.applied,
        achievementCodes: c.tree.achievementCodes,
        summary: '',
        screens: const [],
        stages: [c.tree.stages[c.index]],
      );
      Object? result;
      await tester.pumpWidget(await _host(
        (_) => ElemPracticeScreen(
          tree: single,
          stageIndex: 0,
          random: Random(3),
          store: store,
          enableSound: false,
          questionCount: 10,
          autoAdvance: const Duration(milliseconds: 10),
          nextLevel: 3,
          nextLevelLabel: '다음: 심화 Lv 3',
        ),
        (r) => result = r,
      ));
      await tester.tap(find.byKey(const ValueKey('open')));
      await tester.pumpAndSettle();
      await _solve(tester, single.stages.first, correct: true);
      final go = find.byKey(const ValueKey('elem-result-next-level'));
      expect(go, findsOneWidget);
      await tester.ensureVisible(go);
      await tester.tap(go);
      await tester.pumpAndSettle();
      expect(result, isA<ElemGoNextLevel>());
      expect((result! as ElemGoNextLevel).level, 3);
      expect(store.bestGrade(single.stages.first.id), anyOf(ElemGrade.s, ElemGrade.a));
    });
  });

  testWidgets('소단원 팝업: 순서를 건너뛰어 풀어 본 뒤 유형은 잠기지 않고 최고 등급이 보인다', (tester) async {
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = _laterChoiceStage();
    final later = c.tree.stages[c.index];
    SharedPreferences.setMockInitialValues({
      _stageKey(later.id): '0|8|3.00',
      'elem_course_v1:grade:${later.id}': 'B',
    });
    final store = await ElemProgressStore.open();
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (ctx) => Scaffold(
          body: TextButton(
            key: const ValueKey('open'),
            onPressed: () => showElemSubunitPopup(
              context: ctx,
              unit: c.unit,
              tree: c.tree,
              store: store,
              unitDone: false,
            ),
            child: const Text('열기'),
          ),
        ),
      ),
    ));
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pumpAndSettle();
    final row = find.byKey(ValueKey('elem-stage-${later.id}'));
    await tester.scrollUntilVisible(row, 120, scrollable: find.byType(Scrollable).last);
    expect(find.byKey(ValueKey('elem-stage-grade-${later.id}')), findsOneWidget);
    expect(find.byTooltip('최고 등급 B'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
