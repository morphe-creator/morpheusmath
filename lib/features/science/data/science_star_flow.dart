import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/science/data/science_star_session_repository.dart';
import 'package:morpheusmath/features/science/domain/science_star_settlement.dart';

/// 별 소모 함수: 쓸 수 있으면 쓰고 true. 모자라면 false.
typedef ScienceStarSpend = Future<bool> Function(int cost, String labelKo);

/// 별 환급 함수.
typedef ScienceStarRefund = Future<void> Function(int amount, String labelKo);

enum ScienceStarEntryResult {
  /// 이번 입장에서 하늘별을 새로 썼다.
  charged,

  /// 이미 열린 세션이 있어 더 쓰지 않았다(개념 노드 다시 들어옴).
  resumed,

  /// 하늘별이 모자라 들어갈 수 없다.
  insufficient,
}

/// 개념 → 연습 → 정산으로 이어지는 별 흐름(시범 단원만 쓴다).
///
/// - 개념 노드 입장: 하늘별 3개를 미리 쓰고 세션을 연다. 열린 세션이 있으면 더 쓰지 않는다.
/// - 연습 노드 입장: 하늘별 1개를 미리 쓴다. 개념 세션이 열려 있으면 이어 가고,
///   연습이 정산되지 않은 채 다시 들어오면(강제종료·뒤로가기) 앞 세션의 소모는 그대로
///   확정하고 연습만 하는 새 세션을 연다.
/// - 정산: 마지막 연습 문제를 확인한 시점에 한 번만. 별 3개이면 쓴 별 전부를 돌려준다.
///   이미 정산한 세션은 같은 결과를 돌려주고 두 번 환급하지 않는다.
class ScienceStarFlow {
  ScienceStarFlow(
    this.repo, {
    required this.spend,
    required this.refund,
    this.conceptCost = StarEconomy.conceptLessonCost,
    this.practiceCost = StarEconomy.lessonAttemptCost,
    int Function()? nowMs,
  }) : _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch);

  final ScienceStarSessionRepository repo;
  final ScienceStarSpend spend;
  final ScienceStarRefund refund;
  final int conceptCost;
  final int practiceCost;
  final int Function() _nowMs;

  static const String conceptLabel = '과학 개념 학습';
  static const String practiceLabel = '과학 연습';
  static const String refundLabel = '과학 학습 별 3개 환급';

  /// 앱이 꺼져 환급을 못 받은 세션이 있으면 지금 돌려준다.
  Future<void> payPendingRefund(String topicId) async {
    final s = repo.session(topicId);
    if (s == null || !s.isSettled || s.refundPaid) return;
    final amount = s.outcome?.refundAmount ?? 0;
    // 먼저 지급 표시를 해 두어 두 번 돌려주는 일을 막는다.
    await repo.saveSession(s.copyWith(refundPaid: true));
    if (amount > 0) await refund(amount, refundLabel);
  }

  Future<ScienceStarEntryResult> enterConcept(String topicId) async {
    await payPendingRefund(topicId);
    final s = repo.session(topicId);
    if (s != null && s.phase == ScienceStarPhase.concept && s.conceptSpent > 0) {
      return ScienceStarEntryResult.resumed;
    }
    if (!await spend(conceptCost, conceptLabel)) {
      return ScienceStarEntryResult.insufficient;
    }
    await repo.clearConcept(topicId);
    await repo.saveSession(
      ScienceStarSession(
        topicId: topicId,
        phase: ScienceStarPhase.concept,
        conceptSpent: conceptCost,
        practiceSpent: 0,
        startedAtMs: _nowMs(),
      ),
    );
    return ScienceStarEntryResult.charged;
  }

  Future<ScienceStarEntryResult> enterPractice(String topicId) async {
    await payPendingRefund(topicId);
    if (!await spend(practiceCost, practiceLabel)) {
      return ScienceStarEntryResult.insufficient;
    }
    final s = repo.session(topicId);
    if (s != null && s.phase == ScienceStarPhase.concept && s.conceptSpent > 0) {
      await repo.saveSession(
        s.copyWith(phase: ScienceStarPhase.practice, practiceSpent: practiceCost),
      );
    } else {
      // 개념 없이 들어왔거나, 앞 연습이 정산 없이 끝난 경우: 앞 소모는 확정, 연습만 새로 센다.
      await repo.clearConcept(topicId);
      await repo.saveSession(
        ScienceStarSession(
          topicId: topicId,
          phase: ScienceStarPhase.practice,
          conceptSpent: 0,
          practiceSpent: practiceCost,
          startedAtMs: _nowMs(),
        ),
      );
    }
    return ScienceStarEntryResult.charged;
  }

  /// 개념 문제 하나의 결과를 남긴다(개념 단계가 열려 있을 때만, 첫 시도만).
  Future<void> recordConcept(String topicId, String itemId, bool correct) async {
    final s = repo.session(topicId);
    if (s == null || s.phase != ScienceStarPhase.concept) return;
    await repo.recordConcept(topicId, itemId, correct, nowMs: _nowMs());
  }

  /// 마지막 연습 문제를 확인한 뒤 한 번 정산한다.
  /// 정산할 수 있는 세션이 없으면 null. 이미 정산된 세션이면 앞의 결과를 그대로 돌려준다.
  Future<ScienceStarOutcome?> settle(
    String topicId, {
    required Iterable<String> conceptIds,
    required int practiceCorrect,
    required int practiceTotal,
  }) async {
    final s = repo.session(topicId);
    if (s == null) return null;
    if (s.isSettled) {
      await payPendingRefund(topicId);
      return s.outcome;
    }
    if (s.phase != ScienceStarPhase.practice || s.practiceSpent <= 0) return null;
    final outcome = ScienceStarOutcome.compute(
      conceptIds: conceptIds,
      conceptResults: repo.conceptResults(topicId),
      conceptSpent: s.conceptSpent,
      practiceCorrect: practiceCorrect,
      practiceTotal: practiceTotal,
      practiceSpent: s.practiceSpent,
    );
    // 정산 표시를 먼저 저장해 두 번 환급을 막는다. 지급이 끝나면 paid로 바꾼다.
    await repo.saveSession(
      s.copyWith(
        phase: ScienceStarPhase.settled,
        outcome: outcome,
        refundPaid: outcome.refundAmount == 0,
      ),
    );
    if (outcome.refundAmount > 0) {
      await refund(outcome.refundAmount, refundLabel);
      final saved = repo.session(topicId);
      if (saved != null) await repo.saveSession(saved.copyWith(refundPaid: true));
    }
    return outcome;
  }
}
