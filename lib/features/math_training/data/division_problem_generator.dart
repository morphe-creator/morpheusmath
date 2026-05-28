import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

class DivisionProblemGenerator {
  DivisionProblemGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<MathProblem> generate(String levelId, int count) {
    final problems = <MathProblem>[];
    String? lastQuestion;
    var attempts = 0;
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final problem = _generateOne(levelId);
      if (problem == null) continue;
      if (problem.question == lastQuestion) continue;
      problems.add(problem);
      lastQuestion = problem.question;
    }
    return problems;
  }

  MathProblem? _generateOne(String levelId) => switch (levelId) {
    'div_01' => _timesTable(exact: true),
    'div_02' => _timesTable(exact: false),
    'div_03' => _twoByOne(exact: true),
    'div_04' => _twoByOne(exact: false),
    'div_05' => _threeByOne(exact: true),
    'div_06' => _threeByOne(exact: false),
    _ => null,
  };

  MathProblem _timesTable({required bool exact}) {
    final divisor = _random.nextInt(8) + 2;
    final quotient = _random.nextInt(9) + 1;
    final dividend = divisor * quotient + (exact ? 0 : _random.nextInt(divisor - 1) + 1);
    if (exact) {
      return MathProblem(
        question: '$dividend ÷ $divisor = ',
        answer: '$quotient',
        explanation: '$divisor × $quotient = $dividend',
      );
    }
    final q = dividend ~/ divisor;
    final r = dividend % divisor;
    return MathProblem(
      question: '$dividend ÷ $divisor = ',
      answer: '${q}R$r',
      explanation: '$divisor × $q + $r = $dividend',
      symbols: const ['R'],
    );
  }

  MathProblem _twoByOne({required bool exact}) {
    final divisor = _random.nextInt(8) + 2;
    final quotient = _random.nextInt(8) + 2;
    final remainder = exact ? 0 : _random.nextInt(divisor - 1) + 1;
    final dividend = divisor * quotient + remainder;
    if (dividend < 10 || dividend > 99) return _twoByOne(exact: exact);
    if (exact) {
      return MathProblem(
        question: '$dividend ÷ $divisor = ',
        answer: '$quotient',
        explanation: '$divisor × $quotient = $dividend',
      );
    }
    final q = dividend ~/ divisor;
    final r = dividend % divisor;
    return MathProblem(
      question: '$dividend ÷ $divisor = ',
      answer: '${q}R$r',
      explanation: '$divisor × $q + $r = $dividend',
      symbols: const ['R'],
    );
  }

  MathProblem _threeByOne({required bool exact}) {
    final divisor = _random.nextInt(8) + 2;
    final quotient = _random.nextInt(80) + 10;
    final remainder = exact ? 0 : _random.nextInt(divisor - 1) + 1;
    final dividend = divisor * quotient + remainder;
    if (dividend < 100 || dividend > 999) return _threeByOne(exact: exact);
    if (exact) {
      return MathProblem(
        question: '$dividend ÷ $divisor = ',
        answer: '$quotient',
        explanation: '$divisor × $quotient = $dividend',
      );
    }
    final q = dividend ~/ divisor;
    final r = dividend % divisor;
    return MathProblem(
      question: '$dividend ÷ $divisor = ',
      answer: '${q}R$r',
      explanation: '$divisor × $q + $r = $dividend',
      symbols: const ['R'],
    );
  }
}
