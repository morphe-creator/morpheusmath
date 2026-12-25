import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_integer_abs_intersection_gap.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_study_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced_study.dart';

void main() {
  test('10 fixed original IDs have independently verified integer counts, including zero', () {
    final expected = [6,4,5,6,3,4,6,0,4,5];
    expect(m1AbsIntersectionCases.map((c)=>c.id).toSet().length, 10);
    expect(m1AbsIntersectionCases[3].integers, [-2,-1,1,2,3,4]);
    expect(m1AbsIntersectionCases.map((c)=>c.integers.join(',')).toSet(), hasLength(10));
    for (final (i,c) in m1AbsIntersectionCases.indexed) {
      final actual = <int>[];
      // Independent split into negative and positive intervals, not abs(n).
      for (var n=-20; n<=20; n++) {
        final x=2*n;
        final lower = c.li ? x>=c.lo : x>c.lo;
        final upper = c.ri ? x<=c.hi : x<c.hi;
        final negative = (c.bi ? x>=-c.b : x>-c.b) && (c.ai ? x<=-c.a : x<-c.a);
        final positive = (c.ai ? x>=c.a : x>c.a) && (c.bi ? x<=c.b : x<c.b);
        if(lower && upper && (negative || positive)) actual.add(n);
      }
      final p=c.item().problem;
      expect(c.integers,actual,reason:c.id);
      expect(actual.length,expected[i],reason:c.id);
      expect(p.answer,'${expected[i]}');
      expect(p.isCorrect('${expected[i]}'),isTrue);
      expect(p.isCorrect('${expected[i]+1}'),isFalse);
      expect(p.choices,isNull);
      expect(p.explanation,contains('발상 트리거'));
    }
  });
  test('type 6 registered with separate guide and 12-question balanced exam', () {
    final l=ElemAdvancedRegistry.forUnit('m1-integer')!;
    final step=l.step(3)!;
    expect(step.typeTitles.length,6);
    final plans=ElemAdvancedStudyCatalog.plans(l.unitId,step)!;
    expect(plans.length,6);
    expect(plans[5].guide.single.title,contains('공통 정수'));
    final prompts=m1AbsIntersectionCases.map((c)=>c.prompt).toSet();
    final generated=<String>{};
    for (var seed=0; seed<300; seed++) {
      final p=step.gen(Random(seed),5).problem;
      expect(prompts,contains(p.prompt));
      generated.add(p.prompt);
      final exam=ElemAdvancedStudy.assessmentSet(Random(seed),step,plans);
      expect(exam.length,12);
      expect(exam.map((p)=>p.prompt).toSet().length,12);
      expect(exam.where((p)=>prompts.contains(p.prompt)).length,2);
    }
    expect(generated,prompts);
  });
}
