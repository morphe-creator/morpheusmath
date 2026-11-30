import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/xy_pair_answer.dart';

/// 객관식 보기 개수 (null이면 숫자 키패드)
int? multipleChoiceOptionCount(MathProblem problem) {
  final parsed = int.tryParse(problem.answer.trim());
  if (parsed == null || parsed < 1) return null;

  final kind = problem.functionExtras?.kind;
  if (kind == FunctionQuizKind.linearIdentify) return 4;
  // 기울기 순위: 왼쪽 전용 보기 패널 (graphLines). 번호 보기 줄 형식과 다름.
  if (kind == FunctionQuizKind.slopeRank) return null;

  final q = problem.question;
  if (q.contains('(1:선분') && q.contains('3:직선')) return 3;
  bool hasNumberedOptions(int count) {
    for (var i = 1; i <= count; i++) {
      if (!RegExp('(^|\\n)$i\\.').hasMatch(q)) return false;
    }
    return true;
  }

  for (final count in const [5, 4, 3, 2]) {
    if (q.contains('1~$count') && hasNumberedOptions(count)) {
      return count;
    }
  }
  for (final count in const [5, 4, 3, 2]) {
    if (parsed <= count && hasNumberedOptions(count)) {
      return count;
    }
  }
  if (q.contains('(답: 번호만 1~5)')) return 5;
  if (q.contains('(답: 번호만 1~4)')) return 4;
  if (q.contains('(답: 번호만, 예:')) return 5;
  return null;
}

/// 객관식·OX·전용 보기 UI: 오른쪽 칠판에서 필기/키패드 탭을 숨긴다.
///
/// - 정답은 왼쪽 보기 버튼(또는 O/X)으로만 고름
/// - 오른쪽은 **참고 그래프/도형**(있으면) + **연습장**만 활성
bool hidesAnswerInputTabs(MathProblem problem) {
  if (problem.isOxQuiz) return true;
  if (multipleChoiceOptionCount(problem) != null) return true;
  // 기울기 순위 등: 번호 줄 보기는 없지만 전용 객관식 UI
  if (problem.functionExtras?.kind == FunctionQuizKind.slopeRank) return true;
  return false;
}

/// O/X 선택 버튼이 따로 있으므로 문제 끝의 입력 안내는 본문에서 제거한다.
/// 남겨 두면 수식 표시기가 `O/X`를 분수로 해석해 0/x처럼 보일 수 있다.
String visibleQuestionStem(MathProblem problem) {
  if (!problem.isOxQuiz) return problem.question;
  return problem.question
      .replaceFirst(
        RegExp(
          r'\s*\((?:O|0|○)\s*/\s*(?:X|×)\)\s*$',
          caseSensitive: false,
        ),
        '',
      )
      .replaceFirst(
        RegExp(
          r'\s*(?:→|:)\s*(?:O|0|○)\s*/\s*(?:X|×)\s*$',
          caseSensitive: false,
        ),
        '',
      )
      .trimRight();
}

/// 보기를 고르는 문항(객관식·OX)인지.
///
/// 이런 문항에 수직선·그림 같은 자료가 있으면 자료는 오른쪽 칠판(참고 탭)에
/// 두고, 왼쪽은 발문 바로 아래에 보기를 둔다. 자료가 보기를 밀어내려
/// 스크롤해야 보기가 보이는 일을 막는다.
bool choiceVisualGoesRight(MathProblem problem) =>
    problem.isOxQuiz || multipleChoiceOptionCount(problem) != null;

bool isDualInterceptSequential(MathProblem problem) {
  if (problem.functionExtras?.kind != FunctionQuizKind.interceptFromEquation) {
    return false;
  }
  final parsed = parseInterceptAnswer(problem.answer);
  return parsed.$1 != null && parsed.$2 != null;
}

bool isSingleInterceptSequential(MathProblem problem) {
  if (multipleChoiceOptionCount(problem) != null) return false;
  final kind = problem.functionExtras?.kind;
  if (kind != FunctionQuizKind.lineInterceptSingle &&
      kind != FunctionQuizKind.interceptFromEquation) {
    return false;
  }
  return !isDualInterceptSequential(problem);
}

bool isXYPairSequential(MathProblem problem, String levelId) =>
    needsXYPairSequentialInput(levelId, problem.answer);

bool usesXYPairSequentialInput(MathProblem problem, String levelId) =>
    isXYPairSequential(problem, levelId);

bool isLinearEquationSequential(MathProblem problem) {
  if (multipleChoiceOptionCount(problem) != null) return false;
  final kind = problem.functionExtras?.kind;
  return kind == FunctionQuizKind.linearFromIntercepts;
}

bool usesInterceptSequentialInput(MathProblem problem) =>
    isSingleInterceptSequential(problem) || isDualInterceptSequential(problem);
