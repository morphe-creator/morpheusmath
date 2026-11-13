import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

SkillLevelDefinition _middleAdd(
  int n,
  String ko,
  String en,
  double sTime, {
  bool implemented = false,
}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'M-ADD-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.additionSubtraction, // 병합됨 (덧셈+뺄셈)
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    implemented: implemented,
  );
}

SkillLevelDefinition _middleSub(
  int n,
  String ko,
  String en,
  double sTime, {
  bool implemented = false,
}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'M-SUB-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.additionSubtraction, // 병합됨 (덧셈+뺄셈)
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    implemented: implemented,
  );
}

SkillLevelDefinition _middleMul(
  int n,
  String ko,
  String en,
  double sTime, {
  bool implemented = false,
}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'M-MUL-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.multiplicationDivision, // 병합됨 (곱셈+나눗셈)
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    implemented: implemented,
  );
}

SkillLevelDefinition _middleDiv(
  int n,
  String ko,
  String en,
  double sTime, {
  bool implemented = false,
  double? gradeStepSeconds,
}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'M-DIV-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.multiplicationDivision, // 병합됨 (곱셈+나눗셈)
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    gradeStepSeconds:
        gradeStepSeconds ?? SkillLevelDefinition.defaultGradeStepSeconds,
    lockGradeStepSeconds: gradeStepSeconds != null,
    implemented: implemented,
  );
}

SkillLevelDefinition _middleExp(
  int n,
  String ko,
  String en,
  double sTime, {
  bool implemented = false,
}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'M-EXP-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.exponents,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    // ^ 대신 수식 상단 작은 지수 표기 사용 (MathExpressionDisplay에서 superscript 렌더링)
    // answerSymbols: const ['^'],  // 제거: 지수 표기는 시각적으로 처리
    implemented: implemented,
  );
}

SkillLevelDefinition _middleMono(int n, String ko, String en, double sTime) {
  return SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'M-MONO-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.expressionCalculation, // 병합됨 (단항식+다항식)
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    implemented: true,
  );
}

SkillLevelDefinition _middlePoly(int n, String ko, String en, double sTime) {
  return SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'M-POLY-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.expressionCalculation, // 병합됨 (단항식+다항식)
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    implemented: true,
  );
}

/// 중등 수와 연산 — 곱셈공식&인수분해 (한 카테고리·연속 레벨)
/// ID(M-POLY-12~23)는 진도 키 유지, levelNumber 가 트리 순서
SkillLevelDefinition _middleIdfFactor(
  int levelNumber,
  String idTwoDigits,
  String ko,
  String en,
  double sTime,
) {
  return SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'M-POLY-$idTwoDigits',
    category: OperationCategory.multiplicationFormulas,
    levelNumber: levelNumber,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    implemented: true,
  );
}

SkillLevelDefinition _middleIrr(int n, String ko, String en, double sTime, {bool implemented = true}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'M-IRR-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.expressionCalculation,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    implemented: implemented,
  );
}

SkillLevelDefinition _middleIntExpr(
  int n,
  String ko,
  String en,
  double sTime, {
  bool implemented = false,
}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'M-INT-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.additionSubtraction,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    implemented: implemented,
    answerSymbols: const ['-'],
  );
}

SkillLevelDefinition _middleAbs(
  int n,
  String ko,
  String en,
  double sTime, {
  bool implemented = false,
}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'M-ABS-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.additionSubtraction,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    implemented: implemented,
  );
}

/// 중등 수와식: 정수로 표현 → 절댓값 → 정수·유리수 연산, 지수법칙
final middleNumberSkillLevels = [
  // 수와 연산 맨 앞: 생활 속 상황을 정수로 (음수 감각)
  _middleIntExpr(
    1,
    '정수로 표현하기',
    'Express situations as integers',
    4.0,
    implemented: true,
  ),
  // 절댓값 (덧·뺄 부호 규칙의 기초)
  _middleAbs(1, '절댓값의 뜻', 'Absolute value: meaning', 4.0, implemented: true),
  _middleAdd(1, '괄호 2항', '2 terms with parentheses', 4.0, implemented: true),
  _middleAdd(
    2,
    '괄호 3~5항',
    '3-5 terms with parentheses',
    6.0,
    implemented: true,
  ),
  _middleAdd(3, '정수 2항', '2 integer terms', 3.5, implemented: true),
  _middleAdd(4, '정수 3~5항', '3-5 integer terms', 5.5, implemented: true),
  _middleAdd(5, '유리수 2항', '2 rational terms', 5.0, implemented: true),
  _middleAdd(6, '유리수 3~4항', '3-4 rational terms', 7.0, implemented: true),
  // M-ADD-07~11 무리수 연산은 트리에서 숨김 (M-IRR 행에서 다룸). ID·생성기는 진도 호환으로 유지.
  _middleAdd(7, '무리수 혼합', 'Irrational mix', 8.0, implemented: true),
  _middleAdd(8, '동류 무리수 덧셈 (5√2 + 4√2 등)', 'Addition of like irrationals (same radicand)', 7.0, implemented: true),
  _middleAdd(9, '제곱 인수분해 후 무리수 덧셈 (√50 + √8)', 'Simplify by perfect squares then add', 8.0, implemented: true),
  _middleAdd(10, '다양한 무리수 혼합 덧셈', 'Addition involving multiple irrationals', 8.5, implemented: true),
  _middleAdd(11, '유리수·무리수 혼합 덧셈', 'Mixed rational and irrational addition', 7.5, implemented: true),
  // 순환소수 → 분수 (유리수 표현, 유리수 덧·뺄 뒤에 표시)
  _middleAdd(12, '순환소수와 분수', 'Repeating decimals to fractions', 8.0, implemented: true),
  _middleSub(1, '괄호 2항', '2 terms with parentheses', 4.0, implemented: true),
  _middleSub(
    2,
    '괄호 3~5항',
    '3-5 terms with parentheses',
    6.0,
    implemented: true,
  ),
  _middleSub(3, '정수 2항', '2 integer terms', 3.5, implemented: true),
  _middleSub(4, '정수 3~5항', '3-5 integer terms', 5.5, implemented: true),
  _middleSub(5, '유리수 2항', '2 rational terms', 5.0, implemented: true),
  _middleSub(6, '유리수 3~4항', '3-4 rational terms', 7.0, implemented: true),
  // M-SUB-07~11 무리수 연산은 트리에서 숨김 (M-IRR 행에서 다룸).
  _middleSub(7, '무리수 혼합', 'Irrational mix', 8.0, implemented: true),
  _middleSub(8, '동류 무리수 뺄셈 (5√2 - 3√2 등)', 'Subtraction of like irrationals', 7.0, implemented: true),
  _middleSub(9, '제곱 인수분해 후 무리수 뺄셈', 'Simplify squares then subtract radicals', 8.0, implemented: true),
  _middleSub(10, '다양한 무리수 혼합 뺄셈', 'Subtraction with multiple irrationals', 8.5, implemented: true),
  _middleSub(11, '유리수·무리수 혼합 뺄셈', 'Mixed rational and irrational subtraction', 7.5, implemented: true),
  _middleMul(1, '괄호 2항', '2 terms with parentheses', 5.0, implemented: true),
  _middleMul(
    2,
    '괄호 3~5항',
    '3-5 terms with parentheses',
    7.0,
    implemented: true,
  ),
  _middleMul(3, '정수 2항', '2 integer terms', 4.5, implemented: true),
  _middleMul(4, '정수 3~5항', '3-5 integer terms', 6.5, implemented: true),
  _middleMul(5, '유리수 2항', '2 rational terms', 6.0, implemented: true),
  _middleMul(6, '유리수 3~4항', '3-4 rational terms', 8.0, implemented: true),
  // M-MUL-07~11 무리수 연산은 트리에서 숨김 (M-IRR 행에서 다룸). ID·생성기는 진도 호환으로 유지.
  _middleMul(7, '무리수 혼합', 'Irrational mix', 9.0, implemented: true),
  _middleMul(8, '무리수 동류항 곱셈 (같은 근호)', 'Multiplication of like radicals', 8.0, implemented: true),
  _middleMul(9, '계수 있는 무리수 곱셈 간단화', 'Multiply coefficients and radicals then simplify', 8.5, implemented: true),
  _middleMul(10, '다중 무리수 곱셈', 'Multiplication of several irrationals', 9.0, implemented: true),
  _middleMul(11, '유리수·무리수 혼합 곱셈', 'Mixed rational and irrational multiplication', 8.0, implemented: true),
  _middleDiv(1, '괄호 2항', '2 terms with parentheses', 5.5, implemented: true),
  _middleDiv(
    2,
    '괄호 3~5항',
    '3-5 terms with parentheses',
    7.0,
    implemented: true,
  ),
  _middleDiv(
    3,
    '정수 2항',
    '2 integer terms',
    3.0,
    implemented: true,
    gradeStepSeconds: 1.0,
  ),
  _middleDiv(4, '정수 3~5항', '3-5 integer terms', 7.0, implemented: true),
  _middleDiv(5, '유리수 2항', '2 rational terms', 6.5, implemented: true),
  _middleDiv(6, '유리수 3~4항', '3-4 rational terms', 8.5, implemented: true),
  // M-DIV-07~11 무리수 연산은 트리에서 숨김 (M-IRR 행에서 다룸).
  _middleDiv(7, '무리수 혼합', 'Irrational mix', 9.0, implemented: true),
  _middleDiv(8, '무리수 동류항 나눗셈 (같은 근호)', 'Division of like radicals', 8.0, implemented: true),
  _middleDiv(9, '제곱 인수 후 무리수 나눗셈', 'Simplify then divide radicals', 8.5, implemented: true),
  _middleDiv(10, '다중 무리수 나눗셈', 'Division involving multiple irrationals', 9.0, implemented: true),
  _middleDiv(11, '유리수·무리수 혼합 나눗셈', 'Mixed rational and irrational division', 8.5, implemented: true),
  // 중등 지수법칙 M-EXP-01~11
  // 뜻 → 곱(가법) → 나눗셈(감법) → 거듭제곱의 거듭제곱 → 곱의 거듭제곱
  // → 지수 0 → 한 문자 혼합 → 계수 → 여러 문자 → 부호 → 음수의 거듭제곱
  // 표기: ^ 금지, 유니코드 위첨자(² ³ …)만 사용
  _middleExp(1, '거듭제곱의 뜻', 'Meaning of powers', 5.0, implemented: true),
  _middleExp(2, '같은 밑의 곱', 'Product of powers (same base)', 5.5, implemented: true),
  _middleExp(3, '같은 밑의 나눗셈', 'Quotient of powers (same base)', 6.0, implemented: true),
  _middleExp(4, '거듭제곱의 거듭제곱', 'Power of a power', 6.5, implemented: true),
  _middleExp(5, '곱의 거듭제곱', 'Power of a product', 7.0, implemented: true),
  _middleExp(6, '지수가 0인 거듭제곱', 'Zero exponent', 6.5, implemented: true),
  _middleExp(7, '한 문자 지수법칙 혼합', 'Mixed laws (one variable)', 7.0, implemented: true),
  _middleExp(8, '계수 있는 지수법칙', 'Exponent laws with coefficients', 7.5, implemented: true),
  _middleExp(9, '여러 문자 지수법칙', 'Exponent laws (several variables)', 8.0, implemented: true),
  _middleExp(10, '부호와 여러 문자', 'Signed multi-variable powers', 8.5, implemented: true),
  _middleExp(11, '음수의 거듭제곱', 'Powers of negative numbers', 7.0, implemented: true),
  _middleExp(12, '음수 지수', 'Negative exponents', 8.0, implemented: true),

  // ══════════════════════════════════════════════════════════
  // 수와 연산 — 「곱셈공식&인수분해」
  // 약수·배수 행 뒤에 이어서 한 줄 (표시 카테고리 divisorMultiple)
  // ①② 공식 전개 → ③④ 활용 → ⑤~⑧ 인수분해(전개의 역)
  // ══════════════════════════════════════════════════════════
  _middleIdfFactor(
    1,
    '12',
    '1. (a±b)² · (a+b)(a−b)',
    '1. (a±b)² and (a+b)(a−b)',
    8.5,
  ),
  _middleIdfFactor(
    2,
    '18',
    '2. (x+a)(x+b) 전개',
    '2. Expand (x+a)(x+b)',
    8.5,
  ),
  _middleIdfFactor(
    3,
    '13',
    '3. 활용1 · 곱셈공식으로 수 계산',
    '3. Apply: number calculation',
    9.0,
  ),
  _middleIdfFactor(
    4,
    '19',
    '4. 활용2 · 식으로 간단히',
    '4. Apply: simplify expressions',
    9.0,
  ),
  // 활용3: 주어진 식의 값으로 다른 식의 값 구하기 (곱셈공식의 변형). ID는 새로 부여(M-POLY-23).
  _middleIdfFactor(
    5,
    '23',
    '5. 활용3 · 곱셈공식의 변형 · 식의 값',
    '5. Apply: transform identities to find values',
    9.5,
  ),
  _middleIdfFactor(
    6,
    '20',
    '6. 활용4 · 두 근의 제곱의 합·차',
    '6. Apply: sum/diff of squares of roots',
    9.5,
  ),
  _middleIdfFactor(
    7,
    '14',
    '7. 공통인수 묶기',
    '7. Common factor',
    8.5,
  ),
  // 교과 순서: 공통인수 → 완전제곱 → 합차 → (x±a)(x±b) → ax²+bx+c
  _middleIdfFactor(
    8,
    '16',
    '8. 완전제곱식 인수분해',
    '8. Perfect-square factor',
    9.0,
  ),
  _middleIdfFactor(
    9,
    '15',
    '9. 합차 a²−b² 인수분해',
    '9. Factor a²−b²',
    9.0,
  ),
  _middleIdfFactor(
    10,
    '17',
    '10. (x±a)(x±b) · 합과 곱',
    '10. Factor (x±a)(x±b) via sum & product',
    9.5,
  ),
  _middleIdfFactor(
    11,
    '21',
    '11. ax²+bx+c 인수분해',
    '11. Factor ax²+bx+c (a≠1)',
    10.0,
  ),
  _middleIdfFactor(
    12,
    '22',
    '12. 인수분해 종합',
    '12. Factoring toolbox flow',
    10.5,
  ),

  _middleMono(1, '문자의 곱셈', 'Variable products', 6.0),
  _middleMono(2, '단항식의 계수·차수', 'Coefficient and degree', 6.5),
  _middleMono(3, '단항식 곱셈 (부호·다변수 포함)', 'Monomial multiplication (signed, multi-var)', 7.0),
  _middleMono(4, '단항식 나눗셈 (부호·다변수)', 'Monomial division (signed, multi-var)', 7.5),
  _middleMono(5, '단항식 거듭제곱 (괄호·다변수)', 'Powers of monomials (paren, multi-var)', 8.0),
  _middleMono(6, '곱셈·나눗셈 혼합 (부호·괄호)', 'Mixed monomial ops (signed, paren)', 8.5),
  _middleMono(7, '식의 값', 'Evaluate monomials', 7.5),
  _middleMono(8, '단항식 활용', 'Monomial applications', 8.5),
  _middlePoly(1, '동류항 찾기', 'Identify like terms', 6.0),
  _middlePoly(2, '동류항 정리', 'Combine like terms', 6.5),
  _middlePoly(3, '다항식 덧셈', 'Polynomial addition', 7.0),
  _middlePoly(4, '다항식 뺄셈', 'Polynomial subtraction', 7.5),
  _middlePoly(5, '괄호 풀기', 'Expand parentheses', 7.5),
  _middlePoly(6, '분배법칙', 'Distributive property', 8.0),
  _middlePoly(7, '분배법칙 (괄호 2개)', 'Distributive with two parentheses', 8.5),
  _middlePoly(8, '분배법칙 Lv5 (−상수)', 'Distributive with negative factor', 8.5),
  _middlePoly(9, '분배법칙 Lv6 (−상수)', 'Distributive with negative factor (advanced)', 9.0),
  _middlePoly(10, '일차식의 곱셈', 'Linear expression products', 8.5),
  _middlePoly(11, '다항식 식의 값', 'Evaluate polynomials', 8.0),
  // ── 곱셈공식 · 인수분해는 아래 middleNumbers 트리(수와 연산)로 분리 ──

  // 무리수 영역 전면 개편 (사용자 요청 상세 반영, 주의 구성)
  // - 타이틀=내용 일치 (e.g. 개념: "파이는 어느 수에 해당하는가?" 4지 MC)
  // - M-IRR-01 개념 MC 50+ variants (while+templates), 02 정의 (문장 완결, "7루트" 등 터무니없는 지문 제거)
  // - 04 덧셈 / 05 곱셈: 칠판 blackboard 제거, 원래 정답입력란(또는 MC) + 키패드/필기 + 힌트/확인 visible 복원
  // - 07 유리화: 객관식 MC, / 대신 수학적 frac (MathExpressionDisplay 렌더), 해설=실제 계산 과정 (켤레 곱 등)
  // - 08 대소, 09/10 응용: 프로그래밍 대신 JSON DB (assets/.../M-IRR-08/9/10.json) 50+ curated, bank select 방식
  //   대소: 무리수끼리 + 정수+무리수 크기비교 포함. 응용: √(a+8) 자연수 되는 min a 또는 n번째 a, √(20-a) 정수/자연수 a. 무한/답없음 금지. 중학교 출제 경향 반영.
  // - 개념정리: M-IRR-01 blackboardPages (정의/예/성질, 시그마 제거). 힌트버튼은 연습장 confirm 옆 (UI 보장).
  // - 키패드/필기 선택 시에도 힌트+정답확인 여전히 표시 (MC도 confirm explicit으로).
  // - 덧셈과 뺄셈 행: 정수 표현→절댓값→괄호/정수/유리수 덧·뺄 짝 → 순환소수.
  //   M-ADD/SUB/MUL/DIV-07~11 무리수 연산은 이 행에서 숨기고 M-IRR에서만 연습.
  // - 6체크리스트 + 초반5 teachingHint(힌트탭) + rich "왜"+의미+전략+방법 한글 해설 + horizontal + 별도 confirm submit.
  // - blackboard sliding: 개념(01)/정의(02)/대소(08) 에만 (정의가 비교 앞).
  _middleIrr(1, '무리수의 개념', 'Concept of irrational numbers (MC)', 3.0),
  _middleIrr(2, '제곱근의 뜻 (~의 제곱근 / 제곱근~)', 'Square roots: “of a” vs √a', 7.0),
  _middleIrr(3, '제곱근의 간단화', 'Simplifying square roots', 7.0),
  _middleIrr(4, '무리수의 덧셈', 'Addition of radical expressions', 7.5),
  _middleIrr(5, '무리수의 곱셈', 'Multiplication of radical expressions', 7.5),
  _middleIrr(6, '유리수와 무리수의 혼합 계산', 'Mixed calculations with rationals and radicals', 8.0),
  _middleIrr(7, '분모의 유리화', 'Rationalizing the denominator', 8.0),
  _middleIrr(
    12,
    '√(x+a)·√(a−x)가 자연수가 되는 a',
    'Natural a making √(x+a) or √(a−x) a natural number',
    8.5,
  ),
  _middleIrr(
    13,
    '√(a/x)·√(ax)가 자연수가 되는 x',
    'Natural x making √(a/x) or √(ax) a natural number',
    9.0,
  ),
  _middleIrr(
    14,
    '√(n²)=|n|과 무리식의 덧셈',
    '√(n²)=|n| and adding radical expressions',
    8.5,
  ),
  // 대소비교는 수와 식 무리수(연산·응용) 다음에 이어진다.
  _middleIrr(8, '무리수 대소 비교 Lv1 (기본)', 'Irrational comparison Lv1 (basic)', 8.0),
  _middleIrr(9, '무리수 대소 비교 Lv2 (계수)', 'Irrational comparison Lv2 (coefficients)', 8.0),
  _middleIrr(10, '무리수 대소 비교 Lv3 (정수+무리수)', 'Irrational comparison Lv3 · integer + irrational', 8.5),
  _middleIrr(11, '무리수 대소 비교 Lv4 (복합)', 'Irrational comparison Lv4 (complex)', 8.5),
];

/// 중등 「덧셈과 뺄셈」 행에 보이는 순서.
/// 무리수 연산(ADD/SUB 07~11)은 M-IRR 행과 중복이라 숨긴다.
const middleAddSubTreeIds = <String>[
  'M-INT-01',
  'M-ABS-01',
  'M-ADD-01',
  'M-SUB-01',
  'M-ADD-02',
  'M-SUB-02',
  'M-ADD-03',
  'M-SUB-03',
  'M-ADD-04',
  'M-SUB-04',
  'M-ADD-05',
  'M-SUB-05',
  'M-ADD-06',
  'M-SUB-06',
  'M-ADD-12',
];

int? middleAddSubDisplayLevel(String id) {
  final i = middleAddSubTreeIds.indexOf(id);
  if (i < 0) return null;
  return i + 1;
}

List<SkillLevelDefinition> orderMiddleAddSubLevels(
  List<SkillLevelDefinition> raw,
) {
  final byId = {for (final l in raw) l.id: l};
  return [
    for (final id in middleAddSubTreeIds)
      if (byId[id] != null) byId[id]!,
  ];
}

/// 중등 「곱셈과 나눗셈」 행에 보이는 순서.
/// 무리수 연산(MUL/DIV 07~11)은 M-IRR 행과 중복이라 숨긴다.
const middleMulDivTreeIds = <String>[
  'M-MUL-01',
  'M-DIV-01',
  'M-MUL-02',
  'M-DIV-02',
  'M-MUL-03',
  'M-DIV-03',
  'M-MUL-04',
  'M-DIV-04',
  'M-MUL-05',
  'M-DIV-05',
  'M-MUL-06',
  'M-DIV-06',
];

int? middleMulDivDisplayLevel(String id) {
  final i = middleMulDivTreeIds.indexOf(id);
  if (i < 0) return null;
  return i + 1;
}

List<SkillLevelDefinition> orderMiddleMulDivLevels(
  List<SkillLevelDefinition> raw,
) {
  final byId = {for (final l in raw) l.id: l};
  return [
    for (final id in middleMulDivTreeIds)
      if (byId[id] != null) byId[id]!,
  ];
}

// ============================================================
// 집합 (Sets) — 중등: 탭·스킬트리 우선 비활성 (정의는 복원용으로 비워 둠)
// ============================================================
final middleSetSkillLevels = <SkillLevelDefinition>[];

// ============================================================
// 추가: 백분율 (Percent) - 초등~중등 연결 강화
// ============================================================
SkillLevelDefinition _elemPercent(int n, String ko, String en, double sTime) {
  return SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-PCT-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.percent,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.elementary,
    sGradeSeconds: sTime,
    implemented: true,
  );
}

final elementaryPercentSkillLevels = <SkillLevelDefinition>[
  _elemPercent(1, '백분율의 의미와 읽기', 'Meaning and reading of percentages', 5.0),
  _elemPercent(2, '백분율과 분수·소수 변환', 'Converting between percent, fraction, decimal', 5.5),
  _elemPercent(3, '백분율 활용 (할인·증가율)', 'Percent applications (discount, increase)', 6.5),
];

// ============================================================
// 복소수 (Complex Numbers) - 고등 수와 연산
// 01 정의 → 02 덧·뺄 → 03·11 방정식 → 04 곱셈 → 13 켤레 → 14 나눗셈
// → 15 절댓값 → 12 제곱·양음 → 05~07 응용 → 08 고차 → 09 계수 → 10 유리식
// id 는 고정(진도 보존), levelNumber 는 커리큘럼 표시 순서
// ============================================================
SkillLevelDefinition _highComplex(
  String idTwoDigits,
  int levelNumber,
  String ko,
  String en,
  double sTime,
) {
  return SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'H-CPX-$idTwoDigits',
    category: OperationCategory.complexNumber,
    levelNumber: levelNumber,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.high,
    sGradeSeconds: sTime,
    implemented: true,
  );
}

final highComplexSkillLevels = <SkillLevelDefinition>[
  _highComplex('01', 1, '복소수의 정의 · 실수부·허수부', 'Complex numbers: definition, real & imaginary parts', 8.0),
  _highComplex('02', 2, '복소수의 덧셈과 뺄셈', 'Addition and subtraction of complex numbers', 8.5),
  _highComplex('03', 3, '복소수방정식1', 'Complex eq. 1: real / pure-imaginary conditions', 9.0),
  _highComplex('11', 4, '복소수방정식2', 'Complex eq. 2: real/imag parts system', 9.5),
  _highComplex('04', 5, '복소수의 곱셈', 'Multiplication of complex numbers', 9.5),
  _highComplex('13', 6, '켤레복소수', 'Complex conjugate', 9.0),
  _highComplex('14', 7, '복소수의 나눗셈', 'Division of complex numbers', 9.5),
  _highComplex('15', 8, '절댓값 |z|', 'Modulus of a complex number', 9.0),
  _highComplex('12', 9, '제곱과 양·음 · 순실수·순허수', 'Square sign: pure real / pure imag; non-reals unordered', 9.5),
  _highComplex('05', 10, '복소수의 응용1 (iⁿ 추론)', 'Application 1: Infer iⁿ using periodicity (n≤2000)', 9.0),
  _highComplex('06', 11, '복소수의 응용2 (iᵏ 합)', 'Application 2: Sum i + i² + … + iⁿ', 9.5),
  _highComplex('07', 12, '복소수의 응용3 (k·iᵏ 합)', 'Application 3: Weighted sum 1·i + 2·i² + … + n·iⁿ', 10.0),
  _highComplex('08', 13, '복소수와 고차방정식', 'Complex numbers and higher degree equations (cubic+quartic)', 10.5),
  _highComplex('09', 14, '복소수근을 이용한 이차방정식의 계수 구하기', 'Finding quadratic coefficients using complex roots', 9.2),
  _highComplex('10', 15, '복소수와 유리식', 'Complex numbers and rational expressions', 9.5),
];

