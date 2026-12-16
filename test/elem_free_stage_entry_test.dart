import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_subunit_popup.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final (grade, label) in [(1, '초등'), (7, '중등'), (10, '고등')]) {
    testWidgets('$label: 실제 유형명이 보이고 첫 유형을 건너뛰어 시작, 최고 등급은 왼쪽', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1200, 1600);
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final store = await ElemProgressStore.open();
      final unit = ElemCourses.forGrade(grade)!.units.firstWhere(
        (u) => u.trees.any((t) => t.stages.length > 1),
      );
      final tree = unit.trees.firstWhere((t) => t.stages.length > 1);
      final id = tree.stages.last.id;
      ElemSubunitChoice? selected;
      await tester.pumpWidget(MaterialApp(
        home: Builder(builder: (context) => Scaffold(
          body: TextButton(
            key: const ValueKey('show-stages'),
            onPressed: () async => selected = await showElemSubunitPopup(
              context: context, unit: unit, tree: tree, store: store, unitDone: false,
            ),
            child: const Text('유형 선택'),
          ),
        )),
      ));
      final open = find.byKey(const ValueKey('show-stages'));
      await tester.tap(open);
      await tester.pumpAndSettle();
      final stage = find.byKey(ValueKey('elem-stage-$id'));
      await tester.ensureVisible(stage);
      await tester.pumpAndSettle();
      expect(find.textContaining('앞 유형을 통과하면'), findsNothing);
      expect(find.byIcon(Icons.help_outline), findsNothing);
      expect(find.byKey(ValueKey('elem-stage-grade-$id')), findsNothing);
      await tester.tap(stage);
      await tester.pumpAndSettle();
      expect(selected?.step, ElemSubunitStep.stage);
      expect(selected?.index, tree.stages.length - 1);
      expect(store.attempted(tree.stages.first.id), isFalse);

      await store.saveRun(id, passed: false, correct: 8, averageSeconds: 6, grade: ElemGrade.b);
      await store.saveRun(id, passed: false, correct: 3, averageSeconds: 8, grade: ElemGrade.d);
      await tester.tap(open);
      await tester.pumpAndSettle();
      final badge = find.byKey(ValueKey('elem-stage-grade-$id'));
      expect(find.descendant(of: badge, matching: find.text('B')), findsOneWidget);
      expect(tester.getCenter(badge).dx, lessThan(tester.getCenter(stage).dx));
      expect(tester.takeException(), isNull);
    });
  }
}
