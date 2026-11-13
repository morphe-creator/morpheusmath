import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

SkillLevelDefinition _highPr(
  int n,
  String ko,
  String en,
  double sTime, {
  OperationCategory category = OperationCategory.countingPrinciple,
}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.probability,
    id: 'H-PR-${n.toString().padLeft(2, '0')}',
    category: category,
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
  _highPr(1, 'Lv1. 합·곱 법칙 1', 'Lv1. Sum & product 1', 7.0),
  _highPr(2, 'Lv2. 합·곱 법칙 2', 'Lv2. Sum & product 2', 8.0),
  _highPr(3, 'Lv3. 합·곱 법칙 3 (약수의 개수)', 'Lv3. Divisor count via product rule', 9.0),
  _highPr(4, 'Lv4. 합·곱 법칙 4 (전개·동류항)', 'Lv4. Expand & like terms', 8.5),
  _highPr(5, 'Lv5. 합·곱 법칙 5', 'Lv5. Sum & product 5', 10.0),
  _highPr(6, 'Lv6. 확률의 뜻', 'Lv6. Meaning of probability', 8.0, category: OperationCategory.probability),
  _highPr(7, 'Lv7. 여사건', 'Lv7. Complement events', 8.5, category: OperationCategory.probability),
  _highPr(8, 'Lv8. 합사건', 'Lv8. Union of events', 9.0, category: OperationCategory.probability),
  _highPr(9, 'Lv9. 조건부확률', 'Lv9. Conditional probability', 10.0, category: OperationCategory.probability),
  _highPr(10, 'Lv10. 독립과 종속', 'Lv10. Independent & dependent', 10.0, category: OperationCategory.probability),
  _highPr(11, 'Lv11. 독립시행', 'Lv11. Independent trials', 10.5, category: OperationCategory.probability),
];
