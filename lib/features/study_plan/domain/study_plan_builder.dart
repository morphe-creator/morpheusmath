import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_scheduler.dart';

StudyPlanDocument composeStudyPlan({
  required String id,
  required String subjectId,
  required GradeBand gradeBand,
  required int dailyMinutes,
  required Set<int> restWeekdays,
  required DateTime startDate,
  required DateTime endDate,
  required List<String> selectedUnitIds,
  required Map<String, StudyUnitStatus> statuses,
  required Set<String> clearedUnitIds,
  required DateTime now,
  Set<String> unitIdsWithWrongNotes = const {},
  bool diagnosticSkipped = false,
}) {
  final units = [
    for (final unitId in selectedUnitIds)
      ScheduledStudyUnit(
        subjectId: subjectId,
        unitId: unitId,
        strength:
            statuses[studyUnitStatusKey(subjectId, unitId)]?.strength ??
            UnitStrength.normal,
        isNew: !clearedUnitIds.contains(unitId),
      ),
  ];
  final days = buildStudyPlanSchedule(
    StudyPlanScheduleRequest(
      startDate: startDate,
      endDate: endDate,
      restWeekdays: restWeekdays,
      dailyMinutes: dailyMinutes,
      units: units,
      unitIdsWithWrongNotes: unitIdsWithWrongNotes,
    ),
  );
  return StudyPlanDocument(
    id: id,
    subjectId: subjectId,
    gradeBand: gradeBand,
    dailyMinutes: dailyMinutes,
    restWeekdays: restWeekdays,
    startDate: studyDateOnly(startDate),
    endDate: studyDateOnly(endDate),
    selectedUnitIds: List<String>.of(selectedUnitIds),
    statuses: Map<String, StudyUnitStatus>.of(statuses),
    days: days,
    createdAt: now,
    updatedAt: now,
    diagnosticSkipped: diagnosticSkipped,
  );
}