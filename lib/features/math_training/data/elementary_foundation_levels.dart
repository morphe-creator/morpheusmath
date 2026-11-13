import 'package:morpheusmath/features/math_training/data/addition_levels.dart';
import 'package:morpheusmath/features/math_training/data/elementary_curriculum_gap_levels.dart';
import 'package:morpheusmath/features/math_training/data/elementary_geometry_measure_levels.dart';
import 'package:morpheusmath/features/math_training/data/elementary_geometry_concept_levels.dart';
import 'package:morpheusmath/features/math_training/data/division_levels.dart';
import 'package:morpheusmath/features/math_training/data/multiplication_levels.dart';
import 'package:morpheusmath/features/math_training/data/subtraction_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

/// ============================================================
/// 초등 기초 완성 트리 (중학교 브릿지용)
/// ============================================================
/// 목적: 중학교에 올라가거나 올라간 학생이 "초등 때 이거 제대로 안 배워서 고생한다"는
///       부분을 체계적으로 채워주는 트리.
/// - 아기자기한 저학년용이 아님. 중학생/성인이 스스로 채우는 목적.
/// - 기존 앱 스타일(SkillLevelDefinition, OperationCategory)을 그대로 따름.
///
/// "수와 연산" 영역 3열 구성 (사용자 요청)
/// 1열: 덧셈과 뺄셈 (정수 기본 → 소수 +/− → 분수 +/−, 전략·시각 레벨은 정수 구간)
/// 2열: 곱셈과 나눗셈 (정수·소수·분수 구간마다 곱셈 전부 → 나눗셈 전부)
/// 3열: 여러가지 수 (수의 개념 통합 + 자리값 선두 + 백분율, 패턴, 시그마 등)
/// ※ 네모 방정식(E-EQ)·식의 계산(E-EX)·대소비교 부등식(E-INEQ)은 방정식 탭 초등 영역
///
/// 도형 측정은 geometry 탭 4줄기(삼각형·사각형·원·겉넓이·입체)로 분리 완료
/// ============================================================

// ============================================================
// 1. 숫자 왕국 탐험대
//    - 중학교 정수·유리수·지수로 넘어가기 위한 수 개념 완성
// ============================================================
final numbersKingdomSkillLevels = <SkillLevelDefinition>[
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-NUM-01',
    category: OperationCategory.placeValue,
    levelNumber: 1,
    titleKo: 'Lv 여러가지 수\n억·조 단위까지 큰 수의 자리값',
    titleEn: 'Place value up to hundred millions & trillions',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 4.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-NUM-02',
    category: OperationCategory.placeValue,
    levelNumber: 2,
    titleKo: 'Lv 여러가지 수\n소수자리값 찾기',
    titleEn: 'Find decimal place values',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 4.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-NUM-03',
    category: OperationCategory.fractionConcept,
    levelNumber: 3,
    titleKo: 'Lv 여러가지 수\n분수와 소수의 자유로운 변환',
    titleEn: 'Converting between fractions and decimals',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 5.5,
    horizontalLayout: true,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-NUM-04',
    category: OperationCategory.negativeNumber,
    levelNumber: 4,
    titleKo: 'Lv 여러가지 수\n음수의 의미와 수직선',
    titleEn: 'Meaning of negative numbers and number line',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 5.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-NUM-05',
    category: OperationCategory.negativeNumber,
    levelNumber: 5,
    titleKo: 'Lv 여러가지 수\n절댓값의 의미와 활용',
    titleEn: 'Meaning and use of absolute value',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 4.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-NUM-06',
    category: OperationCategory.placeValue,
    levelNumber: 6,
    titleKo: 'Lv 여러가지 수\n자연수의 크기비교',
    titleEn: 'Natural number size comparison',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 5.0,
    horizontalLayout: true,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-NUM-07',
    category: OperationCategory.fractionConcept,
    levelNumber: 7,
    titleKo: 'Lv 여러가지 수\n대분수를 소수로 변환',
    titleEn: 'Mixed numbers to decimals',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 5.5,
    horizontalLayout: true,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-NUM-08',
    category: OperationCategory.fractionConcept,
    levelNumber: 8,
    titleKo: 'Lv 여러가지 수\n가분수를 소수로 변환',
    titleEn: 'Improper fractions to decimals',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 5.5,
    horizontalLayout: true,
  ),
];

// ============================================================
// 2. 더하고 빼기의 마법사
//    - 괄호, 연산 성질, 긴 식 계산까지 중학교 식으로 연결
// ============================================================
final additionSubtractionMagicSkillLevels = <SkillLevelDefinition>[
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-ADD-20',
    category: OperationCategory.addition,
    levelNumber: 20,
    titleKo: 'Lv 덧셈\n4자리 이상 덧셈의 전략적 계산',
    titleEn: 'Strategic multi-digit addition (4+ digits)',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 4.5,
    horizontalLayout: true,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-SUB-20',
    category: OperationCategory.subtraction,
    levelNumber: 20,
    titleKo: 'Lv 뺄셈\n뺄셈에서 0의 전략적 활용',
    titleEn: 'Strategic use of zero in subtraction',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 4.5,
    horizontalLayout: true,
  ),

  // === 받아내림 시각 지원 전용 레벨 (암산력 강화 목적) ===
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-SUB-21',
    category: OperationCategory.subtraction,
    levelNumber: 21,
    titleKo: 'Lv 뺄셈\n받아내림의 의미와 과정 (시각 지원)',
    titleEn: 'Understanding borrowing with visual support',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-SUB-22',
    category: OperationCategory.subtraction,
    levelNumber: 22,
    titleKo: 'Lv 뺄셈\n받아내림 연습 (시각 + 계산)',
    titleEn: 'Borrowing practice with visual guidance',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-SUB-23',
    category: OperationCategory.subtraction,
    levelNumber: 23,
    titleKo: 'Lv 뺄셈\n받아내림 줄여가기',
    titleEn: 'Reducing reliance on visual borrowing support',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 5.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-ADD-21',
    category: OperationCategory.addition,
    levelNumber: 21,
    titleKo: 'Lv 덧셈과 뺄셈\n괄호가 있는 복잡한 덧셈·뺄셈',
    titleEn: 'Addition and subtraction with parentheses',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.0,
    horizontalLayout: true,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-ADD-22',
    category: OperationCategory.addition,
    levelNumber: 22,
    titleKo: 'Lv 덧셈과 뺄셈\n덧셈·뺄셈의 성질(교환·결합) 활용',
    titleEn: 'Using properties of addition and subtraction',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-ADD-23',
    category: OperationCategory.addition,
    levelNumber: 23,
    titleKo: 'Lv 덧셈과 뺄셈\n괄호 없는 긴 식의 계산 순서',
    titleEn: 'Order of operations without multiplication/division',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-ADD-24',
    category: OperationCategory.addition,
    levelNumber: 24,
    titleKo: 'Lv 덧셈과 뺄셈\n문장제를 식으로 바꾸기 (덧셈·뺄셈)',
    titleEn: 'Translating word problems into expressions',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.0,
  ),

  // === 받아올림 시각 지원 전용 레벨 (암산력 강화 목적) ===
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-ADD-25',
    category: OperationCategory.addition,
    levelNumber: 25,
    titleKo: 'Lv 덧셈\n받아올림의 의미와 과정 (시각 지원)',
    titleEn: 'Understanding carrying with visual support',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-ADD-26',
    category: OperationCategory.addition,
    levelNumber: 26,
    titleKo: 'Lv 덧셈\n받아올림 연습 (시각 + 계산)',
    titleEn: 'Carrying practice with visual guidance',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-ADD-27',
    category: OperationCategory.addition,
    levelNumber: 27,
    titleKo: 'Lv 덧셈\n받아올림 줄여가기',
    titleEn: 'Reducing reliance on visual carrying support',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 5.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-ADD-28',
    category: OperationCategory.addition,
    levelNumber: 28,
    titleKo: 'Lv 덧셈\n받아올림 없이 암산하기',
    titleEn: 'Mental addition without visual support',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 5.0,
  ),
];

// ============================================================
// 3. 곱하기의 첫걸음 + 패턴 마법
//    - 인수분해, 수열, 함수로 가는 가장 중요한 브릿지
// ============================================================
final multiplicationPatternMagicSkillLevels = <SkillLevelDefinition>[
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-MUL-10',
    category: OperationCategory.multiplication,
    levelNumber: 10,
    titleKo: 'Lv 곱셈\n2~3자리 곱셈의 완전한 절차',
    titleEn: 'Complete multi-digit multiplication procedure',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 5.5,
    horizontalLayout: true,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-DIV-10',
    category: OperationCategory.division,
    levelNumber: 10,
    titleKo: 'Lv 나눗셈\n나눗셈의 몫과 나머지, 검산까지',
    titleEn: 'Division with remainder and verification',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 5.5,
    horizontalLayout: true,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-MUL-11',
    category: OperationCategory.divisorMultiple,
    levelNumber: 11,
    titleKo: 'Lv 여러가지 수\n약수와 배수의 개념과 찾기',
    titleEn: 'Understanding and finding divisors and multiples',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-MUL-12',
    category: OperationCategory.divisorMultiple,
    levelNumber: 12,
    titleKo: 'Lv 여러가지 수\n최대공약수와 최소공배수 (개념)',
    titleEn: 'Greatest common divisor and least common multiple',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-PAT-01',
    category: OperationCategory.pattern,
    levelNumber: 1,
    titleKo: 'Lv 여러가지 수\n규칙 찾기와 다음 항 예측',
    titleEn: 'Finding rules and predicting next terms',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-PAT-02',
    category: OperationCategory.pattern,
    levelNumber: 2,
    titleKo: 'Lv 여러가지 수\n규칙을 식으로 표현하기 (기초)',
    titleEn: 'Expressing patterns as expressions',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.5,
  ),
];

// ============================================================
// 통합 리스트 (기존 allSkillLevels에 추가할 용도)
// ============================================================
final elementaryFoundationSkillLevels = <SkillLevelDefinition>[
  ...numbersKingdomSkillLevels,
  ...additionSubtractionMagicSkillLevels,
  ...multiplicationPatternMagicSkillLevels,
  ...decimalMultiplicationLevels,
  ...decimalDivisionLevels,
  ...fractionMultiplicationLevels,
  ...fractionDivisionLevels,
  ...ratioSkillLevels,                    // 비율 E-RT-01~05
  ...percentSkillLevels,                  // 백분율 E-PCT + 비율 심화 E-RT-06~12
  ...elementaryGeometryMeasureLevels,     // 사각형·삼각형·원·입체 (E-QUAD/E-TRM/E-CIR/E-SOL)
  ...elementaryGeometryConceptLevels,      // 초등 도형·측정 보수 신규 유형
  ...elementaryEquationSkillLevels,       // 방정식 탭 초등 (네모 E-EQ)
  ...elementaryCurriculumGapLevels,       // 교육과정 결손: 어림·혼합·시간·단위·각도·자료
];

final elementaryNumberConceptSkillLevels = <SkillLevelDefinition>[
  ...numbersKingdomSkillLevels,
  // 수의 개념은 순수한 수 개념 중심으로 유지 (사용자 요청)
  // 약수배수와 규칙/패턴은 곱하기·나눗셈 열로 이동
];

final elementaryMultiplicationDivisionSkillLevels = <SkillLevelDefinition>[
  for (final level in multiplicationPatternMagicSkillLevels)
    if (level.category == OperationCategory.multiplication ||
        level.category == OperationCategory.division ||
        level.category == OperationCategory.divisorMultiple ||
        level.category == OperationCategory.pattern)
      level,
];

// ============================================================
// 초등 방정식 (네모 □ 입문) — 방정식 탭 초등 영역
// x 대신 네모(□)를 사용하여 일차방정식 개념 자연스럽게 도입
// 명칭: 네모와 덧셈1, 네모와 뺄셈1, 네모와 덧셈문장1 등
// ============================================================
final elementaryEquationIntroSkillLevels = <SkillLevelDefinition>[
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EQ-01',
    category: OperationCategory.basicEquation,
    levelNumber: 1,
    titleKo: 'Lv 방정식\n네모와 덧셈1',
    titleEn: 'Box addition 1',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 5.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EQ-02',
    category: OperationCategory.basicEquation,
    levelNumber: 2,
    titleKo: 'Lv 방정식\n네모와 뺄셈1',
    titleEn: 'Box subtraction 1',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 5.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EQ-03',
    category: OperationCategory.basicEquation,
    levelNumber: 3,
    titleKo: 'Lv 방정식\n네모와 곱셈1',
    titleEn: 'Box multiplication 1',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 5.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EQ-04',
    category: OperationCategory.basicEquation,
    levelNumber: 4,
    titleKo: 'Lv 방정식\n네모와 나눗셈1',
    titleEn: 'Box division 1',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EQ-05',
    category: OperationCategory.basicEquation,
    levelNumber: 5,
    titleKo: 'Lv 방정식\n네모와 혼합1',
    titleEn: 'Box mixed operations 1',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.0,
  ),

  // === 확장: 네모 방정식 시리즈 (사용자 요청 명칭 "네모와 덧셈1" 등) ===
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EQ-10',
    category: OperationCategory.basicEquation,
    levelNumber: 10,
    titleKo: 'Lv 방정식\n네모와 덧셈2 (더 큰 수)',
    titleEn: 'Box addition 2 (larger numbers)',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 5.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EQ-11',
    category: OperationCategory.basicEquation,
    levelNumber: 11,
    titleKo: 'Lv 방정식\n네모와 뺄셈2',
    titleEn: 'Box subtraction 2',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 5.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EQ-12',
    category: OperationCategory.basicEquation,
    levelNumber: 12,
    titleKo: 'Lv 방정식\n네모와 곱셈2',
    titleEn: 'Box multiplication 2',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.0,
  ),

  // === 문장제 (Lv6~10 mapping, 사용자 요청) ===
  // Lv6~10: 네모와 덧셈/뺄셈/곱셈/나눗셈/혼합 문장제 (객체: 연필/지우개/학생/책/사과 등 5마다 회전, 형식 약간 변형)
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EQ-13',
    category: OperationCategory.basicEquation,
    levelNumber: 13,
    titleKo: 'Lv 방정식\n네모와 덧셈 문장제1',
    titleEn: 'Box addition word problem 1',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EQ-14',
    category: OperationCategory.basicEquation,
    levelNumber: 14,
    titleKo: 'Lv 방정식\n네모와 뺄셈 문장제1',
    titleEn: 'Box subtraction word problem 1',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EQ-15',
    category: OperationCategory.basicEquation,
    levelNumber: 15,
    titleKo: 'Lv 방정식\n네모와 곱셈 문장제1',
    titleEn: 'Box multiplication word problem 1',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EQ-16',
    category: OperationCategory.basicEquation,
    levelNumber: 16,
    titleKo: 'Lv 방정식\n네모와 나눗셈 문장제1',
    titleEn: 'Box division word problem 1',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EQ-17',
    category: OperationCategory.basicEquation,
    levelNumber: 17,
    titleKo: 'Lv 방정식\n네모와 혼합 문장제1',
    titleEn: 'Box mixed word problem 1',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.5,
  ),
];

/// E-EQ ↔ E-EX 브릿지 (방정식 탭 초등)
final elementaryEquationBridgeSkillLevels = <SkillLevelDefinition>[
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EQ-06',
    category: OperationCategory.basicEquation,
    levelNumber: 6,
    titleKo: 'Lv 방정식\n네모두개1 (두 네모 방정식)',
    titleEn: 'Two boxes equation 1',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EQ-07',
    category: OperationCategory.basicEquation,
    levelNumber: 7,
    titleKo: 'Lv 방정식\n네모문자1 (네모를 문자로)',
    titleEn: 'Box to letter 1',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EQ-08',
    category: OperationCategory.basicEquation,
    levelNumber: 8,
    titleKo: 'Lv 방정식\n네모문자2 (문자를 네모로)',
    titleEn: 'Letter to box 2',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EQ-09',
    category: OperationCategory.basicEquation,
    levelNumber: 9,
    titleKo: 'Lv 방정식\n네모혼합1 (네모와 문자 혼합)',
    titleEn: 'Mixed box and letter 1',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.5,
  ),
];

/// 초등 대소비교 부등식 — 방정식 탭 (E-INEQ)
/// 1의 자리 → 10의 자리 → 100의 자리 → 덧셈·뺄셈·곱셈·나눗셈 식 비교
final elementaryInequalitySkillLevels = <SkillLevelDefinition>[
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-INEQ-01',
    category: OperationCategory.linearInequality,
    levelNumber: 1,
    titleKo: 'Lv 부등식\n1의 자리 대소비교',
    titleEn: 'Ones place comparison',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 5.0,
    horizontalLayout: true,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-INEQ-02',
    category: OperationCategory.linearInequality,
    levelNumber: 2,
    titleKo: 'Lv 부등식\n10의 자리 대소비교',
    titleEn: 'Tens place comparison',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 5.0,
    horizontalLayout: true,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-INEQ-03',
    category: OperationCategory.linearInequality,
    levelNumber: 3,
    titleKo: 'Lv 부등식\n100의 자리 대소비교',
    titleEn: 'Hundreds place comparison',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 5.5,
    horizontalLayout: true,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-INEQ-04',
    category: OperationCategory.linearInequality,
    levelNumber: 4,
    titleKo: 'Lv 부등식\n덧셈이 있는 대소비교',
    titleEn: 'Comparison with addition',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.0,
    horizontalLayout: true,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-INEQ-05',
    category: OperationCategory.linearInequality,
    levelNumber: 5,
    titleKo: 'Lv 부등식\n뺄셈이 있는 대소비교',
    titleEn: 'Comparison with subtraction',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.0,
    horizontalLayout: true,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-INEQ-06',
    category: OperationCategory.linearInequality,
    levelNumber: 6,
    titleKo: 'Lv 부등식\n곱셈이 있는 대소비교',
    titleEn: 'Comparison with multiplication',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.0,
    horizontalLayout: true,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-INEQ-07',
    category: OperationCategory.linearInequality,
    levelNumber: 7,
    titleKo: 'Lv 부등식\n나눗셈이 있는 대소비교',
    titleEn: 'Comparison with division',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.5,
    horizontalLayout: true,
  ),
];

final elementaryEquationSkillLevels = <SkillLevelDefinition>[
  ...elementaryEquationIntroSkillLevels,
  ...elementaryEquationBridgeSkillLevels,
  ...expressionWithSubstitutionLevels,
  ...elementaryInequalitySkillLevels,
];

/// 겉넓이·입체 줄기 전용 (E-SOL)
final elementaryShapeMeasurementLevels = elementarySolidMeasureLevels;

/// 덧셈·뺄셈 열 표시 구간 (레벨 id는 유지 — 문제 생성기와 1:1 매칭)
enum ElementaryAddSubTier { basic, decimal, fraction }

ElementaryAddSubTier elementaryAddSubTier(String levelId) {
  if (levelId.startsWith('add_') || levelId.startsWith('sub_')) {
    final prefix = levelId.startsWith('add_') ? 'add_' : 'sub_';
    final num = int.tryParse(levelId.replaceFirst(prefix, ''));
    if (num != null) {
      if (num >= 13 && num <= 15) return ElementaryAddSubTier.decimal;
      if (num >= 16) return ElementaryAddSubTier.fraction;
    }
  }
  return ElementaryAddSubTier.basic;
}

/// 맵 표시 순서 (id 고정). 시각 도입 → 두 자리 연습 → 세 자리 → 성질·괄호 → 네 자리 → 소수 → 분수.
const elementaryAddSubOrderIds = <String>[
  'add_01', 'sub_01', 'add_02', 'sub_02', 'add_04', 'sub_03', 'add_05',
  'sub_04', 'add_06', 'sub_05', 'E-ADD-25', 'E-SUB-21', 'add_08', 'sub_06',
  'add_09', 'sub_07', 'add_10', 'sub_08', 'E-ADD-26', 'sub_09', 'E-ADD-27',
  'sub_10', 'E-SUB-22', 'E-ADD-28', 'E-SUB-23', 'add_11', 'sub_11', 'add_12',
  'sub_12', 'E-ADD-22', 'E-ADD-23', 'E-ADD-21', 'E-ADD-24', 'E-ADD-20',
  'E-SUB-20', 'add_13', 'sub_13', 'add_14', 'sub_14', 'add_15', 'sub_15',
  'add_16', 'sub_16', 'add_17', 'sub_17', 'add_18', 'sub_18', 'add_19',
  'sub_19', 'add_20', 'sub_20',
];

/// 덧셈(또는 뺄셈) 줄 안에서 1부터 세는 표시 번호. 없으면 0.
int elementaryAddSubDisplayIndex(String id) {
  final wantAdd = id.startsWith('add_') || id.startsWith('E-ADD-');
  final wantSub = id.startsWith('sub_') || id.startsWith('E-SUB-');
  if (!wantAdd && !wantSub) return 0;
  var n = 0;
  for (final x in elementaryAddSubOrderIds) {
    final isAdd = x.startsWith('add_') || x.startsWith('E-ADD-');
    final isSub = x.startsWith('sub_') || x.startsWith('E-SUB-');
    if (wantAdd && isAdd) n++;
    if (wantSub && isSub) n++;
    if (x == id) return n;
  }
  return 0;
}

/// 덧셈·뺄셈 열: [elementaryAddSubOrderIds] 순서. 목록에 없는 id는 뒤에 붙인다.
List<SkillLevelDefinition> orderElementaryAddSubLevels(
  List<SkillLevelDefinition> levels,
) {
  final byId = <String, SkillLevelDefinition>{
    for (final level in levels) level.id: level,
  };
  final out = <SkillLevelDefinition>[];
  for (final id in elementaryAddSubOrderIds) {
    final level = byId.remove(id);
    if (level != null) out.add(level);
  }
  out.addAll(byId.values);
  return out;
}

/// 곱셈·나눗셈 열 표시 구간 (레벨 id 유지 — 문제 생성기와 1:1)
enum ElementaryMulDivTier { general, decimal, fraction }

ElementaryMulDivTier elementaryMulDivTier(String levelId) {
  if (levelId.startsWith('E-DM-') || levelId.startsWith('E-DD-')) {
    return ElementaryMulDivTier.decimal;
  }
  if (levelId.startsWith('E-FM-') || levelId.startsWith('E-FD-')) {
    return ElementaryMulDivTier.fraction;
  }
  return ElementaryMulDivTier.general;
}

/// 구간 내: 곱셈 전부 → 나눗셈 전부 (levelNumber 순)
List<SkillLevelDefinition> _mulThenDivTier(
  List<SkillLevelDefinition> tier,
) {
  final multiplications = [
    for (final level in tier)
      if (level.category == OperationCategory.multiplication) level,
  ]..sort((a, b) => a.levelNumber.compareTo(b.levelNumber));
  final divisions = [
    for (final level in tier)
      if (level.category == OperationCategory.division) level,
  ]..sort(
      (a, b) =>
          _elementaryDivisionSortKey(a).compareTo(_elementaryDivisionSortKey(b)),
    );
  return [...multiplications, ...divisions];
}

/// div_02~09 → div_adv_01~04 → div_10~20 → 그 밖(E-DIV-10).
int _elementaryDivisionSortKey(SkillLevelDefinition level) {
  final id = level.id;
  if (id.startsWith('div_adv_')) {
    final n = int.tryParse(id.replaceFirst('div_adv_', '')) ?? 0;
    return 90 + n;
  }
  if (RegExp(r'^div_\d+$').hasMatch(id)) {
    final n = int.parse(id.replaceFirst('div_', ''));
    if (n <= 9) return n;
    return 100 + n;
  }
  return 1000 + level.levelNumber;
}

/// 곱셈·나눗셈 열: 정수 → 소수 → 분수, 구간마다 곱셈 먼저 · 나눗셈 나중
List<SkillLevelDefinition> orderElementaryMulDivLevels(
  List<SkillLevelDefinition> levels,
) {
  final general = <SkillLevelDefinition>[];
  final decimal = <SkillLevelDefinition>[];
  final fraction = <SkillLevelDefinition>[];
  for (final level in levels) {
    switch (elementaryMulDivTier(level.id)) {
      case ElementaryMulDivTier.general:
        general.add(level);
      case ElementaryMulDivTier.decimal:
        decimal.add(level);
      case ElementaryMulDivTier.fraction:
        fraction.add(level);
    }
  }
  return [
    ..._mulThenDivTier(general),
    ..._mulThenDivTier(decimal),
    ..._mulThenDivTier(fraction),
  ];
}

/// 초등 "수와 연산" 3열 (사용자 요청)
const List<String> elementaryFoundationTreeNames = [
  '덧셈과 뺄셈',
  '곱셈과 나눗셈',
  '여러가지 수',
];

/// 각 트리별 레벨 그룹 (사용자 요청: 수와 연산 3열)
/// (실제 트리 렌더링은 skill_tree_map.dart의 display grouping 로직 사용)
final Map<String, List<SkillLevelDefinition>> elementaryFoundationTreesByName =
    {
      '덧셈과 뺄셈': orderElementaryAddSubLevels([
        ...additionSkillLevels,
        ...subtractionSkillLevels,
        ...additionSubtractionMagicSkillLevels,
      ]),
      '곱셈과 나눗셈': orderElementaryMulDivLevels([
        ...multiplicationSkillLevels,
        ...divisionSkillLevels,
        ...multiplicationPatternMagicSkillLevels.where(
          (l) => l.id == 'E-MUL-10' || l.id == 'E-DIV-10',
        ),
        ...decimalMultiplicationLevels,
        ...decimalDivisionLevels,
        ...fractionMultiplicationLevels,
        ...fractionDivisionLevels,
      ]),
      '여러가지 수': [
        ...numbersKingdomSkillLevels,
        ...ratioSkillLevels,
        ...percentSkillLevels,
        ...elementaryRoundingRangeLevels, // 이상·이하·올림·버림·반올림
        ...elementaryMixedOpsLevels, // 사칙 혼합 계산
      ], // 수의 개념 + 자리값 + 비율·백분율 + 어림·혼합
    };

// ============================================================
// 곱셈과 나눗셈 열 — 트리 순서: 정수(×→÷) → 소수(×→÷) → 분수(×→÷)
// (표시 순서: orderElementaryMulDivLevels / skill_tree_map.dart)
// ============================================================

// 소수 ×÷ (E-DM/E-DD) · 분수 ×÷ (E-FM/E-FD) — 트리 표시는 정수 다음 소수, 그다음 분수

final decimalMultiplicationLevels = <SkillLevelDefinition>[
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-DM-01',
    category: OperationCategory.multiplication,
    levelNumber: 19,
    titleKo: 'Lv 곱셈\n소수 × 자연수 (한 자리)',
    titleEn: 'One-place decimal × natural number',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-DM-02',
    category: OperationCategory.multiplication,
    levelNumber: 20,
    titleKo: 'Lv 곱셈\n소수 × 소수 (한 자리)',
    titleEn: 'One-place decimal × one-place decimal',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-DM-03',
    category: OperationCategory.multiplication,
    levelNumber: 21,
    titleKo: 'Lv 곱셈\n소수(둘째 자리) × 자연수',
    titleEn: 'Two-place decimal × natural number',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.0,
  ),
];

final decimalDivisionLevels = <SkillLevelDefinition>[
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-DD-01',
    category: OperationCategory.division,
    levelNumber: 17,
    titleKo: 'Lv 나눗셈\n소수(한 자리) ÷ 자연수',
    titleEn: 'One-place decimal ÷ natural number',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-DD-02',
    category: OperationCategory.division,
    levelNumber: 18,
    titleKo: 'Lv 나눗셈\n자연수 ÷ 소수(한 자리)',
    titleEn: 'Natural number ÷ one-place decimal',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-DD-03',
    category: OperationCategory.division,
    levelNumber: 19,
    titleKo: 'Lv 나눗셈\n소수 ÷ 소수 (자릿수 맞추기)',
    titleEn: 'Decimal ÷ decimal (align places)',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.5,
  ),
];

final fractionMultiplicationLevels = <SkillLevelDefinition>[
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-FM-01',
    category: OperationCategory.multiplication,
    levelNumber: 20,
    titleKo: 'Lv 곱셈\n자연수 × 진분수 (그림·색칠·계산)',
    titleEn: 'Natural number × proper fraction (visual & compute)',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-FM-07',
    category: OperationCategory.multiplication,
    levelNumber: 21,
    titleKo: 'Lv 곱셈\n단위분수 × 자연수 (1/n × k)',
    titleEn: 'Unit fraction × natural number',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-FM-02',
    category: OperationCategory.multiplication,
    levelNumber: 22,
    titleKo: 'Lv 곱셈\n자연수 × 가분수 (대분수로 답)',
    titleEn: 'Natural number × improper fraction (mixed answer)',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-FM-03',
    category: OperationCategory.multiplication,
    levelNumber: 23,
    titleKo: 'Lv 곱셈\n진분수 × 진분수 (분자·분모 각각 곱)',
    titleEn: 'Proper × proper (multiply numerators & denominators)',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-FM-04',
    category: OperationCategory.multiplication,
    levelNumber: 24,
    titleKo: 'Lv 곱셈\n진분수 × 진분수 (공약수 약분)',
    titleEn: 'Proper × proper (simplify with GCD)',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-FM-05',
    category: OperationCategory.multiplication,
    levelNumber: 25,
    titleKo: 'Lv 곱셈\n대분수 × 자연수 (가분수로 바꿔 계산)',
    titleEn: 'Mixed number × natural number',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-FM-06',
    category: OperationCategory.multiplication,
    levelNumber: 26,
    titleKo: 'Lv 곱셈\n분수 곱셈 문장제 (실생활)',
    titleEn: 'Fraction multiplication word problems',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.0,
  ),
];

final fractionDivisionLevels = <SkillLevelDefinition>[
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-FD-01',
    category: OperationCategory.division,
    levelNumber: 20,
    titleKo: 'Lv 나눗셈\n자연수 ÷ 진분수 (역수로 곱하기)',
    titleEn: 'Natural number ÷ proper fraction (reciprocal)',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-FD-02',
    category: OperationCategory.division,
    levelNumber: 21,
    titleKo: 'Lv 나눗셈\n진분수 ÷ 자연수 (분모에 자연수 곱)',
    titleEn: 'Proper fraction ÷ natural number',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-FD-03',
    category: OperationCategory.division,
    levelNumber: 22,
    titleKo: 'Lv 나눗셈\n대분수·가분수 ÷ 자연수',
    titleEn: 'Mixed/improper fraction ÷ natural number',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-FD-04',
    category: OperationCategory.division,
    levelNumber: 23,
    titleKo: 'Lv 나눗셈\n분수 ÷ 분수 (역수·곱셈으로 바꾸기)',
    titleEn: 'Fraction ÷ fraction (invert & multiply)',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-FD-05',
    category: OperationCategory.division,
    levelNumber: 24,
    titleKo: 'Lv 나눗셈\n분수 ÷ 분수 (약분·기약분수)',
    titleEn: 'Fraction ÷ fraction (simplify fully)',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-FD-06',
    category: OperationCategory.division,
    levelNumber: 25,
    titleKo: 'Lv 나눗셈\n분수 나눗셈 문장제 (실생활)',
    titleEn: 'Fraction division word problems',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.5,
  ),
];

// ============================================================
// 보강: 소인수분해는 중등으로 이동 → 제외
// 대신 초등 수와 연산 나머지 핵심 보강 (비와 비율 + 백분율 실생활)
// ============================================================

final ratioSkillLevels = <SkillLevelDefinition>[
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-RT-01',
    category: OperationCategory.ratio,
    levelNumber: 22,
    titleKo: 'Lv 비율\n비의 뜻과 간단한 표현',
    titleEn: 'Meaning of ratio and simple representation',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-RT-02',
    category: OperationCategory.ratio,
    levelNumber: 23,
    titleKo: 'Lv 비율\n등가비율과 단순비',
    titleEn: 'Equivalent ratios and simplest form',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-RT-03',
    category: OperationCategory.ratio,
    levelNumber: 24,
    titleKo: 'Lv 비율\n비례식과 비례식 풀기',
    titleEn: 'Proportion and solving basic proportions',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-RT-04',
    category: OperationCategory.ratio,
    levelNumber: 25,
    titleKo: 'Lv 비율\n비례 배분',
    titleEn: 'Ratio distribution / dividing in a given ratio',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-RT-05',
    category: OperationCategory.ratio,
    levelNumber: 26,
    titleKo: 'Lv 비율\n비율 문장제 (실생활)',
    titleEn: 'Real-life ratio word problems',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.0,
  ),
];

final percentSkillLevels = <SkillLevelDefinition>[
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-PCT-01',
    category: OperationCategory.percent,
    levelNumber: 20,
    titleKo: 'Lv 백분율\n백분율의 의미와 100칸 색칠',
    titleEn: 'Meaning of percent and shading 100-grid',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-PCT-02',
    category: OperationCategory.percent,
    levelNumber: 21,
    titleKo: 'Lv 백분율\n할인율과 판매가',
    titleEn: 'Discount rate and sale price',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-PCT-03',
    category: OperationCategory.percent,
    levelNumber: 22,
    titleKo: 'Lv 백분율\n인상률과 원가',
    titleEn: 'Increase rate and original price',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-PCT-04',
    category: OperationCategory.percent,
    levelNumber: 23,
    titleKo: 'Lv 백분율\n농도와 혼합',
    titleEn: 'Concentration and mixture problems',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-PCT-05',
    category: OperationCategory.percent,
    levelNumber: 24,
    titleKo: 'Lv 백분율\n여러 가지 백분율 문장제',
    titleEn: 'Various percent word problems (tax, interest, etc.)',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-PCT-06',
    category: OperationCategory.percent,
    levelNumber: 25,
    titleKo: 'Lv 백분율\n백분율 ↔ 분수·소수 변환',
    titleEn: 'Converting between percent, fraction, and decimal',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 6.5,
  ),

  // === Task1: 여러가지 수 고급 보강 (비율 + 퍼센트 마스터) ===
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-RT-06',
    category: OperationCategory.ratio,
    levelNumber: 27,
    titleKo: 'Lv 비율\n비례식 고급 문장제',
    titleEn: 'Advanced proportion word problems',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-RT-07',
    category: OperationCategory.ratio,
    levelNumber: 28,
    titleKo: 'Lv 비율\n비율과 속력·농도',
    titleEn: 'Ratio applications: speed and concentration',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.5,
  ),

  // === 비율 고급 보강 (여러가지 수 pillar 대폭 강화) ===
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-RT-08',
    category: OperationCategory.ratio,
    levelNumber: 29,
    titleKo: 'Lv 비율\n지도 비율과 실제 거리',
    titleEn: 'Map scale and real distance',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-RT-09',
    category: OperationCategory.ratio,
    levelNumber: 30,
    titleKo: 'Lv 비율\n비례 배분 고급',
    titleEn: 'Advanced ratio distribution problems',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-RT-10',
    category: OperationCategory.ratio,
    levelNumber: 31,
    titleKo: 'Lv 비율\n비와 비례식 종합',
    titleEn: 'Comprehensive ratio and proportion problems',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 9.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-RT-11',
    category: OperationCategory.ratio,
    levelNumber: 32,
    titleKo: '속력·시간·거리의 비율 문제',
    titleEn: 'Speed, time, and distance ratio problems',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-RT-12',
    category: OperationCategory.ratio,
    levelNumber: 33,
    titleKo: '비율 문장제 최종 종합',
    titleEn: 'Final comprehensive ratio word problems',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 9.0,
  ),

  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-PCT-07',
    category: OperationCategory.percent,
    levelNumber: 26,
    titleKo: '퍼센트 오차와 비교',
    titleEn: 'Percent error and comparison',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-PCT-08',
    category: OperationCategory.percent,
    levelNumber: 27,
    titleKo: '연속 퍼센트 변화',
    titleEn: 'Successive percent changes (increase then decrease)',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.5,
  ),

  // === 퍼센트 고급 보강 (여러가지 수 pillar 강화) ===
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-PCT-09',
    category: OperationCategory.percent,
    levelNumber: 28,
    titleKo: '할인율과 정가 역산',
    titleEn: 'Finding original price from discount rate',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-PCT-10',
    category: OperationCategory.percent,
    levelNumber: 29,
    titleKo: '인상 후 할인, 최종 가격 계산',
    titleEn: 'Price after increase then discount',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-PCT-11',
    category: OperationCategory.percent,
    levelNumber: 30,
    titleKo: '퍼센트로 비교하기',
    titleEn: 'Comparing quantities using percent',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-PCT-12',
    category: OperationCategory.percent,
    levelNumber: 31,
    titleKo: '퍼센트 오차와 정확도',
    titleEn: 'Percent error and accuracy',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-PCT-13',
    category: OperationCategory.percent,
    levelNumber: 32,
    titleKo: '실생활 퍼센트 종합 문제',
    titleEn: 'Comprehensive real-life percent problems',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 9.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'E-PCT-14',
    category: OperationCategory.percent,
    levelNumber: 33,
    titleKo: '퍼센트와 비율의 연결',
    titleEn: 'Connecting percent and ratio',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.0,
  ),
];

// ============================================================
// 식의 계산 보강: 문장 → 식 만들기 + 변수 대입 (사용자 요청)
// - 분배법칙은 중등으로 제외
// - 초반에는 "문자(변수)에 숫자 대입" 개념을 화살표 시각화로 단계적 학습
// - 식 = 문자 표현 → 구체 숫자 대입 → 계산 순으로 진행
// ============================================================

final expressionWithSubstitutionLevels = <SkillLevelDefinition>[
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EX-01',
    category: OperationCategory.expressionCalculation,
    levelNumber: 10,
    titleKo: '문장으로 식 만들기 (기초)',
    titleEn: 'Making expressions from sentences (basic)',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EX-02',
    category: OperationCategory.expressionCalculation,
    levelNumber: 11,
    titleKo: '문자에 숫자 대입하기 (화살표 시각)',
    titleEn: 'Substituting numbers into variables (with arrows)',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.5,
    // 초반 5문제는 시각 대입 위젯 강제
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EX-03',
    category: OperationCategory.expressionCalculation,
    levelNumber: 12,
    titleKo: '대입 후 계산하기',
    titleEn: 'Calculate after substitution',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EX-04',
    category: OperationCategory.expressionCalculation,
    levelNumber: 13,
    titleKo: '복합 문장 → 식 + 대입',
    titleEn: 'Complex sentences to expression + substitution',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EX-05',
    category: OperationCategory.expressionCalculation,
    levelNumber: 14,
    titleKo: '식 만들기와 대입 문장제',
    titleEn: 'Word problems: build expression and substitute',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EX-06',
    category: OperationCategory.expressionCalculation,
    levelNumber: 15,
    titleKo: '다단계 식과 대입',
    titleEn: 'Multi-step expressions and substitution',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 9.0,
  ),

  // === Phase 1 확장: 식의 계산 보강 (E-EX-07 ~ E-EX-14) ===
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EX-07',
    category: OperationCategory.expressionCalculation,
    levelNumber: 16,
    titleKo: '연산 우선순위와 괄호의 의미',
    titleEn: 'Order of operations and meaning of parentheses',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EX-08',
    category: OperationCategory.expressionCalculation,
    levelNumber: 17,
    titleKo: '식의 구조 이해 (항, 계수, 상수)',
    titleEn: 'Understanding expression structure (terms, coefficients, constants)',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EX-09',
    category: OperationCategory.expressionCalculation,
    levelNumber: 18,
    titleKo: '여러 가지 상황에서 식 만들기',
    titleEn: 'Creating expressions from various real-life situations',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EX-10',
    category: OperationCategory.expressionCalculation,
    levelNumber: 19,
    titleKo: '대입을 통한 식의 값 비교',
    titleEn: 'Comparing values of expressions through substitution',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EX-11',
    category: OperationCategory.expressionCalculation,
    levelNumber: 20,
    titleKo: '식과 문장의 대응 관계',
    titleEn: 'Correspondence between expressions and sentences',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 7.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EX-12',
    category: OperationCategory.expressionCalculation,
    levelNumber: 21,
    titleKo: '복잡한 문장 → 다단계 식 만들기',
    titleEn: 'Complex sentences to multi-step expressions',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 9.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EX-13',
    category: OperationCategory.expressionCalculation,
    levelNumber: 22,
    titleKo: '대입 후 식 간단히 하기',
    titleEn: 'Simplify expressions after substitution',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EX-14',
    category: OperationCategory.expressionCalculation,
    levelNumber: 23,
    titleKo: '식 만들기와 대입 종합 문제',
    titleEn: 'Comprehensive problems: build expression and substitute',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 9.5,
  ),

  // === 추가 확장 (C 작업): E-EX-15 ~ E-EX-20 (총 20개 목표) ===
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EX-15',
    category: OperationCategory.expressionCalculation,
    levelNumber: 24,
    titleKo: '식의 값이 같은지 판단하기',
    titleEn: 'Determining if expressions have equal values',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EX-16',
    category: OperationCategory.expressionCalculation,
    levelNumber: 25,
    titleKo: '거꾸로: 결과로부터 식 추측하기',
    titleEn: 'Working backwards: inferring expressions from results',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EX-17',
    category: OperationCategory.expressionCalculation,
    levelNumber: 26,
    titleKo: '일상생활 속 다단계 식 만들기',
    titleEn: 'Creating multi-step expressions from daily life',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EX-18',
    category: OperationCategory.expressionCalculation,
    levelNumber: 27,
    titleKo: '식과 표·그래프의 관계',
    titleEn: 'Relationship between expressions, tables, and graphs',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EX-19',
    category: OperationCategory.expressionCalculation,
    levelNumber: 28,
    titleKo: '조건에 맞는 식 찾기',
    titleEn: 'Finding expressions that satisfy given conditions',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 8.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.equations,
    id: 'E-EX-20',
    category: OperationCategory.expressionCalculation,
    levelNumber: 29,
    titleKo: '식 만들기와 대입 최종 종합',
    titleEn: 'Final comprehensive: expression creation and substitution',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 9.5,
  ),
];
