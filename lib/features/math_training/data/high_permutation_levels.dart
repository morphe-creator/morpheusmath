import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

SkillLevelDefinition _highPe(int n, String ko, String en, double sTime) {
  return SkillLevelDefinition(
    tab: MathSkillTab.probability,
    id: 'H-PE-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.permutation,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.high,
    sGradeSeconds: sTime,
    horizontalLayout: true,
  );
}

/// 고등 확률·경우의 수: 순열 (고등학교 수준)
/// 목표: 기본 계산 → 조건 순열 → 원순열/중복 → 실생활 응용 + 확률 연계
/// 각 레벨은 50~80+ 문제 목표로 parametric 생성 예정
///
/// 【해설 보강 포인트】
/// - Lv3: 특정 위치 고정 - "왜 먼저 고정하는지" 설명
/// - Lv4: 남녀 번갈아 - 경우 나누기 (남부터/여부터) + 곱셈 원리
/// - Lv5: 사이에 오는 조건 - A와 B를 먼저 배치해 슬롯 만들기 → C를 슬롯에 넣는 과정
/// - Lv6: 인접/비인접 - 덩어리 기법 + 보수(전체-인접)
/// - Lv7~8: 복합 조건 - "1.조건 분해 → 2.쉬운 조건 먼저(인접 덩어리) → 3.위반 사례 빼기(보수) → 4.결합" 단계별 유도 + 왜 이 순서인지 설명 강조
/// - Lv9 (원순열): (n-1)! 이유를 "회전 대칭"으로 직관적으로 설명
/// - Lv11 (일부 동일): "구분할 수 없는 물건을 나눠서 빼는 이유" 명확히
/// - Lv12~14 (응용): 실생활 상황을 그림이나 표로 시각화, "전체 경우의 수"와 "원하는 경우의 수"를 명확히 구분
/// - Lv15~16 (확률 연계): "순열로 센 경우의 수 / 전체 경우의 수 = 확률" 공식 강조 + 검토 방법
final highPermutationSkillLevels = [
  // === 기본 순열 ===
  _highPe(1, 'Lv1. 순열의 기본 계산', 'Lv1. Basic nPr calculation', 7.0),
  _highPe(2, 'Lv2. 순열 공식 응용', 'Lv2. nPr formula applications', 8.0),

  // === 조건이 있는 순열 (가장 중요한 유형) ===
  _highPe(3, 'Lv3. 특정 위치 고정 순열', 'Lv3. Fixed position permutations', 9.0),
  _highPe(4, 'Lv4. 남녀를 번갈아 세우는 순열', 'Lv4. Alternating men and women', 9.5),
  _highPe(5, 'Lv5. 특정 사람 사이에 특정 사람이 오는 순열', 'Lv5. Person between two others', 10.0),
  _highPe(6, 'Lv6. 특정 사람 인접/비인접', 'Lv6. Adjacent or non-adjacent conditions', 10.0),
  _highPe(7, 'Lv7. 복합 조건 순열 1 (인접+배제·비인접)', 'Lv7. Compound conditions 1 (adj + exclusion/non-adj)', 10.5),
  _highPe(8, 'Lv8. 복합 조건 순열 2 (인접+슬롯 배제 등)', 'Lv8. Compound conditions 2 (adj + slot exclusion)', 11.0),

  // === 특수 순열 ===
  _highPe(9, 'Lv9. 원순열 (원형 배치)', 'Lv9. Circular permutations', 10.5),
  _highPe(10, 'Lv10. 중복순열', 'Lv10. Permutations with repetition', 10.0),
  _highPe(11, 'Lv11. 일부 같은 물건의 순열', 'Lv11. Permutations of identical objects', 11.0),

  // === 실생활 응용 문제 ===
  _highPe(12, 'Lv12. 줄 세우기·자리 배치 응용', 'Lv12. Lining up and seating applications', 11.5),
  _highPe(13, 'Lv13. 비밀번호·번호판·단어 만들기', 'Lv13. Passwords, plates, word formation', 11.5),
  _highPe(14, 'Lv14. 팀·대표 선출 응용', 'Lv14. Team and representative selection', 12.0),

  // === 확률과 연계된 순열 ===
  _highPe(15, 'Lv15. 순열을 이용한 확률 1', 'Lv15. Probability using permutations 1', 12.5),
  _highPe(16, 'Lv16. 순열을 이용한 확률 2', 'Lv16. Probability using permutations 2', 13.0),
];
