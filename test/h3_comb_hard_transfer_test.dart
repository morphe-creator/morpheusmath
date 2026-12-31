import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_comb_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_study_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_comb.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced_study.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_advanced_study_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_coaching_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';

class _FixedRandom implements Random {
  _FixedRandom(this.index);
  final int index;
  @override int nextInt(int max) => index % max;
  @override bool nextBool() => index.isEven;
  @override double nextDouble() => .5;
}

void main() {
  test('approved H3 transfer preserves all legacy routes and 10 distinct mixed exam questions', () {
    final ladder = ElemAdvancedRegistry.forUnit('h3-comb')!;
    expect(ladder.treeId, '고3-경우-01');
    expect(identical(ladder, h3CombLadder), isTrue);
    for (final level in [2, 3, 4, 5]) {
      final step = ladder.step(level)!;
      final legacy = h3CombBaselineLadder.step(level)!;
      final plans = ElemAdvancedStudyCatalog.plans('h3-comb', step)!;
      expect(step.typeTitles.take(legacy.typeTitles.length), legacy.typeTitles);
      expect(step.guideSource, legacy.guideSource);
      expect(step.seconds, legacy.seconds);
      expect(step.level.crystalReward, legacy.level.crystalReward);
      if (level >= 4) {
        expect(identical(step, legacy), isTrue);
        continue;
      }
      expect(plans.length, level == 2 ? 5 : 3);
      expect(plans[2].guide.length, level == 2 ? 2 : 1);
      if (level == 2) {
        expect(plans[2].guide.last.title, '편지 문제와 달리 원탁은 회전부터 확인');
      }
      for (var slot = 0; slot < 3; slot++) {
        for (var seed = 0; seed < 100; seed++) {
          final a = step.gen(Random(seed), slot).problem;
          final b = legacy.gen(Random(seed), slot).problem;
          expect(a.key, b.key);
          expect(a.explanation, b.explanation);
        }
      }
      final banks = <int, Set<String>>{};
      if (level == 2) {
        for (final slot in [3, 4]) {
          expect(plans[slot].slots, [slot]);
          final coach = plans[slot].coaching!;
          expect(coach.typeId, slot == 3 ? 'h3_comb_hd_10' : 'h3_comb_hd_13');
          expect(coach.steps.length, 4);
          expect(coach.steps.where((s) => s.correctIndex == 0).length, 2);
          expect(plans[slot].guide, isNotEmpty);
          final bank = [for (var i = 0; i < 5; i++) step.gen(_FixedRandom(i), slot).problem];
          expect(bank.map((p) => p.answer), slot == 3 ? ['24','288','24','144','288'] : ['110','42','240','462','12']);
          expect(bank.every((p) => p.explanation.contains('발상 트리거')), isTrue);
          banks[slot] = bank.map((p) => p.prompt).toSet();
          expect(banks[slot]!.length, 5);
        }
      }
      final prompts = <String>{for (final bank in banks.values) ...bank};
      for (var seed = 0; seed < 300; seed++) {
        for (final excluded in [<String>{}, prompts]) {
          final exam = ElemAdvancedStudy.assessmentSet(Random(seed), step, plans, practicePrompts: excluded);
          expect(exam.length, 10);
          expect(exam.map((p) => p.prompt).toSet().length, 10);
          for (final bank in banks.values) {
            expect(exam.where((p) => bank.contains(p.prompt)).length, 2);
          }
        }
      }
    }
  });
  for (final level in [2, 3]) {
    testWidgets('H3 Lv$level coach, direct practice and mirrored assessment', (tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      SharedPreferences.setMockInitialValues({});
      final store = ElemProgressStore(await SharedPreferences.getInstance());
      final base = unitH3Comb.trees.first;
      final step = h3CombLadder.step(level)!;
      final plans = ElemAdvancedStudyCatalog.plans('h3-comb', step)!;
      final stage = ElemAdvanced.stageId(base.id, level);
      await store.saveRun(stage, passed:true, correct:10, averageSeconds:8, grade:ElemGrade.s);
      var rewardCalled = false;
      await tester.pumpWidget(ProviderScope(child:MaterialApp(home:ElemAdvancedStudyScreen(
        base:base, step:step, plans:plans, store:store, enableSound:false, practiceCount:5,
        levelLabel:'Lv $level', contentGrade:12, onAssessmentReward:(passed)async{rewardCalled=passed;return null;},
      ))));
      await tester.pumpAndSettle();
      if (level == 3) {
        expect(find.byKey(const ValueKey('elem-advanced-study-guide-3')), findsNothing);
        final direct = find.byKey(const ValueKey('elem-advanced-study-direct-2'));
        await tester.scrollUntilVisible(direct, 220);
        await tester.tap(direct);
        await tester.pumpAndSettle();
      } else {
        final guideButton = find.byKey(const ValueKey('elem-advanced-study-guide-4'));
        await tester.scrollUntilVisible(guideButton, 220);
        await tester.tap(guideButton);
        await tester.pumpAndSettle();
        expect(find.byType(ElemCoachingScreen), findsOneWidget);
        for(final s in plans[4].coaching!.steps){
          final option = find.byKey(ValueKey('elem-coaching-option-${s.correctIndex}'));
          await tester.ensureVisible(option);
          await tester.tap(option);
          await tester.pumpAndSettle();
          final next = find.byKey(const ValueKey('elem-coaching-next'));
          await tester.ensureVisible(next);
          await tester.tap(next);
          await tester.pumpAndSettle();
        }
        await tester.tap(find.byKey(const ValueKey('elem-coaching-start-practice')));
        await tester.pumpAndSettle();
      }
      final practice = tester.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));
      expect(practice.tree.id, level == 2 ? '${ElemAdvanced.stageId(base.id, 3)}/type-4' : '$stage/type-3');
      expect(practice.onRunReward, isNull);
      expect(practice.mirrorStageId, isNull);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      final examButton = find.byKey(const ValueKey('elem-advanced-study-assessment'));
      await tester.scrollUntilVisible(examButton, 220);
      await tester.tap(examButton);
      await tester.pumpAndSettle();
      final exam = tester.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));
      expect(exam.tree.id, '$stage/type-final');
      expect(exam.mirrorStageId, stage);
      await exam.onRunReward!(true);
      expect(rewardCalled, isTrue);
      expect(tester.takeException(), isNull);
    });
  }
}