import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/function_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

/// 연산학습소 진도별 보기 — 2022 개정 교과 순서.
enum CurriculumProgressTab {
  elementary,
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
    CurriculumProgressTab.elementary => '초등',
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
    CurriculumProgressTab.elementary => GradeBand.elementary,
    CurriculumProgressTab.middle1Term1 ||
    CurriculumProgressTab.middle1Term2 ||
    CurriculumProgressTab.middle2Term1 ||
    CurriculumProgressTab.middle2Term2 ||
    CurriculumProgressTab.middle3Term1 ||
    CurriculumProgressTab.middle3Term2 => GradeBand.middle,
    _ => GradeBand.high,
  };
}

/// 진도별 한 줄(교과서 중단원). 기존 레벨 ID만 모아 다시 배치한다.
class SkillTreeLane {
  const SkillTreeLane({
    required this.title,
    required this.levelIds,
    required this.color,
  });

  final String title;
  final List<String> levelIds;
  final Color color;

  List<SkillLevelDefinition> get levels => [
    for (final id in levelIds)
      if (findSkillLevel(id) != null) findSkillLevel(id)!,
  ];
}

class CurriculumProgressTree {
  CurriculumProgressTree._();

  static List<SkillTreeLane> lanesFor(CurriculumProgressTab tab) {
    final raw = switch (tab) {
      CurriculumProgressTab.elementary => _elementary,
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
}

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

final _elementary = [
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
    ],
  ),
  SkillTreeLane(
    title: '일차방정식의 활용',
    color: _c7,
    // 문장제·비례식은 중1 일차방정식 활용 단원. ID는 그대로.
    levelIds: const ['M-EQ-13', 'M-EQ-15'],
  ),
  SkillTreeLane(
    title: '좌표평면과 그래프',
    color: _c4,
    levelIds: middleCoordinatePlaneLevelIds,
  ),
  SkillTreeLane(
    title: '정비례와 반비례',
    color: _c5,
    // 2022: 중2 일차함수에서 중1 좌표평면 단원으로 내려옴.
    // M-FN-47(정비례·반비례 그래프 비교)도 중1 정비례 줄기에 둔다. ID는 그대로.
    levelIds: const ['M-FN-03', 'M-FN-47', 'M-FN-31', 'M-FN-32'],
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
    title: '평면도형',
    color: _c2,
    levelIds: const ['M-GEO-32', 'M-GEO-41', 'M-GEO-65', 'M-GEO-73'],
  ),
  SkillTreeLane(
    title: '원과 부채꼴',
    color: _c3,
    levelIds: const ['M-GEO-64', 'M-GEO-66', 'M-GEO-69', 'M-GEO-70'],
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
    levelIds: const [
      'M-ST-01',
      'M-ST-05',
      'M-ST-06',
      'M-ST-11',
      'M-ST-02',
      'M-ST-03',
      'M-ST-12',
      'M-ST-04',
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
  SkillTreeLane(title: '일차부등식', color: _c2, levelIds: _r('M-INEQ', 1, 19)),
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
    levelIds: [..._r('M-GEO', 41, 46), 'M-GEO-80'],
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
  SkillTreeLane(title: '경우의 수와 확률', color: _c4, levelIds: _r('M-PR', 1, 17)),
];

final _m3t1 = [
  SkillTreeLane(
    title: '제곱근과 실수',
    color: _c0,
    levelIds: [..._r('M-IRR', 1, 14)],
  ),
  SkillTreeLane(
    title: '곱셈공식과 인수분해',
    color: _c1,
    levelIds: _r('M-POLY', 12, 23),
  ),
  SkillTreeLane(title: '이차방정식', color: _c2, levelIds: _r('M-QUAD', 1, 28)),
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
    levelIds: const ['M-ST-07', 'M-ST-08', 'M-ST-09', 'M-ST-10'],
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
