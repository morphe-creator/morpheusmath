import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

/// 수학 진단 축. 레이더는 이해 5축 + 속도(6축). 「자료와 가능성」은 막대만(D2).
enum MathDiagnosticAxis {
  number,
  expression,
  equation,
  function,
  geometry,
  speed,
  data;

  String get id => name;

  String get labelKo => switch (this) {
        MathDiagnosticAxis.number => '수와 연산',
        MathDiagnosticAxis.expression => '문자와 식',
        MathDiagnosticAxis.equation => '방정식·부등식',
        MathDiagnosticAxis.function => '함수',
        MathDiagnosticAxis.geometry => '도형·측정',
        MathDiagnosticAxis.speed => '계산 속도',
        MathDiagnosticAxis.data => '자료와 가능성',
      };

  /// 레이더에 그리는 축 (확통은 제외).
  bool get onRadar => this != MathDiagnosticAxis.data;

  bool get isUnderstanding =>
      this != MathDiagnosticAxis.speed && this != MathDiagnosticAxis.data;

  /// 결과 막대 색. 국어학습실 학습지 톤([SocialStudyChrome] 영역색 + 한글 잉크).
  /// 네온·우주풍 색은 쓰지 않는다.
  int get barColorValue => switch (this) {
        MathDiagnosticAxis.number => 0xFF287BC1, // 국어 학습 primary
        MathDiagnosticAxis.expression => 0xFF1F4E5F, // seal
        MathDiagnosticAxis.equation => 0xFF2F6B3A, // future
        MathDiagnosticAxis.function => 0xFF8A6A2F, // market
        MathDiagnosticAxis.geometry => 0xFF8C3A2F, // justice
        MathDiagnosticAxis.speed => 0xFF6E6254, // inkSoft
        MathDiagnosticAxis.data => 0xFF1F6F62, // peace
      };
}

/// 단원 ID 예외 매핑. 삼각함수 그래프·방정식은 도형 탭이어도 함수 축.
bool isHighGeoFunctionOverride(String levelId) {
  if (!levelId.startsWith('H-GEO-')) return false;
  final n = int.tryParse(levelId.substring(6));
  if (n == null) return false;
  return n == 1 ||
      (n >= 6 && n <= 21) ||
      (n >= 52 && n <= 54) ||
      (n >= 61 && n <= 65) ||
      (n >= 67 && n <= 70);
}

/// 모든 [OperationCategory]를 다루는 switch. 새 값이 생기면 컴파일 오류.
MathDiagnosticAxis diagnosticAxisOfCategory(OperationCategory category) {
  return switch (category) {
    OperationCategory.addition ||
    OperationCategory.subtraction ||
    OperationCategory.multiplication ||
    OperationCategory.division ||
    OperationCategory.additionSubtraction ||
    OperationCategory.multiplicationDivision ||
    OperationCategory.placeValue ||
    OperationCategory.negativeNumber ||
    OperationCategory.fractionConcept ||
    OperationCategory.ratio ||
    OperationCategory.percent ||
    OperationCategory.divisorMultiple ||
    OperationCategory.greatestCommonDivisor ||
    OperationCategory.leastCommonMultiple ||
    OperationCategory.exponents ||
    OperationCategory.complexNumber ||
    OperationCategory.matrices =>
      MathDiagnosticAxis.number,
    OperationCategory.monomialCalculation ||
    OperationCategory.polynomialCalculation ||
    OperationCategory.multiplicationFormulas ||
    OperationCategory.factorization ||
    OperationCategory.expressionCalculation ||
    OperationCategory.polynomial ||
    OperationCategory.rationalExpression ||
    OperationCategory.radicalExpression ||
    OperationCategory.sets ||
    OperationCategory.proposition ||
    OperationCategory.pattern =>
      MathDiagnosticAxis.expression,
    OperationCategory.basicEquation ||
    OperationCategory.distributiveEquation ||
    OperationCategory.fractionEquation ||
    OperationCategory.systemEquation ||
    OperationCategory.linearInequality ||
    OperationCategory.quadraticEquation =>
      MathDiagnosticAxis.equation,
    OperationCategory.coordinatePlane ||
    OperationCategory.linearFunction ||
    OperationCategory.quadraticFunction ||
    OperationCategory.functionGeneral ||
    OperationCategory.rationalFunction ||
    OperationCategory.radicalFunction ||
    OperationCategory.exponentialLog ||
    OperationCategory.arithmeticSequence ||
    OperationCategory.geometricSequence ||
    OperationCategory.sigma ||
    OperationCategory.limit ||
    OperationCategory.continuity ||
    OperationCategory.derivative ||
    OperationCategory.integral =>
      MathDiagnosticAxis.function,
    OperationCategory.lineSegmentRay ||
    OperationCategory.segmentDistance ||
    OperationCategory.verticalAngles ||
    OperationCategory.pointLinePlane ||
    OperationCategory.parallelAngles ||
    OperationCategory.triangleCongruence ||
    OperationCategory.rightTriangleCongruence ||
    OperationCategory.isoscelesTriangle ||
    OperationCategory.circumcenterProof ||
    OperationCategory.circumcenterAngle ||
    OperationCategory.triangleCenters ||
    OperationCategory.pythagoreanTheorem ||
    OperationCategory.specialRightTriangle ||
    OperationCategory.trigonometry ||
    OperationCategory.triangleSimilarity ||
    OperationCategory.quadrilateral ||
    OperationCategory.circleGeometry ||
    OperationCategory.solidGeometry ||
    OperationCategory.elementaryTriangle ||
    OperationCategory.measurement ||
    OperationCategory.planeCoordinate ||
    OperationCategory.lineEquation ||
    OperationCategory.figureMotion =>
      MathDiagnosticAxis.geometry,
    OperationCategory.countingPrinciple ||
    OperationCategory.statistics ||
    OperationCategory.probability ||
    OperationCategory.permutation ||
    OperationCategory.combination =>
      MathDiagnosticAxis.data,
  };
}

/// 탭 기본값(안전망). 분류·오버라이드로 이미 정해지는 것이 원칙.
MathDiagnosticAxis diagnosticAxisOfTab(MathSkillTab tab) {
  return switch (tab) {
    MathSkillTab.numbersAndExpressions => MathDiagnosticAxis.number,
    MathSkillTab.equations => MathDiagnosticAxis.equation,
    MathSkillTab.functions ||
    MathSkillTab.sequences ||
    MathSkillTab.calculus =>
      MathDiagnosticAxis.function,
    MathSkillTab.geometry => MathDiagnosticAxis.geometry,
    MathSkillTab.sets => MathDiagnosticAxis.expression,
    MathSkillTab.matrices => MathDiagnosticAxis.number,
    MathSkillTab.probability => MathDiagnosticAxis.data,
  };
}

MathDiagnosticAxis diagnosticAxisOf(SkillLevelDefinition level) {
  if (isHighGeoFunctionOverride(level.id)) {
    return MathDiagnosticAxis.function;
  }
  return diagnosticAxisOfCategory(level.category);
}

/// 속도 블록 대상: 계산형 분류만. 개념·문장·도형·함수·방정식은 제외.
bool isSpeedEligible(SkillLevelDefinition level) {
  if (diagnosticAxisOf(level) != MathDiagnosticAxis.number &&
      diagnosticAxisOf(level) != MathDiagnosticAxis.expression) {
    return false;
  }
  return switch (level.category) {
    OperationCategory.addition ||
    OperationCategory.subtraction ||
    OperationCategory.multiplication ||
    OperationCategory.division ||
    OperationCategory.additionSubtraction ||
    OperationCategory.multiplicationDivision ||
    OperationCategory.placeValue ||
    OperationCategory.negativeNumber ||
    OperationCategory.fractionConcept ||
    OperationCategory.exponents ||
    OperationCategory.monomialCalculation ||
    OperationCategory.polynomialCalculation ||
    OperationCategory.multiplicationFormulas ||
    OperationCategory.factorization ||
    OperationCategory.expressionCalculation =>
      true,
    _ => false,
  };
}

/// 이해 정도 라벨. 0.8 / 0.5 기준은 학습계획 상태와 같다.
String understandingLabel(double score) {
  if (score >= 80) return '높음';
  if (score >= 50) return '보통';
  return '낮음';
}

double difficultyWeight(int difficulty) {
  return switch (difficulty) {
    1 => 1.0,
    3 => 2.0,
    _ => 1.5,
  };
}
