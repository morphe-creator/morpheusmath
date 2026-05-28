import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

SkillLevelDefinition _highFn(
  int n,
  OperationCategory category,
  String ko,
  String en,
  double sTime,
) {
  return SkillLevelDefinition(
    tab: MathSkillTab.functions,
    id: 'H-FN-${n.toString().padLeft(2, '0')}',
    category: category,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
  );
}

/// 함수 탭: 좌표평면·일차함수 (문제는 코드 생성)
final highFunctionSkillLevels = [
  _highFn(1, OperationCategory.coordinatePlane, '좌표평면 구분', 'Plane regions', 7.0),
  _highFn(2, OperationCategory.coordinatePlane, '좌표 찍기', 'Plot coordinates', 7.0),
  _highFn(
    3,
    OperationCategory.linearFunction,
    '정비례 기울기',
    'Proportional slope',
    6.0,
  ),
  _highFn(
    4,
    OperationCategory.linearFunction,
    '기울기 순위',
    'Slope ranking',
    7.5,
  ),
  _highFn(
    5,
    OperationCategory.linearFunction,
    '일차함수 구분',
    'Identify linear',
    7.0,
  ),
  _highFn(
    6,
    OperationCategory.linearFunction,
    '일차함수 기울기',
    'Linear slope',
    6.0,
  ),
  _highFn(
    7,
    OperationCategory.linearFunction,
    '절편(식)',
    'Intercepts · equation',
    6.0,
  ),
  _highFn(
    8,
    OperationCategory.linearFunction,
    '절편(그래프)',
    'Intercept · graph',
    6.0,
  ),
  _highFn(
    9,
    OperationCategory.linearFunction,
    '일차함수 식',
    'Linear equation',
    9.0,
  ),
  _highFn(
    10,
    OperationCategory.linearFunction,
    '절편→기울기',
    'Slope · intercepts',
    6.5,
  ),
  _highFn(
    11,
    OperationCategory.linearFunction,
    '절편→일차함수',
    'Line · intercepts',
    7.5,
  ),
];
