import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_drill_source.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_drill_screen.dart';

import 'elementary_upper_kit.dart';

Widget _app(Widget home) => ProviderScope(child: MaterialApp(home: home));

Future<void> _tapKeys(WidgetTester tester, String digits) async {
  for (final d in digits.split('')) {
    await tester.tap(find.byKey(ValueKey('elem-key-$d')));
    await tester.pump();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ElemProgressStore store;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = await ElemProgressStore.open();
  });

  test('연산 연습 출처: 쓸 수 있는 레벨만 남고 문항은 모두 숫자판으로 풀 수 있다', () {
    var treesWithDrill = 0;
    var treesWithout = 0;
    var unitsWithDrill = 0;
    var unitsWithout = 0;
    for (var g = 1; g <= 6; g++) {
      final course = ElemCourses.forGrade(g);
      if (course == null) continue;
      for (final u in course.units) {
        final unitIds = ElemDrillSource.usableIds([for (final t in u.trees) ...t.legacyLevelIds]);
        unitIds.isEmpty ? unitsWithout++ : unitsWithDrill++;
        for (final t in u.trees) {
          final ids = ElemDrillSource.usableIds(t.legacyLevelIds);
          ids.isEmpty ? treesWithout++ : treesWithDrill++;
          if (ids.isEmpty) continue;
          final set = ElemDrillSource.build(ids, Random(7), 10);
          expect(set.length, 10, reason: '${t.id} $ids');
          for (final p in set) {
            expect(p.isCorrect(p.answer), isTrue, reason: '${t.id}: ${p.prompt}');
            expect(p.prompt.contains('\n'), isFalse, reason: t.id);
            expect(p.prompt.trim().isNotEmpty, isTrue, reason: t.id);
          }
        }
      }
    }
    // ignore: avoid_print
    print('DRILL 소단원 입구 $treesWithDrill / 숨김 $treesWithout, 대단원 입구 $unitsWithDrill / 숨김 $unitsWithout');
    expect(treesWithDrill, greaterThan(0));
  });

  test('맞는 생성기가 없으면 입구가 숨겨진다(빈 목록)', () {
    expect(ElemDrillSource.usableIds(const []), isEmpty);
    expect(ElemDrillSource.usableIds(const ['E-GEO-11', 'E-ANG-01']), isEmpty);
    expect(ElemDrillSource.build(const ['E-GEO-11'], Random(1), 10), isEmpty);
  });

  testWidgets('연산 연습: 맞히면 바로 다음, 틀리면 정답을 보여 준 뒤 다음, 결과와 최고 기록 저장', (tester) async {
    await setLandscape(tester);
    const probs = [
      ElemProblem(prompt: '1 + 1 =', answer: '2', explanation: ''),
      ElemProblem(prompt: '2 + 2 =', answer: '4', explanation: ''),
      ElemProblem(prompt: '3 + 3 =', answer: '6', explanation: ''),
    ];
    await tester.pumpWidget(_app(ElemDrillScreen(
      recordId: 'rid',
      title: '테스트',
      levelIds: const ['add_05'],
      store: store,
      enableSound: false,
      questionCount: 3,
      presetProblems: probs,
      wrongPause: const Duration(milliseconds: 20),
    )));
    await tester.pump();
    expect(find.text('1 + 1 ='), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-drill-best')), findsOneWidget);
    await _tapKeys(tester, '2'); // 자동 확인
    expect(find.text('2 + 2 ='), findsOneWidget);
    await _tapKeys(tester, '5');
    await tester.tap(find.byKey(const ValueKey('elem-key-ok')));
    await tester.pump();
    expect(find.text('정답 4'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 40));
    await tester.pumpAndSettle();
    expect(find.text('3 + 3 ='), findsOneWidget);
    await _tapKeys(tester, '6');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-drill-result')), findsOneWidget);
    expect(find.text('3문제 중 2개 맞았어요'), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-drill-speed-result')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-drill-newbest')), findsOneWidget);
    final rec = store.drill('rid');
    expect(rec, isNotNull);
    expect(rec!.count, 3);
    expect(rec.correct, 2);
    // 새 키만 생기고 기존 단계·개념 키는 건드리지 않는다.
    final keys = (await SharedPreferences.getInstance()).getKeys();
    expect(keys.where((k) => k.contains(':stage:') || k.contains(':seen:')), isEmpty);
    expect(keys, contains('elem_course_v1:drill:rid'));
    // 더 나쁜 기록으로는 최고 기록을 덮지 않는다.
    expect(await store.saveDrill('rid', const ElemDrillRecord(count: 3, correct: 1, averageSeconds: 0.5, totalSeconds: 1.5)), isFalse);
    expect(store.drill('rid')!.correct, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('연산 연습 입구: 대단원 줄 끝 노드와 소단원 팝업 줄, 연산 생성기가 없는 곳은 숨김', (tester) async {
    await setLandscape(tester);
    final course = ElemCourses.forGrade(2)!;
    final withDrill = course.units.firstWhere(
      (u) => ElemDrillSource.usableIds([for (final t in u.trees) ...t.legacyLevelIds]).isNotEmpty,
    );
    final without = course.units.where(
      (u) => ElemDrillSource.usableIds([for (final t in u.trees) ...t.legacyLevelIds]).isEmpty,
    );
    await tester.pumpWidget(_app(ElemCourseScreen(grade: 2, store: store, enableSound: false)));
    await tester.pump();
    final node = find.byKey(ValueKey('elem-drill-${withDrill.id}'));
    await tester.ensureVisible(node);
    await tester.pumpAndSettle();
    expect(node, findsOneWidget);
    for (final u in without) {
      expect(find.byKey(ValueKey('elem-drill-${u.id}')), findsNothing, reason: u.id);
    }
    // 소단원 팝업의 연산 연습 줄
    final tree = withDrill.trees.firstWhere((t) => ElemDrillSource.usableIds(t.legacyLevelIds).isNotEmpty);
    final sub = find.byKey(ValueKey('elem-subunit-${tree.id}'));
    await tester.ensureVisible(sub);
    await tester.pumpAndSettle();
    await tester.tap(sub);
    await tester.pumpAndSettle();
    final row = find.byKey(ValueKey('elem-quick-drill-${tree.id}'));
    await tester.scrollUntilVisible(row, 80,
        scrollable: find.descendant(of: find.byKey(ValueKey('elem-unit-detail-${tree.id}')), matching: find.byType(Scrollable)).first);
    expect(row, findsOneWidget);
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-drill-prompt')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-drill-speed')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}