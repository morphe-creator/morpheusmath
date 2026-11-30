import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_axis.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_difficulty.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_models.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_exam_range_prerequisites.dart';

/// 진단에 넣을 수 있는 단원 후보.
class MathDiagnosticCandidate {
  const MathDiagnosticCandidate({
    required this.level,
    required this.tab,
    required this.laneTitle,
    required this.axis,
    required this.difficulty,
    required this.speedEligible,
  });

  final SkillLevelDefinition level;
  final CurriculumProgressTab tab;
  final String laneTitle;
  final MathDiagnosticAxis axis;
  final int difficulty;
  final bool speedEligible;

  String get levelId => level.id;
}

/// 응시 학년별 이전 교육과정 탭(D4).
List<CurriculumProgressTab> priorTabsFor(
  MathDiagnosticTarget target, {
  Set<CurriculumProgressTab>? high3Electives,
}) {
  const middle = <CurriculumProgressTab>[
    CurriculumProgressTab.middle1Term1,
    CurriculumProgressTab.middle1Term2,
    CurriculumProgressTab.middle2Term1,
    CurriculumProgressTab.middle2Term2,
    CurriculumProgressTab.middle3Term1,
    CurriculumProgressTab.middle3Term2,
  ];
  const commonHigh = <CurriculumProgressTab>[
    CurriculumProgressTab.commonMath1,
    CurriculumProgressTab.commonMath2,
  ];
  final electives = high3Electives ??
      <CurriculumProgressTab>{
        CurriculumProgressTab.algebra,
        CurriculumProgressTab.calculus,
        CurriculumProgressTab.probabilityStats,
      };
  return switch (target) {
    MathDiagnosticTarget.m1 => const [elementaryDiagnosticTab],
    MathDiagnosticTarget.m2 => const [
        elementaryDiagnosticTab,
        CurriculumProgressTab.middle1Term1,
        CurriculumProgressTab.middle1Term2,
      ],
    MathDiagnosticTarget.m3 => const [
        elementaryDiagnosticTab,
        CurriculumProgressTab.middle1Term1,
        CurriculumProgressTab.middle1Term2,
        CurriculumProgressTab.middle2Term1,
        CurriculumProgressTab.middle2Term2,
      ],
    MathDiagnosticTarget.h1 => [
        elementaryDiagnosticTab,
        ...middle,
      ],
    MathDiagnosticTarget.h2 => [
        ...middle,
        ...commonHigh,
      ],
    MathDiagnosticTarget.h3 => [
        CurriculumProgressTab.middle3Term1,
        CurriculumProgressTab.middle3Term2,
        ...commonHigh,
        ...electives,
      ],
  };
}

/// 직전 학년 탭. 블루프린트에서 이해 문항의 40%를 여기서 뽑는다.
List<CurriculumProgressTab> immediatePriorTabsFor(
  MathDiagnosticTarget target, {
  Set<CurriculumProgressTab>? high3Electives,
}) {
  final electives = high3Electives ??
      <CurriculumProgressTab>{
        CurriculumProgressTab.algebra,
        CurriculumProgressTab.calculus,
        CurriculumProgressTab.probabilityStats,
      };
  return switch (target) {
    MathDiagnosticTarget.m1 => const [elementaryDiagnosticTab],
    MathDiagnosticTarget.m2 => const [
        CurriculumProgressTab.middle1Term1,
        CurriculumProgressTab.middle1Term2,
      ],
    MathDiagnosticTarget.m3 => const [
        CurriculumProgressTab.middle2Term1,
        CurriculumProgressTab.middle2Term2,
      ],
    MathDiagnosticTarget.h1 => const [
        CurriculumProgressTab.middle3Term1,
        CurriculumProgressTab.middle3Term2,
      ],
    MathDiagnosticTarget.h2 => const [
        CurriculumProgressTab.commonMath1,
        CurriculumProgressTab.commonMath2,
      ],
    MathDiagnosticTarget.h3 => electives.toList(),
  };
}

int diagnosticQuestionCountFor(MathDiagnosticTarget target) {
  return switch (target) {
    MathDiagnosticTarget.m1 => 20,
    MathDiagnosticTarget.m2 || MathDiagnosticTarget.m3 => 30,
    MathDiagnosticTarget.h1 ||
    MathDiagnosticTarget.h2 ||
    MathDiagnosticTarget.h3 =>
      40,
  };
}

int speedBlockCountFor(int questionCount) {
  if (questionCount <= 20) return 5;
  if (questionCount <= 30) return 6;
  return 8;
}

bool isImplementedNormalUnit(SkillLevelDefinition level) {
  return level.implemented &&
      !level.isAdvanced &&
      level.kind == SkillLevelKind.normal;
}

/// 풀 구성. 전체 진단은 이전 교육과정, 시험 대비는 고른 단원의 이전 학년 하위개념만.
List<MathDiagnosticCandidate> collectDiagnosticCandidates({
  required List<SkillLevelDefinition> levels,
  required List<MathDiagnosticLane> lanes,
  CurriculumProgressTab? Function(String id)? placementTabFor,
  MathDiagnosticKind kind = MathDiagnosticKind.reviewAllPrior,
  MathDiagnosticTarget target = MathDiagnosticTarget.m2,
  Set<String> selectedUnitIds = const <String>{},
  Set<MathDiagnosticAxis> areaFilters = const <MathDiagnosticAxis>{},
  Set<CurriculumProgressTab>? high3Electives,
}) {
  if (kind == MathDiagnosticKind.examRange) {
    return resolveExamRangePrerequisites(
      levels: levels,
      lanes: lanes,
      target: target,
      selectedUnitIds: selectedUnitIds,
      areaFilters: areaFilters,
      high3Electives: high3Electives,
      placementTabFor: placementTabFor,
    ).candidates;
  }
  final byId = <String, SkillLevelDefinition>{
    for (final level in levels)
      if (isImplementedNormalUnit(level)) level.id: level,
  };
  final firstLaneOf = <String, MathDiagnosticLane>{};
  for (final lane in lanes) {
    for (final id in lane.levelIds) {
      firstLaneOf.putIfAbsent(id, () => lane);
    }
  }
  final allowedTabs =
      priorTabsFor(target, high3Electives: high3Electives).toSet();

  final out = <MathDiagnosticCandidate>[];
  final seen = <String>{};
  void addFrom({
    required SkillLevelDefinition level,
    required CurriculumProgressTab tab,
    required String laneTitle,
    required List<String> laneIds,
  }) {
    if (!seen.add(level.id)) return;
    if (kind == MathDiagnosticKind.reviewAllPrior &&
        !allowedTabs.contains(tab)) {
      return;
    }

    final axis = diagnosticAxisOf(level);
    if (areaFilters.isNotEmpty && !areaFilters.contains(axis)) {
      return;
    }
    out.add(
      MathDiagnosticCandidate(
        level: level,
        tab: tab,
        laneTitle: laneTitle,
        axis: axis,
        difficulty: diagnosticDifficultyOf(level: level, laneLevelIds: laneIds),
        speedEligible: isSpeedEligible(level),
      ),
    );
  }

  for (final lane in lanes) {
    for (final id in lane.levelIds) {
      final level = byId[id];
      if (level == null) continue;
      addFrom(
        level: level,
        tab: lane.tab,
        laneTitle: lane.title,
        laneIds: lane.levelIds,
      );
    }
  }
  for (final level in byId.values) {
    if (seen.contains(level.id)) continue;
    final placed = placementTabFor?.call(level.id);
    final fallbackLane = firstLaneOf[level.id];
    addFrom(
      level: level,
      tab: placed ?? fallbackLane?.tab ?? elementaryDiagnosticTab,
      laneTitle: fallbackLane?.title ?? level.titleKo,
      laneIds: fallbackLane?.levelIds ?? const <String>[],
    );
  }
  return out;
}
