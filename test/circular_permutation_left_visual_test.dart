import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_comb.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_circular_permutation_board.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';

void main() {
  final tree = unitH3Comb.trees.singleWhere((t) => t.id == '고3-경우-01');
  final lesson = tree.screens.first.lessonPlan! as ElemLessonPlan;
  test('same clockwise adjacency under rotation, not under reversal', () {
    expect(sameCircularOrder(['A','B','C','D'],['D','A','B','C']),isTrue);
    expect(sameCircularOrder(['A','B','C','D'],['A','D','C','B']),isFalse);
    expect(sameCircularOrder(['A','B','C','D'],['A','C','B','D']),isFalse);
  });
  final targets = [
    for(final step in lesson.steps)
      if(circularPermutationVisual(lesson.treeId,step.title) case final visual?) (step,visual),
  ];
  test('six live lesson titles map to six different visuals', () {
    expect(targets.map((item)=>item.$2),CircularPermutationVisual.values);
    expect(circularPermutationVisual('고3-경우-02',targets.first.$1.title),isNull);
  });
  for(final (example,visual) in targets) {
    testWidgets('live dialogue shows $visual on left', (tester) async {
      await tester.binding.setSurfaceSize(const Size(892,412));
      addTearDown(()=>tester.binding.setSurfaceSize(null));
      final plan=ElemLessonPlan(unitId:lesson.unitId,treeId:lesson.treeId,title:lesson.title,steps:[example]);
      await tester.pumpWidget(MaterialApp(home:ElemStepConceptView(title:lesson.title,plan:plan)));
      await tester.pump();
      final board=find.byType(CircularPermutationBoard);
      expect(board,findsOneWidget);
      expect(tester.widget<CircularPermutationBoard>(board).visual,visual);
      final talk=find.byKey(const ValueKey('elem-talk-scroll'));
      expect(talk,findsOneWidget);
      expect(tester.getRect(board).right,lessThan(tester.getRect(talk).left));
      expect(tester.getSize(board).height,greaterThan(100));
      final notes = find.byKey(const ValueKey('elem-chalkboard'));
      if (visual == CircularPermutationVisual.rotation) expect(notes,findsOneWidget);
      if (notes.evaluate().isNotEmpty) {
        expect(tester.getRect(notes).bottom,lessThan(tester.getRect(board).top));
        expect(MediaQuery.textScalerOf(tester.element(notes)).scale(20),closeTo(17,0.01));
      }
      expect(MediaQuery.textScalerOf(tester.element(talk)).scale(20),closeTo(20,0.01));
      expect(tester.takeException(),isNull);
    });
  }
}