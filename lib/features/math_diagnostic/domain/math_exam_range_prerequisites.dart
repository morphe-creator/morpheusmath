import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_axis.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_difficulty.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_scope.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_placement.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';

/// 시험범위 진단에서 선수 단원을 어떻게 골랐는지.
enum MathExamRangeFallback {
  /// 고른 단원마다 연결된 이전 학년 하위개념.
  linkedPrerequisites,

  /// 연결된 하위개념이 없어, 시험범위 안 가장 앞 단원으로 대신 확인.
  rangeLowestUnits,
}

/// 시험범위 한 단원과, 그 단원에 연결된 이전 학년 하위개념.
class MathExamRangeUnitLink {
  const MathExamRangeUnitLink({
    required this.selectedUnitId,
    required this.selectedLaneTitle,
    required this.prerequisiteIds,
  });

  final String selectedUnitId;
  final String selectedLaneTitle;
  final List<String> prerequisiteIds;
}

/// 시험 대비 진단의 출제 범위(이전 학년 하위개념 연쇄).
class MathExamRangePrerequisiteScope {
  const MathExamRangePrerequisiteScope({
    required this.candidates,
    required this.links,
    required this.fallback,
    required this.unmappedLaneTitles,
  });

  final List<MathDiagnosticCandidate> candidates;
  final List<MathExamRangeUnitLink> links;
  final MathExamRangeFallback fallback;
  final Set<String> unmappedLaneTitles;

  List<String> get gradeChainLabels {
    final labels = <String>[];
    for (final candidate in candidates) {
      final label = diagnosticGradeGroupLabel(candidate.tab);
      if (!labels.contains(label)) labels.add(label);
    }
    return labels;
  }
}

/// 구 교육과정(구버전) · 2022 교육과정 밖 심화 단원은 시험 대비 진단에 넣지 않는다.
bool isLegacyCurriculumUnit(String levelId) {
  final placement = curriculumPlacementFor(levelId);
  if (placement == null) return false;
  return placement.course.contains('구 교육과정') || placement.course.contains('교육과정 밖');
}

/// 대상 학년의 정규교과과정 탭. 시험범위는 여기서만 고른다.
List<CurriculumProgressTab> currentTabsFor(
  MathDiagnosticTarget target, {
  Set<CurriculumProgressTab>? high3Electives,
}) {
  final electives = high3Electives ??
      <CurriculumProgressTab>{
        CurriculumProgressTab.algebra,
        CurriculumProgressTab.calculus,
        CurriculumProgressTab.probabilityStats,
        CurriculumProgressTab.geometrySelect,
      };
  return switch (target) {
    MathDiagnosticTarget.m1 => const [
        CurriculumProgressTab.middle1Term1,
        CurriculumProgressTab.middle1Term2,
      ],
    MathDiagnosticTarget.m2 => const [
        CurriculumProgressTab.middle2Term1,
        CurriculumProgressTab.middle2Term2,
      ],
    MathDiagnosticTarget.m3 => const [
        CurriculumProgressTab.middle3Term1,
        CurriculumProgressTab.middle3Term2,
      ],
    MathDiagnosticTarget.h1 => const [
        CurriculumProgressTab.commonMath1,
        CurriculumProgressTab.commonMath2,
      ],
    MathDiagnosticTarget.h2 || MathDiagnosticTarget.h3 => electives.toList(),
  };
}

/// 결과 화면 등에서 학기를 학년으로 묶어 보여 준다.
String diagnosticGradeGroupLabel(CurriculumProgressTab tab) {
  return switch (tab) {
    CurriculumProgressTab.elementary1 ||
    CurriculumProgressTab.elementary2 ||
    CurriculumProgressTab.elementary3 ||
    CurriculumProgressTab.elementary4 ||
    CurriculumProgressTab.elementary5 ||
    CurriculumProgressTab.elementary6 =>
      '초등',
    CurriculumProgressTab.middle1Term1 ||
    CurriculumProgressTab.middle1Term2 =>
      '중1',
    CurriculumProgressTab.middle2Term1 ||
    CurriculumProgressTab.middle2Term2 =>
      '중2',
    CurriculumProgressTab.middle3Term1 ||
    CurriculumProgressTab.middle3Term2 =>
      '중3',
    CurriculumProgressTab.commonMath1 ||
    CurriculumProgressTab.commonMath2 =>
      '공통수학',
    CurriculumProgressTab.algebra => '대수',
    CurriculumProgressTab.calculus => '미적분Ⅰ',
    CurriculumProgressTab.probabilityStats => '확률과 통계',
    CurriculumProgressTab.geometrySelect => '기하',
  };
}

int diagnosticGradeGroupOrder(CurriculumProgressTab tab) {
  return switch (tab) {
    CurriculumProgressTab.elementary1 ||
    CurriculumProgressTab.elementary2 ||
    CurriculumProgressTab.elementary3 ||
    CurriculumProgressTab.elementary4 ||
    CurriculumProgressTab.elementary5 ||
    CurriculumProgressTab.elementary6 =>
      0,
    CurriculumProgressTab.middle1Term1 ||
    CurriculumProgressTab.middle1Term2 =>
      1,
    CurriculumProgressTab.middle2Term1 ||
    CurriculumProgressTab.middle2Term2 =>
      2,
    CurriculumProgressTab.middle3Term1 ||
    CurriculumProgressTab.middle3Term2 =>
      3,
    CurriculumProgressTab.commonMath1 ||
    CurriculumProgressTab.commonMath2 =>
      4,
    CurriculumProgressTab.algebra => 5,
    CurriculumProgressTab.calculus => 6,
    CurriculumProgressTab.probabilityStats => 7,
    CurriculumProgressTab.geometrySelect => 8,
  };
}

/// 정규교과과정 중단원(레인 제목)마다, 바로 아래 학년의 직접 선수 단원.
/// 같은 제목의 이전 학년 레인은 여기에 적지 않아도 자동으로 이어진다.
const Map<String, List<String>> kExamRangeDirectPrecursorTitles = {
  '소인수분해': ['수와 연산'],
  '정수와 유리수': ['수와 연산'],
  '문자와 식': ['식과 방정식 입문'],
  '일차방정식': ['식과 방정식 입문'],
  '좌표평면과 그래프': ['규칙성'],
  '기본 도형': ['도형'],
  '작도와 합동': ['기본 도형', '도형'],
  '평면도형의 성질': ['기본 도형', '도형'],
  '입체도형': ['도형'],
  '자료의 정리와 해석': ['자료와 가능성'],
  '유리수와 순환소수': ['정수와 유리수', '수와 연산'],
  '식의 계산': ['문자와 식', '식과 방정식 입문'],
  '일차부등식': ['일차방정식', '식과 방정식 입문'],
  '연립일차방정식': ['일차방정식', '식과 방정식 입문'],
  '일차함수': ['좌표평면과 그래프', '규칙성'],
  '삼각형의 성질': ['작도와 합동', '기본 도형', '도형'],
  '사각형의 성질': ['평면도형의 성질', '기본 도형', '도형'],
  '도형의 닮음': ['삼각형의 성질', '작도와 합동', '기본 도형'],
  '피타고라스1': ['삼각형의 성질', '기본 도형', '도형'],
  '경우의 수와 확률': ['자료와 가능성'],
  '제곱근과 실수': ['유리수와 순환소수', '정수와 유리수', '수와 연산'],
  '곱셈공식과 인수분해': ['식의 계산', '문자와 식'],
  '이차방정식': ['연립일차방정식', '일차방정식'],
  '이차함수': ['일차함수', '좌표평면과 그래프'],
  '피타고라스2': ['피타고라스1', '삼각형의 성질'],
  '삼각비': ['피타고라스1', '도형의 닮음', '삼각형의 성질'],
  '원의 성질': ['평면도형의 성질', '기본 도형'],
  '통계': ['자료의 정리와 해석', '자료와 가능성'],
  '다항식': ['곱셈공식과 인수분해', '식의 계산', '문자와 식'],
  '방정식과 부등식': ['이차방정식', '일차부등식', '연립일차방정식', '일차방정식'],
  '경우의 수': ['경우의 수와 확률', '자료와 가능성'],
  '도형의 방정식': ['좌표평면과 그래프', '원의 성질', '일차함수'],
  '함수와 그래프': ['이차함수', '일차함수', '좌표평면과 그래프'],
  '지수함수와 로그함수': ['함수와 그래프', '이차함수', '일차함수'],
  '삼각함수': ['삼각비', '피타고라스2', '피타고라스1'],
  '수열': ['함수와 그래프', '일차함수'],
  '함수의 극한과 연속': ['함수와 그래프', '이차함수', '일차함수'],
  '미분 · 고2 기본': ['함수의 극한과 연속', '함수와 그래프', '이차함수'],
  '삼각함수의 덧셈정리': ['삼각함수', '삼각비'],
  '미분 · 고3 확장': ['미분 · 고2 기본', '함수의 극한과 연속', '함수와 그래프'],
  '적분': ['미분 · 고2 기본', '함수의 극한과 연속', '함수와 그래프'],
  '확률': ['경우의 수', '경우의 수와 확률'],
  '기하 선택': ['도형의 방정식', '삼각비', '원의 성질'],
};

/// 고른 시험범위 단원에서, 단원마다 연결된 이전 학년 하위개념만 모아
/// 낮은 학년부터 높은 학년 순으로 돌려 준다. 같은 영역 전체를 넓게 뽑지 않는다.
MathExamRangePrerequisiteScope resolveExamRangePrerequisites({
  required List<SkillLevelDefinition> levels,
  required List<MathDiagnosticLane> lanes,
  required MathDiagnosticTarget target,
  Set<String> selectedUnitIds = const <String>{},
  Set<MathDiagnosticAxis> areaFilters = const <MathDiagnosticAxis>{},
  Set<CurriculumProgressTab>? high3Electives,
  CurriculumProgressTab? Function(String id)? placementTabFor,
}) {
  final universe = _laneUniverse(
    levels: levels,
    lanes: lanes,
    placementTabFor: placementTabFor,
  );
  final byId = {for (final c in universe) c.levelId: c};
  final priorTabs =
      priorTabsFor(target, high3Electives: high3Electives).toSet();
  final currentTabs =
      currentTabsFor(target, high3Electives: high3Electives).toSet();

  var selected = selectedUnitIds.where(byId.containsKey).toSet();
  if (areaFilters.isNotEmpty) {
    selected = {
      for (final id in selected)
        if (areaFilters.contains(byId[id]!.axis)) id,
    };
  }
  if (selected.isEmpty && areaFilters.isNotEmpty) {
    selected = {
      for (final c in universe)
        if (currentTabs.contains(c.tab) && areaFilters.contains(c.axis))
          c.levelId,
    };
  }

  final links = <MathExamRangeUnitLink>[];
  final unmatched = <String>{};
  final orderedIds = <String>[];
  void addId(String id) {
    if (id.isEmpty || orderedIds.contains(id)) return;
    if (selectedUnitIds.contains(id) && currentTabs.contains(byId[id]?.tab)) {
      return;
    }
    orderedIds.add(id);
  }

  for (final id in _stableSelectedOrder(selected, universe, lanes)) {
    final candidate = byId[id];
    if (candidate == null) continue;
    final prereqs = linkedPrerequisiteIdsForUnit(
      unitId: id,
      lanes: lanes,
      universe: universe,
      priorTabs: priorTabs,
    );
    links.add(
      MathExamRangeUnitLink(
        selectedUnitId: id,
        selectedLaneTitle: candidate.laneTitle,
        prerequisiteIds: prereqs,
      ),
    );
    if (prereqs.isEmpty) {
      unmatched.add(candidate.laneTitle);
    }
    for (final pre in prereqs) {
      addId(pre);
    }
  }

  var fallback = MathExamRangeFallback.linkedPrerequisites;
  if (orderedIds.isEmpty) {
    fallback = MathExamRangeFallback.rangeLowestUnits;
    final rangeUnits = selected.isNotEmpty
        ? [
            for (final id in _stableSelectedOrder(selected, universe, lanes))
              if (byId[id] != null) byId[id]!,
          ]
        : [
            for (final c in universe)
              if (currentTabs.contains(c.tab) &&
                  (areaFilters.isEmpty || areaFilters.contains(c.axis)))
                c,
          ];
    for (final c in _lowestUnitsOfRange(rangeUnits, lanes)) {
      if (!orderedIds.contains(c.levelId)) orderedIds.add(c.levelId);
    }
  }

  final candidates = [
    for (final id in orderedIds)
      if (byId[id] != null) byId[id]!,
  ];
  candidates.sort(_byGradeThenLane);
  return MathExamRangePrerequisiteScope(
    candidates: candidates,
    links: links,
    fallback: fallback,
    unmappedLaneTitles: unmatched,
  );
}

/// 한 단원에 연결된 이전 학년 하위개념 ID. 낮은 학년·레인 앞쪽부터.
List<String> linkedPrerequisiteIdsForUnit({
  required String unitId,
  required List<MathDiagnosticLane> lanes,
  required List<MathDiagnosticCandidate> universe,
  required Set<CurriculumProgressTab> priorTabs,
}) {
  final byId = {for (final c in universe) c.levelId: c};
  final host = _laneOf(unitId, lanes);
  if (host == null) return const [];
  final index = host.levelIds.indexOf(unitId);
  if (index < 0) return const [];
  final fraction =
      host.levelIds.length <= 1 ? 1.0 : (index + 1) / host.levelIds.length;

  final out = <String>[];
  void add(String id) {
    if (id.isEmpty || out.contains(id) || id == unitId) return;
    final candidate = byId[id];
    if (candidate == null) return;
    if (!priorTabs.contains(candidate.tab)) return;
    if (!isImplementedNormalUnit(candidate.level)) return;
    if (isLegacyCurriculumUnit(id)) return;
    out.add(id);
  }

  for (var k = 0; k < index; k++) {
    add(host.levelIds[k]);
  }

  final precursorLanes = _precursorLanes(
    startTitle: host.title,
    startTab: host.tab,
    lanes: lanes,
    priorTabs: priorTabs,
  );
  for (final lane in precursorLanes) {
    final usable = [
      for (final id in lane.levelIds)
        if (byId[id] != null &&
            isImplementedNormalUnit(byId[id]!.level) &&
            !isLegacyCurriculumUnit(id) &&
            priorTabs.contains(byId[id]!.tab))
          id,
    ];
    if (usable.isEmpty) continue;
    final take = (usable.length * fraction).ceil().clamp(1, usable.length);
    for (var i = 0; i < take; i++) {
      add(usable[i]);
    }
  }

  out.sort((a, b) => _byGradeThenLane(byId[a]!, byId[b]!));
  return out;
}

List<MathDiagnosticCandidate> _laneUniverse({
  required List<SkillLevelDefinition> levels,
  required List<MathDiagnosticLane> lanes,
  CurriculumProgressTab? Function(String id)? placementTabFor,
}) {
  final byId = <String, SkillLevelDefinition>{
    for (final level in levels)
      if (isImplementedNormalUnit(level) && !isLegacyCurriculumUnit(level.id))
        level.id: level,
  };
  final out = <MathDiagnosticCandidate>[];
  final seen = <String>{};
  for (final lane in lanes) {
    for (final id in lane.levelIds) {
      final level = byId[id];
      if (level == null || !seen.add(id)) continue;
      out.add(
        MathDiagnosticCandidate(
          level: level,
          tab: placementTabFor?.call(id) ?? lane.tab,
          laneTitle: lane.title,
          axis: diagnosticAxisOf(level),
          difficulty: diagnosticDifficultyOf(
            level: level,
            laneLevelIds: lane.levelIds,
          ),
          speedEligible: isSpeedEligible(level),
        ),
      );
    }
  }
  return out;
}

List<MathDiagnosticLane> _precursorLanes({
  required String startTitle,
  required CurriculumProgressTab startTab,
  required List<MathDiagnosticLane> lanes,
  required Set<CurriculumProgressTab> priorTabs,
}) {
  final titles = <String>{};
  void walk(String title) {
    for (final pre in kExamRangeDirectPrecursorTitles[title] ?? const <String>[]) {
      if (!titles.add(pre)) continue;
      walk(pre);
    }
  }

  walk(startTitle);
  titles.add(startTitle);

  final out = <MathDiagnosticLane>[];
  final seen = <String>{};
  for (final lane in lanes) {
    if (!priorTabs.contains(lane.tab)) continue;
    if (lane.tab.index >= startTab.index) continue;
    if (!titles.contains(lane.title)) continue;
    final key = '${lane.tab.name}::${lane.title}';
    if (!seen.add(key)) continue;
    out.add(lane);
  }
  out.sort((a, b) {
    final c = a.tab.index.compareTo(b.tab.index);
    if (c != 0) return c;
    return a.title.compareTo(b.title);
  });
  return out;
}

List<String> _stableSelectedOrder(
  Set<String> selected,
  List<MathDiagnosticCandidate> universe,
  List<MathDiagnosticLane> lanes,
) {
  final byId = {for (final c in universe) c.levelId: c};
  final list = [
    for (final id in selected)
      if (byId[id] != null) id,
  ];
  list.sort((a, b) => _byGradeThenLane(byId[a]!, byId[b]!));
  return list;
}

List<MathDiagnosticCandidate> _lowestUnitsOfRange(
  List<MathDiagnosticCandidate> rangeUnits,
  List<MathDiagnosticLane> lanes,
) {
  if (rangeUnits.isEmpty) return const [];
  final out = <MathDiagnosticCandidate>[];
  final seenLanes = <String>{};
  for (final unit in rangeUnits) {
    final lane = _laneOf(unit.levelId, lanes);
    final key = '${unit.tab.name}::${unit.laneTitle}';
    if (!seenLanes.add(key)) continue;
    if (lane == null) {
      out.add(unit);
      continue;
    }
    final inRange = [
      for (final id in lane.levelIds)
        if (rangeUnits.any((c) => c.levelId == id))
          rangeUnits.firstWhere((c) => c.levelId == id),
    ];
    final take = inRange.length <= 2 ? inRange.length : 2;
    out.addAll(inRange.take(take));
  }
  out.sort(_byGradeThenLane);
  return out;
}

MathDiagnosticLane? _laneOf(String unitId, List<MathDiagnosticLane> lanes) {
  for (final lane in lanes) {
    if (lane.levelIds.contains(unitId)) return lane;
  }
  return null;
}

int _byGradeThenLane(MathDiagnosticCandidate a, MathDiagnosticCandidate b) {
  final tab = a.tab.index.compareTo(b.tab.index);
  if (tab != 0) return tab;
  final lane = a.laneTitle.compareTo(b.laneTitle);
  if (lane != 0) return lane;
  final diff = a.difficulty.compareTo(b.difficulty);
  if (diff != 0) return diff;
  return a.levelId.compareTo(b.levelId);
}