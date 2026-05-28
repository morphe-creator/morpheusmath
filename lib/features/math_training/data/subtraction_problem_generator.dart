import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

class SubtractionProblemGenerator {
  SubtractionProblemGenerator({Random? random}) : _random = random ?? Random();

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
    'sub_01' => _oneDigitNoBorrow(),
    'sub_02' => _twoMinusOne(borrow: true),
    'sub_03' => _chainOneDigit(count: _random.nextInt(2) + 3, helper: true),
    'sub_04' => _chainOneDigit(count: 3, helper: false),
    'sub_05' => _twoMinusOne(borrow: false),
    'sub_06' => _twoMinusOne(borrow: true),
    'sub_07' => _twoOneOneHelper(),
    'sub_08' => _chainTwoOne(count: _random.nextInt(2) + 3),
    'sub_09' => _twoMinusTwo(borrow: false),
    'sub_10' => _twoMinusTwo(borrow: true),
    'sub_11' => _threeMinusTwo(),
    'sub_12' => _threeMinusThree(),
    'sub_13' => _decimalWhole(),
    'sub_14' => _decimalOnePlace(),
    'sub_15' => _decimalTwoOne(),
    'sub_16' => _properFraction(noReduce: true),
    'sub_17' => _improperFraction(noReduce: true),
    'sub_18' => _properFraction(noReduce: false),
    'sub_19' => _lcdFraction(),
    _ => null,
  };

  MathProblem _oneDigitNoBorrow() {
    final a = _random.nextInt(8) + 2;
    final b = _random.nextInt(a - 1) + 1;
    return MathProblem(
      question: '$a − $b = ',
      answer: '${a - b}',
      explanation: '$a − $b = ${a - b}',
    );
  }

  MathProblem _twoMinusOne({required bool borrow}) {
    var a = 0;
    var b = 0;
    do {
      a = _random.nextInt(89) + 10;
      b = _random.nextInt(9) + 1;
    } while (borrow ? (a % 10) >= b : (a % 10) < b);
    final diff = a - b;
    return MathProblem(
      question: '$a − $b = ',
      answer: '$diff',
      explanation: '$a − $b = $diff',
    );
  }

  MathProblem _chainOneDigit({required int count, required bool helper}) {
    final built = _buildSubtractionChain(count);
    final minuend = built.$1;
    final subs = built.$2;
    final result = built.$3;
    final question = '$minuend − ${subs.join(' − ')} = ';
    final steps = <IntermediateStep>[];
    if (helper) {
      var running = minuend;
      for (var i = 0; i < subs.length; i++) {
        running -= subs[i];
        steps.add(
          IntermediateStep(
            stepIndex: i + 1,
            label:
                '${circledNumber(i)} ${i == 0 ? minuend : running + subs[i]} − ${subs[i]}',
            expectedAnswer: '$running',
          ),
        );
      }
    }
    return MathProblem(
      question: question,
      answer: '$result',
      explanation: '$minuend − ${subs.join(' − ')} = $result',
      intermediateSteps: steps,
    );
  }

  (int, List<int>, int) _buildSubtractionChain(int count) {
    var running = _random.nextInt(8) + 12;
    final subs = <int>[];
    for (var i = 0; i < count - 1; i++) {
      final maxSub = (running - 1).clamp(1, 9).toInt();
      final s = _random.nextInt(maxSub) + 1;
      subs.add(s);
      running -= s;
    }
    final minuend = running + subs.fold<int>(0, (a, b) => a + b);
    return (minuend, subs, running);
  }

  MathProblem _twoOneOneHelper() {
    final a = _random.nextInt(70) + 20;
    final b = _random.nextInt(8) + 1;
    final c = _random.nextInt(8) + 1;
    final s1 = a - b;
    if (s1 <= c) return _twoOneOneHelper();
    final result = s1 - c;
    return MathProblem(
      question: '$a − $b − $c = ',
      answer: '$result',
      explanation: '$a − $b = $s1, $s1 − $c = $result',
      intermediateSteps: [
        IntermediateStep(
          stepIndex: 1,
          label: '${circledNumber(0)} $a − $b',
          expectedAnswer: '$s1',
        ),
        IntermediateStep(
          stepIndex: 2,
          label: '${circledNumber(1)} $s1 − $c',
          expectedAnswer: '$result',
        ),
      ],
    );
  }

  MathProblem _chainTwoOne({required int count}) {
    final built = _buildSubtractionChain(count);
    final minuend = built.$1;
    final subs = built.$2;
    final result = built.$3;
    return MathProblem(
      question: '$minuend − ${subs.join(' − ')} = ',
      answer: '$result',
      explanation: '$minuend − ${subs.join(' − ')} = $result',
    );
  }

  MathProblem _twoMinusTwo({required bool borrow}) {
    var a = 0;
    var b = 0;
    do {
      a = _random.nextInt(89) + 10;
      b = _random.nextInt(89) + 10;
    } while (
        a <= b ||
        (borrow
            ? (a % 10) >= (b % 10)
            : (a % 10) < (b % 10)));
    return MathProblem(
      question: '$a − $b = ',
      answer: '${a - b}',
      explanation: '$a − $b = ${a - b}',
      horizontalLayout: true,
    );
  }

  MathProblem _threeMinusTwo() {
    final b = _random.nextInt(89) + 10;
    final a = b + _random.nextInt(400) + 100;
    return MathProblem(
      question: '$a − $b = ',
      answer: '${a - b}',
      explanation: '$a − $b = ${a - b}',
      horizontalLayout: true,
    );
  }

  MathProblem _threeMinusThree() {
    var a = 0;
    var b = 0;
    do {
      a = _random.nextInt(899) + 100;
      b = _random.nextInt(899) + 100;
    } while (a <= b);
    return MathProblem(
      question: '$a − $b = ',
      answer: '${a - b}',
      explanation: '$a − $b = ${a - b}',
      horizontalLayout: true,
    );
  }

  MathProblem _decimalWhole() {
    final whole = _random.nextInt(90) + 10;
    final decimal = (_random.nextInt(9) + 1) / 10;
    if (whole <= decimal) return _decimalWhole();
    final result = whole - decimal;
    return MathProblem(
      question: '$whole − ${formatDecimal(decimal, 1)} = ',
      answer: formatDecimal(result, 1),
      explanation:
          '$whole − ${formatDecimal(decimal, 1)} = ${formatDecimal(result, 1)}',
      horizontalLayout: true,
    );
  }

  MathProblem _decimalOnePlace() {
    var a = (_random.nextInt(8) + 2) / 10;
    var b = (_random.nextInt(8) + 1) / 10;
    if (a <= b) {
      final t = a;
      a = b + 0.1;
      b = t;
    }
    final result = a - b;
    return MathProblem(
      question: '${formatDecimal(a, 1)} − ${formatDecimal(b, 1)} = ',
      answer: formatDecimal(result, 1),
      explanation:
          '${formatDecimal(a, 1)} − ${formatDecimal(b, 1)} = ${formatDecimal(result, 1)}',
      horizontalLayout: true,
    );
  }

  MathProblem _decimalTwoOne() {
    final a = (_random.nextInt(90) + 20) / 100;
    final b = (_random.nextInt(9) + 1) / 10;
    if (a <= b) return _decimalTwoOne();
    final result = a - b;
    return MathProblem(
      question: '${formatDecimal(a, 2)} − ${formatDecimal(b, 1)} = ',
      answer: formatDecimal(result, 2),
      explanation:
          '${formatDecimal(a, 2)} − ${formatDecimal(b, 1)} = ${formatDecimal(result, 2)}',
      horizontalLayout: true,
    );
  }

  MathProblem _properFraction({required bool noReduce}) {
    final d = _random.nextInt(7) + 2;
    var n1 = _random.nextInt(d - 1) + 1;
    var n2 = _random.nextInt(d - 1) + 1;
    if (n1 <= n2) {
      final t = n1;
      n1 = n2 + 1;
      n2 = t;
    }
    final diffN = n1 - n2;
    if (noReduce && gcd(diffN, d) != 1) {
      return _properFraction(noReduce: noReduce);
    }
    final ans =
        noReduce ? fractionString(diffN, d) : reducedFraction(diffN, d);
    return MathProblem(
      question: '${fractionString(n1, d)} − ${fractionString(n2, d)} = ',
      answer: ans,
      explanation:
          '${fractionString(n1, d)} − ${fractionString(n2, d)} = $ans',
      horizontalLayout: true,
    );
  }

  MathProblem _improperFraction({required bool noReduce}) {
    final d = _random.nextInt(6) + 2;
    var n1 = _random.nextInt(d + 4) + d + 2;
    var n2 = _random.nextInt(d + 3) + d;
    if (n1 <= n2) n1 = n2 + 1;
    final diffN = n1 - n2;
    if (noReduce && gcd(diffN, d) != 1) {
      return _improperFraction(noReduce: noReduce);
    }
    final ans =
        noReduce ? fractionString(diffN, d) : reducedFraction(diffN, d);
    return MathProblem(
      question: '${fractionString(n1, d)} − ${fractionString(n2, d)} = ',
      answer: ans,
      explanation:
          '${fractionString(n1, d)} − ${fractionString(n2, d)} = $ans',
      horizontalLayout: true,
    );
  }

  MathProblem _lcdFraction() {
    var d1 = _random.nextInt(7) + 2;
    var d2 = _random.nextInt(7) + 2;
    while (d2 == d1) {
      d2 = _random.nextInt(7) + 2;
    }
    var n1 = _random.nextInt(d1 - 1) + 1;
    var n2 = _random.nextInt(d2 - 1) + 1;
    final common = lcm(d1, d2);
    final left = n1 * (common ~/ d1);
    final right = n2 * (common ~/ d2);
    if (left <= right) {
      n1 = n2 + 1;
      if (n1 > d1) return _lcdFraction();
    }
    return _lcdFractionForced(
      n1,
      d1,
      n2,
      d2,
      noReduce: false,
    );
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
    final left = n1 * m1;
    final right = n2 * m2;
    if (left <= right) return _lcdFraction();
    final diffN = left - right;
    final ans = noReduce
        ? fractionString(diffN, common)
        : reducedFraction(diffN, common);
    return MathProblem(
      question: '${fractionString(n1, d1)} − ${fractionString(n2, d2)} = ',
      answer: ans,
      explanation:
          'LCM=$common → ${fractionString(left, common)} − ${fractionString(right, common)} = $ans',
      horizontalLayout: true,
    );
  }
}
