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
  String? answerPrefix,
  List<String>? answerSymbols,
  /// 스킬 트리 표시 순서 (미지정 시 [n]과 동일). ID는 유지하고 화면 번호만 순차로 맞출 때 사용.
  int? levelNumber,
}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'M-EQ-${n.toString().padLeft(2, '0')}',
    category: category,
    levelNumber: levelNumber ?? n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    answerPrefix: answerPrefix ?? 'x=',
    answerSymbols: answerSymbols ?? const ['x'],
    implemented: implemented,
  );
}

/// 중등 방정식: 일차방정식 → 연립방정식(일차의 연장) → 부등식 → 이차방정식
SkillLevelDefinition _middleIneq(
  int n,
  String ko,
  String en,
  double sTime,
) {
  return SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'M-INEQ-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.linearInequality,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    implemented: true,
  );
}

SkillLevelDefinition _middleQuad(
  int n,
  String ko,
  String en,
  double sTime, {
  /// 스킬 트리 표시 순서 (미지정 시 [n]과 동일)
  int? levelNumber,
}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'M-QUAD-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.quadraticEquation,
    levelNumber: levelNumber ?? n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    implemented: true,
  );
}

/// 중등 일차방정식 표시 순서(Lv1~13) = 학습 경로 순서.
/// ID(M-EQ-nn)는 문제 생성·저장 키로 유지하고, [levelNumber]만 순차 부여.
final middleEquationSkillLevels = [
  // Lv1
  _middleEq(
    1,
    OperationCategory.basicEquation,
    'x계수 없음',
    'No x coefficient',
    5.0,
    implemented: true,
    levelNumber: 1,
  ),
  // Lv2
  _middleEq(
    2,
    OperationCategory.basicEquation,
    'x계수 있음',
    'With x coefficient',
    6.0,
    implemented: true,
    levelNumber: 2,
  ),
  // Lv3 (ID 04: 분배법칙 — 괄호 풀기 선행)
  _middleEq(
    4,
    OperationCategory.distributiveEquation,
    '분배법칙',
    'Distributive',
    8.0,
    implemented: true,
    levelNumber: 3,
  ),
  // Lv4 (ID 11: 괄호 앞 −상수)
  _middleEq(
    11,
    OperationCategory.distributiveEquation,
    '괄호 앞 −상수',
    'Negative outside parentheses',
    9.0,
    implemented: true,
    levelNumber: 4,
  ),
  // Lv5 (ID 03: x항 양변)
  _middleEq(
    3,
    OperationCategory.basicEquation,
    'x항 양변',
    'x on both sides',
    8.0,
    implemented: true,
    levelNumber: 5,
  ),
  // Lv6 (ID 05)
  _middleEq(
    5,
    OperationCategory.distributiveEquation,
    '분수·소수',
    'Fraction/decimal',
    10.0,
    implemented: true,
    levelNumber: 6,
  ),
  // Lv7 (ID 06)
  _middleEq(
    6,
    OperationCategory.fractionEquation,
    '분자 다항',
    'Polynomial numerator',
    12.0,
    implemented: true,
    levelNumber: 7,
  ),
  // Lv8 (ID 07)
  _middleEq(
    7,
    OperationCategory.fractionEquation,
    '분모에 미지수가 있는 분수방정식',
    'Polynomial denominator',
    14.0,
    implemented: true,
    levelNumber: 8,
  ),
  // 절댓값 일차방정식 (선형 정리 후)
  _middleEq(
    18,
    OperationCategory.basicEquation,
    '절댓값 일차방정식',
    'Absolute value linear eq',
    11.0,
    implemented: true,
    answerPrefix: '',
    answerSymbols: const ['x'],
    levelNumber: 9,
  ),
  // 연립일차: 기본 → 가감법 → 대입법 → 괄호 → 분수
  _middleEq(
    8,
    OperationCategory.systemEquation,
    '연립일차 1',
    'Linear system 1',
    15.0,
    implemented: true,
    levelNumber: 10,
  ),
  _middleEq(
    16,
    OperationCategory.systemEquation,
    '연립 가감법',
    'System by elimination',
    16.0,
    implemented: true,
    levelNumber: 11,
  ),
  _middleEq(
    17,
    OperationCategory.systemEquation,
    '연립 대입법',
    'System by substitution',
    16.0,
    implemented: true,
    levelNumber: 12,
  ),
  _middleEq(
    9,
    OperationCategory.systemEquation,
    '연립일차 2 (괄호)',
    'Linear system 2 (parentheses)',
    18.0,
    implemented: true,
    levelNumber: 13,
  ),
  _middleEq(
    10,
    OperationCategory.systemEquation,
    '연립일차 3 (분수)',
    'Linear system 3 (fractions)',
    20.0,
    implemented: true,
    levelNumber: 14,
  ),
  // Lv12 해 검산
  _middleEq(
    12,
    OperationCategory.basicEquation,
    '해 검산',
    'Verify solution',
    7.0,
    implemented: true,
    answerPrefix: '',
    answerSymbols: const [],
    levelNumber: 15,
  ),
  // 문장제
  _middleEq(
    13,
    OperationCategory.basicEquation,
    '문장제',
    'Word problems',
    10.0,
    implemented: true,
    levelNumber: 16,
  ),
  // 일차방정식+특수해 (유일해 / 해 없음 / 무수히 많음)
  _middleEq(
    14,
    OperationCategory.basicEquation,
    '일차방정식+특수해',
    'Linear equations + special cases',
    9.0,
    implemented: true,
    answerPrefix: '',
    answerSymbols: const [],
    levelNumber: 17,
  ),
  // 비례식 방정식
  _middleEq(
    15,
    OperationCategory.basicEquation,
    '비례식 방정식',
    'Proportion equations',
    9.0,
    implemented: true,
    levelNumber: 18,
  ),
  _middleIneq(1, '부등호의 의미', 'Inequality signs', 6.0),
  _middleIneq(2, '수직선에서 해 읽기', 'Read solution graph', 7.0),
  _middleIneq(3, '양변에 더하기·빼기', 'Add/subtract both sides', 6.0),
  _middleIneq(4, '양수 곱하기·나누기', 'Multiply/divide positive', 7.0),
  _middleIneq(5, '음수 곱하기·나누기', 'Multiply/divide negative', 8.0),
  _middleIneq(6, 'x+a>b', 'x+a>b', 7.0),
  _middleIneq(7, 'ax>b', 'ax>b', 8.0),
  _middleIneq(8, 'ax+b>c', 'ax+b>c', 8.0),
  _middleIneq(9, 'ax+b>cx+d', 'ax+b>cx+d', 9.0),
  _middleIneq(10, '괄호가 있는 부등식', 'Inequality with parentheses', 9.0),
  _middleIneq(11, '분수가 있는 부등식', 'Inequality with fractions', 10.0),
  _middleIneq(12, '해를 수직선으로', 'Graph solution', 8.0),
  _middleIneq(13, '수직선 보고 식 고르기', 'Choose from graph', 8.0),
  _middleIneq(18, '절댓값 부등식', 'Absolute value inequalities', 11.0),
  _middleIneq(19, '연립부등식', 'Compound / system inequalities', 11.0),
  _middleIneq(14, '정수해의 개수', 'Integer solution count', 9.0),
  _middleIneq(15, '가장 큰·작은 정수해', 'Greatest/least integer solution', 9.0),
  _middleIneq(16, '최소·최대 조건 활용', 'Min/max applications', 10.0),
  _middleIneq(17, '가격·개수 조건 활용', 'Price/count applications', 10.0),
  _middleQuad(1, '이차방정식 구분', 'Identify quadratic equations', 7.0),
  _middleQuad(2, '식을 전개하기', 'Expand quadratic expressions', 8.0),
  _middleQuad(3, '인수분해형', 'Factored form', 8.0),
  // 합·곱 인수분해 전용 드릴 (x²+(합)x+곱)
  _middleQuad(27, '합·곱 인수분해', 'Sum-product factorization', 9.0,
      levelNumber: 4),
  _middleQuad(4, '공통인수', 'Common factor', 8.0, levelNumber: 5),
  _middleQuad(5, '완전제곱식 인수분해', 'Perfect square factorization', 9.0,
      levelNumber: 6),
  _middleQuad(6, '(a+b)(a−b)', 'Difference of squares (a+b)(a−b)', 9.0,
      levelNumber: 7),
  _middleQuad(7, '제곱근 이용', 'Square-root method', 9.0, levelNumber: 8),
  _middleQuad(8, '(x+a)²=b', '(x+a)²=b', 9.0, levelNumber: 9),
  _middleQuad(9, '완전제곱식 만들기', 'Completing the square', 10.0,
      levelNumber: 10),
  _middleQuad(10, '근의 공식', 'Quadratic formula', 10.0, levelNumber: 11),
  _middleQuad(26, '다항식=다항식 구분', 'Identify after moving terms', 8.0,
      levelNumber: 12),
  _middleQuad(11, '판별식', 'Discriminant', 9.0, levelNumber: 13),
  _middleQuad(13, '두 근의 합과 곱', 'Sum and product of roots', 10.0,
      levelNumber: 14),
  _middleQuad(12, '해가 주어진 상수', 'Parameter from root', 10.0, levelNumber: 15),
  // 도구를 모두 익힌 뒤, 어떤 순서로 쓸지를 한 노드에서 종합
  _middleQuad(28, '이차방정식 종합', 'Quadratic toolbox flow', 12.0,
      levelNumber: 16),
  _middleQuad(14, '넓이 기본', 'Area basics', 10.0, levelNumber: 17),
  _middleQuad(15, '넓이 변형', 'Area variations', 10.0, levelNumber: 18),
  _middleQuad(16, '테두리·길 문제', 'Border and path problems', 11.0,
      levelNumber: 19),
  _middleQuad(17, '연속하는 수', 'Consecutive numbers', 10.0, levelNumber: 20),
  _middleQuad(18, '두 수의 관계', 'Number relationships', 10.0, levelNumber: 21),
  _middleQuad(19, '속력·시간·거리', 'Speed time distance', 11.0, levelNumber: 22),
  _middleQuad(20, '물체의 운동1 (바닥에 도달하는 시간)',
      'Projectile motion 1 (time to ground)', 11.0,
      levelNumber: 23),
  _middleQuad(21, '물체의 운동2 (최고점에 도달하는 시간)',
      'Projectile motion 2 (time to max height)', 11.0,
      levelNumber: 24),
  _middleQuad(22, '물체의 운동3 (일정한 높이에 도달하는 시간)',
      'Projectile motion 3 (time to given height)', 11.0,
      levelNumber: 25),
  _middleQuad(23, '포물선과 x절편', 'Parabola x-intercepts', 10.0,
      levelNumber: 26),
  _middleQuad(24, '최대·최소 활용', 'Maximum and minimum', 11.0, levelNumber: 27),
  _middleQuad(25, '조건에 맞는 해', 'Context-valid roots', 10.0, levelNumber: 28),
];
