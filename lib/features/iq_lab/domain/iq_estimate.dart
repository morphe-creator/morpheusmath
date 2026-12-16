import 'dart:math' as math;

import 'package:morpheusmath/features/iq_lab/domain/iq_item.dart';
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

  /// 공개 행렬추론 문항은행의 난도 범위를 참고해 만든 임시 단계 위치값.
  /// 실제 응답 자료가 쌓이면 문항별 a·b값으로 교체한다.
  static const levelDifficulty = <double>[
    0,
    -2.1,
    -1.5,
    -0.9,
    -0.3,
    0.3,
    0.9,
    1.5,
    2.1,
  ];

  static const discrimination = 1.25;
  static const guessing = 0.25;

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

  /// 4지선다 추측 확률을 포함한 3PL 형태의 사후최빈(MAP) 추정치.
  /// 미응답은 계산에서 제외한다.
  static int fromResponses(List<IqItem> items, List<int?> answers) {
    final count = math.min(items.length, answers.length);
    if (count == 0 || answers.take(count).every((answer) => answer == null)) {
      return baseIq;
    }

    var bestTheta = 0.0;
    var bestLogPosterior = double.negativeInfinity;
    for (var step = 0; step <= 600; step++) {
      final theta = -3.0 + step / 100;
      var logPosterior = -0.5 * theta * theta;
      for (var i = 0; i < count; i++) {
        final answer = answers[i];
        if (answer == null) continue;
        final item = items[i];
        final level = item.difficulty.clamp(1, 8).toInt();
        final withinLevel = item.complexity - (level - 1) * 20;
        final complexityShift = ((withinLevel.clamp(0, 19) - 9.5) / 47.5);
        final b = levelDifficulty[level] + complexityShift;
        final logistic = 1 / (1 + math.exp(-discrimination * (theta - b)));
        final probability = guessing + (1 - guessing) * logistic;
        final correct = answer == item.answerIndex;
        logPosterior += math.log(correct ? probability : 1 - probability);
      }
      if (logPosterior > bestLogPosterior) {
        bestLogPosterior = logPosterior;
        bestTheta = theta;
      }
    }
    return (mean + sd * bestTheta).round().clamp(minIq, maxIq).toInt();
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
