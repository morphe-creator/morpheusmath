import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_equation_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_study_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_equation.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced_study.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_advanced_study_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_coaching_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';

const ids = <int, List<String>>{
  2: ['h1_eq_hd_09', 'h1_ineq_hd_03', 'h1_ineq_hd_06'],
  3: ['h1_eq_hd_08', 'h1_eq_hd_10', 'h1_eq_hd_12', 'h1_ineq_hd_01', 'h1_ineq_hd_04', 'h1_ineq_hd_07'],
  4: ['h1_eq_hd_11', 'h1_eq_hd_13', 'h1_ineq_hd_02', 'h1_ineq_hd_05'],
  5: ['h1_eq_hd_14', 'h1_eq_hd_15'],
};

void main() {
  test('exact level slots, old IDs, 35 variants, and balanced coaching', () {
    final ladder = ElemAdvancedRegistry.forUnit('h1-equation')!;
    final base = unitH1Equation.trees.first;
    expect(ladder, same(h1EquationLadder));
    expect(ladder.treeId, base.id);
    var newTypes = 0;
    final allNewPrompts = <String>{};
    final allOldPrompts = <String>{};
    for (final e in ids.entries) {
      final step = ladder.step(e.key)!;
      final plans = ElemAdvancedStudyCatalog.plans(ladder.unitId, step)!;
      expect(plans.length, e.value.length);
      expect(step.typeTitles.length, e.value.length);
      expect(plans.map((p) => p.coaching!.typeId), orderedEquals(e.value));
      expect(ElemAdvanced.parseStageId(ElemAdvanced.stageId(base.id, e.key)), (base.id, e.key));
      expect(ElemAdvancedStudy.assessmentId(base, step), '${base.id}/adv${e.key}/type-final');
      for (var i = 0; i < plans.length; i++) {
        final plan = plans[i];
        expect(plan.slots, [i]);
        final preserved = <String, String>{
          'h1_ineq_hd_06': '${base.id}/adv4/type-5',
          'h1_ineq_hd_07': '${base.id}/adv5/type-3',
        };
        expect(ElemAdvancedStudy.practice(base, step, i, plan).id,
            preserved[e.value[i]] ?? '${base.id}/adv${e.key}/type-${i+1}');
        final seen = <String>{};
        for (var seed = 0; seed < 128; seed++) {
          final p = step.gen(Random(seed), i).problem;
          seen.add(p.prompt);
          expect(p.choices!.length, 5);
          expect(p.choices!.toSet().length, 5);
          expect(p.choices, contains(p.answer));
          expect(p.explanation, isNotEmpty);
          expect(p.prompt.contains('\uFFFD'), isFalse);
        }
        expect(seen.length, 5);
        if (e.value[i].startsWith('h1_ineq')) {
          newTypes++;
          allNewPrompts.addAll(seen);
          final coach = plan.coaching!;
          expect(coach.steps.length, 4);
          expect(coach.steps.where((s) => s.correctIndex == 0).length, 2);
          expect(coach.steps.where((s) => s.correctIndex == 1).length, 2);
          for (final s in coach.steps) {
            expect(s.options.map((o) => o.label), orderedEquals(['A','B']));
            expect(s.options.every((o) => o.text.isNotEmpty && o.feedback.isNotEmpty), isTrue);
          }
        } else {
          allOldPrompts.addAll(seen);
        }
      }
      for (var seed=0; seed<10; seed++) {
        final exam = ElemAdvancedStudy.assessmentSet(Random(seed), step, plans);
        expect(exam.length, e.key == 3 ? 12 : 10);
        expect(exam.map((p) => p.prompt).toSet().length, e.key == 3 ? 12 : 10);
      }
    }
    expect(newTypes, 7);
    expect(allNewPrompts.length, 35);
    expect(allNewPrompts.intersection(allOldPrompts), isEmpty);
  });

  testWidgets('new inequality guide opens, answers all four steps, then real practice', (tester) async {
    tester.view.physicalSize = const Size(1280,720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    final step = h1EquationLadder.step(2)!;
    final plans = ElemAdvancedStudyCatalog.plans('h1-equation', step)!;
    final base = unitH1Equation.trees.first;
    await tester.pumpWidget(MaterialApp(home: ElemAdvancedStudyScreen(
      base: base, step: step, plans: plans, store: null, enableSound: false,
      practiceCount: 5, levelLabel: 'Lv 2', contentGrade: 10,
    )));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('elem-advanced-study-guide-1')));
    await tester.pumpAndSettle();
    expect(find.byType(ElemCoachingScreen), findsOneWidget);
    for (final s in plans[1].coaching!.steps) {
      await tester.tap(find.byKey(ValueKey('elem-coaching-option-${s.correctIndex}')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('elem-coaching-feedback')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('elem-coaching-next')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const ValueKey('elem-coaching-summary')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('elem-coaching-start-practice')));
    await tester.pumpAndSettle();
    expect(find.byType(ElemPracticeScreen), findsOneWidget);
    expect(tester.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen)).tree.id, '${base.id}/adv2/type-2');
    expect(tester.takeException(), isNull);
  });
}
