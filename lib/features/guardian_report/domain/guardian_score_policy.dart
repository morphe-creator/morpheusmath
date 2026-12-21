/// 보호자 리포트 점수 산정 기준(2026-12-21 개편).
///
/// - 과목별 진도율과 함께, 학습 단원이 [minUnitsForAccuracy]개 이상일 때만
///   평균 정답률을 확정 수치로 보여 준다.
/// - S등급(90점 이상) 단원은 반복 학습 횟수에 따라 차등 반영한다.
///   반복 횟수를 알 수 없으면 1회 기준으로 보수적으로 처리한다.
/// - 종합 완성도 = 진도율 × 반복 보정 평균 정답률 ÷ 100.
///
/// 수치는 이 파일 한곳에서만 조정한다.
abstract final class GuardianScorePolicy {
  /// 평균 정답률을 확정하기 위한 최소 학습 단원 수.
  static const int minUnitsForAccuracy = 5;

  /// 이 점수 이상이면 S등급 단원으로 본다.
  static const double sGradeThreshold = 90.0;

  /// S등급 단원 반복 1회(또는 반복 횟수 미상)일 때 반영 비율.
  static const double sRepeatOnceFactor = 0.90;

  /// S등급 단원 반복 2회일 때 반영 비율.
  static const double sRepeatTwiceFactor = 0.95;

  /// S등급 단원 반복 3회 이상일 때 반영 비율.
  static const double sRepeatThreeOrMoreFactor = 1.00;

  static bool isSGrade(double scorePercent) => scorePercent >= sGradeThreshold;

  /// 반복 횟수에 따른 S등급 반영 비율. null(미상)은 1회로 본다.
  static double sRepeatFactor(int? repeatCount) {
    final n = repeatCount ?? 1;
    if (n >= 3) return sRepeatThreeOrMoreFactor;
    if (n == 2) return sRepeatTwiceFactor;
    return sRepeatOnceFactor;
  }

  /// 단원 점수 1개를 반복 보정한다. S등급이 아니면 그대로 둔다.
  static double adjustUnitScore(double scorePercent, {int? repeatCount}) {
    final s = scorePercent.clamp(0.0, 100.0);
    if (!isSGrade(s)) return s;
    return (s * sRepeatFactor(repeatCount)).clamp(0.0, 100.0);
  }

  /// 단원별 점수를 반복 보정해 평균한다. 기록이 없으면 0.
  static double adjustedAverage(
    Iterable<double> unitScores, {
    int? Function(int index)? repeatCountAt,
  }) {
    var sum = 0.0;
    var n = 0;
    for (final s in unitScores) {
      sum += adjustUnitScore(s, repeatCount: repeatCountAt?.call(n));
      n++;
    }
    if (n == 0) return 0.0;
    return (sum / n).clamp(0.0, 100.0);
  }

  /// 단원별 점수를 모를 때(원격 평균만 있을 때) 쓰는 보수적 보정.
  /// 평균이 S등급 수준이면 1회 기준 비율을 적용한다.
  static double adjustAverageOnly(double avgScore) => adjustUnitScore(avgScore);

  /// 종합 완성도 = 진도율 × 반복 보정 평균 정답률 ÷ 100.
  static double completionPercent(
    double progressPercent,
    double adjustedAccuracyPercent,
  ) =>
      (progressPercent.clamp(0.0, 100.0) *
              adjustedAccuracyPercent.clamp(0.0, 100.0) /
              100.0)
          .clamp(0.0, 100.0);

  static bool accuracyConfirmed(int studiedUnits) =>
      studiedUnits >= minUnitsForAccuracy;

  /// 평균 정답률 표시 문구.
  static String accuracyLabelKo(int studiedUnits, double adjustedAccuracy) {
    if (studiedUnits <= 0) return '측정 전';
    if (!accuracyConfirmed(studiedUnits)) {
      return '측정 중 ($studiedUnits/$minUnitsForAccuracy단원)';
    }
    return '${adjustedAccuracy.round()}%';
  }
}

/// 맞춤 추천 숙제 후보 한 단원(실제 저장된 기록에서만 만든다).
class GuardianRecommendInput {
  const GuardianRecommendInput({
    required this.subjectId,
    required this.unitId,
    required this.titleKo,
    required this.scorePercent,
    this.repeatCount,
    this.avgSeconds,
  });

  final String subjectId;
  final String unitId;
  final String titleKo;

  /// 단원 점수(0~100). 오답률 = 100 - 점수.
  final double scorePercent;

  /// 반복 학습 횟수. 기록이 없으면 null(측정 전).
  final int? repeatCount;

  /// 평균 풀이·진행 시간(초). 기록이 없으면 null.
  final double? avgSeconds;
}

/// 가중치 추천 결과.
class GuardianRecommendResult {
  const GuardianRecommendResult({
    required this.input,
    required this.rank,
    required this.score,
    required this.tagsKo,
  });

  final GuardianRecommendInput input;
  final int rank;

  /// 0~100 추천 점수.
  final double score;
  final List<String> tagsKo;
}

/// 가중치 기반 학습 추천 순위(순수 함수).
abstract final class GuardianRecommendPolicy {
  static const double wrongRateWeight = 0.50;
  static const double repeatWeight = 0.30;
  static const double speedWeight = 0.20;

  /// 이 횟수 이상 반복하면 반복 지표를 최대(100)로 본다.
  static const int repeatFullCount = 4;

  /// 평균 대비 이 비율 이상 느리면 속도 지표를 최대(100)로 본다.
  static const double slowFullRatio = 2.0;

  static double wrongRateComponent(double scorePercent) =>
      (100.0 - scorePercent.clamp(0.0, 100.0)).clamp(0.0, 100.0);

  /// 1회(또는 기록 없음)=0, [repeatFullCount]회 이상=100.
  static double repeatComponent(int? repeatCount) {
    if (repeatCount == null || repeatCount <= 1) return 0.0;
    return ((repeatCount - 1) / (repeatFullCount - 1) * 100.0)
        .clamp(0.0, 100.0);
  }

  /// 평균보다 빠른 단원은 0, 평균의 [slowFullRatio]배 이상 느리면 100.
  static double speedComponent(double? avgSeconds, double? baselineSeconds) {
    if (avgSeconds == null ||
        baselineSeconds == null ||
        baselineSeconds <= 0 ||
        avgSeconds <= baselineSeconds) {
      return 0.0;
    }
    final ratio = avgSeconds / baselineSeconds;
    return ((ratio - 1.0) / (slowFullRatio - 1.0) * 100.0).clamp(0.0, 100.0);
  }

  /// 추천 점수. 측정되지 않은 지표(반복·속도)는 빼고 남은 가중치로 정규화한다.
  static double recommendScore(
    GuardianRecommendInput input, {
    double? baselineSeconds,
  }) {
    var weighted = wrongRateComponent(input.scorePercent) * wrongRateWeight;
    var weights = wrongRateWeight;
    if (input.repeatCount != null) {
      weighted += repeatComponent(input.repeatCount) * repeatWeight;
      weights += repeatWeight;
    }
    if (input.avgSeconds != null &&
        baselineSeconds != null &&
        baselineSeconds > 0) {
      weighted +=
          speedComponent(input.avgSeconds, baselineSeconds) * speedWeight;
      weights += speedWeight;
    }
    return (weighted / weights).clamp(0.0, 100.0);
  }

  static List<String> reasonTags(
    GuardianRecommendInput input, {
    double? baselineSeconds,
  }) {
    final tags = <String>[];
    final wrong = wrongRateComponent(input.scorePercent);
    if (wrong >= 30) {
      tags.add('오답률 높음');
    } else if (wrong >= 15) {
      tags.add('오답 있음');
    }
    final rep = input.repeatCount;
    if (rep != null && rep >= 2) tags.add('$rep회 반복');
    if (input.avgSeconds != null &&
        baselineSeconds != null &&
        baselineSeconds > 0 &&
        input.avgSeconds! > baselineSeconds * 1.2) {
      tags.add('풀이 느림');
    }
    if (tags.isEmpty) tags.add('복습 권장');
    return tags;
  }

  /// 추천 점수 내림차순(동점이면 오답률 높은 순)으로 순위를 매긴다.
  static List<GuardianRecommendResult> rank(
    List<GuardianRecommendInput> inputs, {
    double? baselineSeconds,
    int limit = 8,
  }) {
    final scored = [
      for (final i in inputs)
        (
          input: i,
          score: recommendScore(i, baselineSeconds: baselineSeconds),
        ),
    ]..sort((a, b) {
        final c = b.score.compareTo(a.score);
        if (c != 0) return c;
        return a.input.scorePercent.compareTo(b.input.scorePercent);
      });
    final out = <GuardianRecommendResult>[];
    for (var i = 0; i < scored.length && i < limit; i++) {
      out.add(GuardianRecommendResult(
        input: scored[i].input,
        rank: i + 1,
        score: scored[i].score,
        tagsKo: reasonTags(scored[i].input, baselineSeconds: baselineSeconds),
      ));
    }
    return out;
  }
}
