import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';

/// 중등 함수 트리 — 줄기별 잎 순서 (표시 Lv1부터)
const middleCoordinatePlaneLevelIds = [
  'M-FN-01',
  'M-FN-02',
  'M-FN-29',
  'M-FN-30',
];

const middleLinearFunctionLevelIds = [
  'M-FN-03',
  'M-FN-47',
  'M-FN-04',
  'M-FN-05',
  'M-FN-06',
  'M-FN-07',
  'M-FN-08',
  'M-FN-09',
  'M-FN-10',
  'M-FN-11',
  'M-FN-31',
  'M-FN-32',
  'M-FN-33',
  'M-FN-34',
  'M-FN-35',
  'M-FN-36',
  'M-FN-37',
  'M-FN-39', // 두 직선·두 축 사각형 넓이
  'M-FN-40', // 두 절편·원점 삼각형 넓이
  'M-FN-41', // 넓이로 빠진 절편
  'M-FN-42', // 두 직선과 한 축 삼각형 넓이
];

const middleQuadraticFunctionLevelIds = [
  'M-FN-12', // Lv1 이차함수의 뜻
  'M-FN-13', // Lv2 y=ax²
  'M-FN-14', // Lv3 점으로 a
  'M-FN-16', // Lv4 y=ax²+q
  'M-FN-17', // Lv5 y=a(x-p)²
  'M-FN-18', // Lv6 꼭짓점형
  'M-FN-19', // Lv7 일반형의 축
  'M-FN-20', // Lv8 일반형의 꼭짓점
  'M-FN-15', // Lv9 y=ax²+bx (c=0)
  'M-FN-21', // Lv10 x절편과 이차방정식
  'M-FN-22', // Lv11 판별식과 그래프
  'M-FN-43', // Lv12 증가·감소와 함숫값의 범위
  'M-FN-23', // Lv13 최대·최소
  'M-FN-24', // Lv14 정의역 제한
  'M-FN-44', // Lv15 대칭축과 좌표
  'M-FN-25', // Lv16 꼭짓점과 한 점
  'M-FN-26', // Lv17 두 x절편과 한 점
  'M-FN-27', // Lv18 그래프·조건으로 식
  'M-FN-45', // Lv19 직선·수평선과의 교점
  'M-FN-46', // Lv20 매개변수와 그래프 조건
  'M-FN-28', // Lv21 활용
  'M-FN-38', // Lv22 절편·꼭짓점 삼각형
];

/// 줄기(좌표평면·일차함수·이차함수) 안에서의 표시 레벨 (1부터). 없으면 null.
int? middleFunctionDisplayLevel(String levelId) {
  for (final order in [
    middleCoordinatePlaneLevelIds,
    middleLinearFunctionLevelIds,
    middleQuadraticFunctionLevelIds,
  ]) {
    final idx = order.indexOf(levelId);
    if (idx >= 0) return idx + 1;
  }
  return null;
}

List<String> _orderForCategory(OperationCategory category) => switch (category) {
  OperationCategory.coordinatePlane => middleCoordinatePlaneLevelIds,
  OperationCategory.linearFunction => middleLinearFunctionLevelIds,
  OperationCategory.quadraticFunction => middleQuadraticFunctionLevelIds,
  _ => const [],
};

/// 함수 탭 트리 행에서 잎을 교육 순서대로 정렬.
List<SkillLevelDefinition> orderMiddleFunctionLevels(
  List<SkillLevelDefinition> levels,
  OperationCategory category,
) {
  final order = _orderForCategory(category);
  if (order.isEmpty) return levels;
  final byId = {for (final level in levels) level.id: level};
  return [
    for (final id in order)
      if (byId.containsKey(id)) byId[id]!,
  ];
}