import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_prob.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_stat.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_probability_reference.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';

void main() {
  for (final (unit, treeId, target) in [
    (unitH3Prob, '고3-확률-02', ElemProbabilityReference.overlap),
    (unitH3Prob, '고3-확률-03', ElemProbabilityReference.conditional),
    (unitH3Prob, '고3-확률-05', ElemProbabilityReference.positions),
    (unitH3Stat, '고3-통계-03', ElemProbabilityReference.density),
  ]) {
    final tree = unit.trees.singleWhere((t) => t.id == treeId);
    final lesson = tree.screens.first.lessonPlan! as ElemLessonPlan;
    final matches = lesson.steps.where(
      (s) => elemProbabilityReferenceFor(treeId, s.title) == target,
    );
    testWidgets('real $treeId opens its illustration beside the ink toggle', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(892, 412));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final plan = ElemLessonPlan(
        unitId: lesson.unitId,
        treeId: treeId,
        title: lesson.title,
        steps: [matches.first],
      );
      await tester.pumpWidget(
        MaterialApp(
          home: ElemStepConceptView(title: lesson.title, plan: plan),
        ),
      );
      await tester.pumpAndSettle();
      final ref = find.byKey(const ValueKey('elem-probability-reference'));
      final ink = find.byKey(const ValueKey('elem-ink-toggle'));
      expect(ref, findsOneWidget);
      expect(tester.getCenter(ref).dy, tester.getCenter(ink).dy);
      expect(tester.getCenter(ref).dx, greaterThan(tester.getCenter(ink).dx));
      await tester.tap(ref);
      await tester.pumpAndSettle();
      expect(find.text(target.title), findsOneWidget);
      expect(find.bySemanticsLabel(target.diagramLabel), findsOneWidget);
      await tester.tap(find.text('닫기'));
      await tester.pumpAndSettle();
      expect(find.text(target.title), findsNothing);
      expect(ref, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test('reference only maps to deliberately authored lesson steps', () {
    expect(elemProbabilityReferenceFor('고3-확률-03', '점검: 검사 양성률'), isNull);
    expect(elemProbabilityReferenceFor('고3-경우-01', '원순열의 뜻'), isNull);
    expect(elemProbabilityReferenceFor('고3-통계-03', '실생활 정규분포 확률'), isNull);
  });
}
