import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_diagnostic/data/math_diagnostic_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_auto_plan.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_axis.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_difficulty.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_scope.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_scoring.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'math_diagnostic_test_helpers.dart';

void main() {
  test('자동 복습 큐는 오답·선수·같은 영역 순이고, 하루 분량은 2~3개다', () {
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
    const lanes = [
      MathDiagnosticLane(
        tab: CurriculumProgressTab.middle1Term1,
        title: '방정식',
        levelIds: ['M-EQ-01', 'M-EQ-02', 'M-EQ-03'],
      ),
    ];
    final pool = collectDiagnosticCandidates(
      levels: [
        diagLevel(id: 'M-EQ-01', category: OperationCategory.basicEquation),
        diagLevel(id: 'M-EQ-02', category: OperationCategory.basicEquation),
        diagLevel(id: 'M-EQ-03', category: OperationCategory.basicEquation),
        diagLevel(
          id: 'M-FN-01',
          category: OperationCategory.linearFunction,
        ),
      ],
      lanes: [
        ...lanes,
        const MathDiagnosticLane(
          tab: CurriculumProgressTab.middle1Term2,
          title: '함수',
          levelIds: ['M-FN-01'],
        ),
      ],
      kind: MathDiagnosticKind.examRange,
    );
    final queue = composeAutoReviewQueue(
      weakUnits: weak,
      lanes: lanes,
      pool: pool,
      recommendedUnitIds: const ['M-FN-01'],
    );
    expect(queue.first, 'M-EQ-03');
    expect(queue, containsAllInOrder(['M-EQ-03', 'M-EQ-02', 'M-EQ-01']));
    expect(queue.last, 'M-FN-01');
    expect(takeDailyUnits(queue, perDay: 3), ['M-EQ-03', 'M-EQ-02', 'M-EQ-01']);
    expect(takeDailyUnits(queue, perDay: 2).length, 2);
  });

  test('단원 5개를 마치면 누적 복습을 한 번만 열고 카운터를 되돌린다', () {
    var since = 0;
    CumulativeReviewDecision? last;
    for (var i = 0; i < 5; i++) {
      last = afterUnitCompletedForReview(
        completedSinceReview: since,
        nowMs: 1000 + i,
      );
      since = last.nextCompletedSinceReview;
    }
    expect(last!.shouldReview, isTrue);
    expect(last.nextCompletedSinceReview, 0);
    final again = afterUnitCompletedForReview(
      completedSinceReview: last.nextCompletedSinceReview,
      nowMs: 2000,
      lastReviewAtMs: last.lastReviewAtMs,
    );
    expect(again.shouldReview, isFalse);
    expect(again.nextCompletedSinceReview, 1);
  });

  test('복습 오답은 큐 앞쪽으로, 모의고사는 틀린 유형을 앞에 둔다', () {
    expect(
      requeueWrongFromReview(
        queue: const ['A', 'B', 'C'],
        wrongUnitIds: const ['C', 'X'],
      ),
      ['C', 'X', 'A', 'B'],
    );
    expect(
      prioritizeWrongTypes(
        typeIdsInRange: const ['t1', 't2', 't3'],
        wrongTypeCounts: const {'t3': 2, 't1': 2},
      ),
      ['t1', 't3', 't2'],
    );
  });

  test('시험범위 단원을 모두 마치면 모의고사 준비가 된다', () {
    const start = MathAutoPlanState(
      mode: MathAutoPlanMode.examRange,
      examUnitIds: {'A', 'B'},
      queueUnitIds: ['A', 'B'],
    );
    final mid = applyUnitCompletion(plan: start, unitId: 'A', nowMs: 1);
    expect(mid.mockReady, isFalse);
    final done = applyUnitCompletion(plan: mid, unitId: 'B', nowMs: 2);
    expect(done.mockReady, isTrue);
    expect(done.completedUnitIds, ['A', 'B']);
    expect(done.queueUnitIds, isEmpty);
  });

  test('저장소는 최근 5회와 학습 계획을 같이 보관한다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = MathDiagnosticRepository(prefs);
    expect(repo.load().runs, isEmpty);

    Future<void> add(String id) async {
      await repo.recordRun(
        MathDiagnosticRun(
          id: id,
          completedAtMs: 1,
          kind: MathDiagnosticKind.reviewAllPrior,
          target: MathDiagnosticTarget.m2,
          questionCount: 20,
          items: const [],
          axisScores: const {},
          overallScore: 50,
        ),
      );
    }

    for (var i = 1; i <= 6; i++) {
      await add('r$i');
    }
    final stored = repo.load();
    expect(stored.runs.map((e) => e.id), ['r6', 'r5', 'r4', 'r3', 'r2']);
    expect(stored.hasUsedFreeDiagnostic, isTrue);

    await repo.savePlan(
      const MathAutoPlanState(
        mode: MathAutoPlanMode.review,
        target: MathDiagnosticTarget.m2,
        queueUnitIds: ['U1'],
        dailyQuota: 2,
      ),
    );
    final again = MathDiagnosticRepository(prefs).load();
    expect(again.plan.queueUnitIds, ['U1']);
    expect(again.plan.dailyQuota, 2);
    expect(again.runs.length, 5);
  });
}
