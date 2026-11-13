import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_scheduler.dart';

class TodayPlanQuery {
  const TodayPlanQuery({
    required this.plan,
    required this.today,
    this.completedDateKeys = const {},
    this.unitIdsWithWrongNotes = const {},
  });

  final StudyPlanDocument plan;
  final DateTime today;
  final Set<String> completedDateKeys;
  final Set<String> unitIdsWithWrongNotes;
}

int countOverdueStudyDays({
  required List<StudyPlanDaySnapshot> days,
  required DateTime today,
  required Set<String> completedDateKeys,
}) {
  final todayKey = studyDateKey(today);
  var overdue = 0;
  for (final day in days) {
    if (day.isRestDay) continue;
    if (day.dateKey.compareTo(todayKey) >= 0) continue;
    if (completedDateKeys.contains(day.dateKey) || day.isCompleted) continue;
    overdue++;
  }
  return overdue;
}

/// 오늘 할 일 카드 3개(새 단원·복습·오답)와 진입 상태를 고른다.
TodayPlanView selectTodayPlan(TodayPlanQuery query) {
  final today = studyDateOnly(query.today);
  final day = query.plan.dayOn(today);
  final completedKeys = {
    ...query.completedDateKeys,
    for (final d in query.plan.days)
      if (d.isCompleted) d.dateKey,
  };
  final overdue = countOverdueStudyDays(
    days: query.plan.days,
    today: today,
    completedDateKeys: completedKeys,
  );

  if (day == null) {
    return TodayPlanView(
      state: StudyPlanEntryState.noPlan,
      date: today,
      overdueDays: overdue,
    );
  }
  if (day.isRestDay) {
    return TodayPlanView(
      state: StudyPlanEntryState.restDay,
      date: today,
      overdueDays: overdue,
      isRestDay: true,
    );
  }

  var cards = day.tasks
      .map((task) {
        if (task.kind != StudyTaskKind.wrongNote) return task;
        final hasWrong = query.unitIdsWithWrongNotes.contains(task.unitId);
        if (task.available == hasWrong) return task;
        return task.copyWith(available: hasWrong);
      })
      .toList();

  if (overdue > 0) {
    cards = _preferWeakerCards(cards, query.plan);
  }

  final allDone =
      completedKeys.contains(day.dateKey) ||
      (cards.isNotEmpty && cards.every((t) => t.completed));
  final state = allDone
      ? StudyPlanEntryState.completedToday
      : (overdue > 0
            ? StudyPlanEntryState.behind
            : StudyPlanEntryState.activeToday);

  return TodayPlanView(
    state: state,
    date: today,
    overdueDays: overdue,
    cards: cards,
  );
}

List<StudyPlanTask> _preferWeakerCards(
  List<StudyPlanTask> cards,
  StudyPlanDocument plan,
) {
  // 카드 종류(새 단원·복습·오답)는 유지한다.
  // 밀린 날에는 약한 단원 문항 수를 한 단계 올린다.
  return cards
      .map((task) {
        final strength = plan.strengthOf(task.unitId);
        if (strength != UnitStrength.weak || !task.available) return task;
        final bumped = studyPlanProblemCount(
          strength: UnitStrength.weak,
          kind: task.kind,
          dailyMinutes: plan.dailyMinutes + 10,
        );
        return bumped == task.problemCount
            ? task
            : task.copyWith(problemCount: bumped);
      })
      .toList();
}