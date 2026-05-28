import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

SkillLevelDefinition _highPr(int n, String ko, String en, double sTime) {
  return SkillLevelDefinition(
    tab: MathSkillTab.probability,
    id: 'H-PR-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.countingPrinciple,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.high,
    sGradeSeconds: sTime,
    horizontalLayout: true,
  );
}

/// 고등 확률·경우의 수: 합과 곱의 법칙
final highProbabilitySkillLevels = [
  _highPr(1, '합·곱 법칙 1', 'Sum & product 1', 7.0),
  _highPr(2, '합·곱 법칙 2', 'Sum & product 2', 8.0),
  _highPr(3, '합·곱 법칙 3', 'Sum & product 3', 9.0),
  _highPr(4, '합·곱 법칙 4', 'Sum & product 4', 8.5),
  _highPr(5, '합·곱 법칙 5', 'Sum & product 5', 10.0),
];
