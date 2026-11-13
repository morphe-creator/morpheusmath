import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

void main() {
  test('함수 일반 개념 객관식 정답 자리는 1~5번에 고르게 퍼진다', () {
    final slots = <int>{};
    for (var n = 23; n <= 30; n++) {
      for (final raw in HighFunctionTheoryPages.pagesFor('H-FN-$n')) {
        final mc = TheoryMcPage.tryParse(raw);
        if (mc == null) continue;
        slots.add(mc.correctIndex);
        expect(mc.explanation.contains('정답은 '), isFalse, reason: 'H-FN-$n');
      }
    }
    expect(slots, {0, 1, 2, 3, 4});
  });

  test('H-FN-26/28/30은 한 회차에서 정답 번호가 쏠리지 않는다', () {
    for (final id in ['H-FN-26', 'H-FN-28', 'H-FN-30']) {
      final byCount = <int, List<int>>{};
      for (var seed = 0; seed < 20; seed++) {
        final problems = HighFunctionProblemGenerator(
          random: Random(seed),
        ).generate(id, 20);
        expect(problems, hasLength(20), reason: id);
        final perSet = <int, List<int>>{};
        for (final p in problems) {
          final k = RegExp(r'^\d+\. ', multiLine: true)
              .allMatches(p.question)
              .length;
          final a = int.parse(p.answer);
          expect(a >= 1 && a <= k, isTrue, reason: '$id $a/$k');
          (perSet[k] ??= List.filled(k, 0))[a - 1]++;
          (byCount[k] ??= List.filled(k, 0))[a - 1]++;
        }
        for (final entry in perSet.entries) {
          final c = entry.value;
          expect(
            c.reduce(max) - c.reduce(min) <= 1,
            isTrue,
            reason: '$id seed $seed k=${entry.key} $c',
          );
        }
      }
      final five = byCount[5]!;
      expect(five.every((c) => c > 0), isTrue, reason: '$id $five');
    }
  });
}