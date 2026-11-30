import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/level_grading_policy.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

enum SkillLevelKind { normal, exam, mock }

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
    this.highCourseScope,
    required this.sGradeSeconds,
    this.gradeStepSeconds = defaultGradeStepSeconds,
    this.lockGradeStepSeconds = false,
    this.hasIntermediateHelper = false,
    this.horizontalLayout = false,
    this.implemented = true,
    this.answerPrefix,
    this.answerSymbols = const [],
    this.isAdvanced = false,
    this.advancedOf,
    this.kind = SkillLevelKind.normal,

    /// 이차 이상 방정식이 핵심인 레벨 (S 40초·등급간격 30초 정책).
    this.usesQuadraticOrHigherEquation = false,

    /// 개념 문체를 다듬은 단원. 트리의 작은 점과 팝업 한 줄로만 표시한다.
    this.conceptRevised = false,
  }) : assert(isAdvanced == (advancedOf != null));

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

  /// 고등 과정 안에서의 학년 범위. 학교급 외 레벨에는 null이다.
  final HighCourseScope? highCourseScope;
  final double sGradeSeconds;
  final double gradeStepSeconds;

  /// true이면 [LevelGradingPolicy]가 자동 간격 대신 [gradeStepSeconds]를 그대로 씁니다.
  final bool lockGradeStepSeconds;
  final bool hasIntermediateHelper;
  final bool horizontalLayout;
  final bool implemented;
  final String? answerPrefix;
  final List<String> answerSymbols;

  /// 선택 심화 칸이면 true다. 기본 학습의 순차 해금에는 포함하지 않는다.
  final bool isAdvanced;

  /// 심화 칸이 이어지는 기본 칸의 ID. 기본 칸에서는 null이다.
  final String? advancedOf;

  /// 일반 학습·실전·모의평가를 구분한다.
  final SkillLevelKind kind;

  /// true이면 [LevelGradingPolicy]가 이차 이상 방정식 표준 시간(S 40·간격 30)을 적용.
  final bool usesQuadraticOrHigherEquation;

  /// true이면 스킬 트리 칸과 단원 팝업에 [ConceptRevisedMark]가 나타난다.
  final bool conceptRevised;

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

/// 초등 수와 연산 칸이면 레벨 번호 아래에 학습 이름을 둔다.
bool skillTreeLearningName(SkillLevelDefinition level) =>
    level.gradeBand == GradeBand.elementary &&
    level.tab == MathSkillTab.numbersAndExpressions;

/// 스킬 트리 칸의 아래 줄.
///
/// 초등 수와 연산은 제목의 마지막 줄을 학습 이름으로 쓴다.
/// `Lv 덧셈\n한자리 덧셈`이면 칸에는 `한자리 덧셈`이 나온다.
String skillTreeLearningSubtitle(
  SkillLevelDefinition level,
  String localeCode,
) {
  final title = level.titleForLocale(localeCode).trim();
  if (!skillTreeLearningName(level)) return title;
  final lines = [
    for (final line in title.split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];
  if (lines.length >= 2) return lines.last;
  return title;
}

String formatGradingSeconds(double seconds) {
  if (seconds == seconds.roundToDouble()) {
    return seconds.toInt().toString();
  }
  return seconds.toStringAsFixed(1);
}

/// 시작할 때 소모한 별은 A·S 등급에서만 돌려준다.
/// 100% 정답으로 보장된 B등급은 다음 경로는 열지만 별은 환급하지 않는다.
bool mathGradeRefundsStar(MathGrade grade) =>
    grade == MathGrade.s || grade == MathGrade.a;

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
      timeGradeIndex =
          ((adjustedAverageSeconds - sGradeSeconds) / gradeStepSeconds).ceil();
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

  /// 모든 문항을 맞힌 학습은 풀이 시간이 길더라도 B등급 아래로 내리지 않는다.
  /// 점수는 실제 시간·정답률 점수를 유지하고, 등급만 학습 통과 기준을 보장한다.
  static MathGrade applyPerfectAccuracyFloor({
    required MathGrade grade,
    required int correctCount,
    required int totalCount,
  }) {
    if (totalCount > 0 && correctCount == totalCount && grade == MathGrade.c) {
      return MathGrade.b;
    }
    return grade;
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
    final finalGrade = applyPerfectAccuracyFloor(
      grade: gradeFromTotalScore(totalScore),
      correctCount: correct,
      totalCount: attempts.length,
    );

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
