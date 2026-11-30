// 학습계획 마법사 단원 진단 요금.
//
// 과목별 처음 1회는 무료, 두 번째부터 노랑별
// [StarEconomy.studyPlanUnitDiagnosticYellowCost]개를 쓴다.
// 차감·무료 사용 처리는 진단 화면을 열기 전에 한 번만 한다.
// 진단을 끝까지 하지 않고 나가도 같은 회차에서 다시 차감하지 않는다.

import 'package:morpheusmath/core/constants/star_economy.dart';

abstract class StudyPlanUnitDiagnosticFeeStore {
  bool hasUsedFree(String subjectId);
  Future<void> markFreeUsed(String subjectId);
}

int studyPlanUnitDiagnosticYellowCost({required bool hasUsedFree}) {
  if (!hasUsedFree) return 0;
  return StarEconomy.studyPlanUnitDiagnosticYellowCost;
}

bool studyPlanUnitDiagnosticIsFirstFree({required bool hasUsedFree}) {
  return !hasUsedFree;
}

/// 안내 확인과 별 차감이 끝나면 `true`.
/// 취소·차감 실패·빈 과목이면 `false`이고, 실패 시 무료 사용을 기록하지 않는다.
Future<bool> runStudyPlanUnitDiagnosticFeeStart({
  required String subjectId,
  required StudyPlanUnitDiagnosticFeeStore repo,
  required Future<bool> Function({
    required bool isFirstFree,
    required int yellowCost,
  }) confirm,
  required Future<bool> Function(int cost) spendYellow,
}) async {
  if (subjectId.isEmpty) return false;
  final hasUsedFree = repo.hasUsedFree(subjectId);
  final isFirstFree = studyPlanUnitDiagnosticIsFirstFree(
    hasUsedFree: hasUsedFree,
  );
  final yellowCost = studyPlanUnitDiagnosticYellowCost(
    hasUsedFree: hasUsedFree,
  );
  final confirmed = await confirm(
    isFirstFree: isFirstFree,
    yellowCost: yellowCost,
  );
  if (!confirmed) return false;
  if (yellowCost > 0) {
    final spent = await spendYellow(yellowCost);
    if (!spent) return false;
  }
  await repo.markFreeUsed(subjectId);
  return true;
}
