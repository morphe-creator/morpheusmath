import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_probability_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_probability_problem_generator.dart';

void main() {
  test('all 17 middle probability levels exist', () {
    expect(middleProbabilitySkillLevels.length, 17);
    for (var i = 0; i < middleProbabilitySkillLevels.length; i++) {
      final level = middleProbabilitySkillLevels[i];
      expect(level.id, 'M-PR-${(i + 1).toString().padLeft(2, '0')}');
    }
  });

  test('M-PR-01~15 generate without advanced permutation notation', () {
    final gen = MiddleProbabilityProblemGenerator();
    for (var i = 1; i <= 15; i++) {
      final id = 'M-PR-${i.toString().padLeft(2, '0')}';
      final ps = gen.generate(id, 12);
      expect(ps.length, greaterThanOrEqualTo(6), reason: id);
      for (final p in ps) {
        expect(p.explanation.trim().length, greaterThan(10), reason: id);
        // 고등 표기 지양 (nCr, nPr, n!)
        expect(p.explanation.contains('C('), isFalse, reason: p.question);
        expect(RegExp(r'\dP\d').hasMatch(p.explanation), isFalse);
        expect(RegExp(r'\d!').hasMatch(p.explanation), isFalse,
            reason: p.explanation);
        expect(p.explanation.contains('P('), isFalse, reason: p.explanation);
        expect(p.question.contains('이웃'), isFalse, reason: p.question);
      }
    }
  });

  test('M-PR-12 real-world judge has enough unique templates', () {
    final gen = MiddleProbabilityProblemGenerator();
    final ps = gen.generate('M-PR-12', 20);
    expect(ps.length, greaterThanOrEqualTo(8), reason: 'unique variety');
  });

  test('M-PR-13 mixed sum-product applications', () {
    final gen = MiddleProbabilityProblemGenerator();
    final ps = gen.generate('M-PR-13', 15);
    expect(ps.length, greaterThanOrEqualTo(5));
    var mixedHint = 0;
    for (final p in ps) {
      if (p.explanation.contains('합') ||
          p.explanation.contains('곱') ||
          p.explanation.contains('혼합')) {
        mixedHint++;
      }
    }
    expect(mixedHint, greaterThan(0));
  });

  test('M-PR-14 compound experiment includes two-dice style', () {
    final gen = MiddleProbabilityProblemGenerator();
    final ps = gen.generate('M-PR-14', 20);
    expect(ps.length, greaterThanOrEqualTo(6));
    final text = ps.map((p) => p.question + p.explanation).join('\n');
    expect(text.contains('36') || text.contains('두 개') || text.contains('두 번'),
        isTrue);
  });

  test('M-PR-15 integrated applications link counting to probability', () {
    final gen = MiddleProbabilityProblemGenerator();
    final ps = gen.generate('M-PR-15', 15);
    expect(ps.length, greaterThanOrEqualTo(6));
    for (final p in ps) {
      expect(p.explanation.contains('확률') || p.answer.contains('/'), isTrue,
          reason: p.question);
    }
  });

  test('M-PR-03/04 keyword suitability', () {
    final gen = MiddleProbabilityProblemGenerator();
    for (final p in gen.generate('M-PR-03', 15)) {
      expect(
        p.explanation.contains('합의 법칙') || p.explanation.contains('더하기'),
        isTrue,
        reason: p.question,
      );
    }
    for (final p in gen.generate('M-PR-04', 15)) {
      expect(
        p.explanation.contains('곱의 법칙') || p.explanation.contains('×'),
        isTrue,
        reason: p.question,
      );
    }
  });

  test('MathProblemGenerator routes all M-PR levels', () {
    final gen = MathProblemGenerator();
    for (final level in middleProbabilitySkillLevels) {
      final ps = gen.generate(level.id, 5);
      expect(ps.length, 5, reason: level.id);
    }
  });
}
