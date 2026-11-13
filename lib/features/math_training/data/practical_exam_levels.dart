import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

/// 실전학습소 — 중1 1단원 (소인수분해).
///
/// 유형은 유형1~5다.
/// 소인수분해·최대공약수는 기본 유형 (1)(2)(3)을 쓴다.
/// 마지막은 1단원 종합이다.
SkillLevelDefinition _pe(
  String id,
  OperationCategory category,
  int n,
  String ko,
) {
  return SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: id,
    category: category,
    levelNumber: n,
    titleKo: ko,
    titleEn: ko,
    gradeBand: GradeBand.middle,
    sGradeSeconds: 22,
    gradeStepSeconds: 5,
    lockGradeStepSeconds: true,
    implemented: true,
  );
}

final practicalExamSkillLevels = <SkillLevelDefinition>[
  // ── 소인수분해 · 1-1-1 ──
  _pe('PE-PF-01', OperationCategory.divisorMultiple, 1, '유형1 · 소수와 합성수, 거듭제곱'),
  _pe('PE-PF-02', OperationCategory.divisorMultiple, 2, '유형2 · 소인수분해'),
  _pe('PE-PF-03', OperationCategory.divisorMultiple, 3, '유형3 · 소인수분해의 응용'),
  // ── 최대공약수 · 1-2-1 ──
  _pe(
    'PE-GCD-01',
    OperationCategory.greatestCommonDivisor,
    1,
    '유형1 · 공약수와 서로소',
  ),
  _pe(
    'PE-GCD-02',
    OperationCategory.greatestCommonDivisor,
    2,
    '유형2 · 최대공약수 구하기',
  ),
  _pe(
    'PE-GCD-03',
    OperationCategory.greatestCommonDivisor,
    3,
    '유형3 · 최대공약수의 활용',
  ),
  // ── 최소공배수 · 1-2-2 유형1~5 ──
  _pe(
    'PE-LCM-01',
    OperationCategory.leastCommonMultiple,
    1,
    '유형1 · 공배수와 최소공배수',
  ),
  _pe('PE-LCM-02', OperationCategory.leastCommonMultiple, 2, '유형2 · 최소공배수 구하기'),
  _pe(
    'PE-LCM-03',
    OperationCategory.leastCommonMultiple,
    3,
    '유형3 · 최소공배수로 미지수',
  ),
  _pe(
    'PE-LCM-04',
    OperationCategory.leastCommonMultiple,
    4,
    '유형4 · 최대공약수·최소공배수의 관계',
  ),
  _pe(
    'PE-LCM-05',
    OperationCategory.leastCommonMultiple,
    5,
    '유형5 · 만남·나머지·정사각형 활용',
  ),
  // ── 1.소인수분해 종합 ──
  _pe('PE-MIX-01', OperationCategory.polynomial, 1, '1단원 종합'),
];

const practicalExamCategoryOrder = <OperationCategory>[
  OperationCategory.divisorMultiple,
  OperationCategory.greatestCommonDivisor,
  OperationCategory.leastCommonMultiple,
  OperationCategory.polynomial,
];
