import 'package:morpheusmath/features/math_training/data/addition_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/arithmetic_sequence_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/division_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_question_repository.dart';
import 'package:morpheusmath/features/math_training/data/multiplication_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/subtraction_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

class MathProblemGenerator {
  MathProblemGenerator({
    AdditionProblemGenerator? addition,
    SubtractionProblemGenerator? subtraction,
    MultiplicationProblemGenerator? multiplication,
    DivisionProblemGenerator? division,
    MiddleIntegerGenerator? middleInteger,
    MiddleEquationGenerator? middleEquation,
    MiddleGeometryProblemGenerator? middleGeometry,
    MiddleQuestionRepository? middleQuestions,
    FunctionProblemGenerator? functionProblems,
    ArithmeticSequenceProblemGenerator? sequenceProblems,
  })  : _addition = addition ?? AdditionProblemGenerator(),
        _subtraction = subtraction ?? SubtractionProblemGenerator(),
        _multiplication = multiplication ?? MultiplicationProblemGenerator(),
        _division = division ?? DivisionProblemGenerator(),
        _middleInteger = middleInteger ?? MiddleIntegerGenerator(),
        _middleEquation = middleEquation ?? MiddleEquationGenerator(),
        _middleGeometry = middleGeometry ?? MiddleGeometryProblemGenerator(),
        _middleQuestions = middleQuestions ?? MiddleQuestionRepository(),
        _functionProblems = functionProblems ?? FunctionProblemGenerator(),
        _sequenceProblems =
            sequenceProblems ?? ArithmeticSequenceProblemGenerator();

  final AdditionProblemGenerator _addition;
  final SubtractionProblemGenerator _subtraction;
  final MultiplicationProblemGenerator _multiplication;
  final DivisionProblemGenerator _division;
  final MiddleIntegerGenerator _middleInteger;
  final MiddleEquationGenerator _middleEquation;
  final MiddleGeometryProblemGenerator _middleGeometry;
  final MiddleQuestionRepository _middleQuestions;
  final FunctionProblemGenerator _functionProblems;
  final ArithmeticSequenceProblemGenerator _sequenceProblems;

  List<MathProblem> generate(String levelId, int count) {
    if (levelId.startsWith('add_')) {
      return _addition.generate(levelId, count);
    }
    if (levelId.startsWith('sub_')) {
      return _subtraction.generate(levelId, count);
    }
    if (levelId.startsWith('mul_')) {
      return _multiplication.generate(levelId, count);
    }
    if (levelId.startsWith('div_')) {
      return _division.generate(levelId, count);
    }
    if (levelId.startsWith('H-FN-')) {
      return _functionProblems.generate(levelId, count);
    }
    if (levelId.startsWith('SEQ-')) {
      return _sequenceProblems.generate(levelId, count);
    }
    if (levelId.startsWith('M-')) {
      return _generateMiddle(levelId, count);
    }
    return [];
  }

  Future<List<MathProblem>> generateAsync(String levelId, int count) async {
    if (levelId.startsWith('M-') || levelId.startsWith('H-')) {
      final pool = await _middleQuestions.loadProblems(levelId);
      if (pool.isNotEmpty) {
        return _middleQuestions.sampleFromPool(pool, count);
      }
    }
    return generate(levelId, count);
  }

  List<MathProblem> _generateMiddle(String levelId, int count) {
    if (levelId.startsWith('M-EQ-')) {
      final generated = _middleEquation.generate(levelId, count);
      if (generated.isNotEmpty) return generated;
    }
    if (levelId.startsWith('M-GEO-')) {
      return _middleGeometry.generate(levelId, count);
    }
    if (levelId.startsWith('M-ADD-') ||
        levelId.startsWith('M-SUB-') ||
        levelId.startsWith('M-MUL-') ||
        levelId.startsWith('M-DIV-')) {
      return _middleInteger.generate(levelId, count);
    }
    return [];
  }
}
