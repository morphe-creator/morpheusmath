import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/level_grading_policy.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

class SkillLevelDefinition {
  const SkillLevelDefinition({
    required this.id,
    required this.tab,
    required this.category,
    required this.levelNumber,
    required this.titleKo,
    required this.titleEn,
    this.titleJa,
    this.titleZh,
    required this.gradeBand,
    required this.sGradeSeconds,
    this.gradeStepSeconds = defaultGradeStepSeconds,
    this.hasIntermediateHelper = false,
    this.horizontalLayout = false,
    this.implemented = true,
    this.answerPrefix,
    this.answerSymbols = const [],
  });

  /// 자동 등급 간격을 쓸 때의 기본값 ([LevelGradingPolicy]가 덮어씀)
  static const defaultGradeStepSeconds = 1.0;

  final String id;
  final MathSkillTab tab;
  final OperationCategory category;
  final int levelNumber;
  final String titleKo;
  final String titleEn;
  final String? titleJa;
  final String? titleZh;
  final GradeBand gradeBand;
  final double sGradeSeconds;
  final double gradeStepSeconds;
  final bool hasIntermediateHelper;
  final bool horizontalLayout;
  final bool implemented;
  final String? answerPrefix;
  final List<String> answerSymbols;

  /// 채점·UI에 사용하는 S등급 기준(초/문항)
  double get effectiveSGradeSeconds =>
      LevelGradingPolicy.effectiveSGradeSeconds(this);

  /// 채점·UI에 사용하는 등급 간 시간격차(초)
  double get effectiveGradeStepSeconds =>
      LevelGradingPolicy.effectiveGradeStepSeconds(this);

  double get aGradeThreshold =>
      effectiveSGradeSeconds + effectiveGradeStepSeconds;

  double get cGradeThreshold =>
      effectiveSGradeSeconds + effectiveGradeStepSeconds * 2;

  String titleForLocale(String localeCode) => switch (localeCode) {
    'ko' => titleKo,
    'ja' => titleJa ?? titleEn,
    'zh' => titleZh ?? titleEn,
    _ => titleEn,
  };
}

String formatGradingSeconds(double seconds) {
  if (seconds == seconds.roundToDouble()) {
    return seconds.toInt().toString();
  }
  return seconds.toStringAsFixed(1);
}

class GradingCalculator {
  static const maxTimeScore = 50;
  static const maxAccuracyScore = 50;
  static const maxTotalScore = maxTimeScore + maxAccuracyScore;

  static int timeScoreFromAdjustedAverage({
    required double adjustedAverageSeconds,
    required double sGradeSeconds,
    required double gradeStepSeconds,
  }) {
    var timeGradeIndex = 0;
    if (adjustedAverageSeconds > sGradeSeconds) {
      timeGradeIndex = ((adjustedAverageSeconds - sGradeSeconds) / gradeStepSeconds)
          .ceil();
    }
    timeGradeIndex = timeGradeIndex.clamp(0, 3);
    return maxTimeScore - timeGradeIndex * 10;
  }

  static int accuracyScoreFromCorrect({
    required int correctCount,
    required int totalCount,
  }) {
    if (totalCount == 0) return 0;
    return ((correctCount / totalCount) * maxAccuracyScore).round().clamp(
      0,
      maxAccuracyScore,
    );
  }

  static MathGrade gradeFromTotalScore(int totalScore) {
    if (totalScore >= maxTotalScore) return MathGrade.s;
    if (totalScore >= 90) return MathGrade.a;
    if (totalScore >= 80) return MathGrade.b;
    return MathGrade.c;
  }

  static MathGrade gradeFromAverage({
    required double sGradeSeconds,
    required double gradeStepSeconds,
    required double averageSeconds,
    required int wrongCount,
  }) {
    final cThreshold = sGradeSeconds + gradeStepSeconds * 2;
    final adjusted = averageSeconds + wrongCount * cThreshold;
    final timeScore = timeScoreFromAdjustedAverage(
      adjustedAverageSeconds: adjusted,
      sGradeSeconds: sGradeSeconds,
      gradeStepSeconds: gradeStepSeconds,
    );
    final problemCount = wrongCount > 0 ? wrongCount : 1;
    final accuracyScore = accuracyScoreFromCorrect(
      correctCount: problemCount - wrongCount,
      totalCount: problemCount,
    );
    return gradeFromTotalScore(timeScore + accuracyScore);
  }

  static double adjustedAverageSeconds({
    required double totalElapsedSeconds,
    required int problemCount,
    required double sGradeSeconds,
    required double gradeStepSeconds,
    required int wrongCount,
  }) {
    var average = totalElapsedSeconds / problemCount;
    final cThreshold = sGradeSeconds + gradeStepSeconds * 2;
    average += wrongCount * cThreshold;
    return average;
  }

  static QuizSessionResult buildResult({
    required SkillLevelDefinition level,
    required List<ProblemAttempt> attempts,
    String localeCode = 'en',
  }) {
    final totalMs = attempts.fold<int>(0, (sum, a) => sum + a.elapsedMs);
    final totalSeconds = totalMs / 1000;
    final correct = attempts.where((a) => a.isCorrect).length;
    final wrong = attempts.length - correct;
    final adjustedAverage = adjustedAverageSeconds(
      totalElapsedSeconds: totalSeconds,
      problemCount: attempts.length,
      sGradeSeconds: level.effectiveSGradeSeconds,
      gradeStepSeconds: level.effectiveGradeStepSeconds,
      wrongCount: wrong,
    );

    final timeScore = timeScoreFromAdjustedAverage(
      adjustedAverageSeconds: adjustedAverage,
      sGradeSeconds: level.effectiveSGradeSeconds,
      gradeStepSeconds: level.effectiveGradeStepSeconds,
    );
    final accuracyScore = accuracyScoreFromCorrect(
      correctCount: correct,
      totalCount: attempts.length,
    );
    final totalScore = timeScore + accuracyScore;
    final finalGrade = gradeFromTotalScore(totalScore);

    return QuizSessionResult(
      levelId: level.id,
      levelTitle: level.titleForLocale(localeCode),
      totalCount: attempts.length,
      correctCount: correct,
      attempts: attempts,
      grade: finalGrade,
      timeScore: timeScore,
      accuracyScore: accuracyScore,
      totalScore: totalScore,
      totalElapsedMs: totalMs,
      averageMsPerQuestion: totalMs / attempts.length,
    );
  }
}
