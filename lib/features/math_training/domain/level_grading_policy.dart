import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';

/// 레벨·단원 난이도에 따라 S등급 기준시간과 등급 간 시간격차를 산정합니다.
///
/// 초등 연산(덧셈·뺄셈·곱셈·나눗셈): [sGradeSeconds]에 **+1초**, 등급 간격 **0.7초** 고정.
///
/// **이차 이상 방정식**이 핵심인 문제:
/// - S등급 기준 **40초/문항**, 등급 간격 **30초** (이후 신규 레벨도 동일 방침).
/// - [SkillLevelDefinition.usesQuadraticOrHigherEquation] = true 이거나
///   [OperationCategory.quadraticEquation] 이면 자동 적용.
abstract final class LevelGradingPolicy {
  /// 이차 이상 방정식 레벨의 표준 S등급 기준(초/문항).
  static const quadraticOrHigherSGradeSeconds = 40.0;

  /// 이차 이상 방정식 레벨의 표준 등급 시간 간격(초).
  static const quadraticOrHigherGradeStepSeconds = 30.0;

  /// 이차 이상 방정식 풀이가 핵심인 레벨인지.
  static bool isQuadraticOrHigherEquationLevel(SkillLevelDefinition level) {
    if (level.usesQuadraticOrHigherEquation) return true;
    if (level.category == OperationCategory.quadraticEquation) return true;
    return false;
  }

  /// [sGradeSeconds]는 문서·난이도 정의와 동일한 **실제 채점 S기준(초)** 입니다.
  static double effectiveSGradeSeconds(SkillLevelDefinition level) {
    if (isQuadraticOrHigherEquationLevel(level)) {
      var seconds = quadraticOrHigherSGradeSeconds;
      // 초등 가산은 적용하지 않음 (고난도 방정식 표준 시간 고정)
      if (level.hasIntermediateHelper) {
        seconds += 0.5;
      }
      return seconds;
    }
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
    if (isQuadraticOrHigherEquationLevel(level)) {
      return quadraticOrHigherGradeStepSeconds;
    }
    if (level.gradeBand == GradeBand.elementary &&
        _isElementaryOperation(level.category)) {
      return 0.7;
    }
    if (level.lockGradeStepSeconds ||
        level.gradeStepSeconds !=
            SkillLevelDefinition.defaultGradeStepSeconds) {
      return level.gradeStepSeconds;
    }
    return _autoGradeStep(level);
  }

  static bool _isElementaryOperation(OperationCategory category) =>
      category == OperationCategory.addition ||
      category == OperationCategory.subtraction ||
      category == OperationCategory.multiplication ||
      category == OperationCategory.division ||
      // 초등 기초 브릿지 카테고리도 초등 타이밍 정책 적용
      category == OperationCategory.placeValue ||
      category == OperationCategory.negativeNumber ||
      category == OperationCategory.fractionConcept ||
      category == OperationCategory.ratio ||
      category == OperationCategory.pattern ||
      category == OperationCategory.measurement ||
      category == OperationCategory.divisorMultiple ||
      category == OperationCategory.greatestCommonDivisor ||
      category == OperationCategory.leastCommonMultiple ||
      category == OperationCategory.elementaryTriangle;

  static double _autoGradeStep(SkillLevelDefinition level) {
    final s = level.sGradeSeconds;

    var step = switch (level.category) {
      OperationCategory.coordinatePlane => 1.0,
      OperationCategory.linearFunction => switch (s) {
        >= 8.5 => 1.5,
        >= 6.5 => 1.25,
        _ => 1.0,
      },
      OperationCategory.quadraticFunction => switch (s) {
        >= 7 => 1.5,
        _ => 1.25,
      },
      OperationCategory.arithmeticSequence => switch (s) {
        >= 10 => 1.5,
        >= 7 => 1.25,
        _ => 1.0,
      },
      OperationCategory.geometricSequence => switch (s) {
        >= 9 => 1.25,
        _ => 1.0,
      },
      OperationCategory.sigma => switch (s) {
        >= 9 => 1.25,
        _ => 1.0,
      },
      OperationCategory.systemEquation => 1.5,
      OperationCategory.fractionEquation => 1.25,
      OperationCategory.linearInequality => switch (s) {
        >= 8 => 1.25,
        _ => 1.0,
      },
      OperationCategory.quadraticEquation => switch (s) {
        >= 10 => 1.5,
        _ => 1.25,
      },
      OperationCategory.countingPrinciple => switch (s) {
        >= 9.5 => 1.25,
        _ => 1.0,
      },
      OperationCategory.probability => switch (s) {
        >= 10 => 1.5,
        >= 8.5 => 1.25,
        _ => 1.0,
      },
      OperationCategory.permutation => switch (s) {
        >= 10.5 => 1.5,
        >= 9.5 => 1.25,
        _ => 1.0,
      },
      OperationCategory.combination => switch (s) {
        >= 10.5 => 1.5,
        >= 9.5 => 1.25,
        _ => 1.0,
      },
      OperationCategory.polynomial => switch (s) {
        >= 10 => 1.5,
        >= 8.5 => 1.25,
        _ => 1.0,
      },
      OperationCategory.exponents => 0.75,
      OperationCategory.monomialCalculation => switch (s) {
        >= 8 => 1.25,
        _ => 1.0,
      },
      OperationCategory.polynomialCalculation => switch (s) {
        >= 8 => 1.25,
        _ => 1.0,
      },
      OperationCategory.basicEquation => switch (s) {
        >= 8 => 1.0,
        _ => 0.75,
      },
      OperationCategory.distributiveEquation => 1.0,
      OperationCategory.lineSegmentRay => 0.75,
      OperationCategory.segmentDistance => 1.0,
      OperationCategory.planeCoordinate => 1.0,
      OperationCategory.lineEquation => 1.05,
      OperationCategory.figureMotion => 1.0,
      OperationCategory.proposition => 1.0,
      OperationCategory.verticalAngles => 1.0,
      OperationCategory.pointLinePlane => 0.75,
      OperationCategory.parallelAngles => 1.0,
      OperationCategory.triangleCongruence => 0.75,
      OperationCategory.rightTriangleCongruence => 0.9,
      OperationCategory.isoscelesTriangle => 1.0,
      OperationCategory.circumcenterProof => 1.1,
      OperationCategory.circumcenterAngle => 1.2,
      OperationCategory.triangleCenters => 1.1,
      OperationCategory.pythagoreanTheorem => 1.1,
      OperationCategory.specialRightTriangle => 1.2,
      OperationCategory.trigonometry => 1.2,
      OperationCategory.triangleSimilarity => 1.25,

      // 초등 기초 (중학교 브릿지) — 기존 초등 연산과 비슷한 난이도
      OperationCategory.placeValue => 0.75,
      OperationCategory.negativeNumber => 0.8,
      OperationCategory.fractionConcept => 0.85,
      OperationCategory.ratio => 0.9,
      OperationCategory.pattern => 0.85,
      OperationCategory.measurement => 0.75,
      OperationCategory.divisorMultiple => 0.85,
      OperationCategory.greatestCommonDivisor => 0.9,
      OperationCategory.leastCommonMultiple => 0.9,
      OperationCategory.elementaryTriangle => 0.8,

      OperationCategory.addition ||
      OperationCategory.subtraction ||
      OperationCategory.multiplication ||
      OperationCategory.division =>
        level.gradeBand == GradeBand.elementary ? 0.7 : 0.75,

      // Merged / newer categories
      OperationCategory.additionSubtraction ||
      OperationCategory.multiplicationDivision ||
      OperationCategory.expressionCalculation ||
      OperationCategory.sets ||
      OperationCategory.percent =>
        0.85,

      // High school advanced
      OperationCategory.complexNumber ||
      OperationCategory.matrices =>
        1.1,

      // Fallback for any unlisted
      _ => 0.9,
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
