import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

List<SkillLevelDefinition> get multiplicationSkillLevels => [
  for (var table = 2; table <= 20; table++)
    SkillLevelDefinition(
      tab: MathSkillTab.numbersAndExpressions,
      id: 'mul_${table.toString().padLeft(2, '0')}',
      category: OperationCategory.multiplication,
      levelNumber: table - 1,
      titleKo: '$table단',
      titleEn: '×$table table',
      gradeBand: GradeBand.elementary,
      sGradeSeconds: switch (table) {
        <= 9 => 1.5,
        <= 15 => 2.5,
        _ => 3.0,
      },
    ),
];
