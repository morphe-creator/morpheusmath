import 'package:morpheusmath/features/math_training/data/advanced_academy_levels.dart';
import 'package:morpheusmath/features/math_training/data/practical_exam_levels.dart';
import 'package:morpheusmath/features/math_training/data/addition_levels.dart';
import 'package:morpheusmath/features/math_training/data/arithmetic_sequence_levels.dart';
import 'package:morpheusmath/features/math_training/data/division_levels.dart';
import 'package:morpheusmath/features/math_training/data/elementary_foundation_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_combination_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_common_math2_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_function_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_permutation_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_distribution_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_normal_estimation_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_probability_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_divisor_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_equation_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_probability_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_statistics_levels.dart';
import 'package:morpheusmath/features/math_training/data/multiplication_levels.dart';
import 'package:morpheusmath/features/math_training/data/subtraction_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

final elementaryNumbersSkillLevels = [
  ...additionSkillLevels,
  ...subtractionSkillLevels,
  ...multiplicationSkillLevels,
  ...divisionSkillLevels,
];

final allSkillLevels = [
  ...elementaryNumbersSkillLevels,
  ...elementaryFoundationSkillLevels, // 2026년 추가: 중학교 브릿지용 초등 기초 (비율·백분율 포함)
  ...middleNumberSkillLevels,
  ...middleDivisorSkillLevels, // 중등 약수·배수→최대공약수→최소공배수 (한 행 M-DIVM-01~29)
  // ...middleSetSkillLevels,         // 집합 탭 비활성 — 중등 집합 우선 제외
  ...middleEquationSkillLevels,
  ...middleGeometrySkillLevels,
  ...highGeometrySkillLevels, // 고등 도형: 공수2 도형의 방정식 + 삼각
  ...middleStatisticsSkillLevels,
  ...middleProbabilitySkillLevels,
  ...highProbabilitySkillLevels,
  ...highDistributionSkillLevels,
  ...highNormalEstimationSkillLevels,
  ...highPermutationSkillLevels,
  ...highCombinationSkillLevels,
  ...highPolynomialSkillLevels,
  ...middleFunctionSkillLevels, // 중등: 좌표·일차·이차
  ...highFunctionSkillLevels, // 고등: 함수일반 · 유리 · 무리 · 지수로그 (공수2+대수)
  ...highComplexSkillLevels, // 복소수 (공수1)
  ...highMatrixSkillLevels, // 행렬 (공수1)
  ...highSetSkillLevels, // 집합 (공수2)
  ...highPropositionSkillLevels, // 명제 (공수2)
  ...highEquationSkillLevels, // 고등 방정식/부등식 (공수1)
  ...arithmeticSequenceSkillLevels,
  ...highCalculusSkillLevels, // 고등 미적분 (극한→미분→적분)
];

@Deprecated('Use elementaryNumbersSkillLevels or levelsForTab instead')
final numbersSkillTreeLevels = elementaryNumbersSkillLevels;

List<SkillLevelDefinition> levelsForTab(MathSkillTab tab) =>
    allSkillLevels.where((l) => l.tab == tab).toList();

List<SkillLevelDefinition> elementaryLevelsForTab(MathSkillTab tab) =>
    levelsForTab(
      tab,
    ).where((l) => l.gradeBand == GradeBand.elementary).toList();

List<SkillLevelDefinition> middleLevelsForTab(MathSkillTab tab) =>
    levelsForTab(tab).where((l) => l.gradeBand == GradeBand.middle).toList();

List<SkillLevelDefinition> highLevelsForTab(MathSkillTab tab) =>
    levelsForTab(tab).where((l) => l.gradeBand == GradeBand.high).toList();

SkillLevelDefinition? findSkillLevel(String id) {
  final resolvedId = resolveMiddleGeometryLevelId(id);
  if (resolvedId != id) return findSkillLevel(resolvedId);
  for (final level in allSkillLevels) {
    if (level.id == id) return level;
  }
  for (final level in advancedAcademySkillLevels) {
    if (level.id == id) return level;
  }
  for (final level in practicalExamSkillLevels) {
    if (level.id == id) return level;
  }
  return null;
}

int indexOfGradeBandStart(GradeBand band) {
  return allSkillLevels.indexWhere((l) => l.gradeBand == band);
}

int indexOfCategoryStart(OperationCategory category) {
  return allSkillLevels.indexWhere((l) => l.category == category);
}

String categoryLabelKo(OperationCategory category) => switch (category) {
  OperationCategory.addition => '덧셈',
  OperationCategory.subtraction => '뺄셈',
  OperationCategory.multiplication => '곱셈',
  OperationCategory.division => '나눗셈',
  OperationCategory.exponents => '지수법칙',
  OperationCategory.monomialCalculation => '단항식의 계산',
  OperationCategory.polynomialCalculation => '다항식의 계산',

  // 중등 수와 식 병합 카테고리 (사용자 요청)
  OperationCategory.additionSubtraction => '덧셈과 뺄셈',
  OperationCategory.multiplicationDivision => '곱셈과 나눗셈',
  OperationCategory.multiplicationFormulas => '곱셈공식&인수분해',
  OperationCategory.factorization => '곱셈공식&인수분해',
  OperationCategory.expressionCalculation => '식의 계산',
  OperationCategory.basicEquation => '기초 방정식',
  OperationCategory.distributiveEquation => '분배·분수',
  OperationCategory.fractionEquation => '분수식',
  OperationCategory.systemEquation => '연립일차방정식',
  OperationCategory.linearInequality => '일차부등식',
  OperationCategory.quadraticEquation => '이차방정식',
  OperationCategory.countingPrinciple => '합·곱의 법칙',
  OperationCategory.statistics => '자료와 통계',
  OperationCategory.probability => '확률',
  OperationCategory.permutation => '순열',
  OperationCategory.combination => '조합',
  OperationCategory.polynomial => '다항식',
  OperationCategory.coordinatePlane => '좌표평면',
  OperationCategory.linearFunction => '일차함수',
  OperationCategory.quadraticFunction => '이차함수',
  OperationCategory.arithmeticSequence => '등차수열',
  OperationCategory.geometricSequence => '등비수열',
  OperationCategory.sigma => '시그마',
  OperationCategory.lineSegmentRay => '선분·반직선·직선',
  OperationCategory.segmentDistance => '두 점 거리',
  OperationCategory.planeCoordinate => '평면좌표',
  OperationCategory.lineEquation => '직선의 방정식',
  OperationCategory.figureMotion => '도형의 이동',
  OperationCategory.proposition => '명제',
  OperationCategory.verticalAngles => '맞꼭지각',
  OperationCategory.pointLinePlane => '점·직선·평면',
  OperationCategory.parallelAngles => '평행과 각',
  OperationCategory.triangleCongruence => '합동조건',
  OperationCategory.rightTriangleCongruence => '직각삼각형 합동',
  OperationCategory.isoscelesTriangle => '이등변삼각형',
  OperationCategory.circumcenterProof => '외심 증명',
  OperationCategory.circumcenterAngle => '외심과 원주각',
  OperationCategory.triangleCenters => '삼각형 중심',
  OperationCategory.pythagoreanTheorem => '피타고라스',
  OperationCategory.specialRightTriangle => '특수 직각삼각형',
  OperationCategory.trigonometry => '삼각비',
  OperationCategory.triangleSimilarity => '삼각형 닮음',
  OperationCategory.quadrilateral => '사각형',
  OperationCategory.circleGeometry => '원의 방정식',
  OperationCategory.solidGeometry => '입체도형',
  // 초등 기초 (중학교 브릿지)
  OperationCategory.placeValue => '자리값',
  OperationCategory.negativeNumber => '음수',
  OperationCategory.fractionConcept => '분수 개념',
  OperationCategory.ratio => '비율·퍼센트',
  OperationCategory.pattern => '규칙과 패턴',
  OperationCategory.measurement => '측정과 단위',
  OperationCategory.divisorMultiple => '약수·배수',
  OperationCategory.greatestCommonDivisor => '최대공약수', // 레거시 (트리 통합됨)
  OperationCategory.leastCommonMultiple => '최소공배수', // 레거시 (트리 통합됨)
  OperationCategory.elementaryTriangle => '초등 삼각형',
  OperationCategory.sets => '집합',
  OperationCategory.percent => '백분율',
  OperationCategory.complexNumber => '복소수',
  OperationCategory.matrices => '행렬',
  OperationCategory.functionGeneral => '공수2 · 함수의 일반',
  OperationCategory.rationalExpression => '공수2 · 유리식·유리함수',
  OperationCategory.rationalFunction => '공수2 · 유리식·유리함수',
  OperationCategory.radicalExpression => '공수2 · 무리식·무리함수',
  OperationCategory.radicalFunction => '공수2 · 무리식·무리함수',
  OperationCategory.exponentialLog => '대수 · 지수와 로그',
  OperationCategory.limit => '극한',
  OperationCategory.continuity => '연속',
  OperationCategory.derivative => '미분',
  OperationCategory.integral => '적분',
};

String categoryLabelEn(OperationCategory category) => switch (category) {
  OperationCategory.addition => 'Addition',
  OperationCategory.subtraction => 'Subtraction',
  OperationCategory.multiplication => 'Multiplication',
  OperationCategory.division => 'Division',
  OperationCategory.exponents => 'Exponents',
  OperationCategory.monomialCalculation => 'Monomial calculations',
  OperationCategory.polynomialCalculation => 'Polynomial calculations',

  // Merged categories for middle school Numbers & Expressions
  OperationCategory.additionSubtraction => 'Addition & Subtraction',
  OperationCategory.multiplicationDivision => 'Multiplication & Division',
  OperationCategory.multiplicationFormulas => 'Identities & factoring',
  OperationCategory.factorization => 'Identities & factoring',
  OperationCategory.expressionCalculation => 'Expression calculation',
  OperationCategory.basicEquation => 'Basic equations',
  OperationCategory.distributiveEquation => 'Distributive',
  OperationCategory.fractionEquation => 'Fraction equations',
  OperationCategory.systemEquation => 'Systems',
  OperationCategory.linearInequality => 'Linear inequalities',
  OperationCategory.quadraticEquation => 'Quadratic equations',
  OperationCategory.countingPrinciple => 'Counting rules',
  OperationCategory.statistics => 'Data & statistics',
  OperationCategory.probability => 'Probability',
  OperationCategory.permutation => 'Permutation',
  OperationCategory.combination => 'Combination',
  OperationCategory.polynomial => 'Polynomials',
  OperationCategory.coordinatePlane => 'Coordinate plane',
  OperationCategory.linearFunction => 'Linear functions',
  OperationCategory.quadraticFunction => 'Quadratic functions',
  OperationCategory.arithmeticSequence => 'Arithmetic sequences',
  OperationCategory.geometricSequence => 'Geometric sequences',
  OperationCategory.sigma => 'Sigma',
  OperationCategory.lineSegmentRay => 'Segment, ray, line',
  OperationCategory.segmentDistance => 'Distance',
  OperationCategory.planeCoordinate => 'Plane coordinates',
  OperationCategory.lineEquation => 'Line equations',
  OperationCategory.figureMotion => 'Transformations',
  OperationCategory.proposition => 'Propositions',
  OperationCategory.verticalAngles => 'Vertical angles',
  OperationCategory.pointLinePlane => 'Points & planes',
  OperationCategory.parallelAngles => 'Parallel angles',
  OperationCategory.triangleCongruence => 'Congruence',
  OperationCategory.rightTriangleCongruence => 'Right triangle congruence',
  OperationCategory.isoscelesTriangle => 'Isosceles triangle',
  OperationCategory.circumcenterProof => 'Circumcenter proof',
  OperationCategory.circumcenterAngle => 'Circumcenter and inscribed angle',
  OperationCategory.triangleCenters => 'Triangle centers',
  OperationCategory.pythagoreanTheorem => 'Pythagorean theorem',
  OperationCategory.specialRightTriangle => 'Special right triangles',
  OperationCategory.trigonometry => 'Trigonometry',
  OperationCategory.triangleSimilarity => 'Triangle similarity',
  OperationCategory.quadrilateral => 'Quadrilaterals',
  OperationCategory.circleGeometry => 'Circle equations',
  OperationCategory.solidGeometry => 'Solids',
  // Elementary foundation (Middle school bridge)
  OperationCategory.placeValue => 'Place value',
  OperationCategory.negativeNumber => 'Negative numbers',
  OperationCategory.fractionConcept => 'Fraction concepts',
  OperationCategory.ratio => 'Ratio & Percent',
  OperationCategory.pattern => 'Patterns & Rules',
  OperationCategory.measurement => 'Measurement & Units',
  OperationCategory.divisorMultiple => 'Divisors & Multiples',
  OperationCategory.greatestCommonDivisor => 'Greatest Common Divisor',
  OperationCategory.leastCommonMultiple => 'Least Common Multiple',
  OperationCategory.elementaryTriangle => 'Elementary Triangles',
  OperationCategory.sets => 'Sets',
  OperationCategory.percent => 'Percent',
  OperationCategory.complexNumber => 'Complex Numbers',
  OperationCategory.matrices => 'Matrices',
  OperationCategory.functionGeneral => 'Functions (general)',
  OperationCategory.rationalExpression => 'Rational expr & functions', // legacy
  OperationCategory.rationalFunction => 'Rational expr & functions',
  OperationCategory.radicalExpression => 'Radical expr & functions', // legacy
  OperationCategory.radicalFunction => 'Radical expr & functions',
  OperationCategory.exponentialLog => 'Exponential & Logarithm',
  OperationCategory.limit => 'Limits',
  OperationCategory.continuity => 'Continuity',
  OperationCategory.derivative => 'Derivatives',
  OperationCategory.integral => 'Integrals',
};

List<SkillLevelDefinition> levelsForTabAndBand(
  MathSkillTab tab,
  GradeBand band,
) => levelsForTab(tab).where((l) => l.gradeBand == band).toList();

const numbersOperationCategories = [
  OperationCategory.placeValue,
  OperationCategory.fractionConcept,
  OperationCategory.negativeNumber,
  OperationCategory.percent, // 백분율 (초중 연결)
  // 중등 수와 연산 (방정식 탭에서 이동)
  OperationCategory.additionSubtraction,
  OperationCategory.expressionCalculation, // 무리수(개념·응용·대소비교) — 덧뺄 무리수 연산 다음
  OperationCategory.multiplicationDivision,
  OperationCategory.exponents,
  OperationCategory.divisorMultiple, // 약수·배수 → 곱셈공식&인수분해 (한 행)
  OperationCategory.pattern,
  OperationCategory.ratio,
  // 측정과 단위 + 초등 삼각형은 "도형 측정" 트리로 이동 (사용자 요청)
  // 집합은 별도 "집합" 탭으로 분리 (사용자 요청)
  OperationCategory.polynomial, // 다항식 (공수1)
  OperationCategory.complexNumber, // 복소수 (공수1)
];

/// 집합 탭 — 집합 → 명제 (공수2)
const setsOperationCategories = [
  OperationCategory.sets,
  OperationCategory.proposition,
];

/// 고등 도형 탭 줄기 (2022 공통수학2 앞 · 대수 삼각 뒤)
const highGeometryOperationCategories = [
  OperationCategory.planeCoordinate, // Ⅰ-1 평면좌표 (거리·내분·외분)
  OperationCategory.lineEquation, // Ⅰ-2 직선의 방정식
  OperationCategory.circleGeometry, // Ⅰ-3 원의 방정식
  OperationCategory.figureMotion, // Ⅰ-4 도형의 이동
  OperationCategory.trigonometry, // (대수) 삼각함수 — 공수2 아님
  OperationCategory.triangleCenters, // 확장(중선정리 등)
  OperationCategory.segmentDistance, // 레거시 잔여
];

/// 확률 탭 열 순서. 중등·고등이 이 배열을 함께 쓴다.
/// 1) 자료와 통계  2) 합·곱의 법칙  3) 순열·조합  4) 확률
/// 고등 순열은 화면에서 조합 열로 합쳐져 순열·조합이 된다.
const probabilityOperationCategories = [
  OperationCategory.statistics,
  OperationCategory.countingPrinciple,
  OperationCategory.combination, // 순열은 트리에서 combination 열로 합쳐 표시
  OperationCategory.probability,
];

const functionOperationCategories = [
  // 중등: 좌표·일차·이차
  OperationCategory.coordinatePlane,
  OperationCategory.linearFunction,
  OperationCategory.quadraticFunction,
  // 고등: 함수 일반 → 유리 → 무리 → 지수와 로그
  OperationCategory.functionGeneral,
  OperationCategory.rationalFunction,
  OperationCategory.radicalFunction,
  OperationCategory.exponentialLog,
];

const sequenceOperationCategories = [
  OperationCategory.arithmeticSequence,
  OperationCategory.geometricSequence,
  OperationCategory.sigma,
];

const matricesOperationCategories = [OperationCategory.matrices];

const calculusOperationCategories = [
  OperationCategory.limit,
  OperationCategory.continuity, // 극한 다음 · 미분 전
  OperationCategory.derivative,
  OperationCategory.integral,
];

List<OperationCategory> categoriesInLevels(List<SkillLevelDefinition> levels) {
  final seen = <OperationCategory>{};
  final result = <OperationCategory>[];
  for (final level in levels) {
    if (seen.add(level.category)) {
      result.add(level.category);
    }
  }
  return result;
}

// ============================================================
// 초등 기초 트리 (중학교 브릿지) 전용 export
// ============================================================
/// 초등 "수와 연산" 트리 3열 (사용자 요청)
const List<String> elementaryFoundationFourTreeNames = [
  '덧셈과 뺄셈',
  '곱셈과 나눗셈',
  '여러가지 수',
];

/// 초등 기초 전체 레벨 (UI에서 트리별로 필터링할 때 사용)
final List<SkillLevelDefinition> elementaryFoundationFourTrees =
    elementaryFoundationSkillLevels;
