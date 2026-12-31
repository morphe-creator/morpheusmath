import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_fn_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_fn_hard_addon.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_study_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced_study.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_coaching.dart';

void main() {
  const allScripts = <ElemCoachingScript>[
    h1FnCoach04,
    h1FnCoach08,
    h1FnCoach12,
    h1FnCoach13,
    h1FnCoach05,
    h1FnCoach06,
    h1FnCoach10,
    h1FnCoach14,
    h1FnCoach02,
    h1FnCoach03,
  ];

  test('Vol 05 coaching scripts: 10 types, 4 steps each, balanced 2A/2B, unique IDs', () {
    expect(allScripts.length, 10);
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

  test('Vol 05 generators: 10 types each yield 12 distinct variants with clean choices', () {
    final gens = <String, ElemAdvancedItem Function(Random)>{
      '05-04': (r) => h1FnHardGenLv2(r, 0),
      '05-08': (r) => h1FnHardGenLv2(r, 1),
      '05-12': (r) => h1FnHardGenLv2(r, 2),
      '05-13': (r) => h1FnHardGenLv2(r, 3),
      '05-05': (r) => h1FnHardGenLv3(r, 0),
      '05-06': (r) => h1FnHardGenLv3(r, 1),
      '05-10': (r) => h1FnHardGenLv3(r, 2),
      '05-14': (r) => h1FnHardGenLv3(r, 3),
      '05-02': (r) => h1FnHardGenLv4(r, 0),
      '05-03': (r) => h1FnHardGenLv4(r, 1),
    };

    final rng = Random(20261229);
    for (final entry in gens.entries) {
      final seen = <String>{};
      for (var k = 0; k < 250; k++) {
        final p = entry.value(rng).problem;
        seen.add(p.prompt);
        expect(p.choices, isNotNull, reason: '${entry.key} choices');
        expect(p.choices!.length, 5, reason: '${entry.key} needs 5 choices');
        expect(p.choices!.toSet().length, 5, reason: '${entry.key} duplicate choices');
        expect(p.choices!.contains(p.answer), isTrue, reason: '${entry.key} answer missing');
        expect(p.explanation.trim(), isNotEmpty);
        expect(p.prompt.contains('^'), isFalse, reason: p.prompt);
      }
      expect(seen.length, 12, reason: '${entry.key} should have exactly 12 variants');
    }
  });

  test('h1-fn ladder preserves slots 0..2 and appends Vol 05 slots', () {
    expect(h1FnLadder.unitId, 'h1-fn');
    expect(h1FnLadder.treeId, '고1-함수-01');
    expect(h1FnLadder.steps.length, 3);
    expect(h1FnLadder.steps[0].typeTitles.length, 7);
    expect(h1FnLadder.steps[1].typeTitles.length, 7);
    expect(h1FnLadder.steps[2].typeTitles.length, 5);
    expect(h1FnLadder.steps[0].typeTitles.take(3).toList(), ['ㄱ·ㄴ·ㄷ 합성 · 역함수', '구간별 함수의 일대일대응', '풀이 1 vs 풀이 2 역함수 값']);
    expect(h1FnLadder.steps[1].typeTitles.take(3).toList(), ['ㄱ·ㄴ·ㄷ 유리함수', '감소함수와 역함수의 교점', '접하는 직선과 판별식']);
    expect(h1FnLadder.steps[2].typeTitles.take(3).toList(), ['ㄱ·ㄴ·ㄷ 무리함수 · 역함수', '두 점에서 만나는 기울기 범위', '조건을 만족하는 함수의 개수']);

    final lv2 = ElemAdvancedStudyCatalog.plans(h1FnLadder.unitId, h1FnLadder.steps[0])!;
    final lv3 = ElemAdvancedStudyCatalog.plans(h1FnLadder.unitId, h1FnLadder.steps[1])!;
    final lv4 = ElemAdvancedStudyCatalog.plans(h1FnLadder.unitId, h1FnLadder.steps[2])!;
    expect(lv2.length, 7);
    expect(lv3.length, 7);
    expect(lv4.length, 5);
    for (var i = 0; i < 3; i++) {
      expect(lv2[i].slots, [i]);
      expect(lv3[i].slots, [i]);
      expect(lv4[i].slots, [i]);
      expect(lv2[i].guide.length, 1);
      expect(lv3[i].guide.length, 1);
      expect(lv4[i].guide.length, 1);
    }
    expect(lv2[3].coaching?.typeId, 'h1_fn_hd_04');
    expect(lv2[4].coaching?.typeId, 'h1_fn_hd_08');
    expect(lv2[5].coaching?.typeId, 'h1_fn_hd_12');
    expect(lv2[6].coaching?.typeId, 'h1_fn_hd_13');
    expect(lv3[3].coaching?.typeId, 'h1_fn_hd_05');
    expect(lv3[4].coaching?.typeId, 'h1_fn_hd_06');
    expect(lv3[5].coaching?.typeId, 'h1_fn_hd_10');
    expect(lv3[6].coaching?.typeId, 'h1_fn_hd_14');
    expect(lv4[3].coaching?.typeId, 'h1_fn_hd_02');
    expect(lv4[4].coaching?.typeId, 'h1_fn_hd_03');

    expect(ElemAdvancedStudy.assessmentQuestionCount(7), 14);
    expect(ElemAdvancedStudy.assessmentQuestionCount(5), 10);
  });

  test('existing slots still generate the original three types', () {
    final rng = Random(7);
    for (var slot = 0; slot < 3; slot++) {
      final a = h1FnLv2(rng, slot).problem.prompt;
      final b = h1FnLv2(rng, slot + 7).problem.prompt;
      expect(a, isNotEmpty);
      expect(b, isNotEmpty);
    }
    final oldLv2 = <String>{};
    final newLv2 = <String>{};
    for (var k = 0; k < 80; k++) {
      for (var slot = 0; slot < 3; slot++) {
        oldLv2.add(h1FnLv2(rng, slot).problem.prompt);
      }
      for (var slot = 3; slot < 7; slot++) {
        newLv2.add(h1FnLv2(rng, slot).problem.prompt);
      }
    }
    expect(oldLv2.intersection(newLv2), isEmpty);
  });
}
