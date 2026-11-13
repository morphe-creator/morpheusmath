import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

SkillLevelDefinition _highPd(
  int n,
  String ko,
  String en,
  double sTime,
) {
  return SkillLevelDefinition(
    tab: MathSkillTab.probability,
    id: 'H-PD-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.statistics,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.high,
    sGradeSeconds: sTime,
    horizontalLayout: true,
  );
}

/// 고등 확률과 통계: 확률분포 · 이항분포 (H-PR-11 독립시행 다음)
final highDistributionSkillLevels = [
  _highPd(1, 'Lv1. 확률변수의 뜻', 'Lv1. Discrete random variable', 9.0),
  _highPd(2, 'Lv2. 확률분포표', 'Lv2. Probability distribution table', 9.5),
  _highPd(3, 'Lv3. 기댓값 E(X)', 'Lv3. Expected value E(X)', 10.0),
  _highPd(4, 'Lv4. 분산·표준편차', 'Lv4. Variance and standard deviation', 10.5),
  _highPd(5, 'Lv5. 일차변환', 'Lv5. Linear transform of X', 10.5),
  _highPd(6, 'Lv6. 이항분포의 뜻', 'Lv6. Meaning of binomial distribution', 10.5),
  _highPd(7, 'Lv7. 이항확률', 'Lv7. Binomial probability', 11.0),
  _highPd(8, 'Lv8. 이항 기댓·분산', 'Lv8. Binomial mean and variance', 11.0),
];
