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

  /// 한 문항 생성기에 넘기는 값. 40문항 공식 세션은 단계가 1..5로 정해진다.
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
  }) : answers = answers ?? List<int?>.filled(items.length, null);

  final String id;
  final List<IqItem> items;
  final DateTime startedAt;
  final int? timeLimitSeconds;
  final List<int?> answers;
  DateTime? finishedAt;

  int get length => items.length;

  int get answeredCount => answers.where((a) => a != null).length;

  bool get isComplete =>
      items.isNotEmpty && answers.every((a) => a != null);

  void answer(int index, int choice) {
    answers[index] = choice;
  }

  IqResult toResult() {
    finishedAt ??= DateTime.now();
    var correct = 0;
    final byType = <String, IqTypeScore>{};
    final byLevel = <int, IqTypeScore>{};
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final picked = answers[i];
      final ok = picked != null && picked == item.answerIndex;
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
      reachedLevel: IqResult.computeReachedLevel(
        byLevel,
        levels: IqSessionPlan.levels,
        passThreshold: IqSessionPlan.passThreshold,
      ),
      iqEstimate: IqEstimate.fromLevelScores(byLevel),
    );
  }
}
