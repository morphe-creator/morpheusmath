import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

SkillLevelDefinition _seq(
  int n,
  String id,
  String titleKo,
  String titleEn,
  double sTime,
) {
  return SkillLevelDefinition(
    tab: MathSkillTab.sequences,
    id: id,
    category: OperationCategory.arithmeticSequence,
    levelNumber: n,
    titleKo: titleKo,
    titleEn: titleEn,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
  );
}

/// 수열 탭: 등차수열 1~6
final arithmeticSequenceSkillLevels = [
  _seq(1, 'SEQ-01', '등차수열1', 'Arithmetic seq. · d', 5.0),
  _seq(2, 'SEQ-02', '등차수열2', 'Arithmetic seq. · nth', 5.0),
  _seq(3, 'SEQ-03', '등차수열3', 'Arithmetic seq. · int d', 6.0),
  _seq(4, 'SEQ-04', '등차수열4', 'Arithmetic seq. · rational d', 7.0),
  _seq(5, 'SEQ-05', '등차수열5', 'Arithmetic middle', 5.0),
  _seq(6, 'SEQ-06', '등차수열6', 'Arithmetic seq. · system', 11.0),
  _seq(7, 'SEQ-07', '등차수열의합1', 'Arithmetic sum · even n', 8.0),
];
