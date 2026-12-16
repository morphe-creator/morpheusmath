import 'package:morpheusmath/features/iq_lab/domain/iq_item.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_plan.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_estimate.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_result.dart';

class IqSessionArgs {
  const IqSessionArgs({
    required this.seed,
    this.difficulty = 2,
    this.itemCount = IqSessionPlan.itemCount,
    this.timeLimitSeconds,
  });

  final int seed;

  /// 개별 생성기에 넘기는 호환용 값. 공식 세션은 적응형 계획을 따른다.
  final int difficulty;
  final int itemCount;

  /// null 이거나 0 이하면 시간 제한 없음.
  final int? timeLimitSeconds;

  bool get hasTimeLimit =>
      timeLimitSeconds != null && timeLimitSeconds! > 0;

  factory IqSessionArgs.fresh({int? timeLimitSeconds}) {
    return IqSessionArgs(
      seed: DateTime.now().microsecondsSinceEpoch,
      timeLimitSeconds: timeLimitSeconds,
    );
  }
}

class IqSession {
  IqSession({
    required this.id,
    required this.items,
    required this.startedAt,
    this.timeLimitSeconds,
    List<int?>? answers,
  }) : answers = answers ?? List<int?>.filled(items.length, null, growable: true);

  final String id;
  final List<IqItem> items;
  final DateTime startedAt;
  final int? timeLimitSeconds;
  final List<int?> answers;
  DateTime? finishedAt;
  int routedLevel = 0;
  bool challengeAdded = false;

  int get length => items.length;

  int get answeredCount => answers.where((a) => a != null).length;

  bool get isComplete =>
      items.isNotEmpty && answers.every((a) => a != null);

  void answer(int index, int choice) {
    answers[index] = choice;
  }

  void appendItems(List<IqItem> next) {
    items.addAll(next);
    answers.addAll(List<int?>.filled(next.length, null));
  }

  int correctInRange(int start, int end) {
    var correct = 0;
    final limit = end.clamp(0, items.length).toInt();
    for (var i = start.clamp(0, limit).toInt(); i < limit; i++) {
      if (answers[i] == items[i].answerIndex) correct++;
    }
    return correct;
  }

  int get diagnosticCorrect => correctInRange(0, IqSessionPlan.diagnosticItemCount);

  int get diagnosticHardTailCorrect => correctInRange(18, IqSessionPlan.diagnosticItemCount);

  int get advancedCorrect => correctInRange(
    IqSessionPlan.diagnosticItemCount,
    IqSessionPlan.diagnosticItemCount + IqSessionPlan.advancedItemCount,
  );

  IqResult toResult() {
    finishedAt ??= DateTime.now();
    var correct = 0;
    final byType = <String, IqTypeScore>{};
    final byLevel = <int, IqTypeScore>{};
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final picked = answers[i];
      if (picked == null) continue;
      final ok = picked == item.answerIndex;
      if (ok) correct++;
      final prevType = byType[item.typeId] ?? const IqTypeScore();
      byType[item.typeId] = IqTypeScore(
        attempted: prevType.attempted + 1,
        correct: prevType.correct + (ok ? 1 : 0),
      );
      final level = item.difficulty;
      final prevLevel = byLevel[level] ?? const IqTypeScore();
      byLevel[level] = IqTypeScore(
        attempted: prevLevel.attempted + 1,
        correct: prevLevel.correct + (ok ? 1 : 0),
      );
    }
    return IqResult(
      sessionId: id,
      total: items.length,
      correct: correct,
      byType: byType,
      byLevel: byLevel,
      reachedLevel: _reachedLevel(byLevel),
      iqEstimate: IqEstimate.fromResponses(items, answers),
    );
  }

  int _reachedLevel(Map<int, IqTypeScore> byLevel) {
    var reached = IqResult.computeReachedLevel(
      byLevel,
      levels: IqSessionPlan.diagnosticLevels,
      passThreshold: IqSessionPlan.passThreshold,
    );
    if (routedLevel == 0) return reached;
    final upper = byLevel[routedLevel];
    if (upper == null) return reached;
    if (upper.correct <= 7) return routedLevel - 1;
    reached = routedLevel;
    final challenge = byLevel[routedLevel + 1];
    if (challenge != null && challenge.correct >= 4) reached = routedLevel + 1;
    return reached.clamp(0, IqSessionPlan.levels).toInt();
  }
}
