import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';

class ScheduledStudyUnit {
  const ScheduledStudyUnit({
    required this.subjectId,
    required this.unitId,
    required this.strength,
    required this.isNew,
  });

  final String subjectId;
  final String unitId;
  final UnitStrength strength;
  final bool isNew;
}

class StudyPlanScheduleRequest {
  const StudyPlanScheduleRequest({
    required this.startDate,
    required this.endDate,
    required this.restWeekdays,
    required this.dailyMinutes,
    required this.units,
    this.unitIdsWithWrongNotes = const {},
  });

  final DateTime startDate;
  final DateTime endDate;
  final Set<int> restWeekdays;
  final int dailyMinutes;
  final List<ScheduledStudyUnit> units;
  final Set<String> unitIdsWithWrongNotes;
}

/// 약한 단원은 연습 문항을 더, 강한 단원은 짧은 확인만 배정한다.
int studyPlanProblemCount({
  required UnitStrength strength,
  required StudyTaskKind kind,
  required int dailyMinutes,
}) {
  final minutes = dailyMinutes <= 0 ? 20 : dailyMinutes;
  final scale = minutes / 20.0;
  final base = switch ((kind, strength)) {
    (StudyTaskKind.newUnit, UnitStrength.weak) => 8,
    (StudyTaskKind.newUnit, UnitStrength.normal) => 5,
    (StudyTaskKind.newUnit, UnitStrength.strong) => 3,
    (StudyTaskKind.review, UnitStrength.weak) => 6,
    (StudyTaskKind.review, UnitStrength.normal) => 4,
    (StudyTaskKind.review, UnitStrength.strong) => 2,
    (StudyTaskKind.wrongNote, UnitStrength.weak) => 6,
    (StudyTaskKind.wrongNote, UnitStrength.normal) => 4,
    (StudyTaskKind.wrongNote, UnitStrength.strong) => 2,
  };
  final count = (base * scale).round();
  return count < 2 ? 2 : count;
}

List<DateTime> studyPlanDateRange(DateTime start, DateTime end) {
  final from = studyDateOnly(start);
  final to = studyDateOnly(end);
  if (to.isBefore(from)) return const [];
  final days = <DateTime>[];
  for (var d = from; !d.isAfter(to); d = d.add(const Duration(days: 1))) {
    days.add(d);
  }
  return days;
}

bool isStudyPlanRestDay(DateTime date, Set<int> restWeekdays) =>
    restWeekdays.contains(date.weekday);

/// 기간 안의 평일에 새 단원·복습·오답 카드를 나눠 담는다.
List<StudyPlanDaySnapshot> buildStudyPlanSchedule(
  StudyPlanScheduleRequest request,
) {
  final dates = studyPlanDateRange(request.startDate, request.endDate);
  if (dates.isEmpty) return const [];

  final newUnits = request.units.where((u) => u.isNew).toList();
  final reviewUnits = request.units.isEmpty
      ? const <ScheduledStudyUnit>[]
      : request.units;
  final wrongUnits = request.units
      .where((u) => request.unitIdsWithWrongNotes.contains(u.unitId))
      .toList();

  final newQueue = _weightedQueue(newUnits.isNotEmpty ? newUnits : reviewUnits);
  final reviewQueue = _weightedQueue(reviewUnits);
  final wrongQueue = _weightedQueue(
    wrongUnits.isNotEmpty ? wrongUnits : const [],
  );

  var newIndex = 0;
  var reviewIndex = 0;
  var wrongIndex = 0;
  final days = <StudyPlanDaySnapshot>[];

  for (final date in dates) {
    if (isStudyPlanRestDay(date, request.restWeekdays)) {
      days.add(StudyPlanDaySnapshot(date: date, isRestDay: true));
      continue;
    }
    final tasks = <StudyPlanTask>[];
    if (newQueue.isNotEmpty) {
      final unit = newQueue[newIndex % newQueue.length];
      newIndex++;
      tasks.add(
        _task(
          StudyTaskKind.newUnit,
          unit,
          request.dailyMinutes,
        ),
      );
    }
    if (reviewQueue.isNotEmpty) {
      ScheduledStudyUnit unit;
      var guard = 0;
      do {
        unit = reviewQueue[reviewIndex % reviewQueue.length];
        reviewIndex++;
        guard++;
      } while (tasks.isNotEmpty &&
          unit.unitId == tasks.first.unitId &&
          reviewQueue.length > 1 &&
          guard < reviewQueue.length);
      tasks.add(_task(StudyTaskKind.review, unit, request.dailyMinutes));
    }
    if (wrongQueue.isNotEmpty) {
      final unit = wrongQueue[wrongIndex % wrongQueue.length];
      wrongIndex++;
      tasks.add(
        _task(StudyTaskKind.wrongNote, unit, request.dailyMinutes),
      );
    } else if (reviewQueue.isNotEmpty) {
      final fallback = reviewQueue[reviewIndex % reviewQueue.length];
      tasks.add(
        StudyPlanTask(
          kind: StudyTaskKind.wrongNote,
          subjectId: fallback.subjectId,
          unitId: fallback.unitId,
          problemCount: studyPlanProblemCount(
            strength: fallback.strength,
            kind: StudyTaskKind.wrongNote,
            dailyMinutes: request.dailyMinutes,
          ),
          available: false,
        ),
      );
    }
    days.add(
      StudyPlanDaySnapshot(date: date, isRestDay: false, tasks: tasks),
    );
  }
  return days;
}

StudyPlanTask _task(
  StudyTaskKind kind,
  ScheduledStudyUnit unit,
  int dailyMinutes,
) {
  return StudyPlanTask(
    kind: kind,
    subjectId: unit.subjectId,
    unitId: unit.unitId,
    problemCount: studyPlanProblemCount(
      strength: unit.strength,
      kind: kind,
      dailyMinutes: dailyMinutes,
    ),
  );
}

/// 약한 단원이 큐에 더 자주 나오도록 가중 복제한다.
List<ScheduledStudyUnit> _weightedQueue(List<ScheduledStudyUnit> units) {
  if (units.isEmpty) return const [];
  final queue = <ScheduledStudyUnit>[];
  for (final unit in units) {
    final copies = switch (unit.strength) {
      UnitStrength.weak => 3,
      UnitStrength.normal => 2,
      UnitStrength.strong => 1,
    };
    for (var i = 0; i < copies; i++) {
      queue.add(unit);
    }
  }
  return queue;
}