import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

SkillLevelDefinition _highCb(int n, String ko, String en, double sTime) {
  return SkillLevelDefinition(
    tab: MathSkillTab.probability,
    id: 'H-CB-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.combination,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.high,
    sGradeSeconds: sTime,
    horizontalLayout: true,
  );
}

/// 고등 확률·경우의 수: 조합 (고등학교 수준)
/// 목표: 조합 기본 → 중복조합 → 조건 조합 → 실생활 응용 + 이항정리·확률 연계
///
/// 【해설 보강 포인트 (미래 generator용)】
/// - Lv1: 순열 vs 조합 구분의 핵심 ("순서가 의미 있냐?" 질문으로 판단하는 법)
/// - Lv3~4 (조건 조합): "특정 사람을 먼저 포함시키고 나머지를 조합" 기법 강조
/// - Lv5 (중복조합): "중복조합 공식 = (n+r-1)Cr" 유도 과정 친절 설명
/// - Lv6 (같은 물건의 배열): 같은 것이 있는 순열 n!/(p!q!…) — 제목·이론(조합6)·생성기가 모두 '배열' 기준
/// - Lv7~10 (응용): "팀을 나눌 때 순서가 중요한가?" 판단 훈련, 실제 상황 표로 정리
/// - Lv11 (이항정리): (1+x)^n 전개와 조합의 관계를 시각적으로 연결
/// - Lv12~13 (확률): "조합으로 센 경우의 수 / 전체 경우의 수" + "중복 없는 선택" 강조
final highCombinationSkillLevels = [
  // === 기본 조합 ===
  _highCb(1, 'Lv1. 조합과 순열의 구분', 'Lv1. Distinguishing comb vs perm', 8.0),
  _highCb(2, 'Lv2. 조합의 기본 계산', 'Lv2. Basic nCr calculation', 8.5),

  // === 조건 있는 조합 ===
  _highCb(3, 'Lv3. 조건있는 조합 1 (특정 포함/제외)', 'Lv3. Conditional comb with inclusion/exclusion', 9.5),
  _highCb(4, 'Lv4. 조건있는 조합 2 (여러 조건)', 'Lv4. Conditional comb multiple conditions', 10.0),

  // === 특수 조합 ===
  _highCb(5, 'Lv5. 중복조합', 'Lv5. Combinations with repetition', 10.0),
  _highCb(6, 'Lv6. 같은 물건의 배열', 'Lv6. Arrangements with identical objects', 10.5),

  // === 실생활 응용 문제 (매우 중요) ===
  _highCb(7, 'Lv7. 팀 구성·위원회 선발', 'Lv7. Team and committee formation', 11.0),
  _highCb(8, 'Lv8. 로또·복권·당첨 확률 응용', 'Lv8. Lottery and winning probability apps', 11.5),
  _highCb(9, 'Lv9. 카드·물건 선택 응용', 'Lv9. Card and object selection applications', 11.0),
  _highCb(10, 'Lv10. 그룹 나누기·배분 응용', 'Lv10. Grouping and distribution applications', 12.0),

  // === 이항정리 및 확률 연계 ===
  _highCb(11, 'Lv11. 이항계수와 이항정리', 'Lv11. Binomial coefficients and theorem', 11.5),
  _highCb(12, 'Lv12. 조합을 이용한 확률 1', 'Lv12. Probability using combinations 1', 12.0),
  _highCb(13, 'Lv13. 조합을 이용한 확률 2 (복합)', 'Lv13. Probability using combinations 2', 12.5),
];
