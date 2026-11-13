import 'dart:math';

import 'package:morpheusmath/features/math_training/data/elementary_problem_guidelines.dart';
import 'package:morpheusmath/features/math_training/domain/korean_josa.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

class ElementaryFoundationProblemGenerator {
  // 100의 약수이면서 초등 분모 상한(20) 이하 → 소수 둘째 자리 이내로 딱 떨어짐
  static const _denominatorsDividing100 = [2, 4, 5, 10, 20];

  List<MathProblem> generate(String levelId, int count) {
    if (!levelId.startsWith('E-')) return const [];
    if (_avoidsConsecutiveDuplicate(levelId)) {
      return _generateWithoutConsecutiveDuplicate(levelId, count);
    }
    return [for (var i = 0; i < count; i++) ?_generateOne(levelId, i)];
  }

  List<MathProblem> _generateWithoutConsecutiveDuplicate(
    String levelId,
    int count,
  ) {
    final problems = <MathProblem>[];
    String? lastQuestion;
    for (var i = 0; i < count; i++) {
      MathProblem? problem;
      for (var attempt = 0;
          attempt < ElementaryProblemGuidelines.maxDuplicateRetries;
          attempt++) {
        final r = Random(_seed(levelId) + i * 97 + attempt * 13);
        problem = _generateOne(levelId, i, r: r);
        if (problem != null && problem.question != lastQuestion) break;
      }
      if (problem != null) {
        problems.add(problem);
        lastQuestion = problem.question;
      }
    }
    return problems;
  }

  bool _avoidsConsecutiveDuplicate(String levelId) {
    if (levelId == 'E-NUM-03' ||
        levelId == 'E-NUM-07' ||
        levelId == 'E-NUM-08') {
      return true;
    }
    return levelId.startsWith('E-FM-') ||
        levelId.startsWith('E-FD-') ||
        levelId.startsWith('E-DM-') ||
        levelId.startsWith('E-DD-') ||
        levelId.startsWith('E-ADD-') ||
        levelId.startsWith('E-SUB-') ||
        levelId == 'E-MUL-10' ||
        levelId == 'E-DIV-10' ||
        levelId.startsWith('E-INEQ-') ||
        levelId.startsWith('E-RT-') ||
        levelId.startsWith('E-PCT-');
  }

  MathProblem? _generateOne(String levelId, int offset, {Random? r}) {
    r ??= Random(_seed(levelId) + offset * 97);
    return switch (levelId) {
      'E-NUM-01' => _largePlaceValue(r),
      'E-NUM-02' => _decimalPlaceValue(r),
      'E-NUM-03' => _fractionDecimalConvert(r),
      'E-NUM-07' => _mixedNumberToDecimal(r),
      'E-NUM-08' => _improperFractionToDecimal(r),
      'E-NUM-04' => _negativeNumberLine(r),
      'E-NUM-05' => _absoluteValue(r),
      'E-NUM-06' => _compareNumbers(r),
      'E-ADD-20' => _strategicAddition(r),
      'E-SUB-20' => _strategicSubtraction(r),
      'E-ADD-21' => _parenthesesAddSub(r),
      'E-ADD-22' => _additionProperties(r),
      'E-ADD-23' => _longAddSub(r),
      'E-ADD-24' => _wordAddSub(r),
      'E-ADD-25' => _carryingAdditionVisual(r),
      'E-ADD-26' => _carryingAdditionPractice(r),
      'E-ADD-27' => _carryingAdditionReduceVisual(r),
      'E-ADD-28' => _carryingAdditionMental(r),
      'E-SUB-21' => _borrowingSubtractionVisual(r),
      'E-SUB-22' => _borrowingSubtractionPractice(r),
      'E-SUB-23' => _borrowingSubtractionReduceVisual(r),
      'E-MUL-10' => _multiDigitMultiplication(r),
      'E-DIV-10' => _divisionWithRemainder(r),
      'E-MUL-11' => _divisorMultiple(r),
      'E-MUL-12' => _gcdLcm(r),
      'E-PAT-01' => _nextPattern(r),
      'E-PAT-02' => _patternExpression(r),
      'E-TRI-01' => _choice(
        question: '삼각형은 꼭짓점이 몇 개인가요?',
        answerIndex: 2,
        options: const ['2개', '3개', '4개', '5개'],
        explanation: '삼각형은 3개의 꼭짓점, 3개의 변, 3개의 각으로 이루어집니다.',
      ),
      'E-TRI-02' => _triangleAngleSum(r),
      'E-TRI-03' => _choice(
        question: '세 변의 길이가 모두 같은 삼각형은 무엇인가요?',
        answerIndex: 2,
        options: const ['이등변삼각형', '정삼각형', '직각삼각형', '둔각삼각형'],
        explanation: '세 변이 모두 같으면 정삼각형입니다.',
      ),
      'E-TRI-04' => _choice(
        question: '한 각이 90도인 삼각형을 무엇이라고 하나요?',
        answerIndex: 2,
        options: const ['예각삼각형', '직각삼각형', '둔각삼각형', '정삼각형'],
        explanation: '90도인 각이 있으면 직각삼각형입니다.',
      ),
      'E-TRI-05' => _triangleInequality(r),
      'E-TRI-06' => _trianglePerimeter(r),
      'E-TRI-07' => _triangleArea(r),
      'E-TRI-08' => _choice(
        question: '한 변의 길이가 5cm인 정삼각형을 그리려면 나머지 두 변은 각각 몇 cm여야 하나요?',
        answerIndex: 3,
        options: const ['3cm', '4cm', '5cm', '6cm'],
        explanation: '정삼각형은 세 변의 길이가 모두 같습니다.',
      ),
      // 분수·소수 곱셈·나눗셈 (16 levels, 50+ variants each target)
      'E-FM-01' => _fractionMulNaturalProper(r),
      'E-FM-07' => _fractionMulUnitNatural(r),
      'E-FM-02' => _fractionMulNaturalImproper(r),
      'E-FM-03' => _fractionMulProperProperNoSimplify(r),
      'E-FM-04' => _fractionMulProperProperSimplify(r),
      'E-FM-05' => _fractionMulMixedNatural(r),
      'E-FM-06' => _fractionMulWordProblem(r),
      'E-FD-01' => _fractionDivNaturalProper(r),
      'E-FD-02' => _fractionDivProperNatural(r),
      'E-FD-03' => _fractionDivImproperNatural(r),
      'E-FD-04' => _fractionDivBasic(r),
      'E-FD-05' => _fractionDivSimplify(r),
      'E-FD-06' => _fractionDivWordProblem(r),
      'E-DM-01' => _decimalMulNatural(r),
      'E-DM-02' => _decimalMulOnePlace(r),
      'E-DM-03' => _decimalMulTwoPlaces(r),
      'E-DD-01' => _decimalDivNatural(r),
      'E-DD-02' => _decimalDivByDecimal(r),
      'E-DD-03' => _decimalDivBasic(r),
      // 비와 비율 + 백분율 보강 (소인수분해 제외)
      'E-RT-01' => _ratioBasic(r),
      'E-RT-02' => _equivalentRatio(r),
      'E-RT-03' => _proportionBasic(r),
      'E-RT-04' => _ratioDistribution(r),
      'E-RT-05' => _ratioWordProblem(r),
      'E-PCT-01' => _percentConcept(r),
      'E-PCT-02' => _percentDiscount(r),
      'E-PCT-03' => _percentIncrease(r),
      'E-PCT-04' => _percentConcentration(r),
      'E-PCT-05' => _percentWordProblem(r),
      'E-PCT-06' => _percentConvert(r),
      'E-RT-06' => _advancedProportionWord(r),
      'E-RT-07' => _ratioSpeedConcentration(r),
      'E-RT-08' => _mapScaleDistance(r),
      'E-RT-09' => _advancedDistribution(r),
      'E-RT-10' => _ratioComprehensive(r),
      'E-RT-11' => _ratioSpeedTimeDistance(r),
      'E-RT-12' => _ratioFinalWord(r),
      'E-PCT-07' => _percentError(r),
      'E-PCT-08' => _successivePercent(r),
      'E-PCT-09' => _percentOriginalPrice(r),
      'E-PCT-10' => _percentIncreaseThenDiscount(r),
      'E-PCT-11' => _percentComparison(r),
      'E-PCT-12' => _percentAccuracyError(r),
      'E-PCT-13' => _percentRealLifeComprehensive(r),
      'E-PCT-14' => _percentRatioConnection(r),
      // 식 만들기 + 변수 대입 (문장 → 식 보강)
      'E-EX-01' => _expressionFromSentence(r),
      'E-EX-02' => _substitutionGuided(r),
      'E-EX-03' => _substitutionCalculate(r),
      'E-EX-04' => _complexExpressionAndSub(r),
      'E-EX-05' => _expressionWordProblem(r),
      'E-EX-06' => _multiStepExpression(r),
      'E-EX-07' => _orderOfOperations(r),
      'E-EX-08' => _expressionStructure(r),
      'E-EX-09' => _createExpressionVarious(r),
      'E-EX-10' => _compareAfterSubstitution(r),
      'E-EX-11' => _expressionSentenceCorrespondence(r),
      'E-EX-12' => _complexSentenceToExpression(r),
      'E-EX-13' => _simplifyAfterSubstitute(r),
      'E-EX-14' => _comprehensiveExpressionProblem(r),
      'E-EX-15' => _expressionEquality(r),
      'E-EX-16' => _workingBackwards(r),
      'E-EX-17' => _dailyLifeMultiStep(r),
      'E-EX-18' => _expressionTableGraph(r),
      'E-EX-19' => _findMatchingExpression(r),
      'E-EX-20' => _finalComprehensiveExpression(r),
      // E-EQ ↔ E-EX 브릿지
      'E-EQ-01' => _boxAdd(r),
      'E-EQ-02' => _boxSub(r),
      'E-EQ-03' => _boxMul(r),
      'E-EQ-04' => _boxDiv(r),
      'E-EQ-05' => _boxDoubleAdd(r),
      'E-EQ-06' => _twoBoxEquation(r),
      'E-EQ-07' => _boxToLetter(r),
      'E-EQ-08' => _letterToBox(r),
      'E-EQ-09' => _mixedBoxLetter(r),
      'E-EQ-10' => _boxAdd(r, tier: 2),
      'E-EQ-11' => _boxSub(r, tier: 2),
      'E-EQ-12' => _boxMul(r, tier: 2),
      'E-EQ-13' => _wordBoxAddPencil(r, offset),
      'E-EQ-14' => _wordBoxSubEraser(r, offset),
      'E-EQ-15' => _wordBoxMulPeople(r, offset),
      'E-EQ-16' => _wordBoxDivBook(r, offset),
      'E-EQ-17' => _wordBoxMixedApple(r, offset),
      // 대소비교 부등식 (E-INEQ)
      'E-INEQ-01' => _inequalityOnesPlace(r),
      'E-INEQ-02' => _inequalityTensPlace(r),
      'E-INEQ-03' => _inequalityHundredsPlace(r),
      'E-INEQ-04' => _inequalityAdditionCompare(r),
      'E-INEQ-05' => _inequalitySubtractionCompare(r),
      'E-INEQ-06' => _inequalityMultiplicationCompare(r),
      'E-INEQ-07' => _inequalityDivisionCompare(r),
      _ => null,
    };
  }

  MathProblem _largePlaceValue(Random r) {
    final places = const [
      (10000, '만'),
      (100000, '십만'),
      (1000000, '백만'),
      (10000000, '천만'),
      (100000000, '억'),
      (1000000000, '십억'),
      (10000000000, '백억'),
      (100000000000, '천억'),
      (1000000000000, '조'),
    ];
    final selected = places[r.nextInt(places.length)];
    final digit = r.nextInt(9) + 1;
    final number = _numberWithDigitAtPlace(
      digit: digit,
      place: selected.$1,
      random: r,
    );
    final answer = _koreanPlaceValue(digit, selected.$1);
    final optionSet = <String>{answer};
    final shuffledPlaces = [...places]..shuffle(r);
    for (final place in shuffledPlaces) {
      optionSet.add(_koreanPlaceValue(digit, place.$1));
      if (optionSet.length >= 4) break;
    }
    final options = optionSet.toList()..shuffle(r);
    return _choice(
      question: '${_formatLargeNumber(number)}에서 숫자 $digit은 어느 자리의 값인가요?',
      answerIndex: options.indexOf(answer) + 1,
      options: options,
      explanation: '숫자 $digit은 ${selected.$2} 자리에 있으므로 $answer을 나타냅니다.',
    );
  }

  int _numberWithDigitAtPlace({
    required int digit,
    required int place,
    required Random random,
  }) {
    var number = digit * place;
    for (final p in const [
      1000000000000,
      100000000000,
      10000000000,
      1000000000,
      100000000,
      10000000,
      1000000,
      100000,
      10000,
      1000,
      100,
      10,
      1,
    ]) {
      if (p == place) continue;
      var d = random.nextInt(10);
      if (d == digit) {
        d = (d + 1) % 10;
      }
      number += d * p;
    }
    return number;
  }

  String _koreanPlaceValue(int digit, int place) {
    final value = digit * place;
    return _formatLargeNumber(value);
  }

  String _formatLargeNumber(int value) {
    if (value == 0) return '0';
    final jo = value ~/ 1000000000000;
    var rest = value % 1000000000000;
    final eok = rest ~/ 100000000;
    rest %= 100000000;
    final man = rest ~/ 10000;
    final one = rest % 10000;
    final parts = <String>[];
    if (jo > 0) parts.add('$jo조');
    if (eok > 0) parts.add('$eok억');
    if (man > 0) parts.add('$man만');
    if (one > 0) parts.add('$one');
    return parts.join(' ');
  }

  MathProblem _decimalPlaceValue(Random r) {
    // 소수점 이하 2~5자리, 끝자리 0 없이, 있는 자리만 묻습니다.
    final decimalPlaces = r.nextInt(4) + 2; // 2~5
    final digits = List.generate(
      decimalPlaces,
      (i) => i == decimalPlaces - 1 ? r.nextInt(9) + 1 : r.nextInt(10),
    );
    final askPlace = r.nextInt(decimalPlaces) + 1; // 1~decimalPlaces
    final decimalText = '0.${digits.join()}';
    final ordinal = _decimalPlaceOrdinalKo(askPlace);
    final answerDigit = digits[askPlace - 1];

    final explanationParts = <String>[];
    for (var i = 0; i < digits.length; i++) {
      explanationParts.add(
        '소수 ${_decimalPlaceOrdinalKo(i + 1)} 자리는 ${digits[i]}',
      );
    }

    return MathProblem(
      question: '$decimalText에서 소수 $ordinal 자리 숫자는?',
      answer: '$answerDigit',
      explanation: '${explanationParts.join(', ')}입니다.',
    );
  }

  String _decimalPlaceOrdinalKo(int place) => switch (place) {
    1 => '첫째',
    2 => '둘째',
    3 => '셋째',
    4 => '넷째',
    5 => '다섯째',
    _ => '$place째',
  };

  MathProblem _fractionDecimalConvert(Random r) {
    final (n, d) = _randomProperFraction(r);
    final decimal = _fractionToDecimalString(n, d);
    if (r.nextBool()) {
      return MathProblem(
        question: '$n/$d을 소수로 나타내면?',
        answer: decimal,
        explanation: '$n ÷ $d = $decimal',
        horizontalLayout: true,
      );
    }
    return MathProblem(
      question: '$decimal을 분수로 나타내면? (기약분수)',
      answer: '$n/$d',
      explanation: '$decimal = $n/$d ($n ÷ $d)',
      horizontalLayout: true,
    );
  }

  MathProblem _mixedNumberToDecimal(Random r) {
    final whole = r.nextInt(4) + 1; // 1~4
    final (n, d) = _randomProperFraction(r);
    final frac = _fractionToDecimalString(n, d);
    final decimal = _addDecimalParts(whole, frac);
    return MathProblem(
      question: '$whole $n/$d를 소수로 나타내면?',
      answer: decimal,
      explanation: '$whole $n/$d = $whole + $n/$d = $whole + $frac = $decimal',
      horizontalLayout: true,
    );
  }

  MathProblem _improperFractionToDecimal(Random r) {
    final (n, d) = _randomImproperFraction(r);
    final decimal = _fractionToDecimalString(n, d);
    return MathProblem(
      question: '$n/$d를 소수로 나타내면?',
      answer: decimal,
      explanation: '$n ÷ $d = $decimal',
      horizontalLayout: true,
    );
  }

  (int, int) _randomProperFraction(Random r) {
    final d = _denominatorsDividing100[r.nextInt(_denominatorsDividing100.length)];
    final n = r.nextInt(d - 1) + 1;
    return _simplifyFraction(n, d);
  }

  (int, int) _randomImproperFraction(Random r) {
    final d = _denominatorsDividing100[r.nextInt(_denominatorsDividing100.length)];
    final minN = d + 1;
    final maxN = d * 4;
    var n = r.nextInt(maxN - minN + 1) + minN;
    // 4/2 → 2/1 처럼 자연수가 되는 경우 제외
    while (n % d == 0) {
      n = r.nextInt(maxN - minN + 1) + minN;
    }
    return _simplifyFraction(n, d);
  }

  (int, int) _simplifyFraction(int n, int d) {
    final g = _gcd(n, d);
    return (n ~/ g, d ~/ g);
  }

  /// 분모가 100의 약수일 때만 사용 (소수 둘째 자리 이내).
  String _fractionToDecimalString(int n, int d) {
    if (d == 1) return '$n';
    assert(100 % d == 0);
    final hundredths = n * (100 ~/ d);
    final whole = hundredths ~/ 100;
    final frac = hundredths % 100;
    if (frac == 0) return '$whole';
    if (whole > 0) {
      final fracStr = _trimTrailingZeros(
        frac.toString().padLeft(2, '0'),
      );
      return '$whole.$fracStr';
    }
    if (frac % 10 == 0) return '0.${frac ~/ 10}';
    return '0.${frac.toString().padLeft(2, '0')}';
  }

  String _addDecimalParts(int whole, String fractionDecimal) {
    if (!fractionDecimal.contains('.')) {
      return '${whole + int.parse(fractionDecimal)}';
    }
    final parts = fractionDecimal.split('.');
    final fracWhole = int.parse(parts[0]);
    final fracPart = parts[1];
    return '${whole + fracWhole}.$fracPart';
  }

  String _trimTrailingZeros(String twoDigit) {
    if (twoDigit.endsWith('0')) return twoDigit.substring(0, 1);
    return twoDigit;
  }

  MathProblem _negativeNumberLine(Random r) {
    final below = r.nextInt(8) + 1;
    final up = r.nextInt(5) + 1;
    final result = -below + up;
    return MathProblem(
      question: '수직선에서 -$below에서 오른쪽으로 $up칸 이동하면?',
      answer: '$result',
      explanation: '-$below + $up = $result',
    );
  }

  MathProblem _absoluteValue(Random r) {
    final value = r.nextInt(18) - 9;
    final nonZero = value == 0 ? -6 : value;
    return MathProblem(
      question: '|$nonZero| = ',
      answer: '${nonZero.abs()}',
      explanation: '절댓값은 0에서 떨어진 거리이므로 |$nonZero| = ${nonZero.abs()}입니다.',
    );
  }

  MathProblem _compareNumbers(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final isBasic = style < 6;
    if (isBasic) {
      int larger = 5 + r.nextInt(90);
      int smaller;
      do {
        smaller = 5 + r.nextInt(90);
      } while (smaller == larger);
      if (smaller > larger) {
        final tmp = larger;
        larger = smaller;
        smaller = tmp;
      }
      final askLarger = r.nextBool();
      final showLargerFirst = r.nextBool();
      final firstNum = showLargerFirst ? larger : smaller;
      final secondNum = showLargerFirst ? smaller : larger;
      final answerNum = askLarger ? larger : smaller;
      final label = askLarger ? '큰' : '작은';
      final question = switch (style) {
        0 => '${gwaWa('$firstNum')} $secondNum 중 더 $label 수는 무엇인가요?',
        1 => '${gwaWa('$firstNum')} $secondNum 중 더 ${askLarger ? "큰" : "작은"} 수는 무엇인가요?',
        2 => '두 수 $firstNum, $secondNum 중 더 $label 수는 무엇인가요?',
        3 => '${gwaWa('$firstNum')} $secondNum 중에서 더 $label 수는 무엇인가요?',
        4 => '${gwaWa('$firstNum')} ${eulReul('$secondNum')} 비교할 때 더 $label 수는 무엇인가요?',
        _ => '${gwaWa('$firstNum')} $secondNum 중 더 $label 수는 무엇인가요?',
      };
      final expl = askLarger
          ? '더 큰 수는 $larger입니다.'
          : '더 작은 수는 $smaller입니다.';
      return MathProblem(
        question: question,
        answer: '$answerNum',
        explanation: expl,
      );
    }
    final nNums = 3 + r.nextInt(2);
    final set = <int>{};
    while (set.length < nNums) {
      set.add(1 + r.nextInt(99));
    }
    final presented = set.toList()..shuffle(r);
    final sortedDesc = set.toList()..sort((x, y) => y.compareTo(x));
    final rank = 1 + r.nextInt(nNums);
    final correctNum = sortedDesc[rank - 1];
    final numsText = presented.join(', ');
    final question = switch (style - 6) {
      0 => '$numsText 중 ${rank}번째로 큰 수는 무엇인가요?',
      1 => '□ = ?   $numsText — ${rank}번째로 큰 수는 무엇인가요?',
      2 => '다음 수를 크기순으로 생각할 때 ${rank}번째로 큰 수는 무엇인가요? $numsText',
      3 => '$numsText에서 ${rank}번째로 큰 수는 무엇인가요?',
      _ => '수 $numsText를 내림차순으로 볼 때 ${rank}번째 수는 무엇인가요?',
    };
    final expl =
        '내림차순 정렬: ${sortedDesc.join(", ")} 이므로 ${rank}번째 큰 수는 $correctNum입니다.';
    return MathProblem(
      question: question,
      answer: '$correctNum',
      explanation: expl,
    );
  }

  MathProblem _strategicAddition(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r);
    late int a;
    late int b;
    switch (style % 5) {
      case 0:
        a = (r.nextInt(80) + 20) * 100 + 97;
        b = (r.nextInt(70) + 20) * 100 + 3;
      case 1:
        a = (r.nextInt(50) + 10) * 100 + 98;
        b = (r.nextInt(50) + 10) * 100 + 2;
      case 2:
        a = 1499 + r.nextInt(4) * 1000;
        b = 501;
      case 3:
        a = (r.nextInt(8) + 2) * 1000 - (r.nextInt(4) + 1);
        b = r.nextInt(7000) + 1234;
      default:
        a = 2000 + r.nextInt(6000);
        b = 10000 - a;
    }
    final sum = a + b;
    final ctx = ElementaryProblemGuidelines.pickIntegerContext(r);
    var roundUp = ((a + 99) ~/ 100) * 100;
    if (roundUp == a) roundUp += 100;
    final delta = roundUp - a;
    final q = switch (style) {
      0 => '$a + $b = ',
      1 => '□ = ?   $a + $b = □',
      2 => '계산하기 쉬운 순서로: $a + $b',
      3 => '$b + $a = ? (교환법칙)',
      4 => '$a + □ = $sum 일 때 □는?',
      5 => '□ + $b = $sum 일 때 □는?',
      6 =>
        '${ctx.$1} $a${ctx.$2}에 $b${ctx.$2}를 더하면 모두 몇 ${ctx.$2}?',
      7 => '끝자리를 맞춰 더하기: $a + $b',
      8 => '$a + $b를 $roundUp + $b − $delta로 계산하면?',
      _ => '$a과 $b의 합은 얼마인가요?',
    };
    final answer = switch (style) {
      4 => '$b',
      5 => '$a',
      _ => '$sum',
    };
    return MathProblem(
      question: q,
      answer: answer,
      explanation: '$a + $b = $sum\n'
          '왜? 끝자리를 먼저 맞추면 받아올림 없이 빠르게 계산할 수 있습니다.',
      horizontalLayout: style < 7,
    );
  }

  MathProblem _strategicSubtraction(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final a = (r.nextInt(6) + 4) * 1000 + r.nextInt(9) * 100;
    final b = r.nextInt(800) + 101;
    if (b >= a) return _strategicSubtraction(r);
    final result = a - b;
    final ctx = ElementaryProblemGuidelines.pickIntegerContext(r);
    final q = switch (style) {
      0 => '$a − $b = ',
      1 => '□ = ?   $a − $b = □',
      2 => '큰 수에서 작은 수 빼기: $a − $b',
      3 => '$a − □ = $result 일 때 □는?',
      4 => '□ − $b = $result 일 때 □는?',
      5 =>
        '${ctx.$1} $a${ctx.$2} 중에서 $b${ctx.$2}를 썼습니다. 남은 ${eunNeun(ctx.$1)} 몇 ${ctx.$2}인가요?',
      6 => '백·천 단위 맞춰 빼기: $a − $b',
      7 => '$a에서 ${eulReul('$b')} 빼면 얼마인가요?',
      8 => '0이 많은 수에서 빼기: $a − $b',
      _ => '${gwaWa('$a')} $b의 차는 얼마인가요?',
    };
    final answer = switch (style) {
      3 => '$b',
      4 => '$a',
      _ => '$result',
    };
    return MathProblem(
      question: q,
      answer: answer,
      explanation: '$a − $b = $result\n'
          '왜? 자릿값을 맞추며 차근차근 빼면 실수를 줄일 수 있습니다.',
      horizontalLayout: style < 6,
    );
  }

  MathProblem _parenthesesAddSub(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final b = r.nextInt(30) + 10;
    final c = r.nextInt(20) + 5;
    final minA = (b + c + 10).clamp(50, 99);
    final a = minA >= 99 ? 99 : minA + r.nextInt(100 - minA);
    if (style < 5) {
      final result = a - (b + c);
      final q = switch (style) {
        0 => '$a − ($b + $c) = ',
        1 => '□ = ?   $a − ($b + $c) = □',
        2 => '괄호 안을 먼저: $a − ($b + $c)',
        3 => '$a − $b − $c = ? (괄호 없이 같은 순서)',
        _ => '($b + $c)을 먼저 계산한 뒤 $a에서 빼기',
      };
      return MathProblem(
        question: q,
        answer: '$result',
        explanation: '$b + $c = ${b + c}, $a − ${b + c} = $result\n'
            '왜? 괄호 안을 먼저 계산합니다.',
        horizontalLayout: true,
      );
    }
    final result = (a + b) - c;
    final q = switch (style) {
      5 => '($a + $b) − $c = ',
      6 => '□ = ?   ($a + $b) − $c = □',
      7 => '덧셈 후 뺄셈: ($a + $b) − $c',
      8 => '$a + $b − $c = ?',
      _ => '괄호로 묶인 합에서 $c 빼기',
    };
    return MathProblem(
      question: q,
      answer: '$result',
      explanation: '$a + $b = ${a + b}, ${a + b} − $c = $result',
      horizontalLayout: true,
    );
  }

  MathProblem _additionProperties(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final a = r.nextInt(70) + 20;
    final b = r.nextInt(20) + 1;
    final c = 100 - a;
    final sum = a + b + c;
    final q = switch (style) {
      0 => '$a + $b + $c = ',
      1 => '$b + $a + $c = ? (순서 바꿔도 같음)',
      2 => '□ = ?   $a + $b + $c = □',
      3 => '($a + $c) + $b = ?',
      4 => '100을 먼저 만들기: $a + $b + $c',
      5 => '$a + ($b + $c) = ?',
      6 => '결합법칙: $a, $b, $c의 합',
      7 => '$c + $a + $b = ?',
      8 => '어느 두 수를 먼저 더하면 쉬울까? $a + $b + $c',
      _ => '세 수의 합: $a, $b, $c',
    };
    return MathProblem(
      question: q,
      answer: '$sum',
      explanation: '$a + $c = 100 → $a + $b + $c = $sum\n'
          '왜? 합이 10·100이 되는 쌍을 먼저 묶으면 계산이 쉽습니다.',
      horizontalLayout: true,
    );
  }

  MathProblem _longAddSub(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final a = r.nextInt(80) + 40;
    final b = r.nextInt(30) + 10;
    final c = r.nextInt(20) + 10;
    final d = r.nextInt(15) + 5;
    final result = a + b - c + d;
    final q = switch (style) {
      0 => '$a + $b − $c + $d = ',
      1 => '□ = ?   $a + $b − $c + $d = □',
      2 => '왼쪽부터 차례대로: $a + $b − $c + $d',
      3 => '($a + $b) − $c + $d = ?',
      4 => '$a + $b − ($c − $d) = ?',
      5 => '덧셈과 뺄셈이 섞인 식: $a + $b − $c + $d',
      6 => '$a + ($b − $c) + $d = ?',
      7 => '중간 결과를 적으며: $a + $b − $c + $d',
      8 => '$d + $a + $b − $c = ?',
      _ => '네 수의 혼합 계산: $a, $b, $c, $d',
    };
    final altAnswer = switch (style) {
      4 => '${a + b - (c - d)}',
      6 => '${a + (b - c) + d}',
      _ => '$result',
    };
    return MathProblem(
      question: q,
      answer: altAnswer,
      explanation: style == 4
          ? '$a + $b = ${a + b}, $c − $d = ${c - d}, ${a + b} − ${c - d} = $altAnswer'
          : style == 6
          ? '$b − $c = ${b - c}, $a + ${b - c} + $d = $altAnswer'
          : '왼쪽부터 차례대로 계산합니다. $a + $b − $c + $d = $result',
      horizontalLayout: true,
    );
  }

  MathProblem _wordAddSub(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final ctx = ElementaryProblemGuidelines.pickIntegerContext(r);
    final name = ctx.$1;
    final unit = ctx.$2;
    final start = r.nextInt(40) + 30;
    final gained = r.nextInt(20) + 10;
    final used = r.nextInt(25) + 5;
    final left = start + gained - used;
    final startU = '$start$unit';
    final gainedU = '$gained$unit';
    final usedU = '$used$unit';
    final remain = '남은 ${eunNeun(name)} 몇 $unit인가요?';
    final q = switch (style) {
      0 =>
        '${iGa(name)} $startU 있었는데 ${eulReul(gainedU)} 더 샀습니다. 그중 ${eulReul(usedU)} 친구에게 주었습니다. $remain',
      1 =>
        '${iGa(name)} $startU 있었는데 ${eulReul(gainedU)} 더 샀습니다. 그중 ${eulReul(usedU)} 썼습니다. $remain',
      2 =>
        '가게에 ${iGa(name)} $startU 있었는데 ${iGa(gainedU)} 더 들어오고 ${iGa(usedU)} 팔렸습니다. $remain',
      3 =>
        '${iGa(name)} $startU 있었습니다. ${eulReul(gainedU)} 더 모은 뒤 ${eulReul(usedU)} 나누어 주었습니다. $remain',
      4 =>
        '${eulReul(name)} $startU 모았다가 ${eulReul(gainedU)} 더 모은 뒤 ${eulReul(usedU)} 나누어 주었습니다. $remain',
      5 =>
        '${iGa(name)} $startU 있었는데 ${eulReul(gainedU)} 더 받았습니다. ${eulReul(usedU)} 쓰면 $remain',
      6 =>
        '${iGa(name)} $startU 있었고 ${eulReul(gainedU)} 더한 다음 ${eulReul(usedU)} 사용했습니다. $remain',
      7 =>
        '창고에 ${iGa(name)} $startU 있었습니다. ${iGa(gainedU)} 입고되고 ${iGa(usedU)} 나갔습니다. $remain',
      8 =>
        '${iGa(name)} $startU 있었는데 ${eulReul(gainedU)} 더 샀고 ${eulReul(usedU)} 주었습니다. $remain',
      _ =>
        '${iGa(name)} $startU 있었는데 ${eulReul(gainedU)} 더 받고 ${eulReul(usedU)} 썼습니다. $remain',
    };
    return MathProblem(
      question: q,
      answer: '$left',
      explanation: '$start + $gained − $used = $left\n'
          '먼저 모은 뒤 나눠 준 양을 빼면 남은 수가 나옵니다.',
    );
  }

  MathProblem _multiDigitMultiplication(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final a = r.nextInt(80) + 20;
    final b = r.nextInt(8) + 2;
    final product = a * b;
    final ctx = ElementaryProblemGuidelines.pickIntegerContext(r);
    final q = switch (style) {
      0 => '$a × $b = ',
      1 => '$b × $a = ',
      2 => '□ = ?   $a × $b = □',
      3 => '$a × □ = $product 일 때 □는?',
      4 => '□ × $b = $product 일 때 □는?',
      5 => '${ctx.$1} $a${ctx.$2}씩 $b묶음이면 모두 몇 ${ctx.$2}?',
      6 => '$a를 $b번 더한 값은?',
      7 => '두 자리 수 × 한 자리 수: $a × $b',
      8 => '세로셈으로: $a × $b = ?',
      _ => '$a와 $b의 곱은?',
    };
    final answer = switch (style) {
      3 => '$b',
      4 => '$a',
      _ => '$product',
    };
    return MathProblem(
      question: q,
      answer: answer,
      explanation: '$a × $b = $product\n'
          '왜? 같은 수를 여러 번 더한 값이 곱셈입니다.',
      horizontalLayout: style < 6,
    );
  }

  MathProblem _divisionWithRemainder(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final divisor = r.nextInt(8) + 2;
    final quotient = r.nextInt(12) + 4;
    final remainder = r.nextInt(divisor - 1) + 1;
    final dividend = divisor * quotient + remainder;
    final ctx = ElementaryProblemGuidelines.pickIntegerContext(r);
    final q = switch (style) {
      0 => '$dividend ÷ $divisor의 나머지는 얼마인가요?',
      1 => '$dividend ÷ $divisor의 몫은 얼마인가요?',
      2 => '□ = ?   $dividend ÷ $divisor의 나머지는 □',
      3 => '$divisor × $quotient + □ = $dividend 일 때 나머지 □는 얼마인가요?',
      4 =>
        '${ctx.$1} $dividend${ctx.$2}를 $divisor${ctx.$2}씩 나누면 몇 묶음인가요?',
      5 => '$dividend ÷ $divisor의 몫은 얼마인가요?',
      6 => '나눗셈 검산: $divisor × $quotient + ? = $dividend. 물음표는 얼마인가요?',
      7 => '${eulReul('$dividend')} ${euroRo('$divisor')} 나눈 나머지는 얼마인가요?',
      8 => '$dividend ÷ $divisor의 몫은 얼마인가요?',
      _ => '$dividend ÷ $divisor의 나머지는 얼마인가요?',
    };
    final answer = switch (style) {
      1 || 4 || 5 || 8 => '$quotient',
      _ => '$remainder',
    };
    return MathProblem(
      question: q,
      answer: answer,
      explanation: '$dividend ÷ $divisor = $quotient … $remainder\n'
          '검산: $divisor × $quotient + $remainder = $dividend\n'
          '답: $answer',
      horizontalLayout: style < 5,
    );
  }

  MathProblem _divisorMultiple(Random r) {
    if (r.nextInt(4) == 0) {
      return _multipleConcept(r);
    }

    final n = r.nextInt(91) + 10; // 10~100까지의 수에서 약수 개념을 폭넓게 다룹니다.
    final divisors = _divisors(n).where((d) => d > 1).toList();
    final divisor = divisors[r.nextInt(divisors.length)];
    final options = _divisorOptions(n: n, divisor: divisor, random: r);
    final answerIndex = options.indexOf(divisor) + 1;
    return _choice(
      question: '$n의 약수는 어느 것인가요?',
      answerIndex: answerIndex,
      options: [for (final option in options) '$option'],
      explanation: '$n을 $divisor로 나누면 나누어떨어지므로 $divisor는 약수입니다.',
    );
  }

  List<int> _divisorOptions({
    required int n,
    required int divisor,
    required Random random,
  }) {
    final options = <int>{divisor};
    final smallerNonDivisors = [
      for (var candidate = 1; candidate < divisor; candidate++)
        if (n % candidate != 0) candidate,
    ]..shuffle(random);

    // 10보다 큰 수에서는 정답 약수보다 작은 오답을 우선 제시합니다.
    for (final candidate in smallerNonDivisors) {
      if (options.length >= 4) break;
      options.add(candidate);
    }

    // 정답보다 큰 보기가 필요할 때는 정답 약수의 배수만 사용합니다.
    var multiplier = 2;
    while (options.length < 4 && divisor * multiplier <= 100) {
      final candidate = divisor * multiplier;
      if (candidate != n && n % candidate != 0) {
        options.add(candidate);
      }
      multiplier++;
    }

    // 작은 수·작은 약수처럼 후보가 부족한 경우에만 100 이하의 일반 오답으로 채웁니다.
    var fallback = 2;
    while (options.length < 4 && fallback <= 100) {
      if (fallback != divisor && n % fallback != 0) {
        options.add(fallback);
      }
      fallback++;
    }

    final shuffled = options.toList()..shuffle(random);
    return shuffled;
  }

  MathProblem _multipleConcept(Random r) {
    final base = r.nextInt(9) + 2;
    final multiple = base * (r.nextInt(9) + 2);
    final smallerDistractors = [
      for (
        var candidate = 2;
        candidate < multiple && candidate <= 100;
        candidate++
      )
        if (candidate % base != 0) candidate,
    ]..shuffle(r);
    final options = <int>{multiple};
    for (final candidate in smallerDistractors) {
      if (options.length >= 4) break;
      options.add(candidate);
    }
    var fallback = multiple + 1;
    while (options.length < 4 && fallback <= 100) {
      if (fallback % base != 0) options.add(fallback);
      fallback++;
    }
    final shuffled = options.toList()..shuffle(r);
    return _choice(
      question: '$base의 배수는 어느 것인가요?',
      answerIndex: shuffled.indexOf(multiple) + 1,
      options: [for (final option in shuffled) '$option'],
      explanation:
          '$multiple = $base × ${multiple ~/ base}이므로 $multiple은 $base의 배수입니다.',
    );
  }

  MathProblem _gcdLcm(Random r) {
    // 동일한 두 수 방지 (GCD(a,a) = a 가 되는 trivial case 제거)
    int base = r.nextInt(6) + 2;
    int mulA = r.nextInt(5) + 2;
    int mulB = r.nextInt(5) + 3;
    while (mulA == mulB) {
      mulB = r.nextInt(5) + 3;
    }

    final a = base * mulA;
    final b = base * mulB;

    final gcdValue = _gcd(a, b);
    final lcmValue = a ~/ gcdValue * b;

    if (r.nextBool()) {
      // GCD 문제: 더 안전하고 다양한 오답 생성
      final options = <int>{gcdValue};

      // 좋은 오답 후보들 추가 (gcd의 배수, a나 b의 약수 중 gcd가 아닌 것 등)
      final distractors = <int>[];
      distractors.addAll([
        gcdValue * 2,
        gcdValue + 1,
        max(1, gcdValue - 1),
        (a ~/ gcdValue) + (b ~/ gcdValue), // 잘못된 계산 결과 스타일
      ]);

      // a나 b의 다른 약수 중 공통이 아닌 것 추가
      final aDivs = _divisors(a).where((d) => d > 1 && d != gcdValue).take(3);
      final bDivs = _divisors(b).where((d) => d > 1 && d != gcdValue).take(3);
      distractors.addAll(aDivs);
      distractors.addAll(bDivs);

      for (final d in distractors) {
        if (d > 0 && d != gcdValue && options.length < 4) {
          options.add(d);
        }
      }

      // 여전히 부족하면 랜덤으로 채움
      var extra = gcdValue + 2;
      while (options.length < 4) {
        if (!options.contains(extra)) options.add(extra);
        extra += 1;
      }

      final shuffled = options.toList()..shuffle(r);
      return _choice(
        question: '$a와 $b의 최대공약수는 어느 것인가요?',
        answerIndex: shuffled.indexOf(gcdValue) + 1,
        options: [for (final option in shuffled) '$option'],
        explanation: '$a의 약수: ${_divisors(a).join(', ')}\n'
            '$b의 약수: ${_divisors(b).join(', ')} → 공약수 중 가장 큰 수 $gcdValue',
      );
    } else {
      // LCM 문제: 더 안전한 오답 생성
      final options = <int>{lcmValue, a + b, max(a, b)};

      // 잘못된 계산 스타일 오답 추가
      options.add(lcmValue ~/ 2 > 0 ? lcmValue ~/ 2 : lcmValue + gcdValue);
      options.add(lcmValue + gcdValue);
      options.add(a * b); // 흔한 오답

      // 중복 제거
      final finalOptions = options.where((o) => o > 0).toSet().toList();
      while (finalOptions.length < 4) {
        final extra = lcmValue + r.nextInt(20) + 1;
        if (!finalOptions.contains(extra)) finalOptions.add(extra);
      }

      final shuffled = finalOptions.take(4).toList()..shuffle(r);
      return _choice(
        question: '$a와 $b의 최소공배수는 어느 것인가요?',
        answerIndex: shuffled.indexOf(lcmValue) + 1,
        options: [for (final option in shuffled) '$option'],
        explanation: '$a의 배수: $a, ${a * 2}, ${a * 3}, … / '
            '$b의 배수: $b, ${b * 2}, ${b * 3}, …\n'
            '공통 배수 중 가장 작은 수 $lcmValue',
      );
    }
  }

  MathProblem _nextPattern(Random r) {
    final start = r.nextInt(5) + 1;
    final step = r.nextInt(6) + 2;
    final terms = [for (var i = 0; i < 4; i++) start + step * i];
    return MathProblem(
      question: '${terms.join(', ')}, ... 다음 수는?',
      answer: '${start + step * 4}',
      explanation: '$step씩 커지는 규칙입니다.',
    );
  }

  MathProblem _patternExpression(Random r) {
    final step = r.nextInt(5) + 2;
    final add = r.nextInt(4) + 1;
    final n = r.nextInt(4) + 4;
    final value = step * n + add;
    return MathProblem(
      question: 'n번째 수가 $step × n + $add인 규칙에서 $n번째 수는?',
      answer: '$value',
      explanation: '$step × $n + $add = $value',
    );
  }

  MathProblem _triangleAngleSum(Random r) {
    final a = 40 + r.nextInt(30);
    final b = 50 + r.nextInt(30);
    final c = 180 - a - b;
    return MathProblem(
      question: '한 삼각형의 두 각이 $a도, $b도입니다. 나머지 한 각은 몇 도인가요?',
      answer: '$c',
      explanation: '삼각형의 내각의 합은 180도입니다. 180 - $a - $b = $c',
    );
  }

  MathProblem _triangleInequality(Random r) {
    final a = r.nextInt(4) + 3;
    final b = r.nextInt(4) + 5;
    return MathProblem(
      question:
          '두 변이 ${a}cm, ${b}cm인 삼각형에서 나머지 변 x는 ${a + b}cm보다 커야 하나요, 작아야 하나요? (>, < 중 하나)',
      answer: '<',
      explanation: '삼각형의 한 변은 다른 두 변의 합보다 작아야 합니다.',
    );
  }

  MathProblem _trianglePerimeter(Random r) {
    final sides = [r.nextInt(5) + 4, r.nextInt(5) + 5, r.nextInt(5) + 6];
    final perimeter = sides.reduce((a, b) => a + b);
    return MathProblem(
      question: '세 변의 길이가 ${sides[0]}, ${sides[1]}, ${sides[2]}인 삼각형의 둘레는?',
      answer: '$perimeter',
      explanation: '둘레 = 세 변의 길이의 합 = $perimeter',
    );
  }

  MathProblem _triangleArea(Random r) {
    final base = r.nextInt(6) + 6;
    final height = r.nextInt(5) + 4;
    final area = formatHalfOf(base * height);
    return MathProblem(
      question: '밑변 ${base}cm, 높이 ${height}cm인 삼각형의 넓이는?',
      answer: area,
      explanation: '삼각형의 넓이 = 밑변 × 높이 ÷ 2 = $area',
    );
  }

  // ============================================================
  // E-FM / FD  13레벨 전용 생성기 (각 50+ 변형: 스타일×파라미터 스윕)
  // ============================================================

  static const _fracDenoms = [2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];

  /// 같은 값이 이어지면 한 번만 적음: ['6/4', '3/2'] → '6/4 = 3/2', ['3/7', '3/7'] → '3/7'
  String _chain(List<String> parts) {
    final out = <String>[];
    for (final p in parts) {
      if (out.isEmpty || out.last != p) out.add(p);
    }
    return out.join(' = ');
  }

  /// n/d 표기 (분모 1이면 자연수)
  String _fr(int n, int d) => d == 1 ? '$n' : '$n/$d';

  /// 초등 풀이 1~3줄: 식 세우기 / 계산 / 답(뜻·단위)
  String _sol(String why, String calc, [String? tail]) =>
      [why, calc, if (tail != null && tail.isNotEmpty) tail].join('\n');

  /// 답 + 단위, 가분수면 대분수도 함께: ('7/4', 'm') → '7/4 m (= 1 3/4 m)'
  String _ansQty(String frac, String unit) {
    final m = RegExp(r'^(\d+)/(\d+)$').firstMatch(frac);
    final base = _fracQty(frac, unit);
    if (m == null) return base;
    final n = int.parse(m[1]!), d = int.parse(m[2]!);
    return n > d ? '$base (= ${_fracQty(_mixedAnswer(n, d), unit)})' : base;
  }

  MathProblem _fractionMulUnitNatural(Random r) {
    final d = _fracDenoms[r.nextInt(_fracDenoms.length)];
    final nat = 2 + r.nextInt(11);
    final answer = _fracAnswer(nat, d);
    final u = '1/$d';
    final style = r.nextInt(10);
    final q = switch (style) {
      0 => '$nat × $u = ?',
      1 => '$u × $nat = ?',
      2 => '단위분수 ${eulReul(u)} $nat번 더하면 얼마인가요?',
      3 => '□ = ?   $nat × $u = □',
      4 => '${iGa(u)} $nat개 있으면 모두 얼마인가요?',
      5 => '자연수 $nat에 단위분수 ${eulReul(u)} 곱하면 얼마인가요?',
      6 => '케이크 한 개를 똑같이 $d조각으로 나누었습니다. 이 조각 $nat개는 케이크 몇 개만큼인가요?',
      7 => '$nat × (1 ÷ $d) = ?',
      8 => '${eulReul(u)} $nat배 하면 얼마인가요?',
      _ => '${eulReul(u)} $nat번 모은 양을 분수로 나타내세요.',
    };
    final why = switch (style) {
      6 => '한 조각은 케이크 $u개이고, 그런 조각이 $nat개이므로 $nat × ${euroRo(u)} 구합니다.',
      7 => '1 ÷ $d = ${u}이므로 $nat × ${eulReul(u)} 계산합니다.',
      _ => '${iGa(u)} $nat개이면 분모는 그대로, 분자는 ${iGa('$nat')} 됩니다.',
    };
    return MathProblem(
      question: q,
      answer: answer,
      explanation: _sol(
        why,
        '${style == 1 ? '$u × $nat' : '$nat × $u'} = ${_chain(['$nat/$d', answer])}',
        style == 3 ? '□ = $answer' : (style == 6 ? '답: 케이크 ${_ansQty(answer, '개')}' : null),
      ),
      horizontalLayout: style < 9,
    );
  }

  MathProblem _fractionMulNaturalProper(Random r) {
    final nat = 2 + r.nextInt(11);
    final d = _fracDenoms[r.nextInt(_fracDenoms.length - 1)];
    final n = _coprimeNumerator(r, d);
    final prodN = nat * n;
    final prodD = d;
    final answer = _fracAnswer(prodN, prodD);
    final f = '$n/$d';
    String calcOf({bool fracFirst = false}) => fracFirst
        ? '$f × $nat = ${_chain(['($n × $nat)/$d', '$prodN/$prodD', answer])}'
        : '$nat × $f = ${_chain(['($nat × $n)/$d', '$prodN/$prodD', answer])}';
    final calc = calcOf();

    if (r.nextInt(5) == 0) {
      final visStyle = switch (r.nextInt(3)) {
        0 => 'bar',
        1 => 'pizza',
        _ => 'rectangle',
      };
      return MathProblem(
        question: '다음 분수를 색칠로 나타내 보세요.\n'
            '($nat × $f의 의미를 생각하며 ${eulReul(f)} 채워 보세요)',
        answer: f,
        explanation: _sol(
          '$nat × ${eunNeun(f)} ${eulReul(f)} $nat번 더한 것과 같아요. 한 번 색칠하는 양은 $f입니다.',
          calc,
        ),
        fractionShading: FractionShadingVisual(
          numerator: n,
          denominator: d,
          style: visStyle,
        ),
      );
    }

    final style = r.nextInt(10);
    final q = switch (style) {
      0 => '$nat × $f = ?',
      1 => '자연수 $nat에 진분수 ${eulReul(f)} 곱하면 얼마인가요?',
      2 => '□ = ?   $nat × $f = □',
      3 => '$nat × ${eulReul(f)} 계산하여 기약분수로 나타내세요.',
      4 => '피자 $nat판의 ${eunNeun(f)} 피자 몇 판인가요?',
      5 => '$f × $nat = ?  (곱하는 순서를 바꾸어도 값은 같아요)',
      6 => '리본 ${nat}m의 ${eunNeun(f)} 몇 m인가요?',
      7 => '한 봉지에 설탕이 ${_fracQty(f, 'kg')}씩 들어 있습니다. $nat봉지에 든 설탕은 모두 몇 kg인가요?',
      8 => '□ × $f = $answer일 때 □에 알맞은 수는?',
      _ => '${eulReul(f)} $nat번 더한 값은 얼마인가요?',
    };
    final why = switch (style) {
      4 => '피자 $nat판의 ${f}이므로 $nat × ${eulReul(f)} 계산합니다.',
      6 => '${nat}m의 ${f}이므로 $nat × ${eulReul(f)} 계산합니다.',
      7 => '${_fracQty(f, 'kg')}씩 $nat봉지이므로 곱셈으로 구합니다.',
      8 => '□ × $f = ${answer}에서 □에 어떤 자연수를 곱해야 하는지 찾습니다.',
      9 => '같은 분수를 여러 번 더하는 것은 곱셈으로 계산할 수 있습니다.',
      _ => '자연수 × 분수는 분모는 그대로 두고 자연수와 분자를 곱합니다.',
    };
    final tail = switch (style) {
      2 => '□ = $answer',
      4 => '답: ${_ansQty(answer, '판')}',
      6 => '답: ${_ansQty(answer, 'm')}',
      7 => '답: ${_ansQty(answer, 'kg')}',
      8 => '□ = $nat',
      _ => null,
    };
    return MathProblem(
      question: q,
      answer: style == 8 ? '$nat' : answer,
      explanation: _sol(why, calcOf(fracFirst: style == 5 || style == 7), tail),
      horizontalLayout: true,
    );
  }

  MathProblem _fractionMulNaturalImproper(Random r) {
    final d = 2 + r.nextInt(9);
    // 6/2처럼 약분되는 가분수 제외
    var n = d + 1 + r.nextInt(4);
    while (_gcd(n, d) != 1) {
      n = d + 1 + r.nextInt(4);
    }
    // 대분수로 답하는 레벨: 곱이 자연수로 떨어지는 경우 제외
    var nat = 2 + r.nextInt(10);
    while (nat % d == 0) {
      nat = 2 + r.nextInt(10);
    }
    final prodN = nat * n;
    final prodD = d;
    final g = _gcd(prodN, prodD);
    final sn = prodN ~/ g;
    final sd = prodD ~/ g;
    final answer = _mixedAnswer(prodN, prodD);
    final f = '$n/$d';
    final style = r.nextInt(10);
    final q = switch (style) {
      0 => '$nat × $f = ? (대분수로)',
      1 => '가분수 ${f}에 자연수 ${eulReul('$nat')} 곱한 값을 대분수로 나타내세요.',
      2 => '$nat × ${eulReul(f)} 대분수로 나타내세요.',
      3 => '□ = ?   $nat × $f = □ (대분수)',
      4 => '빵집에서 케이크를 하루에 $f판씩 만듭니다. $nat일 동안 만든 케이크는 모두 몇 판인가요? (대분수로)',
      5 => '$f × $nat = ? (대분수로)',
      6 => '자연수 $nat에 가분수 ${eulReul(f)} 곱하면 얼마인가요? (대분수로)',
      7 => '한 병에 주스가 ${_fracQty(f, 'L')}씩 들어 있습니다. $nat병에 든 주스는 모두 몇 L인가요? (대분수로)',
      8 => '$nat × $f의 계산 결과를 대분수로 나타내세요.',
      _ => '${eulReul(f)} $nat배 한 값을 대분수로 나타내세요.',
    };
    final why = switch (style) {
      4 => '하루에 $f판씩 $nat일이므로 $f × ${euroRo('$nat')} 구합니다.',
      7 => '한 병에 ${_fracQty(f, 'L')}씩 $nat병이므로 $f × ${euroRo('$nat')} 구합니다.',
      _ => '분모는 그대로 두고 자연수와 분자를 곱한 뒤, 가분수를 대분수로 바꿉니다.',
    };
    final lead = style == 4 || style == 5 || style == 7 ? '$f × $nat' : '$nat × $f';
    final calc = '$lead = ${_chain(['$prodN/$prodD', '$sn/$sd', answer])} '
        '($sn ÷ $sd = ${sn ~/ sd} … ${sn % sd})';
    final tail = switch (style) {
      3 => '□ = $answer',
      4 => '답: $answer판',
      7 => '답: $answer L',
      _ => null,
    };
    return MathProblem(
      question: q,
      answer: answer,
      explanation: _sol(why, calc, tail),
      horizontalLayout: style < 8,
    );
  }

  MathProblem _fractionMulProperProperNoSimplify(Random r) {
    // 약분하지 않는 단계: 곱의 분모(d1 × d2)도 20 이하, 피연산자는 기약분수
    final (n1, d1, n2, d2) = _pick(r, _noSimplifyMulPairs);
    final prodN = n1 * n2;
    final prodD = d1 * d2;
    final answer = '$prodN/$prodD';
    final a = '$n1/$d1';
    final b = '$n2/$d2';
    final style = r.nextInt(10);
    // 진분수 × 진분수는 항상 1보다 작으므로 '가분수로' 묻지 않고,
    // 넓이(가로 × 세로) 상황으로 분자끼리·분모끼리 곱하는 뜻을 익힘
    final q = switch (style) {
      0 => '$a × $b = ? (약분하지 마세요)',
      1 => '$a × ${eulReul(b)} 약분하지 말고 계산하세요.',
      2 => '□ = ?   $a × $b = □ (약분하지 않고)',
      3 => '분자는 분자끼리, 분모는 분모끼리 곱하세요: $a × $b',
      4 => '$b × $a = ? (약분 전)',
      5 => '두 진분수 ${gwaWa(a)} $b의 곱을 약분하기 전의 분수로 나타내세요.',
      6 => '$a × $b = □/$prodD일 때 □에 알맞은 수는?',
      7 => '$a × ${eulReul(b)} 약분하지 않고 계산하면 분자는 얼마인가요?',
      8 => '$a × ${eulReul(b)} 약분하지 않고 계산하면 분모는 얼마인가요?',
      _ => '가로가 ${_fracQty(a, 'm')}, 세로가 ${_fracQty(b, 'm')}인 직사각형의 넓이는 몇 m²인가요? (약분하지 마세요)',
    };
    final why = style == 9
        ? '직사각형의 넓이는 (가로) × (세로)이므로 $a × ${eulReul(b)} 계산합니다.'
        : '분수끼리 곱할 때는 분자는 분자끼리, 분모는 분모끼리 곱합니다.';
    final calc = style == 4
        ? '$b × $a = ($n2 × $n1)/($d2 × $d1) = $answer'
        : '$a × $b = ($n1 × $n2)/($d1 × $d2) = $answer';
    final tail = switch (style) {
      2 => '□ = $answer',
      6 => '□ = $prodN',
      7 => '분자: $n1 × $n2 = $prodN',
      8 => '분모: $d1 × $d2 = $prodD',
      9 => '답: $answer m² (진분수끼리 곱하면 1보다 작아집니다)',
      _ => null,
    };
    return MathProblem(
      question: q,
      answer: switch (style) {
        6 || 7 => '$prodN',
        8 => '$prodD',
        _ => answer,
      },
      explanation: _sol(why, calc, tail),
      horizontalLayout: true,
    );
  }

  MathProblem _fractionMulProperProperSimplify(Random r) {
    final (n1, d1, n2, d2) = _randomSimplifyingMulPair(r);
    final prodN = n1 * n2;
    final prodD = d1 * d2;
    final g = _gcd(prodN, prodD);
    final sn = prodN ~/ g;
    final sd = prodD ~/ g;
    final answer = _fracAnswer(prodN, prodD);
    final a = '$n1/$d1';
    final b = '$n2/$d2';
    final raw = '$prodN/$prodD';
    final style = r.nextInt(10);
    final q = switch (style) {
      0 => '$a × $b = ? (기약분수로)',
      1 => '두 진분수를 곱한 뒤 기약분수로 나타내세요: $a × $b',
      2 => '□ = ?   $a × $b = □ (기약분수)',
      3 => '$b × $a = ? (약분하여 답하세요)',
      4 => '$a × ${eulReul(b)} 계산하여 가장 간단한 분수로 나타내세요.',
      5 => '$a × ${eulReul(b)} 계산하고, 분자와 분모를 공약수로 나누어 약분하세요.',
      6 => '${eulReul(raw)} 기약분수로 나타내면? ($a × $b의 계산 결과)',
      7 => '두 진분수 ${gwaWa(a)} $b의 곱을 기약분수로 나타내세요.',
      8 => '$a × $b = □/$sd일 때 □에 알맞은 수는?',
      _ => '$a × ${eulReul(b)} 계산하면 분자가 $prodN, 분모가 $prodD입니다. 기약분수로 나타내세요.',
    };
    final calc = style == 3
        ? '$b × $a = ($n2 × $n1)/($d2 × $d1) = $raw'
        : '$a × $b = ($n1 × $n2)/($d1 × $d2) = $raw';
    final reduce = '분자와 분모를 최대공약수 ${euroRo('$g')} 나누면 $raw = $answer'
        '${style == 8 ? '이므로 □ = $sn' : (style == 2 ? '이므로 □ = $answer' : '')}';
    return MathProblem(
      question: q,
      answer: style == 8 ? '$sn' : answer,
      explanation: _sol('분자는 분자끼리, 분모는 분모끼리 곱한 뒤 약분합니다.', calc, reduce),
      horizontalLayout: true,
    );
  }

  MathProblem _fractionMulMixedNatural(Random r) {
    final nat = 2 + r.nextInt(7);
    final whole = 1 + r.nextInt(4);
    final d = 2 + r.nextInt(7);
    final n = _coprimeNumerator(r, d);
    final impN = whole * d + n;
    final prodN = nat * impN;
    final prodD = d;
    final answer = _mixedAnswer(prodN, prodD);
    final m = '$whole $n/$d';
    final imp = '$impN/$d';
    final style = r.nextInt(10);
    final q = switch (style) {
      0 => '$nat × $m = ?',
      1 => '$m × ${eulReul('$nat')} 계산하세요.',
      2 => '□ = ?   $nat × $m = □',
      3 => '${eulReul(m)} $nat번 더한 값은 얼마인가요?',
      4 => '대분수를 가분수로 바꾸어 $nat × ${eulReul(m)} 계산하세요.',
      5 => '한 롤에 ${_fracQty(m, 'm')}씩 감긴 리본이 $nat롤 있습니다. 리본은 모두 몇 m인가요?',
      6 => '$nat × ($whole + $n/$d) = ?',
      7 => '대분수 ${m}의 $nat배는 얼마인가요?',
      8 => '$m = ${imp}입니다. $nat × $imp = ?',
      _ => '자연수 $nat에 대분수 ${eulReul(m)} 곱하면 얼마인가요?',
    };
    final why = switch (style) {
      3 => '같은 수를 여러 번 더하는 것은 곱셈으로 계산할 수 있습니다. 대분수는 가분수로 바꾸어 곱합니다.',
      5 => '한 롤에 ${_fracQty(m, 'm')}씩 $nat롤이므로 $m × ${euroRo('$nat')} 구합니다.',
      6 => '$whole + $n/$d = ${m}이므로 대분수의 곱셈입니다. 가분수로 바꾸어 곱합니다.',
      _ => '대분수를 가분수로 바꾼 뒤 자연수와 분자를 곱합니다.',
    };
    final lead = style == 1 || style == 5 || style == 7 ? '$imp × $nat' : '$nat × $imp';
    final calc = '$m = $imp → $lead = '
        '${_chain(['$prodN/$prodD', _fracAnswer(prodN, prodD), answer])}';
    final tail = switch (style) {
      2 => '□ = $answer',
      5 => '답: $answer m',
      _ => null,
    };
    return MathProblem(
      question: q,
      answer: answer,
      explanation: _sol(why, calc, tail),
      horizontalLayout: style < 8,
    );
  }

  /// 분수 + 단위: 영문 단위는 한 칸 띄움 (8/7 L), 우리말 단위는 붙임 (2/3판)
  String _fracQty(String frac, String unit) =>
      RegExp(r'^[A-Za-z]').hasMatch(unit) ? '$frac $unit' : '$frac$unit';

  MathProblem _fractionMulWordProblem(Random r) {
    final contexts = [
      ('피자', '판', '조각', '먹'),
      ('리본', 'm', 'm', '쓰'),
      ('초콜릿', '개', '개', '먹'),
      ('수박', '통', '조각', '먹'),
      ('종이', '장', '장', '쓰'),
      ('사과', '개', '개', '먹'),
      ('주스', 'L', 'L', '마시'),
      ('케이크', '개', '개', '먹'),
      ('밀가루', 'kg', 'kg', '쓰'),
      ('철사', 'm', 'm', '자르'),
      ('물', 'L', 'L', '따르'),
      ('색종이', '장', '장', '쓰'),
    ];
    final c = contexts[r.nextInt(contexts.length)];
    final nat = 2 + r.nextInt(8);
    final d = 2 + r.nextInt(9);
    var n = 1 + r.nextInt(d - 1);
    while (_gcd(n, d) != 1) {
      n = 1 + r.nextInt(d - 1);
    }
    final prodN = nat * n;
    final prodD = d;
    final ansN = prodN ~/ _gcd(prodN, prodD);
    final ansD = prodD ~/ _gcd(prodN, prodD);
    final fracAns = ansD == 1 ? '$ansN' : '$ansN/$ansD';
    final answer = fracAns;
    var phrase = r.nextInt(5);
    // 'd등분해서 n조각씩 nat번'은 조각이 모자라지 않을 때만
    if (phrase == 4 && n * nat > d) phrase = 0;
    final f = '$n/$d';
    final qty = _fracQty(f, c.$2);
    final q = switch (phrase) {
      0 => '${c.$1} $nat${c.$2}의 ${eunNeun(f)} 몇 ${c.$2}인가요?',
      1 => '${c.$1} $qty씩 $nat번 ${verbMyeon(c.$4)} 모두 몇 ${c.$2}인가요?',
      2 => '${eulReul(c.$1)} 한 사람에게 $qty씩 $nat명에게 주려면 모두 몇 ${iGa(c.$2)} 필요한가요?',
      3 => '$nat × $f = ?',
      _ => '${c.$1} ${eulReul('1${c.$2}')} $d등분했을 때 $n조각씩 $nat번 가져가면 몇 ${c.$2}인가요?',
    };
    final why = switch (phrase) {
      0 => '$nat${c.$2}의 ${f}이므로 $nat × ${eulReul(f)} 계산합니다.',
      1 => '$qty씩 $nat번이므로 $f × ${euroRo('$nat')} 구합니다.',
      2 => '한 사람에게 $qty씩 $nat명이므로 $f × ${euroRo('$nat')} 구합니다.',
      3 => '자연수 × 분수는 분모는 그대로 두고 자연수와 분자를 곱합니다.',
      _ => '1${c.$2}를 $d등분한 한 조각은 ${_fracQty('1/$d', c.$2)}이고, $n조각씩 $nat번이면 $f × $nat입니다.',
    };
    return MathProblem(
      question: q,
      answer: answer,
      explanation: _sol(
        why,
        '${phrase == 1 || phrase == 2 ? '$f × $nat' : '$nat × $f'} = ${_chain(['$prodN/$prodD', fracAns])}',
        phrase == 3 ? null : '답: ${_ansQty(fracAns, c.$2)}',
      ),
    );
  }

  MathProblem _fractionDivNaturalProper(Random r) {
    final d = _fracDenoms[r.nextInt(_fracDenoms.length - 1)];
    final n = _coprimeNumerator(r, d);
    final style = r.nextInt(10);
    // '몇 번/몇 명'을 묻는 문제는 답이 자연수가 되도록 자연수를 분자의 배수로
    final counting = style == 4 || style == 7;
    final int nat;
    if (counting) {
      final kMin = n == 1 ? 2 : 1;
      final kMax = max(kMin, 12 ~/ n);
      nat = n * (kMin + r.nextInt(kMax - kMin + 1));
    } else {
      nat = 2 + r.nextInt(10);
    }
    final resN = nat * d;
    final resD = n;
    final answer = _fracAnswer(resN, resD);
    final f = '$n/$d';
    final inv = _fr(d, n);
    final q = switch (style) {
      0 => '$nat ÷ $f = ?',
      1 => '자연수 ${eulReul('$nat')} 진분수 ${euroRo(f)} 나누면 얼마인가요?',
      2 => '□ = ?   $nat ÷ $f = □',
      3 => '$nat ÷ ${eulReul(f)} 역수 ${eulReul(inv)} 곱하는 방법으로 계산하세요.',
      4 => '$nat 안에 ${iGa(f)} 몇 번 들어가나요?',
      5 => '나눗셈을 곱셈으로 바꾸어 계산하세요: $nat ÷ $f',
      6 => '$nat × $inv = ?  ($nat ÷ ${gwaWa(f)} 같습니다)',
      7 => '피자 $nat판을 한 사람에게 $f판씩 나누어 주면 몇 명에게 줄 수 있나요?',
      8 => '□ × $f = $nat일 때 □에 알맞은 수는?',
      _ => '역수를 곱하는 방법으로 $nat ÷ ${eulReul(f)} 계산하세요.',
    };
    final why = switch (style) {
      4 => '$nat 안에 ${iGa(f)} 몇 번 들어가는지는 나눗셈 $nat ÷ ${euroRo(f)} 구합니다.',
      7 => '$nat판을 한 사람에게 $f판씩 나누므로 $nat ÷ ${euroRo(f)} 구합니다.',
      8 => '□ = $nat ÷ $f입니다. 나누는 분수의 분자와 분모를 바꾼 수(역수)를 곱합니다.',
      _ => '분수로 나눌 때는 나누는 분수의 분자와 분모를 바꾼 수(역수)를 곱합니다.',
    };
    final tail = switch (style) {
      2 || 8 => '□ = $answer',
      4 => '답: $answer번',
      7 => '답: $answer명',
      _ => null,
    };
    return MathProblem(
      question: q,
      answer: answer,
      explanation: _sol(
        why,
        '$nat ÷ $f = $nat × $inv = ${_chain([_fr(resN, resD), answer])}',
        tail,
      ),
      horizontalLayout: true,
    );
  }

  MathProblem _fractionDivProperNatural(Random r) {
    final d = 3 + r.nextInt(8);
    final n = _coprimeNumerator(r, d);
    // 결과 분모 d × nat 도 20 이하
    final nat = 2 + r.nextInt(min(9, maxElementaryDenominator ~/ d) - 1);
    final resN = n;
    final resD = d * nat;
    final answer = _fracAnswer(resN, resD);
    final f = '$n/$d';
    final style = r.nextInt(10);
    final q = switch (style) {
      0 => '$f ÷ $nat = ?',
      1 => '진분수 ${eulReul(f)} 자연수 ${euroRo('$nat')} 나누면 얼마인가요?',
      2 => '□ = ?   $f ÷ $nat = □',
      3 => '$f ÷ $nat = $f × 1/${nat}입니다. 계산한 값은 얼마인가요?',
      4 => '주스 ${eulReul(_fracQty(f, 'L'))} $nat명이 똑같이 나누어 마시면 한 명이 몇 L를 마시나요?',
      5 => '분모에 자연수를 곱하는 방법으로 $f ÷ ${eulReul('$nat')} 계산하세요.',
      6 => '$f ÷ $nat의 몫을 기약분수로 나타내세요.',
      7 => '${f}의 ${eunNeun('1/$nat')} 얼마인가요?',
      8 => '□/$resD = $f ÷ $nat일 때 □에 알맞은 수는?',
      _ => '끈 ${eulReul(_fracQty(f, 'm'))} 똑같이 $nat도막으로 자르면 한 도막은 몇 m인가요?',
    };
    final why = switch (style) {
      4 => '$nat명이 똑같이 나누므로 $f ÷ ${euroRo('$nat')} 구합니다.',
      7 => '${f}의 ${eunNeun('1/$nat')} $f ÷ ${gwaWa('$nat')} 같습니다.',
      _ when style == 9 => '$nat도막으로 똑같이 자르므로 $f ÷ ${euroRo('$nat')} 구합니다.',
      _ => '÷ ${eunNeun('$nat')} × ${gwaWa('1/$nat')} 같으므로 분모에 ${eulReul('$nat')} 곱합니다.',
    };
    final tail = switch (style) {
      2 => '□ = $answer',
      4 => '답: 한 명이 $answer L',
      8 => '□/$resD = $n/${resD}이므로 □ = $n',
      9 => '답: $answer m',
      _ => null,
    };
    return MathProblem(
      question: q,
      answer: style == 8 ? '$resN' : answer,
      explanation: _sol(
        why,
        '$f ÷ $nat = $f × 1/$nat = ${_chain(['$n/$resD', answer])}',
        tail,
      ),
      horizontalLayout: true,
    );
  }

  MathProblem _fractionDivImproperNatural(Random r) {
    final whole = 1 + r.nextInt(4);
    final d = 2 + r.nextInt(7);
    final n = _coprimeNumerator(r, d);
    // 결과 분모 d × nat 도 20 이하
    final nat = 2 + r.nextInt(min(7, maxElementaryDenominator ~/ d) - 1);
    final imp = whole * d + n;
    final resN = imp;
    final resD = d * nat;
    final answer = _fracAnswer(resN, resD);
    final m = '$whole $n/$d';
    final impF = '$imp/$d';
    final style = r.nextInt(10);
    final q = switch (style) {
      0 => '$m ÷ $nat = ?',
      1 => '대분수 ${eulReul(m)} ${euroRo('$nat')} 나누면 얼마인가요?',
      2 => '□ = ?   $m ÷ $nat = □',
      3 => '가분수 $impF ÷ $nat = ?',
      4 => '찰흙 ${eulReul(_fracQty(m, 'kg'))} $nat명이 똑같이 나누면 한 명이 몇 kg을 가지나요?',
      5 => '대분수를 가분수로 바꾸어 $m ÷ ${eulReul('$nat')} 계산하세요.',
      6 => '$impF ÷ $nat의 몫을 구하세요.',
      7 => '□/$resD = $m ÷ $nat일 때 □에 알맞은 수는?',
      8 => '가분수 ${eulReul(impF)} ${euroRo('$nat')} 나누면 얼마인가요?',
      _ => '리본 ${eulReul(_fracQty(m, 'm'))} $nat명이 똑같이 나누어 가지면 한 명이 몇 m를 가지나요?',
    };
    final givenMixed = style != 3 && style != 6 && style != 8;
    final why = switch (style) {
      4 || 9 => '$nat명이 똑같이 나누므로 $m ÷ ${euroRo('$nat')} 구합니다. 대분수는 가분수로 바꿉니다.',
      _ when givenMixed => '대분수를 가분수로 바꾼 뒤, 분모에 자연수를 곱합니다.',
      _ => '÷ ${eunNeun('$nat')} × ${gwaWa('1/$nat')} 같으므로 분모에 ${eulReul('$nat')} 곱합니다.',
    };
    final calc = '${givenMixed ? '$m = $impF → ' : ''}'
        '$impF ÷ $nat = $impF × 1/$nat = ${_chain(['$imp/$resD', answer])}';
    final tail = switch (style) {
      2 => '□ = $answer',
      4 => '답: 한 명이 ${_ansQty(answer, 'kg')}',
      7 => '□/$resD = $imp/${resD}이므로 □ = $imp',
      9 => '답: 한 명이 ${_ansQty(answer, 'm')}',
      _ => null,
    };
    return MathProblem(
      question: q,
      answer: style == 7 ? '$resN' : answer,
      explanation: _sol(why, calc, tail),
      horizontalLayout: style < 8,
    );
  }

  MathProblem _fractionDivBasic(Random r) {
    final (n1, d1, n2, d2) = _randomProperDivPair(r);
    final resN = n1 * d2;
    final resD = d1 * n2;
    final answer = _fracAnswer(resN, resD);
    final a = '$n1/$d1';
    final b = '$n2/$d2';
    final inv = _fr(d2, n2);
    final style = r.nextInt(10);
    final q = switch (style) {
      0 => '$a ÷ $b = ?',
      1 => '$a ÷ $b의 몫을 구하세요.',
      2 => '□ = ?   $a ÷ $b = □',
      3 => '$a ÷ $b = $a × ${inv}입니다. 계산한 값은 얼마인가요?',
      4 => '${eulReul(a)} ${euroRo(b)} 나누면 얼마인가요?',
      5 => '${euroRo(b)} 나누는 것은 ${eulReul(inv)} 곱하는 것과 같습니다. $a ÷ $b = ?',
      6 => '$a ÷ $b를 계산하여 기약분수로 나타내세요.',
      7 => '$a ÷ ${eulReul(b)} 역수의 곱셈으로 바꾸어 계산할 때, 약분하기 전 분자는 얼마인가요?',
      8 => '$a ÷ ${eulReul(b)} 역수의 곱셈으로 바꾸어 계산할 때, 약분하기 전 분모는 얼마인가요?',
      _ => '나눗셈을 곱셈으로 바꾸어 $a ÷ ${eulReul(b)} 계산하세요.',
    };
    final calc = '$a ÷ $b = $a × $inv = ($n1 × $d2)/($d1 × $n2) = '
        '${_chain([_fr(resN, resD), answer])}';
    final tail = switch (style) {
      2 => '□ = $answer',
      6 => '답: $answer',
      7 => '약분하기 전 분자: $n1 × $d2 = $resN',
      8 => '약분하기 전 분모: $d1 × $n2 = $resD',
      _ => null,
    };
    return MathProblem(
      question: q,
      answer: switch (style) {
        7 => '$resN',
        8 => '$resD',
        _ => answer,
      },
      explanation: _sol(
        '분수로 나눌 때는 나누는 분수의 분자와 분모를 바꾼 수(역수)를 곱합니다.',
        calc,
        tail,
      ),
      horizontalLayout: true,
    );
  }

  MathProblem _fractionDivSimplify(Random r) {
    final (n1, d1, n2, d2) = _randomSimplifyingDivPair(r);
    final rawN = n1 * d2;
    final rawD = d1 * n2;
    final g = _gcd(rawN, rawD);
    final sn = rawN ~/ g;
    final sd = rawD ~/ g;
    final answer = _fracAnswer(rawN, rawD);
    final a = '$n1/$d1';
    final b = '$n2/$d2';
    final inv = _fr(d2, n2);
    final raw = '$rawN/$rawD';
    var style = r.nextInt(10);
    // □/(기약분수 분모) 유형은 몫이 자연수가 아닐 때만
    if (style == 8 && sd == 1) style = 0;
    final q = switch (style) {
      0 => '$a ÷ $b = ? (기약분수로)',
      1 => '$a ÷ ${eulReul(b)} 계산하여 약분한 값을 구하세요.',
      2 => '□ = ?   $a ÷ $b = □ (기약분수)',
      3 => '$a ÷ $b = ? (약분하여 답하세요)',
      4 => '$a ÷ ${eulReul(b)} 계산하여 가장 간단한 분수로 나타내세요.',
      5 => '${eulReul(raw)} 기약분수로 나타내세요. ($a ÷ $b의 계산 결과)',
      6 => '역수를 곱하여 $a ÷ ${eulReul(b)} 계산하고 기약분수로 나타내세요.',
      7 => '${eulReul(raw)} 분자와 분모의 최대공약수 ${euroRo('$g')} 나누어 약분하면?',
      8 => '$a ÷ $b = □/$sd일 때 □에 알맞은 수는?',
      _ => '${eulReul(a)} ${euroRo(b)} 나눈 값을 기약분수로 나타내세요.',
    };
    final reduce = '분자와 분모를 최대공약수 ${euroRo('$g')} 나누면 $raw = $answer'
        '${style == 8 ? '이므로 □ = $sn' : (style == 2 ? '이므로 □ = $answer' : '')}';
    return MathProblem(
      question: q,
      answer: style == 8 ? '$sn' : answer,
      explanation: _sol(
        '나누는 분수의 분자와 분모를 바꾼 수(역수)를 곱한 뒤 약분합니다.',
        '$a ÷ $b = $a × $inv = $raw',
        reduce,
      ),
      horizontalLayout: true,
    );
  }

  MathProblem _fractionDivWordProblem(Random r) {
    final contexts = [
      // 분수만큼 나눌 수 있는 것만 (연필 4/7자루 같은 상황 제외), 세는 말은 상황에 맞게
      ('사과', '개', '접시', '담'),
      ('주스', 'L', '병', '따르'),
      ('리본', 'm', '도막', '자르'),
      ('밀가루', 'kg', '봉지', '담'),
      ('철사', 'm', '도막', '자르'),
      ('초콜릿', '개', '조각', '나누'),
      ('물', 'L', '컵', '따르'),
      ('종이', '장', '조각', '자르'),
      ('케이크', '개', '접시', '담'),
      ('찰흙', 'kg', '덩어리', '나누'),
      ('우유', 'L', '병', '나누'),
      ('설탕', 'kg', '봉지', '담'),
    ];
    final c = contexts[r.nextInt(contexts.length)];
    final total = 2 + r.nextInt(8);
    final per = 2 + r.nextInt(6);
    // 사람 수·그릇 수가 자연수가 되도록, 나누는 분수는 기약분수로
    var each = 1 + r.nextInt(per - 1);
    while ((total * per) % each != 0 || _gcd(each, per) != 1) {
      each = 1 + r.nextInt(per - 1);
    }
    final resN = total * per;
    final resD = each;
    final answer = _fracAnswer(resN, resD);
    final phrase = r.nextInt(5);
    final f = '$each/$per';
    final qty = _fracQty(f, c.$2);
    final whole = eulReul('$total${c.$2}');
    final q = switch (phrase) {
      0 => '${c.$1} $whole 한 사람당 $qty씩 ${verbMyeon(c.$4)} 몇 명에게 줄 수 있나요?',
      1 => '${c.$1} $whole $qty씩 나누면 몇 ${iGa(c.$3)} 되나요?',
      2 => '${c.$1} $whole 한 사람에게 $qty씩 주면 몇 명에게 줄 수 있나요?',
      3 => '$total ÷ $f = ?',
      _ => '${c.$1} $whole 한 ${c.$3}에 $qty씩 ${verbMyeon(c.$4)} 몇 ${iGa(c.$3)} 되나요?',
    };
    final why = phrase == 3
        ? '분수로 나눌 때는 나누는 분수의 분자와 분모를 바꾼 수(역수)를 곱합니다.'
        : '$total${c.$2} 안에 ${iGa(qty)} 몇 번 들어가는지 구하므로 $total ÷ ${euroRo(f)} 계산합니다.';
    final tail = switch (phrase) {
      0 || 2 => '답: $answer명',
      1 || 4 => '답: $answer${c.$3}',
      _ => null,
    };
    return MathProblem(
      question: q,
      answer: answer,
      explanation: _sol(
        why,
        '$total ÷ $f = $total × ${_fr(per, each)} = ${_chain([_fr(resN, resD), answer])}',
        tail,
      ),
    );
  }

  // ============================================================
  // E-DM / E-DD  소수 곱셈·나눗셈 (각 10+ 유형 × 파라미터 스윕)
  // ============================================================

  static const _decimalOpWordContexts = [
    ('사과', 'kg', '무게'),
    ('주스', 'L', '양'),
    ('리본', 'm', '길이'),
    ('철사', 'cm', '길이'),
    ('밀가루', 'kg', '양'),
    ('물', 'L', '부피'),
    ('우유', 'L', '양'),
    ('설탕', 'kg', '무게'),
  ];

  String _decFixed(double v, int places) => v.toStringAsFixed(places);

  /// 결과(정답) 표기: 끝자리 0 제거 (9.0 → 9, 2.40 → 2.4). 정답 비교는 9와 9.0을 같게 봅니다.
  String _decClean(double v, int places) {
    final s = v.toStringAsFixed(places);
    if (!s.contains('.')) return s;
    return s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

  MathProblem _decimalMulNatural(Random r) {
    final nat = 2 + r.nextInt(14);
    final tenths = 1 + r.nextInt(9);
    final dec = tenths / 10;
    final decStr = _decFixed(dec, 1);
    final answer = _decClean(nat * dec, 1);
    final style = r.nextInt(10);
    final c = _decimalOpWordContexts[r.nextInt(_decimalOpWordContexts.length)];
    final q = switch (style) {
      0 => '$nat × $decStr = ?',
      1 => '$decStr × $nat = ?',
      2 => '□ = ?   $nat × $decStr = □',
      3 => '자연수 $nat에 소수 ${eulReul(decStr)} 곱하면 얼마인가요?',
      4 => '소수 ${eulReul(decStr)} $nat배 하면 얼마인가요?',
      5 => '$nat × 0.$tenths = ?',
      6 => '${c.$1} 한 개 $decStr${c.$2}, $nat개면 ${c.$3}는?',
      7 => '0.$tenths × $nat = ? (자연수 곱)',
      8 => '□ × $decStr = $answer 일 때 □는?',
      _ => '${gwaWa('$nat')} ${eunNeun(decStr)} 곱은 얼마인가요?',
    };
    final ans = style == 8 ? '$nat' : answer;
    return MathProblem(
      question: q,
      answer: ans,
      explanation: '$nat × $decStr = ($nat × $tenths) ÷ 10 = $answer',
      horizontalLayout: style < 7,
    );
  }

  MathProblem _decimalMulOnePlace(Random r) {
    final aD = 2 + r.nextInt(8);
    final bD = 2 + r.nextInt(8);
    final a = aD / 10;
    final b = bD / 10;
    final aStr = _decFixed(a, 1);
    final bStr = _decFixed(b, 1);
    final answer = _decClean(a * b, 2);
    final style = r.nextInt(10);
    final c = _decimalOpWordContexts[r.nextInt(_decimalOpWordContexts.length)];
    final q = switch (style) {
      0 => '$aStr × $bStr = ?',
      1 => '$bStr × $aStr = ?',
      2 => '□ = ?   $aStr × $bStr = □',
      3 => '한 자리 소수끼리 곱: $aStr × $bStr',
      4 => '0.$aD × 0.$bD = ?',
      5 => '소수 첫째 자리 곱: $aStr × $bStr',
      6 => '${c.$1} $aStr${c.$2}의 $bStr배는 몇 ${c.$2}인가요?',
      7 => '$aStr × □ = $answer 일 때 □는?',
      8 => '$aD × $bD = ${aD * bD}를 이용하여 $aStr × $bStr를 계산하세요.',
      _ => '두 소수의 곱: $aStr, $bStr',
    };
    final ans = style == 7 ? bStr : answer;
    return MathProblem(
      question: q,
      answer: ans,
      explanation: '$aStr × $bStr = ($aD × $bD) ÷ 100 = $answer',
      horizontalLayout: true,
    );
  }

  MathProblem _decimalMulTwoPlaces(Random r) {
    final a1 = 1 + r.nextInt(9);
    final a2 = 1 + r.nextInt(9);
    final b = 2 + r.nextInt(8);
    final dec = (a1 * 10 + a2) / 100;
    final decStr = _decFixed(dec, 2);
    final answer = _decClean(dec * b, 2);
    final style = r.nextInt(10);
    final c = _decimalOpWordContexts[r.nextInt(_decimalOpWordContexts.length)];
    final q = switch (style) {
      0 => '$decStr × $b = ?',
      1 => '$b × $decStr = ?',
      2 => '□ = ?   $decStr × $b = □',
      3 => '둘째 자리 소수 × 자연수: $decStr × $b',
      4 => '0.$a1$a2 × $b = ?',
      5 => '자릿수 맞춰 곱하기: $decStr × $b',
      6 => '${c.$1} $decStr${c.$2}씩 $b묶음이면 ${c.$3}는?',
      7 => '$decStr × □ = $answer 일 때 □는?',
      8 => '소수 둘째 자리 × $b: $decStr × $b',
      _ => '${gwaWa(decStr)} ${eunNeun('$b')} 곱은 얼마인가요?',
    };
    final ans = style == 7 ? '$b' : answer;
    return MathProblem(
      question: q,
      answer: ans,
      explanation: '$decStr × $b = ${a1 * 10 + a2} × $b ÷ 100 = $answer',
      horizontalLayout: true,
    );
  }

  MathProblem _decimalDivNatural(Random r) {
    final nat = 2 + r.nextInt(8);
    var qT = 1 + r.nextInt(9);
    // 1.0 ÷ 5 처럼 나뉠 수가 자연수(x.0)가 되는 경우 제외
    while ((qT * nat) % 10 == 0) {
      qT = 1 + r.nextInt(9);
    }
    final dec = (qT * nat) / 10;
    final decStr = _decFixed(dec, 1);
    final answer = _decFixed(qT / 10.0, 1);
    final style = r.nextInt(10);
    final c = _decimalOpWordContexts[r.nextInt(_decimalOpWordContexts.length)];
    final q = switch (style) {
      0 => '$decStr ÷ $nat = ?',
      1 => '□ = ?   $decStr ÷ $nat = □',
      2 => '소수 ${eulReul(decStr)} 자연수 ${euroRo('$nat')} 나누면 얼마인가요?',
      3 => '소수 ÷ 자연수: $decStr ÷ $nat',
      4 => '$decStr ÷ $nat = ? (몫은 소수)',
      5 => '${c.$1} $decStr${c.$2}를 $nat명이 똑같이 나누면 한 사람의 몫은 몇 ${c.$2}?',
      6 => '$decStr ÷ □ = $answer 일 때 □는?',
      7 => '자연수로 나누기: $decStr ÷ $nat',
      8 => '□ ÷ $nat = $answer 일 때 □는?',
      _ => '${eulReul(decStr)} ${euroRo('$nat')} 나눈 값은 얼마인가요?',
    };
    final ans = switch (style) {
      6 => '$nat',
      8 => decStr,
      _ => answer,
    };
    return MathProblem(
      question: q,
      answer: ans,
      explanation: '$decStr ÷ $nat = $answer',
      horizontalLayout: style < 6,
    );
  }

  MathProblem _decimalDivByDecimal(Random r) {
    final b = 2 + r.nextInt(8);
    final quot = 2 + r.nextInt(10);
    final a = quot * b;
    final bStr = _decFixed(b / 10, 1);
    final answer = '${quot * 10}';
    final style = r.nextInt(10);
    final c = _decimalOpWordContexts[r.nextInt(_decimalOpWordContexts.length)];
    final q = switch (style) {
      0 => '$a ÷ $bStr = ?',
      1 => '□ = ?   $a ÷ $bStr = □',
      2 => '자연수 ${eulReul('$a')} 소수 ${euroRo(bStr)} 나누면 얼마인가요?',
      3 => '$a ÷ 0.$b = ?',
      4 => '소수점 이동: $a ÷ $bStr = ?',
      5 => '나누기는 곱하기로: $a ÷ $bStr = $a × 10 ÷ $b',
      6 => '${c.$1} $a${c.$2}를 $bStr${c.$2}씩 나누면 몇 번?',
      7 => '$a ÷ □ = $answer 일 때 □는?',
      8 => '0.$b가 $a 안에 몇 번 들어가나요?',
      _ => '$a ÷ $bStr의 몫은 얼마인가요?',
    };
    final ans = style == 7 ? bStr : answer;
    return MathProblem(
      question: q,
      answer: ans,
      explanation: '$a ÷ $bStr = $a × 10 ÷ $b = ${a * 10} ÷ $b = $answer',
      horizontalLayout: true,
    );
  }

  MathProblem _decimalDivBasic(Random r) {
    const pairs = [(1, 2), (1, 5), (2, 5), (3, 2), (4, 5), (6, 4)];
    final pair = pairs[r.nextInt(pairs.length)];
    final d1 = pair.$1;
    final d2 = pair.$2;
    final divisor = d1 + d2 / 10;
    final divStr = _decFixed(divisor, 1);
    var quot = 2 + r.nextInt(9);
    // 나뉠 수도 소수가 되게 (10.0 ÷ 2.5 처럼 x.0 이 되는 경우 제외)
    while (((d1 * 10 + d2) * quot) % 10 == 0) {
      quot = 2 + r.nextInt(9);
    }
    final dividend = divisor * quot;
    final divStr2 = _decClean(dividend, 1);
    final answer = '$quot';
    final style = r.nextInt(10);
    final c = _decimalOpWordContexts[r.nextInt(_decimalOpWordContexts.length)];
    final q = switch (style) {
      0 => '$divStr2 ÷ $divStr = ?',
      1 => '□ = ?   $divStr2 ÷ $divStr = □',
      2 => '소수 ÷ 소수: $divStr2 ÷ $divStr',
      3 => '소수점 맞춰 나누기: $divStr2 ÷ $divStr',
      4 => '$divStr2 ÷ $d1.$d2 = ?',
      5 => '${c.$1} $divStr2${c.$2}를 $divStr${c.$2}씩 나누면?',
      6 => '$divStr2 ÷ □ = $answer 일 때 □는?',
      7 => '나눗셈 기초: $divStr2 ÷ $divStr',
      8 => '□ ÷ $divStr = $answer 일 때 □는?',
      _ => '${eulReul(divStr2)} ${euroRo(divStr)} 나눈 값은 얼마인가요?',
    };
    final ans = switch (style) {
      6 => divStr,
      8 => _decClean(dividend, 1),
      _ => answer,
    };
    return MathProblem(
      question: q,
      answer: ans,
      explanation: '$divStr2 ÷ $divStr = $answer\n소수 나눗셈은 피제수·제수의 소수점을 맞춥니다.',
      horizontalLayout: true,
    );
  }

  // ============================================================
  // 비와 비율 (E-RT) + 백분율 (E-PCT) 보강 생성기
  // ============================================================

  MathProblem _ratioBasic(Random r) {
    final a = 2 + r.nextInt(8);
    final b = 3 + r.nextInt(9);
    final styles = [
      '$a : $b 을 간단히 나타내면?',
      '전체 $a+$b 중 $a의 비는?',
      '비율 $a:$b 을 분수로 쓰면?',
    ];
    final q = styles[r.nextInt(styles.length)];
    final g = _gcd(a, b);
    final answer = '${a ~/ g}:${b ~/ g}';

    return MathProblem(
      question: q,
      answer: answer,
      explanation: '$a : $b 의 최대공약수 $g 로 나누면 $answer\n'
          '비는 두 수의 비교를 간단한 정수 비로 나타낸 것입니다.',
    );
  }

  MathProblem _equivalentRatio(Random r) {
    final baseA = 2 + r.nextInt(5);
    final baseB = 3 + r.nextInt(6);
    final mul = 2 + r.nextInt(4);
    final a = baseA * mul;
    final b = baseB * mul;
    final answer = '$baseA:$baseB';

    return MathProblem(
      question: '$a : $b 과 같은 비는?',
      answer: answer,
      explanation: '$a : $b 을 $mul로 나누면 $answer\n'
          '같은 비율을 나타내는 여러 쌍을 등가비율이라고 합니다.',
    );
  }

  MathProblem _proportionBasic(Random r) {
    final a = 2 + r.nextInt(6);
    final b = 3 + r.nextInt(7);
    final c = 4 + r.nextInt(8);
    final d = (b * c) ~/ a; // 정수로 맞춤
    final answer = '$d';

    return MathProblem(
      question: '$a : $b = $c : □ , □은?',
      answer: answer,
      explanation: '비례식에서는 외항의 곱 = 내항의 곱\n$a × □ = $b × $c → □ = $answer',
    );
  }

  MathProblem _ratioDistribution(Random r) {
    final total = 24 + r.nextInt(37); // 24~60
    final p1 = 1 + r.nextInt(4);
    final p2 = 1 + r.nextInt(4);
    final sum = p1 + p2;
    final part1 = total * p1 ~/ sum;
    final answer = '$part1 : ${total - part1}';

    return MathProblem(
      question: '전체 $total 을 $p1 : $p2 로 나누면 한쪽은?',
      answer: answer,
      explanation: '전체를 $sum으로 나누어 $p1몫과 $p2몫으로 배분합니다.',
    );
  }

  MathProblem _ratioWordProblem(Random r) {
    final contexts = ['사과와 배', '남학생과 여학생', '빨간색과 파란색'];
    final ctx = contexts[r.nextInt(contexts.length)];
    final a = 3 + r.nextInt(5);
    final b = 2 + r.nextInt(5);
    final totalParts = a + b;
    final total = totalParts * (2 + r.nextInt(4));
    final answer = '${total * a ~/ totalParts}';

    return MathProblem(
      question: '$ctx 의 비가 $a:$b 입니다. 전체 $total 개 중 $a에 해당하는 것은?',
      answer: answer,
      explanation: '전체를 ${a + b}으로 나누어 $a몫을 계산합니다.',
    );
  }

  MathProblem _percentConcept(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r, count: 12);
    final p = (r.nextInt(19) + 1) * 5; // 5,10,...,95
    // 시각 문제 (100칸 그리드) — PercentGridWidget 트리거: question에 '100칸' 포함
    if (style < 5) {
      final question = switch (style) {
        0 => '다음 백분율 $p%를 100칸에 색칠로 나타내 보세요.',
        1 => '$p%를 100칸 그리드에 색칠해 나타내 보세요.',
        2 => '100칸 중 $p%에 해당하는 칸을 색칠해 보세요.',
        3 => '백분율 $p% — 100칸에 알맞게 색칠하세요.',
        _ => '전체 100칸 중 $p%를 색칠로 나타내 보세요.',
      };
      return MathProblem(
        question: question,
        answer: '$p',
        explanation: '$p% 는 전체 100 중 $p칸을 의미합니다.\n'
            '그래서 100칸 그리드에서 정확히 $p칸을 채우면 됩니다.',
      );
    }
    final question = switch (style - 5) {
      0 => '$p%는 전체 100 중 몇 칸인가요?',
      1 => '□ = ?   $p% = 전체 100 중 □칸',
      2 => '100분의 $p는 몇 칸인가요?',
      3 => '백분율 $p%를 칸 수로 나타내면?',
      4 => '□ 칸 = ?   $p% (= 100분의 $p)',
      5 => '전체가 100일 때 $p%는 몇인가요?',
      6 => '$p%를 칸 수(자연수)로 쓰면?',
      _ => '100을 기준으로 $p%에 해당하는 수는?',
    };
    return MathProblem(
      question: question,
      answer: '$p',
      explanation: '백분율(%)은 "100분의 몇"을 뜻하므로 $p% = $p칸입니다.',
    );
  }

  MathProblem _percentDiscount(Random r) {
    final original = 10000 * (2 + r.nextInt(8));
    final rate = 10 + r.nextInt(7) * 5; // 10~40%
    final discount = original * rate ~/ 100;
    final sale = original - discount;
    final answer = '$sale';

    return MathProblem(
      question: '정가 $original 원인 물건을 $rate% 할인하면 판매가는?',
      answer: answer,
      explanation: '할인액 = $original × $rate% = $discount 원\n'
          '판매가 = $original - $discount = $sale 원',
    );
  }

  MathProblem _percentIncrease(Random r) {
    final original = 8000 * (2 + r.nextInt(6));
    final rate = 10 + r.nextInt(6) * 5;
    final increase = original * rate ~/ 100;
    final newPrice = original + increase;
    final answer = '$newPrice';

    return MathProblem(
      question: '원가 $original 원인 물건을 $rate% 인상하면 새로운 가격은?',
      answer: answer,
      explanation: '인상액 = $original × $rate% = $increase\n'
          '새 가격 = $original + $increase = $newPrice',
    );
  }

  MathProblem _percentConcentration(Random r) {
    final total = 20 * (5 + r.nextInt(6));
    final percent = 10 + r.nextInt(7) * 5;
    final solute = total * percent ~/ 100;
    final answer = '$solute';

    return MathProblem(
      question: '전체 $total g 용액 중 용질이 $percent%라면 용질은 몇 g?',
      answer: answer,
      explanation: '용질 = 전체 × 농도% = $total × $percent% = $solute g',
    );
  }

  MathProblem _percentWordProblem(Random r) {
    final total = 40 * (2 + r.nextInt(8));
    final percent = const [50, 60, 70, 75, 80, 90][r.nextInt(6)];
    final part = total * percent ~/ 100;
    return switch (r.nextInt(4)) {
      0 => MathProblem(
        question: '시험에서 $total점 만점에 $part점을 받았습니다. 몇 %인가요?',
        answer: '$percent',
        explanation: '백분율 = (부분 ÷ 전체) × 100 = ($part ÷ $total) × 100 = $percent%',
      ),
      1 => MathProblem(
        question: '전체 $total명 중 $percent%가 참석했습니다. 몇 명인가요?',
        answer: '$part',
        explanation: '부분 = 전체 × 백분율 = $total × $percent% = $part명',
      ),
      2 => MathProblem(
        question: '책 $total권 중 $part권을 읽었습니다. 읽은 책은 몇 %인가요?',
        answer: '$percent',
        explanation: '백분율 = (읽은 수 ÷ 전체 수) × 100 = ($part ÷ $total) × 100 = $percent%',
      ),
      _ => MathProblem(
        question: '저축 목표 $total만 원 중 $percent%를 모았습니다. 모은 금액은 몇 만 원인가요?',
        answer: '$part',
        explanation: '모은 금액 = 목표 금액 × 백분율 = $total × $percent% = $part만 원',
      ),
    };
  }

  MathProblem _percentConvert(Random r) {
    final p = (r.nextInt(18) + 1) * 5;
    final style = r.nextInt(3);
    if (style == 0) {
      return MathProblem(
        question: '$p%를 소수로 나타내면?',
        answer: _decClean(p / 100, 2),
        explanation: '$p% = $p ÷ 100 = ${p / 100}',
      );
    } else {
      final g = _gcd(p, 100);
      return MathProblem(
        question: '$p%를 분수로 나타내면? (약분하세요)',
        answer: '${p ~/ g}/${100 ~/ g}',
        explanation: '$p% = $p/100 → 약분 ${p ~/ g}/${100 ~/ g}',
      );
    }
  }

  // 여러가지 수 고급 보강
  MathProblem _advancedProportionWord(Random r) {
    final a = 2 + r.nextInt(4);
    final b = 3 + r.nextInt(4);
    final c = 2 + r.nextInt(4);
    final d = 4 + r.nextInt(4);
    final rawA = a * c;
    final rawC = d * b;
    final g = _gcd(rawA, rawC);
    final ratio = '${rawA ~/ g}:${rawC ~/ g}';
    return MathProblem(
      question: 'A:B = $a:$b, B:C = $c:$d 일 때 A:C는?',
      answer: ratio,
      explanation: 'B를 ${b * c}으로 맞추면 A:B:C = ${rawA}:${b * c}:$rawC이므로 A:C = $ratio',
    );
  }

  MathProblem _ratioSpeedConcentration(Random r) {
    final speed = const [40, 60, 80][r.nextInt(3)];
    final hours = 1 + r.nextInt(3);
    final moved = speed * hours;
    final percent = const [20, 25, 40, 50][r.nextInt(4)];
    final total = moved * 100 ~/ percent;
    return MathProblem(
      question: '시속 ${speed}km로 $hours시간 간 거리는 전체의 $percent%이다. 전체 거리는?',
      answer: '$total',
      explanation: '이동 거리 = $speed × $hours = $moved km → 전체 = $moved ÷ $percent% = $total km',
    );
  }

  MathProblem _percentError(Random r) {
    final actual = 100 * (2 + r.nextInt(5));
    final rate = const [2, 4, 5, 10][r.nextInt(4)];
    final difference = actual * rate ~/ 100;
    final measured = r.nextBool() ? actual + difference : actual - difference;
    return MathProblem(
      question: '실제 값 $actual, 측정 값 $measured일 때 퍼센트 오차는?',
      answer: '$rate',
      explanation: '오차 = |$measured − $actual| = $difference, 퍼센트 오차 = $difference ÷ $actual × 100 = $rate%',
    );
  }

  MathProblem _successivePercent(Random r) {
    final increase = const [10, 20, 30, 40, 50, 60, 70, 80, 90][r.nextInt(9)];
    final decrease = const [10, 20, 30, 40, 50, 60, 70, 80, 90][r.nextInt(9)];
    final finalPercent = (100 + increase) * (100 - decrease) ~/ 100;
    return MathProblem(
      question: '가격이 $increase% 올랐다가 다시 $decrease% 내렸다. 원래 가격 대비 최종 가격은 몇 %인가요?',
      answer: '$finalPercent',
      explanation: '(1 + $increase/100) × (1 − $decrease/100) = $finalPercent/100 → $finalPercent%',
    );
  }

  // === 여러가지 수 대폭 보강용 Generator ===
  MathProblem _mapScaleDistance(Random r) {
    final scale = 50000 + r.nextInt(5) * 10000;
    final mapDist = 3 + r.nextInt(8);
    final realDist = _decClean(mapDist * scale / 100000, 1);
    return MathProblem(
      question: '지도 비율 1:$scale 에서 지도상 거리 ${mapDist}cm는 실제로 몇 km인가?',
      answer: realDist,
      explanation: '지도 1cm = 실제 ${_decClean(scale / 100000, 1)}km → ${mapDist}cm = $mapDist × ${_decClean(scale / 100000, 1)} = $realDist km',
    );
  }

  MathProblem _advancedDistribution(Random r) {
    final ratios = const [
      (2, 3, 4),
      (3, 5, 2),
      (4, 6, 5),
      (5, 2, 3),
    ][r.nextInt(4)];
    final sum = ratios.$1 + ratios.$2 + ratios.$3;
    final unit = 20 + r.nextInt(6) * 10;
    final total = sum * unit;
    final largest = [ratios.$1, ratios.$2, ratios.$3].reduce((a, b) => a > b ? a : b);
    final answer = largest * unit;
    return MathProblem(
      question: '전체 $total원을 ${ratios.$1}:${ratios.$2}:${ratios.$3}으로 나누면 가장 많이 받는 사람은 얼마를 받나요?',
      answer: '$answer',
      explanation: '전체 ${sum}등분 중 가장 큰 ${largest}등분 → $total × $largest/$sum = $answer원',
    );
  }

  MathProblem _percentOriginalPrice(Random r) {
    final original = 10000 * (9 + r.nextInt(8));
    final rate = 20 + r.nextInt(4) * 10;
    final sale = original * (100 - rate) ~/ 100;
    return MathProblem(
      question: '$rate% 할인된 가격이 ${sale}원입니다. 원래 가격은?',
      answer: '$original',
      explanation: '원가 × (1 − $rate/100) = $sale → 원가 = $sale ÷ ${_decClean((100 - rate) / 100, 1)} = $original',
    );
  }

  MathProblem _percentComparison(Random r) {
    final increase = const [10, 20, 25, 30, 50][r.nextInt(5)];
    final decrease = const [10, 20, 25, 30, 40][r.nextInt(5)];
    final numerator = (100 + increase) * (100 - decrease);
    final denominator = 10000;
    final g = _gcd(numerator, denominator);
    final ratio = '${numerator ~/ g}:${denominator ~/ g}';
    return MathProblem(
      question: 'A는 B보다 $increase% 많고, B는 C보다 $decrease% 적다. A와 C의 비는?',
      answer: ratio,
      explanation: 'A = ${100 + increase}/100 × B, B = ${100 - decrease}/100 × C이므로 A:C = $ratio',
    );
  }

  MathProblem _ratioComprehensive(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final a = 2 + r.nextInt(4);
    final b = 3 + r.nextInt(5);
    final k = 2 + r.nextInt(4);
    final c = a * k;
    final d = b * k;
    return switch (style % 10) {
      0 => MathProblem(
        question: '$a : $b = $c : x 일 때 x는?',
        answer: '$d',
        explanation: '외항의 곱 = 내항의 곱',
      ),
      1 => MathProblem(
        question: '전체 ${(a + b) * 12} 을 $a:$b 로 나누면 큰 쪽은?',
        answer: '${(a + b) * 12 * b ~/ (a + b)}',
        explanation: '비례 배분',
      ),
      2 => _equivalentRatio(r),
      _ => _proportionBasic(r),
    };
  }

  MathProblem _ratioSpeedTimeDistance(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final speed = 40 + r.nextInt(6) * 10;
    final hours = 2 + r.nextInt(4);
    final dist = speed * hours;
    final pct = const [20, 25, 40, 50][r.nextInt(4)];
    final total = dist * 100 ~/ pct;
    return switch (style % 8) {
      0 => MathProblem(
        question: '시속 ${speed}km로 $hours시간 이동한 거리는?',
        answer: '$dist',
        explanation: '거리 = 속력 × 시간',
      ),
      1 => MathProblem(
        question: '거리 ${dist}km를 시속 ${speed}km로 가면 몇 시간?',
        answer: '$hours',
        explanation: '시간 = 거리 ÷ 속력',
      ),
      2 => MathProblem(
        question: '$hours시간에 ${dist}km 이동한 속력은?',
        answer: '$speed',
        explanation: '속력 = 거리 ÷ 시간',
      ),
      _ => MathProblem(
        question: '이동거리 $dist km가 전체 $total km의 몇 %인가?',
        answer: '$pct',
        explanation: '이동거리 ÷ 전체 × 100 = $dist ÷ $total × 100 = $pct',
      ),
    };
  }

  MathProblem _ratioFinalWord(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final (item, unit) = ElementaryProblemGuidelines.pickIntegerContext(r);
    final a = 2 + r.nextInt(4);
    final b = 3 + r.nextInt(4);
    final total = (a + b) * (3 + r.nextInt(5));
    return switch (style % 8) {
      0 => _ratioWordProblem(r),
      1 => _advancedDistribution(r),
      2 => MathProblem(
        question: '$item $unit 의 비가 $a:$b, 전체 $total $unit 중 $a에 해당하는 양은?',
        answer: '${total * a ~/ (a + b)}',
        explanation: '전체를 $a+$b 로 나눔',
      ),
      _ => _mapScaleDistance(r),
    };
  }

  MathProblem _percentIncreaseThenDiscount(Random r) {
    final original = 40000 + r.nextInt(5) * 20000;
    final up = 10 + r.nextInt(3) * 5;
    final down = 10 + r.nextInt(3) * 5;
    final afterUp = original * (100 + up) ~/ 100;
    final finalPrice = afterUp * (100 - down) ~/ 100;
    return MathProblem(
      question: '가격 $original 원이 $up% 인상 후 $down% 할인되면 최종 가격은?',
      answer: '$finalPrice',
      explanation: '인상 후 할인 순서대로 계산',
    );
  }

  MathProblem _percentAccuracyError(Random r) {
    final actual = 100 * (2 + r.nextInt(4));
    final error = 2 + r.nextInt(8);
    final diff = actual * error ~/ 100;
    final measured = actual + (r.nextBool() ? 1 : -1) * diff;
    return MathProblem(
      question: '실제값 $actual, 측정값 $measured 일 때 퍼센트 오차는?',
      answer: '$error',
      explanation: '|측정 − 실제| ÷ 실제 × 100 = $diff ÷ $actual × 100 = $error',
    );
  }

  MathProblem _percentRealLifeComprehensive(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r);
    return switch (style % 6) {
      0 => _percentWordProblem(r),
      1 => _percentConcentration(r),
      2 => _percentConvert(r),
      _ => _percentDiscount(r),
    };
  }

  MathProblem _percentRatioConnection(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final part = 3 + r.nextInt(5);
    final whole = const [20, 25, 50][r.nextInt(3)];
    final pct = part * 100 ~/ whole;
    return switch (style % 6) {
      0 => MathProblem(
        question: '전체 $whole 중 ${eunNeun('$part')} 몇 %인가요?',
        answer: '$pct',
        explanation: '$part ÷ $whole × 100 = $pct',
      ),
      // 5의 배수 %만 → 약분한 분모가 20 이하 (16% = 4/25 같은 답 제외)
      1 => () {
        final p = (1 + r.nextInt(19)) * 5;
        return MathProblem(
          question: '$p% 는 분수로?',
          answer: _fracAnswer(p, 100),
          explanation: '백분율을 분수로: $p% = $p/100 = ${_fracAnswer(p, 100)}',
        );
      }(),
      _ => _equivalentRatio(r),
    };
  }

  // ============================================================
  // 식 만들기 + 변수 대입 (E-EX 시리즈) - 문장 → 식 보강
  // 사용자 요청: 문자로 식 제시 → 숫자 대입 (초반은 화살표 시각화)
  // ============================================================

  MathProblem _expressionFromSentence(Random r) {
    // 간단한 식 만들기 (아직 대입 전) - 더 많은 템플릿으로 50+ 변이 지원
    final base = 2 + r.nextInt(5);
    final qty = 3 + r.nextInt(5);
    final price = 100 * (2 + r.nextInt(9));
    final templates = [
      ('사과 1개당 $price 원, $qty 개 사면 전체 금액은?', '$price × $qty'),
      ('공책 1권 ${price+200}원, $qty 권 사면?', '${price+200} × $qty'),
      ('한 변의 길이가 $base cm인 정사각형의 둘레는?', '$base × 4'),
      ('시속 ${base*10} km로 $qty 시간 가는 거리는?', '${base*10} × $qty'),
      ('1명당 ${price ~/ 10} 원, $qty 명이면?', '${price ~/ 10} × $qty'),
    ];
    final t = templates[r.nextInt(templates.length)];
    return MathProblem(
      question: t.$1,
      answer: t.$2,
      explanation: '문장에서 핵심 단어(단가, 개수, 길이 등)를 찾아 문자로 나타내어 식을 만듭니다.',
    );
  }

  MathProblem _substitutionGuided(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final book = 800 + r.nextInt(8) * 100;
    final pencil = 300 + r.nextInt(6) * 100;
    final n = 2 + r.nextInt(5);
    final ticket = 10000 + r.nextInt(5) * 2000;
    final people = 2 + r.nextInt(5);
    final snack = 3000 + r.nextInt(6) * 500;
    final hourly = 9000 + r.nextInt(4) * 1000;
    final hours = 2 + r.nextInt(4);
    final bonus = 2000 + r.nextInt(4) * 500;
    final scenarios = <({String template, String answer})>[
      (
        template: '지불금액 = 공책가격 × $n + 연필가격 × $n\n'
            '공책가격=$book, 연필가격=$pencil 일 때 지불금액은?',
        answer: '${book * n + pencil * n}',
      ),
      (
        template: '총액 = 티켓가격 × $people + 간식비\n'
            '티켓가격=$ticket, 간식비=$snack 일 때 총액은?',
        answer: '${ticket * people + snack}',
      ),
      (
        template: '급여 = 시급 × $hours + 상여금\n'
            '시급=$hourly, 상여금=$bonus 일 때 급여는?',
        answer: '${hourly * hours + bonus}',
      ),
      (
        template: '거리 = 속력 × 시간\n속력=60, 시간=$hours 일 때 거리는?',
        answer: '${60 * hours}',
      ),
      (
        template: '합계 = a × $n + b\na=12, b=8 일 때 합계는?',
        answer: '${12 * n + 8}',
      ),
    ];
    final extra = <({String template, String answer})>[
      (
        template: '판매액 = 단가 × $n − 할인액\n단가=$book, 할인액=$pencil 일 때 판매액은?',
        answer: '${book * n - pencil}',
      ),
      (
        template: '총무게 = 한 상자 × $n + $bonus g\n한 상자=500g 일 때 총무게는?',
        answer: '${500 * n + bonus}',
      ),
    ];
    final pool = [...scenarios, ...extra];
    final s = pool[(style + r.nextInt(3)) % pool.length];
    return MathProblem(
      question: '다음 식에 숫자를 대입해 계산하세요.\n${s.template}',
      answer: s.answer,
      explanation: '식의 문자를 주어진 숫자로 바꾼 뒤 계산합니다.',
    );
  }

  MathProblem _substitutionCalculate(Random r) {
    final a = 800 + r.nextInt(5) * 100;
    final n = 2 + r.nextInt(5);
    final answer = (a * n).toString();
    return MathProblem(
      question: '식: 총액 = 단가 × 개수\n단가 = $a 원, 개수 = $n 일 때 총액은?',
      answer: answer,
      explanation: '$a × $n = $answer',
    );
  }

  MathProblem _complexExpressionAndSub(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r, count: 14);
    final speed = 30 + r.nextInt(5) * 10;
    final dist = speed * (1 + r.nextInt(3));
    final oneWay = dist / speed;
    final restMin = 30 * (1 + r.nextInt(2));
    final totalHr = oneWay * 2 + restMin / 60;
    final ans = totalHr == totalHr.roundToDouble()
        ? '${totalHr.toInt()}'
        : totalHr.toStringAsFixed(1);
    return switch (style % 14) {
      0 => MathProblem(
        question: '총시간 = (편도거리 ÷ 속력) × 2 + 쉬는시간\n'
            '편도거리=${dist}km, 속력=${speed}km/h, 쉬는시간=${restMin}분 일 때 총 시간(시간)은?',
        answer: ans,
        explanation: '왕복 이동 시간 + 쉬는 시간을 더합니다.',
      ),
      1 => MathProblem(
        question: '총비용 = 기본요금 + (km × km당요금)\n'
            '기본요금=3000, km=${dist ~/ 10}, km당요금=800 일 때 총비용은?',
        answer: '${3000 + (dist ~/ 10) * 800}',
        explanation: '기본요금에 거리 요금을 더합니다.',
      ),
      2 => MathProblem(
        question: '남은거리 = 전체거리 − (속력 × 시간)\n'
            '전체=${dist * 2}km, 속력=${speed}km/h, 시간=1시간 일 때 남은거리는?',
        answer: '${dist * 2 - speed}',
        explanation: '이동한 거리를 전체에서 뺍니다.',
      ),
      10 => () {
        final weight = 1 + r.nextInt(3);
        final bonus = 50 + r.nextInt(6) * 10;
        final baseScore = dist * 10;
        final answer = baseScore * weight + bonus;
        return MathProblem(
          question: '총점 = (기본점수 × 가중치) + 보너스\n'
              '기본점수=$baseScore, 가중치=$weight, 보너스=$bonus일 때 총점은?',
          answer: '$answer',
          explanation: '기본점수에 가중치를 곱한 뒤 보너스를 더합니다.',
        );
      }(),
      11 => () {
        final count = 1 + r.nextInt(4);
        final money = dist * 1000;
        final itemPrice = speed;
        final answer = money - itemPrice * count;
        return MathProblem(
          question: '남은 금액 = 가진 금액 − (물건값 × 개수)\n'
              '가진 금액=$money, 물건값=$itemPrice, 개수=$count일 때 남은 금액은?',
          answer: '$answer',
          explanation: '물건값과 개수를 곱한 뒤 가진 금액에서 뺍니다.',
        );
      }(),
      12 => () {
        final subjects = 2 + r.nextInt(4);
        final average = 20 + r.nextInt(10) * 5;
        final sum = average * subjects;
        return MathProblem(
          question: '평균 = 합계 ÷ 과목 수\n합계=$sum, 과목 수=$subjects일 때 평균은?',
          answer: '$average',
          explanation: '합계 $sum을 과목 수 $subjects로 나눕니다.',
        );
      }(),
      13 => () {
        final original = 1000 + r.nextInt(10) * 500;
        final discount = 100 + r.nextInt(6) * 50;
        final answer = original - discount;
        return MathProblem(
          question: '할인 후 가격 = 원래 가격 − 할인액\n'
              '원래 가격=$original원, 할인액=$discount원일 때 할인 후 가격은?',
          answer: '$answer',
          explanation: '원래 가격에서 할인액을 뺍니다.',
        );
      }(),
      _ => () {
        final correct = 4 + r.nextInt(4);
        return MathProblem(
          question: '총점 = (맞은수 × 10) + (시간보너스)\n'
              '맞은수=$correct, 시간보너스=5 일 때 총점은?',
          answer: '${correct * 10 + 5}',
          explanation: '맞은 수에 배점을 곱하고 보너스를 더합니다.',
        );
      }(),
    };
  }

  MathProblem _expressionWordProblem(Random r) {
    final diff = 2 + r.nextInt(11);
    final (unit, noun, more) = [
      ('살', '나이', '많습니다'),
      ('kg', '몸무게', '더 무겁습니다'),
      ('cm', '키', '더 큽니다'),
      ('점', '점수', '높습니다'),
      ('개', '물건 수', '많습니다'),
    ][r.nextInt(5)];
    return MathProblem(
      question: '형은 동생보다 $diff$unit $more. 동생의 ${eulReul(noun)} n이라고 할 때, 형의 ${eulReul(noun)} 식으로 나타내면?',
      answer: 'n+$diff',
      explanation: '동생 n에 $diff를 더하면 형의 값입니다.',
    );
  }

  MathProblem _multiStepExpression(Random r) {
    final base = 10000 + r.nextInt(5) * 1000;
    final rate = const [10, 20, 25, 50][r.nextInt(4)];
    final ship = 1000 + r.nextInt(5) * 500;
    final discounted = (base * (100 - rate) ~/ 100);
    final ans = discounted + ship;
    return MathProblem(
      question: '식: 최종가격 = (원가 × (1 − 할인율)) + 배송비\n원가=$base, 할인율=$rate%, 배송비=$ship 일 때 최종가격은?',
      answer: '$ans',
      explanation: '최종가격 = 원가 × (1 − 할인율) + 배송비\n'
          '할인율 $rate%는 $rate/100이야.\n'
          '$base × (1 − $rate/100) = $discounted이야.\n'
          '배송비를 더하면 $discounted + $ship = $ans이야.',
    );
  }

  // === Phase 1 대폭 강화: E-EX 시리즈 Generator (A + C 작업) ===
  // 각 레벨 50+ 변형 목표로 다양한 템플릿, 질문 스타일, 숫자 범위, MCQ 포함

  MathProblem _orderOfOperations(Random r) {
    // 4가지 주요 패턴 + 변형
    final patterns = [
      () {
        final a = 2 + r.nextInt(8);
        final b = 3 + r.nextInt(7);
        final c = 2 + r.nextInt(5);
        final ans = a + b * c;
        return MathProblem(
          question: '$a + $b × $c = ?',
          answer: '$ans',
          explanation: '곱셈·나눗셈을 먼저 계산합니다.\n$b × $c = ${b * c}\n$a + ${b * c} = $ans',
        );
      },
      () {
        final b = 2 + r.nextInt(6);
        final c = 3 + r.nextInt(5);
        final a = b * c + 1 + r.nextInt(10);
        final ans = a - b * c;
        return MathProblem(
          question: '$a - $b × $c = ?',
          answer: '$ans',
          explanation: '먼저 $b × $c = ${b * c}를 계산한 후 뺍니다.',
        );
      },
      () {
        final a = 4 + r.nextInt(6);
        final b = 2 + r.nextInt(5);
        final c = 3 + r.nextInt(6);
        final ans = (a + b) * c;
        return MathProblem(
          question: '($a + $b) × $c = ?',
          answer: '$ans',
          explanation: '괄호 안을 먼저: $a + $b = ${a + b}, 그 다음 곱하기.',
        );
      },
      () {
        final b = 2 + r.nextInt(4);
        final c = 2 + r.nextInt(4);
        final a = b * (3 + r.nextInt(6));
        final ans = a ~/ b + c;
        return MathProblem(
          question: '$a ÷ $b + $c = ?',
          answer: '$ans',
          explanation: '나눗셈을 먼저 한 후 덧셈을 합니다.',
        );
      },
    ];
    return patterns[r.nextInt(patterns.length)]();
  }

  MathProblem _expressionStructure(Random r) {
    final coeffs = [2, 3, 4, 5, 7, 8];
    final coeff = coeffs[r.nextInt(coeffs.length)];
    final constant = 1 + r.nextInt(12);

    final styles = [
      MathProblem(
        question: '식 ${coeff}x + $constant 에서 상수항은?',
        answer: '$constant',
        explanation: '상수항은 x가 붙지 않은 숫자입니다.',
      ),
      MathProblem(
        question: '식 ${coeff}x + $constant 에서 ${coeff}x의 계수는?',
        answer: '$coeff',
        explanation: '계수는 문자 앞에 붙은 숫자입니다.',
      ),
      MathProblem(
        question: '3x + 2y + $constant 에서 항의 개수는?',
        answer: '3',
        explanation: '3x, 2y, $constant → 총 3개의 항입니다.',
      ),
    ];
    return styles[r.nextInt(styles.length)];
  }

  MathProblem _createExpressionVarious(Random r) {
    final a = 100 + r.nextInt(5) * 50;
    final b = 2 + r.nextInt(5);
    final v = 40 + r.nextInt(20);
    final t = 1 + r.nextInt(4);
    final c = 5000 + r.nextInt(5) * 1000;
    r.nextInt(10);
    final scenarios = [
      {'q': '한 개에 $a 원 하는 연필을 $b 자루 사면 전체 가격은?', 'ans': '$a × $b'},
      {'q': '시속 $v km로 $t 시간 동안 간 거리는?', 'ans': '$v × $t'},
      {'q': '한 변이 x cm인 정사각형의 넓이는?', 'ans': 'x × x'},
      {'q': '물건값 $c 원에 부가세 10%를 더하면?', 'ans': '$c + $c × 0.1'},
      {'q': '나이 n살인 사람이 5년 후 나이는?', 'ans': 'n + 5'},
      {'q': '책 1권 $a 원, $b 권 사면 총액은?', 'ans': '$a × $b'},
      {'q': '속력 $v km/h 로 $t 시간 이동 거리는?', 'ans': '$v × $t'},
    ];
    final s = scenarios[r.nextInt(scenarios.length)];
    return MathProblem(
      question: s['q']!,
      answer: s['ans']!,
      explanation: '상황을 정확히 파악해 문자로 표현하는 것이 중요합니다.',
    );
  }

  MathProblem _compareAfterSubstitution(Random r) {
    final x = 2 + r.nextInt(19);
    final styles = [
      ('2x+5', 2 * x + 5, '3x+1', 3 * x + 1),
      ('5x', 5 * x, '4x+7', 4 * x + 7),
      ('3x+2', 3 * x + 2, '2x+10', 2 * x + 10),
      ('7x−3', 7 * x - 3, '5x+9', 5 * x + 9),
    ];
    final (left, leftValue, right, rightValue) = styles[r.nextInt(styles.length)];
    return MathProblem(
      question: 'x=$x일 때 $left${'013678'.contains(left[left.length - 1]) ? '과' : '와'} $right 중 더 큰 것은?',
      answer: leftValue > rightValue ? left : right,
      explanation: '$left = $leftValue, $right = $rightValue이므로 큰 값을 고릅니다.',
    );
  }

  MathProblem _expressionSentenceCorrespondence(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final diff = 2 + r.nextInt(5);
    final mul = 2 + r.nextInt(4);
    final add = 3 + r.nextInt(6);
    return switch (style % 12) {
      0 => MathProblem(
        question: '동생 나이 n살, 형은 동생보다 $diff살 많을 때 형의 나이 식은?',
        answer: 'n+$diff',
        explanation: '동생 n에 $diff를 더합니다.',
      ),
      1 => MathProblem(
        question: '한 권 a원, $mul권 살 때 총액 식은?',
        answer: '${mul}a',
        explanation: '단가에 권수를 곱해.',
      ),
      2 => MathProblem(
        question: '지금 나이 x살, $add년 후 나이 식은?',
        answer: 'x+$add',
        explanation: '현재 나이에 $add를 더합니다.',
      ),
      3 => MathProblem(
        question: '전체 $mul명 중 남학생이 x명일 때 여학생 수 식은?',
        answer: '$mul-x',
        explanation: '전체에서 남학생을 뺍니다.',
      ),
      4 => MathProblem(
        question: '속력 v km/h, $add시간 이동 거리 식은?',
        answer: '${add}v',
        explanation: '속력 × 시간',
      ),
      5 => MathProblem(
        question: '사과 한 개 n원, $diff개 더 샀을 때 추가 금액 식은?',
        answer: '${diff}n',
        explanation: '단가 × 개수',
      ),
      6 => MathProblem(
        question: '키 h cm, 형은 $diff cm 더 클 때 형 키 식은?',
        answer: 'h+$diff',
        explanation: 'h에 $diff를 더합니다.',
      ),
      7 => MathProblem(
        question: '책상 길이 m m, 의자는 $diff m 짧을 때 의자 길이 식은?',
        answer: 'm-$diff',
        explanation: 'm에서 $diff를 뺍니다.',
      ),
      8 => MathProblem(
        question: '하루 x분 공부, 일주일 공부 시간 식은?',
        answer: '7x',
        explanation: '하루 시간에 7을 곱합니다.',
      ),
      9 => MathProblem(
        question: '연필 a자루, 지우개는 연필의 $mul배일 때 지우개 수 식은?',
        answer: '${mul}a',
        explanation: '연필 수에 $mul을 곱해.',
      ),
      10 => MathProblem(
        question: '현재 온도 t도, $add도 올랐을 때 온도 식은?',
        answer: 't+$add',
        explanation: 't에 $add를 더합니다.',
      ),
      _ => MathProblem(
        question: '수 x, $mul배 한 값 식은?',
        answer: '${mul}x',
        explanation: 'x에 $mul을 곱합니다.',
      ),
    };
  }

  MathProblem _complexSentenceToExpression(Random r) {
    final adult = 2 + r.nextInt(4);
    final child = 1 + r.nextInt(3);
    final adultFee = 8000 + r.nextInt(5) * 1000;
    final childFee = (adultFee * 0.6).round();

    return MathProblem(
      question: '전체 입장료 = (어른 $adult 명 × ${adultFee}원) + (아이 $child 명 × ${childFee}원)\n총 입장료는?',
      answer: (adult * adultFee + child * childFee).toString(),
      explanation: '어른 부분과 아이 부분을 각각 계산한 후 더합니다.',
    );
  }

  MathProblem _simplifyAfterSubstitute(Random r) {
    final x = 2 + r.nextInt(11);
    final a = 2 + r.nextInt(7);
    final b = 1 + r.nextInt(6);
    final subtract = a > b && r.nextBool();
    final sign = subtract ? '−' : '+';
    final coefficient = subtract ? a - b : a + b;
    String term(int c) => c == 1 ? 'x' : '${c}x';
    final value = coefficient * x;
    final last = coefficient == 1
        ? '${term(coefficient)}이니까 값은 $x이야.'
        : '${term(coefficient)}이니까 $coefficient × $x = $value이야.';
    return MathProblem(
      question: 'x=$x 일 때 ${term(a)} $sign ${term(b)} 를 가장 간단히 계산하면?',
      answer: value.toString(),
      explanation: '동류항끼리 계산: ax + bx = (a + b)x, ax − bx = (a − b)x\n'
          '먼저 동류항끼리 계산하면 ${term(a)} $sign ${term(b)} = $last',
    );
  }

  MathProblem _comprehensiveExpressionProblem(Random r) {
    final base = 20000 + r.nextInt(6) * 5000;
    final hours = 5 + r.nextInt(8);
    final bonus = 1500;
    final fine = 3000;

    final ans = base + hours * bonus - fine;

    return MathProblem(
      question: '한 달 수입 = 기본급 $base + (근무시간 $hours × 시간당 $bonus) − 벌금 $fine\n실제 수입은?',
      answer: '$ans',
      explanation: '$base + ($hours × $bonus) − $fine = $ans',
    );
  }

  // E-EX-15 ~ E-EX-20 (추가 확장분)
  MathProblem _expressionEquality(Random r) {
    final x = 2 + r.nextInt(7);
    final a1 = 1 + r.nextInt(3);
    final b1 = 1 + r.nextInt(5);
    final a2 = 1 + r.nextInt(3);
    final b2 = 1 + r.nextInt(5);
    final val1 = a1 * x + b1;
    final val2 = a2 * x + b2;
    final same = val1 == val2;
    String term(int a, int b) => '${a == 1 ? '' : '$a'}x + $b';
    bool bat(int n) => const {0, 1, 3, 6, 7, 8}.contains(n % 10);
    final wa = bat(b1) ? '과' : '와';
    return MathProblem(
      question: 'x = $x일 때 ${term(a1, b1)}$wa ${term(a2, b2)}의 값은 같을까? (O/X)',
      answer: same ? 'O' : 'X',
      explanation: '식의 값 = x 자리에 수를 넣어 계산한 값\n'
          'x = $x${bat(x) ? '을' : '를'} 대입하면 ${term(a1, b1)} = $val1, ${term(a2, b2)} = $val2${bat(val2) ? '이야' : '야'}.\n'
          '따라서 두 값이 ${same ? '같아' : '달라'}.',
      isOxQuiz: true,
    );
  }

  MathProblem _workingBackwards(Random r) {
    final patterns = [
      () {
        final x = 2 + r.nextInt(19);
        final add = 2 + r.nextInt(8);
        final mul = 2 + r.nextInt(4);
        final ans = (x + add) * mul;
        return MathProblem(
          question: '어떤 수 x에 $add를 더한 후 $mul을 곱했더니 $ans이 나왔다. x는?',
          answer: '$x',
          explanation: '거꾸로 계산: $ans ÷ $mul = ${ans ~/ mul}, ${ans ~/ mul} − $add = $x',
        );
      },
      () {
        final x = 2 + r.nextInt(19);
        final mul = 2 + r.nextInt(4);
        final add = 3 + r.nextInt(8);
        final ans = x * mul + add;
        return MathProblem(
          question: 'x에 $mul을 곱하고 $add를 더했더니 $ans이 되었다. x는?',
          answer: '$x',
          explanation: '$ans − $add = ${ans - add}, ${ans - add} ÷ $mul = $x',
        );
      },
      () {
        final x = 6 + r.nextInt(15);
        final subtract = 2 + r.nextInt(6);
        final mul = 2 + r.nextInt(3);
        final ans = (x - subtract) * mul;
        return MathProblem(
          question: '어떤 수 x에서 $subtract를 뺀 뒤 $mul을 곱했더니 $ans이 되었다. x는?',
          answer: '$x',
          explanation: '$ans ÷ $mul = ${ans ~/ mul}, ${ans ~/ mul} + $subtract = $x',
        );
      },
      () {
        final quotient = 2 + r.nextInt(12);
        final divisor = 2 + r.nextInt(4);
        final add = 1 + r.nextInt(6);
        final ans = quotient + add;
        final x = quotient * divisor;
        return MathProblem(
          question: '어떤 수 x를 $divisor로 나눈 뒤 $add를 더했더니 $ans이다. x는?',
          answer: '$x',
          explanation: '$ans − $add = $quotient, $quotient × $divisor = $x',
        );
      },
    ];
    return patterns[r.nextInt(patterns.length)]();
  }

  MathProblem _dailyLifeMultiStep(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final base = 3000 + r.nextInt(4) * 500;
    final perKm = 900 + r.nextInt(5) * 100;
    final km = 4 + r.nextInt(8);
    final subtotal = base + km * perKm;
    final night = (subtotal * 1.2).round();
    final items = 3 + r.nextInt(5);
    final unit = 1200 + r.nextInt(6) * 200;
    final ship = 2500 + r.nextInt(4) * 500;
    return switch (style % 10) {
      0 => MathProblem(
        question: '택시요금 = 기본요금 + (km × km당요금), 심야 20% 할증\n'
            '기본=$base, km=$km, km당=$perKm 일 때 심야 요금은?',
        answer: '$night',
        explanation: '기본+거리요금 후 20% 할증',
      ),
      1 => MathProblem(
        question: '총액 = (단가 × $items) + 배송비\n단가=$unit, 배송비=$ship 일 때 총액은?',
        answer: '${items * unit + ship}',
        explanation: '상품값 + 배송비',
      ),
      2 => MathProblem(
        question: '점수 = (맞은수 × 10) − (틀린수 × 3)\n맞은수=8, 틀린수=2 일 때 점수는?',
        answer: '74',
        explanation: '80 − 6 = 74',
      ),
      3 => MathProblem(
        question: '체중감량 = (운동칼로리 ÷ 7000) × 주수\n'
            '주당 3500kcal, 4주 일 때 감량 kg은?',
        answer: '2',
        explanation: '3500×4÷7000=2',
      ),
      _ => MathProblem(
        question: '최종가 = (원가 × (100−할인율)÷100) + 포장비\n'
            '원가=${unit * 10}, 할인율=15%, 포장비=$ship 일 때 최종가는?',
        answer: '${((unit * 10) * 85 ~/ 100) + ship}',
        explanation: '할인 후 포장비 추가',
      ),
    };
  }

  MathProblem _expressionTableGraph(Random r) {
    final x = 1 + r.nextInt(6);
    final coef = 2 + r.nextInt(4);
    final constant = r.nextInt(5);
    final y = coef * x + constant;

    return MathProblem(
      question: 'y = ${coef}x + $constant 일 때 x=$x이면 y는?',
      answer: '$y',
      explanation: 'y = ${coef}×$x + $constant = ${coef * x} + $constant = $y',
    );
  }

  MathProblem _findMatchingExpression(Random r) {
    final x = 3 + r.nextInt(5);
    final target = 10 + r.nextInt(20);
    final a = 1 + r.nextInt(4);
    final b = target - a * x;
    String expr(int coef, int k) {
      final head = coef == 1 ? 'x' : '${coef}x';
      if (k == 0) return head;
      return k > 0 ? '$head+$k' : '$head−${-k}';
    }

    String calc(int coef, int k) {
      final head = coef == 1 ? '$x' : '$coef×$x';
      if (k == 0) return head;
      return k > 0 ? '$head+$k' : '$head−${-k}';
    }

    final correctIdx = r.nextInt(3);
    final coefs = <int>[];
    final consts = <int>[];
    final seen = <String>{};
    var guard = 0;
    for (var i = 0; i < 3; i++) {
      if (i == correctIdx) {
        coefs.add(a);
        consts.add(b);
        seen.add(expr(a, b));
        continue;
      }
      while (true) {
        guard++;
        final oa = 1 + r.nextInt(4);
        final ob = r.nextInt(11) - 5;
        final text = expr(oa, ob);
        // 오답은 값이 target과 달라야 하고, 보기끼리 겹치지 않아야 해.
        if (oa * x + ob == target && guard < 200) continue;
        if (seen.contains(text) && guard < 200) continue;
        seen.add(text);
        coefs.add(oa);
        consts.add(ob);
        break;
      }
    }
    const marks = ['①', '②', '③'];
    final options = [for (var i = 0; i < 3; i++) expr(coefs[i], consts[i])];
    final checks = [
      for (var i = 0; i < 3; i++)
        '${options[i]}: ${calc(coefs[i], consts[i])} = ${coefs[i] * x + consts[i]}',
    ];
    final q = 'x=$x 일 때 값이 $target 이 되는 식은? ① ${options[0]} ② ${options[1]} ③ ${options[2]}';
    return MathProblem(
      question: q,
      answer: '${correctIdx + 1}',
      explanation: '식의 값 = x 자리에 수를 넣어 계산한 값\n'
          'x 자리에 $x를 넣어 각 식을 계산해.\n'
          '${checks.join('\n')}\n'
          '값이 $target인 식은 ${marks[correctIdx]}이야.',
    );
  }

  MathProblem _finalComprehensiveExpression(Random r) {
    final korean = 70 + r.nextInt(30);
    final math = 70 + r.nextInt(30);
    final english = 70 + r.nextInt(30);
    final sum = korean + math + english;
    final total = sum + 10;
    return MathProblem(
      question:
          '총점 = 국어 + 수학 + 영어 + 10\n국어 $korean점, 수학 $math점, 영어 $english점일 때 총점은?',
      answer: '$total',
      explanation: '$korean + $math + $english = $sum야. 10점을 더하면 $total점이야.',
    );
  }

  // E-EQ ↔ E-EX 브릿지 생성기
  MathProblem _twoBoxEquation(Random r) {
    const syms = ['□', '○', '△', '☆'];
    final s = syms[r.nextInt(syms.length)];
    if (r.nextInt(4) == 0) {
      final third = 2 + r.nextInt(24); // 2~25
      final sum3 = third * 3;
      return MathProblem(
        question: '$s + $s + $s = $sum3 일 때, 세 $s의 값이 같다면 한 $s는?',
        answer: '$third',
        explanation: '세 $s가 같다면 전체를 3으로 나눕니다. $sum3 ÷ 3 = $third',
      );
    }
    final half = 2 + r.nextInt(39); // 2~40
    final sum = half * 2;
    return MathProblem(
      question: '$s + $s = $sum 일 때, 두 $s의 값이 같다면 한 $s는?',
      answer: '$half',
      explanation: '두 $s가 같다면 전체를 2로 나눕니다. $sum ÷ 2 = $half',
    );
  }

  MathProblem _boxToLetter(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final k = 2 + r.nextInt(18);
    final box = 1 + r.nextInt(25);
    final resAdd = box + k;
    final resSub = box + k + 3;
    final mul = 2 + r.nextInt(7);
    final resMul = box * mul;
    return switch (style % 12) {
      0 => MathProblem(
        question: '□ + $k = $resAdd 를 문자 x로 나타내면?',
        answer: 'x + $k = $resAdd',
        explanation: '□ 자리에 x를 씁니다.',
      ),
      1 => MathProblem(
        question: '$k + □ = $resAdd 를 x로 나타내면?',
        answer: '$k + x = $resAdd',
        explanation: '□ → x 로 바꿉니다.',
      ),
      2 => () {
        final subK = 1 + r.nextInt(6);
        final subBox = subK + 2 + r.nextInt(12);
        final subRes = subBox - subK;
        return MathProblem(
          question: '□ − $subK = $subRes 를 x로 나타내면?',
          answer: 'x - $subK = $subRes',
          explanation: '뺄셈식도 □ 대신 x를 씁니다.',
        );
      }(),
      3 => MathProblem(
        question: '$mul × □ = $resMul 를 x로 나타내면?',
        answer: '$mul x = $resMul',
        explanation: '곱셈식에서 □를 x로 바꿉니다.',
      ),
      4 => MathProblem(
        question: '□ ÷ $mul = $box 를 x로 나타내면?',
        answer: 'x / $mul = $box',
        explanation: '나눗셈식에서 □를 x로 표현합니다.',
      ),
      5 => MathProblem(
        question: '$resAdd = □ + $k 를 x로 나타내면?',
        answer: '$resAdd = x + $k',
        explanation: '등호 왼쪽이 결과인 형태도 x로 씁니다.',
      ),
      6 => MathProblem(
        question: '□ + $k + 2 = ${resAdd + 2} 를 x로 나타내면?',
        answer: 'x + $k + 2 = ${resAdd + 2}',
        explanation: '항이 여러 개여도 □만 x로 바꿉니다.',
      ),
      7 => MathProblem(
        question: 'y − $k = $resSub 를 x로 나타내면?',
        answer: 'x - $k = $resSub',
        explanation: '다른 문자 y도 x로 통일해 쓸 수 있습니다.',
      ),
      8 => MathProblem(
        question: '□ − 3 = $box 를 a로 나타내면?',
        answer: 'a - 3 = $box',
        explanation: '□ 대신 문자 a를 사용합니다.',
      ),
      9 => MathProblem(
        question: '2 × □ = ${box * 2} 를 x로 나타내면?',
        answer: '2x = ${box * 2}',
        explanation: '계수와 문자를 붙여 2x처럼 씁니다.',
      ),
      10 => MathProblem(
        question: '□ + □ = ${box * 2} 를 x로 나타내면?',
        answer: 'x + x = ${box * 2}',
        explanation: '같은 □ 두 개는 x + x 로 나타냅니다.',
      ),
      _ => MathProblem(
        question: '□ + $k = $resAdd 를 문자로 나타내면? (x 사용)',
        answer: 'x + $k = $resAdd',
        explanation: '□ → x',
      ),
    };
  }

  MathProblem _letterToBox(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final k = 2 + r.nextInt(12);
    final val = 5 + r.nextInt(20);
    final mul = 2 + r.nextInt(6);
    final prod = val * mul;
    return switch (style % 12) {
      0 => MathProblem(
        question: 'x + $k = ${val + k} 을 □로 나타내면?',
        answer: '□ + $k = ${val + k}',
        explanation: 'x 대신 □를 씁니다.',
      ),
      1 => MathProblem(
        question: 'y − $k = $val 을 □로 나타내면?',
        answer: '□ - $k = $val',
        explanation: '문자 y를 □로 바꿉니다.',
      ),
      2 => MathProblem(
        question: '$k + a = ${val + k} 을 □로 나타내면?',
        answer: '$k + □ = ${val + k}',
        explanation: 'a → □',
      ),
      3 => MathProblem(
        question: '$mul × x = $prod 을 □로 나타내면?',
        answer: '$mul × □ = $prod',
        explanation: '곱셈식의 x를 □로 바꿉니다.',
      ),
      4 => MathProblem(
        question: 'n ÷ $mul = $val 을 □로 나타내면?',
        answer: '□ / $mul = $val',
        explanation: 'n을 □로 표현합니다.',
      ),
      5 => MathProblem(
        question: '${val + k} = x + $k 을 □로 나타내면?',
        answer: '${val + k} = □ + $k',
        explanation: '결과가 왼쪽인 식도 □로 바꿉니다.',
      ),
      6 => MathProblem(
        question: 'x + $k + 1 = ${val + k + 1} 을 □로 나타내면?',
        answer: '□ + $k + 1 = ${val + k + 1}',
        explanation: 'x 하나만 □로 바꿉니다.',
      ),
      7 => MathProblem(
        question: 'b − 2 = $val 을 □로 나타내면?',
        answer: '□ - 2 = $val',
        explanation: 'b → □',
      ),
      8 => MathProblem(
        question: '3x = $prod 을 □로 나타내면?',
        answer: '3 × □ = $prod',
        explanation: '3x는 3 × □ 로 씁니다.',
      ),
      9 => MathProblem(
        question: 'x + x = ${val * 2} 을 □로 나타내면?',
        answer: '□ + □ = ${val * 2}',
        explanation: 'x + x 는 □ + □ 입니다.',
      ),
      10 => MathProblem(
        question: 'm − $k = ${val - k} 을 □로 나타내면?',
        answer: '□ - $k = ${val - k}',
        explanation: 'm → □',
      ),
      _ => MathProblem(
        question: 'x − $k = $val 을 □로 나타내면?',
        answer: '□ - $k = $val',
        explanation: 'x → □',
      ),
    };
  }

  MathProblem _mixedBoxLetter(Random r) {
    final kind = r.nextInt(4);
    if (kind == 0) {
      final x = 2 + r.nextInt(29); // 2~30
      final box = 2 + r.nextInt(29);
      return MathProblem(
        question: 'x + □ = ${x + box} 일 때 □는? (x=$x)',
        answer: '$box',
        explanation: 'x를 대입하면 $x + □ = ${x + box} 이므로 □ = ${x + box} - $x = $box',
      );
    }
    if (kind == 1) {
      final x = 2 + r.nextInt(14);
      final box = 2 + r.nextInt(29);
      return MathProblem(
        question: '□ + x = ${x + box} 일 때 □는? (x=$x)',
        answer: '$box',
        explanation: 'x를 대입하면 □ + $x = ${x + box} 이므로 □ = ${x + box} - $x = $box',
      );
    }
    if (kind == 2) {
      final box = 2 + r.nextInt(29);
      final x = box + 1 + r.nextInt(20); // x > □
      return MathProblem(
        question: 'x - □ = ${x - box} 일 때 □는? (x=$x)',
        answer: '$box',
        explanation: 'x를 대입하면 $x - □ = ${x - box} 이므로 □ = $x - ${x - box} = $box',
      );
    }
    final x = 2 + r.nextInt(8); // 2~9
    final box = 2 + r.nextInt(11);
    return MathProblem(
      question: 'x × □ = ${x * box} 일 때 □는? (x=$x)',
      answer: '$box',
      explanation: 'x를 대입하면 $x × □ = ${x * box} 이므로 □ = ${x * box} ÷ $x = $box',
    );
  }

  // === E-EQ-01~05 기본 □ 방정식 생성기 (사용자 요청: □와 덧셈1 등, 50+ variants via templates + ranges)
  // E-EQ-01/10: 덧셈 계열 (box 위치, 항 개수, = 방향 변형)
  MathProblem _boxAdd(Random r, {int tier = 1}) {
    final variant = r.nextInt(7);
    final scale = tier == 2 ? 3 : 1;
    int box, k, m, res;
    String q, exp;
    switch (variant) {
      case 0: // □ + k = res
        k = 2 + r.nextInt(18 * scale);
        box = 1 + r.nextInt(20 * scale);
        res = box + k;
        q = '□ + $k = $res\n□는?';
        exp = '□ = $res - $k = $box. 왜? 덧셈의 역은 뺄셈. 전체에서 한 항을 빼면 남은 항(□)이 나옵니다.';
        break;
      case 1: // k + □ = res
        k = 3 + r.nextInt(15 * scale);
        box = 1 + r.nextInt(18 * scale);
        res = k + box;
        q = '$k + □ = $res\n□는?';
        exp = '□ = $res - $k = $box. 왜? 덧셈은 교환법칙이 성립하므로 순서가 바뀌어도 결과 같음.';
        break;
      case 2: // □ + k + m = res (연속 덧셈)
        k = 1 + r.nextInt(8);
        m = 1 + r.nextInt(8);
        box = 2 + r.nextInt(10);
        res = box + k + m;
        q = '□ + $k + $m = $res\n□는?';
        exp = '□ + $k + $m = $res → □ = $res - $k - $m = $box. 왜? 순서대로 빼거나, (□ + $k) = $res - $m 로 단계 계산.';
        break;
      case 3: // res = □ + k
        k = 4 + r.nextInt(12);
        box = 1 + r.nextInt(15);
        res = box + k;
        q = '$res = □ + $k\n□는?';
        exp = '□ = $res - $k = $box. 왜? = 의 양변은 같으므로 이동해도 성립.';
        break;
      case 4: // □ + □ + k = res (혼합 느낌)
        k = 1 + r.nextInt(6);
        box = 1 + r.nextInt(7);
        res = box + box + k;
        q = '□ + □ + $k = $res\n□는?';
        exp = '2 × □ + $k = $res → 2 × □ = $res - $k → □ = ($res - $k) ÷ 2 = $box';
        break;
      case 5: // k + m + □ = res
        k = 2 + r.nextInt(7);
        m = 2 + r.nextInt(7);
        box = 1 + r.nextInt(9);
        res = k + m + box;
        q = '$k + $m + □ = $res\n□는?';
        exp = '□ = $res - $k - $m = $box';
        break;
      default: // □ = res - k  형태지만 질문은 eq 형태
        k = 5 + r.nextInt(10);
        box = 3 + r.nextInt(12);
        res = box + k;
        q = '□ + $k = $res\n□는?';
        exp = '□ = $res - $k = $box. 왜? 덧셈식을 변형하여 □를 구하는 기본.';
    }
    return MathProblem(question: q, answer: '$box', explanation: exp);
  }

  // E-EQ-02/11: 뺄셈 계열
  MathProblem _boxSub(Random r, {int tier = 1}) {
    final variant = r.nextInt(5);
    final scale = tier == 2 ? 3 : 1;
    int box, k, m, res;
    String q, exp;
    switch (variant) {
      case 0: // □ - k = res
        k = 1 + r.nextInt(6 * scale);
        box = k + 1 + r.nextInt(15 * scale);
        res = box - k;
        q = '□ − $k = $res\n□는?';
        exp = '□ = $res + $k = $box야. 뺄셈을 거꾸로 하면 덧셈이니까, 결과에 뺀 수를 더하면 □가 나와.';
        break;
      case 1: // res = □ - k
        box = 7 + r.nextInt(12);
        k = 2 + r.nextInt(5);
        res = box - k;
        q = '$res = □ − $k\n□는?';
        exp = '□ = $res + $k = $box';
        break;
      case 2: // k - □ = res  (□가 빼지는 수)
        k = 8 + r.nextInt(10);
        res = 1 + r.nextInt(5);
        box = k - res;
        q = '$k − □ = $res\n□는?';
        exp = '□ = $k − $res = $box야. 처음 수에서 결과를 빼면 빼는 수(□)가 나와.';
        break;
      case 3: // □ - k - m = res
        box = 10 + r.nextInt(10);
        k = 1 + r.nextInt(4);
        m = 1 + r.nextInt(3);
        res = box - k - m;
        q = '□ − $k − $m = $res\n□는?';
        exp = '□ = $res + $k + $m = $box';
        break;
      default:
        box = 9 + r.nextInt(10);
        k = 2 + r.nextInt(6);
        res = box - k;
        q = '□ − $k = $res\n□는?';
        exp = '□ = $res + $k = $box야. 뺄셈에서 □를 구할 때는 덧셈으로 되돌려.';
    }
    final rule = variant == 2
        ? '처음 수 − □ = 결과 → □ = 처음 수 − 결과'
        : '□ − 빼는 수 = 결과 → □ = 결과 + 빼는 수';
    return MathProblem(question: q, answer: '$box', explanation: '$rule\n$exp');
  }

  // E-EQ-03/12: 곱셈
  MathProblem _boxMul(Random r, {int tier = 1}) {
    final variant = r.nextInt(4);
    final scale = tier == 2 ? 2 : 1;
    int box, k, res;
    String q, exp;
    switch (variant) {
      case 0: // k × □ = res
        k = 2 + r.nextInt(6 * scale);
        box = 2 + r.nextInt(8 * scale);
        res = k * box;
        q = '$k × □ = $res\n□는?';
        exp = '□ = $res ÷ $k = $box. 왜? 곱셈의 역은 나눗셈. 전체를 곱한 수로 나누면 한 인수.';
        break;
      case 1: // □ × k = res
        k = 3 + r.nextInt(5);
        box = 2 + r.nextInt(7);
        res = box * k;
        q = '□ × $k = $res\n□는?';
        exp = '□ = $res ÷ $k = $box. 왜? 순서 바뀌어도 곱셈 결과 같음(교환법칙).';
        break;
      case 2: // k × m × □ = res (but keep 2 factor for elem)
        k = 2 + r.nextInt(4);
        box = 2 + r.nextInt(5);
        res = k * box * 2; // simple
        q = '$k × □ × 2 = $res\n□는?';
        exp = '□ = $res ÷ $k ÷ 2 = $box';
        break;
      default:
        k = 4 + r.nextInt(4);
        box = 2 + r.nextInt(6);
        res = k * box;
        q = '□ × $k = $res\n□는?';
        exp = '□ = $res ÷ $k = $box. 왜? 곱셈식을 나눗셈으로 푸는 기본 원리.';
    }
    return MathProblem(question: q, answer: '$box', explanation: exp);
  }

  // E-EQ-04: 나눗셈 (정확히 나누어떨어지는)
  MathProblem _boxDiv(Random r) {
    final variant = r.nextInt(4);
    int box, d, res;
    String q, exp;
    switch (variant) {
      case 0: // □ ÷ d = res  (box = res * d)
        d = 2 + r.nextInt(4);
        res = 2 + r.nextInt(6);
        box = res * d;
        q = '□ ÷ $d = $res\n□는?';
        exp = '□ = $res × $d = $box. 왜? 나눗셈의 역은 곱셈. 몫에 나누는 수를 곱하면 원래 수.';
        break;
      case 1: // res = □ ÷ d
        d = 2 + r.nextInt(3);
        res = 3 + r.nextInt(5);
        box = res * d;
        q = '$res = □ ÷ $d\n□는?';
        exp = '□ = $res × $d = $box';
        break;
      case 2: // d × □ = res wait no for div level
        d = 3 + r.nextInt(3);
        res = 2 + r.nextInt(5);
        box = res * d;
        q = '□ ÷ $d = $res\n□는?';
        exp = '□ = $res × $d = $box. 왜? 나눗셈은 "같은 수로 나눈 몫"을 찾는 것.';
        break;
      default:
        d = 2 + r.nextInt(4);
        res = 4 + r.nextInt(4);
        box = res * d;
        q = '□ ÷ $d = $res\n□는?';
        exp = '□ = $res × $d = $box';
    }
    return MathProblem(question: q, answer: '$box', explanation: exp);
  }

  // E-EQ-05: □ + □ (혼합1)
  MathProblem _boxDoubleAdd(Random r) {
    final variant = r.nextInt(3);
    int box, total;
    String q, exp;
    switch (variant) {
      case 0:
        box = 2 + r.nextInt(7);
        total = box + box;
        q = '□ + □ = $total\n□는?';
        exp = '2 × □ = $total → □ = $total ÷ 2 = $box. 왜? 같은 수 두 번 더하기는 곱하기 2.';
        break;
      case 1:
        box = 3 + r.nextInt(6);
        total = box + box;
        q = '□ × 2 = $total\n□는?';
        exp = '□ = $total ÷ 2 = $box';
        break;
      default:
        box = 1 + r.nextInt(8);
        total = box + box;
        q = '□ + □ = $total\n□는?';
        exp = '□ = $total ÷ 2 = $box. 왜? 두 □가 같으므로 전체를 2로 나누면 한 □ 값.';
    }
    return MathProblem(question: q, answer: '$box', explanation: exp);
  }

  // === 문장제 생성기 (식의 계산 Lv6~10, 사용자 요청: lv1~5 연산 대응 문장제, 5문제마다 객체/형식 회전)
  // 객체 회전: offset ~/5 로 5개마다 변경 (연필, 지우개, 학생, 책, 사과, 노트, 볼펜, 친구, 공, 꽃)
  // 형식: offset %5 로 문장 패턴 약간씩 다르게 (샀다/더했다/모았다, 가지고+더, 전체-?, 등)
  // 모든 문제에서 □(□)로 미지수 표현, 양수만, 설명에 "왜" 포함
  List<String> get _wordContexts => const ['연필', '지우개', '학생', '책', '사과'];

  String _wordContextFor(int offset) => _wordContexts[(offset ~/ 5) % _wordContexts.length];
  int _wordVariantFor(int offset) => offset % 5;

  bool _wordBatchim(String word) {
    if (word.isEmpty) return false;
    final code = word.codeUnitAt(word.length - 1);
    if (code < 0xAC00 || code > 0xD7A3) return false;
    return (code - 0xAC00) % 28 != 0;
  }

  MathProblem _wordBoxAddPencil(Random r, int offset) {
    final ctx = _wordContextFor(offset);
    final v = _wordVariantFor(offset);
    // numbers: init or added unknown, total known-ish
    late int a, b, total, box;
    late String q, exp;
    // ensure positive sensible
    switch (v) {
      case 0:
        a = 2 + r.nextInt(6);
        b = 3 + r.nextInt(6);
        total = a + b;
        box = b;
        q = '$ctx $a개 가지고 있었다. □개를 더 샀더니 전체가 $total개가 되었다. □는?';
        exp = '전체 $total = $a + □, □ = $total - $a = $box. 왜? 덧셈의 역연산(뺄셈)으로 구합니다.';
        break;
      case 1:
        a = 1 + r.nextInt(5);
        b = 2 + r.nextInt(5);
        total = a + b;
        box = a;
        q = '$ctx □개를 샀다. $b개를 더 샀더니 전체가 $total개가 되었다. 처음 산 $ctx는 몇 개? (□)';
        exp = '전체 $total = □ + $b, □ = $total - $b = $box. 왜? 더한 것을 빼서 원래 산 개수를 찾습니다.';
        break;
      case 2:
        a = 4 + r.nextInt(5);
        b = 1 + r.nextInt(6);
        total = a + b;
        box = a;
        q = '$ctx $a개 모았는데, □개 더 모았더니 $total개가 되었다. 처음에 모은 개수는? (□)';
        exp = '$total = $a + □ → □ = $total - $a = $box';
        break;
      case 3:
        a = 3 + r.nextInt(4);
        b = 2 + r.nextInt(7);
        total = a + b;
        box = b;
        q = '$ctx $a개 가지고 있었다. □개 더했더니 지금 $total개이다. 더한 개수는? (□)';
        exp = '지금 $total = $a + □, □ = $total - $a = $box. 왜? 전체에서 원래를 빼면 더한 것이 나옵니다.';
        break;
      default:
        a = 5 + r.nextInt(4);
        b = 1 + r.nextInt(5);
        total = a + b;
        box = a;
        q = '처음에 $ctx $a개가 있었다. □개 더 샀더니 $total개가 되었다. □는?';
        exp = '$total = $a + □ → □ = $total - $a = $box';
    }
    return MathProblem(question: q, answer: '$box', explanation: exp);
  }

  MathProblem _wordBoxSubEraser(Random r, int offset) {
    final ctx = _wordContextFor(offset);
    final v = _wordVariantFor(offset);
    late int had, left, used, box;
    late String q, exp;
    switch (v) {
      case 0:
        had = 7 + r.nextInt(6);
        left = 1 + r.nextInt(4);
        used = had - left;
        box = used;
        q = '$ctx $had개 가지고 있었다. 몇 개를 썼더니 $left개가 남았다. 쓴 $ctx는 몇 개일까? (□)';
        exp = '남은 $left = $had - □, □ = $had - $left = $box. 왜? 전체에서 남은 것을 빼면 사용(뺀) 양.';
        break;
      case 1:
        had = 8 + r.nextInt(5);
        left = 2 + r.nextInt(3);
        used = had - left;
        box = used;
        q = '$ctx $had개 중 □개를 잃어버렸더니 $left개가 남았다. 잃어버린 개수는? (□)';
        exp = '남음 $left = $had - □ → □ = $had - $left = $box';
        break;
      case 2:
        had = 6 + r.nextInt(7);
        left = 1 + r.nextInt(3);
        used = had - left;
        box = had;
        q = '$ctx □개 가지고 있었는데, $used개 썼더니 $left개 남았다. 처음 $ctx 개수는? (□)';
        exp = '남은 $left = □ - $used, □ = $left + $used = $box. 왜? 남은 것 + 쓴 것 = 원래.';
        break;
      case 3:
        had = 9 + r.nextInt(4);
        left = 3 + r.nextInt(3);
        used = had - left;
        box = used;
        q = '$ctx $had개가 있었어요. □개 썼더니 $left개 남았습니다. □(쓴 개수)는?';
        exp = '$left = $had - □ → □ = $had - $left = $box';
        break;
      default:
        had = 10 + r.nextInt(3);
        left = 2 + r.nextInt(4);
        used = had - left;
        box = used;
        q = '$ctx $had개 중 일부를 □개 주었더니 $left개가 남았다. 준 개수는? (□)';
        exp = '남은 $left = $had - □, □ = $had - $left = $box. 왜? 뺄셈의 의미: 전체 - 남은 = 준(뺀) 양.';
    }
    return MathProblem(question: q, answer: '$box', explanation: exp);
  }

  MathProblem _wordBoxMulPeople(Random r, int offset) {
    final ctx = _wordContextFor(offset);
    final v = _wordVariantFor(offset);
    final isPeople = ctx == '학생' || ctx == '친구';
    final piece = isPeople
        ? '명'
        : ctx == '책'
            ? '권'
            : ctx == '연필'
                ? '자루'
                : '개';
    final groupWord = isPeople ? '팀' : '모둠';
    final iga = _wordBatchim(ctx) ? '이' : '가';
    final eunNeun = _wordBatchim(ctx) ? '은' : '는';
    final eulReul = _wordBatchim(piece) ? '을' : '를';
    late int groups, per, total, box;
    late String q, exp;
    switch (v) {
      case 0:
        groups = 2 + r.nextInt(4);
        per = 3 + r.nextInt(5);
        total = groups * per;
        box = total;
        q = '$groupWord $groups개에 $ctx$iga $per$piece씩 있어. 전체 $ctx$eunNeun 몇 $piece일까? (□)';
        exp = '전체 = $groupWord 수 × 한 $groupWord의 수 = $groups × $per = $total이야. 같은 수를 여러 번 더하는 건 곱셈이야.';
        break;
      case 1:
        groups = 3 + r.nextInt(3);
        per = 4 + r.nextInt(4);
        total = groups * per;
        box = per;
        q = '$ctx $total$piece$eulReul $groups$groupWord으로 똑같이 나누었어. 한 $groupWord에 몇 $piece씩일까? (□)';
        exp = '$total = $groups × □이니까 □ = $total ÷ $groups = $box야. 전체를 $groupWord 수로 나누면 한 $groupWord의 수가 나와.';
        break;
      case 2:
        {
          groups = 2 + r.nextInt(3);
          per = 5 + r.nextInt(4);
          total = groups * per;
          box = groups;
          q = '$ctx$iga 한 $groupWord에 $per$piece씩 □$groupWord 있어서 모두 $total$piece야. □는 얼마일까?';
          exp = '□ × $per = $total이니까 □ = $total ÷ $per = $box야.';
          break;
        }
      case 3:
        groups = 4 + r.nextInt(2);
        per = 2 + r.nextInt(5);
        total = groups * per;
        box = total;
        q = '$ctx$iga 한 줄에 $per$piece씩 $groups줄 있어. 모두 몇 $piece일까? (□)';
        exp = '□ = $groups × $per = $total이야. 줄 수 × 한 줄의 수 = 전체야.';
        break;
      default:
        groups = 2 + r.nextInt(4);
        per = 3 + r.nextInt(4);
        total = groups * per;
        box = per;
        q = '$ctx $total$piece$eulReul $groups$groupWord으로 똑같이 나누었어. 한 $groupWord에 □$piece씩 들어가. □는?';
        exp = '$total = $groups × □이니까 □ = $total ÷ $groups = $box야.';
    }
    return MathProblem(
      question: q,
      answer: '$box',
      explanation: '전체 = 묶음 수 × 한 묶음의 수\n$exp',
    );
  }

  MathProblem _wordBoxDivBook(Random r, int offset) {
    final ctx = _wordContextFor(offset);
    final v = _wordVariantFor(offset);
    final piece = switch (ctx) {
      '연필' || '볼펜' => '자루',
      '책' || '공책' || '노트' => '권',
      '학생' || '친구' => '명',
      _ => '개',
    };
    final pieceObj = '$piece${_wordBatchim(piece) ? '을' : '를'}';
    late int totalItems, per, quot, box;
    late String q, exp;
    switch (v) {
      case 0:
        per = 2 + r.nextInt(4);
        quot = 3 + r.nextInt(4);
        totalItems = per * quot;
        box = quot;
        q = '$ctx $totalItems$pieceObj $per$piece씩 나누어 담았어. 묶음은 몇 개 필요할까?';
        exp = '묶음 수 = $totalItems ÷ $per = $box야.';
        break;
      case 1:
        per = 3 + r.nextInt(3);
        quot = 4 + r.nextInt(3);
        totalItems = per * quot;
        box = per;
        q = '$ctx $totalItems$pieceObj □$piece씩 $quot개의 상자에 나누어 넣었어. 한 상자는 몇 $piece일까?';
        exp = '$totalItems = □ × $quot이니까 □ = $totalItems ÷ $quot = $box야.';
        break;
      case 2:
        per = 2 + r.nextInt(3);
        quot = 5 + r.nextInt(3);
        totalItems = per * quot;
        box = totalItems;
        q = '$ctx${_wordBatchim(ctx) ? '을' : '를'} $quot상자에 $per$piece씩 담았어. 모두 몇 $piece일까?';
        exp = '전체 = $quot × $per = $totalItems야.';
        break;
      case 3:
        per = 4 + r.nextInt(3);
        quot = 2 + r.nextInt(4);
        totalItems = per * quot;
        box = quot;
        q = '$ctx $totalItems$pieceObj $per$piece씩 포장했어. 꾸러미는 몇 개일까?';
        exp = '꾸러미 = $totalItems ÷ $per = $box야.';
        break;
      default:
        per = 2 + r.nextInt(4);
        quot = 3 + r.nextInt(5);
        totalItems = per * quot;
        box = per;
        q = '$ctx $totalItems$pieceObj □$piece씩 $quot묶음으로 만들었어. 한 묶음은 몇 $piece일까?';
        exp = '$totalItems = □ × $quot이니까 □ = $totalItems ÷ $quot = $box야.';
    }
    return MathProblem(question: q, answer: '$box', explanation: exp);
  }

  MathProblem _wordBoxMixedApple(Random r, int offset) {
    final ctx = _wordContextFor(offset);
    final v = _wordVariantFor(offset);
    late int had, added, total, box;
    late String q, exp;
    // mixed: often + but can have sub elements, but map to lv5 mixed
    switch (v) {
      case 0:
        had = 3 + r.nextInt(5);
        added = 2 + r.nextInt(4);
        total = had + added;
        box = total;
        q = '$ctx $had개 가지고 있었다. $added개 더 샀다. 지금 $ctx는 몇 개일까? (□)';
        exp = '지금 = 원래 + 더 산 = $had + $added = $total. 왜? 두 덧셈을 순서대로.';
        break;
      case 1:
        had = 5 + r.nextInt(4);
        added = 1 + r.nextInt(4);
        total = had + added;
        box = had;
        q = '$ctx □개 가지고 있었는데, $added개 더 샀더니 $total개가 되었다. 처음 개수는? (□)';
        exp = '$total = □ + $added → □ = $total - $added = $box';
        break;
      case 2:
        had = 4 + r.nextInt(4);
        added = 3 + r.nextInt(3);
        total = had + added;
        box = added;
        q = '$ctx $had개에서 □개 더 샀더니 $total개가 되었다. 더 산 개수는? (□)';
        exp = '$total = $had + □, □ = $total - $had = $box. 왜? 혼합이지만 기본은 덧셈 역.';
        break;
      case 3:
        had = 6 + r.nextInt(3);
        added = 2 + r.nextInt(3);
        total = had + added;
        box = total;
        q = '처음 $ctx $had개, □개 추가로 얻었다. 합계는? (□)';
        exp = '합 = $had + □ = $total. 왜? 혼합 연산에서도 순서대로 +.';
        break;
      default:
        had = 2 + r.nextInt(5);
        added = 4 + r.nextInt(3);
        total = had + added;
        box = had;
        q = '$ctx 지금 $total개이다. 그 중 $added개는 오늘 산 것이다. 원래 가지고 있던 개수는? (□)';
        exp = '오늘 산 $added = 전체 $total - □, □ = $total - $added = $box. (혼합: 뺄셈으로 원래 찾기)';
    }
    return MathProblem(question: q, answer: '$box', explanation: exp);
  }

  // === 받아올림/받아내림 전용 레벨 (시각 레벨: 수식 동일, 문구 다양화) ===
  String _addCarryExplain(int a, int b, String answer) {
    final sum = a + b;
    final u1 = a % 10;
    final u2 = b % 10;
    final t1 = a ~/ 10;
    final t2 = b ~/ 10;
    final unitSum = u1 + u2;
    if (unitSum >= 10) {
      final tens = t1 + t2 + 1;
      final tensLine = tens >= 10
          ? '십의 자리 $t1 + $t2 + 1 = $tens → 백의 자리로 받아올림'
          : '십의 자리 $t1 + $t2 + 1 = $tens';
      return '일의 자리 $u1 + $u2 = $unitSum → ${unitSum % 10} 쓰고 받아올림 1\n'
          '$tensLine\n'
          '답: $answer';
    }
    final tens = t1 + t2;
    if (tens >= 10) {
      return '일의 자리 $u1 + $u2 = $unitSum\n'
          '십의 자리 $t1 + $t2 = $tens → 백의 자리로 받아올림\n'
          '답: $answer';
    }
    return '$a + $b = $sum\n답: $answer';
  }

  String _subBorrowExplain(int a, int b, String answer) {
    final result = a - b;
    final u1 = a % 10;
    final u2 = b % 10;
    final t1 = a ~/ 10;
    final t2 = b ~/ 10;
    if (u1 < u2) {
      return '일의 자리: $u1에서 $u2를 뺄 수 없어 십의 자리에서 10을 받아내림 → ${u1 + 10} − $u2 = ${u1 + 10 - u2}\n'
          '십의 자리: ${t1 - 1} − $t2 = ${t1 - 1 - t2}\n'
          '답: $answer';
    }
    return '$a − $b = $result\n답: $answer';
  }

  MathProblem _carryingAdditionVisual(Random r) {
    final tens = 4 + r.nextInt(5);
    final units1 = 6 + r.nextInt(4);
    final units2 = 5 + r.nextInt(4);
    final a = tens * 10 + units1;
    final b = r.nextInt(3) * 10 + units2;
    final sum = a + b;
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final q = switch (style) {
      0 => '$a + $b = ',
      1 => '□ = ?   $a + $b = □',
      2 => '받아올림이 생기는 덧셈: $a + $b',
      3 => '일의 자리부터 더하기: $a + $b',
      4 => '세로셈으로 계산: $a + $b = ?',
      5 => '$b + $a = ? (순서 바꿔도 같음)',
      6 => '$a + □ = $sum 일 때 □는?',
      7 => '□ + $b = $sum 일 때 □는?',
      8 => '일의 자리 $units1 + $units2를 먼저 생각하며: $a + $b',
      _ => '받아올림 연습: $a + $b',
    };
    final answer = switch (style) {
      6 => '$b',
      7 => '$a',
      _ => '$sum',
    };
    return MathProblem(
      question: q,
      answer: answer,
      explanation: _addCarryExplain(a, b, answer),
    );
  }

  MathProblem _carryingAdditionPractice(Random r) {
    final a = 23 + r.nextInt(40);
    final b = 18 + r.nextInt(30);
    final sum = a + b;
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final q = switch (style) {
      0 => '$a + $b = ',
      1 => '□ = ?   $a + $b = □',
      2 => '받아올림 덧셈 연습: $a + $b',
      3 => '일의 자리를 먼저: $a + $b',
      4 => '$b + $a = ?',
      5 => '$a + □ = $sum 일 때 □는?',
      6 => '□ + $b = $sum 일 때 □는?',
      7 => '두 자리 수 덧셈: $a + $b',
      8 => '세로셈: $a + $b = ?',
      _ => '받아올림이 있는 덧셈: $a + $b',
    };
    final answer = switch (style) {
      5 => '$b',
      6 => '$a',
      _ => '$sum',
    };
    return MathProblem(
      question: q,
      answer: answer,
      explanation: _addCarryExplain(a, b, answer),
    );
  }

  MathProblem _carryingAdditionReduceVisual(Random r) {
    final a = 47 + r.nextInt(30);
    final b = 36 + r.nextInt(20);
    final sum = a + b;
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final q = switch (style) {
      0 => '$a + $b = ',
      1 => '□ = ?   $a + $b = □',
      2 => '받아올림을 머릿속으로: $a + $b',
      3 => '빠르게 계산: $a + $b',
      4 => '$a + □ = $sum 일 때 □는?',
      5 => '□ + $b = $sum 일 때 □는?',
      6 => '받아올림 줄이기 연습: $a + $b',
      7 => '두 수의 합: $a, $b',
      8 => '세로셈 없이: $a + $b = ?',
      _ => '받아올림 감각 익히기: $a + $b',
    };
    final answer = switch (style) {
      4 => '$b',
      5 => '$a',
      _ => '$sum',
    };
    return MathProblem(
      question: q,
      answer: answer,
      explanation: _addCarryExplain(a, b, answer),
    );
  }

  MathProblem _carryingAdditionMental(Random r) {
    final a = 58 + r.nextInt(20);
    final b = 27 + r.nextInt(15);
    final sum = a + b;
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final q = switch (style) {
      0 => '$a + $b = ',
      1 => '□ = ?   $a + $b = □',
      2 => '암산 덧셈: $a + $b',
      3 => '빠르게: $a + $b',
      4 => '$b + $a = ?',
      5 => '$a + □ = $sum 일 때 □는?',
      6 => '□ + $b = $sum 일 때 □는?',
      7 => '머릿속으로 더하기: $a + $b',
      8 => '두 수의 합은? $a, $b',
      _ => '암산 연습: $a + $b',
    };
    final answer = switch (style) {
      5 => '$b',
      6 => '$a',
      _ => '$sum',
    };
    return MathProblem(
      question: q,
      answer: answer,
      explanation: _addCarryExplain(a, b, answer),
    );
  }

  MathProblem _borrowingSubtractionVisual(Random r) {
    final a = 52 + r.nextInt(30);
    final b = 27 + r.nextInt(15);
    if (b >= a) return _borrowingSubtractionVisual(r);
    final result = a - b;
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final q = switch (style) {
      0 => '$a − $b = ',
      1 => '□ = ?   $a − $b = □',
      2 => '받아내림이 생기는 뺄셈: $a − $b',
      3 => '일의 자리부터 빼기: $a − $b',
      4 => '$a − □ = $result 일 때 □는?',
      5 => '□ − $b = $result 일 때 □는?',
      6 => '세로셈으로: $a − $b = ?',
      7 => '빌림이 필요한 뺄셈: $a − $b',
      8 => '큰 수 − 작은 수: $a − $b',
      _ => '받아내림 연습: $a − $b',
    };
    final answer = switch (style) {
      4 => '$b',
      5 => '$a',
      _ => '$result',
    };
    return MathProblem(
      question: q,
      answer: answer,
      explanation: _subBorrowExplain(a, b, answer),
    );
  }

  MathProblem _borrowingSubtractionPractice(Random r) {
    final a = 73 + r.nextInt(20);
    final b = 38 + r.nextInt(20);
    if (b >= a) return _borrowingSubtractionPractice(r);
    final result = a - b;
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final q = switch (style) {
      0 => '$a − $b = ',
      1 => '□ = ?   $a − $b = □',
      2 => '받아내림 뺄셈 연습: $a − $b',
      3 => '일의 자리부터: $a − $b',
      4 => '$a − □ = $result 일 때 □는?',
      5 => '□ − $b = $result 일 때 □는?',
      6 => '두 자리 수 뺄셈: $a − $b',
      7 => '세로셈: $a − $b = ?',
      8 => '빌림 연습: $a − $b',
      _ => '받아내림이 있는 뺄셈: $a − $b',
    };
    final answer = switch (style) {
      4 => '$b',
      5 => '$a',
      _ => '$result',
    };
    return MathProblem(
      question: q,
      answer: answer,
      explanation: _subBorrowExplain(a, b, answer),
    );
  }

  MathProblem _borrowingSubtractionReduceVisual(Random r) {
    final a = 91 + r.nextInt(8);
    final b = 47 + r.nextInt(20);
    if (b >= a) return _borrowingSubtractionReduceVisual(r);
    final result = a - b;
    final style = ElementaryProblemGuidelines.pickStyle(r);
    final q = switch (style) {
      0 => '$a − $b = ',
      1 => '□ = ?   $a − $b = □',
      2 => '받아내림을 머릿속으로: $a − $b',
      3 => '빠르게 빼기: $a − $b',
      4 => '$a − □ = $result 일 때 □는?',
      5 => '□ − $b = $result 일 때 □는?',
      6 => '받아내림 줄이기: $a − $b',
      7 => '암산 뺄셈: $a − $b',
      8 => '두 수의 차: $a, $b',
      _ => '받아내림 감각: $a − $b',
    };
    final answer = switch (style) {
      4 => '$b',
      5 => '$a',
      _ => '$result',
    };
    return MathProblem(
      question: q,
      answer: answer,
      explanation: _subBorrowExplain(a, b, answer),
    );
  }

  // === 대소비교 부등식 (E-INEQ) — 10+ 스타일 × 파라미터 스윕 (≥50 변형) ===

  static const _ineqStyleCount = 12;

  String _ineqSymbol(int left, int right) => left > right ? '>' : '<';

  (int, int) _ineqUnequalDigits(Random r) {
    var a = 1 + r.nextInt(9);
    var b = 1 + r.nextInt(9);
    while (b == a) {
      b = 1 + r.nextInt(9);
    }
    return (a, b);
  }

  (int, int) _ineqUnequalTens(Random r) {
    var t1 = 1 + r.nextInt(9);
    var t2 = 1 + r.nextInt(9);
    while (t2 == t1) {
      t2 = 1 + r.nextInt(9);
    }
    final o1 = r.nextInt(10);
    final o2 = r.nextBool() ? o1 : r.nextInt(10);
    return (t1 * 10 + o1, t2 * 10 + o2);
  }

  (int, int) _ineqUnequalHundreds(Random r) {
    var h1 = 1 + r.nextInt(9);
    var h2 = 1 + r.nextInt(9);
    while (h2 == h1) {
      h2 = 1 + r.nextInt(9);
    }
    final t = r.nextInt(10);
    final o = r.nextInt(10);
    final n1 = h1 * 100 + t * 10 + o;
    final n2 = h2 * 100 + (r.nextBool() ? t : r.nextInt(10)) * 10 +
        (r.nextBool() ? o : r.nextInt(10));
    return (n1, n2);
  }

  MathProblem _ineqSymbolFill({
    required Random r,
    required String leftText,
    required String rightText,
    required int leftVal,
    required int rightVal,
    required int style,
    String placeHint = '',
  }) {
    final symbol = _ineqSymbol(leftVal, rightVal);
    final larger = leftVal > rightVal ? leftVal : rightVal;
    final smaller = leftVal > rightVal ? rightVal : leftVal;
    final hint = placeHint.isEmpty ? '' : ' ($placeHint)';
    return switch (style % _ineqStyleCount) {
      0 => MathProblem(
        question: '$leftText __ $rightText 에 알맞은 부등호를 쓰세요.$hint',
        answer: symbol,
        explanation:
            '$leftText = $leftVal, $rightText = $rightVal 이므로 $symbol 입니다.',
        horizontalLayout: true,
      ),
      1 => MathProblem(
        question: '□ 안에 > 또는 < 를 넣으세요.\n$leftText □ $rightText$hint',
        answer: symbol,
        explanation: '$leftVal $symbol $rightVal 이므로 $symbol 입니다.',
        horizontalLayout: true,
      ),
      2 => MathProblem(
        question: '크기를 비교하여 부등호를 쓰세요.\n$leftText ? $rightText$hint',
        answer: symbol,
        explanation: '$leftVal $symbol $rightVal 입니다.',
        horizontalLayout: true,
      ),
      3 => MathProblem(
        question: '$leftText 과(와) $rightText 중 더 큰 수는?$hint',
        answer: '$larger',
        explanation: '더 큰 수는 $larger 입니다.',
        horizontalLayout: true,
      ),
      4 => MathProblem(
        question: '$leftText 과(와) $rightText 중 더 작은 수는?$hint',
        answer: '$smaller',
        explanation: '더 작은 수는 $smaller 입니다.',
        horizontalLayout: true,
      ),
      5 => MathProblem(
        question:
            '다음 중 큰 수를 터치하세요.$hint\n$leftText □ $rightText',
        answer: '$larger',
        explanation: '더 큰 수는 $larger 입니다.',
        horizontalLayout: true,
      ),
      6 => MathProblem(
        question:
            '다음 중 작은 수를 터치하세요.$hint\n$leftText □ $rightText',
        answer: '$smaller',
        explanation: '더 작은 수는 $smaller 입니다.',
        horizontalLayout: true,
      ),
      7 => MathProblem(
        question: '$leftText __ $rightText 에 들어갈 부등호는?$hint',
        answer: symbol,
        explanation: '$leftVal $symbol $rightVal 이므로 $symbol 입니다.',
        horizontalLayout: true,
      ),
      8 => MathProblem(
        question: '수의 크기를 비교하세요.\n$leftText  □  $rightText$hint',
        answer: symbol,
        explanation: '$leftVal $symbol $rightVal 입니다.',
        horizontalLayout: true,
      ),
      9 => () {
        var third = 1 + r.nextInt(9);
        while (third == leftVal || third == rightVal) {
          third = 1 + r.nextInt(9);
        }
        return _ineqPickAmongThree(
          r,
          [leftVal, rightVal, third],
          placeHint: hint,
        );
      }(),
      10 => MathProblem(
        question: '왼쪽 수가 오른쪽보다 큰가요?$hint\n$leftText __ $rightText',
        answer: leftVal > rightVal ? '>' : '<',
        explanation: leftVal > rightVal
            ? '$leftVal > $rightVal 이므로 > 입니다.'
            : '$leftVal < $rightVal 이므로 < 입니다.',
        horizontalLayout: true,
      ),
      _ => MathProblem(
        question: '두 수 사이에 알맞은 부등호를 쓰세요.$hint\n$leftText __ $rightText',
        answer: symbol,
        explanation: '$leftVal $symbol $rightVal 입니다.',
        horizontalLayout: true,
      ),
    };
  }

  MathProblem _ineqPickAmongThree(
    Random r,
    List<int> raw, {
    String placeHint = '',
  }) {
    final nums = <int>{};
    for (final n in raw) {
      if (n > 0) nums.add(n);
    }
    while (nums.length < 3) {
      nums.add(1 + r.nextInt(9));
    }
    final presented = nums.toList()..shuffle(r);
    final sortedDesc = nums.toList()..sort((x, y) => y.compareTo(x));
    final askLargest = r.nextBool();
    final target = askLargest ? sortedDesc.first : sortedDesc.last;
    final correctPos = presented.indexOf(target) + 1;
    final qLines = <String>[
      '${askLargest ? '가장 큰' : '가장 작은'} 수를 고르시오.$placeHint',
    ];
    for (var i = 0; i < presented.length; i++) {
      qLines.add('${i + 1}. ${presented[i]}');
    }
    return MathProblem(
      question: '${qLines.join('\n')}\n(답: 번호만 1~3)',
      answer: '$correctPos',
      explanation: askLargest
          ? '가장 큰 수는 $target 입니다.'
          : '가장 작은 수는 $target 입니다.',
      horizontalLayout: true,
    );
  }

  MathProblem _inequalityOnesPlace(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r, count: _ineqStyleCount);
    final (a, b) = _ineqUnequalDigits(r);
    final leftFirst = r.nextBool();
    final left = leftFirst ? a : b;
    final right = leftFirst ? b : a;
    return _ineqSymbolFill(
      r: r,
      leftText: '$left',
      rightText: '$right',
      leftVal: left,
      rightVal: right,
      style: style,
      placeHint: '1의 자리',
    );
  }

  MathProblem _inequalityTensPlace(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r, count: _ineqStyleCount);
    final (n1, n2) = _ineqUnequalTens(r);
    final leftFirst = r.nextBool();
    final left = leftFirst ? n1 : n2;
    final right = leftFirst ? n2 : n1;
    return _ineqSymbolFill(
      r: r,
      leftText: '$left',
      rightText: '$right',
      leftVal: left,
      rightVal: right,
      style: style,
      placeHint: '10의 자리',
    );
  }

  MathProblem _inequalityHundredsPlace(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r, count: _ineqStyleCount);
    final (n1, n2) = _ineqUnequalHundreds(r);
    final leftFirst = r.nextBool();
    final left = leftFirst ? n1 : n2;
    final right = leftFirst ? n2 : n1;
    return _ineqSymbolFill(
      r: r,
      leftText: '$left',
      rightText: '$right',
      leftVal: left,
      rightVal: right,
      style: style,
      placeHint: '100의 자리',
    );
  }

  MathProblem _ineqExprSymbolFill({
    required Random r,
    required String leftExpr,
    required String rightExpr,
    required int leftVal,
    required int rightVal,
    required int style,
    required String topicHint,
  }) {
    if (leftVal == rightVal) {
      return switch (topicHint) {
        '덧셈' => _inequalityAdditionCompare(r),
        '뺄셈' => _inequalitySubtractionCompare(r),
        '곱셈' => _inequalityMultiplicationCompare(r),
        _ => _inequalityDivisionCompare(r),
      };
    }
    final symbol = _ineqSymbol(leftVal, rightVal);
    return switch (style % _ineqStyleCount) {
      0 => MathProblem(
        question: '$leftExpr __ $rightExpr 에 알맞은 부등호를 쓰세요. ($topicHint)',
        answer: symbol,
        explanation:
            '$leftExpr = $leftVal, $rightExpr = $rightVal 이므로 $symbol 입니다.',
        horizontalLayout: true,
      ),
      1 => MathProblem(
        question: '($leftExpr) □ ($rightExpr) ($topicHint)',
        answer: symbol,
        explanation: '$leftVal $symbol $rightVal 입니다.',
        horizontalLayout: true,
      ),
      2 => MathProblem(
        question: '$leftVal □ $rightVal (부등호 사용)',
        answer: symbol,
        explanation: '$leftVal $symbol $rightVal 입니다.',
        horizontalLayout: true,
      ),
      3 => MathProblem(
        question: '$leftExpr __ $rightExpr ($topicHint)',
        answer: symbol,
        explanation: '$leftVal $symbol $rightVal',
        horizontalLayout: true,
      ),
      4 => MathProblem(
        question: '더 작은 값의 식에 해당하는 계산 결과는? ($topicHint)\n$leftExpr 또는 $rightExpr',
        answer: '${leftVal < rightVal ? leftVal : rightVal}',
        explanation: '더 작은 값은 ${leftVal < rightVal ? leftVal : rightVal} 입니다.',
        horizontalLayout: true,
      ),
      5 => MathProblem(
        question: '계산한 값을 비교하여 부등호를 쓰세요.\n$leftExpr __ $rightExpr',
        answer: symbol,
        explanation: '$leftVal $symbol $rightVal 입니다.',
        horizontalLayout: true,
      ),
      6 => MathProblem(
        question: '$leftExpr __ $rightExpr 에 들어갈 부등호는?',
        answer: symbol,
        explanation: '$leftVal $symbol $rightVal 입니다.',
        horizontalLayout: true,
      ),
      7 => MathProblem(
        question: '□ 에 > 또는 < 를 넣으세요.\n$leftExpr □ $rightExpr',
        answer: symbol,
        explanation: '$leftVal $symbol $rightVal 입니다.',
        horizontalLayout: true,
      ),
      8 => () {
        final (item, unit) = ElementaryProblemGuidelines.pickIntegerContext(r);
        return MathProblem(
          question:
              '$item ${leftVal}$unit 과 $item ${rightVal}$unit 를 비교할 때\n'
              '$leftExpr __ $rightExpr',
          answer: symbol,
          explanation: '$leftVal $symbol $rightVal 입니다.',
          horizontalLayout: true,
        );
      }(),
      9 => MathProblem(
        question: '두 식의 크기를 비교하세요.\n$leftExpr  ?  $rightExpr',
        answer: symbol,
        explanation: '$leftVal $symbol $rightVal 입니다.',
        horizontalLayout: true,
      ),
      10 => MathProblem(
        question: '값을 구한 뒤 비교하세요.\n$leftExpr __ $rightExpr ($topicHint)',
        answer: symbol,
        explanation: '$leftVal $symbol $rightVal 입니다.',
        horizontalLayout: true,
      ),
      _ => MathProblem(
        question: '$leftExpr 와 $rightExpr 사이의 부등호는?',
        answer: symbol,
        explanation: '$leftVal $symbol $rightVal 입니다.',
        horizontalLayout: true,
      ),
    };
  }

  MathProblem _inequalityAdditionCompare(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r, count: _ineqStyleCount);
    final a = 1 + r.nextInt(25);
    final b = 1 + r.nextInt(25);
    final c = 1 + r.nextInt(25);
    final d = 1 + r.nextInt(25);
    final leftVal = a + b;
    final rightVal = c + d;
    final leftExpr = '$a + $b';
    final rightExpr = '$c + $d';
    return _ineqExprSymbolFill(
      r: r,
      leftExpr: leftExpr,
      rightExpr: rightExpr,
      leftVal: leftVal,
      rightVal: rightVal,
      style: style,
      topicHint: '덧셈',
    );
  }

  MathProblem _inequalitySubtractionCompare(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r, count: _ineqStyleCount);
    final a = 10 + r.nextInt(40);
    final b = 1 + r.nextInt(a - 1);
    final c = 10 + r.nextInt(40);
    final d = 1 + r.nextInt(c - 1);
    final leftVal = a - b;
    final rightVal = c - d;
    final leftExpr = '$a − $b';
    final rightExpr = '$c − $d';
    return _ineqExprSymbolFill(
      r: r,
      leftExpr: leftExpr,
      rightExpr: rightExpr,
      leftVal: leftVal,
      rightVal: rightVal,
      style: style,
      topicHint: '뺄셈',
    );
  }

  MathProblem _inequalityMultiplicationCompare(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r, count: _ineqStyleCount);
    final a = 2 + r.nextInt(9);
    final b = 2 + r.nextInt(9);
    final c = 2 + r.nextInt(9);
    final d = 2 + r.nextInt(9);
    final leftVal = a * b;
    final rightVal = c * d;
    final leftExpr = '$a × $b';
    final rightExpr = '$c × $d';
    return _ineqExprSymbolFill(
      r: r,
      leftExpr: leftExpr,
      rightExpr: rightExpr,
      leftVal: leftVal,
      rightVal: rightVal,
      style: style,
      topicHint: '곱셈',
    );
  }

  MathProblem _inequalityDivisionCompare(Random r) {
    final style = ElementaryProblemGuidelines.pickStyle(r, count: _ineqStyleCount);
    var leftVal = 0;
    var rightVal = 0;
    var a = 0;
    var b1 = 0;
    var c = 0;
    var b2 = 0;
    do {
      b1 = 2 + r.nextInt(8);
      final q1 = 2 + r.nextInt(9);
      a = b1 * q1;
      b2 = 2 + r.nextInt(8);
      final q2 = 2 + r.nextInt(9);
      c = b2 * q2;
      leftVal = q1;
      rightVal = q2;
    } while (leftVal == rightVal);
    final leftExpr = '$a ÷ $b1';
    final rightExpr = '$c ÷ $b2';
    return _ineqExprSymbolFill(
      r: r,
      leftExpr: leftExpr,
      rightExpr: rightExpr,
      leftVal: leftVal,
      rightVal: rightVal,
      style: style,
      topicHint: '나눗셈',
    );
  }

  MathProblem _choice({
    required String question,
    required int answerIndex,
    required List<String> options,
    required String explanation,
  }) {
    final buffer = StringBuffer(question)
      ..writeln()
      ..writeln('(답: 번호만 1~${options.length})');
    for (var i = 0; i < options.length; i++) {
      buffer.writeln('${i + 1}. ${options[i]}');
    }
    return MathProblem(
      question: buffer.toString().trimRight(),
      answer: '$answerIndex',
      explanation: '정답: ${options[answerIndex - 1]}\n$explanation',
    );
  }

  List<int> _divisors(int n) => [
    for (var i = 1; i <= n; i++)
      if (n % i == 0) i,
  ];

  String _fracAnswer(int n, int d) {
    final g = _gcd(n, d);
    final sn = n ~/ g;
    final sd = d ~/ g;
    return sd == 1 ? '$sn' : '$sn/$sd';
  }

  String _mixedAnswer(int n, int d) {
    final g = _gcd(n, d);
    final sn = n ~/ g;
    final sd = d ~/ g;
    if (sn < sd) return sd == 1 ? '$sn' : '$sn/$sd';
    final w = sn ~/ sd;
    final rem = sn % sd;
    if (rem == 0) return '$w';
    return '$w $rem/$sd';
  }

  /// d와 서로소인 분자 1..d-1 (기약 진분수)
  int _coprimeNumerator(Random r, int d) {
    var n = 1 + r.nextInt(d - 1);
    while (_gcd(n, d) != 1) {
      n = 1 + r.nextInt(d - 1);
    }
    return n;
  }

  /// 분모 2~11인 기약 진분수 두 개 (n1/d1, n2/d2) 중 [keep]을 만족하는 것 전부.
  static List<(int, int, int, int)> _properPairs(
    bool Function(int n1, int d1, int n2, int d2) keep,
  ) => [
    for (var d1 = 2; d1 <= 11; d1++)
      for (var n1 = 1; n1 < d1; n1++)
        for (var d2 = 2; d2 <= 11; d2++)
          for (var n2 = 1; n2 < d2; n2++)
            if (_gcdS(n1, d1) == 1 &&
                _gcdS(n2, d2) == 1 &&
                keep(n1, d1, n2, d2))
              (n1, d1, n2, d2),
  ];

  static int _gcdS(int a, int b) => b == 0 ? a : _gcdS(b, a % b);

  static T _pick<T>(Random r, List<T> xs) => xs[r.nextInt(xs.length)];

  // E-FM-03 (약분 전 그대로): 곱의 분모 d1 × d2 가 20 이하
  static final _noSimplifyMulPairs = _properPairs(
    (n1, d1, n2, d2) => d1 * d2 <= maxElementaryDenominator,
  );

  // 곱을 약분할 수 있고, 약분 전 곱의 분모 d1 × d2 도 20 이하
  static final _simplifyingMulPairs = _properPairs(
    (n1, d1, n2, d2) =>
        d1 * d2 <= maxElementaryDenominator && _gcdS(n1 * n2, d1 * d2) > 1,
  );

  // 역수 곱의 분모 d1 × n2 가 20 이하, 같은 분수끼리 나누기(답 1) 제외
  static final _properDivPairs = _properPairs(
    (n1, d1, n2, d2) =>
        d1 * n2 <= maxElementaryDenominator && !(n1 == n2 && d1 == d2),
  );

  // 약분되는 몫, 약분 전 분자(n1 × d2)는 60 이하 (99/11 같은 큰 수 제외)
  static final _simplifyingDivPairs = [
    for (final p in _properDivPairs)
      if (_gcdS(p.$1 * p.$4, p.$2 * p.$3) > 1 && p.$1 * p.$4 <= 60) p,
  ];

  (int, int, int, int) _randomSimplifyingMulPair(Random r) =>
      _pick(r, _simplifyingMulPairs);

  (int, int, int, int) _randomProperDivPair(Random r) =>
      _pick(r, _properDivPairs);

  (int, int, int, int) _randomSimplifyingDivPair(Random r) =>
      _pick(r, _simplifyingDivPairs);

  int _gcd(int a, int b) {
    while (b != 0) {
      final t = a % b;
      a = b;
      b = t;
    }
    return a.abs();
  }

  int _seed(String id) => id.codeUnits.fold(0, (sum, code) => sum + code);
}
