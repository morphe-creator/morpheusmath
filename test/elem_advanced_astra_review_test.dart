import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_study_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced_study.dart';

void main() {
  test('Astra comparison generators keep exactly one correct option', () {
    const reviewed = [
      'h3-stat',
      'h2-limit',
      'h2-absfn',
      'h3-seqlim',
      'h3-diff2',
      'h3-vec',
      'h3-prob',
      'h3-comb',
      'h3-conic',
      'h3-space',
      'h3-integ2',
    ];
    const comparisons = {
      '풀이 1만 옳다.',
      '풀이 2만 옳다.',
      '두 풀이 모두 옳다.',
      '두 풀이 모두 옳지 않다.',
    };
    var count = 0;
    for (final unit in reviewed) {
      for (final step in ElemAdvancedRegistry.forUnit(unit)!.steps) {
        for (var seed = 0; seed < 24; seed++) {
          for (var slot = 0; slot < step.typeTitles.length; slot++) {
            final p = step.gen(Random(seed * 77 + slot), slot).problem;
            final c = p.choices;
            if (c == null || !c.any(comparisons.contains)) continue;
            count++;
            expect(c, unorderedEquals(comparisons), reason: unit);
            expect(c.where(p.isCorrect), hasLength(1), reason: p.prompt);
          }
        }
      }
    }
    expect(count, greaterThan(100));
  });

  test('series questions keep their independence condition', () {
    final step = ElemAdvancedRegistry.forUnit(
      'h3-prob',
    )!.steps.singleWhere((s) => s.level.number == 4);
    var count = 0;
    for (var seed = 0; seed < 100; seed++) {
      final p = step.gen(Random(seed), 1).problem;
      if (!p.prompt.contains('두 팀 A, B')) continue;
      count++;
      expect(p.prompt, contains('각 경기의 결과는 서로 독립'));
    }
    expect(count, greaterThan(0));
  });

  test(
    'test prefers fresh questions after practice in the same study screen',
    () {
      final ladder = ElemAdvancedRegistry.forUnit('h3-diff2')!;
      final step = ladder.steps.first;
      final base = ElemCourses.forGrade(12)!.treeById(ladder.treeId)!;
      final plans = ElemAdvancedStudyCatalog.plans('h3-diff2', step)!;
      final initial = ElemAdvancedStudy.assessmentSet(Random(17), step, plans);
      final shared = <String>{};
      // Record a real practice draw and use the initial exam as an adversarial
      // previously seen set. We only assert exact-prompt overlap, not similarity.
      ElemAdvancedStudy.practice(
        base,
        step,
        2,
        plans[2],
        onPrompt: shared.add,
      ).stages.single.gen(Random(32), 0);
      expect(shared, hasLength(1));
      shared.addAll(initial.map((p) => p.prompt));
      final fresh = ElemAdvancedStudy.assessmentSet(
        Random(17),
        step,
        plans,
        practicePrompts: shared,
      );
      expect(fresh, hasLength(10));
      expect(fresh.map((p) => p.prompt).toSet(), hasLength(10));
      expect(fresh.every((p) => !shared.contains(p.prompt)), isTrue);
    },
  );
}
