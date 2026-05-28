import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

class AdditionProblemGenerator {
  AdditionProblemGenerator({Random? random}) : _random = random ?? Random();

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
    'add_01' => _oneDigitNoCarry(),
    'add_02' => _oneDigitWithCarry(),
    'add_04' => _chainOneDigit(count: 3),
    'add_05' => _twoPlusOne(noCarry: true),
    'add_06' => _twoPlusOne(noCarry: false),
    'add_08' => _chainTwoOne(count: _random.nextInt(2) + 3),
    'add_09' => _twoPlusTwo(noCarry: true),
    'add_10' => _twoPlusTwo(noCarry: false),
    'add_11' => _threePlusTwo(),
    'add_12' => _threePlusThree(),
    'add_13' => _decimalWhole(),
    'add_14' => _decimalOnePlace(),
    'add_15' => _decimalTwoOne(),
    'add_16' => _properFraction(noReduce: true),
    'add_17' => _improperFraction(noReduce: true),
    'add_18' => _properFraction(noReduce: false),
    'add_19' => _lcdFraction(),
    _ => null,
  };

  MathProblem _oneDigitNoCarry() {
    final a = _random.nextInt(9) + 1;
    final maxB = 9 - a;
    final b = maxB == 0 ? 1 : _random.nextInt(maxB) + 1;
    final sum = a + b;
    return MathProblem(
      question: '$a + $b = ',
      answer: '$sum',
      explanation: '$a + $b = $sum',
    );
  }

  MathProblem _oneDigitWithCarry() {
    var a = 0;
    var b = 0;
    do {
      a = _random.nextInt(9) + 1;
      b = _random.nextInt(9) + 1;
    } while (a + b < 10);
    final sum = a + b;
    return MathProblem(
      question: '$a + $b = ',
      answer: '$sum',
      explanation: '$a + $b = $sum',
    );
  }

  MathProblem _chainOneDigit({required int count}) {
    final nums = List.generate(count, (_) => _random.nextInt(9) + 1);
    final question = '${nums.join(' + ')} = ';
    return MathProblem(
      question: question,
      answer: '${nums.reduce((a, b) => a + b)}',
      explanation: '${nums.join(' + ')} = ${nums.reduce((a, b) => a + b)}',
    );
  }

  MathProblem _twoPlusOne({required bool noCarry}) {
    var a = 0;
    var b = 0;
    do {
      a = _random.nextInt(89) + 10;
      b = _random.nextInt(9) + 1;
    } while (noCarry ? (a % 10) + b >= 10 : (a % 10) + b < 10);
    final sum = a + b;
    return MathProblem(
      question: '$a + $b = ',
      answer: '$sum',
      explanation: '$a + $b = $sum',
    );
  }

  MathProblem _chainTwoOne({required int count}) {
    final a = _random.nextInt(80) + 10;
    final rest = List.generate(count - 1, (_) => _random.nextInt(9) + 1);
    final nums = [a, ...rest];
    final sum = nums.reduce((x, y) => x + y);
    return MathProblem(
      question: '${nums.join(' + ')} = ',
      answer: '$sum',
      explanation: '${nums.join(' + ')} = $sum',
    );
  }

  MathProblem _twoPlusTwo({required bool noCarry}) {
    var a = 0;
    var b = 0;
    do {
      final aT = _random.nextInt(8) + 1;
      final aO = _random.nextInt(9);
      final bT = _random.nextInt(8) + 1;
      final bO = noCarry
          ? _random.nextInt(9 - aO.clamp(0, 8))
          : _random.nextInt(9) + 1;
      a = aT * 10 + aO;
      b = bT * 10 + bO;
    } while (noCarry ? (a % 10) + (b % 10) >= 10 : (a % 10) + (b % 10) < 10);
    final sum = a + b;
    return MathProblem(
      question: '$a + $b = ',
      answer: '$sum',
      explanation: '$a + $b = $sum',
      horizontalLayout: true,
    );
  }

  MathProblem _threePlusTwo() {
    final a = _random.nextInt(900) + 100;
    final b = _random.nextInt(90) + 10;
    final sum = a + b;
    return MathProblem(
      question: '$a + $b = ',
      answer: '$sum',
      explanation: '$a + $b = $sum',
      horizontalLayout: true,
    );
  }

  MathProblem _threePlusThree() {
    final a = _random.nextInt(900) + 100;
    final b = _random.nextInt(900) + 100;
    final sum = a + b;
    return MathProblem(
      question: '$a + $b = ',
      answer: '$sum',
      explanation: '$a + $b = $sum',
      horizontalLayout: true,
    );
  }

  MathProblem _decimalWhole() {
    final whole = _random.nextInt(90) + 1;
    final decimal = _random.nextInt(9) + 1;
    final a = whole.toDouble();
    final b = decimal / 10;
    final sum = a + b;
    return MathProblem(
      question: '$whole + ${formatDecimal(b, 1)} = ',
      answer: formatDecimal(sum, 1),
      explanation: '$whole + ${formatDecimal(b, 1)} = ${formatDecimal(sum, 1)}',
      horizontalLayout: true,
    );
  }

  MathProblem _decimalOnePlace() {
    final a = (_random.nextInt(9) + 1) / 10;
    final b = (_random.nextInt(9) + 1) / 10;
    final sum = a + b;
    return MathProblem(
      question: '${formatDecimal(a, 1)} + ${formatDecimal(b, 1)} = ',
      answer: formatDecimal(sum, 1),
      explanation:
          '${formatDecimal(a, 1)} + ${formatDecimal(b, 1)} = ${formatDecimal(sum, 1)}',
      horizontalLayout: true,
    );
  }

  MathProblem _decimalTwoOne() {
    final a = (_random.nextInt(90) + 10) / 100;
    final b = (_random.nextInt(9) + 1) / 10;
    final sum = a + b;
    return MathProblem(
      question: '${formatDecimal(a, 2)} + ${formatDecimal(b, 1)} = ',
      answer: formatDecimal(sum, 2),
      explanation:
          '${formatDecimal(a, 2)} + ${formatDecimal(b, 1)} = ${formatDecimal(sum, 2)}',
      horizontalLayout: true,
    );
  }

  MathProblem _properFraction({required bool noReduce}) {
    final d1 = _random.nextInt(7) + 2;
    final d2 = _random.nextInt(7) + 2;
    final n1 = _random.nextInt(d1 - 1) + 1;
    final n2 = _random.nextInt(d2 - 1) + 1;
    if (d1 == d2) {
      final sumN = n1 + n2;
      if (noReduce && gcd(sumN, d1) != 1) {
        return _properFraction(noReduce: noReduce);
      }
      final ans = noReduce
          ? fractionString(sumN, d1)
          : reducedFraction(sumN, d1);
      return MathProblem(
        question: '${fractionString(n1, d1)} + ${fractionString(n2, d2)} = ',
        answer: ans,
        explanation:
            '${fractionString(n1, d1)} + ${fractionString(n2, d2)} = $ans',
        horizontalLayout: true,
      );
    }
    return _lcdFractionForced(n1, d1, n2, d2, noReduce: noReduce);
  }

  MathProblem _improperFraction({required bool noReduce}) {
    final d = _random.nextInt(6) + 2;
    var n1 = _random.nextInt(d + 4) + d;
    var n2 = _random.nextInt(d + 4) + d;
    if (n1 <= d) n1 = d + 1;
    if (n2 <= d) n2 = d + 1;
    final sumN = n1 + n2;
    if (noReduce && gcd(sumN, d) != 1) {
      return _improperFraction(noReduce: noReduce);
    }
    final ans = noReduce ? fractionString(sumN, d) : reducedFraction(sumN, d);
    return MathProblem(
      question: '${fractionString(n1, d)} + ${fractionString(n2, d)} = ',
      answer: ans,
      explanation: '${fractionString(n1, d)} + ${fractionString(n2, d)} = $ans',
      horizontalLayout: true,
    );
  }

  MathProblem _lcdFraction() {
    final d1 = _random.nextInt(7) + 2;
    var d2 = _random.nextInt(7) + 2;
    while (d2 == d1) {
      d2 = _random.nextInt(7) + 2;
    }
    final n1 = _random.nextInt(d1 - 1) + 1;
    final n2 = _random.nextInt(d2 - 1) + 1;
    return _lcdFractionForced(n1, d1, n2, d2, noReduce: false);
  }

  MathProblem _lcdFractionForced(
    int n1,
    int d1,
    int n2,
    int d2, {
    required bool noReduce,
  }) {
    final common = lcm(d1, d2);
    final m1 = common ~/ d1;
    final m2 = common ~/ d2;
    final sumN = n1 * m1 + n2 * m2;
    final ans = noReduce
        ? fractionString(sumN, common)
        : reducedFraction(sumN, common);
    return MathProblem(
      question: '${fractionString(n1, d1)} + ${fractionString(n2, d2)} = ',
      answer: ans,
      explanation:
          'LCM=$common → ${fractionString(n1 * m1, common)} + ${fractionString(n2 * m2, common)} = $ans',
      horizontalLayout: true,
    );
  }
}

final additionProblemGeneratorProvider = AdditionProblemGenerator();
