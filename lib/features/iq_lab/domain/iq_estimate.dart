import 'package:morpheusmath/features/iq_lab/domain/iq_result.dart';

/// 연습용 추정 IQ. 표준화된 지능 검사가 아니다.
///
/// 성인용 척도(평균 100, 표준편차 15)를 참고하되 연령 규준은 쓰지 않는다.
/// 4지선다 우연(25%)을 넘긴 단계 점수만 반영하고, 고난도 단계에 더 큰 가중치를 둔다.
abstract final class IqEstimate {
  static const mean = 100;
  static const sd = 15;
  static const minIq = 55;
  static const maxIq = 145;

  /// 아무 단계도 우연을 넘기지 못했을 때의 기준점.
  static const baseIq = 76;

  /// 1..5단계 만점 가점. 합이 80이라 전부 맞히면 156 → 145로 자른다.
  static const levelCredits = <int>[0, 10, 13, 16, 19, 22];

  static const belowChancePenalty = 2;

  /// 해당 단계에서 우연(25%)을 넘긴 비율. 0..1.
  static double levelScore({required int correct, required int attempted}) {
    if (attempted <= 0) return 0;
    final chance = attempted / 4;
    final denom = attempted - chance;
    if (denom <= 0) return 0;
    final raw = (correct - chance) / denom;
    if (raw <= 0) return 0;
    if (raw >= 1) return 1;
    return raw;
  }

  static bool _belowChance({required int correct, required int attempted}) {
    if (attempted <= 0) return false;
    final cap = attempted >= 8 ? 1 : 0;
    return correct <= cap;
  }

  static int fromLevelScores(Map<int, IqTypeScore> byLevel, {int levels = 5}) {
    var total = baseIq.toDouble();
    var below = 0;
    for (var level = 1; level <= levels; level++) {
      final score = byLevel[level];
      if (score == null || score.attempted <= 0) continue;
      if (level < levelCredits.length) {
        total += levelCredits[level] *
            levelScore(correct: score.correct, attempted: score.attempted);
      }
      if (_belowChance(correct: score.correct, attempted: score.attempted)) {
        below++;
      }
    }
    total -= belowChancePenalty * below;
    final rounded = total.round();
    if (rounded < minIq) return minIq;
    if (rounded > maxIq) return maxIq;
    return rounded;
  }

  /// 보고·테스트용 시나리오. 단계마다 8문항이라고 본다.
  static int simulate(List<int> correctPerLevel) {
    final byLevel = <int, IqTypeScore>{
      for (var i = 0; i < correctPerLevel.length; i++)
        i + 1: IqTypeScore(attempted: 8, correct: correctPerLevel[i]),
    };
    return fromLevelScores(byLevel, levels: correctPerLevel.length);
  }
}
