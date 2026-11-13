import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_statistics_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_statistics_problem_generator.dart';

void main() {
  test('M-ST levels: range/quartile/boxplot removed, variance/SD present', () {
    final titles =
        middleStatisticsSkillLevels.map((e) => e.titleKo).toList();
    expect(titles, isNot(contains('범위')));
    expect(titles, isNot(contains('사분위수')));
    expect(titles, isNot(contains('상자그림')));
    expect(titles, contains('분산'));
    expect(titles, contains('표준편차'));
    expect(titles, contains('분산·표준편차 비교'));
  });

  test('M-ST-07 variance generates with explanation', () {
    final gen = MiddleStatisticsProblemGenerator();
    final ps = gen.generate('M-ST-07', 10);
    expect(ps.length, 10);
    for (final p in ps) {
      expect(p.question.contains('분산'), isTrue);
      expect(p.explanation.contains('평균'), isTrue);
      expect(num.tryParse(p.answer), isNotNull, reason: p.answer);
    }
  });

  test('M-ST-08 standard deviation generates', () {
    final gen = MiddleStatisticsProblemGenerator();
    final ps = gen.generate('M-ST-08', 6);
    expect(ps.length, greaterThanOrEqualTo(5));
    for (final p in ps) {
      expect(p.question.contains('표준편차'), isTrue);
      expect(p.explanation.contains('√'), isTrue);
    }
  });

  test('M-ST-09 compare generates', () {
    final gen = MiddleStatisticsProblemGenerator();
    final ps = gen.generate('M-ST-09', 12);
    expect(ps.length, 12);
  });
}
