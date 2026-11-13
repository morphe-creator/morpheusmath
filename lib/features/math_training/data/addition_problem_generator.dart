import 'dart:math';

import 'package:morpheusmath/features/math_training/data/elementary_problem_guidelines.dart';
import 'package:morpheusmath/features/math_training/domain/korean_josa.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

class AdditionProblemGenerator {
  AdditionProblemGenerator({Random? random}) : _random = random ?? Random();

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
      levelId == 'add_16' ||
      levelId == 'add_17' ||
      levelId == 'add_18' ||
      levelId == 'add_19' ||
      levelId == 'add_13' ||
      levelId == 'add_14' ||
      levelId == 'add_15';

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
    'add_16' => _sameDenomProperAdd(mustReduce: false),
    'add_17' => _improperFraction(noReduce: true),
    'add_18' => _sameDenomProperAdd(mustReduce: true),
    'add_19' => _lcdFraction(),
    'add_20' => _mixedNumberAdd(),
    _ => null,
  };

  MathProblem _oneDigitNoCarry() {
    final a = _random.nextInt(8) + 1;
    final b = _random.nextInt(9 - a) + 1;
    final sum = a + b;

    // 어린 학생들을 위한 시각적 도움: A + B 를 두 그룹의 서로 다른 동물로 시각화
    // A 그룹 (위) + B 그룹 (아래)
    final firstAnimal = _random.nextBool() ? 'cat' : 'dog';
    final secondAnimal = firstAnimal == 'cat' ? 'dog' : 'cat';

    final visual = AnimalCounterVisual(
      count: a,
      animal: firstAnimal,
      secondCount: b,
      secondAnimal: secondAnimal,
    );

    return MathProblem(
      question: '$a + $b = ',
      answer: '$sum',
      explanation: '$a + $b = $sum',
      animalCounter: visual,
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

    final firstAnimal = _random.nextBool() ? 'cat' : 'dog';
    final secondAnimal = firstAnimal == 'cat' ? 'dog' : 'cat';

    final visual = AnimalCounterVisual(
      count: a,
      animal: firstAnimal,
      secondCount: b,
      secondAnimal: secondAnimal,
    );

    return MathProblem(
      question: '$a + $b = ',
      answer: '$sum',
      explanation: '$a + $b = $sum',
      animalCounter: visual,
    );
  }

  // (두 번째도 동일: 초기 문제는 수직선으로 대체)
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

  static const _decimalWordContexts = [
    ('사과', 'kg', '무게'),
    ('물', 'L', '양'),
    ('리본', 'm', '길이'),
    ('주스', 'L', '양'),
    ('철사', 'm', '길이'),
    ('밀가루', 'kg', '양'),
    ('설탕', 'kg', '무게'),
    ('우유', 'L', '양'),
  ];

  String _decStr(double v, int places) => formatDecimal(v, places);

  /// 결과(정답) 표기: 끝자리 0 제거 (14.0 → 14). 정답 비교는 14와 14.0을 같게 봅니다.
  String _decResult(double v, int places) {
    final s = formatDecimal(v, places);
    if (!s.contains('.')) return s;
    return s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

  MathProblem _decimalWhole() {
    final whole = _random.nextInt(88) + 2;
    final tenth = _random.nextInt(9) + 1;
    final b = tenth / 10;
    final sum = whole + b;
    final bStr = _decStr(b, 1);
    final sumStr = _decStr(sum, 1);
    final style = _random.nextInt(10);
    final c = _decimalWordContexts[_random.nextInt(_decimalWordContexts.length)];
    final q = switch (style) {
      0 => '$whole + $bStr = ',
      1 => '$bStr + $whole = ',
      2 => '□ = ?   $whole + $bStr = □',
      3 => '자연수 $whole에 소수 ${eulReul(bStr)} 더하면 얼마인가요?',
      4 => '$whole + □ = $sumStr 일 때 □는?',
      5 => '□ + $bStr = $sumStr 일 때 □는?',
      6 => '${c.$1} $whole${c.$2}에 $bStr${c.$2}를 더하면 ${c.$3}는 얼마인가요?',
      7 => '$whole + 0.$tenth의 값은 얼마인가요?',
      8 => '소수점 아래 한 자리 ${eulReul(bStr)} 자연수 $whole에 더하면 얼마인가요?',
      _ => '${gwaWa('$whole')} ${eunNeun(bStr)} 합은 얼마인가요?',
    };
    final answer = style == 4
        ? bStr
        : style == 5
        ? '$whole'
        : sumStr;
    return MathProblem(
      question: q,
      answer: answer,
      explanation: '$whole + $bStr = $sumStr',
      horizontalLayout: style < 7,
    );
  }

  MathProblem _decimalOnePlace() {
    final aT = _random.nextInt(9) + 1;
    final aO = _random.nextInt(9) + 1;
    final bT = _random.nextInt(9) + 1;
    final bO = _random.nextInt(9) + 1;
    final a = (aT * 10 + aO) / 10;
    final b = (bT * 10 + bO) / 10;
    final sum = a + b;
    final aStr = _decStr(a, 1);
    final bStr = _decStr(b, 1);
    final sumStr = _decResult(sum, 1);
    final style = _random.nextInt(12);
    final c = _decimalWordContexts[_random.nextInt(_decimalWordContexts.length)];
    final needsCarry = (aO + bO) >= 10;
    if (style == 10 || style == 11) {
      final cT = _random.nextInt(8) + 1;
      final cO = _random.nextInt(9) + 1;
      final cVal = (cT * 10 + cO) / 10;
      final cStr = _decStr(cVal, 1);
      final total = a + b + cVal;
      final totalStr = _decResult(total, 1);
      if (style == 11) {
        return MathProblem(
          question: '${c.$1} $aStr, $bStr, $cStr${c.$2}를 모두 더하면 ${c.$3}는?',
          answer: totalStr,
          explanation: '$aStr + $bStr + $cStr = $totalStr',
          horizontalLayout: true,
        );
      }
      return MathProblem(
        question: '$aStr + $bStr + $cStr = ',
        answer: totalStr,
        explanation: '$aStr + $bStr + $cStr = $totalStr',
        horizontalLayout: true,
      );
    }
    final q = switch (style) {
      0 => '$aStr + $bStr = ',
      1 => '$bStr + $aStr = ',
      2 => '□ = ?   $aStr + $bStr = □',
      3 => '한 자리 소수끼리: $aStr + $bStr',
      4 => '$aStr + □ = $sumStr 일 때 □는?',
      5 => '□ + $bStr = $sumStr 일 때 □는?',
      6 => '${c.$1} $aStr${c.$2}와 $bStr${c.$2}를 합치면 ${c.$3}는?',
      7 => needsCarry
          ? '받아올림이 있는 소수 덧셈: $aStr + $bStr'
          : '소수 첫째 자리 맞추기: $aStr + $bStr',
      8 => '같은 자릿수에 맞춰 더하기: $aStr + $bStr = ?',
      _ => '두 소수의 합: $aStr, $bStr',
    };
    final answer = style == 4
        ? _decResult(b, 1)
        : style == 5
        ? _decResult(a, 1)
        : sumStr;
    return MathProblem(
      question: q,
      answer: answer,
      explanation: '$aStr + $bStr = $sumStr'
          '${needsCarry ? ' (첫째 자리 합이 10 이상이면 받아올림)' : ''}',
      horizontalLayout: true,
    );
  }

  MathProblem _decimalTwoOne() {
    final h = _random.nextInt(8) + 1;
    final t = _random.nextInt(9) + 1;
    final tenth = _random.nextInt(9) + 1;
    final a = (h * 10 + t) / 100;
    final b = tenth / 10;
    final sum = a + b;
    final aStr = _decStr(a, 2);
    final bStr = _decStr(b, 1);
    final sumStr = _decStr(sum, 2);
    final style = _random.nextInt(10);
    final c = _decimalWordContexts[_random.nextInt(_decimalWordContexts.length)];
    final q = switch (style) {
      0 => '$aStr + $bStr = ',
      1 => '$bStr + $aStr = ',
      2 => '□ = ?   $aStr + $bStr = □',
      3 => '둘째 자리 소수 + 한 자리 소수: $aStr + $bStr',
      4 => '자릿수 맞추기: $aStr + $bStr = ?',
      5 => '$aStr + □ = $sumStr 일 때 □는?',
      6 => '□ + $bStr = $sumStr 일 때 □는?',
      7 => '${c.$1} $aStr${c.$2}에 $bStr${c.$2}를 더하면?',
      8 => '$aStr + $bStr = ? (소수 두 자리 + 소수 한 자리)',
      _ => '${gwaWa(aStr)} ${eulReul(bStr)} 더한 값은 얼마인가요?',
    };
    final answer = style == 5
        ? bStr
        : style == 6
        ? aStr
        : sumStr;
    return MathProblem(
      question: q,
      answer: answer,
      explanation: '$aStr + $bStr = $sumStr\n'
          '소수 둘째 자리와 한 자리를 맞춰 더합니다.',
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

  /// 같은 분모 진분수 덧셈. [mustReduce]이면 결과를 약분하는 문항만.
  MathProblem _sameDenomProperAdd({required bool mustReduce}) {
    final d = _random.nextInt(19) + 2;
    final n1 = _random.nextInt(d - 1) + 1;
    final n2 = _random.nextInt(d - 1) + 1;
    if (gcd(n1, d) != 1 || gcd(n2, d) != 1) {
      return _sameDenomProperAdd(mustReduce: mustReduce);
    }
    final sumN = n1 + n2;
    if (mustReduce) {
      if (sumN >= d || gcd(sumN, d) == 1) {
        return _sameDenomProperAdd(mustReduce: mustReduce);
      }
    }
    final ans = _toMixed(sumN, d);
    final mixed = sumN > d;
    return _styledSameDenomAdd(
      n1: n1,
      n2: n2,
      d: d,
      ans: ans,
      noReduce: false,
      mixedPrompt: mixed,
    );
  }

  MathProblem _mixedNumberAdd() {
    final d = _random.nextInt(10) + 2;
    var n1 = _random.nextInt(d - 1) + 1;
    var n2 = _random.nextInt(d - 1) + 1;
    if (gcd(n1, d) != 1 || gcd(n2, d) != 1) return _mixedNumberAdd();
    final w1 = _random.nextInt(4) + 1;
    final w2 = _random.nextInt(3) + 1;
    final sumN = w1 * d + n1 + w2 * d + n2;
    final ans = _toMixed(sumN, d);
    final a = '$w1 $n1/$d';
    final b = '$w2 $n2/$d';
    final fracSum = n1 + n2;
    final carry = fracSum >= d ? 1 : 0;
    final fracN = carry == 1 ? fracSum - d : fracSum;
    final expl =
        '자연수끼리 $w1 + $w2 = ${w1 + w2}, 분수끼리 $n1/$d + $n2/$d = ${_toMixed(fracSum, d)}\n'
        '${carry == 1 ? '${w1 + w2} + ${_toMixed(fracN + d, d)} = $ans' : '${w1 + w2} + ${_toMixed(fracN, d)} = $ans'}\n'
        '답: $ans';
    if (_random.nextInt(10) < 3) {
      const ctx = [
        ('끈', 'm'),
        ('리본', 'm'),
        ('주스', 'L'),
        ('밀가루', 'kg'),
      ];
      final c = ctx[_random.nextInt(ctx.length)];
      return MathProblem(
        question:
            '${iGa(c.$1)} $a${c.$2} 있었고 ${eulReul('$b${c.$2}')} 더했습니다. '
            '모두 몇 ${c.$2}인가요?',
        answer: ans,
        explanation: expl,
      );
    }
    return MathProblem(
      question: '$a + $b = ?',
      answer: ans,
      explanation: expl,
      horizontalLayout: true,
    );
  }

  MathProblem _improperFraction({required bool noReduce}) {
    final d = _random.nextInt(14) + 2;
    var n1 = _random.nextInt(d + 4) + d;
    var n2 = _random.nextInt(d + 4) + d;
    if (n1 <= d) n1 = d + 1;
    if (n2 <= d) n2 = d + 1;
    if (gcd(n1, d) != 1 || gcd(n2, d) != 1) {
      return _improperFraction(noReduce: noReduce);
    }
    final sumN = n1 + n2;
    if (noReduce && gcd(sumN, d) != 1) {
      return _improperFraction(noReduce: noReduce);
    }
    final ans = noReduce ? fractionString(sumN, d) : reducedFraction(sumN, d);
    return _styledImproperAdd(n1: n1, n2: n2, d: d, ans: ans, sumN: sumN);
  }

  MathProblem _lcdFraction() {
    final d1 = _random.nextInt(15) + 2;
    var d2 = _random.nextInt(15) + 2;
    while (d2 == d1) {
      d2 = _random.nextInt(15) + 2;
    }
    if (lcm(d1, d2) > maxElementaryDenominator) return _lcdFraction();
    final n1 = _random.nextInt(d1 - 1) + 1;
    final n2 = _random.nextInt(d2 - 1) + 1;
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
    final sumN = n1 * m1 + n2 * m2;
    final ans = noReduce
        ? fractionString(sumN, common)
        : reducedFraction(sumN, common);
    return _styledLcdAdd(
      n1: n1,
      d1: d1,
      n2: n2,
      d2: d2,
      common: common,
      m1: m1,
      m2: m2,
      ans: ans,
      noReduce: noReduce,
    );
  }

  MathProblem _styledSameDenomAdd({
    required int n1,
    required int n2,
    required int d,
    required String ans,
    required bool noReduce,
    bool mixedPrompt = false,
  }) {
    final f1 = fractionString(n1, d);
    final f2 = fractionString(n2, d);
    final sumN = n1 + n2;
    final tag = mixedPrompt ? ' (대분수로)' : '';
    final style = ElementaryProblemGuidelines.pickStyle(_random);
    final q = switch (style) {
      0 => '$f1 + $f2 = ?$tag',
      1 => '$f2 + $f1 = ?$tag',
      2 => '□ = ?   $f1 + $f2 = □$tag',
      3 => '분모가 같은 분수 덧셈: $f1 + $f2$tag',
      4 => '$f1 + □ = $ans 일 때 □는?',
      5 => '□ + $f2 = $ans 일 때 □는?',
      6 => ElementaryProblemGuidelines.fractionAddSentence(
        _random,
        f1,
        f2,
        wholeOk: sumN <= d,
      ),
      7 => '$f1 + $f2의 분자 합은? (분모 $d)',
      8 => '두 분수의 합: $f1, $f2$tag',
      _ => mixedPrompt
          ? '$f1 + $f2 = ? (대분수로)'
          : (noReduce
              ? '약분하지 말고 더하기: $f1 + $f2'
              : '기약분수로: $f1 + $f2'),
    };
    final answer = switch (style) {
      4 => f2,
      5 => f1,
      6 => ans,
      7 => '$sumN',
      _ => ans,
    };
    final raw = fractionString(sumN, d);
    final reduceNote = noReduce || raw == ans ? '' : ' (기약분수로 약분)';
    return MathProblem(
      question: q,
      answer: answer,
      explanation: '$f1 + $f2 = $raw${raw == ans ? '' : ' = $ans'}$reduceNote\n'
          '왜? 분모가 같으면 분자끼리 더합니다.',
      horizontalLayout: style < 7,
    );
  }

  MathProblem _styledImproperAdd({
    required int n1,
    required int n2,
    required int d,
    required String ans,
    required int sumN,
  }) {
    final f1 = fractionString(n1, d);
    final f2 = fractionString(n2, d);
    final style = ElementaryProblemGuidelines.pickStyle(_random);
    final q = switch (style) {
      0 => '$f1 + $f2 = ',
      1 => '가분수 덧셈: $f1 + $f2',
      2 => '□ = ?   $f1 + $f2 = □',
      3 => '$f2 + $f1 = ? (순서 바꿔도 같음)',
      4 => '$f1 + □ = $ans 일 때 □는?',
      5 => '□ + $f2 = $ans 일 때 □는?',
      6 => ElementaryProblemGuidelines.fractionAddSentence(
        _random,
        f1,
        f2,
        wholeOk: false,
      ),
      7 => '$f1 + $f2의 분자 합은?',
      8 => '분모가 $d인 가분수 두 개의 합: $f1, $f2',
      _ => '가분수 결과: $f1 + $f2 = ?',
    };
    final answer = switch (style) {
      4 => f2,
      5 => f1,
      6 => ans,
      7 => '$sumN',
      _ => ans,
    };
    return MathProblem(
      question: q,
      answer: answer,
      explanation: '$f1 + $f2 = ${fractionString(sumN, d)}'
          '${fractionString(sumN, d) == ans ? '' : ' = $ans'}\n'
          '왜? 가분수도 분모가 같으면 분자끼리 더합니다.',
      horizontalLayout: style < 7,
    );
  }

  MathProblem _styledLcdAdd({
    required int n1,
    required int d1,
    required int n2,
    required int d2,
    required int common,
    required int m1,
    required int m2,
    required String ans,
    required bool noReduce,
  }) {
    final f1 = fractionString(n1, d1);
    final f2 = fractionString(n2, d2);
    final conv1 = fractionString(n1 * m1, common);
    final conv2 = fractionString(n2 * m2, common);
    final style = ElementaryProblemGuidelines.pickStyle(_random);
    final q = switch (style) {
      0 => '$f1 + $f2 = ',
      1 => '$f2 + $f1 = ',
      2 => '□ = ?   $f1 + $f2 = □',
      3 => '통분 후 더하기: $f1 + $f2 (최소공배수 $common)',
      4 => '$f1 + □ = $ans 일 때 □는?',
      5 => '□ + $f2 = $ans 일 때 □는?',
      6 => ElementaryProblemGuidelines.fractionAddSentence(
        _random,
        f1,
        f2,
        wholeOk: n1 * m1 + n2 * m2 <= common,
      ),
      // 통분한 식은 원래 분수와 함께 보여 줌 (3/6처럼 약분되는 분수 단독 노출 방지)
      7 => '$f1 + $f2 = $conv1 + $conv2 = ?',
      8 => '분모가 다른 분수: $f1 + $f2',
      _ => '최소공배수 $common 으로 통분: $f1 + $f2',
    };
    final answer = switch (style) {
      4 => f2,
      5 => f1,
      6 => ans,
      _ => ans,
    };
    final raw = fractionString(n1 * m1 + n2 * m2, common);
    final reduceNote = noReduce || raw == ans ? '' : ' (기약분수)';
    final convs = [
      if (conv1 != f1) '$f1 = $conv1',
      if (conv2 != f2) '$f2 = $conv2',
    ].join(', ');
    return MathProblem(
      question: q,
      answer: answer,
      explanation: '통분(최소공배수 $common): $convs\n'
          '$conv1 + $conv2 = $raw${raw == ans ? '' : ' = $ans'}$reduceNote\n'
          '왜? 분모를 같게 맞춘 뒤 분자끼리 더합니다.',
      horizontalLayout: style < 7,
    );
  }
}

final additionProblemGeneratorProvider = AdditionProblemGenerator();
