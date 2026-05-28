import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';

/// 레벨·단원 난이도에 따라 S등급 기준시간과 등급 간 시간격차를 산정합니다.
///
/// 초등 연산(덧셈·뺄셈·곱셈·나눗셈): [sGradeSeconds]에 **+1초**, 등급 간격 **0.7초** 고정.
abstract final class LevelGradingPolicy {
  /// [sGradeSeconds]는 문서·난이도 정의와 동일한 **실제 채점 S기준(초)** 입니다.
  static double effectiveSGradeSeconds(SkillLevelDefinition level) {
    var seconds = level.sGradeSeconds;
    if (level.gradeBand == GradeBand.elementary) {
      seconds += 1.0;
    }
    if (level.hasIntermediateHelper) {
      seconds += 0.5;
    }
    return seconds;
  }

  static double effectiveGradeStepSeconds(SkillLevelDefinition level) {
    if (level.gradeBand == GradeBand.elementary &&
        _isElementaryOperation(level.category)) {
      return 0.7;
    }
    if (level.gradeStepSeconds !=
        SkillLevelDefinition.defaultGradeStepSeconds) {
      return level.gradeStepSeconds;
    }
    return _autoGradeStep(level);
  }

  static bool _isElementaryOperation(OperationCategory category) =>
      category == OperationCategory.addition ||
      category == OperationCategory.subtraction ||
      category == OperationCategory.multiplication ||
      category == OperationCategory.division;

  static double _autoGradeStep(SkillLevelDefinition level) {
    final s = level.sGradeSeconds;

    var step = switch (level.category) {
      OperationCategory.coordinatePlane => 1.0,
      OperationCategory.linearFunction => switch (s) {
          >= 8.5 => 1.5,
          >= 6.5 => 1.25,
          _ => 1.0,
        },
      OperationCategory.arithmeticSequence => switch (s) {
          >= 10 => 1.5,
          >= 7 => 1.25,
          _ => 1.0,
        },
      OperationCategory.systemEquation => 1.5,
      OperationCategory.fractionEquation => 1.25,
      OperationCategory.countingPrinciple => switch (s) {
          >= 9.5 => 1.25,
          _ => 1.0,
        },
      OperationCategory.permutation => switch (s) {
          >= 10.5 => 1.5,
          >= 9.5 => 1.25,
          _ => 1.0,
        },
      OperationCategory.exponents => 0.75,
      OperationCategory.basicEquation => switch (s) {
          >= 8 => 1.0,
          _ => 0.75,
        },
      OperationCategory.distributiveEquation => 1.0,
      OperationCategory.lineSegmentRay => 0.75,
      OperationCategory.segmentDistance => 1.0,
      OperationCategory.verticalAngles => 1.0,
      OperationCategory.pointLinePlane => 0.75,
      OperationCategory.parallelAngles => 1.0,
      OperationCategory.triangleCongruence => 0.75,
      OperationCategory.addition ||
      OperationCategory.subtraction ||
      OperationCategory.multiplication ||
      OperationCategory.division =>
        level.gradeBand == GradeBand.elementary ? 0.7 : 0.75,
    };

    if (level.hasIntermediateHelper) {
      step += 0.25;
    }
    return step;
  }

  /// 1(쉬움) ~ 5(어려움) — 스킬트리·검증용
  static int difficultyTier(SkillLevelDefinition level) {
    final s = effectiveSGradeSeconds(level);
    return switch (level.gradeBand) {
      GradeBand.elementary => switch (s) {
          < 2 => 1,
          < 3 => 2,
          < 3.5 => 3,
          < 4 => 4,
          _ => 5,
        },
      GradeBand.middle => switch (s) {
          < 5 => 1,
          < 7 => 2,
          < 10 => 3,
          < 14 => 4,
          _ => 5,
        },
      GradeBand.high => switch (s) {
          < 7 => 1,
          < 9 => 2,
          < 11 => 3,
          < 13 => 4,
          _ => 5,
        },
    };
  }
}
