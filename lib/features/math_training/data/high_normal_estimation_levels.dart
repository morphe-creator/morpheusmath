import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

SkillLevelDefinition _highNd(
  int n,
  String ko,
  String en,
  double sTime,
) {
  return SkillLevelDefinition(
    tab: MathSkillTab.probability,
    id: 'H-ND-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.statistics,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.high,
    sGradeSeconds: sTime,
    horizontalLayout: true,
  );
}

SkillLevelDefinition _highEst(
  int n,
  String ko,
  String en,
  double sTime,
) {
  return SkillLevelDefinition(
    tab: MathSkillTab.probability,
    id: 'H-EST-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.statistics,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.high,
    sGradeSeconds: sTime,
    horizontalLayout: true,
  );
}

/// 고등 확률과 통계: 정규분포 · 통계적 추정 (H-PD-08 이항 기댓·분산 다음)
final highNormalEstimationSkillLevels = [
  _highNd(1, 'Lv1. 연속확률변수·정규분포의 뜻', 'Lv1. Continuous r.v. and normal', 10.0),
  _highNd(2, 'Lv2. 표준정규분포', 'Lv2. Standard normal Z', 10.5),
  _highNd(3, 'Lv3. 정규확률 68-95-99.7', 'Lv3. 68-95-99.7 rule', 11.0),
  _highEst(1, 'Lv1. 모집단과 표본', 'Lv1. Population and sample', 10.5),
  _highEst(2, 'Lv2. 표본의 크기·표본평균', 'Lv2. Sample size and sample mean', 11.0),
  _highEst(3, 'Lv3. 모평균의 추정·신뢰구간', 'Lv3. Estimating the mean, CI', 11.5),
];
