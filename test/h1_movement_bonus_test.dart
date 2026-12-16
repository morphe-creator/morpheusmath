
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/h1_movement_bonus_screen.dart';

void main() {
  test('도형의 이동 심화 사다리는 실제 진도 키와 30문항을 제공한다', () {
    final course = ElemCourses.forGrade(10)!;
    final ladder = ElemAdvancedRegistry.forUnit('h1-movement')!;
    expect(ladder.levels, [1, 2, 3, 4, 5]);
    expect(ladder.step(4)!.level.labelForGrade(10), '심화 Lv2');
    final base = course.treeById(ladder.treeId)!;
    for (final step in ladder.steps) {
      final stage = ElemAdvanced.treeFor(base, step).stages.single;
      final set = stage.buildSet(Random(42), count: 30);
      expect(set.map((p) => p.key).toSet(), hasLength(30), reason: stage.id);
      for (final p in set) {
        expect(p.choices!.where((c) => c == p.answer), hasLength(1));
      }
    }
  });

  for (final lv4Passed in [false, true]) {
    testWidgets('실제 맵의 보너스 진입은 심화 Lv2 통과만 사용한다 ($lv4Passed)', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1600, 900);
      addTearDown(tester.view.reset);
      final ladder = ElemAdvancedRegistry.forUnit('h1-movement')!;
      SharedPreferences.setMockInitialValues({
        'elem_course_v1:stage:${ElemAdvanced.stageId(ladder.treeId, 2)}': '1|10|1.0',
        'elem_course_v1:stage:${ElemAdvanced.stageId(ladder.treeId, 4)}': lv4Passed ? '1|10|1.0' : '0|8|1.0',
      });
      final store = ElemProgressStore(await SharedPreferences.getInstance());
      await tester.pumpWidget(ProviderScope(child: MaterialApp(
        home: ElemCourseScreen(grade: 10, store: store, enableSound: false),
      )));
      await tester.pumpAndSettle();
      final gate = find.byKey(const ValueKey('elem-bonus-h1-movement'));
      await tester.ensureVisible(gate);
      await tester.pumpAndSettle();
      expect(tester.widget<TextButton>(gate).onPressed != null, lv4Passed);
      if (lv4Passed) {
        await tester.tap(gate);
        await tester.pumpAndSettle();
        expect(find.byType(H1MovementBonusScreen), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(gate, findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('세 구조 작전을 서로 다른 순서로 해결하고 재시작한다', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 720);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: H1MovementBonusScreen()));
    Future<void> press(String ending) async {
      final button = find.byKey(ValueKey('movement-bonus-$ending'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }
    await press('flip');
    await press('slide');
    expect(find.textContaining('목표와 다른 곳'), findsOneWidget);
    await tester.tap(find.text('처음 위치로'));
    await tester.pumpAndSettle();
    await press('slide');
    await press('flip');
    expect(find.text('현재 좌표 (5, 1)'), findsOneWidget);
    await press('next');
    await press('flip');
    await press('slide');
    expect(find.text('현재 좌표 (-1, 3)'), findsOneWidget);
    await press('next');
    await press('slide');
    await press('flip');
    expect(find.text('구조 작전 완료!'), findsOneWidget);
    await press('next');
    expect(find.text('구조 작전 1 / 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
