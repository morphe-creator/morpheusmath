import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';

/// 일정 진도 복습 과제의 unitId 접두사. 스키마에 새 필드를 넣지 않는다.
const kSteadyReviewUnitPrefix = 'review:';

const kSteadyDefaultReviewEveryUnits = 5;
const kSteadyDefaultUnitsPerDay = 3;
const kSteadyReviewProblemCount = 20;
const kMinutesPerNewUnit = 15;

String encodeSteadyReviewUnitId(List<String> unitIds) =>
    '$kSteadyReviewUnitPrefix${unitIds.join(',')}';

List<String> decodeSteadyReviewUnitId(String unitId) {
  if (!unitId.startsWith(kSteadyReviewUnitPrefix)) return const [];
  final raw = unitId.substring(kSteadyReviewUnitPrefix.length);
  if (raw.isEmpty) return const [];
  return [
    for (final part in raw.split(','))
      if (part.isNotEmpty) part,
  ];
}

bool isSteadyReviewUnitId(String unitId) =>
    unitId.startsWith(kSteadyReviewUnitPrefix);

int clampSteadyUnitsPerDay(int value) => value <= 2 ? 2 : 3;

DateTime _nextStudyDate(DateTime date, Set<int> restWeekdays) {
  var cursor = studyDateOnly(date);
  for (var i = 0; i < 14; i++) {
    if (!restWeekdays.contains(cursor.weekday)) return cursor;
    cursor = cursor.add(const Duration(days: 1));
  }
  return cursor;
}

DateTime _advanceStudyDate(DateTime date, Set<int> restWeekdays) {
  return _nextStudyDate(date.add(const Duration(days: 1)), restWeekdays);
}

StudyPlanTask _newUnitTask(String subjectId, String unitId) {
  return StudyPlanTask(
    kind: StudyTaskKind.newUnit,
    subjectId: subjectId,
    unitId: unitId,
    problemCount: 0,
  );
}

StudyPlanTask _reviewTask(String subjectId, List<String> unitIds) {
  return StudyPlanTask(
    kind: StudyTaskKind.review,
    subjectId: subjectId,
    unitId: encodeSteadyReviewUnitId(unitIds),
    problemCount: kSteadyReviewProblemCount,
  );
}

/// 맵 순서 단원을 하루 [unitsPerDay](2 또는 3)개씩 넣고, [reviewEveryUnits]마다 복습 과제를 붙인다.
///
/// 기존 [composeStudyPlan](분 단위·강도 재배치)과 문서는 같지만, 하루 절단 규칙은 단원 수다.
StudyPlanDocument composeSteadyProgressionPlan({
  required String id,
  required String subjectId,
  required GradeBand gradeBand,
  required DateTime startDate,
  required List<String> unitIdsInMapOrder,
  required DateTime now,
  int unitsPerDay = kSteadyDefaultUnitsPerDay,
  int reviewEveryUnits = kSteadyDefaultReviewEveryUnits,
  Set<int> restWeekdays = const {},
  int? dailyMinutes,
}) {
  final quota = clampSteadyUnitsPerDay(unitsPerDay);
  final reviewEvery = reviewEveryUnits <= 0
      ? kSteadyDefaultReviewEveryUnits
      : reviewEveryUnits;
  final unitIds = [for (final id in unitIdsInMapOrder) if (id.isNotEmpty) id];
  final minutes = dailyMinutes ?? quota * kMinutesPerNewUnit;

  final days = <StudyPlanDaySnapshot>[];
  if (unitIds.isEmpty) {
    final start = studyDateOnly(startDate);
    return StudyPlanDocument(
      id: id,
      subjectId: subjectId,
      gradeBand: gradeBand,
      dailyMinutes: minutes,
      restWeekdays: restWeekdays,
      startDate: start,
      endDate: start,
      selectedUnitIds: const [],
      statuses: const {},
      days: const [],
      createdAt: now,
      updatedAt: now,
      diagnosticSkipped: true,
    );
  }

  var date = _nextStudyDate(startDate, restWeekdays);
  var index = 0;
  final chunk = <String>[];

  void flushDay(List<StudyPlanTask> tasks) {
    days.add(StudyPlanDaySnapshot(date: date, isRestDay: false, tasks: tasks));
    date = _advanceStudyDate(date, restWeekdays);
  }

  while (index < unitIds.length) {
    final tasks = <StudyPlanTask>[];
    var added = 0;
    while (added < quota && index < unitIds.length) {
      final unitId = unitIds[index];
      tasks.add(_newUnitTask(subjectId, unitId));
      chunk.add(unitId);
      index += 1;
      added += 1;
      if (chunk.length >= reviewEvery) {
        tasks.add(_reviewTask(subjectId, List<String>.of(chunk)));
        chunk.clear();
        // 복습이 열린 날에는 다음 묶음을 시작하지 않는다.
        break;
      }
    }
    if (index >= unitIds.length && chunk.isNotEmpty) {
      tasks.add(_reviewTask(subjectId, List<String>.of(chunk)));
      chunk.clear();
    }
    flushDay(tasks);
  }

  final start = days.first.date;
  final end = days.last.date;
  return StudyPlanDocument(
    id: id,
    subjectId: subjectId,
    gradeBand: gradeBand,
    dailyMinutes: minutes,
    restWeekdays: restWeekdays,
    startDate: start,
    endDate: end,
    selectedUnitIds: List<String>.of(unitIds),
    statuses: const {},
    days: days,
    createdAt: now,
    updatedAt: now,
    diagnosticSkipped: true,
  );
}
