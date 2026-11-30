import 'dart:math' as math;

import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';

/// 학습소와 같이 A·S만 통과로 본다.
bool studyPlanQuizSessionPassed(MathGrade grade) =>
    grade == MathGrade.s || grade == MathGrade.a;

enum StudyPlanTaskUiStatus {
  notStarted,
  needsRetry,
  completed,
  overdueUnsubmitted,
}

StudyPlanTaskUiStatus studyPlanTaskUiStatus({
  required bool completed,
  required bool needsRetry,
  bool isPastDay = false,
}) {
  if (completed) return StudyPlanTaskUiStatus.completed;
  if (isPastDay) return StudyPlanTaskUiStatus.overdueUnsubmitted;
  if (needsRetry) return StudyPlanTaskUiStatus.needsRetry;
  return StudyPlanTaskUiStatus.notStarted;
}

/// 카드 상태 문구. 시작 버튼은 항상 '시작'을 쓴다.
String studyPlanTaskStatusLabel({
  required bool completed,
  required bool needsRetry,
  bool isPastDay = false,
}) {
  return switch (studyPlanTaskUiStatus(
    completed: completed,
    needsRetry: needsRetry,
    isPastDay: isPastDay,
  )) {
    StudyPlanTaskUiStatus.completed => '완료함',
    StudyPlanTaskUiStatus.overdueUnsubmitted => '미제출',
    StudyPlanTaskUiStatus.needsRetry => '다시 도전',
    StudyPlanTaskUiStatus.notStarted => '미해결',
  };
}

String _taskIdentity(StudyPlanTask task) =>
    '${task.kind.name}|${task.subjectId}|${task.unitId}';

bool studyPlanTasksEqual(StudyPlanTask a, StudyPlanTask b) {
  return a.kind == b.kind &&
      a.subjectId == b.subjectId &&
      a.unitId == b.unitId &&
      a.problemCount == b.problemCount &&
      a.available == b.available &&
      a.completed == b.completed &&
      a.needsRetry == b.needsRetry;
}

StudyPlanTask mergeDuplicateStudyPlanTasks(
  StudyPlanTask first,
  StudyPlanTask second,
) {
  final completed = first.completed || second.completed;
  return first.copyWith(
    completed: completed,
    available: first.available || second.available,
    problemCount: math.max(first.problemCount, second.problemCount),
    needsRetry: completed ? false : (first.needsRetry || second.needsRetry),
  );
}

/// 같은 날·같은 종류·같은 단원 카드를 하나로 합친다. 완료된 쪽이 남는다.
List<StudyPlanTask> dedupeStudyPlanTasks(List<StudyPlanTask> tasks) {
  if (tasks.length <= 1) return List<StudyPlanTask>.of(tasks);
  final order = <String>[];
  final byId = <String, StudyPlanTask>{};
  for (final task in tasks) {
    final id = _taskIdentity(task);
    final prev = byId[id];
    if (prev == null) {
      order.add(id);
      byId[id] = task;
    } else {
      byId[id] = mergeDuplicateStudyPlanTasks(prev, task);
    }
  }
  return [for (final id in order) byId[id]!];
}

StudyPlanDocument sanitizeStudyPlan(StudyPlanDocument plan) {
  final days = [
    for (final day in plan.days)
      day.copyWith(tasks: dedupeStudyPlanTasks(day.tasks)),
  ];
  return plan.copyWith(days: days);
}

bool _dayTasksChanged(List<StudyPlanTask> before, List<StudyPlanTask> after) {
  if (before.length != after.length) return true;
  for (var i = 0; i < before.length; i++) {
    if (!studyPlanTasksEqual(before[i], after[i])) return true;
  }
  return false;
}

class StudyPlanProgressUpdate {
  const StudyPlanProgressUpdate({required this.plan, required this.changed});

  final StudyPlanDocument plan;
  final bool changed;
}

/// 퀴즈를 끝까지 푼 결과를 오늘 할 일에 반영한다.
/// 실패해도 같은 단원 카드를 새로 쌓지 않고, 기존 카드만 '다시 도전'으로 둔다.
StudyPlanProgressUpdate applyQuizSessionToStudyPlan({
  required StudyPlanDocument plan,
  required DateTime now,
  required String levelId,
  required bool passed,
}) {
  if (levelId.isEmpty) {
    final sanitized = sanitizeStudyPlan(plan);
    final changed = _planDaysChanged(plan, sanitized);
    return StudyPlanProgressUpdate(
      plan: changed ? sanitized.copyWith(updatedAt: now) : plan,
      changed: changed,
    );
  }
  var changed = false;
  final todayKey = studyDateKey(now);
  final days = <StudyPlanDaySnapshot>[];
  for (final day in plan.days) {
    var tasks = dedupeStudyPlanTasks(day.tasks);
    if (_dayTasksChanged(day.tasks, tasks)) changed = true;
    if (day.dateKey == todayKey) {
      tasks = [
        for (final task in tasks)
          if (task.unitId == levelId)
            passed
                ? task.copyWith(completed: true, needsRetry: false)
                : task.copyWith(completed: false, needsRetry: true)
          else
            task,
      ];
      if (_dayTasksChanged(day.tasks, tasks)) changed = true;
    }
    days.add(day.copyWith(tasks: tasks));
  }
  if (!changed) {
    return StudyPlanProgressUpdate(plan: plan, changed: false);
  }
  return StudyPlanProgressUpdate(
    plan: plan.copyWith(days: days, updatedAt: now),
    changed: true,
  );
}

bool _planDaysChanged(StudyPlanDocument a, StudyPlanDocument b) {
  if (a.days.length != b.days.length) return true;
  for (var i = 0; i < a.days.length; i++) {
    if (_dayTasksChanged(a.days[i].tasks, b.days[i].tasks)) return true;
  }
  return false;
}
