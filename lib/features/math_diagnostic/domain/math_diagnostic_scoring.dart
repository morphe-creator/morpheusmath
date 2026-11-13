import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_axis.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_models.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';

/// 한 축의 이해 점수. [missing]이면 범위에 단원이 없고, [insufficient]이면 문항이 4개 미만.
class MathDiagnosticAxisScore {
  const MathDiagnosticAxisScore({
    required this.axis,
    required this.count,
    this.score,
    this.missing = false,
    this.insufficient = false,
  });

  final MathDiagnosticAxis axis;
  final double? score;
  final int count;
  final bool missing;
  final bool insufficient;

  bool get reliable => !missing && !insufficient && score != null;

  String get labelKo {
    if (missing) return '범위에 없음';
    if (insufficient) return '측정 부족';
    return understandingLabel(score ?? 0);
  }
}

class MathDiagnosticSpeedScore {
  const MathDiagnosticSpeedScore({
    required this.score,
    required this.count,
    required this.averageSeconds,
    required this.medianSeconds,
    required this.inTimeCount,
  });

  final double score;
  final int count;
  final double averageSeconds;
  final double medianSeconds;
  final int inTimeCount;
}

class MathDiagnosticWeakUnit {
  const MathDiagnosticWeakUnit({
    required this.levelId,
    required this.axis,
    required this.tab,
    required this.laneTitle,
    required this.accuracy,
    required this.wrongCount,
    required this.axisScore,
  });

  final String levelId;
  final MathDiagnosticAxis axis;
  final CurriculumProgressTab tab;
  final String laneTitle;
  final double accuracy;
  final int wrongCount;
  final double axisScore;
}

class MathDiagnosticScorecard {
  const MathDiagnosticScorecard({
    required this.axisScores,
    required this.weakUnits,
    required this.overallScore,
    this.speed,
  });

  final Map<MathDiagnosticAxis, MathDiagnosticAxisScore> axisScores;
  final MathDiagnosticSpeedScore? speed;
  final List<MathDiagnosticWeakUnit> weakUnits;
  final double overallScore;
}

class MathDiagnosticSpeedThresholds {
  const MathDiagnosticSpeedThresholds({
    required this.sSeconds,
    required this.cSeconds,
    required this.aSeconds,
  });

  final double sSeconds;
  final double cSeconds;
  final double aSeconds;

  factory MathDiagnosticSpeedThresholds.fromLevel(SkillLevelDefinition level) {
    return MathDiagnosticSpeedThresholds(
      sSeconds: level.effectiveSGradeSeconds,
      cSeconds: level.cGradeThreshold,
      aSeconds: level.aGradeThreshold,
    );
  }
}

/// 정답이고 S초 이내면 1, C초 이상이면 0, 사이는 선형. 오답은 0.
double speedFactor({
  required bool correct,
  required double elapsedSeconds,
  required double sSeconds,
  required double cSeconds,
}) {
  if (!correct) return 0;
  if (elapsedSeconds <= sSeconds) return 1;
  if (elapsedSeconds >= cSeconds || cSeconds <= sSeconds) return 0;
  return ((cSeconds - elapsedSeconds) / (cSeconds - sSeconds)).clamp(0.0, 1.0);
}

MathDiagnosticAxisScore scoreUnderstandingAxis({
  required MathDiagnosticAxis axis,
  required List<MathDiagnosticItemResult> items,
  bool presentInRange = true,
}) {
  if (!presentInRange) {
    return MathDiagnosticAxisScore(axis: axis, count: 0, missing: true);
  }
  final mine = items.where((e) => e.axis == axis && !e.speedBlock).toList();
  if (mine.isEmpty) {
    return MathDiagnosticAxisScore(axis: axis, count: 0, insufficient: true);
  }
  var nume = 0.0;
  var deno = 0.0;
  for (final item in mine) {
    final w = difficultyWeight(item.difficulty);
    deno += w;
    if (item.correct) nume += w;
  }
  final score = deno == 0 ? 0.0 : 100 * nume / deno;
  return MathDiagnosticAxisScore(
    axis: axis,
    score: score,
    count: mine.length,
    insufficient: mine.length < 4,
  );
}

MathDiagnosticSpeedScore? scoreSpeedBlock({
  required List<MathDiagnosticItemResult> items,
  required MathDiagnosticSpeedThresholds Function(String levelId) thresholdsFor,
}) {
  final speedItems = items.where((e) => e.speedBlock).toList();
  if (speedItems.isEmpty) return null;
  final factors = <double>[];
  final times = <double>[];
  var inTime = 0;
  for (final item in speedItems) {
    final th = thresholdsFor(item.levelId);
    final t = item.elapsedMs / 1000.0;
    times.add(t);
    factors.add(
      speedFactor(
        correct: item.correct,
        elapsedSeconds: t,
        sSeconds: th.sSeconds,
        cSeconds: th.cSeconds,
      ),
    );
    if (item.correct && t <= th.aSeconds) inTime += 1;
  }
  final sorted = [...times]..sort();
  final mid = sorted.length ~/ 2;
  final median = sorted.length.isOdd
      ? sorted[mid]
      : (sorted[mid - 1] + sorted[mid]) / 2;
  final avg = times.reduce((a, b) => a + b) / times.length;
  final score = 100 * factors.reduce((a, b) => a + b) / factors.length;
  return MathDiagnosticSpeedScore(
    score: score,
    count: speedItems.length,
    averageSeconds: avg,
    medianSeconds: median,
    inTimeCount: inTime,
  );
}

/// 단원 정답률 50% 미만, 또는 낮음 축에서 오답이 있는 단원.
List<MathDiagnosticWeakUnit> findWeakUnits({
  required List<MathDiagnosticItemResult> items,
  required Map<MathDiagnosticAxis, MathDiagnosticAxisScore> axisScores,
  int limit = 8,
}) {
  final byUnit = <String, List<MathDiagnosticItemResult>>{};
  for (final item in items) {
    if (item.speedBlock) continue;
    byUnit.putIfAbsent(item.levelId, () => []).add(item);
  }
  final weak = <MathDiagnosticWeakUnit>[];
  for (final entry in byUnit.entries) {
    final group = entry.value;
    final correct = group.where((e) => e.correct).length;
    final accuracy = group.isEmpty ? 0.0 : correct / group.length;
    final first = group.first;
    final axisScore = axisScores[first.axis];
    final lowAxis = axisScore != null &&
        axisScore.reliable &&
        (axisScore.score ?? 100) < 50;
    final wrong = group.length - correct;
    if (accuracy >= 0.5 && !(lowAxis && wrong >= 1)) continue;
    weak.add(
      MathDiagnosticWeakUnit(
        levelId: entry.key,
        axis: first.axis,
        tab: first.tab,
        laneTitle: first.laneTitle,
        accuracy: accuracy,
        wrongCount: wrong,
        axisScore: axisScore?.score ?? 0,
      ),
    );
  }
  const tabOrder = CurriculumProgressTab.values;
  weak.sort((a, b) {
    final c = a.axisScore.compareTo(b.axisScore);
    if (c != 0) return c;
    final d = a.accuracy.compareTo(b.accuracy);
    if (d != 0) return d;
    return tabOrder.indexOf(a.tab).compareTo(tabOrder.indexOf(b.tab));
  });
  if (weak.length <= limit) return weak;
  return weak.take(limit).toList();
}

MathDiagnosticScorecard scoreDiagnostic({
  required List<MathDiagnosticItemResult> items,
  required Set<MathDiagnosticAxis> axesInRange,
  required MathDiagnosticSpeedThresholds Function(String levelId) thresholdsFor,
  int weakLimit = 8,
}) {
  final axes = <MathDiagnosticAxis, MathDiagnosticAxisScore>{};
  for (final axis in MathDiagnosticAxis.values) {
    if (axis == MathDiagnosticAxis.speed) continue;
    axes[axis] = scoreUnderstandingAxis(
      axis: axis,
      items: items,
      presentInRange: axesInRange.contains(axis),
    );
  }
  final speed = scoreSpeedBlock(items: items, thresholdsFor: thresholdsFor);
  final reliable = axes.values
      .where((s) => s.axis.isUnderstanding && s.reliable && s.score != null)
      .map((s) => s.score!)
      .toList();
  var overall = 0.0;
  var parts = 0;
  if (reliable.isNotEmpty) {
    overall += reliable.reduce((a, b) => a + b) / reliable.length;
    parts += 1;
  }
  if (speed != null) {
    overall += speed.score;
    parts += 1;
  }
  overall = parts == 0 ? 0 : overall / parts;
  return MathDiagnosticScorecard(
    axisScores: axes,
    speed: speed,
    weakUnits: findWeakUnits(
      items: items,
      axisScores: axes,
      limit: weakLimit,
    ),
    overallScore: overall,
  );
}

/// 저장용. 최근 5회, 새 결과가 맨 앞.
MathDiagnosticStore appendDiagnosticRun(
  MathDiagnosticStore store,
  MathDiagnosticRun run, {
  int keep = 5,
}) {
  final rest = store.runs.where((r) => r.id != run.id);
  return MathDiagnosticStore(
    runs: [run, ...rest].take(keep).toList(),
    plan: store.plan,
    hasUsedFreeDiagnostic: true,
  );
}
