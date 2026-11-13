import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

import 'package:morpheusmath/l10n/app_localizations.dart';

extension OperationCategoryL10n on OperationCategory {
  String label(AppLocalizations l10n) => switch (this) {
    OperationCategory.addition => l10n.categoryAddition,

    OperationCategory.subtraction => l10n.categorySubtraction,

    OperationCategory.multiplication => l10n.categoryMultiplication,

    OperationCategory.division => l10n.categoryDivision,

    OperationCategory.exponents => l10n.categoryExponents,
    OperationCategory.monomialCalculation => '단항식의 계산',
    OperationCategory.polynomialCalculation => '다항식의 계산',

    OperationCategory.basicEquation => l10n.categoryBasicEquation,

    OperationCategory.distributiveEquation => l10n.categoryDistributiveEquation,

    OperationCategory.fractionEquation => l10n.categoryFractionEquation,

    OperationCategory.systemEquation => l10n.categorySystemEquation,
    OperationCategory.linearInequality => '일차부등식',
    OperationCategory.quadraticEquation => '이차방정식',

    OperationCategory.countingPrinciple => l10n.categoryCountingPrinciple,
    OperationCategory.statistics => '자료와 통계',
    OperationCategory.probability => l10n.tabProbability,

    OperationCategory.permutation => l10n.categoryPermutation,

    OperationCategory.combination => l10n.categoryCombination,
    OperationCategory.polynomial => '다항식',

    OperationCategory.coordinatePlane => l10n.categoryCoordinatePlane,

    OperationCategory.linearFunction => l10n.categoryLinearFunction,
    OperationCategory.quadraticFunction => l10n.categoryQuadraticFunction,
    OperationCategory.functionGeneral => '공수2 · 함수의 일반',
    OperationCategory.rationalExpression => '공수2 · 유리식·유리함수',
    OperationCategory.rationalFunction => '공수2 · 유리식·유리함수',
    OperationCategory.radicalExpression => '공수2 · 무리식·무리함수',
    OperationCategory.radicalFunction => '공수2 · 무리식·무리함수',
    OperationCategory.exponentialLog => '대수 · 지수와 로그',
    OperationCategory.arithmeticSequence => l10n.categoryArithmeticSequence,
    OperationCategory.geometricSequence => '등비수열',
    OperationCategory.sigma => '시그마',
    OperationCategory.lineSegmentRay => l10n.categoryLineSegmentRay,
    OperationCategory.segmentDistance => l10n.categorySegmentDistance,
    OperationCategory.planeCoordinate => '평면좌표',
    OperationCategory.lineEquation => '직선의 방정식',
    OperationCategory.figureMotion => '도형의 이동',
    OperationCategory.proposition => '명제',
    OperationCategory.verticalAngles => l10n.categoryVerticalAngles,
    OperationCategory.pointLinePlane => l10n.categoryPointLinePlane,
    OperationCategory.parallelAngles => l10n.categoryParallelAngles,
    OperationCategory.triangleCongruence => l10n.categoryTriangleCongruence,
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
    // 중등 도형에서는 원·부채꼴을 뜻한다. 고등 도형의 원의 방정식은
    // SkillTreeMap에서 학년별 라벨로 별도 표시한다.
    OperationCategory.circleGeometry => '원',
    OperationCategory.solidGeometry => '입체도형',

    // 초등 기초 (중학교 브릿지) — 아직 l10n에 추가되지 않은 경우 하드코딩
    OperationCategory.placeValue => '자리값',
    OperationCategory.negativeNumber => '음수',
    OperationCategory.fractionConcept => '분수 개념',
    OperationCategory.ratio => '비율·퍼센트',
    OperationCategory.pattern => '규칙과 패턴',
    OperationCategory.measurement => '측정과 단위',
    OperationCategory.divisorMultiple => '약수·배수',
    OperationCategory.greatestCommonDivisor => '최대공약수',
    OperationCategory.leastCommonMultiple => '최소공배수',
    OperationCategory.elementaryTriangle => '초등 삼각형',
    OperationCategory.additionSubtraction => '덧셈과 뺄셈',
    OperationCategory.multiplicationDivision => '곱셈과 나눗셈',
    OperationCategory.multiplicationFormulas => '곱셈공식&인수분해',
    OperationCategory.factorization => '곱셈공식&인수분해',
    OperationCategory.expressionCalculation => '식의 계산',
    OperationCategory.sets => '집합',
    OperationCategory.percent => '백분율',
    OperationCategory.complexNumber => '복소수',
    OperationCategory.matrices => '행렬',
    OperationCategory.limit => '극한',
    OperationCategory.continuity => '연속',
    OperationCategory.derivative => '미분',
    OperationCategory.integral => '적분',
  };
}
