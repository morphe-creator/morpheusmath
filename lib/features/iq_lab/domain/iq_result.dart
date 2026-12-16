/// 유형 또는 단계 연습 결과.
class IqTypeScore {
  const IqTypeScore({this.attempted = 0, this.correct = 0});

  final int attempted;
  final int correct;
}

class IqResult {
  const IqResult({
    required this.sessionId,
    required this.total,
    required this.correct,
    required this.byType,
    this.byLevel = const {},
    this.reachedLevel = 0,
    this.iqEstimate = 0,
    this.noteKo = defaultNoteKo,
  });

  static const defaultNoteKo =
      '추정 IQ는 문항 난이도를 반영한 연습용 참고값이에요. 표준화된 지능 점수가 아닙니다.';

  final String sessionId;
  final int total;
  final int correct;
  final Map<String, IqTypeScore> byType;
  final Map<int, IqTypeScore> byLevel;

  /// 진단 단계는 4/6 이상, 상급은 적응형 기준을 통과한 가장 높은 단계. 없으면 0.
  final int reachedLevel;

  /// 난이도 가중 연습용 추정 IQ. 공식 지능 점수가 아니다.
  final int iqEstimate;
  final String noteKo;

  Map<String, Object?> toJson() => {
    'sessionId': sessionId,
    'total': total,
    'correct': correct,
    'reachedLevel': reachedLevel,
    'iqEstimate': iqEstimate,
    'noteKo': noteKo,
    'byType': {
      for (final e in byType.entries)
        e.key: {'attempted': e.value.attempted, 'correct': e.value.correct},
    },
    'byLevel': {
      for (final e in byLevel.entries)
        '${e.key}': {'attempted': e.value.attempted, 'correct': e.value.correct},
    },
  };

  static int computeReachedLevel(
    Map<int, IqTypeScore> byLevel, {
    int levels = 5,
    int passThreshold = 4,
  }) {
    var reached = 0;
    for (var level = 1; level <= levels; level++) {
      final score = byLevel[level];
      if (score == null || score.correct < passThreshold) break;
      reached = level;
    }
    return reached;
  }
}
