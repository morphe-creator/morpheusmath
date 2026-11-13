import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_difficulty.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_scope.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_scoring.dart';

/// 같은 레인에서 해당 단원보다 앞에 있는 선수 단원(가까운 것부터).
List<String> prerequisiteIdsFor(
  String unitId,
  List<MathDiagnosticLane> lanes,
) {
  for (final lane in lanes) {
    final i = lane.levelIds.indexOf(unitId);
    if (i <= 0) continue;
    return [
      for (var k = i - 1; k >= 0; k--) lane.levelIds[k],
    ];
  }
  return const <String>[];
}

/// 틀린 단원 → 선수 → 같은 영역 → 추천 진도. 약한 단원 상한 기본 8.
List<String> composeAutoReviewQueue({
  required List<MathDiagnosticWeakUnit> weakUnits,
  required List<MathDiagnosticLane> lanes,
  required List<MathDiagnosticCandidate> pool,
  List<String> recommendedUnitIds = const <String>[],
  int weakCap = 8,
}) {
  final out = <String>[];
  void add(String id) {
    if (id.isEmpty || out.contains(id)) return;
    out.add(id);
  }

  final weak = weakUnits.take(weakCap).toList();
  for (final unit in weak) {
    add(unit.levelId);
  }
  for (final unit in weak) {
    for (final pre in prerequisiteIdsFor(unit.levelId, lanes)) {
      add(pre);
    }
  }
  final weakAxes = {for (final unit in weak) unit.axis};
  final sameArea = pool.where((c) => weakAxes.contains(c.axis)).toList()
    ..sort((a, b) => a.difficulty.compareTo(b.difficulty));
  for (final c in sameArea) {
    add(c.levelId);
  }
  for (final id in recommendedUnitIds) {
    add(id);
  }
  return out;
}

List<String> takeDailyUnits(List<String> queue, {int perDay = 3}) {
  final n = perDay.clamp(2, 3);
  return queue.take(n).toList();
}

class CumulativeReviewDecision {
  const CumulativeReviewDecision({
    required this.shouldReview,
    required this.nextCompletedSinceReview,
    this.lastReviewAtMs,
  });

  final bool shouldReview;
  final int nextCompletedSinceReview;
  final int? lastReviewAtMs;
}

/// 단원 5개를 마칠 때마다 누적 복습 한 번. 같은 날이어도 트리거당 한 번만, 카운터는 0으로 되돌린다.
CumulativeReviewDecision afterUnitCompletedForReview({
  required int completedSinceReview,
  required int nowMs,
  int? lastReviewAtMs,
  int every = 5,
}) {
  final next = completedSinceReview + 1;
  if (next >= every) {
    return CumulativeReviewDecision(
      shouldReview: true,
      nextCompletedSinceReview: 0,
      lastReviewAtMs: nowMs,
    );
  }
  return CumulativeReviewDecision(
    shouldReview: false,
    nextCompletedSinceReview: next,
    lastReviewAtMs: lastReviewAtMs,
  );
}

/// 누적 복습에서 틀린 단원을 큐 맨 앞으로 다시 넣는다.
List<String> requeueWrongFromReview({
  required List<String> queue,
  required List<String> wrongUnitIds,
}) {
  final rest = queue.where((id) => !wrongUnitIds.contains(id)).toList();
  final head = <String>[];
  for (final id in wrongUnitIds) {
    if (id.isEmpty || head.contains(id)) continue;
    head.add(id);
  }
  return [...head, ...rest];
}

/// 범위가 끝나면 모의고사. 이전에 틀린 유형을 앞에 둔다. 같은 횟수면 원래 순서를 유지한다.
List<String> prioritizeWrongTypes({
  required List<String> typeIdsInRange,
  required Map<String, int> wrongTypeCounts,
}) {
  final order = <String, int>{
    for (var i = 0; i < typeIdsInRange.length; i++) typeIdsInRange[i]: i,
  };
  final ranked = [...typeIdsInRange];
  ranked.sort((a, b) {
    final c = (wrongTypeCounts[b] ?? 0).compareTo(wrongTypeCounts[a] ?? 0);
    if (c != 0) return c;
    return (order[a] ?? 0).compareTo(order[b] ?? 0);
  });
  return ranked;
}

bool isExamRangeComplete({
  required Set<String> examUnitIds,
  required List<String> completedUnitIds,
}) {
  if (examUnitIds.isEmpty) return false;
  return examUnitIds.every(completedUnitIds.contains);
}

MathAutoPlanState applyUnitCompletion({
  required MathAutoPlanState plan,
  required String unitId,
  required int nowMs,
  List<String> reviewWrongUnitIds = const <String>[],
}) {
  final completed = [
    ...plan.completedUnitIds,
    if (!plan.completedUnitIds.contains(unitId)) unitId,
  ];
  var queue = plan.queueUnitIds.where((id) => id != unitId).toList();
  final review = afterUnitCompletedForReview(
    completedSinceReview: plan.completedSinceReview,
    nowMs: nowMs,
    lastReviewAtMs: plan.lastReviewAtMs,
  );
  if (reviewWrongUnitIds.isNotEmpty) {
    queue = requeueWrongFromReview(
      queue: queue,
      wrongUnitIds: reviewWrongUnitIds,
    );
  }
  final done = plan.mode == MathAutoPlanMode.examRange &&
      isExamRangeComplete(
        examUnitIds: plan.examUnitIds,
        completedUnitIds: completed,
      );
  return plan.copyWith(
    queueUnitIds: queue,
    completedUnitIds: completed,
    completedSinceReview: review.nextCompletedSinceReview,
    lastReviewAtMs: review.lastReviewAtMs,
    mockReady: done || plan.mockReady,
  );
}
