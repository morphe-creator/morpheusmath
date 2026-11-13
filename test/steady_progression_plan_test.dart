import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/study_plan/domain/steady_progression_plan.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';

void main() {
  final start = DateTime(2026, 11, 13);
  final now = DateTime(2026, 11, 13, 12);

  StudyPlanDocument plan({
    required List<String> units,
    int unitsPerDay = 3,
    Set<int> rest = const {},
  }) {
    return composeSteadyProgressionPlan(
      id: 'p1',
      subjectId: 'history.foundation',
      gradeBand: GradeBand.middle,
      startDate: start,
      unitIdsInMapOrder: units,
      now: now,
      unitsPerDay: unitsPerDay,
      restWeekdays: rest,
    );
  }

  test('keeps map order and 3 new units per day', () {
    final units = [for (var i = 1; i <= 9; i++) 'u$i'];
    final doc = plan(units: units);
    expect(doc.selectedUnitIds, units);
    expect(doc.diagnosticSkipped, isTrue);
    expect(doc.subjectId, 'history.foundation');
    final newByDay = [
      for (final day in doc.days)
        [
          for (final task in day.tasks)
            if (task.kind == StudyTaskKind.newUnit) task.unitId,
        ],
    ];
    expect(newByDay.first, ['u1', 'u2', 'u3']);
    // 5단원 복습이 열리는 날에는 새 단원을 더 넣지 않는다.
    expect(newByDay[1], ['u4', 'u5']);
    expect(newByDay[2], ['u6', 'u7', 'u8']);
    expect(newByDay[3], ['u9']);
  });

  test('clamps units per day to 2 or 3', () {
    expect(clampSteadyUnitsPerDay(1), 2);
    expect(clampSteadyUnitsPerDay(2), 2);
    expect(clampSteadyUnitsPerDay(3), 3);
    expect(clampSteadyUnitsPerDay(9), 3);
  });

  test('adds a review after every 5 new units, leftover reviewed at the end', () {
    final units = [for (var i = 1; i <= 12; i++) 'u$i'];
    final doc = plan(units: units, unitsPerDay: 3);
    // Day2: u4,u5 + review(u1-u5)
    expect(doc.days[1].tasks.map((t) => t.kind).toList(), [
      StudyTaskKind.newUnit,
      StudyTaskKind.newUnit,
      StudyTaskKind.review,
    ]);
    expect(doc.days[1].tasks[0].unitId, 'u4');
    expect(doc.days[1].tasks[1].unitId, 'u5');
    expect(
      decodeSteadyReviewUnitId(doc.days[1].tasks[2].unitId),
      ['u1', 'u2', 'u3', 'u4', 'u5'],
    );
    // Day4: u9,u10 + review(u6-u10)
    expect(
      decodeSteadyReviewUnitId(
        doc.days[3].tasks.last.unitId,
      ),
      ['u6', 'u7', 'u8', 'u9', 'u10'],
    );
    // Day5: u11,u12 + leftover review
    expect(
      decodeSteadyReviewUnitId(doc.days.last.tasks.last.unitId),
      ['u11', 'u12'],
    );
  });

  test('skips rest weekdays when placing study days', () {
    final units = [for (var i = 1; i <= 6; i++) 'u$i'];
    // 2026-11-13 is Friday. Rest Sat(6) and Sun(7).
    final doc = plan(units: units, unitsPerDay: 3, rest: {6, 7});
    // 6단원 + 5단원 복습으로 학습일이 3일이다. 토·일은 건너뛴다.
    expect(doc.days, hasLength(3));
    expect(doc.days[0].date, DateTime(2026, 11, 13));
    expect(doc.days[1].date, DateTime(2026, 11, 16));
    expect(doc.days[2].date, DateTime(2026, 11, 17));
  });

  test('empty catalog yields an empty document and does not throw', () {
    final doc = plan(units: const []);
    expect(doc.days, isEmpty);
    expect(doc.selectedUnitIds, isEmpty);
    expect(doc.startDate, start);
  });

  test('review unit id round-trips', () {
    const ids = ['h2-111', 'h2-112', 'h2-121'];
    final encoded = encodeSteadyReviewUnitId(ids);
    expect(isSteadyReviewUnitId(encoded), isTrue);
    expect(decodeSteadyReviewUnitId(encoded), ids);
    expect(decodeSteadyReviewUnitId('h2-111'), isEmpty);
  });
}
