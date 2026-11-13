import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

SkillLevelDefinition _middlePr(
  int n,
  String ko,
  String en,
  double sTime, {
  OperationCategory category = OperationCategory.countingPrinciple,
}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.probability,
    id: 'M-PR-${n.toString().padLeft(2, '0')}',
    category: category,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    gradeStepSeconds: 0.7,
    horizontalLayout: true,
    conceptRevised: true,
  );
}

/// 중등 경우의 수·확률: 중1~중2 단원 + 합·곱 혼합·복합 실험·종합 응용.
final middleProbabilitySkillLevels = [
  // ── 경우의 수 기초 ──────────────────────────────────────
  _middlePr(1, '표로 세는 경우의 수', 'Counting with tables', 5.0),
  _middlePr(2, '나무그림으로 세기', 'Tree diagrams', 5.5),
  _middlePr(3, '합의 법칙', 'Rule of sum', 5.5),
  _middlePr(4, '곱의 법칙', 'Rule of product', 6.0),
  _middlePr(5, '순서 있게 뽑기', 'Ordered selections', 6.5),
  _middlePr(6, '순서 없이 뽑기', 'Unordered selections', 7.0),
  // ── 확률 기초 ──────────────────────────────────────────
  _middlePr(
    7,
    '확률의 뜻',
    'Meaning of probability',
    5.5,
    category: OperationCategory.probability,
  ),
  _middlePr(
    8,
    '주사위·동전 확률',
    'Dice and coin probability',
    6.0,
    category: OperationCategory.probability,
  ),
  _middlePr(
    9,
    '카드·구슬 확률',
    'Cards and marbles probability',
    6.5,
    category: OperationCategory.probability,
  ),
  _middlePr(
    10,
    '여사건 확률',
    'Complement probability',
    7.0,
    category: OperationCategory.probability,
  ),
  _middlePr(
    11,
    '확률의 합',
    'Probability of union',
    7.5,
    category: OperationCategory.probability,
  ),
  _middlePr(
    12,
    '실생활 확률 판단',
    'Real-world probability reasoning',
    8.0,
    category: OperationCategory.probability,
  ),
  // ── 응용·종합 ──────────────────────────────────────────
  _middlePr(13, '합·곱 혼합 경우의 수', 'Mixed sum-product counting', 8.0),
  _middlePr(
    14,
    '복합 실험·두 주사위',
    'Compound experiments & two dice',
    8.5,
    category: OperationCategory.probability,
  ),
  _middlePr(
    15,
    '경우의 수와 확률 종합',
    'Counting & probability applications',
    9.0,
    category: OperationCategory.probability,
  ),
  // 연속 뽑기, 기댓값
  _middlePr(
    16,
    '복원·비복원 추출',
    'With/without replacement',
    8.5,
    category: OperationCategory.probability,
  ),
  _middlePr(
    17,
    '기댓값 기초',
    'Expected value basics',
    9.0,
    category: OperationCategory.probability,
  ),
];
