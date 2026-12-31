import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_circle_movement_hard_addon.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_inequality_hard_addon.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_line_hard_addon.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_comb_hard_addon.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_study_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced_study.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_hard_relevel_progress.dart';

// coach id -> (unit, level, type index, preserved progress id)
const expected = <String, (String, int, int, String)>{
  'h1_ineq_hd_06': ('h1-equation', 2, 2, '고1-방정식-01/adv4/type-5'),
  'h1_ineq_hd_07': ('h1-equation', 3, 5, '고1-방정식-01/adv5/type-3'),
  'h1_cnt_hd_12': ('h1-counting', 2, 2, '고1-경우-01/adv3/type-2'),
  'h1_cnt_hd_14': ('h1-counting', 3, 1, '고1-경우-01/adv3/type-3'),
  'h1_cnt_hd_15': ('h1-counting', 4, 0, '고1-경우-01/adv4/type-1'),
  'h3_comb_hd_13': ('h3-comb', 2, 4, '고3-경우-01/adv3/type-4'),
  'h1_line_hd_08': ('h1-line', 2, 5, '고1-직선-01/adv3/type-5'),
  'h1_cir_hd_12': ('h1-circle', 3, 3, '고1-원-01/adv3/type-5'),
  'h1_mov_hd_15': ('h1-movement', 3, 2, '고1-이동-05/adv5/type-2'),
};

const units = ['h1-equation', 'h1-counting', 'h3-comb', 'h1-line', 'h1-circle', 'h1-movement'];

ElemTree stub(String id) => ElemTree(
  id: id, title: 'stub', cycle: ElemCycle.applied, achievementCodes: const [],
  summary: '', screens: const [], stages: const [],
);

String key(ElemAdvancedItem x) => jsonEncode([x.problem.prompt, x.problem.answer, x.problem.choices, x.problem.explanation]);

void main() {
  test('relevelled types keep coaching, guides and original progress', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = ElemProgressStore(prefs);
    for (final e in expected.entries) {
      final (unit, level, index, saved) = e.value;
      final l = ElemAdvancedRegistry.forUnit(unit)!;
      final occurrences = <String>[];
      for (final s in l.steps) {
        final plans = ElemAdvancedStudyCatalog.plans(unit, s);
        if (plans == null) continue;
        for (var i = 0; i < plans.length; i++) {
          if (plans[i].coaching?.typeId == e.key) occurrences.add('${s.level.number}:$i');
        }
      }
      expect(occurrences, ['$level:$index'], reason: e.key);
      final step = l.step(level)!;
      final plan = ElemAdvancedStudyCatalog.plans(unit, step)![index];
      final base = stub(l.treeId);
      expect(step.typeTitles[index], plan.coaching!.problemTitle, reason: e.key);
      final practice = ElemAdvancedStudy.practice(base, step, index, plan);
      expect(practice.id, saved, reason: e.key);
      expect(practice.stages.single.id, saved, reason: e.key);
      expect(ElemConceptOx.advancedStageId(l.treeId, level, index), '$saved/ox');

      await store.saveRun(saved, passed: true, correct: 4, averageSeconds: 10, grade: ElemGrade.a);
      expect(store.passed(practice.id), isTrue);
      await store.saveRun(practice.id, passed: true, correct: 5, averageSeconds: 9, grade: ElemGrade.s);
      expect(store.stage(saved)!.bestCorrect, 5);
    }
  });

  test('moved generators return the original questions', () {
    final sources = <String, ElemAdvancedItem Function(Random)>{
      'h1_ineq_hd_06': (r) => h1IneqGenLv4(r, 2),
      'h1_ineq_hd_07': (r) => h1IneqGenLv5(r),
      'h3_comb_hd_13': (r) => h3CombHardGenLv3(r),
      'h1_line_hd_08': (r) => h1LineHardGenLv2(r, 1),
      'h1_cir_hd_12': (r) => h1CircleHardGenLv5(r, 0),
      'h1_mov_hd_15': (r) => h1MovHardGenLv5(r),
    };
    for (final e in sources.entries) {
      final (unit, level, index, _) = expected[e.key]!;
      final step = ElemAdvancedRegistry.forUnit(unit)!.step(level)!;
      final plan = ElemAdvancedStudyCatalog.plans(unit, step)![index];
      for (var seed = 0; seed < 20; seed++) {
        expect(key(step.gen(Random(seed), plan.slots.first)), key(e.value(Random(seed))), reason: e.key);
      }
    }
    final h3 = ElemAdvancedRegistry.forUnit('h3-comb')!;
    final moved = ElemAdvancedStudyCatalog.plans('h3-comb', h3.step(2)!)![4];
    expect(moved.guide, same(h3CombHardGuide13));
  });

  test('all affected levels have unique progress keys and distinct assessments', () {
    final allKeys = <String>{};
    final rows = <Map<String, Object>>[];
    for (final unit in units) {
      final l = ElemAdvancedRegistry.forUnit(unit)!;
      final levels = l.steps.map((s) => s.level.number).toList();
      expect(levels, [for (var i = 0; i < levels.length; i++) i + 2], reason: unit);
      final base = stub(l.treeId);
      for (final step in l.steps) {
        final lv = step.level.number;
        final reason = '$unit Lv$lv';
        final plans = ElemAdvancedStudyCatalog.plans(unit, step);
        if (plans == null) continue;
        expect(plans.length, step.typeTitles.length, reason: reason);
        final pool = <String>{};
        for (var i = 0; i < plans.length; i++) {
          expect(plans[i].coaching?.typeId, isNot('h1_cir_hd_10'));
          final id = ElemAdvancedStudy.practice(base, step, i, plans[i]).id;
          expect(allKeys.add(id), isTrue, reason: 'duplicate progress key $id');
          expect(id, isNot('고1-원-01/adv3/type-4'));
          for (final slot in plans[i].slots) {
            for (var seed = 0; seed < 60; seed++) {
              pool.add(step.gen(Random(seed), slot).problem.prompt);
            }
          }
        }
        var minCount = 1000;
        var duplicates = 0;
        for (var seed = 0; seed < 200; seed++) {
          final exam = ElemAdvancedStudy.assessmentSet(Random(seed), step, plans);
          minCount = min(minCount, exam.length);
          if (exam.map((p) => p.prompt).toSet().length != exam.length) duplicates++;
        }
        rows.add({'unit': unit, 'level': lv, 'types': plans.length, 'sampledPool': pool.length, 'assessment': minCount, 'duplicateRuns': duplicates});
      }
    }
    // ignore: avoid_print
    print(jsonEncode(rows));
    for (final row in rows) {
      expect(row['sampledPool'] as int, greaterThanOrEqualTo(10), reason: jsonEncode(row));
      expect(row['assessment'] as int, greaterThanOrEqualTo(10), reason: jsonEncode(row));
      expect(row['duplicateRuns'], 0, reason: jsonEncode(row));
    }
    expect(ElemHardRelevelProgress.aliases.length, 8);
  });
}
