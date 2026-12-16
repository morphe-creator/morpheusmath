import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_fn_advanced.dart';

void main() {
  test('유리함수 심화 사분면 해설의 구간과 부호가 실제 그래프와 맞는다', () {
    final equation = RegExp(
      r'^함수 y = \{(−?\d*)x(?: ([+−]) (\d+))?/x ([+−]) (\d+)\}에 대하여',
    );
    final row = RegExp(
      r'^(.+): \(([+−]), ([+−])\) → 제([1-4])사분면$',
      multiLine: true,
    );
    var checked = 0;
    var overlap = 0;
    var fractional = 0;
    for (var seed = 0; seed < 200; seed++) {
      final p = h1FnLv3(Random(seed), 0).problem;
      if (!p.prompt.contains('사분면을 지나지 않는다.')) continue;
      final m = equation.firstMatch(p.prompt);
      expect(m, isNotNull, reason: p.prompt);
      final q = switch (m![1]!) {
        '' => 1,
        '−' => -1,
        final s => int.parse(s.replaceAll('−', '-')),
      };
      final b = (m[2] == '−' ? -1 : 1) * int.parse(m[3] ?? '0');
      final pole = (m[4] == '−' ? 1 : -1) * int.parse(m[5]!);
      final rows = row.allMatches(p.explanation).toList();
      expect(rows, hasLength(b == 0 ? 3 : 4), reason: p.explanation);
      expect(rows.map((r) => r[1]!).toSet(), hasLength(rows.length));
      final seen = <int>{};
      // 원래 식에 조밀하게 샘플을 대입해 해설과 독립적으로 사분면을 확인한다.
      for (var x = -1200; x <= 1200; x++) {
        final numerator = q * x + 120 * b;
        final denominator = x - 120 * pole;
        if (x == 0 || numerator == 0 || denominator == 0) continue;
        final yPositive = numerator.sign == denominator.sign;
        seen.add(x > 0 ? (yPositive ? 1 : 4) : (yPositive ? 2 : 3));
      }
      expect(rows.map((r) => int.parse(r[4]!)).toSet(), seen);
      for (final r in rows) {
        final xPositive = r[2] == '+';
        final yPositive = r[3] == '+';
        expect(
          int.parse(r[4]!),
          xPositive ? (yPositive ? 1 : 4) : (yPositive ? 2 : 3),
        );
      }
      expect(p.explanation, contains('y축'));
      expect(p.explanation, contains('수직 점근선(함숫값 없음)'));
      expect(p.explanation, contains('x절편의 x좌표'));
      if (b == 0) {
        expect(p.explanation, contains('0은 한 번만 경계로'));
        overlap++;
      }
      if (b % q != 0) {
        expect(p.explanation, matches(RegExp(r'\{\d+/\d+\}')));
        fractional++;
      }
      checked++;
    }
    expect(checked, greaterThan(30));
    expect(overlap, greaterThan(0));
    expect(fractional, greaterThan(0));
  });
}
