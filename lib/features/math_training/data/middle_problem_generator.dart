import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

enum _IntegerOp { add, sub, mul, div }

extension on _IntegerOp {
  int apply(int a, int b) => switch (this) {
    _IntegerOp.add => a + b,
    _IntegerOp.sub => a - b,
    _IntegerOp.mul => a * b,
    _IntegerOp.div => a ~/ b,
  };

  String get symbol => switch (this) {
    _IntegerOp.add => '+',
    _IntegerOp.sub => '−',
    _IntegerOp.mul => '×',
    _IntegerOp.div => '÷',
  };

  bool get isDivision => this == _IntegerOp.div;
}

class MiddleIntegerGenerator {
  MiddleIntegerGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<MathProblem> generate(String levelId, int count) {
    return switch (levelId) {
      'M-ADD-01' => _generateParenBinary(count, _IntegerOp.add),
      'M-ADD-02' => _generateParenChain(count, 3, 5, _IntegerOp.add),
      'M-ADD-03' => _generateIntegerBinary(count, _IntegerOp.add),
      'M-ADD-04' => _generateIntegerChain(count, 3, 5, _IntegerOp.add),
      'M-SUB-01' => _generateParenBinary(count, _IntegerOp.sub),
      'M-SUB-02' => _generateParenChain(count, 3, 5, _IntegerOp.sub),
      'M-SUB-03' => _generateIntegerBinary(count, _IntegerOp.sub),
      'M-SUB-04' => _generateIntegerChain(count, 3, 5, _IntegerOp.sub),
      'M-MUL-01' => _generateParenBinary(count, _IntegerOp.mul),
      'M-MUL-02' => _generateParenChain(count, 3, 5, _IntegerOp.mul),
      'M-MUL-03' => _generateIntegerBinary(count, _IntegerOp.mul),
      'M-MUL-04' => _generateIntegerChain(count, 3, 5, _IntegerOp.mul),
      'M-DIV-01' => _generateParenBinary(count, _IntegerOp.div),
      'M-DIV-02' => _generateParenChain(count, 3, 4, _IntegerOp.div),
      'M-DIV-03' => _generateIntegerBinary(count, _IntegerOp.div),
      'M-DIV-04' => _generateIntegerChain(count, 3, 4, _IntegerOp.div),
      _ => const [],
    };
  }

  List<MathProblem> _generateParenBinary(int count, _IntegerOp op) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;

    while (problems.length < count && attempts < count * 30) {
      attempts++;
      final a = _randomInt();
      final b = _randomInt(nonZero: op.isDivision);
      final question = '${_formatParen(a)} ${op.symbol} ${_formatParen(b)} = ';
      if (!used.add(question)) continue;

      if (op.isDivision && a % b != 0) continue;
      final result = op.apply(a, b);

      problems.add(
        MathProblem(
          question: question,
          answer: '$result',
          explanation: '${question.trim()} $result',
          horizontalLayout: true,
        ),
      );
    }
    return problems;
  }

  List<MathProblem> _generateParenChain(
    int count,
    int minTerms,
    int maxTerms,
    _IntegerOp op,
  ) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;

    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final termCount = minTerms + _random.nextInt(maxTerms - minTerms + 1);
      final values = List.generate(termCount, (_) => _randomInt());
      if (op.isDivision) {
        for (var i = 1; i < values.length; i++) {
          if (values[i] == 0) values[i] = 1;
        }
      }

      final question =
          '${values.map(_formatParen).join(' ${op.symbol} ')} = ';
      if (!used.add(question)) continue;

      var result = values.first;
      var valid = true;
      for (var i = 1; i < values.length; i++) {
        if (op.isDivision && result % values[i] != 0) {
          valid = false;
          break;
        }
        result = op.apply(result, values[i]);
      }
      if (!valid) continue;

      problems.add(
        MathProblem(
          question: question,
          answer: '$result',
          explanation: '${question.trim()} $result',
          horizontalLayout: true,
        ),
      );
    }
    return problems;
  }

  List<MathProblem> _generateIntegerBinary(
    int count,
    _IntegerOp op,
  ) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;

    while (problems.length < count && attempts < count * 30) {
      attempts++;
      final a = _randomInt();
      final b = _randomInt(nonZero: op.isDivision);
      final question = '${_format(a)} ${op.symbol} ${_format(b)}';
      if (!used.add(question)) continue;

      if (op.isDivision && a % b != 0) continue;
      final result = op.apply(a, b);

      problems.add(
        MathProblem(
          question: '$question = ',
          answer: '$result',
          explanation: '$question = $result',
          horizontalLayout: true,
        ),
      );
    }
    return problems;
  }

  List<MathProblem> _generateIntegerChain(
    int count,
    int minTerms,
    int maxTerms,
    _IntegerOp op,
  ) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;

    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final termCount = minTerms + _random.nextInt(maxTerms - minTerms + 1);
      final values = List.generate(termCount, (_) => _randomInt());
      if (op.isDivision) {
        for (var i = 1; i < values.length; i++) {
          if (values[i] == 0) values[i] = 1;
        }
      }

      final question = values.map(_format).join(' ${op.symbol} ');
      if (!used.add(question)) continue;

      var result = values.first;
      var valid = true;
      for (var i = 1; i < values.length; i++) {
        if (op.isDivision && result % values[i] != 0) {
          valid = false;
          break;
        }
        result = op.apply(result, values[i]);
      }
      if (!valid) continue;

      problems.add(
        MathProblem(
          question: '$question = ',
          answer: '$result',
          explanation: '$question = $result',
          horizontalLayout: true,
        ),
      );
    }
    return problems;
  }

  int _randomInt({bool nonZero = false}) {
    var value = _random.nextInt(21) - 10;
    if (nonZero && value == 0) value = 1;
    return value;
  }

  String _format(int value) {
    if (value < 0) return '($value)';
    return '$value';
  }

  String _formatParen(int value) => '($value)';
}

class MiddleEquationGenerator {
  MiddleEquationGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<MathProblem> generate(String levelId, int count) {
    return switch (levelId) {
      'M-EQ-01' => _generateNoCoefficient(count),
      'M-EQ-02' => _generateWithCoefficient(count),
      'M-EQ-03' => _generatePolynomial(count),
      _ => const [],
    };
  }

  /// x + a = b  →  x = b - a
  List<MathProblem> _generateNoCoefficient(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;

    while (problems.length < count && attempts < count * 30) {
      attempts++;
      final a = _random.nextInt(19) + 1;
      final x = _random.nextInt(21) - 10;
      final b = x + a;
      final question = 'x + $a = $b';
      if (!used.add(question)) continue;

      problems.add(
        MathProblem(
          question: question,
          answer: '$x',
          explanation: 'x = $b − $a → x = $x',
          symbols: const ['x'],
          answerPrefix: 'x=',
        ),
      );
    }
    return problems;
  }

  /// ax + b = c  →  x = (c - b) / a
  List<MathProblem> _generateWithCoefficient(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;

    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final a = _random.nextInt(8) + 2;
      final x = _random.nextInt(11) - 5;
      if (x == 0) continue;
      final b = _random.nextInt(11) - 5;
      final c = a * x + b;
      final question = '${a}x + $b = $c';
      if (!used.add(question)) continue;

      final answer = reducedFraction(c - b, a);
      problems.add(
        MathProblem(
          question: question,
          answer: answer,
          explanation: '${a}x = ${c - b} → x = $answer',
          symbols: const ['x'],
          answerPrefix: 'x=',
        ),
      );
    }
    return problems;
  }

  /// ax + b = cx + d  →  x = (d - b) / (a - c)
  List<MathProblem> _generatePolynomial(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;

    while (problems.length < count && attempts < count * 50) {
      attempts++;
      final a = _random.nextInt(6) + 2;
      var c = _random.nextInt(6) + 1;
      if (a == c) c += 1;
      final x = _random.nextInt(9) - 4;
      if (x == 0) continue;
      final b = _random.nextInt(11) - 5;
      final d = (a - c) * x + b;
      final question = '${a}x + $b = ${c}x + $d';
      if (!used.add(question)) continue;

      final numerator = d - b;
      final denominator = a - c;
      final answer = reducedFraction(numerator, denominator);
      problems.add(
        MathProblem(
          question: question,
          answer: answer,
          explanation:
              '${a - c}x = ${d - b} → x = $answer',
          symbols: const ['x'],
          answerPrefix: 'x=',
        ),
      );
    }
    return problems;
  }
}
