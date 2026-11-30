import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_blueprint.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_difficulty.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_scope.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_exam_range_prerequisites.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

import 'math_diagnostic_test_helpers.dart';

void main() {
  List<SkillLevelDefinition> levelsFor(List<MathDiagnosticLane> lanes) {
    return [
      for (final lane in lanes)
        for (final id in lane.levelIds)
          diagLevel(
            id: id,
            category: _categoryForLane(lane.title),
            tab: _tabForLane(lane.title),
            band: lane.tab.gradeBand,
          ),
    ];
  }

  List<MathDiagnosticLane> equationChainLanes() {
    return const [
      MathDiagnosticLane(
        tab: elementaryDiagnosticTab,
        title: '식과 방정식 입문',
        levelIds: ['E-EQ-01', 'E-EQ-02'],
      ),
      MathDiagnosticLane(
        tab: CurriculumProgressTab.middle1Term1,
        title: '일차방정식',
        levelIds: ['M-EQ-01', 'M-EQ-02'],
      ),
      MathDiagnosticLane(
        tab: CurriculumProgressTab.middle2Term1,
        title: '연립일차방정식',
        levelIds: ['M-SYS-01', 'M-SYS-02'],
      ),
      MathDiagnosticLane(
        tab: CurriculumProgressTab.middle2Term1,
        title: '일차함수',
        levelIds: ['M-LIN-01', 'M-LIN-02'],
      ),
      MathDiagnosticLane(
        tab: CurriculumProgressTab.middle3Term1,
        title: '이차방정식',
        levelIds: ['M-QUAD-01', 'M-QUAD-02'],
      ),
    ];
  }

  test('시험 대비 진단은 고른 단원의 하위개념만 낮은 학년부터 잇고, 같은 영역은 넓게 넣지 않는다', () {
    final lanes = equationChainLanes();
    final scope = resolveExamRangePrerequisites(
      levels: levelsFor(lanes),
      lanes: lanes,
      target: MathDiagnosticTarget.m3,
      selectedUnitIds: {'M-QUAD-02'},
    );
    expect(scope.fallback, MathExamRangeFallback.linkedPrerequisites);
    expect(
      scope.candidates.map((c) => c.levelId),
      ['E-EQ-01', 'E-EQ-02', 'M-EQ-01', 'M-EQ-02', 'M-SYS-01', 'M-SYS-02'],
    );
    expect(scope.candidates.map((c) => c.levelId), isNot(contains('M-LIN-01')));
    expect(scope.candidates.map((c) => c.levelId), isNot(contains('M-QUAD-02')));
    expect(scope.gradeChainLabels, ['초등', '중1', '중2']);

    final tabs = [for (final c in scope.candidates) c.tab.index];
    expect(tabs, List<int>.from(tabs)..sort());

    final link = scope.links.single;
    expect(link.selectedUnitId, 'M-QUAD-02');
    expect(link.prerequisiteIds, scope.candidates.map((c) => c.levelId));
  });

  test('앞쪽 단원을 고르면 선수 레인의 앞쪽 하위개념만 연결한다', () {
    final lanes = equationChainLanes();
    final scope = resolveExamRangePrerequisites(
      levels: levelsFor(lanes),
      lanes: lanes,
      target: MathDiagnosticTarget.m3,
      selectedUnitIds: {'M-QUAD-01'},
    );
    expect(scope.candidates.map((c) => c.levelId), [
      'E-EQ-01',
      'M-EQ-01',
      'M-SYS-01',
    ]);
  });

  test('연결된 하위개념이 없으면 고른 범위의 가장 앞 단원으로 대신한다', () {
    final lanes = const [
      MathDiagnosticLane(
        tab: CurriculumProgressTab.commonMath2,
        title: '집합과 명제',
        levelIds: ['H-PROP-01', 'H-PROP-02', 'H-PROP-03'],
      ),
    ];
    final levels = [
      for (final id in ['H-PROP-01', 'H-PROP-02', 'H-PROP-03'])
        diagLevel(
          id: id,
          category: OperationCategory.proposition,
          tab: MathSkillTab.sets,
          band: GradeBand.high,
        ),
    ];
    final scope = resolveExamRangePrerequisites(
      levels: levels,
      lanes: lanes,
      target: MathDiagnosticTarget.h1,
      selectedUnitIds: {'H-PROP-01', 'H-PROP-02', 'H-PROP-03'},
    );
    expect(scope.fallback, MathExamRangeFallback.rangeLowestUnits);
    expect(scope.candidates.map((c) => c.levelId), ['H-PROP-01', 'H-PROP-02']);
    expect(scope.unmappedLaneTitles, contains('집합과 명제'));
  });

  test('collectDiagnosticCandidates의 시험범위 경로도 하위개념 연쇄를 쓴다', () {
    final lanes = equationChainLanes();
    final collected = collectDiagnosticCandidates(
      levels: levelsFor(lanes),
      lanes: lanes,
      kind: MathDiagnosticKind.examRange,
      target: MathDiagnosticTarget.m3,
      selectedUnitIds: {'M-QUAD-02'},
    );
    expect(collected.map((c) => c.levelId), isNot(contains('M-QUAD-02')));
    expect(collected.map((c) => c.levelId), containsAll(['E-EQ-01', 'M-EQ-01']));
  });

  test('시험 대비 블루프린트는 이전 학년부터 차례로 출제한다', () {
    final lanes = equationChainLanes();
    final pool = resolveExamRangePrerequisites(
      levels: levelsFor(lanes),
      lanes: lanes,
      target: MathDiagnosticTarget.m3,
      selectedUnitIds: {'M-QUAD-02'},
    ).candidates;
    final built = buildDiagnosticBlueprint(
      candidates: pool,
      target: MathDiagnosticTarget.m3,
      questionCount: 6,
      seed: 3,
      orderByGradeProgression: true,
    );
    expect(built.questionCount, 6);
    final tabs = [for (final item in built.items) item.candidate.tab.index];
    expect(tabs, List<int>.from(tabs)..sort());
    expect(built.items.first.candidate.tab, elementaryDiagnosticTab);
    expect(built.items.last.candidate.tab, CurriculumProgressTab.middle2Term1);
  });

  test('중3 이차함수 단원은 일차함수·좌표평면 하위개념으로 이어진다', () {
    final lanes = mathDiagnosticLanesFromTree();
    final quad = lanes.firstWhere((l) => l.title == '이차함수');
    final selected = quad.levelIds.last;
    final scope = resolveExamRangePrerequisites(
      levels: allSkillLevels,
      lanes: lanes,
      target: MathDiagnosticTarget.m3,
      selectedUnitIds: {selected},
    );
    expect(scope.fallback, MathExamRangeFallback.linkedPrerequisites);
    expect(
      scope.candidates.any((c) => c.laneTitle == '일차함수'),
      isTrue,
    );
    expect(
      scope.candidates.any((c) => c.laneTitle == '좌표평면과 그래프'),
      isTrue,
    );
    expect(scope.candidates.any((c) => c.laneTitle == '이차함수'), isFalse);
    expect(scope.candidates.any((c) => c.laneTitle == '이차방정식'), isFalse);
    final tabs = [for (final c in scope.candidates) c.tab.index];
    expect(tabs, List<int>.from(tabs)..sort());
  });
}

OperationCategory _categoryForLane(String title) {
  return switch (title) {
    '식과 방정식 입문' || '일차방정식' || '연립일차방정식' || '이차방정식' =>
      OperationCategory.basicEquation,
    '일차함수' => OperationCategory.linearFunction,
    _ => OperationCategory.addition,
  };
}

MathSkillTab _tabForLane(String title) {
  return switch (title) {
    '일차함수' => MathSkillTab.functions,
    _ => MathSkillTab.equations,
  };
}