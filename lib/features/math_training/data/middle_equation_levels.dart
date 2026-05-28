import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

SkillLevelDefinition _middleEq(
  int n,
  OperationCategory category,
  String ko,
  String en,
  double sTime, {
  bool implemented = false,
}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'M-EQ-${n.toString().padLeft(2, '0')}',
    category: category,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    answerPrefix: 'x=',
    answerSymbols: const ['x'],
    implemented: implemented,
  );
}

/// 중등 방정식: 일차·연립방정식
final middleEquationSkillLevels = [
  _middleEq(
    1,
    OperationCategory.basicEquation,
    'x계수 없음',
    'No x coefficient',
    5.0,
    implemented: true,
  ),
  _middleEq(
    2,
    OperationCategory.basicEquation,
    'x계수 있음',
    'With x coefficient',
    6.0,
    implemented: true,
  ),
  _middleEq(
    3,
    OperationCategory.basicEquation,
    '다항식',
    'Polynomials',
    8.0,
    implemented: true,
  ),
  _middleEq(
    4,
    OperationCategory.distributiveEquation,
    '분배법칙',
    'Distributive',
    8.0,
    implemented: true,
  ),
  _middleEq(
    5,
    OperationCategory.distributiveEquation,
    '분수·소수',
    'Fraction/decimal',
    10.0,
    implemented: true,
  ),
  _middleEq(
    6,
    OperationCategory.fractionEquation,
    '분자 다항',
    'Polynomial numerator',
    12.0,
    implemented: true,
  ),
  _middleEq(
    7,
    OperationCategory.fractionEquation,
    '분모 다항',
    'Polynomial denominator',
    14.0,
    implemented: true,
  ),
  _middleEq(
    8,
    OperationCategory.systemEquation,
    '연립 1',
    'System 1',
    15.0,
    implemented: true,
  ),
  _middleEq(
    9,
    OperationCategory.systemEquation,
    '연립 2 (괄호)',
    'System 2 (parentheses)',
    18.0,
    implemented: true,
  ),
  _middleEq(
    10,
    OperationCategory.systemEquation,
    '연립 3 (분수)',
    'System 3 (fractions)',
    20.0,
    implemented: true,
  ),
];
