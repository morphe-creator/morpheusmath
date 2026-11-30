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

/// 중등 경우의 수·확률: 재구성 14단원 + 흡수 연습 레벨(ID 유지).
/// 목록 순서는 M-PR-01~19 번호순(진도 저장과 테스트 호환).
/// 트리 표시 순서는 curriculum_progress_tree 의 명시 목록을 따른다.
final middleProbabilitySkillLevels = [
  // ── 경우의 수 기초 ──────────────────────────────────────
  _middlePr(1, '사건과 경우의 수', 'Events and counting', 5.0),
  _middlePr(2, '연습 · 나무그림으로 세기', 'Practice: tree diagrams', 5.5),
  _middlePr(3, '합의 법칙', 'Rule of sum', 5.5),
  _middlePr(4, '곱의 법칙', 'Rule of product', 6.0),
  _middlePr(5, '한 줄로 세우기', 'Line arrangements', 6.5),
  _middlePr(6, '대표 뽑기', 'Choosing representatives', 7.0),
  // ── 확률 기초 ──────────────────────────────────────────
  _middlePr(
    7,
    '확률의 뜻과 성질',
    'Meaning and properties of probability',
    5.5,
    category: OperationCategory.probability,
  ),
  _middlePr(
    8,
    '연습 · 주사위·동전 확률',
    'Practice: dice and coin probability',
    6.0,
    category: OperationCategory.probability,
  ),
  _middlePr(
    9,
    '연습 · 카드·구슬 확률',
    'Practice: cards and marbles probability',
    6.5,
    category: OperationCategory.probability,
  ),
  _middlePr(
    10,
    '어떤 사건이 일어나지 않을 확률',
    'Probability that an event does not occur',
    7.0,
    category: OperationCategory.probability,
  ),
  _middlePr(
    11,
    '사건 A 또는 B가 일어날 확률',
    'Probability of A or B',
    7.5,
    category: OperationCategory.probability,
  ),
  _middlePr(
    12,
    '연습 · 실생활 확률 판단',
    'Practice: real-world probability reasoning',
    8.0,
    category: OperationCategory.probability,
  ),
  // ── 응용·종합 ──────────────────────────────────────────
  _middlePr(13, '연습 · 합·곱 혼합 경우의 수', 'Practice: mixed sum-product counting', 8.0),
  _middlePr(
    14,
    '두 사건이 동시에 일어날 확률',
    'Probability of two events at once',
    8.5,
    category: OperationCategory.probability,
  ),
  _middlePr(
    15,
    '경우의 수와 확률 종합 [기본 모의]',
    'Counting and probability mock exam',
    9.0,
    category: OperationCategory.probability,
  ),
  _middlePr(
    16,
    '연속하여 꺼내는 경우의 확률',
    'Probability of drawing in succession',
    8.5,
    category: OperationCategory.probability,
  ),
  _middlePr(
    17,
    '기댓값 — 실생활의 평균 [심화]',
    'Expected value in daily life',
    9.0,
    category: OperationCategory.probability,
  ),
  // ── 재구성에서 새로 둔 단원 ────────────────────────────────
  _middlePr(18, '숫자 카드로 수 만들기', 'Making numbers with cards', 6.5),
  _middlePr(19, '색칠하는 방법', 'Ways of coloring regions', 7.0),
];
