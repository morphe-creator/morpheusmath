import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_level_progression.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_subject.dart';

class MathStudyPlanAdapter implements StudyPlanSubjectAdapter {
  const MathStudyPlanAdapter();

  static const subject = 'math';

  @override
  String get subjectId => subject;

  @override
  String get titleKo => '수학';

  @override
  List<StudyPlanCatalogUnit> catalog({
    required GradeBand gradeBand,
    required Set<String> clearedUnitIds,
    bool unlockAll = false,
  }) {
    final result = <StudyPlanCatalogUnit>[];
    for (final tab in MathSkillTab.values) {
      final levels = levelsForTabAndBand(tab, gradeBand);
      for (var i = 0; i < levels.length; i++) {
        final level = levels[i];
        final unlocked = level.implemented &&
            isMathLevelUnlocked(
              levels: levels,
              index: i,
              unlockAll: unlockAll,
              isCleared: clearedUnitIds.contains,
            );
        result.add(
          StudyPlanCatalogUnit(
            subjectId: subject,
            unitId: level.id,
            title: level.titleKo,
            groupId: '${tab.name}|${level.category.name}',
            groupTitle: '${mathSkillTabLabelKo(tab)} · ${categoryLabelKo(level.category)}',
            implemented: level.implemented,
            unlocked: unlocked,
            cleared: clearedUnitIds.contains(level.id),
            isAdvanced: level.isAdvanced,
            bestGrade: null,
          ),
        );
      }
    }
    return result;
  }
}

String mathSkillTabLabelKo(MathSkillTab tab) => switch (tab) {
  MathSkillTab.numbersAndExpressions => '수와 식',
  MathSkillTab.equations => '방정식',
  MathSkillTab.functions => '함수',
  MathSkillTab.probability => '확률과 통계',
  MathSkillTab.geometry => '도형',
  MathSkillTab.sequences => '수열',
  MathSkillTab.matrices => '행렬',
  MathSkillTab.sets => '집합',
  MathSkillTab.calculus => '미적분',
};