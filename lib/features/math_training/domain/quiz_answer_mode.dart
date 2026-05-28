import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/xy_pair_answer.dart';

/// 객관식 보기 개수 (null이면 숫자 키패드)
int? multipleChoiceOptionCount(MathProblem problem) {
  final parsed = int.tryParse(problem.answer.trim());
  if (parsed == null || parsed < 1) return null;

  final kind = problem.functionExtras?.kind;
  if (kind == FunctionQuizKind.linearIdentify) return 4;
  if (kind == FunctionQuizKind.linearFromTwoPoints) return 5;
  if (kind == FunctionQuizKind.slopeRank) return null;

  final q = problem.question;
  if (q.contains('(1:선분') && q.contains('3:직선')) return 3;
  if (q.contains('(답: 번호 1~4)') || q.contains('(답:번호 1~4)')) {
    return 4;
  }
  if (q.contains('(답: 번호만 1~4)')) return 4;
  if (q.contains('(답: 번호만, 예:')) return 5;
  return null;
}

bool isSingleInterceptSequential(MathProblem problem) {
  final kind = problem.functionExtras?.kind;
  return kind == FunctionQuizKind.lineInterceptSingle ||
      kind == FunctionQuizKind.interceptFromEquation;
}

bool isDualInterceptSequential(MathProblem problem) => false;

bool isXYPairSequential(MathProblem problem, String levelId) =>
    needsXYPairSequentialInput(levelId, problem.answer);

bool usesXYPairSequentialInput(MathProblem problem, String levelId) =>
    isXYPairSequential(problem, levelId);

bool isLinearEquationSequential(MathProblem problem) {
  final kind = problem.functionExtras?.kind;
  return kind == FunctionQuizKind.linearFromIntercepts;
}

bool usesInterceptSequentialInput(MathProblem problem) =>
    isSingleInterceptSequential(problem);
