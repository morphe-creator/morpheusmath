import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_axis.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_difficulty.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_scope.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_exam_range_prerequisites.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

import 'math_diagnostic_test_helpers.dart';

void main() {
  test('고2 이전 과정에는 초등이 없고, 고3 선택과목은 기본이 대수·미적분·확통이다', () {
    expect(
      priorTabsFor(MathDiagnosticTarget.h2),
      isNot(contains(elementaryDiagnosticTab)),
    );
    expect(
      priorTabsFor(MathDiagnosticTarget.m2),
      containsAll([
        elementaryDiagnosticTab,
        CurriculumProgressTab.middle1Term1,
        CurriculumProgressTab.middle1Term2,
      ]),
    );
    expect(
      immediatePriorTabsFor(MathDiagnosticTarget.h1),
      [CurriculumProgressTab.middle3Term1, CurriculumProgressTab.middle3Term2],
    );
    expect(
      priorTabsFor(MathDiagnosticTarget.h3),
      containsAll([
        CurriculumProgressTab.algebra,
        CurriculumProgressTab.calculus,
        CurriculumProgressTab.probabilityStats,
      ]),
    );
    expect(
      priorTabsFor(
        MathDiagnosticTarget.h3,
        high3Electives: {CurriculumProgressTab.geometrySelect},
      ),
      contains(CurriculumProgressTab.geometrySelect),
    );
    expect(
      priorTabsFor(
        MathDiagnosticTarget.h3,
        high3Electives: {CurriculumProgressTab.geometrySelect},
      ),
      isNot(contains(CurriculumProgressTab.algebra)),
    );
  });

  test('심화·미구현·시험 단원은 빼고, 시험범위는 선택한 단원·영역만 남긴다', () {
    final add = diagLevel(id: 'E-ADD-01', category: OperationCategory.addition);
    final unused = diagLevel(
      id: 'E-ADD-99',
      category: OperationCategory.addition,
      implemented: false,
    );
    final adv = diagLevel(
      id: 'E-ADD-02',
      category: OperationCategory.addition,
      isAdvanced: true,
      advancedOf: 'E-ADD-01',
    );
    final exam = diagLevel(
      id: 'E-ADD-EX',
      category: OperationCategory.addition,
      kind: SkillLevelKind.exam,
    );
    final fn = diagLevel(
      id: 'M-LIN-01',
      category: OperationCategory.linearFunction,
      tab: MathSkillTab.functions,
    );
    final lanes = [
      MathDiagnosticLane(
        tab: elementaryDiagnosticTab,
        title: '덧셈',
        levelIds: ['E-ADD-01', 'E-ADD-99', 'E-ADD-02', 'E-ADD-EX'],
      ),
      MathDiagnosticLane(
        tab: CurriculumProgressTab.middle1Term2,
        title: '함수',
        levelIds: ['M-LIN-01'],
      ),
    ];
    final review = collectDiagnosticCandidates(
      levels: [add, unused, adv, exam, fn],
      lanes: lanes,
      target: MathDiagnosticTarget.m2,
    );
    expect(review.map((c) => c.levelId), ['E-ADD-01', 'M-LIN-01']);

    // 시험범위는 고른 단원 자체가 아니라 이전 학년 하위개념을 낸다.
    // 이 풀에는 함수 선수 단원이 없어서, 고른 단원의 가장 앞(자기 자신)으로 대신한다.
    final examRange = collectDiagnosticCandidates(
      levels: [add, fn],
      lanes: lanes,
      kind: MathDiagnosticKind.examRange,
      selectedUnitIds: {'M-LIN-01'},
      areaFilters: {MathDiagnosticAxis.function},
    );
    expect(examRange.map((c) => c.levelId), ['M-LIN-01']);
  });

  test('고2 현재 과정은 선택 과목이고, 중3 현재 과정은 중3 학기다', () {
    expect(
      currentTabsFor(MathDiagnosticTarget.m3),
      [CurriculumProgressTab.middle3Term1, CurriculumProgressTab.middle3Term2],
    );
    expect(
      currentTabsFor(MathDiagnosticTarget.h1),
      [CurriculumProgressTab.commonMath1, CurriculumProgressTab.commonMath2],
    );
    expect(
      currentTabsFor(MathDiagnosticTarget.m2),
      isNot(contains(CurriculumProgressTab.middle1Term1)),
    );
  });

  test('난이도는 레인 위치로 유도하고, 이차 이상이면 한 단계 올린다', () {
    final ids = ['A', 'B', 'C'];
    final a = diagLevel(id: 'A', category: OperationCategory.addition);
    final b = diagLevel(id: 'B', category: OperationCategory.addition);
    final c = diagLevel(
      id: 'C',
      category: OperationCategory.quadraticEquation,
      usesQuadraticOrHigherEquation: true,
    );
    expect(diagnosticDifficultyOf(level: a, laneLevelIds: ids), 1);
    expect(diagnosticDifficultyOf(level: b, laneLevelIds: ids), 2);
    expect(diagnosticDifficultyOf(level: c, laneLevelIds: ids), 3);
  });
}
