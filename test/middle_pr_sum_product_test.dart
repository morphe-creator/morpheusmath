import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_probability_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';

void main() {
  test('M-PR-03 sum rule generates middle-school level problems', () {
    final gen = MiddleProbabilityProblemGenerator();
    final ps = gen.generate('M-PR-03', 20);
    expect(ps.length, 20);
    for (final p in ps) {
      expect(
        p.explanation.contains('합의 법칙') || p.explanation.contains('더하기'),
        isTrue,
        reason: p.question,
      );
      expect(p.question.contains('이웃'), isFalse, reason: p.question);
      expect(p.explanation.contains('C('), isFalse);
      expect(RegExp(r'\d!').hasMatch(p.explanation), isFalse);
    }
  });

  test('M-PR-04 product rule generates middle-school level problems', () {
    final gen = MiddleProbabilityProblemGenerator();
    final ps = gen.generate('M-PR-04', 20);
    expect(ps.length, 20);
    for (final p in ps) {
      expect(
        p.explanation.contains('곱의 법칙') || p.explanation.contains('×'),
        isTrue,
        reason: p.question,
      );
      expect(p.question.contains('이웃'), isFalse, reason: p.question);
      expect(p.explanation.contains('C('), isFalse);
      expect(RegExp(r'\d!').hasMatch(p.explanation), isFalse);
    }
  });

  test('MathProblemGenerator routes M-PR-03/04 to probability generator', () {
    final gen = MathProblemGenerator();
    final a = gen.generate('M-PR-03', 5);
    final b = gen.generate('M-PR-04', 5);
    expect(a.length, 5);
    expect(b.length, 5);
  });
}
