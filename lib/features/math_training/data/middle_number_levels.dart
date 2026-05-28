import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

SkillLevelDefinition _middleAdd(int n, String ko, String en, double sTime,
    {bool implemented = false}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'M-ADD-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.addition,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    implemented: implemented,
  );
}

SkillLevelDefinition _middleSub(int n, String ko, String en, double sTime,
    {bool implemented = false}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'M-SUB-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.subtraction,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    implemented: implemented,
  );
}

SkillLevelDefinition _middleMul(int n, String ko, String en, double sTime,
    {bool implemented = false}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'M-MUL-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.multiplication,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    implemented: implemented,
  );
}

SkillLevelDefinition _middleDiv(int n, String ko, String en, double sTime,
    {bool implemented = false}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'M-DIV-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.division,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    implemented: implemented,
  );
}

SkillLevelDefinition _middleExp(int n, String ko, String en, double sTime,
    {bool implemented = false}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'M-EXP-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.exponents,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    answerSymbols: const ['^'],
    implemented: implemented,
  );
}

/// 중등 수와식: 정수·유리수 연산, 지수법칙
final middleNumberSkillLevels = [
  _middleAdd(
    1,
    '괄호 2항',
    '2 terms with parentheses',
    4.0,
    implemented: true,
  ),
  _middleAdd(
    2,
    '괄호 3~5항',
    '3-5 terms with parentheses',
    6.0,
    implemented: true,
  ),
  _middleAdd(
    3,
    '정수 2항',
    '2 integer terms',
    3.5,
    implemented: true,
  ),
  _middleAdd(
    4,
    '정수 3~5항',
    '3-5 integer terms',
    5.5,
    implemented: true,
  ),
  _middleAdd(
    5,
    '유리수 2항',
    '2 rational terms',
    5.0,
    implemented: true,
  ),
  _middleAdd(
    6,
    '유리수 3~4항',
    '3-4 rational terms',
    7.0,
    implemented: true,
  ),
  _middleAdd(
    7,
    '무리수 혼합',
    'Irrational mix',
    8.0,
    implemented: true,
  ),
  _middleSub(
    1,
    '괄호 2항',
    '2 terms with parentheses',
    4.0,
    implemented: true,
  ),
  _middleSub(
    2,
    '괄호 3~5항',
    '3-5 terms with parentheses',
    6.0,
    implemented: true,
  ),
  _middleSub(
    3,
    '정수 2항',
    '2 integer terms',
    3.5,
    implemented: true,
  ),
  _middleSub(
    4,
    '정수 3~5항',
    '3-5 integer terms',
    5.5,
    implemented: true,
  ),
  _middleSub(5, '유리수 2항', '2 rational terms', 5.0, implemented: true),
  _middleSub(6, '유리수 3~4항', '3-4 rational terms', 7.0, implemented: true),
  _middleMul(
    1,
    '괄호 2항',
    '2 terms with parentheses',
    5.0,
    implemented: true,
  ),
  _middleMul(
    2,
    '괄호 3~5항',
    '3-5 terms with parentheses',
    7.0,
    implemented: true,
  ),
  _middleMul(
    3,
    '정수 2항',
    '2 integer terms',
    4.5,
    implemented: true,
  ),
  _middleMul(
    4,
    '정수 3~5항',
    '3-5 integer terms',
    6.5,
    implemented: true,
  ),
  _middleMul(5, '유리수 2항', '2 rational terms', 6.0, implemented: true),
  _middleMul(6, '유리수 3~4항', '3-4 rational terms', 8.0, implemented: true),
  _middleMul(7, '무리수 혼합', 'Irrational mix', 9.0, implemented: true),
  _middleDiv(
    1,
    '괄호 2항',
    '2 terms with parentheses',
    5.5,
    implemented: true,
  ),
  _middleDiv(
    2,
    '괄호 3~5항',
    '3-5 terms with parentheses',
    7.5,
    implemented: true,
  ),
  _middleDiv(
    3,
    '정수 2항',
    '2 integer terms',
    5.0,
    implemented: true,
  ),
  _middleDiv(
    4,
    '정수 3~5항',
    '3-5 integer terms',
    7.0,
    implemented: true,
  ),
  _middleDiv(5, '유리수 2항', '2 rational terms', 6.5, implemented: true),
  _middleDiv(6, '유리수 3~4항', '3-4 rational terms', 8.5, implemented: true),
  _middleExp(
    1,
    '합 (계수 없음)',
    'Sum (no coefficients)',
    5.0,
    implemented: true,
  ),
  _middleExp(
    2,
    '합 (계수 있음)',
    'Sum (with coefficients)',
    6.0,
    implemented: true,
  ),
  _middleExp(
    3,
    '합 (유리수 계수)',
    'Sum (rational coefficients)',
    7.0,
    implemented: true,
  ),
  _middleExp(
    4,
    '곱 (괄호)',
    'Product (parentheses)',
    5.5,
    implemented: true,
  ),
  _middleExp(
    5,
    '곱 (계수 있음)',
    'Product (with coefficients)',
    7.0,
    implemented: true,
  ),
];
