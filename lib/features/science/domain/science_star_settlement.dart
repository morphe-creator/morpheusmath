import 'package:morpheusmath/features/science/domain/science_accuracy_grading.dart';

/// 개념 문제 + 연습 문제를 합쳐 한 번에 매기는 별 정산 결과(순수 계산).
///
/// - 별은 합산 정답률(반올림 %)을 기존 연습 기준(90/80/70%)에 그대로 넣어 구한다.
/// - 별 3개이면 이번 세션에서 쓴 별(개념+연습) 전부를 돌려주고, 아니면 돌려주지 않는다.
/// - 개념 단계가 없는 세션(개념 소모 0)은 개념 문제를 세지 않는다.
/// - 개념 단계가 있었는데 기록이 없는 개념 문제는 틀린 것으로 센다.
class ScienceStarOutcome {
  const ScienceStarOutcome({
    required this.conceptTotal,
    required this.conceptCorrect,
    required this.practiceTotal,
    required this.practiceCorrect,
    required this.conceptSpent,
    required this.practiceSpent,
  });

  /// 개념 단계 없이(개념 소모 0) 연습만 한 세션인지 확인할 때 쓴다.
  final int conceptTotal;
  final int conceptCorrect;
  final int practiceTotal;
  final int practiceCorrect;
  final int conceptSpent;
  final int practiceSpent;

  int get total => conceptTotal + practiceTotal;
  int get correct => conceptCorrect + practiceCorrect;
  int get wrongConcept => conceptTotal - conceptCorrect;
  int get wrongPractice => practiceTotal - practiceCorrect;
  int get wrong => wrongConcept + wrongPractice;

  /// 합산 정답률(반올림 %). 문항이 없으면 0.
  int get percent => total <= 0 ? 0 : ((correct / total) * 100).round();

  int get stars => total <= 0 ? 0 : ScienceAccuracyGrading.starsFromPercent(percent);

  int get spent => conceptSpent + practiceSpent;

  /// 별 3개일 때만 쓴 별 전부를 돌려준다.
  int get refundAmount => stars >= 3 ? spent : 0;

  bool get refunded => refundAmount > 0;

  /// 별 3개를 놓치지 않으려면 틀려도 되는 최대 개수(모두 푼 뒤 기준).
  static int allowedWrongForThreeStars(int total) {
    var best = 0;
    for (var w = 0; w <= total; w++) {
      final percent = total <= 0 ? 0 : (((total - w) / total) * 100).round();
      if (ScienceAccuracyGrading.starsFromPercent(percent) >= 3) best = w;
    }
    return best;
  }

  /// [conceptResults]: 개념 문제 id → 맞음. [conceptIds]: 세션의 개념 문제 id 전부.
  factory ScienceStarOutcome.compute({
    required Iterable<String> conceptIds,
    required Map<String, bool> conceptResults,
    required int conceptSpent,
    required int practiceCorrect,
    required int practiceTotal,
    required int practiceSpent,
  }) {
    final ids = conceptSpent > 0 ? conceptIds.toList() : const <String>[];
    final right = ids.where((id) => conceptResults[id] == true).length;
    return ScienceStarOutcome(
      conceptTotal: ids.length,
      conceptCorrect: right,
      practiceTotal: practiceTotal,
      practiceCorrect: practiceCorrect,
      conceptSpent: conceptSpent,
      practiceSpent: practiceSpent,
    );
  }

  /// 결과 화면의 「틀린 N개(개념 a · 연습 b)」 문구.
  String get wrongSummary {
    if (wrong == 0) return '틀린 문제 없음';
    if (conceptTotal == 0) return '틀린 $wrong개 (연습 $wrongPractice)';
    return '틀린 $wrong개 (개념 $wrongConcept · 연습 $wrongPractice)';
  }

  /// 환급 여부 문구.
  String get refundSummary {
    if (spent <= 0) return '이번에는 쓴 별이 없다';
    if (refunded) return '별 3개! 쓴 하늘별 $refundAmount개를 모두 돌려받았다';
    return '하늘별 $spent개는 돌려받지 못했다 (별 3개일 때만 돌려준다)';
  }

  Map<String, dynamic> toJson() => {
        'ct': conceptTotal,
        'cc': conceptCorrect,
        'pt': practiceTotal,
        'pc': practiceCorrect,
        'cs': conceptSpent,
        'ps': practiceSpent,
      };

  static ScienceStarOutcome? fromJson(dynamic v) {
    if (v is! Map) return null;
    int n(String k) => (v[k] as num?)?.toInt() ?? 0;
    return ScienceStarOutcome(
      conceptTotal: n('ct'),
      conceptCorrect: n('cc'),
      practiceTotal: n('pt'),
      practiceCorrect: n('pc'),
      conceptSpent: n('cs'),
      practiceSpent: n('ps'),
    );
  }
}
