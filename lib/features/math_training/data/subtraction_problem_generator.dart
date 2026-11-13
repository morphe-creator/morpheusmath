import 'dart:math';

import 'package:morpheusmath/features/math_training/data/elementary_problem_guidelines.dart';
import 'package:morpheusmath/features/math_training/domain/korean_josa.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

class SubtractionProblemGenerator {
  SubtractionProblemGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<MathProblem> generate(String levelId, int count) {
    final problems = <MathProblem>[];
    String? lastQuestion;
    var attempts = 0;
    final maxRetries = _usesGuidelines(levelId)
        ? ElementaryProblemGuidelines.maxDuplicateRetries
        : 40;
    while (problems.length < count && attempts < count * maxRetries) {
      attempts++;
      final problem = _generateOne(levelId);
      if (problem == null) continue;
      if (problem.question == lastQuestion) continue;
      problems.add(problem);
      lastQuestion = problem.question;
    }
    return problems;
  }

  bool _usesGuidelines(String levelId) =>
      levelId == 'sub_16' ||
      levelId == 'sub_17' ||
      levelId == 'sub_18' ||
      levelId == 'sub_19' ||
      levelId == 'sub_13' ||
      levelId == 'sub_14' ||
      levelId == 'sub_15';

  MathProblem? _generateOne(String levelId) => switch (levelId) {
    'sub_01' => _oneDigitNoBorrow(),
    'sub_02' => _teensMinusOneBorrow(),
    'sub_03' => _chainOneDigit(count: _random.nextInt(2) + 3, helper: true),
    'sub_04' => _chainOneDigit(count: 3, helper: false),
    'sub_05' => _twoMinusOne(borrow: false),
    'sub_06' => _twoMinusOne(borrow: true),
    'sub_07' => _twoOneOneHelper(),
    'sub_08' => _chainTwoOne(
      count: _random.nextInt(2) + 3,
      twoDigitMinuend: true,
    ),
    'sub_09' => _twoMinusTwo(borrow: false),
    'sub_10' => _twoMinusTwo(borrow: true),
    'sub_11' => _threeMinusTwo(),
    'sub_12' => _threeMinusThree(),
    'sub_13' => _decimalWhole(),
    'sub_14' => _decimalOnePlace(),
    'sub_15' => _decimalTwoOne(),
    'sub_16' => _properFraction(noReduce: true),
    'sub_17' => _improperFraction(noReduce: true),
    'sub_18' => _sameDenomProperSub(mustReduce: true),
    'sub_19' => _lcdFraction(),
    'sub_20' => _mixedNumberSub(),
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

  /// 11~18 − 2~9, 받아내림만 (일의 자리 < 빼는 수).
  MathProblem _teensMinusOneBorrow() {
    var a = 0;
    var b = 0;
    do {
      a = _random.nextInt(8) + 11;
      b = _random.nextInt(8) + 2;
    } while ((a % 10) >= b);
    final diff = a - b;
    return MathProblem(
      question: '$a − $b = ',
      answer: '$diff',
      explanation: '$a − $b = $diff',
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

  (int, List<int>, int) _buildSubtractionChain(
    int count, {
    bool twoDigitMinuend = false,
  }) {
    final nSubs = count - 1;
    if (nSubs < 1) {
      return _buildSubtractionChain(3, twoDigitMinuend: twoDigitMinuend);
    }
    if (twoDigitMinuend) {
      var minuend = _random.nextInt(80) + 20;
      final subs = <int>[];
      var running = minuend;
      for (var i = 0; i < nSubs; i++) {
        final maxSub = (running - 1).clamp(1, 9).toInt();
        final s = _random.nextInt(maxSub) + 1;
        subs.add(s);
        running -= s;
      }
      if (running < 1) {
        return _buildSubtractionChain(count, twoDigitMinuend: true);
      }
      return (minuend, subs, running);
    }
    var running = _random.nextInt(8) + 12;
    final subs = <int>[];
    for (var i = 0; i < nSubs; i++) {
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

  MathProblem _chainTwoOne({required int count, bool twoDigitMinuend = false}) {
    final built = _buildSubtractionChain(
      count,
      twoDigitMinuend: twoDigitMinuend,
    );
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
    } while (a <= b || (borrow ? (a % 10) >= (b % 10) : (a % 10) < (b % 10)));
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

  static const _decimalWordContexts = [
    ('사과', 'kg', '남은 무게'),
    ('물', 'L', '남은 양'),
    ('리본', 'm', '남은 길이'),
    ('주스', 'L', '남은 양'),
    ('철사', 'm', '남은 길이'),
    ('밀가루', 'kg', '남은 양'),
    ('설탕', 'kg', '남은 무게'),
    ('우유', 'L', '남은 양'),
  ];

  String _decStr(double v, int places) => formatDecimal(v, places);

  /// 결과(정답) 표기: 끝자리 0 제거 (2.0 → 2). 정답 비교는 2와 2.0을 같게 봅니다.
  String _decResult(double v, int places) {
    final s = formatDecimal(v, places);
    if (!s.contains('.')) return s;
    return s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

  MathProblem _decimalWhole() {
    final whole = _random.nextInt(81) + 10;
    final tenth = _random.nextInt(9) + 1;
    final b = tenth / 10;
    if (whole <= b) return _decimalWhole();
    final result = whole - b;
    final bStr = _decStr(b, 1);
    final resultStr = _decStr(result, 1);
    final style = _random.nextInt(10);
    final c =
        _decimalWordContexts[_random.nextInt(_decimalWordContexts.length)];
    final q = switch (style) {
      0 => '$whole − $bStr = ',
      1 => '□ = ?   $whole − $bStr = □',
      2 => '자연수 $whole에서 소수 ${eulReul(bStr)} 빼면 얼마인가요?',
      3 => '$whole − □ = $resultStr 일 때 □는?',
      4 => '□ − $bStr = $resultStr 일 때 □는?',
      5 => '${c.$1} $whole${c.$2} 중에서 $bStr${c.$2}를 사용했습니다. ${c.$3}는 얼마인가요?',
      6 => '$whole보다 $bStr만큼 작은 수는 얼마인가요?',
      7 => '소수 ${eulReul(bStr)} 자연수 $whole에서 빼면 얼마인가요?',
      8 => '$whole에서 소수점 아래 ${eulReul('$tenth')} 빼면 얼마인가요?',
      _ => '${gwaWa('$whole')} ${eunNeun(bStr)} 차는 얼마인가요?',
    };
    final answer = style == 3
        ? bStr
        : style == 4
        ? '$whole'
        : resultStr;
    return MathProblem(
      question: q,
      answer: answer,
      explanation: '$whole − $bStr = $resultStr',
      horizontalLayout: style < 6,
    );
  }

  MathProblem _decimalOnePlace() {
    var aT = _random.nextInt(8) + 2;
    var aO = _random.nextInt(9) + 1;
    var bT = _random.nextInt(9) + 1;
    var bO = _random.nextInt(9) + 1;
    if (aT == bT && aO <= bO) {
      bT = aT > 1 ? aT - 1 : 1;
    }
    if (aT < bT || (aT == bT && aO < bO)) {
      final swapT = aT;
      aT = bT;
      bT = swapT;
      final swapO = aO;
      aO = bO;
      bO = swapO;
    }
    if (aT == bT && aO == bO) return _decimalOnePlace();
    final a = (aT * 10 + aO) / 10;
    final b = (bT * 10 + bO) / 10;
    final result = a - b;
    final aStr = _decStr(a, 1);
    final bStr = _decStr(b, 1);
    final resultStr = _decResult(result, 1);
    final style = _random.nextInt(12);
    final c =
        _decimalWordContexts[_random.nextInt(_decimalWordContexts.length)];
    final needsBorrow = aO < bO;
    if (style == 10 || style == 11) {
      final cT = _random.nextInt(7) + 1;
      final cO = _random.nextInt(9) + 1;
      var cVal = (cT * 10 + cO) / 10;
      var mid = a - b;
      if (mid <= cVal) cVal = (cT * 10) / 100 + 0.1;
      if (mid <= cVal) return _decimalOnePlace();
      final total = mid - cVal;
      final midStr = _decResult(mid, 1);
      final cStr = _decStr(cVal, 1);
      final totalStr = _decResult(total, 1);
      if (style == 11) {
        return MathProblem(
          question:
              '${c.$1} $aStr${c.$2}에서 $bStr${c.$2}, $cStr${c.$2}를 차례로 빼면 ${c.$3}는?',
          answer: totalStr,
          explanation: '$aStr − $bStr = $midStr, $midStr − $cStr = $totalStr',
          horizontalLayout: true,
        );
      }
      return MathProblem(
        question: '$aStr − $bStr − $cStr = ',
        answer: totalStr,
        explanation: '$aStr − $bStr = $midStr, $midStr − $cStr = $totalStr',
        horizontalLayout: true,
      );
    }
    final q = switch (style) {
      0 => '$aStr − $bStr = ',
      1 => '□ = ?   $aStr − $bStr = □',
      2 => '한 자리 소수끼리: $aStr − $bStr',
      3 => '$aStr − □ = $resultStr 일 때 □는?',
      4 => '□ − $bStr = $resultStr 일 때 □는?',
      5 => '${c.$1} $aStr${c.$2}에서 $bStr${c.$2}를 빼면 ${c.$3}는?',
      6 =>
        needsBorrow
            ? '받아내림이 있는 소수 뺄셈: $aStr − $bStr'
            : '소수 첫째 자리 맞추기: $aStr − $bStr',
      7 => '큰 수에서 작은 소수 빼기: $aStr − $bStr',
      8 => '$aStr에서 ${eulReul(bStr)} 빼면 얼마인가요?',
      _ => '두 소수의 차: $aStr, $bStr',
    };
    final answer = style == 3
        ? _decResult(b, 1)
        : style == 4
        ? _decResult(a, 1)
        : resultStr;
    return MathProblem(
      question: q,
      answer: answer,
      explanation:
          '$aStr − $bStr = $resultStr'
          '${needsBorrow ? ' (첫째 자리에서 10을 빌려 계산)' : ''}',
      horizontalLayout: true,
    );
  }

  MathProblem _decimalTwoOne() {
    final h = _random.nextInt(7) + 2;
    final t = _random.nextInt(9) + 1;
    final tenth = _random.nextInt(9) + 1;
    final a = (h * 10 + t) / 100;
    final b = tenth / 10;
    if (a <= b) return _decimalTwoOne();
    final result = a - b;
    final aStr = _decStr(a, 2);
    final bStr = _decStr(b, 1);
    final resultStr = _decStr(result, 2);
    final style = _random.nextInt(10);
    final c =
        _decimalWordContexts[_random.nextInt(_decimalWordContexts.length)];
    final needsBorrow = t < tenth;
    final q = switch (style) {
      0 => '$aStr − $bStr = ',
      1 => '□ = ?   $aStr − $bStr = □',
      2 => '둘째 자리 소수 − 한 자리 소수: $aStr − $bStr',
      3 => '자릿수 맞추기: $aStr − $bStr = ?',
      4 => '$aStr − □ = $resultStr 일 때 □는?',
      5 => '□ − $bStr = $resultStr 일 때 □는?',
      6 => '${c.$1} $aStr${c.$2} 중에서 $bStr${c.$2}를 사용했습니다. ${c.$3}는 얼마인가요?',
      7 =>
        needsBorrow
            ? '받아내림이 있는 소수 뺄셈: $aStr − $bStr'
            : '자릿수 맞춰 빼기: $aStr − $bStr',
      8 => '$aStr − $bStr = ?',
      _ => '$aStr에서 ${eulReul(bStr)} 뺀 값은 얼마인가요?',
    };
    final answer = style == 4
        ? bStr
        : style == 5
        ? aStr
        : resultStr;
    return MathProblem(
      question: q,
      answer: answer,
      explanation:
          '$aStr − $bStr = $resultStr\n'
          '소수 둘째 자리와 한 자리를 맞춰 뺍니다.',
      horizontalLayout: true,
    );
  }

  String _toMixed(int n, int d) {
    final g = gcd(n.abs(), d.abs());
    n = n ~/ g;
    d = d ~/ g;
    if (d < 0) {
      n = -n;
      d = -d;
    }
    if (d == 1) return '$n';
    if (n.abs() < d) return '$n/$d';
    final w = n ~/ d;
    final r = n.abs() % d;
    if (r == 0) return '$w';
    return '$w $r/$d';
  }

  MathProblem _sameDenomProperSub({required bool mustReduce}) {
    final d = _random.nextInt(19) + 2;
    var n1 = _random.nextInt(d - 1) + 1;
    var n2 = _random.nextInt(d - 1) + 1;
    if (n1 <= n2) {
      final t = n1;
      n1 = n2 + 1;
      n2 = t;
    }
    if (n1 >= d || gcd(n1, d) != 1 || gcd(n2, d) != 1) {
      return _sameDenomProperSub(mustReduce: mustReduce);
    }
    final diffN = n1 - n2;
    if (diffN <= 0) return _sameDenomProperSub(mustReduce: mustReduce);
    if (mustReduce && gcd(diffN, d) == 1) {
      return _sameDenomProperSub(mustReduce: mustReduce);
    }
    final ans = _toMixed(diffN, d);
    return _styledSameDenomSub(n1: n1, n2: n2, d: d, ans: ans, noReduce: false);
  }

  MathProblem _mixedNumberSub() {
    final d = _random.nextInt(10) + 2;
    var n1 = _random.nextInt(d - 1) + 1;
    var n2 = _random.nextInt(d - 1) + 1;
    if (gcd(n1, d) != 1 || gcd(n2, d) != 1) return _mixedNumberSub();
    var w1 = _random.nextInt(4) + 2;
    var w2 = _random.nextInt(3) + 1;
    if (w1 <= w2) w1 = w2 + 1;
    final borrow = n1 < n2;
    final leftN = w1 * d + n1;
    final rightN = w2 * d + n2;
    if (leftN <= rightN) return _mixedNumberSub();
    final ans = _toMixed(leftN - rightN, d);
    final a = '$w1 $n1/$d';
    final b = '$w2 $n2/$d';
    final expl = borrow
        ? '$a = ${w1 - 1} + ${n1 + d}/$d, ${n1 + d}/$d − $n2/$d = ${_toMixed(n1 + d - n2, d)}\n'
              '자연수 ${w1 - 1} − $w2 = ${w1 - 1 - w2}\n'
              '답: $ans'
        : '자연수끼리 $w1 − $w2 = ${w1 - w2}, 분수끼리 $n1/$d − $n2/$d = ${_toMixed(n1 - n2, d)}\n'
              '답: $ans';
    if (_random.nextInt(10) < 3) {
      const ctx = [('끈', 'm'), ('리본', 'm'), ('주스', 'L'), ('밀가루', 'kg')];
      final c = ctx[_random.nextInt(ctx.length)];
      return MathProblem(
        question:
            '${iGa(c.$1)} $a${c.$2} 있었는데 ${eulReul('$b${c.$2}')} 썼습니다. '
            '남은 ${eunNeun(c.$1)} 몇 ${c.$2}인가요?',
        answer: ans,
        explanation: expl,
      );
    }
    return MathProblem(
      question: '$a − $b = ?',
      answer: ans,
      explanation: expl,
      horizontalLayout: true,
    );
  }

  MathProblem _properFraction({required bool noReduce}) {
    final d = _random.nextInt(14) + 2;
    var n1 = _random.nextInt(d - 1) + 1;
    var n2 = _random.nextInt(d - 1) + 1;
    if (n1 <= n2) {
      final t = n1;
      n1 = n2 + 1;
      n2 = t;
    }
    // 2/2 같은 자연수 피연산자·약분 가능한 피연산자 제외
    if (n1 >= d || gcd(n1, d) != 1 || gcd(n2, d) != 1) {
      return _properFraction(noReduce: noReduce);
    }
    final diffN = n1 - n2;
    if (noReduce && gcd(diffN, d) != 1) {
      return _properFraction(noReduce: noReduce);
    }
    final ans = noReduce ? fractionString(diffN, d) : reducedFraction(diffN, d);
    return _styledSameDenomSub(
      n1: n1,
      n2: n2,
      d: d,
      ans: ans,
      noReduce: noReduce,
    );
  }

  MathProblem _improperFraction({required bool noReduce}) {
    final d = _random.nextInt(14) + 2;
    var n1 = _random.nextInt(d + 4) + d + 2;
    var n2 = _random.nextInt(d + 3) + d;
    if (n1 <= n2) n1 = n2 + 1;
    if (gcd(n1, d) != 1 || gcd(n2, d) != 1) {
      return _improperFraction(noReduce: noReduce);
    }
    final diffN = n1 - n2;
    if (noReduce && gcd(diffN, d) != 1) {
      return _improperFraction(noReduce: noReduce);
    }
    final ans = noReduce ? fractionString(diffN, d) : reducedFraction(diffN, d);
    return _styledImproperSub(n1: n1, n2: n2, d: d, ans: ans, diffN: diffN);
  }

  MathProblem _lcdFraction() {
    var d1 = _random.nextInt(15) + 2;
    var d2 = _random.nextInt(15) + 2;
    while (d2 == d1) {
      d2 = _random.nextInt(15) + 2;
    }
    // 초등: 통분하는 공통분모(최소공배수)도 20 이하
    if (lcm(d1, d2) > maxElementaryDenominator) return _lcdFraction();
    var n1 = _random.nextInt(d1 - 1) + 1;
    var n2 = _random.nextInt(d2 - 1) + 1;
    final common = lcm(d1, d2);
    final left = n1 * (common ~/ d1);
    final right = n2 * (common ~/ d2);
    if (left <= right) {
      n1 = n2 + 1;
      if (n1 >= d1) return _lcdFraction();
    }
    if (gcd(n1, d1) != 1 || gcd(n2, d2) != 1) return _lcdFraction();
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
    final left = n1 * m1;
    final right = n2 * m2;
    if (left <= right) return _lcdFraction();
    final diffN = left - right;
    final ans = noReduce
        ? fractionString(diffN, common)
        : reducedFraction(diffN, common);
    return _styledLcdSub(
      n1: n1,
      d1: d1,
      n2: n2,
      d2: d2,
      common: common,
      left: left,
      right: right,
      ans: ans,
      noReduce: noReduce,
    );
  }

  MathProblem _styledSameDenomSub({
    required int n1,
    required int n2,
    required int d,
    required String ans,
    required bool noReduce,
  }) {
    final f1 = fractionString(n1, d);
    final f2 = fractionString(n2, d);
    final diffN = n1 - n2;
    final style = ElementaryProblemGuidelines.pickStyle(_random);
    final q = switch (style) {
      0 => '$f1 − $f2 = ',
      1 => '분모가 같은 분수 뺄셈: $f1 − $f2',
      2 => '□ = ?   $f1 − $f2 = □',
      3 => '$f1 − □ = $ans 일 때 □는?',
      4 => '□ − $f2 = $ans 일 때 □는?',
      5 => ElementaryProblemGuidelines.fractionSubSentence(
        _random,
        f1,
        f2,
        wholeOk: n1 <= d,
      ),
      6 => '$f1 − $f2의 분자 차는? (분모 $d)',
      7 => '큰 분수에서 작은 분수: $f1, $f2',
      8 => noReduce ? '약분하지 말고: $f1 − $f2 = ?' : '$f1 − $f2을 계산하여 기약분수로 나타내세요.',
      _ => noReduce ? '약분하지 말고: $f1 − $f2' : '기약분수로: $f1 − $f2',
    };
    final answer = switch (style) {
      3 => f2,
      4 => f1,
      5 => ans,
      6 => '$diffN',
      _ => ans,
    };
    final raw = fractionString(diffN, d);
    final reduceNote = noReduce || raw == ans ? '' : ' (기약분수)';
    return MathProblem(
      question: q,
      answer: answer,
      explanation:
          '$f1 − $f2 = $raw${raw == ans ? '' : ' = $ans'}$reduceNote\n'
          '왜? 분모가 같으면 분자끼리 뺍니다.',
      horizontalLayout: style < 6,
    );
  }

  MathProblem _styledImproperSub({
    required int n1,
    required int n2,
    required int d,
    required String ans,
    required int diffN,
  }) {
    final f1 = fractionString(n1, d);
    final f2 = fractionString(n2, d);
    final style = ElementaryProblemGuidelines.pickStyle(_random);
    final q = switch (style) {
      0 => '$f1 − $f2 = ',
      1 => '가분수 뺄셈: $f1 − $f2',
      2 => '□ = ?   $f1 − $f2 = □',
      3 => '$f1 − □ = $ans 일 때 □는?',
      4 => '□ − $f2 = $ans 일 때 □는?',
      5 => ElementaryProblemGuidelines.fractionSubSentence(
        _random,
        f1,
        f2,
        wholeOk: false,
      ),
      6 => '$f1 − $f2의 분자 차는?',
      7 => '분모가 $d인 가분수 뺄셈: $f1, $f2',
      8 => '가분수 결과: $f1 − $f2 = ?',
      _ => '큰 가분수 − 작은 가분수: $f1 − $f2',
    };
    final answer = switch (style) {
      3 => f2,
      4 => f1,
      5 => ans,
      6 => '$diffN',
      _ => ans,
    };
    return MathProblem(
      question: q,
      answer: answer,
      explanation:
          '$f1 − $f2 = ${fractionString(diffN, d)}'
          '${fractionString(diffN, d) == ans ? '' : ' = $ans'}\n'
          '왜? 가분수도 분모가 같으면 분자끼리 뺍니다.',
      horizontalLayout: style < 6,
    );
  }

  MathProblem _styledLcdSub({
    required int n1,
    required int d1,
    required int n2,
    required int d2,
    required int common,
    required int left,
    required int right,
    required String ans,
    required bool noReduce,
  }) {
    final f1 = fractionString(n1, d1);
    final f2 = fractionString(n2, d2);
    final conv1 = fractionString(left, common);
    final conv2 = fractionString(right, common);
    final style = ElementaryProblemGuidelines.pickStyle(_random);
    final q = switch (style) {
      0 => '$f1 − $f2 = ',
      1 => '통분 후 빼기: $f1 − $f2 (최소공배수 $common)',
      2 => '□ = ?   $f1 − $f2 = □',
      3 => '$f1 − □ = $ans 일 때 □는?',
      4 => '□ − $f2 = $ans 일 때 □는?',
      5 => ElementaryProblemGuidelines.fractionSubSentence(
        _random,
        f1,
        f2,
        wholeOk: n1 < d1,
      ),
      // 통분한 식은 원래 분수와 함께 보여 줌 (6/9처럼 약분되는 분수 단독 노출 방지)
      6 => '$f1 − $f2 = $conv1 − $conv2 = ?',
      7 => '분모가 다른 분수: $f1 − $f2',
      8 => '최소공배수 $common 으로 통분 후 빼기: $f1 − $f2',
      _ => '큰 분수에서 작은 분수 빼기: $f1, $f2',
    };
    final answer = switch (style) {
      3 => f2,
      4 => f1,
      5 => ans,
      _ => ans,
    };
    final raw = fractionString(left - right, common);
    final reduceNote = noReduce || raw == ans ? '' : ' (기약분수)';
    final convs = [
      if (conv1 != f1) '$f1 = $conv1',
      if (conv2 != f2) '$f2 = $conv2',
    ].join(', ');
    return MathProblem(
      question: q,
      answer: answer,
      explanation:
          '통분(최소공배수 $common): $convs\n'
          '$conv1 − $conv2 = $raw${raw == ans ? '' : ' = $ans'}$reduceNote\n'
          '왜? 분모를 같게 맞춘 뒤 분자끼리 뺍니다.',
      horizontalLayout: style < 6,
    );
  }
}
