import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

class IntermediateStep {
  const IntermediateStep({
    required this.stepIndex,
    required this.label,
    required this.expectedAnswer,
  });

  final int stepIndex;
  final String label;
  final String expectedAnswer;
}

class MathProblem {
  const MathProblem({
    required this.question,
    required this.answer,
    required this.explanation,
    this.hint,
    this.intermediateSteps = const [],
    this.symbols = const [],
    this.horizontalLayout = false,
    this.answerPrefix,
    this.functionExtras,
  });

  final String question;
  final String answer;
  final String explanation;
  final String? hint;
  final List<IntermediateStep> intermediateSteps;
  final List<String> symbols;
  final bool horizontalLayout;
  final String? answerPrefix;
  final FunctionProblemExtras? functionExtras;

  bool get hasIntermediateHelper => intermediateSteps.isNotEmpty;
  bool get isFunctionQuiz => functionExtras != null;
}

class ProblemAttempt {
  const ProblemAttempt({
    required this.problemIndex,
    required this.problem,
    required this.userAnswer,
    required this.isCorrect,
    required this.elapsedMs,
  });

  final int problemIndex;
  final MathProblem problem;
  final String userAnswer;
  final bool isCorrect;
  final int elapsedMs;

  String get question => problem.question;
  String get expectedAnswer => problem.answer;
  String get explanation => problem.explanation;
}

class QuizSessionResult {
  const QuizSessionResult({
    required this.levelId,
    required this.levelTitle,
    required this.totalCount,
    required this.correctCount,
    required this.attempts,
    required this.grade,
    required this.timeScore,
    required this.accuracyScore,
    required this.totalScore,
    required this.totalElapsedMs,
    required this.averageMsPerQuestion,
  });

  final String levelId;
  final String levelTitle;
  final int totalCount;
  final int correctCount;
  final List<ProblemAttempt> attempts;
  final MathGrade grade;
  final int timeScore;
  final int accuracyScore;
  final int totalScore;
  final int totalElapsedMs;
  final double averageMsPerQuestion;

  int get wrongCount => totalCount - correctCount;

  List<int> get wrongProblemNumbers => [
    for (final a in attempts)
      if (!a.isCorrect) a.problemIndex + 1,
  ];
}
