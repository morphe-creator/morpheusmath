import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_diagnostic/data/math_diagnostic_item_builder.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_axis.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_blueprint.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_difficulty.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_scope.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/study_plan_from_diagnostic.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/widgets/diagnostic_radar_chart.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';
import 'package:flutter/material.dart';

import 'math_diagnostic_test_helpers.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_scoring.dart';

MathDiagnosticAssignment _assign(String id, {bool speed = false}) {
  final level = diagLevel(
    id: id,
    category: OperationCategory.addition,
    tab: MathSkillTab.numbersAndExpressions,
  );
  return MathDiagnosticAssignment(
    candidate: MathDiagnosticCandidate(
      level: level,
      tab: CurriculumProgressTab.elementary,
      laneTitle: '덧셈',
      axis: MathDiagnosticAxis.number,
      difficulty: 1,
      speedEligible: true,
    ),
    speedBlock: speed,
  );
}

MathProblem _p(String q, {String? type}) => MathProblem(
      question: q,
      answer: '1',
      explanation: 'e',
      practiceTypeId: type,
    );

void main() {
  test('문항 생성기는 아직 안 나온 유형을 우선하고, 빈 단원은 건너뛴다', () async {
    final items = await buildDiagnosticItems(
      assignments: [
        _assign('E-ADD-01', speed: true),
        _assign('E-ADD-02'),
        _assign('E-ADD-03'),
      ],
      generate: (id, count) async {
        if (id == 'E-ADD-03') return const [];
        if (id == 'E-ADD-01') {
          return [_p('q-used', type: 't1'), _p('q-new', type: 't2')];
        }
        return [_p('only-$id', type: 't1')];
      },
      random: Random(1),
    );
    expect(items.map((e) => e.levelId), ['E-ADD-01', 'E-ADD-02']);
    expect(items.first.problem.practiceTypeId, anyOf('t1', 't2'));
    expect(items.last.problem.question, 'only-E-ADD-02');
  });

  test('학년 없음은 진단을 건너뛰고, 역할 enum은 만들지 않는다', () {
    expect(LearnerGradeChoice.none.skipsDiagnostic, isTrue);
    expect(LearnerGradeChoice.none.diagnosticTarget, isNull);
    expect(shouldSkipDiagnosticOffer(LearnerGradeChoice.none), isTrue);
    expect(shouldSkipDiagnosticOffer(LearnerGradeChoice.m2), isFalse);
    expect(needsLearnerGradePrompt(null), isTrue);
    expect(LearnerGradeChoice.m2.gradeBand, GradeBand.middle);
    expect(kUseSelectedUnitIdsForDiagnosticRemedial, isTrue);
  });

  test('진단 결과는 기존 selectedUnitIds만 쓰고, 약한 단원이 앞에 온다', () {
    final weak = [
      const MathDiagnosticWeakUnit(
        levelId: 'M-EQ-03',
        axis: MathDiagnosticAxis.equation,
        tab: CurriculumProgressTab.middle1Term1,
        laneTitle: '방정식',
        accuracy: 0,
        wrongCount: 2,
        axisScore: 20,
      ),
    ];
    final ids = selectedUnitIdsFromDiagnostic(
      weakUnits: weak,
      lanes: const [
        MathDiagnosticLane(
          tab: CurriculumProgressTab.middle1Term1,
          title: '방정식',
          levelIds: ['M-EQ-01', 'M-EQ-02', 'M-EQ-03'],
        ),
      ],
      pool: const [],
      recommendedUnitIds: const ['H-FN-01'],
    );
    expect(ids.first, 'M-EQ-03');
    expect(ids, containsAll(['M-EQ-02', 'M-EQ-01', 'H-FN-01']));
    expect(gradeBandForTarget(MathDiagnosticTarget.h1), GradeBand.high);
  });

  test('레이더 점은 위쪽부터 시계 방향으로 6축을 돈다', () {
    const size = Size(200, 200);
    final top = diagnosticRadarPoint(size: size, index: 0, axisCount: 6, ratio: 1);
    expect(top.dx, closeTo(100, 0.01));
    expect(top.dy, lessThan(100));
    expect(kDiagnosticRadarAxes, hasLength(6));
    expect(kDiagnosticRadarAxes, isNot(contains(MathDiagnosticAxis.data)));
  });
}
