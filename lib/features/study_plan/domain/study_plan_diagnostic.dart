import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';

class UnitDiagnosticScore {
  const UnitDiagnosticScore({required this.correct, required this.total});

  final int correct;
  final int total;
}

/// 단원마다 2~3문항 결과를 강함/보통/약함으로 바꾼다. 결과가 없으면(건너뛰기) 보통.
Map<String, StudyUnitStatus> statusesFromDiagnostic({
  required String subjectId,
  required Iterable<String> unitIds,
  required Map<String, UnitDiagnosticScore> scores,
  required DateTime now,
  bool skipped = false,
}) {
  final result = <String, StudyUnitStatus>{};
  for (final unitId in unitIds) {
    final score = skipped ? null : scores[unitId];
    final strength = score == null
        ? UnitStrength.normal
        : StudyUnitStatus.strengthFromAccuracy(
            correct: score.correct,
            total: score.total,
          );
    final accuracy = (score == null || score.total <= 0)
        ? null
        : ((score.correct / score.total) * 100).round();
    final status = StudyUnitStatus(
      subjectId: subjectId,
      unitId: unitId,
      strength: strength,
      updatedAt: now,
      source: skipped || score == null ? 'skip' : 'diagnostic',
      lastAccuracyPercent: accuracy,
    );
    result[status.key] = status;
  }
  return result;
}

int diagnosticQuestionCount({required int unitCount}) {
  if (unitCount <= 0) return 0;
  // 단원이 많으면 2문항, 적으면 3문항.
  return unitCount >= 8 ? 2 : 3;
}