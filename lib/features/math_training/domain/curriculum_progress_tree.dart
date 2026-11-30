import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/data/middle_statistics_levels.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/equation_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/function_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

/// 연산학습소 진도별 보기 — 2022 개정 교과 순서.
enum CurriculumProgressTab {
  elementary1,
  elementary2,
  elementary3,
  elementary4,
  elementary5,
  elementary6,
  middle1Term1,
  middle1Term2,
  middle2Term1,
  middle2Term2,
  middle3Term1,
  middle3Term2,
  commonMath1,
  commonMath2,
  algebra,
  calculus,
  probabilityStats,
  geometrySelect,
}

extension CurriculumProgressTabX on CurriculumProgressTab {
  String get labelKo => switch (this) {
    CurriculumProgressTab.elementary1 => '초1',
    CurriculumProgressTab.elementary2 => '초2',
    CurriculumProgressTab.elementary3 => '초3',
    CurriculumProgressTab.elementary4 => '초4',
    CurriculumProgressTab.elementary5 => '초5',
    CurriculumProgressTab.elementary6 => '초6',
    CurriculumProgressTab.middle1Term1 => '중1 1학기',
    CurriculumProgressTab.middle1Term2 => '중1 2학기',
    CurriculumProgressTab.middle2Term1 => '중2 1학기',
    CurriculumProgressTab.middle2Term2 => '중2 2학기',
    CurriculumProgressTab.middle3Term1 => '중3 1학기',
    CurriculumProgressTab.middle3Term2 => '중3 2학기',
    CurriculumProgressTab.commonMath1 => '공통수학1',
    CurriculumProgressTab.commonMath2 => '공통수학2',
    CurriculumProgressTab.algebra => '대수',
    CurriculumProgressTab.calculus => '미적분Ⅰ',
    CurriculumProgressTab.probabilityStats => '확률과 통계',
    CurriculumProgressTab.geometrySelect => '기하',
  };

  GradeBand get gradeBand => switch (this) {
    CurriculumProgressTab.elementary1 ||
    CurriculumProgressTab.elementary2 ||
    CurriculumProgressTab.elementary3 ||
    CurriculumProgressTab.elementary4 ||
    CurriculumProgressTab.elementary5 ||
    CurriculumProgressTab.elementary6 => GradeBand.elementary,
    CurriculumProgressTab.middle1Term1 ||
    CurriculumProgressTab.middle1Term2 ||
    CurriculumProgressTab.middle2Term1 ||
    CurriculumProgressTab.middle2Term2 ||
    CurriculumProgressTab.middle3Term1 ||
    CurriculumProgressTab.middle3Term2 => GradeBand.middle,
    _ => GradeBand.high,
  };

  /// 초등 학년 탭이면 1~6, 아니면 null.
  int? get elementaryGrade => switch (this) {
    CurriculumProgressTab.elementary1 => 1,
    CurriculumProgressTab.elementary2 => 2,
    CurriculumProgressTab.elementary3 => 3,
    CurriculumProgressTab.elementary4 => 4,
    CurriculumProgressTab.elementary5 => 5,
    CurriculumProgressTab.elementary6 => 6,
    _ => null,
  };

  bool get isElementary => elementaryGrade != null;
}

/// 초등 학년 탭(초1~초6). 2026-11-17 「초등」 탭 하나를 학년별로 나눴다.
const elementaryProgressTabs = <CurriculumProgressTab>[
  CurriculumProgressTab.elementary1,
  CurriculumProgressTab.elementary2,
  CurriculumProgressTab.elementary3,
  CurriculumProgressTab.elementary4,
  CurriculumProgressTab.elementary5,
  CurriculumProgressTab.elementary6,
];

/// 초등 [grade](1~6)의 진도 탭. 범위 밖이면 null.
CurriculumProgressTab? elementaryProgressTabForGrade(int grade) =>
    grade >= 1 && grade <= 6 ? elementaryProgressTabs[grade - 1] : null;

/// 수학 진단평가는 초등 6개 학년 탭을 예전 「초등」 탭 하나처럼 묶어 다룬다
/// (학년 묶음별 문항 배분·선수 단원 연결을 그대로 유지). 진단에서 초등 레벨의
/// 탭은 이 값 하나로 기록하고, 화면에는 「초등」으로 보인다.
const elementaryDiagnosticTab = CurriculumProgressTab.elementary1;

/// 진도별 한 줄(교과서 중단원). 기존 레벨 ID만 모아 다시 배치한다.
class SkillTreeLane {
  const SkillTreeLane({
    required this.title,
    required this.levelIds,
    required this.color,
    this.legacyLevelIdSegments = const [],
  });

  final String title;
  final List<String> levelIds;
  final Color color;

  /// 줄을 합치거나 순서를 바꾸기 전의 순서. 예전 순서로 이미 열려 있던 칸은
  /// 계속 열어 둔다(진도·별 기록은 레벨 ID 그대로).
  final List<List<String>> legacyLevelIdSegments;

  List<SkillLevelDefinition> get levels => [
    for (final id in levelIds)
      if (findSkillLevel(id) != null) findSkillLevel(id)!,
  ];

  List<List<SkillLevelDefinition>> get legacySegments => [
    for (final segment in legacyLevelIdSegments)
      [
        for (final id in segment)
          if (findSkillLevel(id) != null) findSkillLevel(id)!,
      ],
  ];
}

/// 진도별 보기 칸 번호. 단원 안 순서대로 Lv1~N을 매기고,
/// 심화 칸은 이어지는 기본 칸 번호에 「심화」를 붙인다.
/// 단원 안에 기본 칸이 없으면 바로 앞 기본 칸 번호(없으면 1)를 쓴다.
Map<String, String> progressLaneLevelLabels(List<SkillLevelDefinition> levels) {
  final numbers = <String, int>{};
  var n = 0;
  for (final level in levels) {
    if (level.isAdvanced) continue;
    n++;
    numbers[level.id] = n;
  }
  final labels = <String, String>{};
  var previousBasic = 0;
  for (final level in levels) {
    if (!level.isAdvanced) {
      previousBasic = numbers[level.id]!;
      labels[level.id] = 'Lv$previousBasic';
      continue;
    }
    final base =
        numbers[level.advancedOf] ?? (previousBasic == 0 ? 1 : previousBasic);
    labels[level.id] = 'Lv$base 심화';
  }
  return labels;
}

class CurriculumProgressTree {
  CurriculumProgressTree._();

  static List<SkillTreeLane> lanesFor(CurriculumProgressTab tab) {
    final raw = switch (tab) {
      CurriculumProgressTab.elementary1 => _e1,
      CurriculumProgressTab.elementary2 => _e2,
      CurriculumProgressTab.elementary3 => _e3,
      CurriculumProgressTab.elementary4 => _e4,
      CurriculumProgressTab.elementary5 => _e5,
      CurriculumProgressTab.elementary6 => _e6,
      CurriculumProgressTab.middle1Term1 => _m1t1,
      CurriculumProgressTab.middle1Term2 => _m1t2,
      CurriculumProgressTab.middle2Term1 => _m2t1,
      CurriculumProgressTab.middle2Term2 => _m2t2,
      CurriculumProgressTab.middle3Term1 => _m3t1,
      CurriculumProgressTab.middle3Term2 => _m3t2,
      CurriculumProgressTab.commonMath1 => _common1,
      CurriculumProgressTab.commonMath2 => _common2,
      CurriculumProgressTab.algebra => _algebra,
      CurriculumProgressTab.calculus => _calculus,
      CurriculumProgressTab.probabilityStats => _stats,
      CurriculumProgressTab.geometrySelect => _geometrySelect,
    };
    return [
      for (final lane in raw)
        if (lane.levels.isNotEmpty) lane,
    ];
  }

  static List<SkillLevelDefinition> levelsFor(CurriculumProgressTab tab) => [
    for (final lane in lanesFor(tab)) ...lane.levels,
  ];

  static Map<String, CurriculumProgressTab>? _tabByLevel;

  /// 레벨이 들어 있는 진도 탭(처음 나오는 탭). 어느 탭에도 없으면 null.
  static CurriculumProgressTab? tabOf(String levelId) {
    final map = _tabByLevel ??= {
      for (final tab in CurriculumProgressTab.values.reversed)
        for (final lane in lanesFor(tab))
          for (final id in lane.levelIds) id: tab,
    };
    return map[levelId];
  }
}

/// 중3 제곱근과 실수 학습 순서. 개념별 「무리수」 줄과 같다.
/// 연산·응용(M-IRR-01~07, 12~14) 다음에 대소 비교(08~11).
const middleIrrationalLevelIds = <String>[
  'M-IRR-01',
  'M-IRR-02',
  'M-IRR-03',
  'M-IRR-04',
  'M-IRR-05',
  'M-IRR-06',
  'M-IRR-07',
  'M-IRR-12',
  'M-IRR-13',
  'M-IRR-14',
  'M-IRR-08',
  'M-IRR-09',
  'M-IRR-10',
  'M-IRR-11',
];

/// 무리수 줄 안 표시 레벨 (1부터). 없으면 null.
int? middleIrrationalDisplayLevel(String levelId) {
  final index = middleIrrationalLevelIds.indexOf(levelId);
  return index < 0 ? null : index + 1;
}

/// 중3 곱셈공식과 인수분해 학습 순서. 개념별 약수·배수 줄 뒤 순서
/// (levelNumber 순)와 같다.
const middleFormulaFactorLevelIds = <String>[
  'M-POLY-12',
  'M-POLY-18',
  'M-POLY-13',
  'M-POLY-19',
  'M-POLY-23',
  'M-POLY-20',
  'M-POLY-14',
  'M-POLY-16',
  'M-POLY-15',
  'M-POLY-17',
  'M-POLY-21',
  'M-POLY-22',
];

List<String> _r(String prefix, int from, int to) => [
  for (var i = from; i <= to; i++) '$prefix-${i.toString().padLeft(2, '0')}',
];

List<String> _byCategory(
  OperationCategory category, {
  required GradeBand band,
  MathSkillTab? tab,
}) => [
  for (final level in allSkillLevels)
    if (level.category == category &&
        level.gradeBand == band &&
        (tab == null || level.tab == tab))
      level.id,
];

List<String> _byHighCourse(HighCourseScope scope) => [
  for (final level in allSkillLevels)
    if (level.tab == MathSkillTab.calculus &&
        level.category == OperationCategory.derivative &&
        (level.highCourseScope == scope ||
            (scope == HighCourseScope.high2 && level.highCourseScope == null)))
      level.id,
];

const _c0 = Color(0xFF81C784);
const _c1 = Color(0xFF64B5F6);
const _c2 = Color(0xFFFFB74D);
const _c3 = Color(0xFFBA68C8);
const _c4 = Color(0xFF4DB6AC);
const _c5 = Color(0xFF90CAF9);
const _c7 = Color(0xFFCE93D8);

/// 2026-11-17 이전 「초등」 탭의 다섯 줄(영역별). 진도·별 기록은 레벨 ID 그대로이며,
/// 학년 탭으로 나눈 뒤에도 예전 순서로 이미 열려 있던 칸을 다시 잠그지 않도록
/// [SkillTreeLane.legacyLevelIdSegments]로 쓴다. 수학 진단평가의 초등 선수 단원
/// 연결(영역 제목 기준)도 이 줄을 쓴다.
final elementaryAreaLanes = [
  SkillTreeLane(
    title: '수와 연산',
    color: _c0,
    levelIds:
        _byCategory(OperationCategory.addition, band: GradeBand.elementary) +
        _byCategory(OperationCategory.subtraction, band: GradeBand.elementary) +
        _byCategory(
          OperationCategory.multiplication,
          band: GradeBand.elementary,
        ) +
        _byCategory(OperationCategory.division, band: GradeBand.elementary) +
        ['E-MUL-11', 'E-MUL-12'] +
        _byCategory(OperationCategory.placeValue, band: GradeBand.elementary) +
        _byCategory(
          OperationCategory.fractionConcept,
          band: GradeBand.elementary,
        ) +
        _byCategory(OperationCategory.percent, band: GradeBand.elementary) +
        _byCategory(
          OperationCategory.negativeNumber,
          band: GradeBand.elementary,
        ),
  ),
  SkillTreeLane(
    title: '규칙성',
    color: _c1,
    levelIds:
        _byCategory(OperationCategory.pattern, band: GradeBand.elementary) +
        _byCategory(OperationCategory.ratio, band: GradeBand.elementary),
  ),
  SkillTreeLane(
    title: '도형',
    color: _c2,
    levelIds: [
      for (final level in allSkillLevels)
        if (level.gradeBand == GradeBand.elementary &&
            level.tab == MathSkillTab.geometry)
          level.id,
    ],
  ),
  SkillTreeLane(
    title: '식과 방정식 입문',
    color: _c3,
    levelIds: [
      for (final level in allSkillLevels)
        if (level.gradeBand == GradeBand.elementary &&
            level.tab == MathSkillTab.equations)
          level.id,
    ],
  ),
  SkillTreeLane(
    title: '자료와 가능성',
    color: _c4,
    levelIds: const [
      'E-DATA-01',
      'E-DATA-02',
      'E-DATA-03',
      'E-DATA-04',
      'E-DATA-05',
      'E-DATA-06',
      'E-DATA-07',
      'E-DATA-08',
    ],
  ),
];

/// 예전 「초등」 다섯 줄의 레벨 순서.
final List<List<String>> elementaryLegacyLaneLevelIds = [
  for (final lane in elementaryAreaLanes) lane.levelIds,
];

SkillTreeLane _elementaryLane({
  required String title,
  required Color color,
  required List<String> levelIds,
}) => SkillTreeLane(
  title: title,
  color: color,
  levelIds: levelIds,
  legacyLevelIdSegments: elementaryLegacyLaneLevelIds,
);

// ── 초1~초6 (2022 개정 교과서 단원 순서, 학기별 한 줄) ─────────────────────
// 줄: 1학기 · 2학기 · (심화: 교육과정 밖 연산 확장) · (초6 중학 맛보기: 중1 선행).
// 레벨 ID는 그대로(진도·별 유지). 배치 근거: 2022 개정 교과서 단원 목차.
// 생성기 범위를 확인해 고친 칸: E-MUL-10(두 자리×한 자리) 3-1, E-NUM-06(1~99 비교) 1-2,
// E-INEQ-06(구구단 곱 비교) 2-2, E-INEQ-07(구구단 몫 비교) 3-1, E-EX-16(거꾸로 계산) 5-1,
// E-EX-10·11·15·18·19(2x+5처럼 곱셈 기호를 생략한 문자식) 중학 맛보기.

final _e1 = [
  _elementaryLane(
    title: '1학기',
    color: _c0,
    levelIds: const [
      // 9까지의 수
      'E-INEQ-01',
      // 여러 가지 모양
      'E-SHP-01',
      // 덧셈과 뺄셈
      'add_01',
      'sub_01',
      // 비교하기
      'E-CMP-01',
    ],
  ),
  _elementaryLane(
    title: '2학기',
    color: _c1,
    levelIds: const [
      // 100까지의 수
      'E-INEQ-02',
      'E-NUM-06',
      // 덧셈과 뺄셈(1) 세 수의 계산
      'add_04',
      'sub_03',
      'sub_04',
      // 덧셈과 뺄셈(2) 받아올림·받아내림 없는 계산
      'add_05',
      'add_09',
      'E-ADD-28',
      'sub_05',
      'sub_09',
      // 덧셈과 뺄셈(3) 받아올림·받아내림 기초
      'E-ADD-25',
      'add_02',
      'sub_02',
    ],
  ),
];

final _e2 = [
  _elementaryLane(
    title: '1학기',
    color: _c0,
    levelIds: const [
      // 세 자리 수
      'E-INEQ-03',
      // 여러 가지 도형
      'E-GEO-01',
      // 덧셈과 뺄셈
      'E-ADD-26',
      'E-ADD-27',
      'add_06',
      'add_08',
      'add_10',
      'E-SUB-21',
      'E-SUB-22',
      'E-SUB-23',
      'sub_06',
      'sub_07',
      'sub_08',
      'sub_10',
      'E-ADD-22',
      'E-ADD-24',
      'E-INEQ-04',
      'E-INEQ-05',
      'E-EQ-01',
      'E-EQ-02',
      'E-EQ-10',
      'E-EQ-11',
      'E-EQ-13',
      'E-EQ-14',
      // 분류하기
      'E-DATA-01',
    ],
  ),
  _elementaryLane(
    title: '2학기',
    color: _c1,
    levelIds: const [
      // 곱셈구구
      'mul_02',
      'mul_03',
      'mul_04',
      'mul_05',
      'mul_06',
      'mul_07',
      'mul_08',
      'mul_09',
      'E-INEQ-06',
      // 길이 재기
      'E-UNIT-04',
      // 시각과 시간
      'E-TIME-01',
      'E-TIME-03',
      // 표와 그래프
      'E-DATA-02',
      // 규칙 찾기
      'E-PAT-01',
    ],
  ),
  _elementaryLane(
    title: '심화',
    color: _c2,
    levelIds: const [
      // 곱셈구구 확장 (10~20단)
      'mul_10',
      'mul_11',
      'mul_12',
      'mul_13',
      'mul_14',
      'mul_15',
      'mul_16',
      'mul_17',
      'mul_18',
      'mul_19',
      'mul_20',
    ],
  ),
];

final _e3 = [
  _elementaryLane(
    title: '1학기',
    color: _c0,
    levelIds: const [
      // 덧셈과 뺄셈
      'add_11',
      'add_12',
      'sub_11',
      'sub_12',
      'E-ADD-20',
      'E-SUB-20',
      // 평면도형
      'E-GEO-11',
      'E-GEO-02',
      // 나눗셈
      'div_02',
      'div_03',
      'div_04',
      'div_05',
      'div_06',
      'div_07',
      'div_08',
      'div_09',
      'E-INEQ-07',
      'E-EQ-03',
      'E-EQ-04',
      'E-EQ-12',
      'E-EQ-15',
      'E-EQ-16',
      // 곱셈
      'E-MUL-10',
      // 길이와 시간
      'E-UNIT-01',
      'E-TIME-02',
      'E-TIME-04',
      'E-TIME-05',
    ],
  ),
  _elementaryLane(
    title: '2학기',
    color: _c1,
    levelIds: const [
      // 나눗셈
      'div_adv_01',
      'div_adv_02',
      'div_adv_03',
      'div_adv_04',
      'E-DIV-10',
      // 원
      'E-GEO-12',
      // 들이와 무게
      'E-UNIT-02',
      'E-UNIT-03',
      'E-UNIT-05',
      'E-UNIT-06',
    ],
  ),
  _elementaryLane(
    title: '심화',
    color: _c2,
    levelIds: const [
      // 나눗셈 확장 (10~20단)
      'div_10',
      'div_11',
      'div_12',
      'div_13',
      'div_14',
      'div_15',
      'div_16',
      'div_17',
      'div_18',
      'div_19',
      'div_20',
    ],
  ),
];

final _e4 = [
  _elementaryLane(
    title: '1학기',
    color: _c0,
    levelIds: const [
      // 큰 수
      'E-NUM-01',
      // 각도
      'E-ANG-01',
      'E-ANG-02',
      'E-ANG-03',
      'E-ANG-04',
      'E-GEO-03',
      // 삼각형
      'E-GEO-13',
      // 막대그래프
      'E-DATA-03',
      // 관계와 규칙
      'E-PAT-02',
      'E-EX-01',
    ],
  ),
  _elementaryLane(
    title: '2학기',
    color: _c1,
    levelIds: const [
      // 분수의 덧셈과 뺄셈
      'add_16',
      'add_17',
      'sub_16',
      'sub_17',
      'add_20',
      'sub_20',
      // 사각형
      'E-ANG-05',
      'E-GEO-14',
      // 소수의 덧셈과 뺄셈
      'E-NUM-02',
      'add_13',
      'add_14',
      'add_15',
      'sub_13',
      'sub_14',
      'sub_15',
      // 다각형
      'E-GEO-15',
      // 꺾은선그래프
      'E-DATA-04',
      // 평면도형의 이동
      'E-GEO-16',
    ],
  ),
];

final _e5 = [
  _elementaryLane(
    title: '1학기',
    color: _c0,
    levelIds: const [
      // 자연수의 혼합 계산
      'E-ADD-23',
      'E-ADD-21',
      'E-MIX-01',
      'E-MIX-02',
      'E-MIX-03',
      'E-EX-07',
      'E-EQ-05',
      'E-EQ-17',
      'E-EX-16',
      // 약수와 배수
      'E-MUL-11',
      'E-MUL-12',
      // 대응 관계
      'E-EQ-06',
      'E-EX-02',
      'E-EX-03',
      'E-EX-04',
      'E-EX-05',
      'E-EX-06',
      'E-EX-09',
      'E-EX-12',
      'E-EX-14',
      'E-EX-17',
      'E-EX-20',
      // 약분과 통분
      'E-NUM-03',
      'E-NUM-07',
      'E-NUM-08',
      // 분수의 덧셈과 뺄셈
      'add_18',
      'add_19',
      'sub_18',
      'sub_19',
      // 다각형의 둘레와 넓이
      'E-QUAD-01',
      'E-QUAD-02',
      'E-QUAD-03',
      'E-QUAD-04',
      'E-QUAD-05',
      'E-QUAD-06',
      'E-QUAD-07',
      'E-QUAD-08',
      'E-QUAD-09',
      'E-QUAD-10',
      'E-QUAD-11',
      'E-QUAD-12',
      'E-QUAD-13',
      'E-QUAD-14',
      'E-TRM-01',
      'E-TRM-02',
      'E-TRM-03',
      'E-TRM-04',
      'E-TRM-05',
      'E-TRM-06',
      'E-TRM-07',
      'E-TRM-08',
      'E-TRM-09',
      'E-TRM-10',
      'E-QUAD-15',
    ],
  ),
  _elementaryLane(
    title: '2학기',
    color: _c1,
    levelIds: const [
      // 수의 범위와 어림하기
      'E-RND-01',
      'E-RND-02',
      'E-RND-03',
      'E-RND-04',
      'E-RND-05',
      // 분수의 곱셈
      'E-FM-01',
      'E-FM-07',
      'E-FM-02',
      'E-FM-03',
      'E-FM-04',
      'E-FM-05',
      'E-FM-06',
      // 합동과 대칭
      'E-SYM-01',
      'E-SYM-02',
      'E-SYM-03',
      // 소수의 곱셈
      'E-DM-01',
      'E-DM-02',
      'E-DM-03',
      // 직육면체
      'E-SOL-13',
      'E-SOL-14',
      // 평균과 가능성
      'E-DATA-05',
      'E-DATA-06',
      'E-DATA-07',
      'E-DATA-08',
    ],
  ),
];

final _e6 = [
  _elementaryLane(
    title: '1학기',
    color: _c0,
    levelIds: const [
      // 분수의 나눗셈
      'E-FD-02',
      'E-FD-03',
      // 각기둥과 각뿔
      'E-SOL-15',
      // 소수의 나눗셈
      'E-DD-01',
      // 비와 비율
      'E-RT-01',
      'E-RT-02',
      'E-RT-05',
      'E-RT-07',
      'E-RT-08',
      'E-RT-11',
      'E-PCT-01',
      'E-PCT-06',
      'E-PCT-02',
      'E-PCT-03',
      'E-PCT-05',
      'E-PCT-11',
      'E-PCT-13',
      'E-PCT-14',
      // 직육면체의 겉넓이와 부피
      'E-SOL-03',
      'E-SOL-01',
      'E-SOL-02',
      'E-SOL-05',
      'E-SOL-18',
      'E-SOL-06',
      'E-SOL-07',
      'E-SOL-09',
      'E-SOL-10',
      'E-SOL-11',
      'E-SOL-12',
    ],
  ),
  _elementaryLane(
    title: '2학기',
    color: _c1,
    levelIds: const [
      // 분수의 나눗셈
      'E-FD-01',
      'E-FD-04',
      'E-FD-05',
      'E-FD-06',
      // 공간과 입체
      'E-SOL-17',
      // 소수의 나눗셈
      'E-DD-02',
      'E-DD-03',
      // 비례식과 비례배분
      'E-RT-03',
      'E-RT-04',
      'E-RT-06',
      'E-RT-09',
      'E-RT-10',
      'E-RT-12',
      // 원의 넓이
      'E-CIR-01',
      'E-CIR-02',
      'E-CIR-03',
      'E-CIR-04',
      'E-CIR-05',
      'E-CIR-06',
      'E-CIR-07',
      'E-CIR-08',
      'E-CIR-09',
      'E-CIR-10',
      'E-CIR-11',
      // 원기둥, 원뿔, 구
      'E-SOL-16',
    ],
  ),
  _elementaryLane(
    title: '심화',
    color: _c2,
    levelIds: const [
      // 백분율 심화 (역산·연속 변화)
      'E-PCT-09',
      'E-PCT-10',
    ],
  ),
  _elementaryLane(
    title: '중학 맛보기',
    color: _c3,
    levelIds: const [
      // 정수와 유리수
      'E-NUM-04',
      'E-NUM-05',
      // 문자와 식
      'E-EQ-07',
      'E-EQ-08',
      'E-EQ-09',
      'E-EX-11',
      'E-EX-08',
      'E-EX-13',
      'E-EX-10',
      'E-EX-15',
      'E-EX-18',
      'E-EX-19',
      // 비율 활용 (농도·오차·연속 변화)
      'E-PCT-04',
      'E-PCT-07',
      'E-PCT-08',
      'E-PCT-12',
      // 평면도형의 성질
      'E-GEO-04',
      'E-GEO-05',
      'E-GEO-06',
      'E-GEO-07',
      'E-GEO-08',
      'E-GEO-09',
      'E-GEO-10',
      // 입체도형
      'E-SOL-04',
      'E-SOL-08',
    ],
  ),
];

final _m1t1 = [
  SkillTreeLane(
    title: '소인수분해',
    color: _c0,
    levelIds: [..._r('M-DIVM', 1, 9), ..._r('M-DIVM', 11, 29)],
  ),
  SkillTreeLane(
    title: '정수와 유리수',
    color: _c1,
    levelIds: [
      'M-INT-01',
      'M-ABS-01',
      ..._r('M-ADD', 1, 6),
      ..._r('M-SUB', 1, 6),
      ..._r('M-MUL', 1, 6),
      ..._r('M-DIV', 1, 6),
    ],
  ),
  SkillTreeLane(
    title: '문자와 식',
    color: _c2,
    levelIds: ['M-MONO-01', 'M-MONO-07', ..._r('M-POLY', 1, 6)],
  ),
  SkillTreeLane(
    title: '일차방정식',
    color: _c3,
    levelIds: const [
      'M-EQ-01',
      'M-EQ-02',
      'M-EQ-04',
      'M-EQ-11',
      'M-EQ-03',
      'M-EQ-05',
      'M-EQ-06',
      'M-EQ-12',
      'M-EQ-14',
      'M-EQ-07',
      'M-EQ-18',
      // 일차방정식의 활용: 문장제·비례식. ID는 그대로.
      'M-EQ-13',
      'M-EQ-15',
    ],
    legacyLevelIdSegments: const [
      ['M-EQ-13', 'M-EQ-15'],
    ],
  ),
  SkillTreeLane(
    title: '좌표평면과 그래프',
    color: _c4,
    // 2022: 정비례·반비례는 중1 「좌표평면과 그래프」 단원. 한 줄로 이어 둔다.
    // M-FN-47(정비례·반비례 그래프 비교)도 이 줄에 둔다. ID는 그대로.
    levelIds: [
      ...middleCoordinatePlaneLevelIds,
      'M-FN-03',
      'M-FN-47',
      'M-FN-31',
      'M-FN-32',
    ],
    legacyLevelIdSegments: const [
      ['M-FN-03', 'M-FN-47', 'M-FN-31', 'M-FN-32'],
    ],
  ),
];

final _m1t2 = [
  SkillTreeLane(title: '기본 도형', color: _c0, levelIds: _r('M-GEO', 1, 11)),
  SkillTreeLane(
    title: '작도와 합동',
    color: _c1,
    levelIds: const [
      'M-GEO-12',
      'M-GEO-13',
      'M-GEO-14',
      'M-GEO-58',
      'M-GEO-59',
      'M-GEO-60',
      'M-GEO-61',
    ],
  ),
  SkillTreeLane(
    title: '평면도형의 성질',
    color: _c2,
    // 다각형 → 원과 부채꼴. 2022 중1 「평면도형의 성질」 한 단원이라 한 줄로 둔다.
    levelIds: const [
      'M-GEO-32',
      'M-GEO-41',
      'M-GEO-65',
      'M-GEO-73',
      'M-GEO-64',
      'M-GEO-66',
      'M-GEO-69',
      'M-GEO-70',
    ],
    legacyLevelIdSegments: const [
      ['M-GEO-64', 'M-GEO-66', 'M-GEO-69', 'M-GEO-70'],
    ],
  ),
  SkillTreeLane(
    title: '입체도형',
    color: _c4,
    levelIds: const [
      'M-GEO-52',
      'M-GEO-53',
      'M-GEO-54',
      'M-GEO-55',
      'M-GEO-56',
      'M-GEO-57',
      'M-GEO-62',
      'M-GEO-63',
      'M-GEO-68',
      'M-GEO-71',
      'M-GEO-72',
    ],
  ),
  SkillTreeLane(
    title: '자료의 정리와 해석',
    color: _c5,
    // 2022: 대푯값(평균·중앙값·최빈값)은 중3 통계. ID는 그대로.
    levelIds: middle1StatisticsLevelIds,
    legacyLevelIdSegments: const [
      [
        'M-ST-01',
        'M-ST-05',
        'M-ST-06',
        'M-ST-11',
        'M-ST-02',
        'M-ST-03',
        'M-ST-12',
        'M-ST-04',
      ],
    ],
  ),
];

final _m2t1 = [
  SkillTreeLane(title: '유리수와 순환소수', color: _c0, levelIds: const ['M-ADD-12']),
  SkillTreeLane(
    title: '식의 계산',
    color: _c1,
    levelIds: [
      ..._r('M-EXP', 1, 12),
      ..._r('M-MONO', 2, 6),
      'M-MONO-08',
      ..._r('M-POLY', 7, 11),
    ],
  ),
  SkillTreeLane(
    title: '일차부등식',
    color: _c2,
    levelIds: middleLinearInequalityLevelIds,
    legacyLevelIdSegments: [_r('M-INEQ', 1, 19)],
  ),
  SkillTreeLane(
    title: '연립일차방정식',
    color: _c3,
    levelIds: const [
      'M-EQ-08',
      'M-EQ-16',
      'M-EQ-17',
      'M-EQ-09',
      'M-EQ-10',
    ],
  ),
  SkillTreeLane(
    title: '일차함수',
    color: _c4,
    levelIds: [
      for (final id in middleLinearFunctionLevelIds)
        if (id != 'M-FN-03' &&
            id != 'M-FN-47' &&
            id != 'M-FN-31' &&
            id != 'M-FN-32')
          id,
    ],
  ),
];

final _m2t2 = [
  SkillTreeLane(
    title: '삼각형의 성질',
    color: _c0,
    levelIds: const [
      'M-GEO-15',
      'M-GEO-18',
      'M-GEO-19',
      'M-GEO-20',
      'M-GEO-21',
      'M-GEO-22',
      'M-GEO-23',
      'M-GEO-24',
      'M-GEO-25',
      'M-GEO-27',
      'M-GEO-28',
      'M-GEO-29',
      'M-GEO-81',
      'M-GEO-30',
      'M-GEO-31',
      'M-GEO-76',
      'M-GEO-83', // 무게중심 심화 (앱 이식 전 잠금)
    ],
  ),
  SkillTreeLane(
    title: '사각형의 성질',
    color: _c1,
    // M-GEO-41(다각형의 내각과 외각)은 중1 「평면도형의 성질」에만 둔다.
    levelIds: [..._r('M-GEO', 42, 46), 'M-GEO-80'],
  ),
  SkillTreeLane(
    title: '도형의 닮음',
    color: _c2,
    levelIds: const ['M-GEO-39', 'M-GEO-40', 'M-GEO-74', 'M-GEO-75'],
  ),
  SkillTreeLane(
    title: '피타고라스1',
    color: _c3,
    levelIds: const ['M-GEO-34', 'M-GEO-35'],
  ),
  SkillTreeLane(
      title: '경우의 수와 확률',
      color: _c4,
      levelIds: const [
        'M-PR-01',
        'M-PR-02',
        'M-PR-03',
        'M-PR-04',
        'M-PR-13',
        'M-PR-05',
        'M-PR-18',
        'M-PR-06',
        'M-PR-19',
        'M-PR-07',
        'M-PR-08',
        'M-PR-09',
        'M-PR-10',
        'M-PR-11',
        'M-PR-14',
        'M-PR-16',
        'M-PR-15',
        'M-PR-12',
        'M-PR-17',
      ],
    ),
];

final _m3t1 = [
  SkillTreeLane(
    title: '제곱근과 실수',
    color: _c0,
    levelIds: middleIrrationalLevelIds,
    legacyLevelIdSegments: [_r('M-IRR', 1, 14)],
  ),
  SkillTreeLane(
    title: '곱셈공식과 인수분해',
    color: _c1,
    levelIds: middleFormulaFactorLevelIds,
    legacyLevelIdSegments: [_r('M-POLY', 12, 23)],
  ),
  SkillTreeLane(
    title: '이차방정식',
    color: _c2,
    levelIds: middleQuadraticEquationLevelIds,
    legacyLevelIdSegments: [_r('M-QUAD', 1, 28)],
  ),
  SkillTreeLane(
    title: '이차함수',
    color: _c3,
    levelIds: middleQuadraticFunctionLevelIds,
  ),
];

final _m3t2 = [
  SkillTreeLane(
    title: '피타고라스2',
    color: _c3,
    levelIds: const ['M-GEO-67', 'M-GEO-36', 'M-GEO-82'],
  ),
  SkillTreeLane(
    title: '삼각비',
    color: _c0,
    levelIds: const ['M-GEO-37', 'M-GEO-38', 'M-GEO-77', 'M-GEO-78'],
  ),
  SkillTreeLane(
    title: '원의 성질',
    color: _c1,
    levelIds: const [
      'M-GEO-26',
      'M-GEO-47',
      'M-GEO-48',
      'M-GEO-49',
      'M-GEO-50',
      'M-GEO-51',
      'M-GEO-79',
    ],
  ),
  SkillTreeLane(
    title: '통계',
    color: _c2,
    // 2022: 대푯값(M-ST-05/06)을 중3 통계 앞에 둔다. ID는 그대로.
    levelIds: middle3StatisticsLevelIds,
    legacyLevelIdSegments: const [
      ['M-ST-07', 'M-ST-08', 'M-ST-09', 'M-ST-10'],
    ],
  ),
];

final _common1 = [
  SkillTreeLane(
    title: '다항식',
    color: _c0,
    levelIds: _byCategory(OperationCategory.polynomial, band: GradeBand.high),
  ),
  SkillTreeLane(
    title: '방정식과 부등식',
    color: _c1,
    levelIds:
        _byCategory(OperationCategory.complexNumber, band: GradeBand.high) +
        _byCategory(OperationCategory.quadraticEquation, band: GradeBand.high) +
        _r('H-EQ', 1, 23),
  ),
  SkillTreeLane(
    title: '경우의 수',
    color: _c2,
    levelIds:
        _byCategory(OperationCategory.countingPrinciple, band: GradeBand.high) +
        _byCategory(OperationCategory.permutation, band: GradeBand.high) +
        _byCategory(OperationCategory.combination, band: GradeBand.high),
  ),
  SkillTreeLane(
    title: '행렬',
    color: _c3,
    levelIds: _byCategory(OperationCategory.matrices, band: GradeBand.high),
  ),
];

final _common2 = [
  SkillTreeLane(
    title: '도형의 방정식',
    color: _c0,
    // v5 학생이해본: 거리 → 중점·내분 → 직선 기본형 → 원(접선 뒤 두 원) → 이동
    levelIds: const [
      'H-GEO-22',
      'H-GEO-23',
      'H-GEO-24',
      'H-GEO-25',
      'H-GEO-26',
      'H-GEO-27',
      'H-GEO-32',
      'H-GEO-33',
      'H-GEO-66',
      'H-GEO-28',
      'H-GEO-29',
      'H-GEO-30',
      'H-GEO-31',
      'H-GEO-34',
      'H-GEO-35',
      'H-GEO-38',
      'H-GEO-71',
      'H-GEO-55',
      'H-GEO-56',
      'H-GEO-57',
      'H-GEO-36',
      'H-GEO-37',
      'H-GEO-58',
      'H-GEO-59',
      'H-GEO-39',
      'H-GEO-40',
      'H-GEO-41',
      'H-GEO-42',
      'H-GEO-43',
      'H-GEO-44',
      'H-GEO-45',
      'H-GEO-49',
      'H-GEO-72',
      'H-GEO-46',
      'H-GEO-47',
      'H-GEO-48',
      'H-GEO-73',
      'H-GEO-74',
      'H-GEO-50',
      'H-GEO-51',
      'H-GEO-60',
    ],
  ),
  SkillTreeLane(
    title: '집합과 명제',
    color: _c1,
    levelIds:
        _byCategory(OperationCategory.sets, band: GradeBand.high) +
        _byCategory(OperationCategory.proposition, band: GradeBand.high),
  ),
  SkillTreeLane(
    title: '함수와 그래프',
    color: _c2,
    levelIds:
        _byCategory(OperationCategory.functionGeneral, band: GradeBand.high) +
        _byCategory(OperationCategory.rationalFunction, band: GradeBand.high) +
        _byCategory(
          OperationCategory.rationalExpression,
          band: GradeBand.high,
        ) +
        _byCategory(OperationCategory.radicalFunction, band: GradeBand.high) +
        _byCategory(OperationCategory.radicalExpression, band: GradeBand.high),
  ),
];

final _algebra = [
  SkillTreeLane(
    title: '지수함수와 로그함수',
    color: _c0,
    levelIds: _byCategory(
      OperationCategory.exponentialLog,
      band: GradeBand.high,
    ),
  ),
  SkillTreeLane(
    title: '삼각함수',
    color: _c1,
    levelIds: const [
      'H-GEO-01',
      'H-GEO-61',
      'H-GEO-62',
      'H-GEO-63',
      'H-GEO-64',
      'H-GEO-65',
      'H-GEO-02',
      'H-GEO-03',
      'H-GEO-04',
      'H-GEO-05',
      'H-GEO-53',
      'H-GEO-06',
      'H-GEO-07',
      'H-GEO-08',
      'H-GEO-09',
      'H-GEO-10',
      'H-GEO-11',
      'H-GEO-12',
      'H-GEO-13',
      'H-GEO-14',
      'H-GEO-15',
      'H-GEO-16',
      'H-GEO-17',
      'H-GEO-18',
      'H-GEO-19',
      'H-GEO-20',
      'H-GEO-21',
      'H-GEO-54',
      'H-GEO-70',
      'H-GEO-52',
    ],
  ),
  SkillTreeLane(
    title: '수열',
    color: _c2,
    levelIds: [
      for (final level in allSkillLevels)
        if (level.tab == MathSkillTab.sequences) level.id,
    ],
  ),
];

final _calculus = [
  SkillTreeLane(
    title: '함수의 극한과 연속',
    color: _c0,
    levelIds:
        _byCategory(OperationCategory.limit, band: GradeBand.high) +
        _byCategory(OperationCategory.continuity, band: GradeBand.high),
  ),
  SkillTreeLane(
    title: '미분 · 고2 기본',
    color: _c1,
    levelIds: _byHighCourse(HighCourseScope.high2),
  ),
  // 2022 개정 미적분Ⅱ 「삼각함수의 덧셈정리」. 레벨 ID는 H-GEO 그대로(진도·별 유지).
  SkillTreeLane(
    title: '삼각함수의 덧셈정리',
    color: _c2,
    levelIds: const [
      'H-GEO-67', // 덧셈정리
      'H-GEO-68', // 배각·반각
      'H-GEO-69', // 합성
    ],
  ),
  SkillTreeLane(
    title: '미분 · 고3 확장',
    color: _c3,
    levelIds: _byHighCourse(HighCourseScope.high3),
  ),
  SkillTreeLane(
    title: '적분',
    color: _c2,
    levelIds: _byCategory(OperationCategory.integral, band: GradeBand.high),
  ),
];

final _stats = [
  SkillTreeLane(
    title: '확률',
    color: _c0,
    levelIds: _byCategory(OperationCategory.probability, band: GradeBand.high),
  ),
  SkillTreeLane(
    title: '통계',
    color: _c1,
    levelIds: _byCategory(OperationCategory.statistics, band: GradeBand.high),
  ),
];

final _geometrySelect = [
  SkillTreeLane(
    title: '기하 선택',
    color: _c7,
    levelIds: [
      for (final level in allSkillLevels)
        if (level.gradeBand == GradeBand.high &&
            level.tab == MathSkillTab.geometry &&
            level.category == OperationCategory.solidGeometry)
          level.id,
    ],
  ),
];
