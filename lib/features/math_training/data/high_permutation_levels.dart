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

/// 고등 확률·경우의 수: 순열
final highPermutationSkillLevels = [
  _highPe(1, '순열 계산 1', 'Permutation calc 1', 7.0),
  _highPe(2, '순열 계산 2', 'Permutation calc 2', 8.0),
  _highPe(3, '조건있는 순열 1', 'Conditional perm 1', 9.0),
  _highPe(4, '조건있는 순열 2', 'Conditional perm 2', 9.5),
  _highPe(5, '조건있는 순열 3', 'Conditional perm 3', 10.0),
  _highPe(6, '조건있는 순열 4', 'Conditional perm 4', 10.0),
  _highPe(7, '여러조건있는 순열 1', 'Multi-condition 1', 10.5),
  _highPe(8, '여러조건있는 순열 2', 'Multi-condition 2', 11.0),
];
