import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';

/// 진도별 트리와 같은 학년·단원·칸 번호로 개념 페이지 제목을 만든다.
/// 예: M-ST-05 → 「중3 통계 Lv1 — 평균」
String? theoryTitleFromProgressLane(String levelId, {String? topic}) {
  for (final tab in CurriculumProgressTab.values) {
    for (final lane in CurriculumProgressTree.lanesFor(tab)) {
      if (!lane.levelIds.contains(levelId)) continue;
      final labels = progressLaneLevelLabels(lane.levels);
      final lv = labels[levelId];
      if (lv == null) continue;
      final name = topic ?? findSkillLevel(levelId)?.titleKo;
      if (name == null || name.isEmpty) continue;
      return '${progressTabGradeLabel(tab)} ${lane.title} $lv — $name';
    }
  }
  return null;
}

/// 진도별 탭의 짧은 학년·과목 이름. 「중1 2학기」가 아니라 「중1」처럼 쓴다.
String progressTabGradeLabel(CurriculumProgressTab tab) => switch (tab) {
      CurriculumProgressTab.elementary1 ||
      CurriculumProgressTab.elementary2 ||
      CurriculumProgressTab.elementary3 ||
      CurriculumProgressTab.elementary4 ||
      CurriculumProgressTab.elementary5 ||
      CurriculumProgressTab.elementary6 =>
        tab.labelKo,
      CurriculumProgressTab.middle1Term1 ||
      CurriculumProgressTab.middle1Term2 =>
        '중1',
      CurriculumProgressTab.middle2Term1 ||
      CurriculumProgressTab.middle2Term2 =>
        '중2',
      CurriculumProgressTab.middle3Term1 ||
      CurriculumProgressTab.middle3Term2 =>
        '중3',
      CurriculumProgressTab.commonMath1 => '공통수학1',
      CurriculumProgressTab.commonMath2 => '공통수학2',
      CurriculumProgressTab.algebra => '대수',
      CurriculumProgressTab.calculus => '미적분Ⅰ',
      CurriculumProgressTab.probabilityStats => '확률과 통계',
      CurriculumProgressTab.geometrySelect => '기하',
    };
