import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_completion_rate.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

void main() {
  SkillLevelDefinition level(
    String id, {
    bool advanced = false,
    String? parent,
    bool implemented = true,
  }) => SkillLevelDefinition(
    id: id,
    tab: MathSkillTab.functions,
    category: OperationCategory.functionGeneral,
    levelNumber: 1,
    titleKo: id,
    titleEn: id,
    gradeBand: GradeBand.high,
    sGradeSeconds: 10,
    isAdvanced: advanced,
    advancedOf: parent,
    implemented: implemented,
  );

  test('all rate includes advanced while basic rate excludes it', () {
    final levels = [
      level('basic-1'),
      level('advanced-1', advanced: true, parent: 'basic-1'),
      level('basic-2'),
      level('stub', implemented: false),
    ];
    final cleared = {'basic-1', 'advanced-1'};

    expect(completionAll(levels, cleared), closeTo(2 / 3, 0.000001));
    expect(completionBasic(levels, cleared), closeTo(1 / 2, 0.000001));
  });

  test('empty eligible set returns zero', () {
    final levels = [level('stub', implemented: false)];
    expect(completionAll(levels, const {}), 0);
    expect(completionBasic(levels, const {}), 0);
  });
}
