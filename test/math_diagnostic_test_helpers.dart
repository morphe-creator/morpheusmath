import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

SkillLevelDefinition diagLevel({
  required String id,
  required OperationCategory category,
  MathSkillTab tab = MathSkillTab.numbersAndExpressions,
  GradeBand band = GradeBand.middle,
  bool implemented = true,
  bool isAdvanced = false,
  String? advancedOf,
  SkillLevelKind kind = SkillLevelKind.normal,
  bool usesQuadraticOrHigherEquation = false,
  String? titleKo,
  double sGradeSeconds = 8,
}) {
  return SkillLevelDefinition(
    id: id,
    tab: tab,
    category: category,
    levelNumber: 1,
    titleKo: titleKo ?? id,
    titleEn: id,
    gradeBand: band,
    sGradeSeconds: sGradeSeconds,
    implemented: implemented,
    isAdvanced: isAdvanced,
    advancedOf: advancedOf,
    kind: kind,
    usesQuadraticOrHigherEquation: usesQuadraticOrHigherEquation,
  );
}
