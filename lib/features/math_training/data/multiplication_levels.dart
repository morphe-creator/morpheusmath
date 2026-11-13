import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';
import 'package:morpheusmath/features/math_training/domain/times_table_config.dart';

List<SkillLevelDefinition> get multiplicationSkillLevels => [
  for (var table = TimesTableConfig.minTable;
      table <= TimesTableConfig.maxTable;
      table++)
    SkillLevelDefinition(
      tab: MathSkillTab.numbersAndExpressions,
      id: 'mul_${table.toString().padLeft(2, '0')}',
      category: OperationCategory.multiplication,
      levelNumber: TimesTableConfig.levelNumberForTable(table),
      titleKo: TimesTableConfig.multiplicationTitleKo(table),
      titleEn: TimesTableConfig.multiplicationTitleEn(table),
      gradeBand: GradeBand.elementary,
      sGradeSeconds: TimesTableConfig.sGradeSecondsForTable(table),
    ),
];