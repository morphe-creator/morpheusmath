import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';
import 'package:morpheusmath/features/math_training/domain/times_table_config.dart';

List<SkillLevelDefinition> get divisionSkillLevels => [
  for (var table = TimesTableConfig.minTable;
      table <= TimesTableConfig.maxTable;
      table++)
    SkillLevelDefinition(
      tab: MathSkillTab.numbersAndExpressions,
      id: 'div_${table.toString().padLeft(2, '0')}',
      category: OperationCategory.division,
      levelNumber: TimesTableConfig.levelNumberForTable(table),
      titleKo: TimesTableConfig.divisionTitleKo(table),
      titleEn: TimesTableConfig.divisionTitleEn(table),
      gradeBand: GradeBand.elementary,
      sGradeSeconds: TimesTableConfig.sGradeSecondsForTable(table),
    ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'div_adv_01',
    category: OperationCategory.division,
    levelNumber: 20,
    titleKo: 'Lv 나눗셈\n두자리÷한자리',
    titleEn: '2-digit ÷ 1-digit',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 3.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'div_adv_02',
    category: OperationCategory.division,
    levelNumber: 21,
    titleKo: 'Lv 나눗셈\n두자리÷한자리 (나머지)',
    titleEn: '2-digit ÷ 1-digit (remainder)',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 3.0,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'div_adv_03',
    category: OperationCategory.division,
    levelNumber: 22,
    titleKo: 'Lv 나눗셈\n세자리÷한자리',
    titleEn: '3-digit ÷ 1-digit',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 3.5,
  ),
  const SkillLevelDefinition(
    tab: MathSkillTab.numbersAndExpressions,
    id: 'div_adv_04',
    category: OperationCategory.division,
    levelNumber: 23,
    titleKo: 'Lv 나눗셈\n세자리÷한자리 (나머지)',
    titleEn: '3-digit ÷ 1-digit (remainder)',
    gradeBand: GradeBand.elementary,
    sGradeSeconds: 3.5,
  ),
];