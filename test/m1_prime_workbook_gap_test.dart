import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

void main() {
  test('중1 심화 M1-PRIME-L3-GCD-INTERVAL-01: 앱 등록과 구간 정답', () {
    final ladder = ElemAdvancedRegistry.forUnit('m1-prime')!;
    final step = ladder.steps.singleWhere((s) => s.level == ElemAdvancedLevel.deep);
    expect(ladder.treeId, '중1-소인-01');
    expect(step.guideSource, contains('최소공배수가 없고'));
    final format = RegExp(r'^(\d+) 이상 (\d+) 이하의 자연수 x 중 두 수 (\d+), x의 최대공약수가 (\d+)인 경우는 몇 개인가\?$');
    var variants = 0;
    var lowerEndpointAccepted = 0;
    var upperEndpointExcluded = 0;
    for (var seed = 0; seed < 300; seed++) {
      final problem = step.gen(Random(seed), 1).problem;
      final match = format.firstMatch(problem.prompt);
      if (match == null) continue;
      variants++;
      final lo = int.parse(match[1]!);
      final hi = int.parse(match[2]!);
      final known = int.parse(match[3]!);
      final target = int.parse(match[4]!);
      var actual = 0;
      for (var x = lo; x <= hi; x++) {
        final accepted = known.gcd(x) == target;
        if (accepted) actual++;
        if (x == lo && accepted) lowerEndpointAccepted++;
        if (x == hi && !accepted) upperEndpointExcluded++;
      }
      expect(problem.answer, '$actual', reason: problem.prompt);
      expect(problem.choices, isNull);
      expect(problem.explanation, contains('발상 트리거'));
    }
    expect(variants, greaterThan(50));
    expect(lowerEndpointAccepted, greaterThan(0));
    expect(upperEndpointExcluded, greaterThan(0));
  });
}
