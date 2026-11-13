import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

/// 2022 개정 초등 수학 교육과정 대비 결손 유형 보강.
///
/// | 영역 | ID | 내용 |
/// |------|-----|------|
/// | 수와 연산 | E-RND | 수의 범위·올림·버림·반올림 |
/// | 수와 연산 | E-MIX | 사칙 혼합 계산 |
/// | 도형과 측정 | E-TIME | 시각과 시간 |
/// | 도형과 측정 | E-UNIT | 길이·들이·무게 단위 |
/// | 도형과 측정 | E-ANG | 각·각도·내각의 합 |
/// | 자료와 가능성 | E-DATA | 표·그래프·평균·가능성 |

SkillLevelDefinition _num(
  String id,
  int n,
  OperationCategory cat,
  String ko,
  String en,
  double s, {
  MathSkillTab tab = MathSkillTab.numbersAndExpressions,
}) {
  return SkillLevelDefinition(
    tab: tab,
    id: id,
    category: cat,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.elementary,
    sGradeSeconds: s,
    implemented: true,
  );
}

// ── 수와 연산: 수의 범위 · 올림·버림·반올림 (6수01-02~03) ──
final elementaryRoundingRangeLevels = <SkillLevelDefinition>[
  _num(
    'E-RND-01',
    40,
    OperationCategory.placeValue,
    'Lv 여러가지 수\n이상·이하·초과·미만',
    'At least, at most, greater/less than',
    5.5,
  ),
  _num(
    'E-RND-02',
    41,
    OperationCategory.placeValue,
    'Lv 여러가지 수\n올림',
    'Rounding up',
    5.5,
  ),
  _num(
    'E-RND-03',
    42,
    OperationCategory.placeValue,
    'Lv 여러가지 수\n버림',
    'Rounding down (truncation)',
    5.5,
  ),
  _num(
    'E-RND-04',
    43,
    OperationCategory.placeValue,
    'Lv 여러가지 수\n반올림',
    'Rounding half up',
    6.0,
  ),
  _num(
    'E-RND-05',
    44,
    OperationCategory.placeValue,
    'Lv 여러가지 수\n어림(올림·버림·반올림) 종합',
    'Estimation: round up/down/half',
    6.5,
  ),
];

// ── 수와 연산: 자연수 사칙 혼합 계산 (6수01-01) ──
final elementaryMixedOpsLevels = <SkillLevelDefinition>[
  _num(
    'E-MIX-01',
    45,
    OperationCategory.placeValue,
    'Lv 여러가지 수\n사칙 혼합 (×÷ 우선)',
    'Mixed ops: ×÷ before +−',
    6.0,
  ),
  _num(
    'E-MIX-02',
    46,
    OperationCategory.placeValue,
    'Lv 여러가지 수\n괄호가 있는 사칙 혼합',
    'Mixed ops with parentheses',
    6.5,
  ),
  _num(
    'E-MIX-03',
    47,
    OperationCategory.placeValue,
    'Lv 여러가지 수\n사칙 혼합 문장제',
    'Mixed operations word problems',
    7.5,
  ),
];

// ── 도형과 측정: 시각과 시간 ──
final elementaryTimeLevels = <SkillLevelDefinition>[
  _num(
    'E-TIME-01',
    1,
    OperationCategory.measurement,
    '시·분 관계와 환산',
    'Hours and minutes conversion',
    5.5,
    tab: MathSkillTab.geometry,
  ),
  _num(
    'E-TIME-02',
    2,
    OperationCategory.measurement,
    '초 단위와 시간 환산',
    'Seconds and time conversion',
    6.0,
    tab: MathSkillTab.geometry,
  ),
  _num(
    'E-TIME-03',
    3,
    OperationCategory.measurement,
    '몇 분 후·전 시각',
    'Time after/before N minutes',
    6.5,
    tab: MathSkillTab.geometry,
  ),
  _num(
    'E-TIME-04',
    4,
    OperationCategory.measurement,
    '시간의 덧셈·뺄셈',
    'Adding and subtracting times',
    7.0,
    tab: MathSkillTab.geometry,
  ),
  _num(
    'E-TIME-05',
    5,
    OperationCategory.measurement,
    '시간 문장제',
    'Time word problems',
    7.5,
    tab: MathSkillTab.geometry,
  ),
];

// ── 도형과 측정: 길이·들이·무게 단위 ──
final elementaryUnitLevels = <SkillLevelDefinition>[
  _num(
    'E-UNIT-01',
    6,
    OperationCategory.measurement,
    '길이 단위 환산 (mm·cm·m·km)',
    'Length unit conversion',
    5.5,
    tab: MathSkillTab.geometry,
  ),
  _num(
    'E-UNIT-02',
    7,
    OperationCategory.measurement,
    '들이 단위 환산 (mL·L)',
    'Capacity unit conversion',
    5.5,
    tab: MathSkillTab.geometry,
  ),
  _num(
    'E-UNIT-03',
    8,
    OperationCategory.measurement,
    '무게 단위 환산 (g·kg·t)',
    'Mass unit conversion',
    5.5,
    tab: MathSkillTab.geometry,
  ),
  _num(
    'E-UNIT-04',
    9,
    OperationCategory.measurement,
    '길이의 덧셈·뺄셈',
    'Length addition and subtraction',
    6.5,
    tab: MathSkillTab.geometry,
  ),
  _num(
    'E-UNIT-05',
    10,
    OperationCategory.measurement,
    '들이·무게의 덧셈·뺄셈',
    'Capacity and mass add/sub',
    6.5,
    tab: MathSkillTab.geometry,
  ),
  _num(
    'E-UNIT-06',
    11,
    OperationCategory.measurement,
    '단위 환산 문장제',
    'Unit conversion word problems',
    7.5,
    tab: MathSkillTab.geometry,
  ),
];

// ── 도형과 측정: 각·각도 ──
final elementaryAngleLevels = <SkillLevelDefinition>[
  _num(
    'E-ANG-01',
    1,
    OperationCategory.elementaryTriangle,
    '각·직각·예각·둔각',
    'Angles: right, acute, obtuse',
    5.5,
    tab: MathSkillTab.geometry,
  ),
  _num(
    'E-ANG-02',
    2,
    OperationCategory.elementaryTriangle,
    '각도의 합과 차 (직선·평각)',
    'Angle sum and difference',
    6.0,
    tab: MathSkillTab.geometry,
  ),
  _num(
    'E-ANG-03',
    3,
    OperationCategory.elementaryTriangle,
    '삼각형 내각의 합',
    'Triangle interior angle sum',
    6.0,
    tab: MathSkillTab.geometry,
  ),
  _num(
    'E-ANG-04',
    4,
    OperationCategory.elementaryTriangle,
    '사각형 내각의 합',
    'Quadrilateral interior angle sum',
    6.5,
    tab: MathSkillTab.geometry,
  ),
  _num(
    'E-ANG-05',
    5,
    OperationCategory.elementaryTriangle,
    '수직과 평행',
    'Perpendicular and parallel',
    6.0,
    tab: MathSkillTab.geometry,
  ),
];

// ── 자료와 가능성 ──
final elementaryDataLevels = <SkillLevelDefinition>[
  _num(
    'E-DATA-01',
    1,
    OperationCategory.statistics,
    '분류와 개수 세기',
    'Classification and counting',
    5.5,
    tab: MathSkillTab.probability,
  ),
  _num(
    'E-DATA-02',
    2,
    OperationCategory.statistics,
    '표 읽고 해석하기',
    'Reading and interpreting tables',
    6.0,
    tab: MathSkillTab.probability,
  ),
  _num(
    'E-DATA-03',
    3,
    OperationCategory.statistics,
    '막대그래프 해석',
    'Bar graph interpretation',
    6.5,
    tab: MathSkillTab.probability,
  ),
  _num(
    'E-DATA-04',
    4,
    OperationCategory.statistics,
    '꺾은선그래프 해석',
    'Line graph interpretation',
    6.5,
    tab: MathSkillTab.probability,
  ),
  _num(
    'E-DATA-05',
    5,
    OperationCategory.statistics,
    '평균 구하기',
    'Finding the average (mean)',
    6.5,
    tab: MathSkillTab.probability,
  ),
  _num(
    'E-DATA-06',
    6,
    OperationCategory.probability,
    '가능성 말로 나타내기',
    'Describing likelihood in words',
    6.0,
    tab: MathSkillTab.probability,
  ),
  _num(
    'E-DATA-07',
    7,
    OperationCategory.probability,
    '가능성을 분수로 나타내기',
    'Likelihood as a fraction',
    6.5,
    tab: MathSkillTab.probability,
  ),
  _num(
    'E-DATA-08',
    8,
    OperationCategory.statistics,
    '자료와 가능성 종합',
    'Data and likelihood review',
    7.5,
    tab: MathSkillTab.probability,
  ),
];

/// 스킬트리·allSkillLevels 등록용 통합
final elementaryCurriculumGapLevels = <SkillLevelDefinition>[
  ...elementaryRoundingRangeLevels,
  ...elementaryMixedOpsLevels,
  ...elementaryTimeLevels,
  ...elementaryUnitLevels,
  ...elementaryAngleLevels,
  ...elementaryDataLevels,
];

/// 도형 탭 측정 줄기(시간·단위) ID 목록
const elementaryTimeUnitLevelIds = <String>[
  'E-TIME-01',
  'E-TIME-02',
  'E-TIME-03',
  'E-TIME-04',
  'E-TIME-05',
  'E-UNIT-01',
  'E-UNIT-02',
  'E-UNIT-03',
  'E-UNIT-04',
  'E-UNIT-05',
  'E-UNIT-06',
];

/// 도형 탭 각도 줄기 ID
const elementaryAngleLevelIds = <String>[
  'E-ANG-01',
  'E-ANG-02',
  'E-ANG-03',
  'E-ANG-04',
  'E-ANG-05',
];
