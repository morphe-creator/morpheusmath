import 'package:flutter/material.dart';

enum GradeBand { elementary, middle, high }

/// 고등 과정 안에서 과목·학년별 학습 범위를 구분한다.
///
/// 기존 [GradeBand.high]는 초·중·고 학교급 필터라서 그대로 유지하고,
/// 미적분처럼 고2와 고3에서 이어지는 내용만 이 범위를 추가로 사용한다.
enum HighCourseScope {
  high2,
  high3;

  String get labelKo => switch (this) {
    HighCourseScope.high2 => '고2 과정',
    HighCourseScope.high3 => '고3 과정',
  };
}

enum MathGrade {
  s,
  a,
  b,
  c;

  static const skillTreeBorderWidth = 2.8;
}

extension MathGradeX on MathGrade {
  String get label => switch (this) {
    MathGrade.s => 'S',
    MathGrade.a => 'A',
    MathGrade.b => 'B',
    MathGrade.c => 'C',
  };

  /// 스킬트리 노드 테두리 색
  Color get skillTreeBorderColor => switch (this) {
    MathGrade.s => const Color(0xFFFFD700),
    MathGrade.a => const Color(0xFF42A5F5),
    MathGrade.b => const Color(0xFFFFEB3B),
    MathGrade.c => const Color(0xFF8D6E63),
  };
}

enum OperationCategory {
  addition,
  subtraction,
  multiplication,
  division,
  exponents,
  monomialCalculation,
  polynomialCalculation,

  // 중등 수와 식 트리 병합용 (사용자 요청)
  additionSubtraction,
  multiplicationDivision,
  /// 중등 수와 연산: 곱셈공식&인수분해 (한 트리로 연속)
  multiplicationFormulas,
  /// @deprecated 곱셈공식&인수분해로 통합 — 라벨만 동일 유지
  factorization,
  expressionCalculation,
  basicEquation,
  distributiveEquation,
  fractionEquation,
  systemEquation,
  linearInequality,
  quadraticEquation,
  countingPrinciple,
  statistics,
  probability,
  permutation,
  combination,
  polynomial,
  coordinatePlane,
  linearFunction,
  quadraticFunction,
  /// 고등 함수 일반: 정의·일대일·일대일대응·상수·항등·합성·역함수
  functionGeneral,
  /// 고등 함수: 유리식·유리함수 (한 행, expression은 레거시 별칭)
  rationalExpression,
  rationalFunction,
  /// 고등 함수: 무리식·무리함수 (한 행, expression은 레거시 별칭)
  radicalExpression,
  radicalFunction,
  /// 고등 함수: 지수·로그 (지수 → 지수함수 → 로그 → 로그함수)
  exponentialLog,
  arithmeticSequence,
  geometricSequence,
  sigma,
  lineSegmentRay,
  segmentDistance,
  verticalAngles,
  pointLinePlane,
  parallelAngles,
  triangleCongruence,
  rightTriangleCongruence,
  isoscelesTriangle,
  circumcenterProof,
  circumcenterAngle,
  triangleCenters,
  pythagoreanTheorem,
  specialRightTriangle,
  trigonometry,
  triangleSimilarity,
  quadrilateral,
  circleGeometry,
  solidGeometry,

  // 초등 기초 (중학교 브릿지용) - 2026년 추가
  placeValue,
  negativeNumber,
  fractionConcept,
  ratio,
  pattern,
  measurement,
  divisorMultiple,
  greatestCommonDivisor,
  leastCommonMultiple,
  elementaryTriangle,

  // 추가: 수와 식 트리 완성용
  sets,           // 집합 (중등·고등 공수2)
  percent,        // 백분율 (초/중 연결)
  complexNumber,  // 복소수 (고등)

  // 고등 수와 식 추가
  matrices,       // 행렬

  // 2022 공통수학2 · 도형의 방정식 (고등 도형 탭 앞열)
  /// 평면좌표: 두 점 거리 · 내분 · 외분(내분 응용) · 중점 · 무게중심
  planeCoordinate,
  /// 직선의 방정식: 점·기울기 · 두 점 · 평행·수직 · 점과 직선 거리
  lineEquation,
  /// 도형의 이동: 평행이동 · 대칭이동
  figureMotion,
  /// 명제·조건·증명 (공수2 집합과 명제)
  proposition,

  // 고등 미적분
  limit,          // 극한
  continuity,     // 연속 (극한 다음 · 미분 전)
  derivative,     // 미분
  integral,       // 적분
}
