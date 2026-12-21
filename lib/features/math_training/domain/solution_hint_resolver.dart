import 'package:morpheusmath/features/math_training/domain/arithmetic_sequence.dart';
import 'package:morpheusmath/features/math_training/domain/function_formula_hint.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

const _horongMarker = 'HORONG_GUIDE_V1\n';
const _horongSeparator = '\n@@\n';

String encodeHorongHint(List<String> stages) =>
    _horongMarker + stages.join(_horongSeparator);

List<String>? parseHorongHint(String? text) {
  if (text == null || !text.startsWith(_horongMarker)) return null;
  final stages = text.substring(_horongMarker.length).split(_horongSeparator);
  if (stages.length != 4 || stages.any((s) => s.trim().isEmpty)) return null;
  return stages;
}

/// 문제·레벨·번호에 해당하는 풀이요령 힌트 (없으면 null)
String? solutionHintForProblem({
  required MathProblem problem,
  required String levelId,
  required int problemIndex,
}) {
  if (parseHorongHint(problem.hint) != null) return problem.hint;
  if (parseHorongHint(problem.hint) != null) return problem.hint;
  if (problemIndex < 5 &&
      problem.hint != null &&
      problem.hint!.trim().isNotEmpty) {
    return problem.hint!.trim();
  }

  if (isSequenceLevel(levelId) && problemIndex < 10) {
    final sequenceHint = sequenceFormulaHintForLevel(levelId);
    if (sequenceHint != null) return sequenceHint;
  }

  if (problem.isFunctionQuiz) {
    final kind = problem.functionExtras?.kind;
    return switch (kind) {
      FunctionQuizKind.slopeProportional => proportionalSlopeFormulaHint(
        problemIndex,
      ),
      FunctionQuizKind.slopeFromGraph => slopeFromGraphFormulaHint(
        problemIndex,
      ),
      FunctionQuizKind.interceptFromEquation => interceptEquationFormulaHint(
        problemIndex,
      ),
      FunctionQuizKind.linearFromTwoPoints => linearFromTwoPointsFormulaHint(
        problemIndex,
      ),
      FunctionQuizKind.slopeFromIntercepts => slopeFromInterceptsFormulaHint(
        problemIndex,
      ),
      FunctionQuizKind.linearFromIntercepts => functionMethodSummaryForLevel(
        levelId,
      ),
      FunctionQuizKind.twoLineQuadArea => twoLineQuadAreaFormulaHint(
        problemIndex,
      ),
      FunctionQuizKind.twoLineTriArea => twoLineTriAreaFormulaHint(
        problemIndex,
      ),
      FunctionQuizKind.lineIntersection => lineIntersectionFormulaHint(
        problemIndex,
      ),
      FunctionQuizKind.interceptTriangleArea =>
        interceptTriangleAreaFormulaHint(problemIndex),
      FunctionQuizKind.areaToIntercept => areaToInterceptFormulaHint(
        problemIndex,
      ),
      _ => null,
    };
  }

  return null;
}
