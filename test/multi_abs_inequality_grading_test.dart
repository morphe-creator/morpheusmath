import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';

void main() {
  group('multi absolute value inequality grading', () {
    for (final id in ['H-EQ-07', 'H-EQ-08', 'H-EQ-09', 'H-EQ-10']) {
      test('$id uses 60s S-grade and 20s step', () {
        final level = findSkillLevel(id);
        expect(level, isNotNull);
        expect(level!.effectiveSGradeSeconds, 60.0);
        expect(level.effectiveGradeStepSeconds, 20.0);
      });
    }

    test('H-EQ-06 single abs keeps shorter S-grade', () {
      final level = findSkillLevel('H-EQ-06');
      expect(level, isNotNull);
      expect(level!.effectiveSGradeSeconds, 10.0);
      expect(level.effectiveGradeStepSeconds, isNot(20.0));
    });

    test('time score drops every 20s after 60s average', () {
      const s = 60.0;
      const step = 20.0;
      expect(
        GradingCalculator.timeScoreFromAdjustedAverage(
          adjustedAverageSeconds: 60,
          sGradeSeconds: s,
          gradeStepSeconds: step,
        ),
        50,
      );
      expect(
        GradingCalculator.timeScoreFromAdjustedAverage(
          adjustedAverageSeconds: 61,
          sGradeSeconds: s,
          gradeStepSeconds: step,
        ),
        40,
      );
      expect(
        GradingCalculator.timeScoreFromAdjustedAverage(
          adjustedAverageSeconds: 81,
          sGradeSeconds: s,
          gradeStepSeconds: step,
        ),
        30,
      );
      expect(
        GradingCalculator.timeScoreFromAdjustedAverage(
          adjustedAverageSeconds: 101,
          sGradeSeconds: s,
          gradeStepSeconds: step,
        ),
        20,
      );
    });
  });
}