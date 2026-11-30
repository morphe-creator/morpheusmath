import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';

void main() {
  final byId = {for (final level in highCalculusSkillLevels) level.id: level};

  test('미분 통합 모의 22·23은 S 25초, 등급 간격 1.25초이다', () {
    for (final id in const ['H-DER-20', 'H-DER-21']) {
      final level = byId[id]!;
      expect(level.effectiveSGradeSeconds, 25.0, reason: id);
      expect(level.effectiveGradeStepSeconds, 1.25, reason: id);
      expect(level.aGradeThreshold, 26.25, reason: id);
      expect(level.cGradeThreshold, 27.5, reason: id);
    }
  });

  test('다른 미분 단원은 기존 자동 간격을 그대로 쓴다', () {
    for (final level in highCalculusSkillLevels) {
      if (level.id == 'H-DER-20' || level.id == 'H-DER-21') continue;
      expect(level.lockGradeStepSeconds, isFalse, reason: level.id);
      expect(
        level.gradeStepSeconds,
        SkillLevelDefinition.defaultGradeStepSeconds,
        reason: level.id,
      );
    }
    expect(byId['H-DER-12']!.effectiveGradeStepSeconds, 0.9);
  });

  test('모의 시간 점수 경계: 25 / 26.25 / 27.5초', () {
    final level = byId['H-DER-20']!;
    int score(double average) => GradingCalculator.timeScoreFromAdjustedAverage(
      adjustedAverageSeconds: average,
      sGradeSeconds: level.effectiveSGradeSeconds,
      gradeStepSeconds: level.effectiveGradeStepSeconds,
    );
    expect(score(25.0), 50);
    expect(score(26.0), 40);
    expect(score(26.25), 40);
    expect(score(27.0), 30);
    expect(score(27.5), 30);
    expect(score(28.0), 20);
  });
}
