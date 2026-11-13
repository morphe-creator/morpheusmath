import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_levels.dart';

void main() {
  final g = MathProblemGenerator();

  test('H-CPX-12 가 절댓값 다음·응용 전에 배치', () {
    // 줄기: …곱셈(04) → 켤레(13) → 나눗셈(14) → |z|(15) → 제곱부호(12) → 응용(05)…
    final byId = {for (final l in highComplexSkillLevels) l.id: l};
    expect(byId['H-CPX-04']!.levelNumber, lessThan(byId['H-CPX-13']!.levelNumber));
    expect(byId['H-CPX-15']!.levelNumber, lessThan(byId['H-CPX-12']!.levelNumber));
    expect(byId['H-CPX-12']!.levelNumber, lessThan(byId['H-CPX-05']!.levelNumber));
    expect(byId['H-CPX-12']!.titleKo, contains('제곱'));
  });

  test('H-CPX-12 제곱·양음 객관식 풀', () {
    final ps = g.generate('H-CPX-12', 18);
    expect(ps.length, 18);
    for (final p in ps) {
      expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
      expect(p.question.contains('1.'), isTrue);
      expect(p.question.contains('4.'), isTrue);
      expect(p.explanation, isNotEmpty);
    }
    // 유형 다양성: 제곱 계산 / 순실수·순허수 / 양음 아님
    final allQ = ps.map((p) => p.question).join('\n');
    expect(allQ.contains('²') || allQ.contains('제곱'), isTrue);
    expect(
      allQ.contains('순실수') ||
          allQ.contains('순허수') ||
          allQ.contains('양수') ||
          allQ.contains('음수'),
      isTrue,
    );
  });
}
