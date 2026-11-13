import 'package:morpheusmath/features/math_diagnostic/domain/math_auto_plan.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_difficulty.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_scope.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_scoring.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';

/// D9 결정: 이전 학교급 약한 단원도 기존 [StudyPlanDocument.selectedUnitIds]에 넣는다.
///
/// 학습계획 홈은 카드 제목을 [findSkillLevel]로 찾고, 퀴즈도 levelId로 연다.
/// [composeStudyPlan]은 카탈로그 필터 없이 selectedUnitIds를 그대로 스케줄한다.
/// 새 필드를 추가하면 기존 계획 JSON과 화면을 건드리게 되므로, remedialUnitIds는 두지 않는다.
const bool kUseSelectedUnitIdsForDiagnosticRemedial = true;

GradeBand gradeBandForTarget(MathDiagnosticTarget target) {
  return switch (target) {
    MathDiagnosticTarget.m1 ||
    MathDiagnosticTarget.m2 ||
    MathDiagnosticTarget.m3 =>
      GradeBand.middle,
    MathDiagnosticTarget.h1 ||
    MathDiagnosticTarget.h2 ||
    MathDiagnosticTarget.h3 =>
      GradeBand.high,
  };
}

Map<String, StudyUnitStatus> statusesFromFullDiagnostic({
  required MathDiagnosticScorecard card,
  required DateTime now,
  String subjectId = 'math',
  Map<String, StudyUnitStatus> current = const {},
}) {
  final out = Map<String, StudyUnitStatus>.of(current);
  for (final weak in card.weakUnits) {
    final key = studyUnitStatusKey(subjectId, weak.levelId);
    final prev = out[key];
    final strengthObserved = weak.accuracy < 0.5
        ? UnitStrength.weak
        : (weak.accuracy >= 0.8 ? UnitStrength.strong : UnitStrength.normal);
    final strength = prev == null
        ? strengthObserved
        : StudyUnitStatus.afterExamScore(
            current: prev.strength,
            score: (weak.accuracy * 100).round(),
          );
    out[key] = StudyUnitStatus(
      subjectId: subjectId,
      unitId: weak.levelId,
      strength: strength,
      updatedAt: now,
      source: 'math_diagnostic',
      lastAccuracyPercent: (weak.accuracy * 100).round(),
    );
  }
  return out;
}

/// 약한 단원(앞) + 추천 진도(뒤). 기존 selectedUnitIds 스키마만 사용한다.
List<String> selectedUnitIdsFromDiagnostic({
  required List<MathDiagnosticWeakUnit> weakUnits,
  required List<MathDiagnosticLane> lanes,
  required List<MathDiagnosticCandidate> pool,
  List<String> recommendedUnitIds = const <String>[],
  int weakCap = 8,
}) {
  return composeAutoReviewQueue(
    weakUnits: weakUnits,
    lanes: lanes,
    pool: pool,
    recommendedUnitIds: recommendedUnitIds,
    weakCap: weakCap,
  );
}
