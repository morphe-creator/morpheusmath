import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_prop_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_prop_hard_addon.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_set_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_set_hard_addon.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_study_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced_study.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_coaching.dart';

void main() {
  const allScripts = <ElemCoachingScript>[
    h1SetCoach02,
    h1SetCoach03,
    h1SetCoach06,
    h1SetCoach01,
    h1SetCoach04,
    h1SetCoach05,
    h1SetCoach07,
    h1PropCoach09,
    h1PropCoach10,
    h1PropCoach11,
    h1PropCoach15,
  ];

  test('Vol 04 coaching scripts: 11 types, 4 steps each, balanced 2A/2B, unique IDs', () {
    expect(allScripts.length, 11);
    final ids = <String>{};
    for (final s in allScripts) {
      expect(ids.add(s.typeId), isTrue, reason: 'duplicate typeId ${s.typeId}');
      expect(s.steps.length, 4, reason: '${s.typeId} should have 4 steps');
      final aCount = s.steps.where((st) => st.correctIndex == 0).length;
      final bCount = s.steps.where((st) => st.correctIndex == 1).length;
      expect(aCount, 2, reason: '${s.typeId} should have 2 A answers');
      expect(bCount, 2, reason: '${s.typeId} should have 2 B answers');
      for (final st in s.steps) {
        expect(st.options.length, 2);
        expect(st.horongPrompt.trim(), isNotEmpty);
        expect(st.keyTakeaway.trim(), isNotEmpty);
        for (final opt in st.options) {
          expect(opt.text.trim(), isNotEmpty);
          expect(opt.feedback.trim(), isNotEmpty);
        }
      }
    }
  });

  test('Vol 04 generators: 11 types each yield 12 distinct verified variants with clean choices', () {
    final gens = <String, dynamic Function(Random)>{
      '04-02': (r) => h1SetHardGenLv2(r, 0),
      '04-03': (r) => h1SetHardGenLv2(r, 1),
      '04-06': (r) => h1SetHardGenLv2(r, 2),
      '04-01': (r) => h1SetHardGenLv3(r, 0),
      '04-04': (r) => h1SetHardGenLv3(r, 1),
      '04-05': (r) => h1SetHardGenLv3(r, 2),
      '04-07': (r) => h1SetHardGenLv4(r),
      '04-09': (r) => h1PropHardGenLv3(r, 0),
      '04-10': (r) => h1PropHardGenLv3(r, 1),
      '04-11': (r) => h1PropHardGenLv3(r, 2),
      '04-15': (r) => h1PropHardGenLv3(r, 3),
    };

    final rng = Random(20261229);
    for (final entry in gens.entries) {
      final seen = <String>{};
      for (var k = 0; k < 250; k++) {
        final item = entry.value(rng);
        final p = item.problem;
        seen.add(p.prompt);
        expect(p.choices.length, 5, reason: '${entry.key} needs 5 choices');
        expect(p.choices.toSet().length, 5, reason: '${entry.key} duplicate choices');
        expect(p.choices.contains(p.answer), isTrue, reason: '${entry.key} answer missing');
        expect(p.prompt.contains('\uE020'), isFalse);
        expect(p.explanation.trim(), isNotEmpty);
      }
      expect(seen.length, 12, reason: '${entry.key} should have exactly 12 variants');
    }
  });

  test('h1-set and h1-prop ladders & study plans preserve slots 0..2 and append Vol 04 slots', () {
    // h1-set: Lv2 6 types, Lv3 6 types, Lv4 4 types
    expect(h1SetLadder.steps.length, 3);
    expect(h1SetLadder.steps[0].typeTitles.length, 6);
    expect(h1SetLadder.steps[1].typeTitles.length, 6);
    expect(h1SetLadder.steps[2].typeTitles.length, 4);

    final setPlansLv2 = ElemAdvancedStudyCatalog.plans(h1SetLadder.unitId, h1SetLadder.steps[0])!;
    final setPlansLv3 = ElemAdvancedStudyCatalog.plans(h1SetLadder.unitId, h1SetLadder.steps[1])!;
    final setPlansLv4 = ElemAdvancedStudyCatalog.plans(h1SetLadder.unitId, h1SetLadder.steps[2])!;
    expect(setPlansLv2.length, 6);
    expect(setPlansLv3.length, 6);
    expect(setPlansLv4.length, 4);
    for (var i = 0; i < 3; i++) {
      expect(setPlansLv2[i].guide.length, 1);
      expect(setPlansLv3[i].guide.length, 1);
      expect(setPlansLv4[i].guide.length, 1);
    }
    expect(setPlansLv2[3].coaching?.typeId, 'h1_set_hd_02');
    expect(setPlansLv2[4].coaching?.typeId, 'h1_set_hd_03');
    expect(setPlansLv2[5].coaching?.typeId, 'h1_set_hd_06');
    expect(setPlansLv3[3].coaching?.typeId, 'h1_set_hd_01');
    expect(setPlansLv3[4].coaching?.typeId, 'h1_set_hd_04');
    expect(setPlansLv3[5].coaching?.typeId, 'h1_set_hd_05');
    expect(setPlansLv4[3].coaching?.typeId, 'h1_set_hd_07');

    // h1-prop: Lv2 and Lv4 keep the existing direct route; Lv3 has 7 types.
    expect(h1PropLadder.steps.length, 3);
    expect(h1PropLadder.steps[0].typeTitles.length, 3);
    expect(h1PropLadder.steps[1].typeTitles.length, 7);
    expect(h1PropLadder.steps[2].typeTitles.length, 3);

    expect(ElemAdvancedStudyCatalog.plans(h1PropLadder.unitId, h1PropLadder.steps[0]), isNull);
    final propPlansLv3 = ElemAdvancedStudyCatalog.plans(h1PropLadder.unitId, h1PropLadder.steps[1])!;
    expect(ElemAdvancedStudyCatalog.plans(h1PropLadder.unitId, h1PropLadder.steps[2]), isNull);
    expect(propPlansLv3.length, 7);
    for (var i = 0; i < 3; i++) {
      expect(propPlansLv3[i].guide.length, 1);
    }
    expect(propPlansLv3[3].coaching?.typeId, 'h1_prop_hd_09');
    expect(propPlansLv3[4].coaching?.typeId, 'h1_prop_hd_10');
    expect(propPlansLv3[5].coaching?.typeId, 'h1_prop_hd_11');
    expect(propPlansLv3[6].coaching?.typeId, 'h1_prop_hd_15');

    // Assessment 10-question uniqueness check across 30 seeds per modified level
    final rng = Random(42);
    for (final (ladder, step) in [
      (h1SetLadder, h1SetLadder.steps[0]),
      (h1SetLadder, h1SetLadder.steps[1]),
      (h1SetLadder, h1SetLadder.steps[2]),
      (h1PropLadder, h1PropLadder.steps[1]),
    ]) {
      final plans = ElemAdvancedStudyCatalog.plans(ladder.unitId, step)!;
      for (var s = 0; s < 200; s++) {
        final qs = ElemAdvancedStudy.assessmentSet(Random(rng.nextInt(100000)), step, plans);
        final expected = ElemAdvancedStudy.assessmentQuestionCount(plans.length);
        expect(qs.length, expected);
        expect(qs.map((q) => q.prompt).toSet().length, expected, reason: '${ladder.unitId} Lv${step.level.number} repeat');
      }
    }
  });

  test('Vol 04 v2 parent ladders send every new slot to the matching type', () {
    final mapping = <(String, dynamic Function(Random, int), dynamic Function(Random))>[
      ('set2-3', h1SetLv2, (r) => h1SetHardGenLv2(r, 0)),
      ('set2-4', h1SetLv2, (r) => h1SetHardGenLv2(r, 1)),
      ('set2-5', h1SetLv2, (r) => h1SetHardGenLv2(r, 2)),
      ('set3-3', h1SetLv3, (r) => h1SetHardGenLv3(r, 0)),
      ('set3-4', h1SetLv3, (r) => h1SetHardGenLv3(r, 1)),
      ('set3-5', h1SetLv3, (r) => h1SetHardGenLv3(r, 2)),
      ('set4-3', h1SetLv4, (r) => h1SetHardGenLv4(r)),
      ('prop3-3', h1PropLv3, (r) => h1PropHardGenLv3(r, 0)),
      ('prop3-4', h1PropLv3, (r) => h1PropHardGenLv3(r, 1)),
      ('prop3-5', h1PropLv3, (r) => h1PropHardGenLv3(r, 2)),
      ('prop3-6', h1PropLv3, (r) => h1PropHardGenLv3(r, 3)),
    ];
    for (final (name, parent, child) in mapping) {
      final slot = int.parse(name.split('-').last);
      for (var seed = 0; seed < 20; seed++) {
        final actual = parent(Random(seed), slot).problem;
        final expected = child(Random(seed)).problem;
        expect(actual.prompt, expected.prompt, reason: name);
        expect(actual.answer, expected.answer, reason: name);
      }
    }
  });

  test('Vol 04 v2 corrected coaching content', () {
    final removed = h1SetCoach01.steps[2];
    expect(removed.horongPrompt, contains('모두 바르게 고른'));
    expect(removed.options[removed.correctIndex].text,
        '{1, 3, 7, 9}, {1, 4, 7, 8}, {2, 3, 6, 9}, {2, 5, 6, 7}');
    final vertex = h1PropCoach09.steps[1];
    expect(vertex.options[vertex.correctIndex].text, contains('꼭짓점 y좌표 a − 1 < 0'));
    for (final s in allScripts) {
      for (final st in s.steps) {
        final texts = [
          st.horongPrompt,
          st.keyTakeaway,
          for (final o in st.options) ...[o.text, o.feedback],
        ];
        for (final t in texts) {
          expect(t.contains('Σ'), isFalse, reason: s.typeId);
          expect(t.contains('lcm('), isFalse, reason: s.typeId);
        }
      }
    }
  });
}
